
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CommentCard extends StatefulWidget {
  final String userName;
  final String userAvatarUrl;
  final String comment;
  final int likes;
  final int dislikes;

  const CommentCard({
    Key? key,
    required this.userName,
    this.userAvatarUrl = 'https://i.pinimg.com/736x/c3/d5/e0/c3d5e0aa14fc6434e3eeba1f777041bd.jpg',
    required this.comment,
    required this.likes,
    required this.dislikes,
  }) : super(key: key);

  @override
  _CommentCardState createState() => _CommentCardState();
}

class _CommentCardState extends State<CommentCard> {
  bool _isLiked = false;
  bool _isDisliked = false;
  late int _likes;
  late int _dislikes;

  @override
  void initState() {
    super.initState();
    _likes = widget.likes;
    _dislikes = widget.dislikes;
  }

  void _toggleLike() {
    setState(() {
      if (_isLiked) {
        _likes--;
        _isLiked = false;
      } else {
        _likes++;
        _isLiked = true;
        if (_isDisliked) {
          _dislikes--;
          _isDisliked = false;
        }
      }
    });
  }

  void _toggleDislike() {
    setState(() {
      if (_isDisliked) {
        _dislikes--;
        _isDisliked = false;
      } else {
        _dislikes++;
        _isDisliked = true;
        if (_isLiked) {
          _likes--;
          _isLiked = false;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.secondary.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundImage: NetworkImage(widget.userAvatarUrl),
                radius: 20,
              ),
              const SizedBox(width: 10),
              Text(
                widget.userName,
                style: GoogleFonts.lato(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            widget.comment,
            style: GoogleFonts.lato(fontSize: 14),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: Icon(
                  _isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
                  color:  Colors.green,
                  size: 18,
                ),
                onPressed: _toggleLike,
              ),
              const SizedBox(width: 4),
              Text(_likes.toString()),
              const SizedBox(width: 16),
              IconButton(
                icon: Icon(
                  _isDisliked ? Icons.thumb_down : Icons.thumb_down_outlined,
                  color: Colors.red,
                  size: 18,
                ),
                onPressed: _toggleDislike,
              ),
              const SizedBox(width: 4),
              Text(_dislikes.toString()),
            ],
          ),
        ],
      ),
    );
  }
}
