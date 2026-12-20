import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/features/reels/presentation/widgets/tiktok_style_reel_player.dart';

void main() {
  group('SnappyVerticalPageScrollPhysics (TikTok-style)', () {
    const double viewport = 800.0; // Simulated screen height
    int activePage = 0;

    final physics = SnappyVerticalPageScrollPhysics(
      getActiveIndex: () => activePage,
      transitionThreshold: 0.06, // 6% threshold for ultra-responsive snap
    );

    FixedScrollMetrics makeMetrics(double pixels) {
      return FixedScrollMetrics(
        minScrollExtent: 0.0,
        maxScrollExtent: 8000.0,
        pixels: pixels,
        viewportDimension: viewport,
        axisDirection: AxisDirection.down,
        devicePixelRatio: 1.0,
      );
    }

    test('6% slow forward drag triggers transition to next reel', () {
      activePage = 0;
      // 6% drag = 48px on 800px screen (we test with 50px)
      final metrics = makeMetrics(50.0);
      final sim = physics.createBallisticSimulation(metrics, 0.0);

      expect(sim, isNotNull);
      // Resting position (after 5 seconds of settling) should be page 1 (800px)
      expect(sim!.x(5.0), closeTo(800.0, 0.5));
    });

    test('3% slow forward drag snaps back to current reel', () {
      activePage = 0;
      // 3% drag = 24px on 800px screen (less than 6%)
      final metrics = makeMetrics(24.0);
      final sim = physics.createBallisticSimulation(metrics, 0.0);

      expect(sim, isNotNull);
      // Resting position should snap back to page 0 (0px)
      expect(sim!.x(5.0), closeTo(0.0, 0.5));
    });

    test('flick gesture with velocity > 50 triggers advance even if drag was small (30px)', () {
      activePage = 0;
      // Only 30px dragged (3.7%), but with flick velocity
      final metrics = makeMetrics(30.0);
      final sim = physics.createBallisticSimulation(metrics, 600.0);

      expect(sim, isNotNull);
      // Resting position should be page 1 (800px)
      expect(sim!.x(5.0), closeTo(800.0, 0.5));
    });

    test('STRICT SINGLE-PAGE: massive fling velocity (5000) CANNOT skip multiple reels', () {
      activePage = 0;
      final metrics = makeMetrics(200.0);
      // Extremely high velocity trying to skip 20 videos
      final sim = physics.createBallisticSimulation(metrics, 5000.0);

      expect(sim, isNotNull);
      // Target MUST settle at page 1 (800px), NEVER page 2 or beyond!
      expect(sim!.x(5.0), closeTo(800.0, 0.5));
    });

    test('9% slow backward drag from page 1 returns to page 0', () {
      activePage = 1;
      // Drag back 75px from 800px = 725px (9.375% backward)
      final metrics = makeMetrics(725.0);
      final sim = physics.createBallisticSimulation(metrics, 0.0);

      expect(sim, isNotNull);
      // Resting position should be page 0 (0px)
      expect(sim!.x(5.0), closeTo(0.0, 0.5));
    });

    test('5% slow backward drag from page 1 snaps back to page 1', () {
      activePage = 1;
      // Drag back only 40px from 800px = 760px (5% backward)
      final metrics = makeMetrics(760.0);
      final sim = physics.createBallisticSimulation(metrics, 0.0);

      expect(sim, isNotNull);
      // Resting position should snap back to page 1 (800px)
      expect(sim!.x(5.0), closeTo(800.0, 0.5));
    });

    test('STRICT SINGLE-PAGE backward: massive negative fling cannot skip backwards', () {
      activePage = 2;
      // Currently at page 2 (1600px), dragged slightly to 1550px
      final metrics = makeMetrics(1550.0);
      final sim = physics.createBallisticSimulation(metrics, -6000.0);

      expect(sim, isNotNull);
      // Target MUST settle at page 1 (800px), strictly at most 1 video backward!
      expect(sim!.x(5.0), closeTo(800.0, 0.5));
    });

    test('default 2.5% threshold snaps smoothly in BOTH forward and reverse directions', () {
      var dragStartPage = 1;
      final defaultPhysics = SnappyVerticalPageScrollPhysics(
        getActiveIndex: () => dragStartPage,
      );

      // 3% forward drag (24px) -> advances to page 2 (1600px)
      final forwardSim = defaultPhysics.createBallisticSimulation(
        makeMetrics(824.0),
        0.0,
      );
      expect(forwardSim, isNotNull);
      expect(forwardSim!.x(5.0), closeTo(1600.0, 0.5));

      // 3% reverse drag (-24px) -> returns to page 0 (0px)
      final reverseSim = defaultPhysics.createBallisticSimulation(
        makeMetrics(776.0),
        0.0,
      );
      expect(reverseSim, isNotNull);
      expect(reverseSim!.x(5.0), closeTo(0.0, 0.5));
    });

    test('small opposite thumb-lift jitter does not cancel forward or reverse drag', () {
      var dragStartPage = 1;
      final defaultPhysics = SnappyVerticalPageScrollPhysics(
        getActiveIndex: () => dragStartPage,
      );

      // Dragged +8% forward (864px), thumb lifts with -120px/s jitter -> still goes to page 2
      final forwardSim = defaultPhysics.createBallisticSimulation(
        makeMetrics(864.0),
        -120.0,
      );
      expect(forwardSim, isNotNull);
      expect(forwardSim!.x(5.0), closeTo(1600.0, 0.5));

      // Dragged -8% backward (736px), thumb lifts with +120px/s jitter -> still goes to page 0
      final reverseSim = defaultPhysics.createBallisticSimulation(
        makeMetrics(736.0),
        120.0,
      );
      expect(reverseSim, isNotNull);
      expect(reverseSim!.x(5.0), closeTo(0.0, 0.5));
    });

    test('deliberate fast reverse flick cancels back to start page without overshooting', () {
      var dragStartPage = 1;
      final defaultPhysics = SnappyVerticalPageScrollPhysics(
        getActiveIndex: () => dragStartPage,
      );

      // Dragged forward (+80px) then flicked strongly back (-450px/s) -> stays on page 1
      final cancelSim = defaultPhysics.createBallisticSimulation(
        makeMetrics(880.0),
        -450.0,
      );
      expect(cancelSim, isNotNull);
      expect(cancelSim!.x(5.0), closeTo(800.0, 0.5));
    });

    test('slow drag past 50% settles on target page instead of bouncing back', () {
      var dragStartPage = 0;
      final defaultPhysics = SnappyVerticalPageScrollPhysics(
        getActiveIndex: () => dragStartPage,
      );

      // Dragged 57.5% forward (460px) from page 0 -> must settle at page 1 (800px)
      final forwardPastHalf = defaultPhysics.createBallisticSimulation(
        makeMetrics(460.0),
        0.0,
      );
      expect(forwardPastHalf, isNotNull);
      expect(forwardPastHalf!.x(5.0), closeTo(800.0, 0.5));

      // Dragged 57.5% backward (340px) from page 1 -> must settle at page 0 (0px)
      dragStartPage = 1;
      final backwardPastHalf = defaultPhysics.createBallisticSimulation(
        makeMetrics(340.0),
        0.0,
      );
      expect(backwardPastHalf, isNotNull);
      expect(backwardPastHalf!.x(5.0), closeTo(0.0, 0.5));
    });
  });
}
