import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/providers/coupon_providers.dart';
import '../../../../domain/models/coupon_model.dart';
import '../../../../shared/presentation/widgets/coupon_card.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final coupons = ref.watch(filteredCouponsProvider);
    final box = Hive.box<CouponModel>('favorite_coupons');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explorar Ofertas', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          // Filtro de Categorías Horizontal
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                final isSelected = selectedCategory == category.name;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(category.name),
                    selected: isSelected,
                    onSelected: (bool selected) {
                      ref.read(selectedCategoryProvider.notifier).state =
                          selected ? category.name : null;
                    },
                    selectedColor: Colors.orange[100],
                    checkmarkColor: Colors.orange[800],
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.orange[800] : Colors.black87,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          // Lista de Cupones
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: box.listenable(),
              builder: (context, Box<CouponModel> favoritesBox, _) {
                if (coupons.isEmpty) {
                  return const Center(child: Text("No hay cupones en esta categoría"));
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.56,
                  ),
                  itemCount: coupons.length,
                  itemBuilder: (context, index) {
                    final coupon = coupons[index];
                    final isFavorite = favoritesBox.containsKey(coupon.id);
                    return CouponCard(
                      coupon: coupon,
                      isFavorite: isFavorite,
                      onTap: () => context.push('/coupon/${coupon.id}'),
                      onFavoriteTap: () {
                        if (isFavorite) {
                          favoritesBox.delete(coupon.id);
                        } else {
                          favoritesBox.put(
                            coupon.id,
                            CouponModel(
                              id: coupon.id,
                              title: coupon.title,
                              storeName: coupon.storeName,
                              discountPercentage: coupon.discountType == 'percentage' ? coupon.discountValue : 0.0,
                              code: coupon.code,
                              originalPrice: coupon.originalPrice,
                              discountedPrice: coupon.discountedPrice,
                              expirationDate: coupon.validUntil,
                              imagePath: coupon.imageUrl,
                            ),
                          );
                        }
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
