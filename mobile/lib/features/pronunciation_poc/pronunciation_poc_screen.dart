import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/providers/core_providers.dart';
import '../speech/providers/speech_provider.dart';
import 'pronunciation_poc_models.dart';

/// Tela ISOLADA do POC de Pronunciation Assessment.
///
/// NÃO faz parte do Gold Path: é ferramenta de teste para validar engines de
/// pronúncia (Speechace / Azure) com referenceText + áudio real do aluno.
/// Gravação reutiliza o RecorderService existente (WAV PCM16 16kHz mono);
/// nenhum arquivo oficial foi alterado. O `rawResponse` da engine nunca é
/// exibido — fica disponível apenas na API p/ diagnóstico.
class PronunciationPocScreen extends ConsumerStatefulWidget {
  const PronunciationPocScreen({super.key});

  @override
  ConsumerState<PronunciationPocScreen> createState() =>
      _PronunciationPocScreenState();
}

class _PronunciationPocScreenState
    extends ConsumerState<PronunciationPocScreen> {
  static const _recordingFile = 'pronunciation_poc.wav';

  /// Resolve o caminho ABSOLUTO do WAV num diretório gravável do app.
  ///
  /// No Android o processo roda com CWD `/` (read-only): usar caminho relativo
  /// fazia o gravador falhar silenciosamente (bug do POC em device real).
  Future<String> _recordingPath() async {
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/$_recordingFile';
  }

  List<PocEngineInfo> _engines = const [];
  List<PocPhrase> _phrases = const [];
  String? _selectedEngine;
  String _variant = 'en-US';
  String _domain = 'sports';
  String? _selectedPhraseId;
  bool _loading = true;
  String? _error;

  bool _isRecording = false;
  bool _hasRecording = false;
  bool _assessing = false;
  PocResult? _result;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = ref.read(apiClientProvider);
      final enginesRes = await api.get<List<dynamic>>(
        '/poc/pronunciation/engines',
      );
      final phrasesRes = await api.get<List<dynamic>>(
        '/poc/pronunciation/phrases',
      );

      final engines = (enginesRes.data ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(PocEngineInfo.fromJson)
          .toList();
      final phrases = (phrasesRes.data ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(PocPhrase.fromJson)
          .toList();

      if (!mounted) return;
      setState(() {
        _engines = engines;
        _phrases = phrases;
        final configured = engines.where((e) => e.configured).toList();
        _selectedEngine = configured.isNotEmpty
            ? configured.first.id
            : (engines.isNotEmpty ? engines.first.id : null);
        _domain = phrases.isNotEmpty ? phrases.first.domain : 'sports';
        final firstOfDomain = phrases
            .where((p) => p.domain == _domain)
            .toList();
        _selectedPhraseId = firstOfDomain.isNotEmpty
            ? firstOfDomain.first.id
            : null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _toggleRecording() async {
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'POC requer gravação nativa (WAV). Rode em Android/iOS/desktop.',
          ),
        ),
      );
      return;
    }

    final recorder = ref.read(recorderServiceProvider);

    if (_isRecording) {
      final path = await recorder.stop();
      if (!mounted) return;
      setState(() {
        _isRecording = false;
        _hasRecording = path != null && path.isNotEmpty;
      });
      return;
    }

    final allowed = await recorder.hasPermission();
    if (!allowed) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Permissão de microfone negada.')),
        );
      }
      return;
    }

    await recorder.start(await _recordingPath());
    if (!mounted) return;
    setState(() {
      _isRecording = true;
      _hasRecording = false;
      _result = null;
    });
  }

  Future<void> _assess() async {
    final phraseId = _selectedPhraseId;
    final engine = _selectedEngine;
    if (phraseId == null || engine == null || !_hasRecording) return;

    setState(() {
      _assessing = true;
      _error = null;
      _result = null;
    });

    try {
      final file = File(await _recordingPath());
      final bytes = file.readAsBytesSync();
      final form = FormData.fromMap({
        'phraseId': phraseId,
        'variant': _variant,
        'engine': engine,
        'audio': MultipartFile.fromBytes(bytes, filename: 'poc.wav'),
      });

      final api = ref.read(apiClientProvider);
      final res = await api.post<Map<String, dynamic>>(
        '/poc/pronunciation/assess',
        data: form,
      );
      if (!mounted) return;
      setState(() {
        _result = PocResult.fromJson(res.data ?? const {});
      });
    } on DioException catch (e) {
      final data = e.response?.data;
      final message = data is Map && data['message'] != null
          ? data['message'].toString()
          : e.message?.toString() ?? 'Falha na avaliação.';
      if (mounted) setState(() => _error = message);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _assessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pronunciation POC')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null && _phrases.isEmpty
          ? _buildFatalError()
          : _buildBody(),
    );
  }

  Widget _buildFatalError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Falha ao carregar o POC'),
            const SizedBox(height: 8),
            Text(_error ?? '', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _load,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    final filtered = _phrases.where((p) => p.domain == _domain).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSelectors(filtered),
        const SizedBox(height: 16),
        Text(
          'Frases (${_domain == 'sports' ? 'Sports' : 'Travel'})',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        RadioGroup<String>(
          groupValue: _selectedPhraseId,
          onChanged: (value) => setState(() => _selectedPhraseId = value),
          child: Column(
            children: [for (final phrase in filtered) _buildPhraseTile(phrase)],
          ),
        ),
        const SizedBox(height: 20),
        _buildActions(),
        const SizedBox(height: 20),
        if (_error != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ),
        if (_result != null) _buildResult(_result!),
      ],
    );
  }

  Widget _buildSelectors(List<PocPhrase> filtered) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          initialValue: _selectedEngine,
          decoration: const InputDecoration(labelText: 'Engine'),
          items: [
            for (final engine in _engines)
              DropdownMenuItem(
                value: engine.id,
                child: Text(
                  '${engine.id}'
                  '${engine.configured ? '' : ' (não configurada)'}',
                ),
              ),
          ],
          onChanged: (value) => setState(() => _selectedEngine = value),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _variant,
          decoration: const InputDecoration(labelText: 'Variant'),
          items: const [
            DropdownMenuItem(value: 'en-US', child: Text('en-US')),
            DropdownMenuItem(value: 'en-GB', child: Text('en-GB')),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _variant = value);
          },
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'sports', label: Text('Sports')),
              ButtonSegment(value: 'travel', label: Text('Travel')),
            ],
            selected: {_domain},
            onSelectionChanged: (selection) {
              setState(() {
                _domain = selection.first;
                final firstOfDomain = _phrases
                    .where((p) => p.domain == _domain)
                    .toList();
                _selectedPhraseId = firstOfDomain.isNotEmpty
                    ? firstOfDomain.first.id
                    : null;
              });
            },
          ),
        ),
        if (filtered.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Frase: ${filtered.firstWhereOrNull((p) => p.id == _selectedPhraseId)?.text ?? ''}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
      ],
    );
  }

  Widget _buildPhraseTile(PocPhrase phrase) {
    return RadioListTile<String>(
      value: phrase.id,
      title: Text(phrase.text),
      subtitle: Text('CEFR ${phrase.cefrLevel} · ${phrase.id}'),
    );
  }

  Widget _buildActions() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _toggleRecording,
                icon: Icon(_isRecording ? Icons.stop : Icons.mic),
                label: Text(_isRecording ? 'Parar' : 'Gravar'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: (_hasRecording && !_assessing) ? _assess : null,
                icon: const Icon(Icons.assessment_outlined),
                label: _assessing
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Avaliar'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Áudio de referência ("Ouvir frase"): não usado no POC — exigiria
        // TTS do produto; prioridade é referenceText + áudio do aluno.
        const Text(
          'Ouvir a frase: não disponível no POC (sem TTS dedicado).',
          style: TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildResult(PocResult result) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Resultado — ${result.engine}',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 4),
        Text(
          'Variante ${result.variant} · ${result.language} · '
          'latência ${result.latencyMs}ms'
          '${result.engineVersion != null ? ' · ${result.engineVersion}' : ''}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 4),
        Text('Frase: ${result.referenceText}'),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _scoreRow('Pronunciation', result.pronunciationScore),
                _scoreRow('PronScore global', result.overallScore),
                _scoreRow('Fluency', result.fluencyScore),
                _scoreRow('Completeness', result.completenessScore),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (result.words.isNotEmpty) ...[
          const Text('Words', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  for (final word in result.words)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          Expanded(child: Text(word.word)),
                          Text(
                            word.score == null ? '—' : '${word.score!.round()}',
                          ),
                          if (word.errorType != null &&
                              word.errorType != 'None') ...[
                            const SizedBox(width: 8),
                            Text(
                              word.errorType!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
        if (result.phonemes.isNotEmpty) ...[
          const SizedBox(height: 12),
          const Text('Phonemes', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final phoneme in result.phonemes.take(40))
                Chip(
                  label: Text(
                    '${phoneme.phoneme} '
                    '${phoneme.score == null ? '—' : phoneme.score!.round()}',
                  ),
                ),
            ],
          ),
        ],
        if (result.errors.isNotEmpty) ...[
          const SizedBox(height: 12),
          const Text('Errors', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final error in result.errors)
                    Text(
                      '${error.errorType}'
                      '${error.word != null ? ' · ${error.word}' : ''}'
                      '${error.phoneme != null ? ' [${error.phoneme}]' : ''}',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _scoreRow(String label, double? score) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            score == null ? '—' : '${score.round()}/100',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

extension _FirstWhereOrNull<T> on List<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (final item in this) {
      if (test(item)) return item;
    }
    return null;
  }
}
