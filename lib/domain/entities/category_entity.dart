import 'package:flutter/material.dart';

class CategoryEntity {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final int couponCount;

  CategoryEntity({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.couponCount,
  });
}
