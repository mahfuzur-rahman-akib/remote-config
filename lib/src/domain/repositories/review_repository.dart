import '../entities/review_local_state.dart';

/// Abstract interface for managing the persistent state of in-app reviews.
abstract interface class ReviewRepository {
  /// Increments the count of "good" sessions and returns the updated state.
  Future<ReviewLocalState> incrementGoodSession();

  /// Increments the count of "bad" sessions, updates the last prompted 
  /// timestamp, and returns the updated state.
  Future<ReviewLocalState> incrementBadSessionAndStamp();

  /// Resets the session counts, updates the last prompted timestamp, 
  /// and returns the updated state.
  Future<ReviewLocalState> resetGoodSessionAndStamp();

  /// Marks the review as permanently declined and returns the updated state.
  Future<ReviewLocalState> declinePermanently();

  /// Returns the current persistent state.
  Future<ReviewLocalState> currentState();
}
