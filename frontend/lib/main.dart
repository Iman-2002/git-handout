import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/auth/login_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const TogetherApp(),
    ),
  );
}

class TogetherApp extends StatelessWidget {
  const TogetherApp({super.key});

  @override
  Widget build(BuildContext context) {
    // The whole theme follows the user's personal colour.
    final accent = context.select<AppState, Color>((s) => s.accent);
    return MaterialApp(
      title: 'To-gether',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(accent),
      home: const LoginScreen(),
    );
  }
}
