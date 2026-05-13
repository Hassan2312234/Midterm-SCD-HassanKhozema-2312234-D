import 'package:camera/camera.dart';

import '../agents/counseling_agent.dart';
import '../agents/reflection_agent.dart';
import '../agents/sentiment_reflex_agent.dart';
import '../models/sentiment_label.dart';
import '../models/session_state.dart';
import 'firestore_service.dart';

/// SessionManager
///
/// Orchestrates the three-agent pipeline for a single evening check-in.
/// This class implements the RESULT(s, a) -> s' transition model from the
/// Phase 1 state space specification.
///
/// Typical call order for one session:
///   1. beginSession(uid)        -- load history, run Reflection Agent
///   2. processFrame(imageFile)  -- Sentiment Reflex Agent
///   3. overrideSentiment(label) -- optional, if child selects anxious
///   4. getAdvice()              -- Counseling Agent
///   5. checkAlert()             -- evaluate G2 safety trigger
///   6. endSession()             -- log to Firestore, clear in-memory state
class SessionManager {
  final FirestoreService _firestoreService;
  final SentimentReflexAgent _sentimentAgent;
  final CounselingAgent _counselingAgent;
  final ReflectionAgent _reflectionAgent;

  SessionState _state = SessionState.initial;
  String? _currentUid;
  String? _pendingAdvice;

  SessionManager({
    FirestoreService? firestoreService,
    SentimentReflexAgent? sentimentAgent,
    CounselingAgent? counselingAgent,
    ReflectionAgent? reflectionAgent,
  })  : _firestoreService = firestoreService ?? FirestoreService(),
        _sentimentAgent = sentimentAgent ?? SentimentReflexAgent(),
        _counselingAgent = counselingAgent ?? CounselingAgent(),
        _reflectionAgent = reflectionAgent ?? ReflectionAgent();

  /// Read-only access to the current in-memory state.
  SessionState get currentState => _state;

  // ── Action: BEGIN_SESSION ─────────────────────────────────────────────────

  /// Loads session history from Firestore and runs the Reflection Agent
  /// on the two most recent sessions.
  ///
  /// Must be called before any other action in the session.
  Future<void> beginSession(String uid) async {
    _currentUid = uid;
    _state = await _firestoreService.loadSessionState(uid);

    // Reflection Agent: evaluate improvement from the previous session.
    // Requires at least two prior sessions in history.
    if (_state.sentimentHistory.length >= 2) {
      final previousSession = _state.sentimentHistory[0];
      final sessionBeforeThat = _state.sentimentHistory[1];

      final improved = _reflectionAgent.evaluateSession(
        previous: sessionBeforeThat,
        current: previousSession,
      );

      await _firestoreService.updateEffectivenessFlag(uid, improved);
    }
  }

  // ── Action: ANALYZE_SENTIMENT ─────────────────────────────────────────────

  /// Runs the Sentiment Reflex Agent on [imageFile] and updates
  /// s_sentiment_current in the in-memory state.
  ///
  /// The image file path points to a temporary file created by the camera
  /// package. It is not persisted to Firestore and is deleted when
  /// endSession() is called.
  Future<SentimentLabel> processFrame(XFile imageFile) async {
    final label = await _sentimentAgent.analyzeSentiment(imageFile);
    _state = _state.copyWith(sentimentCurrent: label);
    return label;
  }

  /// Overrides the detected sentiment label with the child's self-reported
  /// response from the follow-up tap question.
  ///
  /// Used specifically to set [SentimentLabel.anxious] when the camera
  /// returns [SentimentLabel.sad] but the child selects the anxious option.
  void overrideSentiment(SentimentLabel label) {
    _state = _state.copyWith(sentimentCurrent: label);
  }

  // ── Action: GENERATE_ADVICE ───────────────────────────────────────────────

  /// Calls the Counseling Agent and caches the advice text for logging.
  /// Returns the advice String for display in the Flutter UI.
  Future<String> getAdvice() async {
    final advice = await _counselingAgent.generateAdvice(_state);
    _pendingAdvice = advice;
    return advice;
  }

  // ── Action: CHECK_ALERT ───────────────────────────────────────────────────

  /// Evaluates the G2 safety trigger condition.
  ///
  /// Returns true if the last three consecutive sessions all had a
  /// negative sentiment label (sad, anxious, or tired), indicating that
  /// a parental alert notification should be sent via FCM.
  Future<bool> checkAlert() async {
    if (_currentUid == null) return false;
    final shouldAlert =
        await _firestoreService.checkNegativeTrend(_currentUid!);

    if (shouldAlert) {
      await _firestoreService.setAlertStatus(
          _currentUid!, AlertStatus.alerted);
      _state = _state.copyWith(alertStatus: AlertStatus.alerted);
    }

    return shouldAlert;
  }

  // ── Action: END_SESSION ───────────────────────────────────────────────────

  /// Writes the session record to Firestore and resets all in-memory state.
  ///
  /// COPPA 2025 compliance:
  ///   Only the sentiment label String and advice text String are written
  ///   to Firestore. No biometric data is present in this call.
  ///   After this method returns, no session data remains in memory.
  Future<void> endSession() async {
    if (_currentUid == null) return;

    await _firestoreService.logSession(
      uid: _currentUid!,
      sentimentLabel: _state.sentimentCurrent.name,
      adviceText: _pendingAdvice ?? '',
    );

    // Reset all in-memory state (END_SESSION action).
    _state = SessionState.initial;
    _pendingAdvice = null;
    _currentUid = null;
  }

  /// Releases resources held by the Sentiment Reflex Agent.
  Future<void> dispose() async {
    await _sentimentAgent.dispose();
  }
}
