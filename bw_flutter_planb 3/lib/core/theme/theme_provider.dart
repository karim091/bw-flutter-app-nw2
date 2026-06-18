// ─────────────────────────────────────────────────────────────────
// ThemeProvider — ChangeNotifier
// Watches device clock. 07:00–20:59 = day. 21:00–06:59 = night.
// Polls every 30s to catch the transition.
// Per Flutter guide: ViewModel/Provider exposes state for UI.
// ─────────────────────────────────────────────────────────────────
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ThemeMode2 { auto, alwaysNight, alwaysDay }

class ThemeProvider extends ChangeNotifier {
  ThemeMode2 _override = ThemeMode2.auto;
  bool _isNight = false;
  Timer? _timer;

  ThemeMode2 get themeOverride => _override;
  bool get isNight => _isNight;
  ThemeMode get themeMode => _isNight ? ThemeMode.dark : ThemeMode.light;

  ThemeProvider() {
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('theme_override') ?? ThemeMode2.auto.name;
    _override = ThemeMode2.values.firstWhere(
      (e) => e.name == saved,
      orElse: () => ThemeMode2.auto,
    );
    _updateTheme();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _updateTheme());
  }

  void _updateTheme() {
    final wasNight = _isNight;
    _isNight = switch (_override) {
      ThemeMode2.alwaysNight => true,
      ThemeMode2.alwaysDay   => false,
      ThemeMode2.auto        => _clockIsNight(),
    };
    if (_isNight != wasNight) notifyListeners();
  }

  static bool _clockIsNight() {
    final h = DateTime.now().hour;
    return h >= 21 || h < 7;
  }

  Future<void> setOverride(ThemeMode2 mode) async {
    _override = mode;
    _updateTheme();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_override', mode.name);
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}