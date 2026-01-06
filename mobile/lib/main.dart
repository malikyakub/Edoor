import 'package:edoor/src/screens/Profile_comp.dart';
import 'package:edoor/src/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:edoor/src/screens/welcoming_page.dart';
import 'package:edoor/src/screens/home_page.dart';
import 'package:edoor/src/screens/explore_page.dart';
import 'package:edoor/src/screens/live_feed_page.dart';
import 'package:edoor/src/screens/vote_page.dart';
import 'package:edoor/src/screens/settings_page.dart';
import 'package:edoor/src/screens/splash_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:edoor/services/supabase_service.dart';
import 'package:provider/provider.dart';
import 'package:edoor/providers/auth_provider.dart';
import 'package:edoor/providers/profiles_provider.dart';
import 'package:edoor/providers/elections_provider.dart';
import 'package:edoor/providers/candidates_provider.dart';
import 'package:edoor/providers/dashboard_provider.dart';
import 'package:edoor/widgets/auth_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase
  await SupabaseService.initialize();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        Provider(create: (_) => ProfilesProvider()),
        Provider(create: (_) => ElectionsProvider()),
        Provider(create: (_) => CandidatesProvider()),
        Provider(create: (_) => DashboardProvider()),
      ],
      child: MaterialApp(
        theme: ThemeData(
          primaryColor: AppColors.primary,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            secondary: AppColors.secondary,
            tertiary: AppColors.accent,
            brightness: Brightness.light,
          ),
          textTheme: GoogleFonts.latoTextTheme(Theme.of(context).textTheme),
          useMaterial3: true,
        ),
        initialRoute: '/splash',
        routes: {
          '/splash': (context) => SplashScreen(),
          '/': (context) => AuthWrapper(child: HomePage()),
          '/welcoming': (context) => WelcomingPage(),
          '/complete_profile': (context) => AuthWrapper(child: ProfileComp()),
          '/explore': (context) => AuthWrapper(child: ExplorePage()),
          '/live': (context) {
          final electionId = ModalRoute.of(context)?.settings.arguments as String?;
          if (electionId == null) {
            // Handle the case where no electionId is provided.
            // Maybe return a default page or an error page.
            return AuthWrapper(
                child: Scaffold(
              appBar: AppBar(title: const Text("Error")),
              body: const Center(
                  child: Text("No election ID provided for live feed.")),
            ));
          }
          return AuthWrapper(child: LiveFeedPage(electionId: electionId));
        },
          '/vote': (context) => AuthWrapper(child: VotePage()),
          '/settings': (context) => AuthWrapper(child: SettingsPage()),
        },
      ),
    );
  }
}
