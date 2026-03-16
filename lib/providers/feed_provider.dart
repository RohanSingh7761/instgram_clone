import 'package:flutter/foundation.dart';
import '../models/post_model.dart';
import '../models/story_model.dart';
import '../services/post_repository.dart';

enum FeedStatus { initial, loadingInitial, loaded, loadingMore, error }

class FeedProvider extends ChangeNotifier {
  FeedProvider(this._repository);

  final PostRepository _repository;

  FeedStatus _status = FeedStatus.initial;
  List<PostModel> _posts = [];
  List<StoryModel> _stories = [];
  int _currentPage = 1;
  bool _hasMore = true;
  String? _errorMessage;

  // ---------------------------------------------------------------------------
  // Getters
  // ---------------------------------------------------------------------------
  FeedStatus get status => _status;
  List<PostModel> get posts => List.unmodifiable(_posts);
  List<StoryModel> get stories => List.unmodifiable(_stories);
  bool get hasMore => _hasMore;
  bool get isLoadingInitial => _status == FeedStatus.loadingInitial;
  bool get isLoadingMore => _status == FeedStatus.loadingMore;
  String? get errorMessage => _errorMessage;

  // ---------------------------------------------------------------------------
  // Load initial data (stories + first page of posts)
  // ---------------------------------------------------------------------------
  Future<void> loadInitialData() async {
    if (_status == FeedStatus.loadingInitial) return;
    _status = FeedStatus.loadingInitial;
    _currentPage = 1;
    _hasMore = true;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.fetchStories(),
        _repository.fetchPosts(page: _currentPage),
      ]);
      _stories = results[0] as List<StoryModel>;
      _posts = results[1] as List<PostModel>;
      _currentPage = 2;
      _status = FeedStatus.loaded;
    } catch (e) {
      _errorMessage = e.toString();
      _status = FeedStatus.error;
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Load next page (triggered when 2 posts from bottom)
  // ---------------------------------------------------------------------------
  Future<void> loadMorePosts() async {
    if (_status == FeedStatus.loadingMore || !_hasMore) return;
    _status = FeedStatus.loadingMore;
    notifyListeners();

    try {
      final newPosts = await _repository.fetchPosts(page: _currentPage);
      if (newPosts.isEmpty) {
        _hasMore = false;
      } else {
        _posts = [..._posts, ...newPosts];
        _currentPage++;
        // Stop after page 5 (50 posts) to simulate finite data
        if (_currentPage > 5) _hasMore = false;
      }
      _status = FeedStatus.loaded;
    } catch (e) {
      _errorMessage = e.toString();
      _status = FeedStatus.loaded; // keep showing existing posts
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Stateful interactions
  // ---------------------------------------------------------------------------
  void toggleLike(String postId) {
    final idx = _posts.indexWhere((p) => p.id == postId);
    if (idx == -1) return;
    final post = _posts[idx];
    _posts[idx] = post.copyWith(
      isLiked: !post.isLiked,
      likeCount: post.isLiked ? post.likeCount - 1 : post.likeCount + 1,
    );
    notifyListeners();
  }

  void toggleSave(String postId) {
    final idx = _posts.indexWhere((p) => p.id == postId);
    if (idx == -1) return;
    final post = _posts[idx];
    _posts[idx] = post.copyWith(isSaved: !post.isSaved);
    notifyListeners();
  }
}
