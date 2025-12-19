import 'dart:convert';
import 'package:ecodeey/src/screens/candidate_page.dart';
import 'package:ecodeey/src/widgets/candidate_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ecodeey/src/utils/app_colors.dart';

class ElectionPage extends StatefulWidget {
  final String imageUrl;
  final String faculty;
  final String name;
  final String about;
  final String title;
  final int? registration_fee;
  final DateTime electionDate;

  const ElectionPage({
    Key? key,
    required this.imageUrl,
    required this.faculty,
    required this.name,
    required this.about,
    required this.title,
    required this.electionDate,
    this.registration_fee,
  }) : super(key: key);

  @override
  _ElectionPageState createState() => _ElectionPageState();
}

class _ElectionPageState extends State<ElectionPage> {
  late Future<List<dynamic>> _candidatesFuture;

  @override
  void initState() {
    super.initState();
    _candidatesFuture = _loadCandidates();
  }

  Future<List<dynamic>> _loadCandidates() async {
    final String response =
        await rootBundle.loadString('assets/data/candidates.json');
    return json.decode(response);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isElectionPassed = DateTime.now().isAfter(widget.electionDate);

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
      body: Container(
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
                        Colors.transparent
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
                        labelColor: Colors.red,
                        unselectedLabelColor: Colors.grey,
                        indicatorColor: Colors.red,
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
                                      padding: const EdgeInsets.only(bottom: 20.0),
                                      child: RichText(
                                        text: TextSpan(
                                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
                                          children: [
                                            const TextSpan(text: 'Faculty: ', style: TextStyle(fontWeight: FontWeight.bold)),
                                            TextSpan(text: widget.faculty),
                                          ],
                                        ),
                                      ),
                                    ),

                                  Text(
                                    widget.about,
                                    style: const TextStyle(
                                        fontSize: 16, height: 1.5),
                                  ),
                                  const Spacer(),
                                  if (!isElectionPassed)
                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton(
                                      onPressed: () {},
                                      style: OutlinedButton.styleFrom(
                                        side: const BorderSide(color: AppColors.primary, width: 1.5),
                                        padding: const EdgeInsets.symmetric(vertical: 10),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(5),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const Text(
                                            'Become a candidate',
                                            style: TextStyle(color: AppColors.primary, fontSize: 20),
                                          ),
                                          if (widget.registration_fee != null && widget.registration_fee! > 0)
                                            ...[
                                              const SizedBox(width: 10),
                                              Container(
                                                height: 20,
                                                width: 1,
                                                color: AppColors.primary.withOpacity(0.5),
                                              ),
                                              const SizedBox(width: 10),
                                              Text(
                                                '\$${widget.registration_fee}',
                                                style: const TextStyle(color: AppColors.primary, fontSize: 20),
                                              )
                                            ]
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // People's Opinion Tab
                            FutureBuilder<List<dynamic>>(
                              future: _candidatesFuture,
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return const Center(
                                      child: CircularProgressIndicator());
                                } else if (snapshot.hasError) {
                                  return Center(
                                      child: Text('Error: \${snapshot.error}'));
                                } else if (snapshot.hasData) {
                                  return SingleChildScrollView(
                                    child: Padding(
                                      padding: const EdgeInsets.all(16.0),
                                      child: Wrap(
                                        spacing: 16.0,
                                        runSpacing: 16.0,
                                        children: snapshot.data!
                                            .map<Widget>((candidate) {
                                          return GestureDetector(
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      CandidatePage(
                                                    imageUrl:
                                                        candidate['imageUrl'],
                                                    faculty:
                                                        candidate['faculty'],
                                                    name: candidate['name'],
                                                    about: candidate['about'],
                                                  ),
                                                ),
                                              );
                                            },
                                            child: SizedBox(
                                              width: (screenWidth - 48) /
                                                  2, // 16*2 padding + 16 spacing
                                              child: CandidateCard(
                                                imageUrl:
                                                    candidate['imageUrl'],
                                                faculty: candidate['faculty'],
                                                name: candidate['name'],
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  );
                                } else {
                                  return const Center(
                                      child: Text('No candidates found.'));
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
    );
  }
}
