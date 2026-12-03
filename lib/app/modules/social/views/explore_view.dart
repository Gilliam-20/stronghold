import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/social_format.dart';
import '../../../data/models/social/social_models.dart';
import '../../../data/repositories/social_repository.dart';
import '../controllers/social_controller.dart';
import '../widgets/sheets.dart';
import '../widgets/social_ui.dart';

/// Explore: search bar, category chips and a mosaic grid where every block
/// of five posts has one tall tile, alternating sides.
class ExploreView extends StatefulWidget {
  const ExploreView({super.key});

  @override
  State<ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends State<ExploreView> {
  final _s = Get.find<SocialController>();
  final _search = TextEditingController();
  final _focus = FocusNode();
  String _query = '';
  String? _category;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _search,
                focusNode: _focus,
                onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                style: AppTextStyles.body(color: AppColors.bone, size: 15),
                decoration: InputDecoration(
                  hintText: 'Search people, goals, #tags',
                  hintStyle: AppTextStyles.body(size: 15),
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.fog),
                  filled: true,
                  fillColor: AppColors.surfaceAlt,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                ),
              ),
            ),
            if (_focus.hasFocus || _query.isNotEmpty)
              TextButton(
                onPressed: () {
                  _search.clear();
                  _focus.unfocus();
                  setState(() => _query = '');
                },
                child: const Text('Cancel', style: TextStyle(color: AppColors.bone)),
              ),
          ]),
        ),
        Expanded(child: _query.isEmpty ? _browse() : _results()),
      ]),
    );
  }

  Widget _browse() {
    return Obx(() {
      var posts = _s.posts.where((p) => !_s.isMe(p.authorId)).toList();
      if (_category != null) posts = posts.where((p) => p.category == _category).toList();
      return CustomScrollView(slivers: [
        SliverToBoxAdapter(
          child: SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              children: [
                for (final c in SocialRepository.categories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c),
                      selected: _category == c,
                      showCheckmark: false,
                      onSelected: (on) => setState(() => _category = on ? c : null),
                      backgroundColor: AppColors.surface,
                      selectedColor: AppColors.caution,
                      side: const BorderSide(color: AppColors.hairlineStrong),
                      labelStyle: TextStyle(
                        color: _category == c ? AppColors.onCaution : AppColors.bone,
                        fontWeight: FontWeight.w600,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 6)),
        if (posts.isEmpty)
          const SliverToBoxAdapter(
            child: EmptyState(icon: Icons.explore_outlined, title: 'Nothing here yet', subtitle: 'Try another category.'),
          )
        else
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, b) => _MosaicBlock(
                posts: posts.skip(b * 5).take(5).toList(),
                tallOnLeft: b.isOdd,
              ),
              childCount: (posts.length / 5).ceil(),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ]);
    });
  }

  Widget _results() {
    final people = _s.users.values
        .where((u) => !_s.isMe(u.id))
        .where((u) =>
            u.username.toLowerCase().contains(_query) ||
            u.name.toLowerCase().contains(_query) ||
            u.goals.any((g) => g.toLowerCase().contains(_query)))
        .toList();
    final q = _query.startsWith('#') ? _query.substring(1) : _query;
    final posts = _s.posts
        .where((p) =>
            p.caption.toLowerCase().contains(q) ||
            (p.quote ?? '').toLowerCase().contains(q) ||
            p.category.toLowerCase().contains(q))
        .toList();

    return CustomScrollView(slivers: [
      if (people.isNotEmpty)
        SliverList.builder(
          itemCount: people.length,
          itemBuilder: (context, i) {
            final u = people[i];
            return ListTile(
              onTap: () => SocialNav.profile(u.id),
              leading: Obx(() => SocialAvatar(url: u.avatar, size: 46, ring: _s.userHasUnseenStory(u.id) ? true : null)),
              title: UsernameText(u),
              subtitle: Text(
                '${u.name} · ${SocialFormat.compact(_s.followerCount(u.id))} followers',
                style: AppTextStyles.caption(color: AppColors.fog, size: 13),
              ),
            );
          },
        ),
      if (posts.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 10),
            child: Text('Posts', style: AppTextStyles.bodyStrong(size: 15)),
          ),
        ),
        PostGridSliver(posts: posts, onTap: SocialNav.post),
      ],
      if (people.isEmpty && posts.isEmpty)
        SliverToBoxAdapter(
          child: EmptyState(icon: Icons.search_off_rounded, title: 'No results for "$_query"'),
        ),
    ]);
  }
}

/// Five tiles: one 1×2 tall tile plus a 2×2 block of squares.
class _MosaicBlock extends StatelessWidget {
  const _MosaicBlock({required this.posts, required this.tallOnLeft});
  final List<Post> posts;
  final bool tallOnLeft;

  @override
  Widget build(BuildContext context) {
    Widget tile(int i) => i < posts.length
        ? PostThumb(post: posts[i], onTap: () => SocialNav.post(posts[i]))
        : const SizedBox.shrink();

    return LayoutBuilder(builder: (context, c) {
      const gap = 2.0;
      final cell = (c.maxWidth - gap * 2) / 3;
      final tall = SizedBox(width: cell, height: cell * 2 + gap, child: tile(0));
      final grid = SizedBox(
        width: cell * 2 + gap,
        height: cell * 2 + gap,
        child: Column(children: [
          Row(children: [
            SizedBox(width: cell, height: cell, child: tile(1)),
            const SizedBox(width: gap),
            SizedBox(width: cell, height: cell, child: tile(2)),
          ]),
          const SizedBox(height: gap),
          Row(children: [
            SizedBox(width: cell, height: cell, child: tile(3)),
            const SizedBox(width: gap),
            SizedBox(width: cell, height: cell, child: tile(4)),
          ]),
        ]),
      );
      return Padding(
        padding: const EdgeInsets.only(bottom: gap),
        child: Row(
          children: tallOnLeft ? [tall, const SizedBox(width: gap), grid] : [grid, const SizedBox(width: gap), tall],
        ),
      );
    });
  }
}
