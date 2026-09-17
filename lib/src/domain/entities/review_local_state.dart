class ReviewLocalState {
  final int goodSessionCount;
  final int badSessionCount;
  final bool permanentlyDeclined;
  final DateTime? lastPromptedAt;

  const ReviewLocalState({
    required this.goodSessionCount,
    required this.badSessionCount,
    required this.permanentlyDeclined,
    this.lastPromptedAt,
  });

  factory ReviewLocalState.initial() => const ReviewLocalState(
        goodSessionCount: 0,
        badSessionCount: 0,
        permanentlyDeclined: false,
        lastPromptedAt: null,
      );

  ReviewLocalState copyWith({
    int? goodSessionCount,
    int? badSessionCount,
    bool? permanentlyDeclined,
    DateTime? lastPromptedAt,
  }) =>
      ReviewLocalState(
        goodSessionCount: goodSessionCount ?? this.goodSessionCount,
        badSessionCount: badSessionCount ?? this.badSessionCount,
        permanentlyDeclined: permanentlyDeclined ?? this.permanentlyDeclined,
        lastPromptedAt: lastPromptedAt ?? this.lastPromptedAt,
      );
}
