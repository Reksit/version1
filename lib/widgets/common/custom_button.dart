import 'package:flutter/material.dart';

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
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;
    Color? borderColor;
    
    switch (variant) {
      case ButtonVariant.primary:
        backgroundColor = const Color(0xFF3B82F6);
        textColor = Colors.white;
        break;
      case ButtonVariant.secondary:
        backgroundColor = Colors.white.withOpacity(0.1);
        textColor = Colors.white;
        borderColor = Colors.white.withOpacity(0.3);
        break;
      case ButtonVariant.ghost:
        backgroundColor = Colors.transparent;
        textColor = Colors.white.withOpacity(0.8);
        break;
      case ButtonVariant.danger:
        backgroundColor = const Color(0xFFEF4444);
        textColor = Colors.white;
        break;
      case ButtonVariant.success:
        backgroundColor = const Color(0xFF10B981);
        textColor = Colors.white;
        break;
      case ButtonVariant.warning:
        backgroundColor = const Color(0xFFF59E0B);
        textColor = Colors.white;
        break;
    }

    return SizedBox(
      width: fullWidth ? double.infinity : width,
      height: height ?? 48,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          side: borderColor != null ? BorderSide(color: borderColor) : null,
          elevation: variant == ButtonVariant.ghost ? 0 : 8,
          shadowColor: backgroundColor.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
        child: loading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(textColor),
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18),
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
    );
  }
}