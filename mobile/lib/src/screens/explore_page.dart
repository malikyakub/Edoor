import 'package:edoor/services/supabase_service.dart';
import 'package:edoor/src/widgets/election_card.dart';
import 'package:flutter/material.dart';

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
    _tabController = TabController(length: 3, vsync: this);
    _electionsFuture = _loadElections();
  }

  Future<Map<String, List<dynamic>>> _loadElections() async {
    final List<dynamic> allElections = await SupabaseService().getElectionsOnce();

    final List<dynamic> activeElections = [];
    final List<dynamic> upcomingElections = [];
    final List<dynamic> pastElections = [];

    for (final election in allElections) {
      final status = election['status'];
      if (status == 'active') {
        activeElections.add(election);
      } else if (status == 'upcoming') {
        upcomingElections.add(election);
      } else {
        pastElections.add(election);
      }
    }

    return {
      'active': activeElections,
      'upcoming': upcomingElections,
      'past': pastElections,
    };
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
                Tab(text: 'Active'),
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
                      (snapshot.data!['active']!.isEmpty &&
                          snapshot.data!['upcoming']!.isEmpty &&
                          snapshot.data!['past']!.isEmpty)) {
                    return const Center(child: Text('No elections found.'));
                  }

                  return TabBarView(
                    controller: _tabController,
                    children: [
                      _buildElectionsList(snapshot.data!['active']!),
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

        if (election['id'] == null ||
            election['name'] == null ||
            election['start_date'] == null) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: ElectionCard(
            imageUrl: election['image_url'] ?? '',
            name: election['name'] ?? '',
            electionDate: DateTime.parse(election['start_date']),
            isExplorePage: true,
            about: election['description'],
            faculty: election['faculty_id'],
            title: election['title'],
            registration_fee: (election['registration_fee'] as num?)?.toInt(),
            electionId: election['id'] ?? '',
          ),
        );
      },
    );
  }
}
