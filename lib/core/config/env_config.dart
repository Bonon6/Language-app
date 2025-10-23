import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  static String get openAiApiKey => dotenv.env['OPENAI_API_KEY'] ?? '';
  static String get mixpanelToken => dotenv.env['MIXPANEL_TOKEN'] ?? '';
  static String get posthogApiKey => dotenv.env['POSTHOG_API_KEY'] ?? '';
  static String get posthogHost => dotenv.env['POSTHOG_HOST'] ?? 'https://app.posthog.com';

  static bool get isProduction => dotenv.env['ENVIRONMENT'] == 'production';
  static bool get isDevelopment => dotenv.env['ENVIRONMENT'] == 'development';
}
