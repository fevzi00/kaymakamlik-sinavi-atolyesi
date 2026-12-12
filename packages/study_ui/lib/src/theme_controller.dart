import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends ChangeNotifier {
  ThemeController({this.storageKey = preferenceKey});
  final String storageKey;
  ThemeMode mode = ThemeMode.system;
  bool vibrant = false;
  String nextLabel(Brightness current) => vibrant
      ? 'Açık temaya geç'
      : current == Brightness.dark
      ? 'Canlı temaya geç'
      : 'Koyu temaya geç';
  bool busy = false;
  bool _disposed = false;
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  static const preferenceKey = 'appearance.theme.v1';
  Future<void> load() async {
    final saved = (await SharedPreferences.getInstance()).getString(storageKey);
    vibrant = saved == 'vibrant';
    mode = saved == 'dark'
        ? ThemeMode.dark
        : saved == 'light' || vibrant
        ? ThemeMode.light
        : ThemeMode.system;
    if (!_disposed) notifyListeners();
  }

  Future<void> toggle(Brightness current) async {
    if (busy || _disposed) return;
    busy = true;
    notifyListeners();
    try {
      final next = vibrant
          ? 'light'
          : current == Brightness.dark
          ? 'vibrant'
          : 'dark';
      if (!await (await SharedPreferences.getInstance()).setString(
        storageKey,
        next,
      )) {
        throw StateError('Theme preference could not be saved');
      }
      vibrant = next == 'vibrant';
      mode = next == 'dark' ? ThemeMode.dark : ThemeMode.light;
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }
}
