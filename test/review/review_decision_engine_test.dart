import 'package:flutter_test/flutter_test.dart';
import 'package:app_remote_config/src/domain/entities/review_config.dart';
import 'package:app_remote_config/src/domain/entities/review_local_state.dart';
import 'package:app_remote_config/src/domain/logic/review_decision_engine.dart';

void main() {
  group('ReviewDecisionEngine', () {
    const engine = ReviewDecisionEngine();

    test('should NOT prompt when review is disabled in config', () {
      final config = ReviewConfig.empty().copyWith(enabled: false);
      final local = ReviewLocalState.initial().copyWith(goodSessionCount: 10);

      expect(engine.shouldPrompt(config: config, local: local), isFalse);
    });

    test('should NOT prompt when permanently declined', () {
      final config = const ReviewConfig(
        enabled: true,
        minGoodSessions: 1,
        maxBadSessions: 5,
        cooldownDays: 0,
      );
      final local = ReviewLocalState.initial().copyWith(
        permanentlyDeclined: true,
        goodSessionCount: 10,
      );

      expect(engine.shouldPrompt(config: config, local: local), isFalse);
    });

    test('should NOT prompt when bad sessions reach max', () {
      final config = const ReviewConfig(
        enabled: true,
        minGoodSessions: 1,
        maxBadSessions: 2,
        cooldownDays: 0,
      );
      final local = ReviewLocalState.initial().copyWith(
        badSessionCount: 2,
        goodSessionCount: 10,
      );

      expect(engine.shouldPrompt(config: config, local: local), isFalse);
    });

    test('should NOT prompt when good sessions are below minimum', () {
      final config = const ReviewConfig(
        enabled: true,
        minGoodSessions: 5,
        maxBadSessions: 5,
        cooldownDays: 0,
      );
      final local = ReviewLocalState.initial().copyWith(goodSessionCount: 3);

      expect(engine.shouldPrompt(config: config, local: local), isFalse);
    });

    test('should NOT prompt during cooldown period', () {
      final config = const ReviewConfig(
        enabled: true,
        minGoodSessions: 1,
        maxBadSessions: 5,
        cooldownDays: 7,
      );
      final lastPrompted = DateTime.now().subtract(const Duration(days: 5));
      final local = ReviewLocalState.initial().copyWith(
        goodSessionCount: 10,
        lastPromptedAt: lastPrompted,
      );

      expect(engine.shouldPrompt(config: config, local: local), isFalse);
    });

    test('should prompt when all conditions are met', () {
      final config = const ReviewConfig(
        enabled: true,
        minGoodSessions: 3,
        maxBadSessions: 2,
        cooldownDays: 7,
      );
      final local = ReviewLocalState.initial().copyWith(
        goodSessionCount: 5,
        badSessionCount: 1,
      );

      expect(engine.shouldPrompt(config: config, local: local), isTrue);
    });
  });
}

extension on ReviewConfig {
  ReviewConfig copyWith({
    bool? enabled,
    int? minGoodSessions,
    int? maxBadSessions,
    int? cooldownDays,
  }) =>
      ReviewConfig(
        enabled: enabled ?? this.enabled,
        minGoodSessions: minGoodSessions ?? this.minGoodSessions,
        maxBadSessions: maxBadSessions ?? this.maxBadSessions,
        cooldownDays: cooldownDays ?? this.cooldownDays,
      );
}
