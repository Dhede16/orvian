import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final Color? dotColor;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.dotColor,
    this.icon,
  });

  factory StatusBadge.amber(String label, {IconData? icon}) {
    return StatusBadge(
      label: label,
      backgroundColor: const Color(0xFFFEF3C7),
      textColor: const Color(0xFF92400E),
      dotColor: const Color(0xFFD97706),
      icon: icon,
    );
  }

  factory StatusBadge.blue(String label, {IconData? icon}) {
    return StatusBadge(
      label: label,
      backgroundColor: const Color(0xFFDBEAFE),
      textColor: const Color(0xFF1E40AF),
      dotColor: const Color(0xFF2563EB),
      icon: icon,
    );
  }

  factory StatusBadge.red(String label, {IconData? icon}) {
    return StatusBadge(
      label: label,
      backgroundColor: const Color(0xFFFEE2E2),
      textColor: const Color(0xFF991B1B),
      dotColor: const Color(0xFFDC2626),
      icon: icon,
    );
  }

  factory StatusBadge.green(String label, {IconData? icon}) {
    return StatusBadge(
      label: label,
      backgroundColor: const Color(0xFFDCFCE7),
      textColor: const Color(0xFF166534),
      dotColor: const Color(0xFF16A34A),
      icon: icon,
    );
  }

  factory StatusBadge.gray(String label, {IconData? icon}) {
    return StatusBadge(
      label: label,
      backgroundColor: const Color(0xFFF1F5F9),
      textColor: const Color(0xFF475569),
      dotColor: const Color(0xFF94A3B8),
      icon: icon,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: textColor),
            const SizedBox(width: 4),
          ] else if (dotColor != null) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
