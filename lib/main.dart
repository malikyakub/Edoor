import 'package:ecodeey/src/screens/Profile_comp.dart';
import 'package:ecodeey/src/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:ecodeey/src/screens/welcoming_page.dart';
import 'package:ecodeey/src/screens/home_page.dart';
import 'package:ecodeey/src/screens/explore_page.dart';
import 'package:ecodeey/src/screens/live_feed_page.dart';
import 'package:ecodeey/src/screens/vote_page.dart';
import 'package:ecodeey/src/screens/settings_page.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'eCodeey',
      theme: ThemeData(
        primaryColor: AppColors.primary,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          secondary: AppColors.secondary,
          tertiary: AppColors.accent,
          brightness: Brightness.light,
        ),
        textTheme: GoogleFonts.latoTextTheme(
          Theme.of(context).textTheme,
        ),
        useMaterial3: true,
      ),
      initialRoute: '/welcoming',
      routes: {
        '/welcoming': (context) => WelcomingPage(),
        '/': (context) => HomePage(),
        '/complete_profile': (context) => ProfileComp(),
        '/explore': (context) => ExplorePage(),
        '/live': (context) => LiveFeedPage(),
        '/vote': (context) => VotePage(),
        '/settings': (context) => SettingsPage(),
      },
    );
  }
}
