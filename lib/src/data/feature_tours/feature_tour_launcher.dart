import 'package:flutter/material.dart';
import 'package:jamiat/src/data/feature_tours/feature_tour_model.dart';
import 'package:jamiat/src/data/feature_tours/feature_tour_service.dart';
import 'package:jamiat/src/interfaces/components/feature_tour_overlay.dart';

/// Shows a tour once per device, when its page is in front and laid out.
class FeatureTourLauncher {
  FeatureTourLauncher._();

  static bool _showing = false;

  static Future<void> maybeShow(
    BuildContext context, {
    required FeatureTour tour,
    Duration delay = const Duration(milliseconds: 550),
    bool Function()? canShow,
  }) async {
    bool blocked() =>
        !context.mounted ||
        _showing ||
        // Another page, sheet or dialog is on top.
        !(ModalRoute.of(context)?.isCurrent ?? true) ||
        !(canShow?.call() ?? true);

    if (blocked() || !await FeatureTourService.shouldShow(tour.id)) return;
    await Future<void>.delayed(delay);
    if (blocked()) return;
    // Close the keyboard (e.g. right after OTP login) so targets are visible.
    FocusManager.instance.primaryFocus?.unfocus();

    var steps = _readySteps(tour);
    for (var i = 0; i < 20 && steps.length < tour.steps.length; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      if (blocked()) return;
      steps = _readySteps(tour);
    }
    // Steps whose target never appeared (failed load, hidden nav) are left out.
    if (steps.isEmpty || !context.mounted || blocked()) return;

    _showing = true;
    try {
      await showGeneralDialog<void>(
        context: context,
        barrierDismissible: false,
        barrierLabel: 'Feature tour',
        barrierColor: Colors.transparent,
        pageBuilder: (_, _, _) => FeatureTourOverlay(
          tour: FeatureTour(id: tour.id, steps: steps),
          onComplete: () => FeatureTourService.markCompleted(tour.id),
        ),
      );
    } finally {
      _showing = false;
    }
  }

  static List<FeatureTourStep> _readySteps(FeatureTour tour) =>
      tour.steps.where((step) {
        final box = step.targetKey.currentContext?.findRenderObject();
        return box is RenderBox && box.hasSize && !box.size.isEmpty;
      }).toList();
}

/// Highlights [child] with a one-step [tour] the first time it is shown.
///
/// Each instance owns its key, so the same page can be open twice in the stack.
class FeatureTourSpot extends StatefulWidget {
  const FeatureTourSpot({super.key, required this.tour, required this.child});

  /// Null shows [child] without a tour.
  final ModuleTour? tour;
  final Widget child;

  @override
  State<FeatureTourSpot> createState() => _FeatureTourSpotState();
}

class _FeatureTourSpotState extends State<FeatureTourSpot> {
  final _targetKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    final tour = widget.tour;
    if (tour == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      FeatureTourLauncher.maybeShow(
        context,
        tour: FeatureTour(
          id: tour.id,
          steps: [
            FeatureTourStep(
              id: tour.id,
              title: tour.title,
              description: tour.description,
              targetKey: _targetKey,
              gestureType: tour.gestureType,
            ),
          ],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) =>
      KeyedSubtree(key: _targetKey, child: widget.child);
}
