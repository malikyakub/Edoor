class SupabaseConfig {
  // These values will be loaded from .env file at runtime
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://adqpphpungvzwehkfaif.supabase.co',
  );

  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFkcXBwaHB1bmd2endlaGtmYWlmIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjY3Mjg1OTgsImV4cCI6MjA4MjMwNDU5OH0.8-fK5Xpgz8YrFPq-1yX_D6kBkyIdvdulljqpG3wwOC8',
  );
}

