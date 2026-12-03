import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/social_format.dart';
import '../../../data/models/social/social_models.dart';
import '../controllers/social_controller.dart';
import '../widgets/sheets.dart';
import '../widgets/social_ui.dart';

/// Sparks: full-screen vertical posts you swipe through one at a time.
///
/// There's no video pipeline yet, so each Spark is a photo with a slow
/// push-in plus a big quote overlay. Tap pauses, double-tap fuels.
class SparksView extends StatelessWidget {
  const SparksView({super.key, this.initialId});
  final String? initialId;

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SocialController>();
    final sparks = s.sparks;
    final start = initialId == null ? 0 : sparks.indexWhere((p) => p.id == initialId).clamp(0, sparks.length - 1);
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Stack(children: [
            PageView.builder(
              controller: PageController(initialPage: start),
              scrollDirection: Axis.vertical,
              itemCount: sparks.length,
              itemBuilder: (context, i) => SparkPage(post: sparks[i]),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
                child: Row(children: [
                  if (Navigator.of(context).canPop() && initialId != null)
                    IconButton(onPressed: Get.back, icon: const Icon(Icons.arrow_back_rounded, color: Colors.white)),
                  Text('Sparks', style: AppTextStyles.titleCard(size: 24, color: Colors.white)),
                  const Spacer(),
                  IconButton(
                    onPressed: () => SocialNav.toast('Recording Sparks is coming soon'),
                    icon: const Icon(Icons.photo_camera_outlined, color: Colors.white),
                  ),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class SparkPage extends StatefulWidget {
  const SparkPage({super.key, required this.post});
  final Post post;

  @override
  State<SparkPage> createState() => _SparkPageState();
}

class _SparkPageState extends State<SparkPage> with SingleTickerProviderStateMixin {
  final _s = Get.find<SocialController>();
  late final _zoom = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat(reverse: true);
  bool _paused = false;
  int _burst = 0;

  Post get post => widget.post;

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  void _togglePause() {
    setState(() => _paused = !_paused);
    _paused ? _zoom.stop() : _zoom.repeat(reverse: true);
  }

  @override
  Widget build(BuildContext context) {
    final author = _s.user(post.authorId);
    return GestureDetector(
      onTap: _togglePause,
      onDoubleTap: () {
        _s.fuel(post.id);
        setState(() => _burst++);
      },
      child: Stack(fit: StackFit.expand, children: [
        AnimatedBuilder(
          animation: _zoom,
          builder: (context, child) => Transform.scale(scale: 1 + _zoom.value * 0.12, child: child),
          child: post.cover != null ? NetImage(post.cover!) : const ColoredBox(color: AppColors.surface),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x88000000), Color(0x33000000), Color(0x55000000), Color(0xCC000000)],
            ),
          ),
        ),
        if (post.quote != null)
          Align(
            alignment: const Alignment(0, -0.15),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Text(
                post.quote!.toUpperCase(),
                textAlign: TextAlign.center,
                style: AppTextStyles.headline(size: 34, color: Colors.white).copyWith(
                  shadows: const [Shadow(blurRadius: 18, color: Colors.black54)],
                ),
              ),
            ),
          ),
        Center(child: FuelBurst(trigger: _burst, size: 130)),
        if (_paused)
          const Center(child: Icon(Icons.play_arrow_rounded, size: 84, color: Colors.white70)),
        Positioned(right: 8, bottom: 24, child: _sideActions(author)),
        Positioned(left: 16, right: 80, bottom: 24, child: _info(author)),
      ]),
    );
  }

  Widget _sideActions(AppUser author) {
    Widget action(Widget icon, String label, VoidCallback onTap) => Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: GestureDetector(
            onTap: onTap,
            child: Column(children: [
              icon,
              const SizedBox(height: 4),
              Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
            ]),
          ),
        );

    return Obx(() {
      final on = _s.fuelled.contains(post.id);
      final saved = _s.saved.contains(post.id);
      return Column(children: [
        action(
          Icon(on ? Icons.local_fire_department_rounded : Icons.local_fire_department_outlined,
              size: 34, color: on ? AppColors.caution : Colors.white),
          SocialFormat.compact(_s.fuelCount(post)),
          () => _s.toggleFuel(post.id),
        ),
        action(
          const Icon(Icons.mode_comment_outlined, size: 30, color: Colors.white),
          SocialFormat.compact(_s.commentCount(post.id)),
          () => SocialNav.comments(post),
        ),
        action(const Icon(Icons.send_outlined, size: 29, color: Colors.white), 'Share', () => SocialNav.share(post)),
        action(
          Icon(saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, size: 30, color: Colors.white),
          saved ? 'Saved' : 'Save',
          () => _s.toggleSave(post.id),
        ),
        action(const Icon(Icons.more_horiz_rounded, size: 28, color: Colors.white), '', () => SocialNav.more(post)),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(width: 30, height: 30, child: NetImage(author.avatar)),
        ),
      ]);
    });
  }

  Widget _info(AppUser author) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Row(children: [
        SocialAvatar(url: author.avatar, size: 32, onTap: () => SocialNav.profile(author.id)),
        const SizedBox(width: 8),
        Flexible(
          child: GestureDetector(onTap: () => SocialNav.profile(author.id), child: UsernameText(author, size: 14)),
        ),
        const SizedBox(width: 10),
        if (!_s.isMe(author.id))
          Obx(() {
            final f = _s.following.contains(author.id);
            return GestureDetector(
              onTap: () => _s.toggleFollow(author.id),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white70),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(f ? 'Following' : 'Follow',
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
              ),
            );
          }),
      ]),
      const SizedBox(height: 10),
      Text(post.caption, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 14)),
      if (post.audio != null) ...[
        const SizedBox(height: 8),
        Row(children: [
          const Icon(Icons.graphic_eq_rounded, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Flexible(child: Text(post.audio!, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 13))),
        ]),
      ],
    ]);
  }
}
