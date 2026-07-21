import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/application/core/theme/colors.dart';

enum AlertType { success, error, warning, info }

class AlertData {
  final String title;
  final String subtitle;
  final AlertType type;
  final bool isVisible;

  AlertData({
    required this.title,
    required this.subtitle,
    required this.type,
    this.isVisible = false,
  });
}

class DropdownAlertController {
  static final ValueNotifier<AlertData> notifier = ValueNotifier(
    AlertData(title: '', subtitle: '', type: AlertType.info),
  );

  static Timer? _timer;

  static void show({
    required String title,
    required String subtitle,
    required AlertType type,
    Duration duration = const Duration(seconds: 3),
  }) {
    notifier.value = AlertData(
      title: title,
      subtitle: subtitle,
      type: type,
      isVisible: true,
    );

    _timer?.cancel();
    _timer = Timer(duration, () {
      hide();
    });
  }

  static void hide() {
    notifier.value = AlertData(
      title: notifier.value.title,
      subtitle: notifier.value.subtitle,
      type: notifier.value.type,
      isVisible: false,
    );
  }
}

class DropdownAlert extends StatefulWidget {
  const DropdownAlert({super.key});

  @override
  State<DropdownAlert> createState() => _DropdownAlertState();
}

class _DropdownAlertState extends State<DropdownAlert>
    with SingleTickerProviderStateMixin {
  AlertData _currentData = DropdownAlertController.notifier.value;

  @override
  void initState() {
    super.initState();
    DropdownAlertController.notifier.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    DropdownAlertController.notifier.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    final newData = DropdownAlertController.notifier.value;
    setState(() {
      _currentData = newData;
    });
  }

  Color _getBackgroundColor(AlertType type) {
    switch (type) {
      case AlertType.success:
        return ColorResources.mintGreen;
      case AlertType.error:
        return ColorResources.red;
      case AlertType.warning:
        return ColorResources.amber;
      case AlertType.info:
        return ColorResources.lemonYellow;
    }
  }

  IconData _getIcon(AlertType type) {
    switch (type) {
      case AlertType.success:
        return Icons.check_circle_outline;
      case AlertType.error:
        return Icons.error_outline;
      case AlertType.warning:
        return Icons.warning_amber_rounded;
      case AlertType.info:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = _getBackgroundColor(_currentData.type);

    return AnimatedPositioned(
      duration: const Duration(milliseconds: 400),
      curve: Curves.fastLinearToSlowEaseIn,
      top: _currentData.isVisible ? 0 : -200,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: GestureDetector(
          onVerticalDragUpdate: (details) {
            if (details.primaryDelta! < -5) {
              DropdownAlertController.hide();
            }
          },
          onTap: () {
            DropdownAlertController.hide();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: backgroundColor.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          _getIcon(_currentData.type),
                          color: Colors.white,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_currentData.title.isNotEmpty)
                                Text(
                                  _currentData.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              if (_currentData.title.isNotEmpty &&
                                  _currentData.subtitle.isNotEmpty)
                                const SizedBox(height: 4),
                              if (_currentData.subtitle.isNotEmpty)
                                Text(
                                  _currentData.subtitle,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
