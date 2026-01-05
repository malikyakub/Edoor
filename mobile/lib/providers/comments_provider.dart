import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';

class CommentsProvider {
  final SupabaseClient _client = SupabaseService.client;

  /// Fetches all comments for a given candidate.
  Future<List<Map<String, dynamic>>> getComments(String candidateId) async {
    try {
      final response = await _client
          .from('comments')
          .select()
          .eq('candidate_id', candidateId)
          .eq('is_deleted', false)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      // In a real app, you'd handle this error more gracefully
      print('Error fetching comments: $e');
      return [];
    }
  }

  /// Gets the total count of comments for a given candidate.
  Future<int> getCommentCount(String candidateId) async {
    try {
      final count = await _client
          .from('comments')
          .count()
          .eq('candidate_id', candidateId)
          .eq('is_deleted', false);
      return count;
    } catch (e) {
      print('Error counting comments: $e');
      return 0;
    }
  }

  /// Adds a new comment for a candidate.
  Future<void> addComment({
    required String candidateId,
    required String commentText,
  }) async {
    final currentUser = _client.auth.currentUser;
    if (currentUser == null) {
      throw Exception('User must be logged in to comment.');
    }

    try {
      // Fetch user profile to get name and avatar for denormalization
      final profileResponse = await _client
          .from('profiles')
          .select('full_name, profile_image_url')
          .eq('id', currentUser.id)
          .single();

      final Map<String, dynamic> commentData = {
        'candidate_id': candidateId,
        'user_id': currentUser.id,
        'comment': commentText,
        'user_name': profileResponse['full_name'] ?? 'Anonymous',
        'user_avatar_url': profileResponse['profile_image_url'],
      };

      await _client.from('comments').insert(commentData);
    } catch (e) {
      print('Error adding comment: $e');
      rethrow;
    }
  }

  /// Toggles a reaction ('like' or 'dislike') on a comment for the current user.
  ///
  /// This function handles adding, removing, or changing a reaction and updates
  /// the counts on the 'comments' table accordingly.
  Future<void> toggleReaction({
    required String commentId,
    required String reactionType, // 'like' or 'dislike'
  }) async {
    final currentUser = _client.auth.currentUser;
    if (currentUser == null) {
      throw Exception('User must be logged in to react.');
    }
    final userId = currentUser.id;

    try {
      // Check for an existing reaction from this user on this comment
      final existingReaction = await _client
          .from('comment_reactions')
          .select('reaction')
          .eq('comment_id', commentId)
          .eq('user_id', userId)
          .maybeSingle();

      if (existingReaction == null) {
        // No previous reaction: insert a new one
        await _client
            .from('comment_reactions')
            .insert({'comment_id': commentId, 'user_id': userId, 'reaction': reactionType});
      } else {
        final currentReaction = existingReaction['reaction'];
        if (currentReaction == reactionType) {
          // Same reaction clicked again: remove the reaction (unlike/undislike)
          await _client
              .from('comment_reactions')
              .delete()
              .match({'comment_id': commentId, 'user_id': userId});
        } else {
          // Different reaction clicked: update to the new reaction
          await _client
              .from('comment_reactions')
              .update({'reaction': reactionType})
              .match({'comment_id': commentId, 'user_id': userId});
        }
      }

      // After changing reactions, recount and update the main comments table
      await _updateCommentReactionCounts(commentId);
    } catch (e) {
      print('Error toggling reaction: $e');
      rethrow;
    }
  }

  /// Recalculates and updates the 'likes' and 'dislikes' counts on the comments table.
  Future<void> _updateCommentReactionCounts(String commentId) async {
    try {
      // Count likes
      final likeCount = await _client
          .from('comment_reactions')
          .count()
          .eq('comment_id', commentId)
          .eq('reaction', 'like');

      // Count dislikes
      final dislikeCount = await _client
          .from('comment_reactions')
          .count()
          .eq('comment_id', commentId)
          .eq('reaction', 'dislike');

      // Update the comments table with the new counts
      await _client
          .from('comments')
          .update({'likes': likeCount, 'dislikes': dislikeCount})
          .eq('id', commentId);
          
    } catch (e) {
      print('Error updating reaction counts: $e');
      // Not rethrowing here as the primary action (toggling) might have succeeded
    }
  }
}
