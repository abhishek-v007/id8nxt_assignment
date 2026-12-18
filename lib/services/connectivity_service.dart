import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final _network = Connectivity();
  Stream<bool> get changes => _network.onConnectivityChanged
      .map((value) => value != ConnectivityResult.none);
  Future<bool> check() async =>
      await _network.checkConnectivity() != ConnectivityResult.none;
}
