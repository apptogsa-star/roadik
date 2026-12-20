import 'package:flutter/widgets.dart';

class SnappyVerticalPageScrollPhysics extends PageScrollPhysics {
  final int Function()? getActiveIndex;
  final double transitionThreshold;

  const SnappyVerticalPageScrollPhysics({
    super.parent,
    this.getActiveIndex,
    this.transitionThreshold = 0.025,
  });

  @override
  SnappyVerticalPageScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      SnappyVerticalPageScrollPhysics(
        parent: buildParent(ancestor),
        getActiveIndex: getActiveIndex,
        transitionThreshold: transitionThreshold,
      );

  @override
  double get minFlingVelocity => 80;

  static const double _cancelFlingVelocity = 300;

  @override
  double get dragStartDistanceMotionThreshold => 2;

  @override
  SpringDescription get spring => SpringDescription.withDampingRatio(
    mass: 0.5,
    stiffness: 220,
    ratio: 1.0,
  );

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }

    final viewport = position.viewportDimension;
    if (viewport <= 0) {
      return super.createBallisticSimulation(position, velocity);
    }

    final tolerance = toleranceFor(position);
    final currentPixels = position.pixels;
    final page = currentPixels / viewport;
    final baseIndex = getActiveIndex?.call() ?? page.round();
    final basePage = baseIndex.toDouble();
    final dragDelta = page - basePage;

    var targetPage = basePage;
    if (dragDelta > 0) {
      if (velocity < -_cancelFlingVelocity) {
        // Deliberate reverse flick cancels a forward drag back to the starting reel.
        targetPage = basePage;
      } else if (velocity > minFlingVelocity ||
          dragDelta >= transitionThreshold) {
        targetPage = basePage + 1;
      }
    } else if (dragDelta < 0) {
      if (velocity > _cancelFlingVelocity) {
        // Deliberate forward flick cancels a backward drag back to the starting reel.
        targetPage = basePage;
      } else if (velocity < -minFlingVelocity ||
          dragDelta <= -transitionThreshold) {
        targetPage = basePage - 1;
      }
    } else {
      if (velocity > minFlingVelocity) {
        targetPage = basePage + 1;
      } else if (velocity < -minFlingVelocity) {
        targetPage = basePage - 1;
      }
    }

    final minAllowedPage = (position.minScrollExtent / viewport)
        .floorToDouble();
    final maxAllowedPage = (position.maxScrollExtent / viewport).ceilToDouble();
    final lowerBound = (basePage - 1).clamp(minAllowedPage, maxAllowedPage);
    final upperBound = (basePage + 1).clamp(minAllowedPage, maxAllowedPage);
    targetPage = targetPage.clamp(lowerBound, upperBound);

    final targetPixels = targetPage * viewport;
    if (targetPixels == currentPixels) {
      return null;
    }
    return ScrollSpringSimulation(
      spring,
      currentPixels,
      targetPixels,
      velocity,
      tolerance: tolerance,
    );
  }
}
