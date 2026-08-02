class CouponEntity {
  final String id;
  final String title;
  final String description;
  final String discountType; // 'percentage' o 'fixed'
  final double discountValue;
  final String code;
  final DateTime validFrom;
  final DateTime validUntil;
  final String imageUrl;
  final String storeName;
  final String category;
  final String terms;
  final bool isFavorite;
  final bool isRedeemed;
  final DateTime createdAt;
  final double originalPrice;
  final double discountedPrice;

  CouponEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.discountType,
    required this.discountValue,
    required this.code,
    required this.validFrom,
    required this.validUntil,
    required this.imageUrl,
    required this.storeName,
    required this.category,
    required this.terms,
    required this.isFavorite,
    required this.isRedeemed,
    required this.createdAt,
    required this.originalPrice,
    required this.discountedPrice,
  });

  String get discountLabel {
    if (discountType == 'percentage') {
      return '${discountValue.toStringAsFixed(0)}%';
    } else {
      return 'RD\$ ${discountValue.toStringAsFixed(0)}';
    }
  }

  bool get isExpired => DateTime.now().isAfter(validUntil);

  int get daysUntilExpiry => validUntil.difference(DateTime.now()).inDays.abs();
}
