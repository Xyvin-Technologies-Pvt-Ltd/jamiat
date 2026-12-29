import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:jamiat/src/data/constants/color_constants.dart';
import 'package:jamiat/src/data/constants/style_constants.dart';
import 'package:jamiat/src/data/feature_tours/feature_tour_model.dart';
import 'package:jamiat/src/interfaces/components/painters/double_tap_gesture_painter.dart';

part 'painters/swipe_gesture_painter.dart';
part 'painters/tap_gesture_painter.dart';
part 'painters/long_press_gesture_painter.dart';

class FeatureTourOverlay extends StatefulWidget {
  final FeatureTour tour;
  final VoidCallback? onComplete;

  const FeatureTourOverlay({super.key, required this.tour, this.onComplete});

  @override
  State<FeatureTourOverlay> createState() => _FeatureTourOverlayState();
}

class _FeatureTourOverlayState extends State<FeatureTourOverlay>
    with TickerProviderStateMixin {
  late int _currentStep;
  bool _closing = false;
  late AnimationController _fadeController;
  late AnimationController _pulseController;
  late AnimationController _gestureController;

  @override
  void initState() {
    super.initState();
    _currentStep = 0;
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    _gestureController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat();
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _pulseController.dispose();
    _gestureController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < widget.tour.steps.length - 1) {
      _goTo(_currentStep + 1);
    } else {
      _completeTour();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) _goTo(_currentStep - 1);
  }

  Future<void> _goTo(int index) async {
    await _fadeController.reverse();
    if (!mounted) return;
    await _scrollIntoView(widget.tour.steps[index]);
    if (!mounted) return;
    setState(() => _currentStep = index);
    _fadeController.forward();
  }

  /// Brings targets further down a page on screen before highlighting them.
  Future<void> _scrollIntoView(FeatureTourStep step) async {
    final target = step.targetKey.currentContext;
    final box = _targetBox(step);
    if (target == null || box == null) return;
    if (Scrollable.maybeOf(target) == null) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final bottomLimit = MediaQuery.sizeOf(context).height - 120;
    if (top >= 80 && top + box.size.height <= bottomLimit) return;
    await Scrollable.ensureVisible(
      target,
      alignment: 0.4,
      duration: const Duration(milliseconds: 250),
    );
  }

  void _completeTour() {
    if (_closing) return;
    _closing = true;
    widget.onComplete?.call();
    Navigator.of(context).pop();
  }

  RenderBox? _targetBox(FeatureTourStep step) {
    final box = step.targetKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box;
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.tour.steps[_currentStep];
    final targetBox = _targetBox(step);

    if (targetBox == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_currentStep < widget.tour.steps.length - 1) {
          setState(() => _currentStep++);
        } else {
          _completeTour();
        }
      });
      return const SizedBox.shrink();
    }

    final targetSize = targetBox.size;
    final targetOffset = targetBox.localToGlobal(Offset.zero);
    final screenSize = MediaQuery.of(context).size;
    final cardAtTop =
        targetOffset.dy + targetSize.height / 2 > screenSize.height / 2;

    // System Back counts as Skip, so a dismissed tour stays dismissed.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _completeTour();
      },
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _nextStep,
                child: CustomPaint(
                  size: screenSize,
                  painter: _OverlayPainter(
                    targetOffset: targetOffset,
                    targetSize: targetSize,
                    padding: step.padding,
                    opacity: 0.75,
                  ),
                ),
              ),
            ),
            Positioned(
              left: targetOffset.dx - step.padding.left - 50,
              top: targetOffset.dy - step.padding.top - 50,
              width: targetSize.width + step.padding.horizontal + 100,
              height: targetSize.height + step.padding.vertical + 100,
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: _AdvancedRipplePainter(_pulseController.value),
                    );
                  },
                ),
              ),
            ),
            if (step.gestureType != GestureType.none)
              Positioned(
                left: targetOffset.dx + targetSize.width / 2 - 30,
                top: targetOffset.dy + targetSize.height / 2 - 30,
                child: IgnorePointer(
                  child: _buildGestureAnimation(step.gestureType),
                ),
              ),
            Positioned(
              left: 16,
              right: 16,
              top: cardAtTop ? 48 : null,
              bottom: cardAtTop ? null : 32,
              child: SafeArea(
                top: cardAtTop,
                bottom: !cardAtTop,
                child: FadeTransition(
                  opacity: _fadeController,
                  child: SlideTransition(
                    position:
                        Tween<Offset>(
                          begin: Offset(0, cardAtTop ? -0.3 : 0.3),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: _fadeController,
                            curve: Curves.easeOutCubic,
                          ),
                        ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: kBackgroundColor.withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15),
                                blurRadius: 30,
                                offset: const Offset(0, 10),
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 6,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: kPrimaryColor,
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      step.title,
                                      style: TextStyle(
                                        fontFamily: kFontFamily,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        color: kTextColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                step.description,
                                style: TextStyle(
                                  fontFamily: kFontFamily,
                                  fontSize: 15,
                                  color: kMutedText,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 20),
                              Wrap(
                                spacing: 4,
                                runSpacing: 4,
                                children: List.generate(
                                  widget.tour.steps.length,
                                  (index) => AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    width: index == _currentStep ? 24 : 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(4),
                                      color: index == _currentStep
                                          ? kPrimaryColor
                                          : kMutedText.withValues(alpha: 0.3),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    TextButton(
                                      onPressed: _completeTour,
                                      child: Text(
                                        'Skip',
                                        style: TextStyle(
                                          fontFamily: kFontFamily,
                                          color: kMutedText,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Wrap(
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        if (_currentStep > 0)
                                          TextButton(
                                            onPressed: _previousStep,
                                            child: Text(
                                              'Back',
                                              style: TextStyle(
                                                fontFamily: kFontFamily,
                                                color: kMutedText,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ElevatedButton(
                                          onPressed: _nextStep,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: kPrimaryColor,
                                            elevation: 0,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 22,
                                              vertical: 12,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                          child: Text(
                                            _currentStep ==
                                                    widget.tour.steps.length - 1
                                                ? 'Got it!'
                                                : 'Next',
                                            style: TextStyle(
                                              fontFamily: kFontFamily,
                                              color: kWhite,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGestureAnimation(GestureType gestureType) {
    return AnimatedBuilder(
      animation: _gestureController,
      builder: (context, child) {
        final progress = _gestureController.value;
        switch (gestureType) {
          case GestureType.swipe:
            return _buildSwipeGesture(progress);
          case GestureType.tap:
            return _buildTapGesture(progress);
          case GestureType.doubleTap:
            return Opacity(
              opacity: 1,
              child: CustomPaint(
                painter: DoubleTapGesturePainter(progress: progress),
                size: const Size(50, 50),
              ),
            );
          case GestureType.longPress:
            return Opacity(
              opacity: (1 - (progress - 0.7).abs() * 3).clamp(0, 1).toDouble(),
              child: CustomPaint(
                painter: LongPressGesturePainter(progress: progress),
                size: const Size(60, 60),
              ),
            );
          case GestureType.none:
            return const SizedBox.shrink();
        }
      },
    );
  }

  Widget _buildSwipeGesture(double progress) {
    final xOffset = progress < 0.5
        ? (progress * 2) * 60
        : ((1 - progress) * 2) * 60;

    return Transform.translate(
      offset: Offset(xOffset - 30, 0),
      child: Opacity(
        opacity: (1 - (progress - 0.7).abs() * 3).clamp(0, 1).toDouble(),
        child: CustomPaint(
          painter: SwipeGesturePainter(),
          size: const Size(60, 60),
        ),
      ),
    );
  }

  Widget _buildTapGesture(double progress) {
    final scale = 1.0 + (sin(progress * 3.14159 * 2) * 0.2);
    final opacity = (1 - (progress - 0.7).abs() * 3).clamp(0, 1);

    return Transform.scale(
      scale: scale,
      child: Opacity(
        opacity: opacity.toDouble(),
        child: CustomPaint(
          painter: TapGesturePainter(),
          size: const Size(50, 50),
        ),
      ),
    );
  }
}

class _OverlayPainter extends CustomPainter {
  final Offset targetOffset;
  final Size targetSize;
  final EdgeInsets padding;
  final double opacity;

  _OverlayPainter({
    required this.targetOffset,
    required this.targetSize,
    required this.padding,
    required this.opacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final targetRect = Rect.fromLTWH(
      targetOffset.dx - padding.left,
      targetOffset.dy - padding.top,
      targetSize.width + padding.horizontal,
      targetSize.height + padding.vertical,
    );

    final backgroundPath = Path()..addRect(rect);
    final cutoutPath = Path()
      ..addRRect(
        RRect.fromRectAndRadius(targetRect, const Radius.circular(16)),
      );

    final overlayPath = Path.combine(
      PathOperation.difference,
      backgroundPath,
      cutoutPath,
    );

    canvas.drawPath(
      overlayPath,
      Paint()
        ..color = Colors.black.withValues(alpha: opacity)
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _OverlayPainter oldDelegate) {
    return oldDelegate.targetOffset != targetOffset ||
        oldDelegate.targetSize != targetSize ||
        oldDelegate.padding != padding ||
        oldDelegate.opacity != opacity;
  }
}

class _AdvancedRipplePainter extends CustomPainter {
  final double progress;

  _AdvancedRipplePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = min(size.width, size.height) / 2;

    for (int i = 0; i < 3; i++) {
      final currentProgress = (progress + (i * 0.33)) % 1.0;
      final radius = maxRadius * currentProgress;
      final opacity = (1.0 - currentProgress).clamp(0.0, 1.0);

      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = kPrimaryColor.withValues(alpha: opacity * 0.8)
          ..strokeWidth = 3.0 * opacity,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AdvancedRipplePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
