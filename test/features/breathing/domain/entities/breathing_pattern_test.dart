import 'package:flutter_test/flutter_test.dart';
import 'package:mindful_mile/features/breathing/domain/entities/breathing_pattern.dart';

void main() {
  group('BreathingPattern', () {
    test('Box pattern cycles through 4 phases of 4 seconds', () {
      expect(BreathingPattern.box.totalCycleSeconds, 16);

      final f0 = BreathingPattern.box.evaluate(0.5);
      expect(f0.phase.label, 'Inhale');
      expect(f0.secondsRemaining, 4);

      final f1 = BreathingPattern.box.evaluate(4.5);
      expect(f1.phase.label, 'Hold');
      expect(f1.scale, closeTo(1.0, 0.001));

      final f2 = BreathingPattern.box.evaluate(10.0);
      expect(f2.phase.label, 'Exhale');
      expect(f2.secondsRemaining, 2);

      final f3 = BreathingPattern.box.evaluate(14.0);
      expect(f3.phase.label, 'Hold');
      expect(f3.scale, closeTo(0.48, 0.001));
    });

    test('4-7-8 pattern totals 19 seconds', () {
      expect(BreathingPattern.fourSevenEight.totalCycleSeconds, 19);
      expect(
        BreathingPattern.fourSevenEight.evaluate(12.0).phase.label,
        'Exhale',
      );
    });
  });
}
