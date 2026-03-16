import 'user_model.dart';

class StoryModel {
  final String id;
  final UserModel user;
  final bool isSeen;
  final bool isOwn;

  const StoryModel({
    required this.id,
    required this.user,
    this.isSeen = false,
    this.isOwn = false,
  });
}
