import 'package:flutter/material.dart';
import '../theme.dart';

class AdminStatCard extends StatelessWidget {
  final String label;
  final String value;
  final String? trend;
  final Color? trendColor;
  final IconData? icon;
  final Color? accentColor;

  const AdminStatCard({
    super.key,
    required this.label,
    required this.value,
    this.trend,
    this.trendColor,
    this.icon,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppDecorations.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: AppTextStyles.statLabel),
              if (icon != null)
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: (accentColor ?? AppColors.primaryMain).withOpacity(0.1),
                    borderRadius: AppRadius.smBorderRadius,
                  ),
                  child: Icon(icon, size: 16,
                      color: accentColor ?? AppColors.primaryMain),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: AppTextStyles.statValue),
          if (trend != null) ...[
            const SizedBox(height: 4),
            Text(trend!,
                style: AppTextStyles.statTrend.copyWith(
                    color: trendColor ?? AppColors.successMain)),
          ],
        ],
      ),
    );
  }
}