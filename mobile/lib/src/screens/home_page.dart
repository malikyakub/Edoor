import 'package:edoor/providers/dashboard_provider.dart';
import 'package:edoor/src/models/dashboard.dart';
import 'package:edoor/src/screens/candidate_page.dart';
import 'package:edoor/src/screens/explore_page.dart';
import 'package:edoor/src/screens/live_feed_page.dart';
import 'package:edoor/src/screens/settings_page.dart';
import 'package:edoor/src/widgets/bottom_navigation_bar.dart';
import 'package:edoor/src/widgets/candidate_card.dart';
import 'package:edoor/src/widgets/custom_app_bar.dart';
import 'package:edoor/src/widgets/election_card.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {

  final int initialIndex;

  final String? liveFeedElectionId;



  const HomePage(

      {super.key, this.initialIndex = 0, this.liveFeedElectionId});



  @override

  _HomePageState createState() => _HomePageState();

}



class _HomePageState extends State<HomePage> {

  late int _selectedIndex;

  late Future<DashboardData> _dashboardFuture;

  final DashboardProvider _dashboardProvider = DashboardProvider();



  @override

  void initState() {

    super.initState();

    _selectedIndex = widget.initialIndex;

    _dashboardFuture = _dashboardProvider.getDashboardData();

  }



  void _onItemTapped(int index) {

    setState(() {

      _selectedIndex = index;

    });

  }



  Widget _buildHomePageBody(DashboardData? dashboardData) {

    if (dashboardData == null) {

      // This can be a loading indicator or an empty state,

      // though the FutureBuilder handles the main loading state.

      return const Center(child: Text('No dashboard data.'));

    }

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

              'Musharixiinta Doorashooyinka', // Candidates for Elections

              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),

            ),

          ),

          _buildCandidatesList(dashboardData.candidates),

          const Padding(

            padding: EdgeInsets.all(16.0),

            child: Text(

              'Doorashooyinka',

              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),

            ),

          ),

          _buildElectionsList(dashboardData.upcomingElections),

        ],

      ),

    );

  }



  Widget _buildCandidatesList(List<dynamic> candidates) {

    if (candidates.isEmpty) {

      return const Center(

        child: Padding(

          padding: EdgeInsets.all(16.0),

          child: Text('No active or upcoming candidates found.'),

        ),

      );

    }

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

                      imageUrl: candidate['image_url'] ?? '',

                      faculty: candidate['faculty'] ?? '',

                      name: candidate['name'] ?? '',

                      about: candidate['about'] ?? '',

                      candidateId: candidate['id'] ?? '',

                    ),

                  ),

                );

              },

              child: CandidateCard(

                imageUrl: candidate['image_url'],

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

    if (elections.isEmpty) {

      return const Center(

        child: Padding(

          padding: EdgeInsets.all(16.0),

          child: Text('No active or upcoming elections found.'),

        ),

      );

    }

    return ListView.builder(

      shrinkWrap: true,

      physics: const NeverScrollableScrollPhysics(),

      itemCount: elections.length,

      itemBuilder: (context, index) {

        final election = elections[index];

        return Padding(

          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),

          child: ElectionCard(

            imageUrl: election['image_url'],

            name: election['name'],

            electionDate: DateTime.parse(election['start_date']),

            isExplorePage: false,

            about: election['description'],

            faculty: election['faculty_id'],

            title: election['name'],

            registration_fee: (election['registration_fee'] as num?)?.toInt(),

            electionId: election['id'],

          ),

        );

      },

    );

  }



  Widget _buildBody(DashboardData? dashboardData) {

    String? activeElectionId;

    if (widget.liveFeedElectionId != null) {

      activeElectionId = widget.liveFeedElectionId;

    } else if (dashboardData != null) {

      final activeElections = dashboardData.upcomingElections

          .where((e) => e['status'] == 'active')

          .toList();

      if (activeElections.isNotEmpty) {

        activeElectionId = activeElections.first['id'];

      }

    }



    final List<Widget> widgetOptions = [

      _buildHomePageBody(dashboardData),

      const ExplorePage(),

      activeElectionId != null

          ? LiveFeedPage(electionId: activeElectionId)

          : Scaffold(

              appBar: AppBar(title: const Text("Live Feed")),

              body: const Center(

                child: Padding(

                  padding: EdgeInsets.all(16.0),

                  child: Text(

                    'There are no active elections right now. Please select an election from the explore page to see live results.',

                    textAlign: TextAlign.center,

                  ),

                ),

              ),

            ),

      SettingsPage(),

    ];

    return IndexedStack(

      index: _selectedIndex,

      children: widgetOptions,

    );

  }



  @override

  Widget build(BuildContext context) {

    return Scaffold(

      appBar: _selectedIndex == 2 || _selectedIndex == 3

          ? null

          : const CustomAppBar(),

      body: FutureBuilder<DashboardData>(

        future: _dashboardFuture,

        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {

            return const Center(child: CircularProgressIndicator());

          } else if (snapshot.hasError) {

            return Center(child: Text('Error: ${snapshot.error}'));

          }



          // We pass snapshot.data, which can be null if the future completes with null

          // or if there's an error (though we handle error state separately).

          return _buildBody(snapshot.data);

        },

      ),

      bottomNavigationBar: AppBottomNavigationBar(

        selectedIndex: _selectedIndex,

        onItemTapped: _onItemTapped,

      ),

    );

  }

}
