import 'package:edoor/src/models/candidate.dart';
import 'package:edoor/src/screens/candidate_page.dart';
import 'package:edoor/src/widgets/candidate_card.dart';
import 'package:flutter/material.dart';
import 'package:edoor/src/utils/app_colors.dart';
import 'package:edoor/services/supabase_service.dart';

class ElectionPage extends StatefulWidget {
  final String imageUrl;
  final String faculty;
  final String name;
  final String about;
  final String title;
  final int? registration_fee;
  final DateTime electionDate;
  final String electionId;

  const ElectionPage({
    Key? key,
    required this.imageUrl,
    required this.faculty,
    required this.name,
    required this.about,
    required this.title,
    required this.electionDate,
    required this.electionId,
    this.registration_fee,
  }) : super(key: key);

  @override
  _ElectionPageState createState() => _ElectionPageState();
}

class _ElectionPageState extends State<ElectionPage> {
  late Future<List<Candidate>> _candidatesFuture;
  Map<String, dynamic>? _electionDetails;
  bool _isLoadingElectionDetails = true;

  @override
  void initState() {
    super.initState();
    _candidatesFuture = _loadCandidates();
    _loadElectionDetails();
  }

  Future<void> _loadElectionDetails() async {
    try {
      final details = await SupabaseService().getElection(widget.electionId);
      if (mounted) {
        setState(() {
          _electionDetails = details;
          _isLoadingElectionDetails = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingElectionDetails = false;
        });
      }
      // Handle error, e.g., show a snackbar
    }
  }

  Future<List<Candidate>> _loadCandidates() async {
    try {
      final candidatesData = await SupabaseService.client
          .from('candidates')
          .select()
          .eq('election_id', widget.electionId)
          .order('votes', ascending: false);
      
      // Map the Supabase data to Candidate instances
      return (candidatesData as List).map<Candidate>((candidate) {
        return Candidate(
          name: candidate['name'] ?? '',
          faculty: candidate['faculty'] ?? '',
          imageUrl: candidate['image_url'] ?? '',
          votes: candidate['votes'] ?? 0,
          about: candidate['about'],
          id: candidate['id'],
        );
      }).toList();
    } catch (e) {
      // Return empty list on error
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Stack(
        children: [
          Container(
            height: screenHeight,
            width: screenWidth,
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    height: screenHeight * 0.5,
                    width: screenWidth,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: NetworkImage(widget.imageUrl),
                        fit: BoxFit.cover,
                      ),
                    ),
                    // Add a gradient overlay to make text more readable
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withOpacity(0.6),
                            Colors.transparent,
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.center,
                        ),
                      ),
                    ),
                  ),
                ),
                // Candidate Info on Image, positioned relative to the image part
                Positioned(
                  top: screenHeight * 0.32,
                  left: 20,
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.8, // Set a specific width
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        // ... rest of your code
                      ],
                    ),
                  ),
                ),

                // Content Sheet
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    height: screenHeight * 0.6,
                    width: screenWidth,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30.0),
                        topRight: Radius.circular(30.0),
                      ),
                    ),
                    child: DefaultTabController(
                      length: 2,
                      child: Column(
                        children: [
                          const SizedBox(height: 20),
                          const TabBar(
                            tabs: [
                              Tab(text: "About"),
                              Tab(text: "Candidates"),
                            ],
                            labelColor: AppColors.secondary,
                            unselectedLabelColor: Colors.grey,
                            indicatorColor: AppColors.secondary,
                          ),
                          Expanded(
                            child: TabBarView(
                              children: [
                                // About Tab
                                Padding(
                                  padding: const EdgeInsets.all(20.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (widget.faculty.isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 20.0,
                                          ),
                                          child: RichText(
                                            text: TextSpan(
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyLarge
                                                  ?.copyWith(height: 1.5),
                                              children: [
                                                const TextSpan(
                                                  text: 'Faculty: ',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                TextSpan(text: widget.faculty),
                                              ],
                                            ),
                                          ),
                                        ),

                                      Text(
                                        widget.about,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          height: 1.5,
                                        ),
                                      ),
                                      const Spacer(),
                                    ],
                                  ),
                                ),
                                // People's Opinion Tab
                                FutureBuilder<List<Candidate>>(
                                  future: _candidatesFuture,
                                  builder: (context, snapshot) {
                                    if (snapshot.connectionState ==
                                        ConnectionState.waiting) {
                                      return const Center(
                                        child: CircularProgressIndicator(),
                                      );
                                    } else if (snapshot.hasError) {
                                      return Center(
                                        child: Text('Error: \${snapshot.error}'),
                                      );
                                    } else if (snapshot.hasData &&
                                        snapshot.data!.isNotEmpty) {
                                      return SingleChildScrollView(
                                        child: Padding(
                                          padding: const EdgeInsets.all(16.0),
                                          child: Wrap(
                                            spacing: 16.0,
                                            runSpacing: 16.0,
                                            children: snapshot.data!.map<Widget>(
                                              (candidate) {
                                                return GestureDetector(
                                                  onTap: () {
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (context) =>
                                                            CandidatePage(
                                                          imageUrl:
                                                              candidate.imageUrl,
                                                          faculty:
                                                              candidate.faculty,
                                                          name: candidate.name,
                                                          about:
                                                              candidate.about ?? '',
                                                          candidateId:
                                                              candidate.id ?? candidate.name,
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                  child: SizedBox(
                                                    width: (screenWidth - 48) /
                                                        2, // 16*2 padding + 16 spacing
                                                    child: CandidateCard(
                                                      imageUrl: candidate.imageUrl,
                                                      faculty: candidate.faculty,
                                                      name: candidate.name,
                                                    ),
                                                  ),
                                                );
                                              },
                                            ).toList(),
                                          ),
                                        ),
                                      );
                                    } else {
                                      return const Center(
                                        child: Text('No candidates found.'),
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (!_isLoadingElectionDetails && _electionDetails?['status'] == 'active')
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/live',
                        arguments: widget.electionId);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Watch live',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
