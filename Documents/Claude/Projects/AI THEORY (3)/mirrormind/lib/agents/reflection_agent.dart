import '../models/sentiment_label.dart';

/// Reflection Agent
///
/// Runs at the start of each new session, before the camera activates.
/// Compares the two most recent session sentiment labels to determine
/// whether the advice delivered in the previous session correlated with
/// an improvement in the child's emotional state.
///
/// Design note:
///   A boolean effectiveness flag is used instead of a continuous
///   utility-weight update. This is deliberate: the session frequency
///   (daily evening check-in) and the small advice corpus make a binary
///   improvement/no-improvement record sufficient and easier to present
///   to parents in the dashboard. The flag is written back to the
///   previous session document in Firestore by [FirestoreService].
class ReflectionAgent {
  /// Returns true if [current] is equal to or better than [previous]
  /// on the five-point sentiment scale.
  ///
  /// Scale (defined in the Phase 1 state space specification):
  ///   happy (4) > neutral (3) > sad (2) > anxious (1) = tired (1)
  ///
  /// A stable mood (same label) is counted as non-negative, so the flag
  /// returns true for no change as well as improvement.
  bool evaluateSession({
    required SentimentLabel previous,
    required SentimentLabel current,
  }) {
    return current.score >= previous.score;
  }

  /// Returns a human-readable summary of the reflection result.
  /// Used for the parent dashboard display and session logging.
  String summarise({
    required SentimentLabel previous,
    required SentimentLabel current,
    required String previousAdviceText,
  }) {
    final improved = evaluateSession(previous: previous, current: current);
    final direction = improved ? 'improved or stable' : 'declined';

    return 'After the suggestion "$previousAdviceText", '
        'mood moved from ${previous.displayName} to ${current.displayName} ($direction).';
  }
}
