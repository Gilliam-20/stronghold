import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../controllers/social_controller.dart';
import '../widgets/post_card.dart';
import '../widgets/sheets.dart';
import '../widgets/social_ui.dart';
import 'sparks_view.dart';

/// A single post opened from a grid, followed by "More from" the author.
/// Sparks open in the full-screen vertical player instead.
class PostDetailView extends StatelessWidget {
  const PostDetailView({super.key, required this.postId});
  final String postId;

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SocialController>();
    final post = s.postById(postId);
    if (post == null) {
      return const Scaffold(body: EmptyState(icon: Icons.link_off_rounded, title: 'This post is gone'));
    }
    if (post.isSpark) {
      return Scaffold(backgroundColor: Colors.black, body: SparksView(initialId: post.id));
    }
    final author = s.user(post.authorId);
    final more = s.postsBy(author.id).where((p) => p.id != post.id).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.concrete,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: Column(children: [
          Text(author.username.toUpperCase(), style: AppTextStyles.eyebrow(color: AppColors.fog, size: 11)),
          Text('Posts', style: AppTextStyles.bodyStrong(size: 16)),
        ]),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: CustomScrollView(slivers: [
            SliverToBoxAdapter(child: PostCard(post: post)),
            if (more.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
                  child: Text('More from ${author.username}', style: AppTextStyles.bodyStrong(size: 15)),
                ),
              ),
              PostGridSliver(posts: more, onTap: SocialNav.post),
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ]),
        ),
      ),
    );
  }
}
