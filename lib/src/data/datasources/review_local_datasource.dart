import 'package:shared_preferences/shared_preferences.dart';

class ReviewLocalDataSource {
  static const _kGood = 'arc_review_good_count';
  static const _kBad = 'arc_review_bad_count';
  static const _kDeclined = 'arc_review_declined';
  static const _kLastPrompted = 'arc_review_last_prompted_at';

  final SharedPreferences _prefs;
  const ReviewLocalDataSource(this._prefs);

  int getGoodCount() => _prefs.getInt(_kGood) ?? 0;
  int getBadCount() => _prefs.getInt(_kBad) ?? 0;
  bool getDeclined() => _prefs.getBool(_kDeclined) ?? false;
  DateTime? getLastPromptedAt() {
    final ms = _prefs.getInt(_kLastPrompted);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> setGoodCount(int v) => _prefs.setInt(_kGood, v);
  Future<void> setBadCount(int v) => _prefs.setInt(_kBad, v);
  Future<void> setDeclined(bool v) => _prefs.setBool(_kDeclined, v);
  Future<void> setLastPromptedAt(DateTime v) =>
      _prefs.setInt(_kLastPrompted, v.millisecondsSinceEpoch);
}
