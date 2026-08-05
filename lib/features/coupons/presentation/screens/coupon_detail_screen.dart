import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/coupon_providers.dart';
import '../../../../domain/entities/coupon_entity.dart';
import '../../../../domain/models/coupon_model.dart';
import 'package:share_plus/share_plus.dart';

class CouponDetailScreen extends ConsumerStatefulWidget {
  final String couponId;

  const CouponDetailScreen({super.key, required this.couponId});

  @override
  ConsumerState<CouponDetailScreen> createState() => _CouponDetailScreenState();
}

class _CouponDetailScreenState extends ConsumerState<CouponDetailScreen> {
  late Timer _timer;
  late Duration _remainingTime;
  final Box<CouponModel> _favoritesBox = Hive.box<CouponModel>('favorite_coupons');

  @override
  void initState() {
    super.initState();
    // Iniciar con un tiempo mock de 2 horas para el countdown
    _remainingTime = const Duration(hours: 2, minutes: 45, seconds: 12);
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTime.inSeconds > 0) {
        if (mounted) {
          setState(() {
            _remainingTime = _remainingTime - const Duration(seconds: 1);
          });
        }
      } else {
        _timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$hours : $minutes : $seconds";
  }

  void _toggleFavorite(CouponEntity coupon) {
    final isFavorite = _favoritesBox.containsKey(coupon.id);
    if (isFavorite) {
      _favoritesBox.delete(coupon.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Eliminado de favoritos')),
      );
    } else {
      final model = CouponModel(
        id: coupon.id,
        title: coupon.title,
        storeName: coupon.storeName,
        discountPercentage: coupon.discountType == 'percentage' ? coupon.discountValue : 0,
        code: coupon.code,
        originalPrice: coupon.originalPrice,
        discountedPrice: coupon.discountedPrice,
        expirationDate: coupon.validUntil,
        imagePath: coupon.imageUrl,
      );
      _favoritesBox.put(coupon.id, model);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Guardado en Cartera Offline')),
      );
    }
    if (mounted) setState(() {});
  }

  void _showRedeemDialog(CouponEntity coupon) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "¡Cupón Activado!",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                "Muestra este código al cajero para aplicar tu descuento.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              // Simulación de Código QR / Barras
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.qr_code_2, size: 150),
              ),
              const SizedBox(height: 16),
              Text(
                coupon.code,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 4),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Listo"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final coupon = ref.watch(couponByIdProvider(widget.couponId));
    final allCouponsAsync = ref.watch(allCouponsProvider);

    if (coupon == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final bool isFavorite = _favoritesBox.containsKey(coupon.id);

    // Filtrar ofertas similares por categoría (excluyendo el actual)
    final List<CouponEntity> similarOffers = allCouponsAsync.maybeWhen(
      data: (list) => list.where((c) => c.category == coupon.category && c.id != coupon.id).toList(),
      orElse: () => [],
    );

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Image Section
            Stack(
              children: [
                Hero(
                  tag: 'coupon_${coupon.id}',
                  child: Container(
                    height: 300,
                    width: double.infinity,
                    color: Colors.grey[200],
                    child: Image.network(
                      coupon.imageUrl,
                      width: double.infinity,
                      height: 300,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Center(
                        child: Icon(Icons.image_not_supported, size: 50, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 40,
                  left: 16,
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black),
                      onPressed: () => context.pop(),
                    ),
                  ),
                ),
                Positioned(
                  top: 40,
                  right: 16,
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.white,
                        child: IconButton(
                          icon: const Icon(Icons.share, color: Colors.black),
                          onPressed: () {
                            // ignore: deprecated_member_use
                            Share.share(
                              "¡Mira esta oferta en CuponRD!: ${coupon.title} en ${coupon.storeName} - Código: ${coupon.code}",
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      CircleAvatar(
                        backgroundColor: Colors.white,
                        child: IconButton(
                          icon: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite ? Colors.red : Colors.black,
                          ),
                          onPressed: () => _toggleFavorite(coupon),
                        ),
                      ),
                    ],
                  ),
                ),
                // Badge Flotante
                Positioned(
                  bottom: 20,
                  left: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "${coupon.discountLabel} OFF",
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Store & Title Info
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.restaurant, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            coupon.storeName,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 14),
                              const Text(" 4.8 (120+) • ", style: TextStyle(fontSize: 12)),
                              Text("Abierto", style: TextStyle(fontSize: 12, color: Colors.green[700], fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    coupon.title,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Row(
                    children: [
                      Icon(Icons.location_on, size: 14, color: Colors.grey),
                      SizedBox(width: 4),
                      Text("Av. Winston Churchill, Santo Domingo", style: TextStyle(color: Colors.grey, fontSize: 13)),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Countdown & Progress
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.orange[200]!),
                    ),
                    child: Column(
                      children: [
                        const Text("LA OFERTA TERMINA EN:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.orange)),
                        const SizedBox(height: 8),
                        Text(
                          _formatDuration(_remainingTime),
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87, letterSpacing: 2),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("65 de 100 cupones usados", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                            Text("35 restantes", style: TextStyle(fontSize: 12, color: Colors.red[700], fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: 0.65,
                            minHeight: 8,
                            backgroundColor: Colors.grey[200],
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Prices
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Precio Original", style: TextStyle(color: Colors.grey, fontSize: 12)),
                            Text(
                              "RD\$ ${NumberFormat('#,###').format(coupon.originalPrice)}",
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 18,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 20),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Con CuponRD", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12)),
                            Text(
                              "RD\$ ${NumberFormat('#,###').format(coupon.discountedPrice)}",
                              style: const TextStyle(color: Colors.red, fontSize: 30, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.green[50],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            "Ahorras ${coupon.discountLabel}", 
                            style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.bold, fontSize: 14)
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Offer Details
                  const Text("Detalles de la oferta", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  _buildDetailItem("Válido para consumo en el local y delivery."),
                  _buildDetailItem("No acumulable con otras promociones."),
                  _buildDetailItem("Válido de Lunes a Jueves."),
                  _buildDetailItem("Incluye ITBIS."),

                  const SizedBox(height: 32),

                  // Coupon Code Section
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Column(
                      children: [
                        const Text("CÓDIGO DEL CUPÓN", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.orange, style: BorderStyle.solid),
                          ),
                          child: Text(
                            coupon.code,
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 5),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextButton.icon(
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: coupon.code));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('¡Código copiado al portapapeles!')),
                            );
                          },
                          icon: const Icon(Icons.copy, size: 18),
                          label: const Text("Copiar código"),
                        ),
                        const Divider(),
                        Text(
                          "Válido hasta: ${DateFormat('dd MMM yyyy').format(coupon.validUntil)}",
                          style: const TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // How to use
                  const Text("¿Cómo usar este cupón?", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  _buildStepItem(1, "Copia el código o presiona 'Redimir'"),
                  _buildStepItem(2, "Visita el establecimiento físico"),
                  _buildStepItem(3, "Muestra el código al pagar"),

                  const SizedBox(height: 32),

                  // Similar Offers
                  if (similarOffers.isNotEmpty) ...[
                    const Text("Ofertas similares", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 220,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: similarOffers.length,
                        itemBuilder: (context, index) => _buildSimilarOfferCard(similarOffers[index]),
                      ),
                    ),
                  ],
                  const SizedBox(height: 100), // Space for bottom button
                ],
              ),
            ),
          ],
        ),
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black.withAlpha(25), blurRadius: 10, offset: const Offset(0, -2)),
          ],
        ),
        child: SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton(
            onPressed: () => _showRedeemDialog(coupon),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange[800],
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("REDIMIR AHORA", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(color: Colors.black87))),
        ],
      ),
    );
  }

  Widget _buildStepItem(int step, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: Colors.orange,
            child: Text(step.toString(), style: const TextStyle(color: Colors.white, fontSize: 12)),
          ),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(color: Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildSimilarOfferCard(CouponEntity offer) {
    return GestureDetector(
      onTap: () => context.push('/coupon/${offer.id}'),
      child: Container(
        width: 180,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey[200]!),
          boxShadow: [
            BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 10),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: Container(
                height: 100,
                width: double.infinity,
                color: Colors.grey[200],
                child: Image.network(
                  offer.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const Center(
                    child: Icon(Icons.image_not_supported, color: Colors.grey),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    offer.storeName,
                    style: TextStyle(color: Colors.grey[600], fontSize: 11, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    offer.title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "RD\$ ${NumberFormat('#,###').format(offer.discountedPrice)}",
                    style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
