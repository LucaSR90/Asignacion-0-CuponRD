import 'package:flutter/material.dart';

class CouponDetailScreen extends StatelessWidget {
  final String couponId;

  const CouponDetailScreen({Key? key, required this.couponId})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del Cupón')),
      body: Center(
        child: Text(
          'Coupon Detail: $couponId',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
    );
  }
}
