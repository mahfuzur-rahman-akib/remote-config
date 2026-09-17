import 'package:flutter/material.dart';
import 'review_choice.dart';

/// Displays a dialog asking the user if they are enjoying the app.
///
/// Returns a [ReviewChoice] representing the user's interaction.
Future<ReviewChoice> showReviewPromptDialog(
  BuildContext context, {
  String title = 'Enjoying the app?',
  String message = "We'd love to hear your feedback.",
}) async {
  final choice = await showDialog<ReviewChoice>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: () => Navigator.pop(context, ReviewChoice.decline),
              child: const Text('☹️', style: TextStyle(fontSize: 28)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, ReviewChoice.later),
              child: const Text('😐', style: TextStyle(fontSize: 28)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, ReviewChoice.rate),
              child: const Text('😍', style: TextStyle(fontSize: 28)),
            ),
          ],
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, ReviewChoice.later),
          child: const Text('Remind me later'),
        ),
      ],
    ),
  );
  return choice ?? ReviewChoice.later;
}
