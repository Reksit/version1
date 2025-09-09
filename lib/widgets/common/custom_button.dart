import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

enum ButtonVariant { primary, secondary, ghost, danger, success, warning }

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final bool loading;
  final bool fullWidth;
  final IconData? icon;
  final double? width;
  final double? height;
  final double? borderRadius;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = ButtonVariant.primary,
    this.loading = false,
    this.fullWidth = false,
    this.icon,
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    Gradient? gradient;
    Color? backgroundColor;
    Color textColor = Colors.white;
    Color? borderColor;
    
    switch (variant) {
      case ButtonVariant.primary:
        gradient = const LinearGradient(
          colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
        );
        break;
      case ButtonVariant.secondary:
        backgroundColor = Colors.white.withOpacity(0.1);
        borderColor = Colors.white.withOpacity(0.3);
        break;
      case ButtonVariant.ghost:
        backgroundColor = Colors.transparent;
        textColor = Colors.white.withOpacity(0.8);
        break;
      case ButtonVariant.danger:
        gradient = const LinearGradient(
          colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
        );
        break;
      case ButtonVariant.success:
                gradient = const LinearGradient(
          colors: [Color(0xFF10B981), Color(0xFF059669)],
        );
        break;
      case ButtonVariant.warning:
        gradient = const LinearGradient(
          colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
        );
        break;
    }

    Widget button = SizedBox(
      width: fullWidth ? double.infinity : width,
      height: height ?? 48,
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          color: backgroundColor,
          borderRadius: BorderRadius.circular(borderRadius ?? 12),
          border: borderColor != null ? Border.all(color: borderColor) : null,
          boxShadow: variant != ButtonVariant.ghost ? [
            BoxShadow(
              color: (gradient?.colors.first ?? backgroundColor ?? Colors.transparent)
                  .withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ] : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
        onPressed: loading ? null : onPressed,
            borderRadius: BorderRadius.circular(borderRadius ?? 12),
            splashColor: Colors.white.withOpacity(0.1),
            highlightColor: Colors.white.withOpacity(0.05),
        child: loading
              ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(textColor),
                ),
              )
              )
              : Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                      Icon(icon, size: 18, color: textColor),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    text,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                ],
              ),
              ),
          ),
        ),
      ),
    );

    return button.animate()
      .fadeIn(duration: 200.ms)
      .scale(begin: const Offset(0.95, 0.95), end: const Offset(1.0, 1.0));
  }
}