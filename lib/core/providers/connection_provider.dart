import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ConnectionNotifier extends Notifier<bool> {
  @override
  bool build() {
    // Default to true until we check
    _init();

    Connectivity().onConnectivityChanged.listen((results) {
      final hasConnection = !results.contains(ConnectivityResult.none);
      if (state != hasConnection) {
        state = hasConnection;
      }
    });

    return true; 
  }

  Future<void> _init() async {
    final results = await Connectivity().checkConnectivity();
    final hasConnection = !results.contains(ConnectivityResult.none);
    if (state != hasConnection) {
      state = hasConnection;
    }
  }
}

final connectionProvider = NotifierProvider<ConnectionNotifier, bool>(() {
  return ConnectionNotifier();
});
