import 'package:in_app_review/in_app_review.dart';
import '../domain/entities/review_config.dart';
import '../domain/logic/review_decision_engine.dart';
import '../domain/repositories/review_repository.dart';
import '../presentation/widgets/review_choice.dart';

/// Internal controller for managing the in-app review flow.
///
/// This class orchestrates the decision-making process for prompting the user 
/// and handles the user's response.
class ReviewController {
  final ReviewRepository reviewRepository;
  final ReviewDecisionEngine decisionEngine;
  final ReviewConfig Function() getReviewConfig;

  const ReviewController({
    required this.reviewRepository,
    required this.decisionEngine,
    required this.getReviewConfig,
  });

  /// Increments the good session count and evaluates if a prompt should be shown.
  Future<bool> recordGoodSessionAndEvaluate() async {
    final local = await reviewRepository.incrementGoodSession();
    final config = getReviewConfig();
    return decisionEngine.shouldPrompt(config: config, local: local);
  }

  /// Processes the user's choice from the review prompt.
  Future<void> handleUserChoice(ReviewChoice choice) async {
    switch (choice) {
      case ReviewChoice.rate:
        final inAppReview = InAppReview.instance;
        if (await inAppReview.isAvailable()) {
          await inAppReview.requestReview();
        }
        await reviewRepository.resetGoodSessionAndStamp();
        break;
      case ReviewChoice.later:
        await reviewRepository.incrementBadSessionAndStamp();
        break;
      case ReviewChoice.decline:
        await reviewRepository.declinePermanently();
        break;
    }
  }
}
