import 'package:dotenv/dotenv.dart';

/// customDotEnv is a class that provides methods to access dotenv variables
class Env {
  final _env = DotEnv(includePlatformEnvironment: true)..load();

  /// get mongoConnectionString
  String get mongoConnectionString {
    if (_env['MONGO_CONNECTION_STRING'] == null) {
      throw Exception('MONGO_CONNECTION_STRING is not set');
    }
    return _env['MONGO_CONNECTION_STRING']!;
  }
}
