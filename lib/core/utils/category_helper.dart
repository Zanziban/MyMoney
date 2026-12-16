import 'package:flutter/material.dart';

class CategoryHelper {
  static const List<String> expenseCategories = [
    'Makan',
    'Transport',
    'Belanja',
    'Tagihan',
    'Hiburan',
    'Lainnya',
  ];

  static const List<String> allCategories = [
    'Makan',
    'Transport',
    'Belanja',
    'Tagihan',
    'Hiburan',
    'Gaji',
    'Lainnya',
  ];

  static IconData iconFor(String category) {
    switch (category) {
      case 'Makan':
        return Icons.restaurant_rounded;
      case 'Transport':
        return Icons.directions_car_rounded;
      case 'Belanja':
        return Icons.shopping_bag_rounded;
      case 'Tagihan':
        return Icons.receipt_rounded;
      case 'Hiburan':
        return Icons.movie_rounded;
      case 'Gaji':
        return Icons.payments_rounded;
      case 'Transfer':
        return Icons.swap_horiz_rounded;
      default:
        return Icons.category_rounded;
    }
  }
}
