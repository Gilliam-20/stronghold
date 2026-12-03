import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/social_format.dart';
import '../../../data/models/social/social_models.dart';
import '../../../routes/app_routes.dart';
import '../controllers/social_controller.dart';
import '../widgets/sheets.dart';
import '../widgets/social_ui.dart';
import 'story_viewer_view.dart';

/// Profile: avatar + stats, bio, streak and goals, highlights, action
/// buttons, then Posts / Sparks / Saved tabs. Used for both your own
/// profile (tab) and other people's (pushed).
class ProfileView extends StatefulWidget {
  const ProfileView({super.key, required this.userId});
  final String userId;

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _s = Get.find<SocialController>();
  int _tab = 0;

  bool get _isMe => _s.isMe(widget.userId);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final u = _s.user(widget.userId);
      final canPop = Navigator.of(context).canPop();
      return Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.concrete,
          surfaceTintColor: Colors.transparent,
          automaticallyImplyLeading: canPop,
          title: Row(mainAxisSize: MainAxisSize.min, children: [
            if (_isMe) const Icon(Icons.lock_outline_rounded, size: 16, color: AppColors.bone),
            if (_isMe) const SizedBox(width: 6),
            Flexible(child: UsernameText(u, size: 19)),
          ]),
          actions: [
            if (_isMe) ...[
              IconButton(
                tooltip: 'Gym site',
                onPressed: () => Get.toNamed(AppRoutes.gym),
                icon: const Icon(Icons.fitness_center_rounded, color: AppColors.bone),
              ),
              IconButton(
                tooltip: 'Edit profile',
                onPressed: _editProfile,
                icon: const Icon(Icons.menu_rounded, color: AppColors.bone),
              ),
            ] else
              IconButton(
                onPressed: () => SocialNav.toast('Profile link copied'),
                icon: const Icon(Icons.more_horiz_rounded, color: AppColors.bone),
              ),
          ],
        ),
        body: CustomScrollView(slivers: [
          SliverToBoxAdapter(child: _header(u)),
          SliverPersistentHeader(pinned: true, delegate: _TabsHeader(tab: _tab, isMe: _isMe, onTap: (i) => setState(() => _tab = i))),
          ..._grid(),
        ]),
      );
    });
  }

  Widget _header(AppUser u) {
    final posts = _s.postsBy(u.id);
    final hasStory = _isMe ? _s.myStories.isNotEmpty : _s.storyGroups.any((g) => g.userId == u.id);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Stack(clipBehavior: Clip.none, children: [
            SocialAvatar(
              url: u.avatar,
              size: 82,
              ring: hasStory ? (_isMe || _s.userHasUnseenStory(u.id)) : null,
              onTap: hasStory ? () => _openStory(u.id) : null,
            ),
            Positioned(
              bottom: -6,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.caution,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.concrete, width: 2),
                  ),
                  child: Text('🔥 ${u.streak}', style: AppTextStyles.dataSmall(color: AppColors.onCaution, size: 11).copyWith(letterSpacing: 0)),
                ),
              ),
            ),
          ]),
          const SizedBox(width: 20),
          Expanded(
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              _stat(posts.length + _s.postsBy(u.id, sparksOnly: true).length, 'posts'),
              _stat(_s.followerCount(u.id), 'followers'),
              _stat(_s.followingCount(u.id), 'following'),
            ]),
          ),
        ]),
        const SizedBox(height: 14),
        Text(u.name, style: AppTextStyles.bodyStrong(size: 15)),
        if (u.bio.isNotEmpty)
          Text(u.bio, style: AppTextStyles.body(color: AppColors.bone, size: 14).copyWith(height: 1.4)),
        const SizedBox(height: 10),
        _streakRow(u),
        if (u.goals.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text('CURRENTLY CHASING', style: AppTextStyles.eyebrow(size: 10.5)),
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final g in u.goals)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.hairlineStrong),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.flag_rounded, size: 14, color: AppColors.caution),
                  const SizedBox(width: 5),
                  Text(g, style: AppTextStyles.caption(color: AppColors.bone, size: 12.5)),
                ]),
              ),
          ]),
        ],
        const SizedBox(height: 14),
        _buttons(u),
        if (u.highlights.isNotEmpty) ...[
          const SizedBox(height: 16),
          SizedBox(
            height: 104,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              for (final h in u.highlights)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: GestureDetector(
                    onTap: () => StoryViewerView.open([
                      StoryGroup(userId: u.id, stories: [Story(id: 'hl-${u.id}-${h.title}', image: h.cover, createdAt: DateTime.now(), text: h.title)]),
                    ], 0),
                    child: Column(children: [
                      SocialAvatar(url: h.cover, size: 62, ring: false),
                      const SizedBox(height: 5),
                      Text(h.title, style: AppTextStyles.caption(color: AppColors.bone, size: 12)),
                    ]),
                  ),
                ),
              if (_isMe)
                Column(children: [
                  Container(
                    width: 74,
                    height: 74,
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.hairlineStrong)),
                    child: const Icon(Icons.add, color: AppColors.bone, size: 30),
                  ),
                  const SizedBox(height: 5),
                  Text('New', style: AppTextStyles.caption(color: AppColors.bone, size: 12)),
                ]),
            ]),
          ),
        ],
      ]),
    );
  }

  void _openStory(String userId) {
    if (_isMe) {
      StoryViewerView.openMine();
    } else {
      final groups = _s.storyGroups.where((g) => g.userId == userId).toList();
      if (groups.isNotEmpty) StoryViewerView.open(groups, 0);
    }
  }

  Widget _stat(int n, String label) => Column(children: [
        Text(SocialFormat.compact(n), style: AppTextStyles.bodyStrong(size: 17)),
        Text(label, style: AppTextStyles.caption(color: AppColors.bone, size: 13)),
      ]);

  /// The last 14 days as little squares: lit when checked in.
  Widget _streakRow(AppUser u) {
    final lit = u.streak.clamp(0, 14);
    return Row(children: [
      for (var i = 0; i < 14; i++)
        Container(
          width: 12,
          height: 12,
          margin: const EdgeInsets.only(right: 3),
          decoration: BoxDecoration(
            color: i >= 14 - lit ? AppColors.caution.withValues(alpha: 0.35 + 0.65 * (i / 13)) : AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      const SizedBox(width: 8),
      Flexible(
        child: Text('${u.streak}-day Daily Fuel streak', style: AppTextStyles.caption(color: AppColors.fog, size: 12)),
      ),
    ]);
  }

  Widget _buttons(AppUser u) {
    ButtonStyle style({bool primary = false}) => FilledButton.styleFrom(
          backgroundColor: primary ? AppColors.caution : AppColors.surfaceAlt,
          foregroundColor: primary ? AppColors.onCaution : AppColors.bone,
          padding: const EdgeInsets.symmetric(vertical: 10),
          minimumSize: const Size(0, 36),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        );
    const label = TextStyle(fontWeight: FontWeight.w700, fontSize: 14);

    if (_isMe) {
      return Row(children: [
        Expanded(child: FilledButton(style: style(), onPressed: _editProfile, child: const Text('Edit profile', style: label))),
        const SizedBox(width: 6),
        Expanded(
          child: FilledButton(
            style: style(),
            onPressed: () => SocialNav.toast('Profile link copied'),
            child: const Text('Share profile', style: label),
          ),
        ),
      ]);
    }
    final following = _s.following.contains(u.id);
    return Row(children: [
      Expanded(
        child: FilledButton(
          style: style(primary: !following),
          onPressed: () => _s.toggleFollow(u.id),
          child: Text(following ? 'Following' : 'Follow', style: label),
        ),
      ),
      const SizedBox(width: 6),
      Expanded(child: FilledButton(style: style(), onPressed: () => SocialNav.chat(u.id), child: const Text('Message', style: label))),
      const SizedBox(width: 6),
      FilledButton(
        style: style(),
        onPressed: () => SocialNav.toast('Accountability partner request sent'),
        child: const Icon(Icons.handshake_outlined, size: 18),
      ),
    ]);
  }

  List<Widget> _grid() {
    final List<Post> posts = switch (_tab) {
      0 => _s.postsBy(widget.userId),
      1 => _s.postsBy(widget.userId, sparksOnly: true),
      _ => _s.savedPosts,
    };
    if (posts.isEmpty) {
      final (icon, title, sub) = switch (_tab) {
        0 => (Icons.photo_camera_outlined, _isMe ? 'Share your first win' : 'No posts yet', _isMe ? 'Big or small, it counts.' : null),
        1 => (Icons.bolt_rounded, 'No Sparks yet', null),
        _ => (Icons.bookmark_border_rounded, 'Save what fuels you', 'Tap the bookmark on any post to keep it here. Only you can see what you\'ve saved.'),
      };
      return [SliverToBoxAdapter(child: EmptyState(icon: icon, title: title, subtitle: sub))];
    }
    return [
      PostGridSliver(posts: posts, onTap: SocialNav.post, portrait: _tab == 1),
      const SliverToBoxAdapter(child: SizedBox(height: 40)),
    ];
  }

  void _editProfile() {
    final me = _s.me;
    final name = TextEditingController(text: me.name);
    final bio = TextEditingController(text: me.bio);
    final goals = TextEditingController(text: me.goals.join('\n'));
    InputDecoration deco(String label) => InputDecoration(
          labelText: label,
          labelStyle: AppTextStyles.body(size: 14),
          enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: AppColors.hairlineStrong)),
          focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: AppColors.caution)),
        );
    final field = AppTextStyles.body(color: AppColors.bone, size: 15);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text('Edit profile', style: AppTextStyles.titleCard(size: 20)),
            const Spacer(),
            TextButton(
              onPressed: () {
                _s.updateProfile(
                  name: name.text.trim().isEmpty ? me.name : name.text.trim(),
                  bio: bio.text.trim(),
                  goals: goals.text.split('\n').map((g) => g.trim()).where((g) => g.isNotEmpty).take(5).toList(),
                );
                Navigator.pop(ctx);
              },
              child: const Text('Done', style: TextStyle(color: AppColors.caution, fontWeight: FontWeight.w700, fontSize: 16)),
            ),
          ]),
          const SizedBox(height: 8),
          TextField(controller: name, style: field, decoration: deco('Name')),
          const SizedBox(height: 8),
          TextField(controller: bio, style: field, maxLines: 3, minLines: 1, decoration: deco('Bio')),
          const SizedBox(height: 8),
          TextField(controller: goals, style: field, maxLines: 5, minLines: 2, decoration: deco('Goals (one per line, up to 5)')),
        ]),
      ),
    ).whenComplete(() {
      name.dispose();
      bio.dispose();
      goals.dispose();
    });
  }
}

class _TabsHeader extends SliverPersistentHeaderDelegate {
  _TabsHeader({required this.tab, required this.isMe, required this.onTap});
  final int tab;
  final bool isMe;
  final ValueChanged<int> onTap;

  @override
  double get minExtent => 46;
  @override
  double get maxExtent => 46;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final icons = [Icons.grid_on_rounded, Icons.bolt_rounded, if (isMe) Icons.bookmark_border_rounded];
    return Container(
      color: AppColors.concrete,
      child: Row(children: [
        for (var i = 0; i < icons.length; i++)
          Expanded(
            child: InkWell(
              onTap: () => onTap(i),
              child: Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: tab == i ? AppColors.bone : AppColors.hairline, width: tab == i ? 1.5 : 0.5),
                  ),
                ),
                child: Center(child: Icon(icons[i], color: tab == i ? AppColors.bone : AppColors.fogDim, size: 24)),
              ),
            ),
          ),
      ]),
    );
  }

  @override
  bool shouldRebuild(_TabsHeader old) => old.tab != tab || old.isMe != isMe;
}
