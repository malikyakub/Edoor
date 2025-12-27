# Quick Setup Instructions

## 1. Install Dependencies

### Web Application
```bash
cd web
npm install
```

### Mobile Application
```bash
cd mobile
flutter pub get
```

## 2. Set Up Environment Variables

### Web Application

Create `web/.env.local` file:
```bash
cd web
cp .env.example .env.local
```

Then edit `.env.local` with your Supabase credentials:
```env
NEXT_PUBLIC_SUPABASE_URL=https://adqpphpungvzwehkfaif.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFkcXBwaHB1bmd2endlaGtmYWlmIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjY3Mjg1OTgsImV4cCI6MjA4MjMwNDU5OH0.8-fK5Xpgz8YrFPq-1yX_D6kBkyIdvdulljqpG3wwOC8
```

### Mobile Application

The mobile app uses default values in `lib/config/supabase_config.dart` for development. For production, use:

```bash
flutter run --dart-define=SUPABASE_URL=https://adqpphpungvzwehkfaif.supabase.co --dart-define=SUPABASE_ANON_KEY=your_key_here
```

Or create `mobile/.env` file (though it's not automatically loaded - you'd need to use flutter_dotenv package for that).

## 3. Run the Applications

### Web
```bash
cd web
npm run dev
```

### Mobile
```bash
cd mobile
flutter run
```

## Files Created

### Web
- ✅ `web/lib/supabase/client.ts` - Supabase client configuration
- ✅ `web/.env.example` - Environment variables template
- ✅ `web/package.json` - Updated with @supabase/supabase-js dependency

### Mobile
- ✅ `mobile/lib/config/supabase_config.dart` - Supabase configuration
- ✅ `mobile/lib/services/supabase_service.dart` - Supabase service with helper methods
- ✅ `mobile/lib/main.dart` - Updated to initialize Supabase
- ✅ `mobile/pubspec.yaml` - Updated with supabase_flutter dependency
- ✅ `mobile/.gitignore` - Updated to exclude .env files

## Important Notes

1. **Never commit `.env` or `.env.local` files** - They are already in `.gitignore`
2. The `.env.example` files contain placeholder values - replace them with your actual credentials
3. For production, use environment variables or secure configuration management
4. The web app uses `NEXT_PUBLIC_` prefix for client-side environment variables
5. The mobile app uses `String.fromEnvironment` which reads from `--dart-define` flags

## Next Steps

1. Install dependencies (see above)
2. Create `.env.local` for web or use default values in mobile config
3. Start developing with Supabase! 🚀

