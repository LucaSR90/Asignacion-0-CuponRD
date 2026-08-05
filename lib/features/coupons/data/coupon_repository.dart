import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/foundation.dart';
import '../../../domain/entities/coupon_entity.dart';
import '../../../domain/models/coupon_model.dart';
import 'dart:async';

class CouponRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Box<CouponModel> _favoritesBox = Hive.box<CouponModel>('favorite_coupons');

  CouponRepository() {
    seedDataIfNeeded();
  }

  Future<void> seedDataIfNeeded() async {
    try {
      final snapshot = await _firestore.collection('coupons').get();
      
      // Verificamos si existe el catálogo moderno. Si no, forzamos una limpieza y re-carga.
      bool needsUpdate = snapshot.docs.isEmpty;
      if (!needsUpdate) {
        // Comprobar si "Helados Bon" tiene imagen. Si no la tiene, es catálogo viejo.
        final hasModernData = snapshot.docs.any((doc) => 
          doc.data()['storeName'] == 'Helados Bon' && 
          doc.data()['imageUrl'] != null && 
          doc.data()['imageUrl'].toString().contains('unsplash')
        );
        needsUpdate = !hasModernData;
      }

      if (needsUpdate) {
        debugPrint("Sincronizando catálogo maestro de CuponRD IA...");
        final batch = _firestore.batch();

        // Limpieza total para asegurar que no queden cupones rotos del pasado
        for (var doc in snapshot.docs) {
          batch.delete(doc.reference);
        }

        final coupons = [
          {
            'title': 'Súper Dúo Mediana por RD\$ 495',
            'description': 'Mismo precio, más sabor. Disfruta de 2 pizzas medianas a un precio increíble.',
            'discountType': 'fixed',
            'discountValue': 495.0,
            'code': 'SUPERDUO',
            'validFrom': Timestamp.now(),
            'validUntil': Timestamp.fromDate(DateTime(2026, 12, 31)),
            'imageUrl': 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=800',
            'storeName': 'Papa Johns',
            'category': 'Alimentos',
            'terms': 'Válido para consumo en el local y delivery.',
            'createdAt': Timestamp.now(),
            'originalPrice': 990.0,
            'discountedPrice': 495.0,
          },
          {
            'title': '20% OFF en Hut Cheese',
            'description': 'Disfruta del borde relleno de queso más famoso con 1 ingrediente.',
            'discountType': 'percentage',
            'discountValue': 20.0,
            'code': 'HUTCHEESE20',
            'validFrom': Timestamp.now(),
            'validUntil': Timestamp.fromDate(DateTime(2026, 11, 30)),
            'imageUrl': 'https://images.unsplash.com/photo-1590947132387-155cc02f3212?w=800',
            'storeName': 'Pizza Hut',
            'category': 'Alimentos',
            'terms': 'Válido en pizzas medianas y grandes.',
            'createdAt': Timestamp.now(),
            'originalPrice': 1090.0,
            'discountedPrice': 872.0,
          },
          {
            'title': 'Combo Teriyaki 30% OFF',
            'description': 'Sabor oriental auténtico con un descuento especial en tu combo favorito.',
            'discountType': 'percentage',
            'discountValue': 30.0,
            'code': 'JADE30',
            'validFrom': Timestamp.now(),
            'validUntil': Timestamp.fromDate(DateTime(2026, 11, 30)),
            'imageUrl': 'https://images.unsplash.com/photo-1541696432-82c6da8ce7bf?w=800',
            'storeName': 'Jade Teriyaki',
            'category': 'Alimentos',
            'terms': 'Válido para delivery y pickup.',
            'createdAt': Timestamp.now(),
            'originalPrice': 640.0,
            'discountedPrice': 450.0,
          },
          {
            'title': '2x1 en Barquillas',
            'description': '¡Doble felicidad! Compra una barquilla y llévate la segunda totalmente gratis.',
            'discountType': 'percentage',
            'discountValue': 100.0,
            'code': 'BON2X1',
            'validFrom': Timestamp.now(),
            'validUntil': Timestamp.fromDate(DateTime(2026, 10, 15)),
            'imageUrl': 'https://images.unsplash.com/photo-1501443762994-82bd5dabb892?w=800',
            'storeName': 'Helados Bon',
            'category': 'Alimentos',
            'terms': 'Válido en sabores tradicionales.',
            'createdAt': Timestamp.now(),
            'originalPrice': 300.0,
            'discountedPrice': 150.0,
          },
          {
            'title': '2x1 en Taquillas los jueves',
            'description': '¡Los jueves son de cine! Ven con Altice y Caribbean Cinemas pagando solo una entrada.',
            'discountType': 'percentage',
            'discountValue': 50.0,
            'code': 'ALTICE2X1',
            'validFrom': Timestamp.now(),
            'validUntil': Timestamp.fromDate(DateTime(2026, 12, 15)),
            'imageUrl': 'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?w=800',
            'storeName': 'Altice / Caribbean Cinemas',
            'category': 'Entretenimiento',
            'terms': 'Válido para clientes Altice los días jueves.',
            'createdAt': Timestamp.now(),
            'originalPrice': 700.0,
            'discountedPrice': 350.0,
          },
          {
            'title': '25% OFF en Cuidado de la Piel',
            'description': 'Dermocosmética para tu rutina diaria con descuento especial.',
            'discountType': 'percentage',
            'discountValue': 25.0,
            'code': 'DERMA25',
            'validFrom': Timestamp.now(),
            'validUntil': Timestamp.fromDate(DateTime(2026, 12, 10)),
            'imageUrl': 'https://images.unsplash.com/photo-1556228720-195a672e8a03?w=800',
            'storeName': 'Farmax',
            'category': 'Salud',
            'terms': 'No aplica en medicamentos con receta.',
            'createdAt': Timestamp.now(),
            'originalPrice': 2000.0,
            'discountedPrice': 1500.0,
          },
          {
            'title': '15% OFF en Accesorios Apple',
            'description': 'Fundas, cargadores y más para tu iPhone o Mac seleccionados.',
            'discountType': 'percentage',
            'discountValue': 15.0,
            'code': 'APPLE15',
            'validFrom': Timestamp.now(),
            'validUntil': Timestamp.fromDate(DateTime(2026, 12, 24)),
            'imageUrl': 'https://images.unsplash.com/photo-1510557880182-3d4d3cba35a5?w=800',
            'storeName': 'iShop RD',
            'category': 'Tech',
            'terms': 'Aplica en accesorios seleccionados.',
            'createdAt': Timestamp.now(),
            'originalPrice': 1500.0,
            'discountedPrice': 1275.0,
          },
          {
            'title': '20% OFF en Prendas de Temporada',
            'description': 'Actualiza tu armario con las mejores piezas de la nueva colección de ZARA.',
            'discountType': 'percentage',
            'discountValue': 20.0,
            'code': 'ZARARD',
            'validFrom': Timestamp.now(),
            'validUntil': Timestamp.fromDate(DateTime(2026, 12, 20)),
            'imageUrl': 'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=800',
            'storeName': 'ZARA',
            'category': 'Ropa',
            'terms': 'Válido en artículos de temporada.',
            'createdAt': Timestamp.now(),
            'originalPrice': 3000.0,
            'discountedPrice': 2400.0,
          },
        ];

        for (var coupon in coupons) {
          final docRef = _firestore.collection('coupons').doc();
          batch.set(docRef, coupon);
        }

        await batch.commit();
        debugPrint("Catálogo real actualizado con éxito.");
      }
    } catch (e) {
      debugPrint("Error al sincronizar catálogo: $e");
    }
  }

  Stream<List<CouponEntity>> getCouponsStream() {
    return _firestore.collection('coupons').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return _mapToEntity(doc.id, data);
      }).toList();
    });
  }

  CouponEntity _mapToEntity(String id, Map<String, dynamic> data) {
    final imageUrl = data['imageUrl']?.toString() ?? '';
    
    // Lista de fallbacks por si Unsplash falla en algún momento
    final List<String> fallbackImages = [
      'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=800',
      'https://images.unsplash.com/photo-1541696432-82c6da8ce7bf?w=800',
      'https://images.unsplash.com/photo-1501443762994-82bd5dabb892?w=800',
    ];

    return CouponEntity(
      id: id,
      title: data['title'] ?? 'Cupón de Oferta',
      description: data['description'] ?? 'Sin descripción disponible',
      discountType: data['discountType'] ?? 'percentage',
      discountValue: (data['discountValue'] ?? 0).toDouble(),
      code: data['code'] ?? 'PROMORD',
      validFrom: (data['validFrom'] as Timestamp?)?.toDate() ?? DateTime.now(),
      validUntil: (data['validUntil'] as Timestamp?)?.toDate() ?? DateTime.now().add(const Duration(days: 7)),
      imageUrl: (imageUrl.isNotEmpty && imageUrl.contains('http')) 
          ? imageUrl 
          : fallbackImages[0],
      storeName: data['storeName'] ?? 'Establecimiento',
      category: data['category'] ?? 'General',
      terms: data['terms'] ?? 'Sujeto a términos y condiciones.',
      isFavorite: _favoritesBox.containsKey(id),
      isRedeemed: false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      originalPrice: (data['originalPrice'] ?? 0.0).toDouble(),
      discountedPrice: (data['discountedPrice'] ?? 0.0).toDouble(),
    );
  }
}
