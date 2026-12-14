import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/splash_screen.dart';

/// Guards Flutter Web hot restarts against rendering frames into an
/// [EngineFlutterView] that `ext.flutter.disassemble` has already disposed.
class SafeWebWidgetsFlutterBinding extends WidgetsFlutterBinding {
  static bool _initialized = false;

  static WidgetsBinding ensureInitialized() {
    if (!_initialized) {
      SafeWebWidgetsFlutterBinding();
      _initialized = true;
    }
    return WidgetsBinding.instance;
  }

  bool _hasDisposedWebView() {
    if (!kIsWeb) return false;
    final activeViews = platformDispatcher.views;
    if (activeViews.isEmpty) return true;
    final activeViewIds = activeViews.map((v) => v.viewId).toSet();
    return renderViews.any((rv) => !activeViewIds.contains(rv.flutterView.viewId));
  }

  @override
  void scheduleFrame() {
    if (_hasDisposedWebView()) return;
    super.scheduleFrame();
  }

  @override
  void scheduleForcedFrame() {
    if (_hasDisposedWebView()) return;
    super.scheduleForcedFrame();
  }

  @override
  void scheduleWarmUpFrame() {
    if (_hasDisposedWebView()) return;
    super.scheduleWarmUpFrame();
  }

  @override
  bool get sendFramesToEngine {
    if (_hasDisposedWebView()) return false;
    return super.sendFramesToEngine;
  }

  @override
  void drawFrame() {
    if (_hasDisposedWebView()) return;
    super.drawFrame();
  }
}

void main() {
  SafeWebWidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: ClinicalResearchApp(),
    ),
  );
}

class ClinicalResearchApp extends StatelessWidget {
  const ClinicalResearchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clinical Research Collaboration',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
