import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:stronghold/app/core/theme/app_theme.dart';
import 'package:stronghold/app/routes/app_pages.dart';
import 'package:stronghold/app/routes/app_routes.dart';
import 'package:stronghold/app/modules/social/views/story_viewer_view.dart';

void main() {
  testWidgets('opening a story from the tray shows the viewer without errors', (tester) async {
    tester.view.physicalSize = const Size(500, 950);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // The test environment has no network, so every placeholder photo fails
    // to load. Ignore those; any other error still fails the test.
    final original = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.library == 'image resource service') return;
      original?.call(details);
    };
    addTearDown(() => FlutterError.onError = original);

    await tester.pumpWidget(GetMaterialApp(
      theme: AppTheme.dark,
      initialRoute: AppRoutes.app,
      getPages: AppPages.routes,
    ));
    await tester.pump();

    await tester.tap(find.text('ama.lifts').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(StoryViewerView), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Let a story run out and advance to the next one.
    await tester.pump(const Duration(seconds: 6));
    expect(tester.takeException(), isNull);

    Get.back();
    // Not pumpAndSettle: the Sparks tab's slow zoom loops forever by design.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.byType(StoryViewerView), findsNothing);
    expect(tester.takeException(), isNull);
    Get.reset();
  });
}
