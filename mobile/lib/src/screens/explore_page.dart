import 'dart:convert';
import 'package:edoor/src/widgets/election_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Future<Map<String, List<dynamic>>> _electionsFuture;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _electionsFuture = _loadElections();
  }

  Future<Map<String, List<dynamic>>> _loadElections() async {
    final String response = await rootBundle.loadString(
      'assets/data/elections.json',
    );

    final List<dynamic> allElections = json.decode(response);

    final DateTime now = DateTime.now();

    final List<dynamic> upcomingElections = [];
    final List<dynamic> pastElections = [];

    for (final election in allElections) {
      final DateTime electionDate = DateTime.parse(election['date']);

      if (electionDate.isAfter(now)) {
        upcomingElections.add(election);
      } else {
        pastElections.add(election);
      }
    }

    // Sort for better UX
    upcomingElections.sort(
      (a, b) => DateTime.parse(a['date']).compareTo(DateTime.parse(b['date'])),
    );

    pastElections.sort(
      (a, b) => DateTime.parse(b['date']).compareTo(DateTime.parse(a['date'])),
    );

    return {'upcoming': upcomingElections, 'past': pastElections};
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Upcoming'),
                Tab(text: 'Past'),
              ],
              labelColor: Theme.of(context).primaryColor,
              unselectedLabelColor: Colors.grey,
              indicatorColor: Theme.of(context).primaryColor,
            ),
            Expanded(
              child: FutureBuilder<Map<String, List<dynamic>>>(
                future: _electionsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }

                  if (!snapshot.hasData ||
                      (snapshot.data!['upcoming']!.isEmpty &&
                          snapshot.data!['past']!.isEmpty)) {
                    return const Center(child: Text('No elections found.'));
                  }

                  return TabBarView(
                    controller: _tabController,
                    children: [
                      _buildElectionsList(snapshot.data!['upcoming']!),
                      _buildElectionsList(snapshot.data!['past']!),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildElectionsList(List<dynamic> elections) {
    return ListView.builder(
      itemCount: elections.length,
      itemBuilder: (context, index) {
        final election = elections[index];

        // Skip elections without required fields
        if (election['id'] == null || election['name'] == null || election['date'] == null) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: ElectionCard(
            imageUrl: election['imageUrl'] ?? '',
            name: election['name'] ?? '',
            electionDate: DateTime.parse(election['date']),
            isExplorePage: true,
            about: election['description'],
            faculty: election['faculty'],
            title: election['title'],
            registration_fee: election['registration_fee'],
            electionId: election['id'] ?? '',
          ),
        );
      },
    );
  }
}
