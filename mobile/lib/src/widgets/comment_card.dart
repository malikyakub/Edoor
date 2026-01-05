import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CommentCard extends StatelessWidget {
  final String userName;
  final String userAvatarUrl;
  final String comment;
  final int likes;
  final int dislikes;
  final VoidCallback? onLike;
  final VoidCallback? onDislike;

  const CommentCard({
    Key? key,
    required this.userName,
    this.userAvatarUrl =
        'https://i.pinimg.com/736x/c3/d5/e0/c3d5e0aa14fc6434e3eeba1f777041bd.jpg',
    required this.comment,
    required this.likes,
    required this.dislikes,
    this.onLike,
    this.onDislike,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).colorScheme.secondary.withOpacity(0.5),
        ),
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundImage: NetworkImage(userAvatarUrl),
                radius: 20,
              ),
              const SizedBox(width: 10),
              Text(
                userName,
                style: GoogleFonts.lato(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(comment, style: GoogleFonts.lato(fontSize: 14)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: Icon(
                  likes > 0 ? Icons.thumb_up : Icons.thumb_up_outlined, // Basic visual cue
                  color: Colors.green,
                  size: 18,
                ),
                onPressed: onLike,
              ),
              const SizedBox(width: 4),
              Text(likes.toString()),
              const SizedBox(width: 16),
              IconButton(
                icon: Icon(
                  dislikes > 0 ? Icons.thumb_down : Icons.thumb_down_outlined, // Basic visual cue
                  color: Colors.red,
                  size: 18,
                ),
                onPressed: onDislike,
              ),
              const SizedBox(width: 4),
              Text(dislikes.toString()),
            ],
          ),
        ],
      ),
    );
  }
}
