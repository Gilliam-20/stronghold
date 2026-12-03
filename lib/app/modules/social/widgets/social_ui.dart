import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/social/social_models.dart';

/// Small building blocks shared across the social screens.

/// The story ring runs from caution-yellow into rust: the app's own palette,
/// so an unseen story reads as "fresh" without borrowing anyone's gradient.
const storyRingGradient = LinearGradient(
  begin: Alignment.bottomLeft,
  end: Alignment.topRight,
  colors: [AppColors.rust, Color(0xFFE08A3A), AppColors.caution],
);

/// Backgrounds for quote cards, picked by [Post.quoteBg].
const quoteBackgrounds = <Gradient>[
  LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF1E1F22), Color(0xFF0E0F11)]),
  LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFE8C547), Color(0xFFC1502E)]),
  LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF243B55), Color(0xFF141E30)]),
  LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF3A5A40), Color(0xFF1B2A1E)]),
  LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF6B2D5C), Color(0xFF2A1027)]),
];

Color quoteTextColor(int bg) => bg == 1 ? AppColors.onCaution : AppColors.bone;

/// Network image with a neutral placeholder and a quiet failure state.
class NetImage extends StatelessWidget {
  const NetImage(this.url, {super.key, this.fit = BoxFit.cover});
  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      gaplessPlayback: true,
      // Some placeholder hosts (pravatar) don't send CORS headers; on web
      // this falls back to an <img> element instead of failing.
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      loadingBuilder: (c, child, progress) =>
          progress == null ? child : const ColoredBox(color: AppColors.surface),
      errorBuilder: (c, e, s) => const ColoredBox(
        color: AppColors.surface,
        child: Center(child: Icon(Icons.image_not_supported_outlined, color: AppColors.fogDim)),
      ),
    );
  }
}

/// Circular avatar, optionally wrapped in the story ring.
/// [ring]: null = no ring, true = unseen story, false = seen story (grey).
class SocialAvatar extends StatelessWidget {
  const SocialAvatar({super.key, required this.url, this.size = 32, this.ring, this.onTap});
  final String url;
  final double size;
  final bool? ring;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    Widget img = ClipOval(child: SizedBox(width: size, height: size, child: NetImage(url)));
    if (ring != null) {
      final stroke = size > 50 ? 3.0 : 2.0;
      img = Container(
        padding: EdgeInsets.all(stroke),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: ring! ? storyRingGradient : null,
          color: ring! ? null : AppColors.hairlineStrong,
        ),
        child: Container(
          padding: EdgeInsets.all(stroke),
          decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.concrete),
          child: img,
        ),
      );
    }
    return onTap == null ? img : GestureDetector(onTap: onTap, child: img);
  }
}

class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key, this.size = 14});
  final double size;

  @override
  Widget build(BuildContext context) =>
      Icon(Icons.verified_rounded, size: size, color: AppColors.caution);
}

/// "username ✓" in one line.
class UsernameText extends StatelessWidget {
  const UsernameText(this.user, {super.key, this.size = 14});
  final AppUser user;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Flexible(
        child: Text(
          user.username,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: AppColors.bone, fontWeight: FontWeight.w700, fontSize: size),
        ),
      ),
      if (user.verified) ...[const SizedBox(width: 4), VerifiedBadge(size: size)],
    ]);
  }
}

/// Typographic quote card. Scales its type to whatever square it's given,
/// so the same widget works in the feed and in 3-column grid tiles.
class QuoteCard extends StatelessWidget {
  const QuoteCard({super.key, required this.quote, required this.bg, this.author});
  final String quote;
  final int bg;
  final String? author;

  @override
  Widget build(BuildContext context) {
    final color = quoteTextColor(bg);
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth;
      final small = w < 200;
      return DecoratedBox(
        decoration: BoxDecoration(gradient: quoteBackgrounds[bg % quoteBackgrounds.length]),
        child: Padding(
          padding: EdgeInsets.all(w * 0.09),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('“', style: AppTextStyles.display(color: color.withValues(alpha: 0.5), size: w * 0.18)),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    quote.toUpperCase(),
                    style: AppTextStyles.headline(color: color, size: small ? 22 : 40),
                  ),
                ),
              ),
              if (author != null && !small) ...[
                SizedBox(height: w * 0.05),
                Text('@$author', style: AppTextStyles.eyebrow(color: color.withValues(alpha: 0.7), size: 12)),
              ],
            ],
          ),
        ),
      );
    });
  }
}

/// The flame that pops when you double-tap a post to fuel it.
class FuelBurst extends StatefulWidget {
  const FuelBurst({super.key, required this.trigger, this.size = 110});

  /// Increment to replay the animation.
  final int trigger;
  final double size;

  @override
  State<FuelBurst> createState() => _FuelBurstState();
}

class _FuelBurstState extends State<FuelBurst> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 850));

  @override
  void didUpdateWidget(FuelBurst old) {
    super.didUpdateWidget(old);
    if (widget.trigger != old.trigger) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          if (_c.value == 0 || _c.isCompleted) return const SizedBox.shrink();
          final t = _c.value;
          final scale = t < 0.3 ? Curves.easeOutBack.transform(t / 0.3) * 1.15 : 1.15 - (t - 0.3) * 0.25;
          final opacity = t < 0.7 ? 1.0 : 1 - (t - 0.7) / 0.3;
          return Opacity(
            opacity: opacity.clamp(0, 1),
            child: Transform.scale(
              scale: scale,
              child: ShaderMask(
                shaderCallback: (r) => storyRingGradient.createShader(r),
                child: Icon(Icons.local_fire_department_rounded, size: widget.size, color: Colors.white),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Thumbnail used in every 3-column grid (explore, profile, saved).
class PostThumb extends StatelessWidget {
  const PostThumb({super.key, required this.post, this.onTap});
  final Post post;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (post.isSpark || post.kind != PostKind.quote) {
      content = Stack(fit: StackFit.expand, children: [
        if (post.cover != null) NetImage(post.cover!),
        if (post.kind == PostKind.win)
          Positioned(
            left: 6,
            bottom: 6,
            child: _Chip('DAY ${post.winDay}/${post.winTotal}'),
          ),
      ]);
    } else {
      content = QuoteCard(quote: post.quote ?? '', bg: post.quoteBg);
    }

    IconData? corner;
    if (post.isSpark) {
      corner = Icons.bolt_rounded;
    } else if (post.images.length > 1) {
      corner = Icons.collections_rounded;
    }

    return GestureDetector(
      onTap: onTap,
      child: Stack(fit: StackFit.expand, children: [
        content,
        if (corner != null)
          Positioned(
            top: 6,
            right: 6,
            child: Icon(corner, size: 18, color: Colors.white, shadows: const [Shadow(blurRadius: 6)]),
          ),
      ]),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(color: AppColors.caution, borderRadius: BorderRadius.circular(3)),
      child: Text(text, style: AppTextStyles.eyebrow(color: AppColors.onCaution, size: 9).copyWith(letterSpacing: 1)),
    );
  }
}

/// Plain 3-column grid of thumbnails, as a sliver.
class PostGridSliver extends StatelessWidget {
  const PostGridSliver({super.key, required this.posts, required this.onTap, this.portrait = false});
  final List<Post> posts;
  final void Function(Post) onTap;
  final bool portrait;

  @override
  Widget build(BuildContext context) {
    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
        childAspectRatio: portrait ? 9 / 16 : 1,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, i) => PostThumb(post: posts[i], onTap: () => onTap(posts[i])),
        childCount: posts.length,
      ),
    );
  }
}

/// Centered empty state used by profile tabs, saved, search, etc.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.subtitle});
  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 32),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.bone, width: 2)),
          child: Icon(icon, size: 34, color: AppColors.bone),
        ),
        const SizedBox(height: 16),
        Text(title, style: AppTextStyles.titleCard(size: 22), textAlign: TextAlign.center),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(subtitle!, style: AppTextStyles.body(size: 14), textAlign: TextAlign.center),
        ],
      ]),
    );
  }
}
