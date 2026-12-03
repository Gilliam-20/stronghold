import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/social_format.dart';
import '../../../data/models/social/social_models.dart';
import '../controllers/social_controller.dart';
import '../widgets/sheets.dart';
import '../widgets/social_ui.dart';

/// Full-screen story viewer.
///
/// Tap right/left to step, hold to pause, swipe down to close. Each story
/// runs for [_duration]; at the end of a person's stories it moves on to
/// the next person in the tray.
class StoryViewerView extends StatefulWidget {
  const StoryViewerView({super.key, required this.groups, required this.startGroup});

  final List<StoryGroup> groups;
  final int startGroup;

  static void open(List<StoryGroup> groups, int index) {
    Get.to(
      () => StoryViewerView(groups: groups, startGroup: index),
      routeName: '/stories',
      fullscreenDialog: true,
      transition: Transition.zoom,
    );
  }

  static void openMine() {
    final s = Get.find<SocialController>();
    open([StoryGroup(userId: SocialController.meId, stories: [...s.myStories])], 0);
  }

  @override
  State<StoryViewerView> createState() => _StoryViewerViewState();
}

class _StoryViewerViewState extends State<StoryViewerView> with SingleTickerProviderStateMixin {
  static const _duration = Duration(seconds: 5);

  final _s = Get.find<SocialController>();
  final _reply = TextEditingController();
  final _replyFocus = FocusNode();
  late final AnimationController _progress;

  late int _g = widget.startGroup;
  int _i = 0;
  double _dragY = 0;

  StoryGroup get _group => widget.groups[_g];
  Story get _story => _group.stories[_i];

  @override
  void initState() {
    super.initState();
    _progress = AnimationController(vsync: this, duration: _duration)
      ..addStatusListener((st) {
        if (st == AnimationStatus.completed) _next();
      });
    _replyFocus.addListener(() => _replyFocus.hasFocus ? _progress.stop() : _progress.forward());
    _i = _firstUnseenIndex();
    // Marking a story seen updates reactive state that the story tray and
    // avatar rings (Obx) listen to. Doing that while this route is still
    // being built throws "setState() called during build", so start
    // playback once the first frame is done.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _play();
    });
  }

  int _firstUnseenIndex() {
    final idx = _group.stories.indexWhere((s) => !_s.seenStories.contains(s.id));
    return idx == -1 ? 0 : idx;
  }

  void _startAtFirstUnseen() {
    _i = _firstUnseenIndex();
    _play();
  }

  void _play() {
    _s.markSeen(_story.id);
    _progress.forward(from: 0);
    // Warm the next image so the step doesn't flash.
    if (_i + 1 < _group.stories.length) {
      final nextUrl = _group.stories[_i + 1].image;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) precacheImage(NetworkImage(nextUrl), context);
      });
    }
  }

  void _next() {
    if (_i + 1 < _group.stories.length) {
      setState(() => _i++);
      _play();
    } else if (_g + 1 < widget.groups.length) {
      setState(() => _g++);
      _startAtFirstUnseen();
    } else {
      Get.back();
    }
  }

  void _prev() {
    if (_i > 0) {
      setState(() => _i--);
    } else if (_g > 0) {
      setState(() {
        _g--;
        _i = 0;
      });
    }
    _play();
  }

  void _sendReply([String? text]) {
    final msg = text ?? _reply.text;
    if (msg.trim().isEmpty || _s.isMe(_group.userId)) return;
    _s.sendMessage(_group.userId, 'Replied to your story: $msg');
    _reply.clear();
    _replyFocus.unfocus();
    SocialNav.toast('Sent to ${_s.user(_group.userId).username}');
  }

  @override
  void dispose() {
    _progress.dispose();
    _reply.dispose();
    _replyFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final u = _s.user(_group.userId);
    final isMine = _s.isMe(u.id);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: GestureDetector(
              onVerticalDragUpdate: (d) => setState(() => _dragY = (_dragY + d.delta.dy).clamp(0, 400)),
              onVerticalDragEnd: (_) => _dragY > 120 ? Get.back() : setState(() => _dragY = 0),
              child: Transform.translate(
                offset: Offset(0, _dragY),
                child: Column(children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Stack(fit: StackFit.expand, children: [
                        NetImage(_story.image),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0x99000000), Colors.transparent, Colors.transparent, Color(0x66000000)],
                            ),
                          ),
                        ),
                        if (_story.text != null)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 28),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                color: AppColors.caution,
                                child: Text(
                                  _story.text!.toUpperCase(),
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.titleCard(color: AppColors.onCaution, size: 24),
                                ),
                              ),
                            ),
                          ),
                        // Tap zones: left third goes back, the rest goes forward.
                        Row(children: [
                          Expanded(
                            flex: 1,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _prev,
                              onLongPressStart: (_) => _progress.stop(),
                              onLongPressEnd: (_) => _progress.forward(),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _next,
                              onLongPressStart: (_) => _progress.stop(),
                              onLongPressEnd: (_) => _progress.forward(),
                            ),
                          ),
                        ]),
                        Positioned(top: 8, left: 8, right: 8, child: _bars()),
                        Positioned(
                          top: 20,
                          left: 12,
                          right: 4,
                          child: Row(children: [
                            SocialAvatar(url: u.avatar, size: 32),
                            const SizedBox(width: 8),
                            UsernameText(u, size: 14),
                            const SizedBox(width: 8),
                            Text(SocialFormat.ago(_story.createdAt), style: AppTextStyles.caption(color: Colors.white70, size: 13)),
                            const Spacer(),
                            IconButton(
                              onPressed: Get.back,
                              icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                            ),
                          ]),
                        ),
                      ]),
                    ),
                  ),
                  if (!isMine) _replyBar(u) else _myFooter(),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _bars() {
    return AnimatedBuilder(
      animation: _progress,
      builder: (context, _) => Row(children: [
        for (var k = 0; k < _group.stories.length; k++)
          Expanded(
            child: Container(
              height: 2.5,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(color: Colors.white30, borderRadius: BorderRadius.circular(2)),
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: k < _i ? 1 : (k == _i ? _progress.value : 0),
                child: Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(2))),
              ),
            ),
          ),
      ]),
    );
  }

  Widget _replyBar(AppUser u) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 6, 8),
      child: Row(children: [
        Expanded(
          child: TextField(
            controller: _reply,
            focusNode: _replyFocus,
            onSubmitted: (_) => _sendReply(),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Send ${u.name.split(' ').first} some encouragement…',
              hintStyle: const TextStyle(color: Colors.white70),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: const BorderSide(color: Colors.white54)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: const BorderSide(color: Colors.white)),
            ),
          ),
        ),
        for (final e in ['🔥', '💪'])
          IconButton(onPressed: () => _sendReply(e), icon: Text(e, style: const TextStyle(fontSize: 24))),
        IconButton(
          onPressed: () => _sendReply(),
          icon: const Icon(Icons.send_rounded, color: Colors.white),
        ),
      ]),
    );
  }

  Widget _myFooter() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.visibility_outlined, color: Colors.white70, size: 18),
        const SizedBox(width: 6),
        Text('Seen by ${12 + _i * 7}', style: AppTextStyles.caption(color: Colors.white70, size: 13)),
      ]),
    );
  }
}
