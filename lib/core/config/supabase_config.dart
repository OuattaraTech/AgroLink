class SupabaseConfig {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://ounehavwmtzjirchpwqq.supabase.co',
  );

  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im91bmVoYXZ3bXR6amlyY2hwd3FxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzY5NjY2NzIsImV4cCI6MjA5MjU0MjY3Mn0.7UWtiHNn4W1Xn8xnNy2E5-12-I4HBEPJ7SP5dcMbPSI',
  );

  static bool get isConfigured =>
      url.isNotEmpty &&
      anonKey.isNotEmpty &&
      !url.contains('YOUR-PROJECT') &&
      !anonKey.contains('YOUR-ANON-KEY');
}
