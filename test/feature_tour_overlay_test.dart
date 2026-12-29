import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jamiat/src/data/feature_tours/feature_tour_model.dart';
import 'package:jamiat/src/interfaces/components/feature_tour_overlay.dart';

Future<void> _pumpTour(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  testWidgets('Feature tour overlay advances and completes', (tester) async {
    final first = GlobalKey();
    final second = GlobalKey();
    var completed = false;

    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: Column(
                children: [
                  SizedBox(
                    key: first,
                    width: 80,
                    height: 40,
                    child: const Text('One'),
                  ),
                  SizedBox(
                    key: second,
                    width: 80,
                    height: 40,
                    child: const Text('Two'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        PageRouteBuilder<void>(
                          opaque: false,
                          pageBuilder: (_, _, _) => FeatureTourOverlay(
                            tour: FeatureTour(
                              id: 'test',
                              steps: [
                                FeatureTourStep(
                                  id: 'one',
                                  title: 'First stop',
                                  description: 'Look at the first target.',
                                  targetKey: first,
                                ),
                                FeatureTourStep(
                                  id: 'two',
                                  title: 'Second stop',
                                  description: 'Look at the second target.',
                                  targetKey: second,
                                ),
                              ],
                            ),
                            onComplete: () => completed = true,
                          ),
                        ),
                      );
                    },
                    child: const Text('Start tour'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Start tour'));
    await _pumpTour(tester);

    expect(find.text('First stop'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await _pumpTour(tester);
    expect(find.text('Second stop'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Got it!'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(completed, isTrue);
    expect(find.text('First stop'), findsNothing);
  });

  testWidgets('System Back closes the tour and records it', (tester) async {
    final target = GlobalKey();
    var completions = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: target,
              onPressed: () => Navigator.of(context).push(
                PageRouteBuilder<void>(
                  opaque: false,
                  pageBuilder: (_, _, _) => FeatureTourOverlay(
                    tour: FeatureTour(
                      id: 'back',
                      steps: [
                        FeatureTourStep(
                          id: 'one',
                          title: 'First stop',
                          description: 'Look at the target.',
                          targetKey: target,
                        ),
                      ],
                    ),
                    onComplete: () => completions++,
                  ),
                ),
              ),
              child: const Text('Start tour'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Start tour'));
    await _pumpTour(tester);
    expect(find.text('First stop'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await _pumpTour(tester);

    expect(completions, 1);
    expect(find.text('First stop'), findsNothing);
    expect(find.text('Start tour'), findsOneWidget);
  });
}
