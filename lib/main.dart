
import 'package:flutter/material.dart';
import 'package:ecodeey/src/screens/welcoming_page.dart';
import 'package:ecodeey/src/screens/home_page.dart';
import 'package:ecodeey/src/screens/explore_page.dart';
import 'package:ecodeey/src/screens/live_feed_page.dart';
import 'package:ecodeey/src/screens/vote_page.dart';
import 'package:ecodeey/src/screens/settings_page.dart';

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
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/welcoming': (context) => WelcomingPage(),
        '/': (context) => HomePage(),
        '/explore': (context) => ExplorePage(),
        '/live': (context) => LiveFeedPage(),
        '/vote': (context) => VotePage(),
        '/settings': (context) => SettingsPage(),
      },
    );
  }
}
