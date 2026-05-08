import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Surveille l'état réseau de l'appareil et expose un stream `isOnline`.
///
/// Usage :
/// ```
/// final stream = ConnectivityService.instance.onChange;
/// final online = await ConnectivityService.instance.isOnline();
/// ```
class ConnectivityService {
  ConnectivityService._();
  static final ConnectivityService instance = ConnectivityService._();

  final _connectivity = Connectivity();
  final _controller = StreamController<bool>.broadcast();
  StreamSubscription<List<ConnectivityResult>>? _sub;
  bool _lastOnline = true;
  bool _initialized = false;

  /// Stream qui émet `true` quand l'appareil est en ligne, `false` sinon.
  /// Émet la dernière valeur connue dès l'abonnement.
  Stream<bool> get onChange async* {
    await _ensureInit();
    yield _lastOnline;
    yield* _controller.stream;
  }

  /// Vérifie l'état actuel.
  Future<bool> isOnline() async {
    await _ensureInit();
    return _lastOnline;
  }

  Future<void> _ensureInit() async {
    if (_initialized) return;
    _initialized = true;
    final initial = await _connectivity.checkConnectivity();
    _lastOnline = _interpret(initial);
    _sub = _connectivity.onConnectivityChanged.listen((results) {
      final online = _interpret(results);
      if (online != _lastOnline) {
        _lastOnline = online;
        _controller.add(online);
      }
    });
  }

  bool _interpret(List<ConnectivityResult> results) {
    // Considère hors ligne uniquement si AUCUNE connexion utile n'est disponible.
    if (results.isEmpty) return false;
    return results.any((r) =>
        r == ConnectivityResult.wifi ||
        r == ConnectivityResult.mobile ||
        r == ConnectivityResult.ethernet ||
        r == ConnectivityResult.vpn);
  }

  /// À appeler à la fermeture de l'app (rare en pratique).
  Future<void> dispose() async {
    await _sub?.cancel();
    await _controller.close();
  }
}
