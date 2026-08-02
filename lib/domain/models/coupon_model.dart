import 'package:hive/hive.dart';

part 'coupon_model.g.dart';

@HiveType(typeId: 0)
class CouponModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String storeName;

  @HiveField(3)
  final double discountPercentage;

  @HiveField(4)
  final String code;

  @HiveField(5)
  final double originalPrice;

  @HiveField(6)
  final double discountedPrice;

  @HiveField(7)
  final DateTime expirationDate;

  @HiveField(8)
  final String imagePath;

  @HiveField(9)
  final bool isOfflineAvailable;

  @HiveField(10)
  final bool? isScanned;

  CouponModel({
    required this.id,
    required this.title,
    required this.storeName,
    required this.discountPercentage,
    required this.code,
    required this.originalPrice,
    required this.discountedPrice,
    required this.expirationDate,
    required this.imagePath,
    this.isOfflineAvailable = true,
    this.isScanned = false,
  });
}
