import 'dart:convert';

import 'package:ecodeey/src/widgets/comment_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CandidatePage extends StatefulWidget {
  final String imageUrl;
  final String faculty;
  final String name;
  final String about;

  const CandidatePage({
    Key? key,
    required this.imageUrl,
    required this.faculty,
    required this.name,
    required this.about,
  }) : super(key: key);

  @override
  _CandidatePageState createState() => _CandidatePageState();
}

class _CandidatePageState extends State<CandidatePage> {
  late Future<List<dynamic>> _commentsFuture;

  @override
  void initState() {
    super.initState();
    _commentsFuture = _loadComments(widget.name);
  }

  Future<List<dynamic>> _loadComments(String candidateName) async {
    final String response = await rootBundle.loadString(
      'assets/data/comments.json',
    );
    final Map<String, dynamic> data = json.decode(response);
    return data[candidateName] ?? [];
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
      body: SizedBox(
        height: screenHeight,
        width: screenWidth,
        child: Stack(
          children: [
            // Background Image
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
                  Text(
                    widget.faculty,
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ],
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
                  child: SafeArea(
                    top: false,
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        const TabBar(
                          tabs: [
                            Tab(text: "About"),
                            Tab(text: "People's opinions"),
                          ],
                          labelColor: Colors.red,
                          unselectedLabelColor: Colors.grey,
                          indicatorColor: Colors.red,
                        ),
                        Expanded(
                          child: TabBarView(
                            children: [
                              // About Tab
                              SingleChildScrollView(
                                padding: const EdgeInsets.all(20.0),
                                child: Text(
                                  widget.about,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                              // People's Opinion Tab
                              Column(
                                children: [
                                  Expanded(
                                    child: FutureBuilder<List<dynamic>>(
                                      future: _commentsFuture,
                                      builder: (context, snapshot) {
                                        if (snapshot.connectionState ==
                                            ConnectionState.waiting) {
                                          return const Center(
                                            child: CircularProgressIndicator(),
                                          );
                                        } else if (snapshot.hasError) {
                                          return Center(
                                            child: Text(
                                              'Error: ${snapshot.error}',
                                            ),
                                          );
                                        } else if (snapshot.hasData &&
                                            snapshot.data!.isNotEmpty) {
                                          return ListView.separated(
                                            padding: const EdgeInsets.all(20.0),
                                            itemCount: snapshot.data!.length,
                                            separatorBuilder:
                                                (context, index) =>
                                                    const SizedBox(height: 10),
                                            itemBuilder: (context, index) {
                                              final comment =
                                                  snapshot.data![index];
                                              return CommentCard(
                                                userName: comment['userName'],
                                                userAvatarUrl:
                                                    comment['userAvatarUrl'] ??
                                                    'https://i.pinimg.com/736x/c3/d5/e0/c3d5e0aa14fc6434e3eeba1f777041bd.jpg',
                                                comment: comment['comment'],
                                                likes: comment['likes'],
                                                dislikes: comment['dislikes'],
                                              );
                                            },
                                          );
                                        } else {
                                          return const Center(
                                            child: Text('No comments yet.'),
                                          );
                                        }
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 10.0), // Add spacing
                                  _buildCommentInput(),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, -1), // changes position of shadow
          ),
        ],
      ),
      child: Row(
        children: [
          const Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: "Add a comment...",
                border: InputBorder.none,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send, color: Colors.red),
            onPressed: () {
              // TODO: Handle send comment
            },
          ),
        ],
      ),
    );
  }
}
