import 'package:firebase_vertexai/firebase_vertexai.dart';

import '../models/sentiment_label.dart';
import '../models/session_state.dart'; // provides SessionState and EngagementLevel

/// Counseling Agent
///
/// Selects one short, age-appropriate advice item for the child based on
/// the current session state. The primary path calls the Gemini Flash
/// model via firebase_vertexai with a structured prompt. If the call
/// fails or the device is offline, the agent falls back to a static
/// corpus of pre-written advice items matched to the sentiment label.
///
/// The advice text is stored in Firestore as a plain String against the
/// session document. No personal data, biometric data, or conversation
/// transcript is sent to or stored by the Gemini API call.
class CounselingAgent {
  static const String _modelId = 'gemini-1.5-flash';

  late final GenerativeModel _model;

  CounselingAgent() {
    _model = FirebaseVertexAI.instance.generativeModel(
      model: _modelId,
      generationConfig: GenerationConfig(
        temperature: 0.7,
        maxOutputTokens: 80,
      ),
    );
  }

  /// Generates one advice item for the child based on [state].
  ///
  /// Returns a plain String. The caller is responsible for displaying
  /// it in the Flutter UI and passing it to [SessionManager.endSession]
  /// for logging to Firestore.
  Future<String> generateAdvice(SessionState state) async {
    try {
      final prompt = _buildPrompt(state);
      final response = await _model.generateContent([Content.text(prompt)]);
      final text = response.text?.trim();
      if (text != null && text.isNotEmpty) {
        return text;
      }
    } catch (_) {
      // Network unavailable or API error: fall through to static fallback.
    }
    return _staticFallback(state.sentimentCurrent);
  }

  /// Constructs the Gemini prompt from the current [state].
  ///
  /// The prompt is intentionally constrained to prevent the model from
  /// producing clinical language, unsolicited diagnosis, or advice
  /// outside the growth-oriented scope of the application.
  String _buildPrompt(SessionState state) {
    final recentLabels = state.sentimentHistory
        .take(2)
        .map((l) => l.displayName)
        .toList();

    final historyNote = recentLabels.isEmpty
        ? 'This is the first session for this child.'
        : 'Recent sessions (most recent first): ${recentLabels.join(", ")}.';

    return '''
You are a supportive companion for a child aged 8 to 14.
The child's mood today is: ${state.sentimentCurrent.displayName}.
$historyNote

Give exactly one short suggestion to help the child feel better or maintain their mood.

Rules:
- One sentence only. No more than 20 words.
- No clinical or medical language.
- No mention of therapy, counseling, or medication.
- Practical and encouraging (for example: take a short walk, write one good thing that happened, talk to a friend, drink some water and rest).
- Suitable for a child aged 8 to 14.
''';
  }

  /// Maps a child's self-report tap response to an [EngagementLevel].
  ///
  /// Called by the SessionManager after the UI displays a follow-up
  /// question (used to distinguish anxious from sad). The [response]
  /// value is the string key of the option the child selected.
  /// This implements the queryChild(prompt) tool from the Phase 3
  /// tool schema; the prompt text itself is managed by the UI layer.
  EngagementLevel queryChild(String response) {
    switch (response.toLowerCase()) {
      case 'yes':
      case 'no':
        return EngagementLevel.responsive;
      case 'skip':
        return EngagementLevel.passive;
      default:
        return EngagementLevel.passive;
    }
  }

  /// Returns a safe, pre-written fallback advice item when the Gemini
  /// call is unavailable. These items are suitable for all children
  /// aged 8 to 14 and have been reviewed for tone and safety.
  String _staticFallback(SentimentLabel label) {
    const corpus = {
      SentimentLabel.happy:
          'Keep up the great energy and share your good mood with someone you care about today.',
      SentimentLabel.neutral:
          'Take five minutes to do something small that you enjoy.',
      SentimentLabel.sad:
          'Try writing down one small good thing that happened today, no matter how small it seems.',
      SentimentLabel.anxious:
          'Take three slow, deep breaths and remind yourself that you are doing your best.',
      SentimentLabel.tired:
          'Rest is important. Try stepping away from the screen for ten minutes.',
    };
    return corpus[label] ?? corpus[SentimentLabel.neutral]!;
  }
}
