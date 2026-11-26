import 'package:flutter/material.dart';
import '../core/theme.dart';

class NewrozBackground extends StatelessWidget {
  const NewrozBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = isDark
        ? const [Color(0xFF100E10), Color(0xFF171114), Color(0xFF100E10)]
        : const [Color(0xFFFDFBFB), Color(0xFFF6EFEF), Color(0xFFFDFBFB)];

    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors,
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: Center(
              child: Opacity(
                opacity: isDark ? 0.045 : 0.038,
                child: Container(
                  width: 290,
                  height: 290,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.emerald, width: 12),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.local_fire_department,
                      size: 165,
                      color: AppColors.emerald,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
