import 'dart:async';
import 'package:flutter/widgets.dart';

// Actualise les données pendant que l'espace est ouvert, sans requêtes superposées.
class RefreshLoop with WidgetsBindingObserver {
  RefreshLoop(this.load) {
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => refresh());
  }

  final Future<void> Function() load;
  Timer? _timer;
  bool _running = false;
  bool _disposed = false;
  bool _active = true;

  Future<void> refresh() async {
    if (!_active || _running || _disposed) return;
    _running = true;
    try {
      await load();
    } catch (_) {
      // Garder la dernière lecture valide en cas de perte de connexion.
    } finally {
      _running = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _active = state == AppLifecycleState.resumed;
    if (_active) refresh();
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
  }
}
