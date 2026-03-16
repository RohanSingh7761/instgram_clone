import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../components/home_post.dart';
import '../components/story_tray.dart';
import '../providers/feed_provider.dart';
import '../widgets/shimmer_post_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);

    // Load initial data on first build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FeedProvider>().loadInitialData();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // Trigger load more when 2 posts from the bottom
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxExtent = _scrollController.position.maxScrollExtent;
    final current = _scrollController.position.pixels;
    // Each post approx 480px tall; 2 posts ≈ 960px from bottom
    if (current >= maxExtent - 960) {
      context.read<FeedProvider>().loadMorePosts();
    }
  }

  void _showSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info_outline, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Text(message,
                style: const TextStyle(fontSize: 13.5, color: Colors.white)),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF262626),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 3),
        elevation: 6,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Make status bar icons match theme
    SystemChrome.setSystemUIOverlayStyle(
      isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark.copyWith(
              statusBarColor: Colors.transparent,
            ),
    );

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF121212) : Colors.white,
      body: SafeArea(
        child: NestedScrollView(
          controller: _scrollController,
          headerSliverBuilder: (context, isScrolled) => [
            _buildAppBar(isDark),
          ],
          body: _buildBody(isDark),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // AppBar
  // ---------------------------------------------------------------------------
  SliverAppBar _buildAppBar(bool isDark) {
    return SliverAppBar(
      pinned: true,
      floating: true,
      snap: true,
      elevation: 0,
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      title: Text(
        'Instagram',
        style: GoogleFonts.lobsterTwo(
          fontSize: 26,
          color: isDark ? Colors.white : Colors.black,
          fontWeight: FontWeight.w400,
        ),
      ),
      actions: [
        IconButton(
          onPressed: () => _showSnackbar(context, 'Notifications coming soon!'),
          icon: Icon(
            Icons.favorite_border,
            color: isDark ? Colors.white : Colors.black,
            size: 26,
          ),
        ),
        IconButton(
          onPressed: () => _showSnackbar(context, 'Messenger coming soon!'),
          icon: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.send_outlined,
                color: isDark ? Colors.white : Colors.black,
                size: 26,
              ),
              // Unread badge
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE1306C),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
      ],
      bottom: PreferredSize(
        preferredSize: Size.zero,
        child: Divider(
          height: 0.5,
          thickness: 0.5,
          color:
              isDark ? const Color(0xFF262626) : const Color(0xFFDBDBDB),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Body
  // ---------------------------------------------------------------------------
  Widget _buildBody(bool isDark) {
    return Consumer<FeedProvider>(
      builder: (context, provider, _) {
        if (provider.isLoadingInitial) {
          return _buildShimmerFeed();
        }
        if (provider.status == FeedStatus.error &&
            provider.posts.isEmpty) {
          return _buildError(provider);
        }
        return _buildFeed(provider, isDark);
      },
    );
  }

  Widget _buildShimmerFeed() {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      itemBuilder: (_, index) => Column(
        children: [
          if (index == 0)
            // Shimmer for stories
            SizedBox(
              height: 105,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                itemCount: 8,
                itemBuilder: (_, _) {
                  // inline shimmer story
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Column(
                      children: [
                        Container(
                          width: 62,
                          height: 62,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey.shade300,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 50,
                          height: 9,
                          color: Colors.grey.shade300,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          const ShimmerPostCard(),
        ],
      ),
    );
  }

  Widget _buildError(FeedProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('Could not load feed',
              style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: provider.loadInitialData,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildFeed(FeedProvider provider, bool isDark) {
    final posts = provider.posts;
    final itemCount = 1 // stories
        +
        posts.length +
        (provider.hasMore || provider.isLoadingMore ? 1 : 0);

    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: itemCount,
      itemBuilder: (context, index) {
        // Index 0 = story tray
        if (index == 0) {
          return StoryTray(
            stories: provider.stories,
            isLoading: provider.isLoadingInitial,
            onStoryTap: (story) => _showSnackbar(
              context,
              story.isOwn
                  ? 'Add to your story — coming soon!'
                  : 'Story viewer coming soon!',
            ),
          );
        }

        final postIndex = index - 1;

        // Loading indicator / end sentinel
        if (postIndex >= posts.length) {
          if (provider.isLoadingMore) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFF0095F6),
                  ),
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        }

        final post = posts[postIndex];
        return HomePost(
          key: ValueKey(post.id),
          post: post,
          onLike: () => provider.toggleLike(post.id),
          onSave: () => provider.toggleSave(post.id),
          onComment: () =>
              _showSnackbar(context, 'Comments section coming soon!'),
          onShare: () => _showSnackbar(context, 'Share coming soon!'),
        );
      },
    );
  }
}
