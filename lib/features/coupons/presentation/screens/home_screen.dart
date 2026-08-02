import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../shared/presentation/widgets/banner_carousel.dart';
import '../../../../shared/presentation/widgets/coupon_card.dart';
import '../../../../shared/presentation/widgets/category_chip.dart';
import '../../../../shared/presentation/widgets/section_header.dart';
import '../../../../shared/presentation/widgets/flash_deal_card.dart';
import '../../../../core/providers/coupon_providers.dart';
import '../../../../domain/models/coupon_model.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({Key? key}) : super(key: key);

  void _toggleFavorite(BuildContext context, dynamic coupon) {
    final box = Hive.box<CouponModel>('favorite_coupons');
    final isFavorite = box.containsKey(coupon.id);

    if (isFavorite) {
      box.delete(coupon.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Eliminado de favoritos'), duration: Duration(seconds: 1)),
      );
    } else {
      final model = CouponModel(
        id: coupon.id,
        title: coupon.title,
        storeName: coupon.storeName,
        discountPercentage: coupon.discountType == 'percentage' ? coupon.discountValue : 0.0,
        code: coupon.code,
        originalPrice: coupon.originalPrice,
        discountedPrice: coupon.discountedPrice,
        expirationDate: coupon.validUntil,
        imagePath: coupon.imageUrl,
        isOfflineAvailable: true,
      );
      box.put(coupon.id, model);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Guardado en Cartera Offline'), duration: Duration(seconds: 1)),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);
    final flashDeals = ref.watch(flashDealsProvider);
    final coupons = ref.watch(filteredCouponsProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // AppBar personalizado
            SliverAppBar(
              floating: true,
              backgroundColor: Colors.transparent,
              elevation: 0,
              titleSpacing: 16,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '¡Hola, Usuario!',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    'Descubre nuestras ofertas',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () {},
                ),
              ],
            ),
            // Contenido principal
            SliverList(
              delegate: SliverChildListDelegate([
                // Barra de búsqueda
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: TextField(
                      onChanged: (value) => ref.read(searchQueryProvider.notifier).state = value,
                      decoration: InputDecoration(
                        icon: Icon(Icons.search, color: Colors.grey[600]),
                        hintText: 'Buscar cupones, tiendas...',
                        border: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        enabledBorder: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Banner Carousel
                BannerCarousel(
                  featuredCoupons: coupons.take(3).toList(),
                ),

                const SizedBox(height: 8),

                // Sección de Categorías
                SectionHeader(
                  title: 'Categorías',
                  showViewAll: false,
                ),
                SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      final isSelected = selectedCategory == category.name;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: () {
                                ref
                                    .read(selectedCategoryProvider.notifier)
                                    .state = isSelected ? null : category.name;
                              },
                              child: Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? category.color
                                      : Colors.grey[200],
                                  borderRadius: BorderRadius.circular(16),
                                  border: isSelected
                                      ? Border.all(
                                          color: category.color,
                                          width: 3,
                                        )
                                      : null,
                                ),
                                child: Icon(
                                  category.icon,
                                  color: isSelected
                                      ? Colors.white
                                      : category.color,
                                  size: 32,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              category.name,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 12),

                // Sección Flash Deals
                if (flashDeals.isNotEmpty) ...[
                  SectionHeader(
                    title: '⚡ Flash Deals',
                    showViewAll: false,
                  ),
                  SizedBox(
                    height: 220,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      itemCount: flashDeals.length,
                      itemBuilder: (context, index) {
                        return ValueListenableBuilder(
                          valueListenable: Hive.box<CouponModel>('favorite_coupons').listenable(),
                          builder: (context, box, _) {
                            final isFavorite = box.containsKey(flashDeals[index].id);
                            return FlashDealCard(
                              coupon: flashDeals[index],
                              onTap: () =>
                                  context.push('/coupon/${flashDeals[index].id}'),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Sección Cupones Destacados
                SectionHeader(
                  title: 'Resultados',
                  onViewAll: () => context.go('/categories'),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ValueListenableBuilder(
                    valueListenable: Hive.box<CouponModel>('favorite_coupons').listenable(),
                    builder: (context, box, _) {
                      if (coupons.isEmpty) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Text('No se encontraron cupones'),
                          ),
                        );
                      }
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.56,
                        ),
                        itemCount: coupons.length,
                        itemBuilder: (context, index) {
                          final coupon = coupons[index];
                          final isFavorite = box.containsKey(coupon.id);
                          return CouponCard(
                            coupon: coupon,
                            isFavorite: isFavorite,
                            onTap: () => context.push('/coupon/${coupon.id}'),
                            onFavoriteTap: () => _toggleFavorite(context, coupon),
                          );
                        },
                      );
                    },
                  ),
                ),

                const SizedBox(height: 24),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
