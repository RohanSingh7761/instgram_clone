import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/story_model.dart';

class StoryAvatar extends StatelessWidget {
  const StoryAvatar({super.key, required this.story, this.onTap});

  final StoryModel story;
  final VoidCallback? onTap;

  static const _gradientColors = [
    Color(0xFFf09433),
    Color(0xFFe6683c),
    Color(0xFFdc2743),
    Color(0xFFcc2366),
    Color(0xFFbc1888),
  ];

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildRing(),
            const SizedBox(height: 5),
            SizedBox(
              width: 60,
              child: Text(
                story.isOwn ? 'Your story' : story.user.username,
                style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : Colors.black87,
                  overflow: TextOverflow.ellipsis,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRing() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Gradient ring (only when not seen and not own)
        Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: (!story.isSeen && !story.isOwn)
                ? const LinearGradient(
                    colors: _gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: story.isSeen
                ? Colors.grey.withValues(alpha: 0.4)
                : story.isOwn
                    ? Colors.transparent
                    : null,
          ),
        ),
        // White gap between ring and avatar
        Builder(builder: (ctx) {
          final bg = Theme.of(ctx).scaffoldBackgroundColor;
          return Container(
            width: 63,
            height: 63,
            decoration: BoxDecoration(shape: BoxShape.circle, color: bg),
          );
        }),
        // Avatar
        ClipOval(
          child: CachedNetworkImage(
            imageUrl: story.user.avatarUrl,
            width: 58,
            height: 58,
            fit: BoxFit.cover,
            placeholder: (_, _) => Container(
              width: 58,
              height: 58,
              color: Colors.grey.shade300,
            ),
            errorWidget: (_, _, _) => Container(
              width: 58,
              height: 58,
              color: Colors.grey.shade400,
              child: const Icon(Icons.person, color: Colors.white),
            ),
          ),
        ),
        // "+" badge for own story
        if (story.isOwn)
          Positioned(
            bottom: 2,
            right: 2,
            child: Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF0095F6),
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 14),
            ),
          ),
      ],
    );
  }
}
