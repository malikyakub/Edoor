import 'dart:convert';
import 'package:ecodeey/src/screens/candidate_page.dart';
import 'package:flutter/services.dart';
import 'package:ecodeey/src/screens/explore_page.dart';
import 'package:ecodeey/src/screens/live_feed_page.dart';
import 'package:ecodeey/src/screens/settings_page.dart';
import 'package:ecodeey/src/widgets/bottom_navigation_bar.dart';
import 'package:ecodeey/src/widgets/candidate_card.dart';
import 'package:ecodeey/src/widgets/custom_app_bar.dart';
import 'package:ecodeey/src/widgets/election_card.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  late Future<List<dynamic>> _candidatesFuture;
  late Future<List<dynamic>> _electionsFuture;

  @override
  void initState() {
    super.initState();
    _candidatesFuture = _loadCandidates();
    _electionsFuture = _loadElections();
  }

  Future<List<dynamic>> _loadCandidates() async {
    final String response = await rootBundle.loadString(
      'assets/data/candidates.json',
    );
    return json.decode(response);
  }

  Future<List<dynamic>> _loadElections() async {
    final String response = await rootBundle.loadString(
      'assets/data/elections.json',
    );
    final List<dynamic> allElections = json.decode(response);
    final DateTime now = DateTime.now();
    final List<dynamic> upcomingElections = allElections.where((election) {
      final DateTime electionDate = DateTime.parse(election['date']);
      return electionDate.isAfter(now);
    }).toList();
    upcomingElections.sort(
      (a, b) => DateTime.parse(a['date']).compareTo(DateTime.parse(b['date'])),
    );
    return upcomingElections.take(3).toList();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _buildHomePageBody() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(
              top: 16.0,
              left: 16.0,
              right: 16.0,
              bottom: 8.0,
            ),
            child: Text(
              'Musharixiinta Gudiga naadiga',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          FutureBuilder<List<dynamic>>(
            future: _candidatesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: \${snapshot.error}'));
              } else if (snapshot.hasData) {
                return _buildCandidatesList(snapshot.data!);
              } else {
                return const Center(child: Text('No candidates found.'));
              }
            },
          ),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Doorashowyin ka so socda',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          FutureBuilder<List<dynamic>>(
            future: _electionsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: \${snapshot.error}'));
              } else if (snapshot.hasData) {
                return _buildElectionsList(snapshot.data!);
              } else {
                return const Center(child: Text('No elections found.'));
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCandidatesList(List<dynamic> candidates) {
    return SizedBox(
      height: 250, // Adjust height as needed
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        itemCount: candidates.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final candidate = candidates[index];
          return SizedBox(
            width: 150, // Adjust width as needed
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CandidatePage(
                      imageUrl: candidate['imageUrl'],
                      faculty: candidate['faculty'],
                      name: candidate['name'],
                      about: candidate['about'],
                    ),
                  ),
                );
              },
              child: CandidateCard(
                imageUrl: candidate['imageUrl'],
                faculty: candidate['faculty'],
                name: candidate['name'],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildElectionsList(List<dynamic> elections) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: elections.length,
      itemBuilder: (context, index) {
        final election = elections[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: ElectionCard(
            imageUrl: election['imageUrl'],
            name: election['name'],
            electionDate: DateTime.parse(election['date']),
            isExplorePage: false,
            about: election['description'],
            faculty: election['faculty'],
            title: election['title'],
            registration_fee: election['registration_fee'],
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    final List<Widget> widgetOptions = [
      _buildHomePageBody(),
      ExplorePage(),
      LiveFeedPage(),
      SettingsPage(),
    ];
    return widgetOptions.elementAt(_selectedIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _selectedIndex == 2 || _selectedIndex == 3
          ? null
          : const CustomAppBar(title: 'malik yakub', subtitle: 'Science'),
      body: _buildBody(),
      bottomNavigationBar: AppBottomNavigationBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }
}
