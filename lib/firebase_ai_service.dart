import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';

import 'ai_service.dart';

class FirebaseAiService implements AiService {
  final _model = FirebaseAI.googleAI().generativeModel(
    model: 'gemini-3.5-flash-lite',
  );

  @override
  Future<String> ask(String prompt) async {
    try {
      final r = await _model
          .generateContent([Content.text(prompt)])
          .timeout(const Duration(seconds: 20));
      final text = r.text?.trim() ?? '';
      if (text.isEmpty) throw AiException('No answer.');
      return text;
    } on TimeoutException {
      throw AiException('Timed out.');
    } on QuotaExceeded {
      throw RateLimitException();
    } on FirebaseAIException catch (e) {
      throw AiException(e.message);
    }
  }
}
