import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/social_images.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/social/social_models.dart';
import '../../../data/repositories/social_repository.dart';
import '../controllers/shell_controller.dart';
import '../controllers/social_controller.dart';
import '../widgets/sheets.dart';
import '../widgets/social_ui.dart';

/// Create: three post types.
/// - Photo: pick up to 5 images (a carousel if more than one).
/// - Quote: type a line, pick a background.
/// - Win: log a milestone ("Day 12 of 30") over a photo.
class CreateView extends StatefulWidget {
  const CreateView({super.key});

  static void open() => Get.to(() => const CreateView(), routeName: '/create', fullscreenDialog: true, transition: Transition.downToUp);

  @override
  State<CreateView> createState() => _CreateViewState();
}

class _CreateViewState extends State<CreateView> {
  final _s = Get.find<SocialController>();
  PostKind _kind = PostKind.photo;
  final _picked = <String>[];
  final _caption = TextEditingController();
  final _quote = TextEditingController();
  final _winLabel = TextEditingController();
  int _bg = 0;
  int _day = 1;
  int _total = 30;
  String _category = SocialRepository.categories.first;
  bool _alsoStory = true;

  @override
  void initState() {
    super.initState();
    _quote.addListener(() => setState(() {}));
    _winLabel.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _caption.dispose();
    _quote.dispose();
    _winLabel.dispose();
    super.dispose();
  }

  bool get _canShare => switch (_kind) {
        PostKind.photo => _picked.isNotEmpty,
        PostKind.quote => _quote.text.trim().isNotEmpty,
        PostKind.win => _picked.isNotEmpty && _winLabel.text.trim().isNotEmpty,
      };

  void _share() {
    final post = Post(
      id: 'new${DateTime.now().microsecondsSinceEpoch}',
      authorId: SocialController.meId,
      kind: _kind,
      createdAt: DateTime.now(),
      category: _category,
      images: _kind == PostKind.quote ? const [] : [..._picked],
      caption: _caption.text.trim(),
      quote: _kind == PostKind.quote ? _quote.text.trim() : null,
      quoteBg: _bg,
      winDay: _kind == PostKind.win ? _day : null,
      winTotal: _kind == PostKind.win ? _total : null,
      winLabel: _kind == PostKind.win ? _winLabel.text.trim() : null,
    );
    _s.addPost(post, alsoStory: _alsoStory);
    Get.back();
    Get.find<ShellController>().goHomeTop();
    SocialNav.toast(_kind == PostKind.win ? '🏆 Win posted. Keep stacking.' : 'Shared to your feed');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.concrete,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(onPressed: Get.back, icon: const Icon(Icons.close_rounded)),
        title: Text('New post', style: AppTextStyles.bodyStrong(size: 17)),
        actions: [
          TextButton(
            onPressed: _canShare ? _share : null,
            child: Text('Share',
                style: TextStyle(
                  color: _canShare ? AppColors.caution : AppColors.fogDim,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                )),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(padding: const EdgeInsets.only(bottom: 40), children: [
            _preview(),
            Padding(
              padding: const EdgeInsets.all(12),
              child: SegmentedButton<PostKind>(
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: AppColors.caution,
                  selectedForegroundColor: AppColors.onCaution,
                  foregroundColor: AppColors.bone,
                  side: const BorderSide(color: AppColors.hairlineStrong),
                ),
                segments: const [
                  ButtonSegment(value: PostKind.photo, icon: Icon(Icons.photo_outlined), label: Text('Photo')),
                  ButtonSegment(value: PostKind.quote, icon: Icon(Icons.format_quote_rounded), label: Text('Quote')),
                  ButtonSegment(value: PostKind.win, icon: Icon(Icons.emoji_events_outlined), label: Text('Win')),
                ],
                selected: {_kind},
                onSelectionChanged: (v) => setState(() {
                  _kind = v.first;
                  if (_kind == PostKind.win && _picked.length > 1) _picked.removeRange(1, _picked.length);
                }),
              ),
            ),
            if (_kind == PostKind.quote) _quoteEditor() else _library(),
            if (_kind == PostKind.win) _winEditor(),
            _section('Caption'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: TextField(
                controller: _caption,
                maxLines: 4,
                minLines: 2,
                style: AppTextStyles.body(color: AppColors.bone, size: 15),
                decoration: _input('What pushed you today? Add #tags'),
              ),
            ),
            _section('Category'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Wrap(spacing: 8, runSpacing: 8, children: [
                for (final c in SocialRepository.categories)
                  ChoiceChip(
                    label: Text(c),
                    selected: _category == c,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _category = c),
                    backgroundColor: AppColors.surface,
                    selectedColor: AppColors.caution,
                    side: const BorderSide(color: AppColors.hairlineStrong),
                    labelStyle: TextStyle(color: _category == c ? AppColors.onCaution : AppColors.bone, fontWeight: FontWeight.w600),
                  ),
              ]),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              value: _alsoStory,
              onChanged: (v) => setState(() => _alsoStory = v),
              activeColor: AppColors.caution,
              title: Text('Also add to my story', style: AppTextStyles.bodyStrong(size: 15)),
              subtitle: Text('Photo and win posts only', style: AppTextStyles.caption(size: 12.5)),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _preview() {
    final Widget child = switch (_kind) {
      PostKind.quote => QuoteCard(
          quote: _quote.text.trim().isEmpty ? 'Type your line below' : _quote.text,
          bg: _bg,
          author: _s.me.username,
        ),
      _ when _picked.isEmpty => Container(
          color: AppColors.surface,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.add_photo_alternate_outlined, size: 56, color: AppColors.fog),
            const SizedBox(height: 8),
            Text(_kind == PostKind.win ? 'Pick a photo for your win' : 'Pick up to 5 photos', style: AppTextStyles.body(size: 14)),
          ]),
        ),
      PostKind.win => Stack(fit: StackFit.expand, children: [
          NetImage(SocialImages.photo(_picked.first)),
          Positioned(
            left: 16,
            bottom: 16,
            right: 16,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('DAY $_day / $_total', style: AppTextStyles.display(size: 38).copyWith(shadows: const [Shadow(blurRadius: 12)])),
              Text(_winLabel.text, style: AppTextStyles.bodyStrong(size: 15).copyWith(shadows: const [Shadow(blurRadius: 12)])),
            ]),
          ),
        ]),
      _ => Stack(fit: StackFit.expand, children: [
          NetImage(SocialImages.photo(_picked.first)),
          if (_picked.length > 1)
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)),
                child: Text('1/${_picked.length}', style: const TextStyle(color: Colors.white, fontSize: 12)),
              ),
            ),
        ]),
    };
    return AspectRatio(aspectRatio: 1, child: child);
  }

  Widget _library() {
    final max = _kind == PostKind.win ? 1 : 5;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _section(_kind == PostKind.win ? 'Photo' : 'Library (${_picked.length}/$max)'),
      GridView.count(
        crossAxisCount: 4,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
        children: [
          for (final seed in SocialImages.librarySeeds)
            GestureDetector(
              onTap: () => setState(() {
                if (_picked.contains(seed)) {
                  _picked.remove(seed);
                } else if (max == 1) {
                  _picked
                    ..clear()
                    ..add(seed);
                } else if (_picked.length < max) {
                  _picked.add(seed);
                }
              }),
              child: Stack(fit: StackFit.expand, children: [
                NetImage(SocialImages.photo(seed, w: 300, h: 300)),
                if (_picked.contains(seed)) Container(color: Colors.white24),
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _picked.contains(seed) ? AppColors.caution : Colors.black26,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: _picked.contains(seed)
                        ? Text(max == 1 ? '✓' : '${_picked.indexOf(seed) + 1}',
                            style: const TextStyle(color: AppColors.onCaution, fontSize: 11, fontWeight: FontWeight.w800))
                        : null,
                  ),
                ),
              ]),
            ),
        ],
      ),
    ]);
  }

  Widget _quoteEditor() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextField(
          controller: _quote,
          maxLines: 4,
          minLines: 2,
          maxLength: 140,
          style: AppTextStyles.bodyStrong(size: 17),
          decoration: _input('Write the line that keeps you going…'),
        ),
        const SizedBox(height: 4),
        Row(children: [
          for (var i = 0; i < quoteBackgrounds.length; i++)
            GestureDetector(
              onTap: () => setState(() => _bg = i),
              child: Container(
                width: 38,
                height: 38,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: quoteBackgrounds[i],
                  border: Border.all(color: _bg == i ? AppColors.bone : AppColors.hairlineStrong, width: _bg == i ? 2.5 : 1),
                ),
              ),
            ),
        ]),
      ]),
    );
  }

  Widget _winEditor() {
    Widget stepper(String label, int value, ValueChanged<int> onChanged, {int min = 1, int max = 365}) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(border: Border.all(color: AppColors.hairlineStrong), borderRadius: BorderRadius.circular(10)),
            child: Row(children: [
              IconButton(onPressed: value > min ? () => onChanged(value - 1) : null, icon: const Icon(Icons.remove_rounded)),
              Expanded(
                child: Column(children: [
                  Text(label, style: AppTextStyles.eyebrow(size: 10)),
                  Text('$value', style: AppTextStyles.data(size: 22)),
                ]),
              ),
              IconButton(onPressed: value < max ? () => onChanged(value + 1) : null, icon: const Icon(Icons.add_rounded)),
            ]),
          ),
        );

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _section('Milestone'),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Column(children: [
          TextField(
            controller: _winLabel,
            style: AppTextStyles.body(color: AppColors.bone, size: 15),
            decoration: _input('What are you working toward? e.g. 30 days of 5am runs'),
          ),
          const SizedBox(height: 10),
          Row(children: [
            stepper('DAY', _day, (v) => setState(() => _day = v), max: _total),
            const SizedBox(width: 10),
            stepper('OF', _total, (v) => setState(() {
                  _total = v;
                  if (_day > _total) _day = _total;
                }), min: 1),
          ]),
        ]),
      ),
    ]);
  }

  Widget _section(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(14, 18, 14, 8),
        child: Text(text.toUpperCase(), style: AppTextStyles.eyebrow(size: 11)),
      );

  InputDecoration _input(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: AppTextStyles.body(size: 14),
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      );
}
