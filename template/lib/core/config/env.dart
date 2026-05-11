import 'package:flutter_dotenv/flutter_dotenv.dart';

enum Flavor { dev, prod }

class Env {
  Env._();

  static late Flavor _flavor;

  static Flavor get flavor => _flavor;
  static bool get isDev => _flavor == Flavor.dev;
  static bool get isProd => _flavor == Flavor.prod;

  static String get apiBaseUrl => dotenv.env['API_BASE_URL'] ?? '';
  static String get wsUrl => dotenv.env['WS_URL'] ?? '';

  static Future<void> load(Flavor flavor) async {
    _flavor = flavor;
    final fileName = switch (flavor) {
      Flavor.dev => '.env.dev',
      Flavor.prod => '.env.prod',
    };
    await dotenv.load(fileName: fileName);
  }
}
