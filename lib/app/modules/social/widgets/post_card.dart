import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/social_format.dart';
import '../../../data/models/social/social_models.dart';
import '../controllers/social_controller.dart';
import 'sheets.dart';
import 'social_ui.dart';

/// One feed post: header, media (photo / carousel / quote / win), action
/// row, fuel count, caption and comment preview.
class PostCard extends StatefulWidget {
  const PostCard({super.key, required this.post});
  final Post post;

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  final _s = Get.find<SocialController>();
  int _burst = 0;
  int _page = 0;
  bool _expanded = false;

  Post get post => widget.post;

  void _doubleTapFuel() {
    _s.fuel(post.id);
    setState(() => _burst++);
  }

  @override
  Widget build(BuildContext context) {
    final author = _s.user(post.authorId);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _header(author),
      GestureDetector(
        onDoubleTap: _doubleTapFuel,
        child: AspectRatio(
          aspectRatio: 1,
          child: Stack(alignment: Alignment.center, children: [
            Positioned.fill(child: _media(author)),
            FuelBurst(trigger: _burst),
          ]),
        ),
      ),
      _actions(),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          FuelLine(post: post),
          const SizedBox(height: 4),
          _caption(author),
          Obx(() {
            final n = _s.commentCount(post.id);
            if (n == 0) return const SizedBox.shrink();
            return GestureDetector(
              onTap: () => SocialNav.comments(post),
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(n == 1 ? 'View 1 comment' : 'View all $n comments', style: AppTextStyles.body(size: 14).copyWith(height: 1.2)),
              ),
            );
          }),
          const SizedBox(height: 6),
          Text(SocialFormat.agoLong(post.createdAt), style: AppTextStyles.caption(size: 12)),
          const SizedBox(height: 18),
        ]),
      ),
    ]);
  }

  Widget _header(AppUser author) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      child: Row(children: [
        Obx(() => SocialAvatar(
              url: author.avatar,
              size: 34,
              ring: _s.userHasUnseenStory(author.id) ? true : null,
              onTap: () => SocialNav.profile(author.id),
            )),
        const SizedBox(width: 10),
        Expanded(
          child: GestureDetector(
            onTap: () => SocialNav.profile(author.id),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              UsernameText(author, size: 14),
              Text(
                [post.category, if (post.location != null) post.location].join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption(color: AppColors.fog, size: 12),
              ),
            ]),
          ),
        ),
        if (!_s.isMe(author.id))
          Obx(() => _s.following.contains(author.id)
              ? const SizedBox.shrink()
              : TextButton(
                  onPressed: () => _s.toggleFollow(author.id),
                  child: const Text('Follow', style: TextStyle(color: AppColors.caution, fontWeight: FontWeight.w700)),
                )),
        IconButton(
          icon: const Icon(Icons.more_horiz_rounded, color: AppColors.bone),
          onPressed: () => SocialNav.more(post),
        ),
      ]),
    );
  }

  Widget _media(AppUser author) {
    switch (post.kind) {
      case PostKind.quote:
        return QuoteCard(quote: post.quote ?? '', bg: post.quoteBg, author: author.username);
      case PostKind.win:
        return _WinMedia(post: post);
      case PostKind.photo:
        if (post.images.length == 1) return NetImage(post.images.first);
        return Stack(children: [
          PageView.builder(
            itemCount: post.images.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) => NetImage(post.images[i]),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)),
              child: Text('${_page + 1}/${post.images.length}', style: AppTextStyles.caption(color: Colors.white, size: 12)),
            ),
          ),
        ]);
    }
  }

  Widget _actions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(children: [
        Obx(() {
          final on = _s.fuelled.contains(post.id);
          return IconButton(
            tooltip: 'Fuel',
            onPressed: () => _s.toggleFuel(post.id),
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
              child: Icon(
                on ? Icons.local_fire_department_rounded : Icons.local_fire_department_outlined,
                key: ValueKey(on),
                size: 28,
                color: on ? AppColors.caution : AppColors.bone,
              ),
            ),
          );
        }),
        IconButton(
          tooltip: 'Comment',
          onPressed: () => SocialNav.comments(post),
          icon: const Icon(Icons.mode_comment_outlined, size: 25, color: AppColors.bone),
        ),
        IconButton(
          tooltip: 'Share',
          onPressed: () => SocialNav.share(post),
          icon: const Icon(Icons.send_outlined, size: 25, color: AppColors.bone),
        ),
        const Spacer(),
        if (post.images.length > 1)
          Row(children: [
            for (var i = 0; i < post.images.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 2),
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == _page ? AppColors.caution : AppColors.fogDim,
                ),
              ),
          ]),
        const Spacer(),
        Obx(() {
          final on = _s.saved.contains(post.id);
          return IconButton(
            tooltip: 'Save',
            onPressed: () => _s.toggleSave(post.id),
            icon: Icon(on ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, size: 27, color: AppColors.bone),
          );
        }),
      ]),
    );
  }

  Widget _caption(AppUser author) {
    if (post.caption.isEmpty) return const SizedBox.shrink();
    final long = post.caption.length > 110 || post.caption.contains('\n');
    final text = !_expanded && long
        ? '${post.caption.split('\n').first.characters.take(100)}… '
        : post.caption;
    return GestureDetector(
      onTap: () => setState(() => _expanded = true),
      child: Text.rich(
        TextSpan(children: [
          TextSpan(text: '${author.username} ', style: const TextStyle(fontWeight: FontWeight.w700)),
          ..._withTags(text),
          if (!_expanded && long) const TextSpan(text: 'more', style: TextStyle(color: AppColors.fog)),
        ]),
        style: AppTextStyles.body(color: AppColors.bone, size: 14).copyWith(height: 1.4),
      ),
    );
  }

  /// Hashtags and mentions get the accent colour.
  static List<TextSpan> _withTags(String text) {
    final spans = <TextSpan>[];
    final re = RegExp(r'([#@][\w.]+)');
    var last = 0;
    for (final m in re.allMatches(text)) {
      if (m.start > last) spans.add(TextSpan(text: text.substring(last, m.start)));
      spans.add(TextSpan(text: m.group(0), style: const TextStyle(color: AppColors.caution)));
      last = m.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
    return spans;
  }
}

/// Milestone post: photo with a "DAY x / y" progress overlay.
class _WinMedia extends StatelessWidget {
  const _WinMedia({required this.post});
  final Post post;

  @override
  Widget build(BuildContext context) {
    final day = post.winDay ?? 0;
    final total = post.winTotal ?? 1;
    final done = day >= total;
    return Stack(fit: StackFit.expand, children: [
      if (post.cover != null) NetImage(post.cover!) else const ColoredBox(color: AppColors.surface),
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.transparent, Color(0xDD000000)],
          ),
        ),
      ),
      Positioned(
        left: 18,
        right: 18,
        bottom: 18,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            color: AppColors.caution,
            child: Text(done ? 'GOAL COMPLETE' : 'MILESTONE', style: AppTextStyles.eyebrow(color: AppColors.onCaution, size: 11)),
          ),
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(children: [
              TextSpan(text: 'DAY $day', style: AppTextStyles.display(size: 46)),
              TextSpan(text: '  / $total', style: AppTextStyles.data(color: AppColors.fog, size: 20)),
            ]),
          ),
          const SizedBox(height: 4),
          Text(post.winLabel ?? '', style: AppTextStyles.bodyStrong(size: 15)),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: (day / total).clamp(0, 1).toDouble(),
              minHeight: 6,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation(AppColors.caution),
            ),
          ),
        ]),
      ),
    ]);
  }
}
