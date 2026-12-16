import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_colors.dart';
import 'glass_container.dart';

class MonthSelectorPill extends StatelessWidget {
  final DateTime selectedMonth;
  final ValueChanged<DateTime> onMonthChanged;

  const MonthSelectorPill({
    super.key,
    required this.selectedMonth,
    required this.onMonthChanged,
  });

  static final DateFormat _monthFormatter = DateFormat('MMMM yyyy', 'id_ID');

  @override
  Widget build(BuildContext context) {
    final label = _monthFormatter.format(selectedMonth);
    final capitalized =
        label.isEmpty ? label : '${label[0].toUpperCase()}${label.substring(1)}';

    return GlassContainer(
      borderRadius: 999,
      useBlur: false,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.chevron_left_rounded,
                color: AppColors.onSurface),
            onPressed: () => onMonthChanged(
              DateTime(selectedMonth.year, selectedMonth.month - 1, 1),
            ),
          ),
          Flexible(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                capitalized,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.chevron_right_rounded,
                color: AppColors.onSurface),
            onPressed: () => onMonthChanged(
              DateTime(selectedMonth.year, selectedMonth.month + 1, 1),
            ),
          ),
        ],
      ),
    );
  }
}
