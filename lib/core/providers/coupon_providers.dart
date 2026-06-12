import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/coupon_entity.dart';
import '../../domain/entities/category_entity.dart';
import 'package:flutter/material.dart';

// Mock data - Cupones
final _mockCoupons = [
  CouponEntity(
    id: '1',
    title: '50% en Pizza Familiar',
    description: 'Descuento en cualquier pizza familiar',
    discountType: 'percentage',
    discountValue: 50,
    code: 'PIZZA50',
    validFrom: DateTime.now(),
    validUntil: DateTime.now().add(const Duration(days: 5)),
    imageUrl: 'https://via.placeholder.com/300x150?text=Pizza',
    storeName: 'Domino\'s Pizza',
    category: 'Alimentos',
    terms: 'Válido solo con compra mínima de RD\$ 500',
    isFavorite: false,
    isRedeemed: false,
    createdAt: DateTime.now(),
  ),
  CouponEntity(
    id: '2',
    title: 'RD\$ 200 en Ropa',
    description: 'Descuento fijo en tienda',
    discountType: 'fixed',
    discountValue: 200,
    code: 'ROPA200',
    validFrom: DateTime.now(),
    validUntil: DateTime.now().add(const Duration(days: 10)),
    imageUrl: 'https://via.placeholder.com/300x150?text=Ropa',
    storeName: 'Fashion Store',
    category: 'Ropa',
    terms: 'Aplicable a todas las prendas',
    isFavorite: false,
    isRedeemed: false,
    createdAt: DateTime.now(),
  ),
  CouponEntity(
    id: '3',
    title: '30% en Electrónica',
    description: 'Gran descuento en gadgets y accesorios',
    discountType: 'percentage',
    discountValue: 30,
    code: 'TECH30',
    validFrom: DateTime.now(),
    validUntil: DateTime.now().add(const Duration(days: 7)),
    imageUrl: 'https://via.placeholder.com/300x150?text=Tech',
    storeName: 'Tech World',
    category: 'Tecnología',
    terms: 'No acumulable con otras promociones',
    isFavorite: false,
    isRedeemed: false,
    createdAt: DateTime.now(),
  ),
  CouponEntity(
    id: '4',
    title: '2x1 en Café',
    description: 'Compra uno y lleva dos',
    discountType: 'percentage',
    discountValue: 100,
    code: 'CAFE2X1',
    validFrom: DateTime.now(),
    validUntil: DateTime.now().add(const Duration(days: 3)),
    imageUrl: 'https://via.placeholder.com/300x150?text=Cafe',
    storeName: 'Café Dominicano',
    category: 'Alimentos',
    terms: 'Solo para bebidas calientes',
    isFavorite: false,
    isRedeemed: false,
    createdAt: DateTime.now(),
  ),
  CouponEntity(
    id: '5',
    title: '25% en Gimnasio',
    description: 'Membresía con descuento',
    discountType: 'percentage',
    discountValue: 25,
    code: 'GYM25',
    validFrom: DateTime.now(),
    validUntil: DateTime.now().add(const Duration(days: 15)),
    imageUrl: 'https://via.placeholder.com/300x150?text=Gym',
    storeName: 'FitLife Gym',
    category: 'Salud',
    terms: 'Válido por 3 meses',
    isFavorite: false,
    isRedeemed: false,
    createdAt: DateTime.now(),
  ),
];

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

// Provider de todos los cupones
final allCouponsProvider = Provider<List<CouponEntity>>((ref) {
  return _mockCoupons;
});

// Provider de flash deals (cupones con descuento > 40%)
final flashDealsProvider = Provider<List<CouponEntity>>((ref) {
  final coupons = ref.watch(allCouponsProvider);
  return coupons
      .where((coupon) =>
          coupon.discountType == 'percentage' && coupon.discountValue > 40)
      .toList();
});

// Provider de cupones destacados
final featuredCouponsProvider = Provider<List<CouponEntity>>((ref) {
  final coupons = ref.watch(allCouponsProvider);
  return coupons.take(4).toList();
});

// Provider de categoría seleccionada
final selectedCategoryProvider = StateProvider<String?>((ref) {
  return null;
});

// Provider de cupones filtrados por categoría
final filteredCouponsProvider = Provider<List<CouponEntity>>((ref) {
  final coupons = ref.watch(allCouponsProvider);
  final selectedCategory = ref.watch(selectedCategoryProvider);

  if (selectedCategory == null) {
    return coupons;
  }

  return coupons
      .where((coupon) => coupon.category == selectedCategory)
      .toList();
});
