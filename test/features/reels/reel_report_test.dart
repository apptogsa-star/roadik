import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/features/reels/domain/reel_report.dart';

void main() {
  test('a report cannot be submitted until one reason is selected', () {
    const draft = ReelReportDraft();

    expect(draft.canSubmit, isFalse);
    expect(draft.withReason(ReelReportReason.fraudOrScam).canSubmit, isTrue);
  });

  test(
    'the demo report draft retains the selected reason and optional details',
    () {
      final draft = ReelReportDraft()
          .withReason(ReelReportReason.misleadingInformation)
          .withDetails('The vehicle price looks inaccurate.');

      expect(draft.reason, ReelReportReason.misleadingInformation);
      expect(draft.details, 'The vehicle price looks inaccurate.');
      expect(draft.canSubmit, isTrue);
    },
  );
}
