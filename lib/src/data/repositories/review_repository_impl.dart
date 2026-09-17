import '../../domain/entities/review_local_state.dart';
import '../../domain/repositories/review_repository.dart';
import '../datasources/review_local_datasource.dart';

/// Implementation of [ReviewRepository] that uses [ReviewLocalDataSource].
class ReviewRepositoryImpl implements ReviewRepository {
  final ReviewLocalDataSource _ds;
  const ReviewRepositoryImpl(this._ds);

  @override
  Future<ReviewLocalState> currentState() async => ReviewLocalState(
        goodSessionCount: _ds.getGoodCount(),
        badSessionCount: _ds.getBadCount(),
        permanentlyDeclined: _ds.getDeclined(),
        lastPromptedAt: _ds.getLastPromptedAt(),
      );

  @override
  Future<ReviewLocalState> incrementGoodSession() async {
    final next = _ds.getGoodCount() + 1;
    await _ds.setGoodCount(next);
    return currentState();
  }

  @override
  Future<ReviewLocalState> incrementBadSessionAndStamp() async {
    await _ds.setBadCount(_ds.getBadCount() + 1);
    await _ds.setGoodCount(0);
    await _ds.setLastPromptedAt(DateTime.now());
    return currentState();
  }

  @override
  Future<ReviewLocalState> resetGoodSessionAndStamp() async {
    await _ds.setGoodCount(0);
    await _ds.setBadCount(0);
    await _ds.setLastPromptedAt(DateTime.now());
    return currentState();
  }

  @override
  Future<ReviewLocalState> declinePermanently() async {
    await _ds.setDeclined(true);
    return currentState();
  }
}
