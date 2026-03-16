import 'user_model.dart';

class PostModel {
  final String id;
  final UserModel user;
  final List<String> imageUrls;
  final String caption;
  final String? location;
  int likeCount;
  final int commentCount;
  final String timeAgo;
  bool isLiked;
  bool isSaved;

  PostModel({
    required this.id,
    required this.user,
    required this.imageUrls,
    required this.caption,
    this.location,
    required this.likeCount,
    required this.commentCount,
    required this.timeAgo,
    this.isLiked = false,
    this.isSaved = false,
  });

  PostModel copyWith({bool? isLiked, bool? isSaved, int? likeCount}) {
    return PostModel(
      id: id,
      user: user,
      imageUrls: imageUrls,
      caption: caption,
      location: location,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount,
      timeAgo: timeAgo,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
    );
  }
}
