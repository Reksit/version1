import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

enum ToastType { success, error, info, warning }

class ToastProvider with ChangeNotifier {
  static GlobalKey<ScaffoldMessengerState>? _scaffoldMessengerKey;
  
  static void initialize(GlobalKey<ScaffoldMessengerState> key) {
    _scaffoldMessengerKey = key;
  }

  void showToast(String message, ToastType type) {
    Color backgroundColor;
    IconData icon;
    
    switch (type) {
      case ToastType.success:
        backgroundColor = const Color(0xFF10B981);
        icon = Icons.check_circle;
        break;
      case ToastType.error:
        backgroundColor = const Color(0xFFEF4444);
        icon = Icons.error;
        break;
      case ToastType.warning:
        backgroundColor = const Color(0xFFF59E0B);
        icon = Icons.warning;
        break;
      case ToastType.info:
        backgroundColor = const Color(0xFF3B82F6);
        icon = Icons.info;
        break;
    }
    
    _scaffoldMessengerKey?.currentState?.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: backgroundColor,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
  
  void showSuccess(String message) => showToast(message, ToastType.success);
  void showError(String message) => showToast(message, ToastType.error);
  void showInfo(String message) => showToast(message, ToastType.info);
  void showWarning(String message) => showToast(message, ToastType.warning);
}