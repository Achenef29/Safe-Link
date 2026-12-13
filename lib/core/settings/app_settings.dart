import 'package:flutter/material.dart';

/// App-wide user preferences. Held in memory only for this demonstration, so
/// they reset when the app restarts.
class AppSettings extends ChangeNotifier {
  AppSettings._();

  static final AppSettings instance = AppSettings._();

  static const double minTextScale = 0.85;
  static const double maxTextScale = 1.5;

  ThemeMode _themeMode = ThemeMode.light;
  double _textScale = 1.0;
  bool _discreetNotifications = true;

  ThemeMode get themeMode => _themeMode;
  set themeMode(ThemeMode value) {
    if (value == _themeMode) return;
    _themeMode = value;
    notifyListeners();
  }

  double get textScale => _textScale;
  set textScale(double value) {
    final clamped = value.clamp(minTextScale, maxTextScale).toDouble();
    if (clamped == _textScale) return;
    _textScale = clamped;
    notifyListeners();
  }

  bool get discreetNotifications => _discreetNotifications;
  set discreetNotifications(bool value) {
    if (value == _discreetNotifications) return;
    _discreetNotifications = value;
    notifyListeners();
  }
}
