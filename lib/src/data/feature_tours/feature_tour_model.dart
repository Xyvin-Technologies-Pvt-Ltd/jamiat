import 'package:flutter/material.dart';

enum GestureType { swipe, tap, doubleTap, longPress, none }

class FeatureTourStep {
  const FeatureTourStep({
    required this.id,
    required this.title,
    required this.description,
    required this.targetKey,
    this.padding = const EdgeInsets.all(8),
    this.gestureType = GestureType.tap,
  });

  final String id;
  final String title;
  final String description;
  final GlobalKey targetKey;
  final EdgeInsets padding;
  final GestureType gestureType;
}

class FeatureTour {
  const FeatureTour({required this.id, required this.steps});

  final String id;
  final List<FeatureTourStep> steps;
}

/// One-step intro for a pushed page. See `FeatureTourSpot`.
class ModuleTour {
  const ModuleTour({
    required this.id,
    required this.title,
    required this.description,
    this.gestureType = GestureType.none,
  });

  final String id;
  final String title;
  final String description;
  final GestureType gestureType;
}
