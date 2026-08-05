import 'package:flutter/material.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entity/category_model.dart';

class AppCategories {
  AppCategories._();

  static final List<Category> incomeCategories = [
    const Category(
      name: 'Salary / Wages',
      icon: Icons.payments_rounded,
      color: Color(0xFF10B981),
      description: 'Emerald Green (Primary income)',
    ),
    const Category(
      name: 'Business / Freelance',
      icon: Icons.work_rounded,
      color: Color(0xFF0D9488),
      description: 'Teal Green',
    ),
    const Category(
      name: 'Investments / Dividends',
      icon: Icons.trending_up_rounded,
      color: Color(0xFF059669),
      description: 'Deep Forest Green',
    ),
    const Category(
      name: 'Gifts / Allowance',
      icon: Icons.card_giftcard_rounded,
      color: Color(0xFF34D399),
      description: 'Mint Green',
    ),
    const Category(
      name: 'Other Income',
      icon: Icons.account_balance_wallet_rounded,
      color: Color(0xFF14B8A6),
      description: 'Aqua Green',
    ),
  ];

  static final List<Category> expenseCategories = [
    const Category(
      name: 'Groceries / Supermarket',
      icon: Icons.shopping_cart_rounded,
      color: Color(0xFFF59E0B),
      description: 'Amber / Orange',
    ),
    const Category(
      name: 'Dining & Food',
      icon: Icons.restaurant_rounded,
      color: Color(0xFFEF4444),
      description: 'Crimson Red',
    ),
    const Category(
      name: 'Transportation & Fuel',
      icon: Icons.directions_car_rounded,
      color: Color(0xFF3B82F6),
      description: 'Electric Blue',
    ),
    const Category(
      name: 'Bills & Utilities',
      icon: Icons.receipt_long_rounded,
      color: Color(0xFF6366F1),
      description: 'Indigo / Slate',
    ),
    const Category(
      name: 'Shopping & Clothing',
      icon: Icons.shopping_bag_rounded,
      color: Color(0xFFEC4899),
      description: 'Pink',
    ),
    const Category(
      name: 'Entertainment & Leisure',
      icon: Icons.movie_rounded,
      color: Color(0xFF8B5CF6),
      description: 'Soft Purple',
    ),
    const Category(
      name: 'Health & Medical',
      icon: Icons.medical_services_rounded,
      color: Color(0xFF06B6D4),
      description: 'Cyan',
    ),
    const Category(
      name: 'Travel & Holidays',
      icon: Icons.flight_takeoff_rounded,
      color: Color(0xFF14B8A6),
      description: 'Teal',
    ),
    // ... (and so on for the rest of the categories)
  ];
}
