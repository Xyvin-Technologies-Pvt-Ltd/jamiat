import 'package:jamiat/src/data/feature_tours/feature_tour_launcher.dart';
import 'package:jamiat/src/data/feature_tours/feature_tour_model.dart';
import 'package:jamiat/src/interfaces/components/feature_tour_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _settleTour(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Widget _page(String tourId, {Key? key}) => MaterialApp(
  key: key,
  home: Scaffold(
    body: Center(
      child: FeatureTourSpot(
        tour: ModuleTour(
          id: tourId,
          title: 'Page intro',
          description: 'What this page is for.',
        ),
        child: const Text('Page title'),
      ),
    ),
  ),
);

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({'auth_token': 'token'});
  });

  testWidgets('A page tour shows once and is remembered', (tester) async {
    await tester.pumpWidget(_page('once', key: const ValueKey(1)));
    await _settleTour(tester);
    expect(find.text('Page intro'), findsOneWidget);

    await tester.tap(find.text('Got it!'));
    await _settleTour(tester);
    expect(find.text('Page intro'), findsNothing);
    expect(
      await const FlutterSecureStorage().read(key: 'tour_completed_once'),
      'true',
    );

    await tester.pumpWidget(_page('once', key: const ValueKey(2)));
    await _settleTour(tester);
    expect(find.text('Page intro'), findsNothing);
  });

  testWidgets('Signed-out users see no tour', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    await tester.pumpWidget(_page('signed_out'));
    await _settleTour(tester);
    expect(find.text('Page intro'), findsNothing);
  });

  testWidgets('A step below the fold is scrolled on screen', (tester) async {
    final top = GlobalKey();
    final below = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(key: top, height: 100, width: 100),
                const SizedBox(height: 1500),
                SizedBox(key: below, height: 100, width: 100),
                const SizedBox(height: 1500),
              ],
            ),
          ),
        ),
      ),
    );
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(
      PageRouteBuilder<void>(
        opaque: false,
        pageBuilder: (_, _, _) => FeatureTourOverlay(
          tour: FeatureTour(
            id: 'scroll',
            steps: [
              FeatureTourStep(
                id: 'top',
                title: 'Top',
                description: 'Visible at first.',
                targetKey: top,
              ),
              FeatureTourStep(
                id: 'below',
                title: 'Below',
                description: 'Further down.',
                targetKey: below,
              ),
            ],
          ),
        ),
      ),
    );
    await _settleTour(tester);
    await tester.tap(find.text('Next'));
    await _settleTour(tester);

    expect(find.text('Below'), findsOneWidget);
    final box = below.currentContext!.findRenderObject()! as RenderBox;
    final dy = box.localToGlobal(Offset.zero).dy;
    final height =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(dy, inInclusiveRange(0, height - 100));
  });
}
