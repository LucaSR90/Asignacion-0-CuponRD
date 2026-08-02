import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/coupon_entity.dart';
import '../../domain/entities/category_entity.dart';
import 'package:flutter/material.dart';
import '../../features/coupons/data/coupon_repository.dart';

// Repositorio
final couponRepositoryProvider = Provider((ref) => CouponRepository());

// Mock data - Categorías
final _mockCategories = [
  CategoryEntity(
    id: '1',
    name: 'Alimentos',
    icon: Icons.restaurant,
    color: const Color(0xFFFFA500),
    couponCount: 15,
  ),
  CategoryEntity(
    id: '2',
    name: 'Ropa',
    icon: Icons.shopping_bag,
    color: const Color(0xFFE91E63),
    couponCount: 12,
  ),
  CategoryEntity(
    id: '3',
    name: 'Tech',
    icon: Icons.devices,
    color: const Color(0xFF2196F3),
    couponCount: 8,
  ),
  CategoryEntity(
    id: '4',
    name: 'Salud',
    icon: Icons.favorite,
    color: const Color(0xFF4CAF50),
    couponCount: 6,
  ),
  CategoryEntity(
    id: '5',
    name: 'Entretenimiento',
    icon: Icons.movie,
    color: const Color(0xFF9C27B0),
    couponCount: 10,
  ),
];

// Provider de todas las categorías
final categoriesProvider = Provider<List<CategoryEntity>>((ref) {
  return _mockCategories;
});

// Provider de todos los cupones desde Firestore (Stream)
final allCouponsProvider = StreamProvider<List<CouponEntity>>((ref) {
  return ref.watch(couponRepositoryProvider).getCouponsStream();
});

// Provider de flash deals (cupones con descuento > 40%)
final flashDealsProvider = Provider<List<CouponEntity>>((ref) {
  final couponsAsync = ref.watch(allCouponsProvider);
  return couponsAsync.when(
    data: (coupons) => coupons
        .where((coupon) =>
            coupon.discountType == 'percentage' && coupon.discountValue > 40)
        .toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

// Provider de categoría seleccionada
final selectedCategoryProvider = StateProvider<String?>((ref) {
  return null;
});

// Provider para el término de búsqueda
final searchQueryProvider = StateProvider<String>((ref) => '');

// Provider de cupones filtrados por categoría y búsqueda
final filteredCouponsProvider = Provider<List<CouponEntity>>((ref) {
  final couponsAsync = ref.watch(allCouponsProvider);
  final selectedCategory = ref.watch(selectedCategoryProvider);
  final searchQuery = ref.watch(searchQueryProvider).toLowerCase();

  return couponsAsync.when(
    data: (coupons) {
      return coupons.where((coupon) {
        final matchesCategory = selectedCategory == null || coupon.category == selectedCategory;
        final matchesSearch = searchQuery.isEmpty || 
            coupon.title.toLowerCase().contains(searchQuery) ||
            coupon.storeName.toLowerCase().contains(searchQuery) ||
            coupon.code.toLowerCase().contains(searchQuery);
        
        return matchesCategory && matchesSearch;
      }).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// Provider para obtener un cupón por ID
final couponByIdProvider = Provider.family<CouponEntity?, String>((ref, id) {
  final couponsAsync = ref.watch(allCouponsProvider);
  return couponsAsync.when(
    data: (coupons) => coupons.firstWhere((c) => c.id == id, orElse: () => coupons.first),
    loading: () => null,
    error: (_, __) => null,
  );
});
