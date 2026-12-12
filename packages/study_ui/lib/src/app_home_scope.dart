import 'package:flutter/material.dart';

class AppHomeScope extends InheritedWidget {
  final VoidCallback onHome;
  const AppHomeScope({super.key, required this.onHome, required super.child});
  static void returnHome(BuildContext context) {
    context.getInheritedWidgetOfExactType<AppHomeScope>()?.onHome();
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  bool updateShouldNotify(AppHomeScope oldWidget) => oldWidget.onHome != onHome;
}
