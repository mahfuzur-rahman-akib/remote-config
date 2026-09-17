import '../entities/review_config.dart';
import '../entities/review_local_state.dart';

/// Pure logic engine to determine if an in-app review should be requested.
class ReviewDecisionEngine {
  const ReviewDecisionEngine();

  /// Evaluates whether to prompt the user for a review based on the 
  /// current [config] and [local] state.
  bool shouldPrompt({
    required ReviewConfig config,
    required ReviewLocalState local,
  }) {
    if (!config.enabled) return false;
    if (local.permanentlyDeclined) return false;
    
    // Check if user has encountered too many "bad" sessions (e.g., dismissed the prompt).
    if (local.badSessionCount >= config.maxBadSessions) return false;
    
    // Check if the minimum number of "good" sessions has been reached.
    if (local.goodSessionCount < config.minGoodSessions) return false;
    
    // Check if enough time has passed since the last prompt.
    if (config.cooldownDays > 0 && local.lastPromptedAt != null) {
      final elapsed = DateTime.now().difference(local.lastPromptedAt!);
      if (elapsed.inDays < config.cooldownDays) return false;
    }
    
    return true;
  }
}
