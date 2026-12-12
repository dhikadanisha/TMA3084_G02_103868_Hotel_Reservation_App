import 'package:flutter/material.dart';

import 'ai_service.dart';
import 'firebase_ai_service.dart';

enum AiStatus { empty, loading, success, error }

class AiScreen extends StatefulWidget {
  AiScreen({super.key, AiService? service})
    : service = service ?? FirebaseAiService();

  final AiService service;

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  final _prompt = TextEditingController();
  AiStatus _status = AiStatus.empty;
  String _answer = '';
  String _error = '';

  @override
  void dispose() {
    _prompt.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final question = _prompt.text.trim();
    if (question.isEmpty) return;

    setState(() => _status = AiStatus.loading);
    try {
      final a = await widget.service.ask(question);
      if (!mounted) return;
      setState(() {
        _answer = a;
        _status = AiStatus.success;
      });
    } on AiException catch (e) {
      _fail(e.message);
    } catch (_) {
      _fail('Something went wrong.');
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _error = message;
      _status = AiStatus.error;
    });
  }

  Widget _body() => switch (_status) {
    AiStatus.empty => const Center(
      child: Text('Ask a hotel or travel question to begin.'),
    ),
    AiStatus.loading => const Center(child: CircularProgressIndicator()),
    AiStatus.success => SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: Padding(padding: const EdgeInsets.all(16), child: Text(_answer)),
      ),
    ),
    AiStatus.error => Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_error, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 12),
          FilledButton(onPressed: _ask, child: const Text('Try again')),
        ],
      ),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final isLoading = _status == AiStatus.loading;
    return Scaffold(
      appBar: AppBar(title: const Text('Ask Gemini Assistant')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _prompt,
              decoration: InputDecoration(
                labelText: 'Your question',
                hintText: 'e.g. Suggest 3 hotels in Kuching',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: isLoading ? null : _ask,
                icon: const Icon(Icons.auto_awesome),
                label: Text(isLoading ? 'Asking...' : 'Ask'),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(child: _body()),
          ],
        ),
      ),
    );
  }
}
