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
  });
}
