import 'package:flutter/material.dart';
import '../models/story_model.dart';
import '../widgets/shimmer_story.dart';
import 'story_avatar.dart';

class StoryTray extends StatelessWidget {
  const StoryTray({
    super.key,
    required this.stories,
    required this.isLoading,
    this.onStoryTap,
  });

  final List<StoryModel> stories;
  final bool isLoading;
  final void Function(StoryModel)? onStoryTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 105,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark ? const Color(0xFF262626) : const Color(0xFFDBDBDB),
            width: 0.5,
          ),
        ),
      ),
      child: isLoading ? _buildShimmer() : _buildList(),
    );
  }

  Widget _buildShimmer() {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      itemCount: 8,
      itemBuilder: (_, _) => const ShimmerStory(),
    );
  }

  Widget _buildList() {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      itemCount: stories.length,
      itemBuilder: (context, index) {
        final story = stories[index];
        return StoryAvatar(
          story: story,
          onTap: () => onStoryTap?.call(story),
        );
      },
    );
  }
}
