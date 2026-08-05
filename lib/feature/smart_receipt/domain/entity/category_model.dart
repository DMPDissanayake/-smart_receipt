import 'package:flutter/material.dart';

/// A model representing a financial category (income or expense).
class Category {
  final String name;
  final IconData icon;
  final Color color;
  final String description;

  const Category({
    required this.name,
    required this.icon,
    required this.color,
    required this.description,
  });
}
