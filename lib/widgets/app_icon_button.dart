import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

enum AppIconButtonStyle {
  filled,
  outlined,
  tonal,
  floating,
}

/// A modern, icon-only action button strictly following the design rule:
/// "Gunakan LOGO/IKON SAJA untuk semua navigasi dan tombol aksi (tanpa teks redundan)".
class AppIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color? backgroundColor;
  final Color? iconColor;
  final double size;
  final double iconSize;
  final double borderRadius;
  final bool isCircle;
  final bool isLoading;
  final AppIconButtonStyle style;
  final double elevation;

  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.backgroundColor,
    this.iconColor,
    this.size = 52,
    this.iconSize = 24,
    this.borderRadius = 14,
    this.isCircle = false,
    this.isLoading = false,
    this.style = AppIconButtonStyle.filled,
    this.elevation = 2,
  });

  const AppIconButton.circle({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.backgroundColor,
    this.iconColor,
    this.size = 54,
    this.iconSize = 24,
    this.borderRadius = 27,
    this.isCircle = true,
    this.isLoading = false,
    this.style = AppIconButtonStyle.filled,
    this.elevation = 3,
  });

  const AppIconButton.outlined({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.backgroundColor = Colors.transparent,
    this.iconColor,
    this.size = 50,
    this.iconSize = 22,
    this.borderRadius = 14,
    this.isCircle = false,
    this.isLoading = false,
    this.style = AppIconButtonStyle.outlined,
    this.elevation = 0,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBgColor = backgroundColor ??
        (style == AppIconButtonStyle.outlined
            ? Colors.transparent
            : AppTheme.primaryRed);

    final effectiveIconColor = iconColor ??
        (style == AppIconButtonStyle.outlined
            ? AppTheme.primaryRed
            : Colors.white);

    Widget buttonContent = SizedBox(
      width: size,
      height: size,
      child: Material(
        color: effectiveBgColor,
        elevation: onPressed == null ? 0 : elevation,
        shadowColor: effectiveBgColor.withOpacity(0.35),
        shape: isCircle
            ? const CircleBorder()
            : RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
                side: style == AppIconButtonStyle.outlined
                    ? BorderSide(
                        color: iconColor ?? AppTheme.primaryRed,
                        width: 1.5,
                      )
                    : BorderSide.none,
              ),
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          customBorder: isCircle
              ? const CircleBorder()
              : RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(borderRadius),
                ),
          splashColor: effectiveIconColor.withOpacity(0.15),
          highlightColor: effectiveIconColor.withOpacity(0.08),
          child: Center(
            child: isLoading
                ? SizedBox(
                    width: iconSize * 0.85,
                    height: iconSize * 0.85,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      valueColor: AlwaysStoppedAnimation<Color>(effectiveIconColor),
                    ),
                  )
                : Icon(
                    icon,
                    size: iconSize,
                    color: onPressed == null
                        ? effectiveIconColor.withOpacity(0.4)
                        : effectiveIconColor,
                  ),
          ),
        ),
      ),
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(
        message: tooltip!,
        waitDuration: const Duration(milliseconds: 400),
        child: buttonContent,
      );
    }

    return buttonContent;
  }
}
