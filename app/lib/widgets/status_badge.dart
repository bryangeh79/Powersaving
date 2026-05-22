import 'package:flutter/material.dart';
import 'app_colors.dart';

class StatusBadge extends StatelessWidget {
  final bool online;
  final String? labelOnline;
  final String? labelOffline;

  const StatusBadge({
    super.key,
    required this.online,
    this.labelOnline = 'Online',
    this.labelOffline = 'Offline',
  });

  @override
  Widget build(BuildContext context) {
    final color = online ? AppColors.success : AppColors.offline;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            online ? labelOnline! : labelOffline!,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
