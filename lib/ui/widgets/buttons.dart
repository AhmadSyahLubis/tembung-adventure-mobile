import 'package:flutter/material.dart';
import '../theme.dart';
import 'arcade_shapes.dart';

class ArcadePrimaryButton extends StatelessWidget {
  final String label;
  final Widget? trailing;
  final VoidCallback onPressed;
  final EdgeInsetsGeometry padding;

  const ArcadePrimaryButton({
    super.key,
    required this.label,
    this.trailing,
    required this.onPressed,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.gold,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          constraints: const BoxConstraints(minHeight: 46),
          padding: padding,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.gold),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  color: Color(0xFF17191D),
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.7,
                ),
              ),
              const SizedBox(width: 18),
              trailing ??
                  const ArcadeArrow(
                    direction: ArcadeArrowDirection.right,
                    size: 14,
                    color: Color(0xFF17191D),
                    strokeWidth: 2.2,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class ArcadeSecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const ArcadeSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xA8171A20),
      child: InkWell(
        onTap: onPressed,
        child: Container(
          constraints: const BoxConstraints(minHeight: 46),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.paper),
          ),
          child: Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: AppColors.paper,
              fontSize: 13,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.7,
            ),
          ),
        ),
      ),
    );
  }
}

class ScreenHeaderBar extends StatelessWidget {
  final String backLabel;
  final String title;
  final VoidCallback onBack;
  final Widget? trailing;

  const ScreenHeaderBar({
    super.key,
    required this.backLabel,
    required this.title,
    required this.onBack,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          TextButton(
            onPressed: onBack,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.paper,
              minimumSize: const Size(44, 44),
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ArcadeArrow(
                  direction: ArcadeArrowDirection.left,
                  size: 13,
                  color: AppColors.paper,
                  strokeWidth: 2.0,
                ),
                const SizedBox(width: 6),
                Text(
                  backLabel,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.2,
                  color: AppColors.paper,
                ),
              ),
            ),
          ),
          trailing ?? const SizedBox(width: 44),
        ],
      ),
    );
  }
}
