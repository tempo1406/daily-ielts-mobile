abstract class EnvConfig {
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    // defaultValue: 'https://3907b479e000.ngrok-free.app/api',
    defaultValue: 'https://dailyieltsa-be.onrender.com/api',
  );

  static const String ieltsUrl = String.fromEnvironment(
    'IELTS_URL',
    defaultValue: 'https://w-ielts.vercel.app',
  );

  static const String apiKey = String.fromEnvironment(
    'API_KEY',
    defaultValue: 'dev_key',
  );
}
