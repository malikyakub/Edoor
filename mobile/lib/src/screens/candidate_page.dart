import 'package:edoor/providers/comments_provider.dart';
import 'package:edoor/services/supabase_service.dart';
import 'package:edoor/src/utils/app_colors.dart';
import 'package:edoor/src/widgets/comment_card.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CandidatePage extends StatefulWidget {
  final String imageUrl;
  final String faculty;
  final String name;
  final String about;
  final String candidateId;

  const CandidatePage({
    Key? key,
    required this.imageUrl,
    required this.faculty,
    required this.name,
    required this.about,
    required this.candidateId,
  }) : super(key: key);

  @override
  _CandidatePageState createState() => _CandidatePageState();
}

class _CandidatePageState extends State<CandidatePage> {
  final CommentsProvider _commentsProvider = CommentsProvider();
  final TextEditingController _commentController = TextEditingController();
  final SupabaseClient _client = SupabaseService.client;

  List<Map<String, dynamic>>? _comments;
  Map<String, dynamic>? _currentUserProfile;

  @override
  void initState() {
    super.initState();
    _initializePage();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _initializePage() async {
    await _fetchCurrentUserProfile();
    await _fetchComments();
  }

  Future<void> _fetchCurrentUserProfile() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId != null) {
        final profile = await _client
            .from('profiles')
            .select('full_name, profile_image_url')
            .eq('id', userId)
            .single();
        if (mounted) {
          setState(() {
            _currentUserProfile = profile;
          });
        }
      }
    } catch (e) {
      print("Error fetching user profile: $e");
    }
  }

  Future<void> _fetchComments() async {
    try {
      final fetchedComments =
          await _commentsProvider.getComments(widget.candidateId);
      if (mounted) {
        setState(() {
          _comments = fetchedComments;
        });
      }
    } catch (e) {
      print("Error fetching comments: $e");
    } finally {
      // Removed _isLoadingComments = false; as per user request to hide spinners
    }
  }

  void _addCommentOptimistic() {
    final commentText = _commentController.text.trim();
    if (commentText.isEmpty) return;

    final tempId = DateTime.now().millisecondsSinceEpoch.toString();
    final tempComment = {
      'id': tempId,
      'user_name': _currentUserProfile?['full_name'] ?? 'You',
      'user_avatar_url': _currentUserProfile?['profile_image_url'] ?? '',
      'comment': commentText,
      'likes': 0,
      'dislikes': 0,
      'isTemporary': true, // Custom flag for optimistic UI
    };

    // Optimistic UI update
    setState(() {
      _comments?.insert(0, tempComment);
    });

    _commentController.clear();
    FocusScope.of(context).unfocus();

    // Silently add to the database in the background
    _commentsProvider
        .addComment(
      candidateId: widget.candidateId,
      commentText: commentText,
    )
        .then((_) {
      // On success, refresh comments to get the real data
      print("Comment added successfully, refreshing...");
      _fetchComments();
    }).catchError((e) {
      print('Failed to add comment, removing temp comment: $e');
      // On failure, remove the temporary comment
      if (mounted) {
        setState(() {
          _comments?.removeWhere((c) => c['id'] == tempId);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send comment. Please try again.')),
        );
      }
    });
  }

  Future<void> _toggleReaction(String commentId, String reactionType) async {
    // For reactions, we will still await and refresh for simplicity,
    // as optimistic updates for counts can be more complex.
    try {
      await _commentsProvider.toggleReaction(
        commentId: commentId,
        reactionType: reactionType,
      );
      _fetchComments(); // Refresh comments
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to toggle reaction: ${e.toString()}')),
      );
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
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.accent.withOpacity(0.8),
                        Colors.transparent,
                      ],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                  ),
                ),
              ),
            ),
            // Candidate Info on Image, positioned relative to the image part
            Positioned(
              bottom: screenHeight * 0.52, // Position from bottom for consistency
              left: 20,
              right: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(blurRadius: 8.0, color: Colors.black54)
                      ],
                    ),
                  ),
                  Text(
                    widget.faculty,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      shadows: [
                        Shadow(blurRadius: 5.0, color: Colors.black54)
                      ],
                    ),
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
                          labelColor: AppColors.secondary,
                          unselectedLabelColor: Colors.grey,
                          indicatorColor: AppColors.secondary,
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
                                    child: _buildCommentsList(),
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

  Widget _buildCommentsList() {
    if (_comments == null || _comments!.isEmpty) {
      return const Center(child: Text('No comments yet.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(20.0),
      itemCount: _comments!.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final comment = _comments![index];
        final isTemp = comment['isTemporary'] == true;

        return Opacity(
          opacity: isTemp ? 0.5 : 1.0,
          child: CommentCard(
            userName: comment['user_name'] ?? '',
            userAvatarUrl: comment['user_avatar_url'] ?? '',
            comment: comment['comment'] ?? '',
            likes: comment['likes'] ?? 0,
            dislikes: comment['dislikes'] ?? 0,
            onLike: isTemp
                ? null
                : () => _toggleReaction(comment['id'], 'like'),
            onDislike: isTemp
                ? null
                : () => _toggleReaction(comment['id'], 'dislike'),
          ),
        );
      },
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
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _commentController,
              decoration: const InputDecoration(
                hintText: "Add a comment...",
                border: InputBorder.none,
              ),
              onSubmitted: (_) => _addCommentOptimistic(),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send, color: AppColors.secondary),
            onPressed: _addCommentOptimistic,
          ),
        ],
      ),
    );
  }
}

