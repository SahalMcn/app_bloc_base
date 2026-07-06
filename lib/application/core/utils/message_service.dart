import 'dart:ui';
import 'package:flutter_application_1/application/core/theme/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/application/core/theme/colors.dart';
import 'package:flutter_application_1/domain/core/di/local_notification_serveice.dart';
import 'package:flutter_application_1/presentation/core/widgets/dropdown_alert.dart';

enum MessageType { success, error, warning, info }

enum MessageDisplayType { snackbar, dropdown, notification }

class MessageService {
  static const Duration _defaultDuration = Duration(seconds: 3);

  /// Show message with automatic type selection based on content
  static void showMessage({
    required BuildContext context,
    required String message,
    MessageType type = MessageType.info,
    MessageDisplayType displayType = MessageDisplayType.snackbar,
    String? title,
    Duration? duration,
  }) {
    switch (displayType) {
      case MessageDisplayType.snackbar:
        _showSnackBar(context, message, type, duration);
        break;
      case MessageDisplayType.dropdown:
        _showDropdownAlert(message, type, title);
        break;
      case MessageDisplayType.notification:
        _showLocalNotification(title ?? 'Notification', message, type);
        break;
    }
  }

  /// Show success message
  static void showSuccess({
    required BuildContext context,
    required String message,
    MessageDisplayType displayType = MessageDisplayType.snackbar,
    String? title,
  }) {
    showMessage(
      context: context,
      message: message,
      type: MessageType.success,
      displayType: displayType,
      title: title ?? 'Success',
    );
  }

  /// Show error message
  static void showError({
    required BuildContext context,
    required String message,
    MessageDisplayType displayType = MessageDisplayType.dropdown,
    String? title,
  }) {
    showMessage(
      context: context,
      message: message,
      type: MessageType.error,
      displayType: displayType,
      title: title ?? 'Error',
    );
  }

  /// Show warning message
  static void showWarning({
    required BuildContext context,
    required String message,
    MessageDisplayType displayType = MessageDisplayType.snackbar,
    String? title,
  }) {
    showMessage(
      context: context,
      message: message,
      type: MessageType.warning,
      displayType: displayType,
      title: title ?? 'Warning',
    );
  }

  /// Show info message
  static void showInfo({
    required BuildContext context,
    required String message,
    MessageDisplayType displayType = MessageDisplayType.snackbar,
    String? title,
  }) {
    showMessage(
      context: context,
      message: message,
      type: MessageType.info,
      displayType: displayType,
      title: title ?? 'Info',
    );
  }

  /// Show validation error message
  static void showValidationError({
    required BuildContext context,
    required String fieldName,
    MessageDisplayType displayType = MessageDisplayType.snackbar,
  }) {
    showError(
      context: context,
      message: '$fieldName is required',
      displayType: displayType,
    );
  }

  /// Show API error message with fallback
  static void showApiError({
    required BuildContext context,
    String? errorMessage,
    String fallback = 'An error occurred',
    MessageDisplayType displayType = MessageDisplayType.dropdown,
  }) {
    showError(
      context: context,
      message: errorMessage ?? fallback,
      displayType: displayType,
    );
  }

  /// Show network error with retry option
  static void showNetworkError({
    required BuildContext context,
    String? errorMessage,
    VoidCallback? onRetry,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.wifi_off, color: ColorResources.red, size: 24),
            SizedBox(width: 12),
            Text('Connection Error'),
          ],
        ),
        content: Text(
          errorMessage ??
              'Connection timed out. Please check your internet connection and try again.',
          style: TextStyle().montserrat.s14.montserrat,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle().montserrat.montserrat.copyWith(
                color: Colors.grey,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onRetry?.call();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorResources.darkPurple,
            ),
            child: Text('Retry'),
          ),
        ],
      ),
    );
  }

  /// Show success message for operations
  static void showOperationSuccess({
    required BuildContext context,
    required String operation,
    MessageDisplayType displayType = MessageDisplayType.snackbar,
  }) {
    showSuccess(
      context: context,
      message: '$operation completed successfully',
      displayType: displayType,
    );
  }

  /// Show progress notification (for long-running operations)
  static void showProgressNotification({
    required String title,
    required String body,
    required int progress,
    required int total,
  }) {
    try {
      LocalNotification.showProgressNotification(
        title: title,
        body: body,
        progress: progress,
        total: total,
      );
    } catch (e) {
      debugPrint('Error showing progress notification: $e');
    }
  }

  /// Show local notification (system notification)
  static void showLocalNotification({
    required String title,
    required String body,
    MessageType type = MessageType.info,
  }) {
    try {
      LocalNotification.showNotification(title: title, body: body);
    } catch (e) {
      debugPrint('Error showing local notification: $e');
    }
  }

  static void _showLocalNotification(
    String title,
    String message,
    MessageType type,
  ) {
    showLocalNotification(title: title, body: message, type: type);
  }

  // Private methods

  static void _showSnackBar(
    BuildContext context,
    String message,
    MessageType type,
    Duration? duration,
  ) {
    Color backgroundColor;
    switch (type) {
      case MessageType.success:
        backgroundColor = ColorResources.mintGreen;
        break;
      case MessageType.error:
        backgroundColor = ColorResources.red;
        break;
      case MessageType.warning:
        backgroundColor = ColorResources.orange;
        break;
      case MessageType.info:
        backgroundColor = ColorResources.darkPurple;
        break;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        behavior: SnackBarBehavior.floating,
        duration: duration ?? _defaultDuration,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: backgroundColor.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static void _showDropdownAlert(
    String message,
    MessageType type,
    String? title,
  ) {
    AlertType alertType;
    switch (type) {
      case MessageType.success:
        alertType = AlertType.success;
        break;
      case MessageType.error:
        alertType = AlertType.error;
        break;
      case MessageType.warning:
        alertType = AlertType.warning;
        break;
      case MessageType.info:
        alertType = AlertType.info;
        break;
    }

    DropdownAlertController.show(
      title: title ?? '',
      subtitle: message,
      type: alertType,
    );
  }

  /// Clear all active messages
  static void clearAllMessages(BuildContext context) {
    ScaffoldMessenger.of(context).clearSnackBars();
  }
}
