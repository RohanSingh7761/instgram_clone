import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../models/post_model.dart';
import '../widgets/pinch_zoom_image.dart';

class HomePost extends StatefulWidget {
  const HomePost({
    super.key,
    required this.post,
    required this.onLike,
    required this.onSave,
    required this.onComment,
    required this.onShare,
  });

  final PostModel post;
  final VoidCallback onLike;
  final VoidCallback onSave;
  final VoidCallback onComment;
  final VoidCallback onShare;

  @override
  State<HomePost> createState() => _HomePostState();
}

class _HomePostState extends State<HomePost>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _heartController;
  late Animation<double> _heartScale;
  bool _showHeart = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _heartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _heartScale = TweenSequence<double>([
      TweenSequenceItem(
          tween: Tween(begin: 0.0, end: 1.3)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 40),
      TweenSequenceItem(
          tween: Tween(begin: 1.3, end: 1.0)
              .chain(CurveTween(curve: Curves.elasticOut)),
          weight: 30),
      TweenSequenceItem(
          tween: Tween(begin: 1.0, end: 0.0)
              .chain(CurveTween(curve: Curves.easeIn)),
          weight: 30),
    ]).animate(_heartController)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          if (mounted) setState(() => _showHeart = false);
          _heartController.reset();
        }
      });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _heartController.dispose();
    super.dispose();
  }

  void _handleDoubleTap() {
    if (!widget.post.isLiked) widget.onLike();
    setState(() => _showHeart = true);
    _heartController.forward();
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    }
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(textColor),
        _buildImageSection(),
        _buildActionBar(isDark),
        _buildPostInfo(textColor, isDark),
        Divider(
          height: 1,
          thickness: 0.3,
          color: isDark ? const Color(0xFF262626) : const Color(0xFFDBDBDB),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Header
  // ---------------------------------------------------------------------------
  Widget _buildHeader(Color textColor) {
    final post = widget.post;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          // Avatar with gradient ring (simulating story availability)
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFf09433),
                  Color(0xFFe6683c),
                  Color(0xFFdc2743),
                  Color(0xFFbc1888),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(1.5),
              child: ClipOval(
                child: CachedNetworkImage(
                  imageUrl: post.user.avatarUrl,
                  width: 33,
                  height: 33,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => Container(color: Colors.grey.shade300),
                  errorWidget: (_, _, _) =>
                      const Icon(Icons.person, color: Colors.white),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Username + location
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      post.user.username,
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                      ),
                    ),
                    if (post.user.isVerified) ...[
                      const SizedBox(width: 4),
                      const Icon(Icons.verified,
                          color: Color(0xFF0095F6), size: 14),
                    ],
                  ],
                ),
                if (post.location != null)
                  Text(
                    post.location!,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
              ],
            ),
          ),
          // Three-dot menu
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.more_horiz, color: textColor),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Image / Carousel section
  // ---------------------------------------------------------------------------
  Widget _buildImageSection() {
    final images = widget.post.imageUrls;
    final isCarousel = images.length > 1;

    return Stack(
      alignment: Alignment.center,
      children: [
        // Image(s)
        SizedBox(
          height: 380,
          child: isCarousel
              ? PageView.builder(
                  controller: _pageController,
                  itemCount: images.length,
                  itemBuilder: (_, i) =>
                      _buildSingleImage(images[i]),
                )
              : _buildSingleImage(images.first),
        ),

        // Dot indicator for carousel
        if (isCarousel)
          Positioned(
            bottom: 10,
            child: AnimatedBuilder(
              animation: _pageController,
              builder: (_, _) => SmoothPageIndicator(
                controller: _pageController,
                count: images.length,
                effect: const WormEffect(
                  dotHeight: 6,
                  dotWidth: 6,
                  activeDotColor: Color(0xFF0095F6),
                  dotColor: Colors.white54,
                  spacing: 5,
                ),
              ),
            ),
          ),

        // Heart burst animation on double-tap
        if (_showHeart)
          IgnorePointer(
            child: ScaleTransition(
              scale: _heartScale,
              child: const Icon(
                Icons.favorite,
                color: Colors.white,
                size: 90,
                shadows: [Shadow(color: Colors.black26, blurRadius: 10)],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSingleImage(String url) {
    return GestureDetector(
      onDoubleTap: _handleDoubleTap,
      child: PinchZoomImage(
        child: CachedNetworkImage(
          imageUrl: url,
          width: double.infinity,
          height: 380,
          fit: BoxFit.cover,
          placeholder: (_, _) => Container(
            color: Colors.grey.shade300,
            width: double.infinity,
            height: 380,
            child: const Center(
              child: CircularProgressIndicator(
                strokeWidth: 1.5,
                color: Colors.grey,
              ),
            ),
          ),
          errorWidget: (_, _, _) => Container(
            color: Colors.grey.shade400,
            width: double.infinity,
            height: 380,
            child: const Icon(Icons.broken_image,
                color: Colors.white70, size: 40),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Action bar
  // ---------------------------------------------------------------------------
  Widget _buildActionBar(bool isDark) {
    final iconColor = isDark ? Colors.white : Colors.black;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          // Like
          _ActionButton(
            icon: widget.post.isLiked
                ? Icons.favorite
                : Icons.favorite_border,
            color: widget.post.isLiked ? Colors.red : iconColor,
            onTap: widget.onLike,
          ),
          const SizedBox(width: 4),
          // Comment
          _ActionButton(
            icon: Icons.mode_comment_outlined,
            color: iconColor,
            onTap: widget.onComment,
          ),
          const SizedBox(width: 4),
          // Share
          _ActionButton(
            icon: Icons.send_outlined,
            color: iconColor,
            onTap: widget.onShare,
          ),
          const Spacer(),
          // Save
          _ActionButton(
            icon: widget.post.isSaved
                ? Icons.bookmark
                : Icons.bookmark_border,
            color: widget.post.isSaved ? iconColor : iconColor,
            onTap: widget.onSave,
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Post info (likes, caption, comments, time)
  // ---------------------------------------------------------------------------
  Widget _buildPostInfo(Color textColor, bool isDark) {
    final post = widget.post;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Like count
          Text(
            '${_formatCount(post.likeCount)} likes',
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
            ),
          ),
          const SizedBox(height: 3),
          // Caption
          _CaptionText(
            username: post.user.username,
            caption: post.caption,
            textColor: textColor,
          ),
          const SizedBox(height: 4),
          // Comments link
          GestureDetector(
            onTap: widget.onComment,
            child: Text(
              'View all ${_formatCount(post.commentCount)} comments',
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ),
          const SizedBox(height: 3),
          // Time
          Text(
            post.timeAgo.toUpperCase(),
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 10,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Reusable icon action button with tap animation
// ---------------------------------------------------------------------------
class _ActionButton extends StatefulWidget {
  const _ActionButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 140));
    _scale = Tween<double>(begin: 1.0, end: 0.75)
        .chain(CurveTween(curve: Curves.easeInOut))
        .animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _handleTap() {
    _ctrl.forward().then((_) => _ctrl.reverse());
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: ScaleTransition(
        scale: _scale,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(widget.icon, size: 26, color: widget.color),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Caption with expandable "more" overflow
// ---------------------------------------------------------------------------
class _CaptionText extends StatefulWidget {
  const _CaptionText({
    required this.username,
    required this.caption,
    required this.textColor,
  });
  final String username;
  final String caption;
  final Color textColor;

  @override
  State<_CaptionText> createState() => _CaptionTextState();
}

class _CaptionTextState extends State<_CaptionText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    const maxChars = 80;
    final short = widget.caption.length > maxChars && !_expanded;
    final display = short
        ? '${widget.caption.substring(0, maxChars)}...'
        : widget.caption;

    return RichText(
      text: TextSpan(
        style: TextStyle(color: widget.textColor, fontSize: 13.5),
        children: [
          TextSpan(
            text: '${widget.username}  ',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          TextSpan(text: display),
          if (short)
            WidgetSpan(
              child: GestureDetector(
                onTap: () => setState(() => _expanded = true),
                child: const Text(
                  ' more',
                  style: TextStyle(color: Colors.grey, fontSize: 13.5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
