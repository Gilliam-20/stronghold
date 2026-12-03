/// Data classes for the social side of STRONGHOLD.
///
/// They're deliberately small and immutable; everything that changes at
/// runtime (likes, saves, follows, seen stories, messages) lives as reactive
/// state in SocialController rather than being mutated on these objects.
library;

class AppUser {
  const AppUser({
    required this.id,
    required this.username,
    required this.name,
    required this.avatar,
    this.bio = '',
    this.followers = 0,
    this.following = 0,
    this.streak = 0,
    this.verified = false,
    this.goals = const [],
    this.highlights = const [],
  });

  final String id;
  final String username;
  final String name;
  final String avatar;
  final String bio;
  final int followers;
  final int following;

  /// Consecutive days the user has checked in on their Daily Fuel.
  final int streak;
  final bool verified;

  /// "Currently chasing" goals shown on the profile.
  final List<String> goals;
  final List<Highlight> highlights;

  AppUser copyWith({String? name, String? bio, int? streak, List<String>? goals}) {
    return AppUser(
      id: id,
      username: username,
      name: name ?? this.name,
      avatar: avatar,
      bio: bio ?? this.bio,
      followers: followers,
      following: following,
      streak: streak ?? this.streak,
      verified: verified,
      goals: goals ?? this.goals,
      highlights: highlights,
    );
  }
}

class Highlight {
  const Highlight(this.title, this.cover);
  final String title;
  final String cover;
}

/// A feed item. [photo] is the classic image/carousel post, [quote] is a
/// typographic card, [win] is a progress milestone ("Day 30 of 75").
enum PostKind { photo, quote, win }

class Post {
  const Post({
    required this.id,
    required this.authorId,
    required this.kind,
    required this.createdAt,
    required this.category,
    this.images = const [],
    this.caption = '',
    this.quote,
    this.quoteBg = 0,
    this.location,
    this.winDay,
    this.winTotal,
    this.winLabel,
    this.baseFuel = 0,
    this.isSpark = false,
    this.audio,
  });

  final String id;
  final String authorId;
  final PostKind kind;
  final DateTime createdAt;
  final String category;

  /// One image = single photo, several = carousel.
  final List<String> images;
  final String caption;
  final String? quote;

  /// Index into the quote-card palette.
  final int quoteBg;
  final String? location;
  final int? winDay;
  final int? winTotal;
  final String? winLabel;

  /// "Fuel" is this app's like. This is the count before the current user's own.
  final int baseFuel;

  /// Sparks are the full-screen vertical posts (the reels-style tab).
  final bool isSpark;
  final String? audio;

  String? get cover => images.isEmpty ? null : images.first;
}

class Comment {
  const Comment({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.text,
    required this.createdAt,
    this.likes = 0,
  });

  final String id;
  final String postId;
  final String authorId;
  final String text;
  final DateTime createdAt;
  final int likes;
}

class Story {
  const Story({required this.id, required this.image, required this.createdAt, this.text});
  final String id;
  final String image;
  final DateTime createdAt;

  /// Optional overlay line, usually the quote someone is running with today.
  final String? text;
}

class StoryGroup {
  StoryGroup({required this.userId, required this.stories});
  final String userId;
  final List<Story> stories;
}

enum ActivityType { fuel, comment, follow, mention, milestone }

class Activity {
  const Activity({
    required this.type,
    required this.actorId,
    required this.createdAt,
    this.postId,
    this.text = '',
  });

  final ActivityType type;
  final String actorId;
  final DateTime createdAt;
  final String? postId;
  final String text;
}

class Message {
  const Message({required this.fromMe, required this.text, required this.at, this.sharedPostId});
  final bool fromMe;
  final String text;
  final DateTime at;
  final String? sharedPostId;
}
