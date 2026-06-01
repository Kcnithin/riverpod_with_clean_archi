enum Environment { dev, staging, prod }

class EnvConfig {
  final String baseUrl;
  final Environment environment;
  final String appName;

  EnvConfig({
    required this.baseUrl,
    required this.environment,
    required this.appName,
  });

  static late EnvConfig _instance;

  static EnvConfig get instance => _instance;

  static void instantiate({required EnvConfig config}) {
    _instance = config;
  }
}
