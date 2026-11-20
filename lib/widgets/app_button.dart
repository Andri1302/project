import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// AppButton designed according to modern mobile & web UI standards:
/// Provides clear, legible text buttons with optional leading icons,
/// ensuring high aesthetic quality and unambiguous user actions.
class AppButton extends StatelessWidget {
  final String? text;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final double? height;
  final String? tooltip;
  final double iconSize;
  final OutlinedBorder? shape;

  const AppButton({
    super.key,
    this.text,
    this.icon,
    required this.onPressed,
    this.isLoading = false,
    this.backgroundColor,
    this.textColor,
    this.width,
    this.height,
    this.tooltip,
    this.iconSize = 20,
    this.shape,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBg = backgroundColor ?? AppTheme.primaryRed;
    final effectiveFg = textColor ?? Colors.white;

    Widget childWidget;
    if (isLoading) {
      childWidget = SizedBox(
        height: 22,
        width: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          valueColor: AlwaysStoppedAnimation<Color>(effectiveFg),
        ),
      );
    } else if (icon != null && (text != null && text!.isNotEmpty)) {
      childWidget = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: iconSize, color: effectiveFg),
          const SizedBox(width: 8),
          Text(
            text!,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: effectiveFg,
              letterSpacing: 0.3,
            ),
          ),
        ],
      );
    } else if (icon != null) {
      childWidget = Icon(
        icon,
        size: iconSize,
        color: effectiveFg,
      );
    } else {
      childWidget = Text(
        text ?? '',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: effectiveFg,
          letterSpacing: 0.3,
        ),
      );
    }

    Widget button = SizedBox(
      width: width ?? double.infinity,
      height: height ?? 50,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: effectiveBg,
          foregroundColor: effectiveFg,
          elevation: 1.5,
          shadowColor: effectiveBg.withOpacity(0.3),
          shape: shape ??
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        child: Center(child: childWidget),
      ),
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(
        message: tooltip!,
        child: button,
      );
    }

    return button;
  }
}
