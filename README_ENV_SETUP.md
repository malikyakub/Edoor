# Environment Variables Setup

This guide explains how to set up environment variables for both the web and mobile applications.

## Web Application (Next.js)

### Setup Steps

1. **Copy the example file:**
   ```bash
   cd web
   cp .env.example .env.local
   ```

2. **Edit `.env.local` and add your Supabase credentials:**
   ```env
   NEXT_PUBLIC_SUPABASE_URL=https://your-project-ref.supabase.co
   NEXT_PUBLIC_SUPABASE_ANON_KEY=your_anon_key_here
   ```

3. **Get your credentials from Supabase:**
   - Go to [Supabase Dashboard](https://supabase.com/dashboard)
   - Select your project
   - Navigate to **Settings** → **API**
   - Copy the **Project URL** and **anon/public key**

4. **Restart your development server:**
   ```bash
   npm run dev
   ```

### Important Notes

- The `.env.local` file is already in `.gitignore` and will not be committed to GitHub
- Never commit `.env.local` or any file containing actual credentials
- The `NEXT_PUBLIC_` prefix is required for Next.js to expose these variables to the browser

## Mobile Application (Flutter)

### Setup Steps

1. **Copy the example file:**
   ```bash
   cd mobile
   cp .env.example .env
   ```

2. **Edit `.env` and add your Supabase credentials:**
   ```env
   SUPABASE_URL=https://your-project-ref.supabase.co
   SUPABASE_ANON_KEY=your_anon_key_here
   ```

3. **Get your credentials from Supabase:**
   - Go to [Supabase Dashboard](https://supabase.com/dashboard)
   - Select your project
   - Navigate to **Settings** → **API**
   - Copy the **Project URL** and **anon/public key**

4. **Build your app with environment variables:**
   ```bash
   flutter run --dart-define=SUPABASE_URL=your_url --dart-define=SUPABASE_ANON_KEY=your_key
   ```

   Or for easier development, you can use the default values in `lib/config/supabase_config.dart` (not recommended for production).

### Important Notes

- The `.env` file is already in `.gitignore` and will not be committed to GitHub
- Never commit `.env` or any file containing actual credentials
- For production builds, use `--dart-define` flags or CI/CD environment variables
- The current implementation uses `String.fromEnvironment` which reads from `--dart-define` flags

## Current Project Credentials

**Project URL:** `https://adqpphpungvzwehkfaif.supabase.co`

**Anon Key:** (Check your Supabase dashboard or use the values in `.env.example` files)

## Security Best Practices

1. ✅ Never commit `.env` or `.env.local` files
2. ✅ Use `.env.example` as a template (without real credentials)
3. ✅ Rotate keys if they are accidentally exposed
4. ✅ Use different keys for development and production
5. ✅ Keep your `service_role` key secret (never use it in client-side code)

## Troubleshooting

### Web App Issues

- **Error: "Missing Supabase environment variables"**
  - Make sure `.env.local` exists in the `web/` directory
  - Check that variable names start with `NEXT_PUBLIC_`
  - Restart your dev server after creating/updating `.env.local`

### Mobile App Issues

- **Error: "Missing Supabase environment variables"**
  - Make sure you're passing `--dart-define` flags when running
  - Or check that default values are set in `lib/config/supabase_config.dart`
  - The app will use default values if environment variables are not provided

## Next Steps

After setting up environment variables:

1. Install dependencies:
   - Web: `cd web && npm install`
   - Mobile: `cd mobile && flutter pub get`

2. Test the connection:
   - Web: Check browser console for any Supabase connection errors
   - Mobile: Check logs for Supabase initialization messages

3. Start developing! 🚀

