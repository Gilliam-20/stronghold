import 'dart:async';
import 'dart:math';

import 'package:get/get.dart';

import '../../../data/models/social/social_models.dart';
import '../../../data/repositories/social_repository.dart';

/// App-wide social state: who you follow, what you've fuelled and saved,
/// comments, stories, DMs, and the Daily Fuel streak.
///
/// It's registered permanently so every screen (feed, sparks, profile,
/// post detail, story viewer) reads and writes the same source of truth.
class SocialController extends GetxController {
  SocialController(this._repo);

  final SocialRepository _repo;

  static const meId = SocialRepository.meId;

  final users = <String, AppUser>{}.obs;
  final posts = <Post>[].obs;
  final comments = <Comment>[].obs;
  final storyGroups = <StoryGroup>[].obs;
  final myStories = <Story>[].obs;
  final activity = <Activity>[].obs;
  final conversations = <String, List<Message>>{}.obs;

  final fuelled = <String>{}.obs;
  final saved = <String>{}.obs;
  final following = <String>{}.obs;
  final likedComments = <String>{}.obs;
  final seenStories = <String>{}.obs;
  final unreadChats = <String>{}.obs;

  /// Whether today's Daily Fuel has been checked in.
  final checkedInToday = false.obs;
  final hasNewActivity = true.obs;

  final _rand = Random();

  @override
  void onInit() {
    super.onInit();
    for (final u in _repo.users()) {
      users[u.id] = u;
    }
    posts.assignAll(_repo.posts()..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
    comments.assignAll(_repo.comments());
    storyGroups.assignAll(_repo.stories());
    activity.assignAll(_repo.activity());
    conversations.assignAll(_repo.conversations());
    following.assignAll(_repo.initialFollowing());
    unreadChats.addAll(['kevo', 'mara']);
  }

  // ---------------------------------------------------------------- users

  AppUser get me => users[meId]!;
  AppUser user(String id) => users[id]!;
  bool isMe(String id) => id == meId;

  int followerCount(String id) {
    final base = user(id).followers;
    return base + (following.contains(id) ? 1 : 0);
  }

  int followingCount(String id) => isMe(id) ? following.length : user(id).following;

  void toggleFollow(String id) {
    if (isMe(id)) return;
    following.contains(id) ? following.remove(id) : following.add(id);
  }

  void updateProfile({required String name, required String bio, required List<String> goals}) {
    users[meId] = me.copyWith(name: name, bio: bio, goals: goals);
  }

  /// Accounts you don't follow yet, for the "Suggested for you" rail.
  List<AppUser> get suggestions =>
      users.values.where((u) => !isMe(u.id) && !following.contains(u.id)).toList();

  // ---------------------------------------------------------------- posts

  List<Post> get feedPosts => posts.where((p) => !p.isSpark).toList();
  List<Post> get sparks => posts.where((p) => p.isSpark).toList();
  List<Post> postsBy(String userId, {bool sparksOnly = false}) =>
      posts.where((p) => p.authorId == userId && p.isSpark == sparksOnly).toList();
  List<Post> get savedPosts => posts.where((p) => saved.contains(p.id)).toList();
  Post? postById(String id) => posts.firstWhereOrNull((p) => p.id == id);

  int fuelCount(Post p) => p.baseFuel + (fuelled.contains(p.id) ? 1 : 0);

  void toggleFuel(String postId) {
    fuelled.contains(postId) ? fuelled.remove(postId) : fuelled.add(postId);
  }

  /// Double-tap only ever adds fuel, never removes it.
  void fuel(String postId) => fuelled.add(postId);

  void toggleSave(String postId) {
    saved.contains(postId) ? saved.remove(postId) : saved.add(postId);
  }

  void addPost(Post post, {bool alsoStory = false}) {
    posts.insert(0, post);
    if (alsoStory && post.cover != null) {
      myStories.add(Story(
        id: 'my-${DateTime.now().microsecondsSinceEpoch}',
        image: post.cover!,
        createdAt: DateTime.now(),
        text: post.quote ?? post.winLabel,
      ));
    }
  }

  // ------------------------------------------------------------- comments

  List<Comment> commentsFor(String postId) =>
      comments.where((c) => c.postId == postId).toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  int commentCount(String postId) => comments.where((c) => c.postId == postId).length;

  void addComment(String postId, String text) {
    if (text.trim().isEmpty) return;
    comments.add(Comment(
      id: 'c${DateTime.now().microsecondsSinceEpoch}',
      postId: postId,
      authorId: meId,
      text: text.trim(),
      createdAt: DateTime.now(),
    ));
  }

  void toggleCommentLike(String id) {
    likedComments.contains(id) ? likedComments.remove(id) : likedComments.add(id);
  }

  // -------------------------------------------------------------- stories

  /// Unseen groups first, the way a story tray is normally ordered.
  List<StoryGroup> get orderedStoryGroups {
    final list = [...storyGroups];
    list.sort((a, b) => (groupSeen(a) ? 1 : 0).compareTo(groupSeen(b) ? 1 : 0));
    return list;
  }

  bool groupSeen(StoryGroup g) => g.stories.every((s) => seenStories.contains(s.id));
  bool userHasUnseenStory(String userId) {
    final g = storyGroups.firstWhereOrNull((g) => g.userId == userId);
    return g != null && !groupSeen(g);
  }

  void markSeen(String storyId) => seenStories.add(storyId);

  // --------------------------------------------------------- daily fuel

  String get todaysFuel {
    final day = DateTime.now().difference(DateTime(2026)).inDays;
    return SocialRepository.dailyFuel[day % SocialRepository.dailyFuel.length];
  }

  int get myStreak => me.streak;

  void checkIn() {
    if (checkedInToday.value) return;
    checkedInToday.value = true;
    users[meId] = me.copyWith(streak: me.streak + 1);
    activity.insert(
      0,
      Activity(
        type: ActivityType.milestone,
        actorId: meId,
        createdAt: DateTime.now(),
        text: me.streak % 7 == 0
            ? 'You earned your ${me.streak ~/ 7}-week 🔥 badge. ${me.streak} days straight!'
            : 'Checked in. ${me.streak}-day streak and counting.',
      ),
    );
    hasNewActivity.value = true;
  }

  // ------------------------------------------------------------------ DMs

  List<String> get conversationOrder {
    final ids = conversations.keys.toList();
    ids.sort((a, b) => conversations[b]!.last.at.compareTo(conversations[a]!.last.at));
    return ids;
  }

  void openChat(String userId) {
    conversations.putIfAbsent(userId, () => []);
    unreadChats.remove(userId);
  }

  void sendMessage(String userId, String text, {String? sharedPostId}) {
    if (text.trim().isEmpty && sharedPostId == null) return;
    final list = [...?conversations[userId]];
    list.add(Message(fromMe: true, text: text.trim(), at: DateTime.now(), sharedPostId: sharedPostId));
    conversations[userId] = list;

    // Demo: the other person writes back after a moment.
    Timer(Duration(milliseconds: 1400 + _rand.nextInt(1200)), () {
      final reply = SocialRepository.encouragements[_rand.nextInt(SocialRepository.encouragements.length)];
      conversations[userId] = [
        ...?conversations[userId],
        Message(fromMe: false, text: reply, at: DateTime.now()),
      ];
      if (Get.currentRoute != '/chat/$userId') unreadChats.add(userId);
    });
  }
}
