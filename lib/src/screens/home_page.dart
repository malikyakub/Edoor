
import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Home Page'),
      ),
      body: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Home Page'),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/welcoming'),
              child: Text('Go to Welcoming Page'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/explore'),
              child: Text('Go to Explore'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/live'),
              child: Text('Go to Live Feed'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/vote'),
              child: Text('Go to Vote'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/settings'),
              child: Text('Go to Settings'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/welcoming'),
              child: Text('Go to Login'),
            ),
          ],
        ),
      ),
    );
  }
}
