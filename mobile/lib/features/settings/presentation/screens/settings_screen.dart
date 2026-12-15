import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/settings_model.dart';
import '../../providers/settings_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _theme = 'system';
  double _voiceSpeed = 1.0;
  bool _notificationsEnabled = true;
  bool _microphoneEnabled = true;
  bool _speakerEnabled = true;
  final _dirtyFields = <String>{};
  SettingsModel? _boundData;
  bool _hasBoundState = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(settingsProvider.notifier).load());
  }

  void _bind(SettingsState state) {
    if (state.status != SettingsStatus.loaded ||
        (_hasBoundState && state.data == _boundData)) {
      return;
    }
    _boundData = state.data;
    _hasBoundState = true;
    _dirtyFields.clear();
    final data = state.data;
    _theme = data?.theme ?? 'system';
    _voiceSpeed = data?.voiceSpeed ?? 1.0;
    _notificationsEnabled = data?.notificationsEnabled ?? true;
    _microphoneEnabled = data?.microphoneEnabled ?? true;
    _speakerEnabled = data?.speakerEnabled ?? true;
  }

  Future<void> _save() async {
    final empty = ref.read(settingsProvider).data == null;
    final saved = await ref
        .read(settingsProvider.notifier)
        .update(
          SettingsUpdate(
            theme: empty || _dirtyFields.contains('theme') ? _theme : null,
            voiceSpeed: empty || _dirtyFields.contains('voiceSpeed')
                ? _voiceSpeed
                : null,
            notificationsEnabled:
                empty || _dirtyFields.contains('notificationsEnabled')
                ? _notificationsEnabled
                : null,
            microphoneEnabled:
                empty || _dirtyFields.contains('microphoneEnabled')
                ? _microphoneEnabled
                : null,
            speakerEnabled: empty || _dirtyFields.contains('speakerEnabled')
                ? _speakerEnabled
                : null,
          ),
        );
    if (!mounted || !saved) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('ConfiguraÃ§Ãµes salvas.')));
  }

  void _markDirty(String field) => setState(() => _dirtyFields.add(field));

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(settingsProvider);
    _bind(state);

    return Scaffold(
      appBar: AppBar(title: const Text('ConfiguraÃ§Ãµes')),
      body:
          (state.isLoading ||
              state.status == SettingsStatus.idle && !_hasBoundState)
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                if (state.hasError) ...[
                  _SettingsError(
                    isUpdateError: _hasBoundState,
                    message: state.error.toString(),
                    onRetry: () => ref.read(settingsProvider.notifier).load(),
                  ),
                  const SizedBox(height: 16),
                ],
                if (state.status == SettingsStatus.loaded && state.data == null)
                  const _UnconfiguredNotice(),
                if (state.status != SettingsStatus.error || _hasBoundState) ...[
                  _SettingsForm(
                    theme: _theme,
                    voiceSpeed: _voiceSpeed,
                    notificationsEnabled: _notificationsEnabled,
                    microphoneEnabled: _microphoneEnabled,
                    speakerEnabled: _speakerEnabled,
                    enabled: !state.isUpdating,
                    onThemeChanged: (value) {
                      if (value == null) return;
                      setState(() => _theme = value);
                      _markDirty('theme');
                    },
                    onVoiceSpeedChanged: (value) {
                      setState(() => _voiceSpeed = value);
                      _markDirty('voiceSpeed');
                    },
                    onNotificationsChanged: (value) {
                      setState(() => _notificationsEnabled = value);
                      _markDirty('notificationsEnabled');
                    },
                    onMicrophoneChanged: (value) {
                      setState(() => _microphoneEnabled = value);
                      _markDirty('microphoneEnabled');
                    },
                    onSpeakerChanged: (value) {
                      setState(() => _speakerEnabled = value);
                      _markDirty('speakerEnabled');
                    },
                  ),
                  if (_hasBoundState && state.data != null) ...[
                    const SizedBox(height: 24),
                    _ReadOnlyValue(
                      label: 'UsuÃ¡rio',
                      value: state.data!.userId,
                    ),
                    const SizedBox(height: 12),
                    _ReadOnlyValue(
                      label: 'Atualizado em',
                      value: state.data!.updatedAt?.toIso8601String(),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    key: const ValueKey('settings-save'),
                    onPressed: state.isUpdating ? null : _save,
                    child: state.isUpdating
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Salvar alteraÃ§Ãµes'),
                  ),
                ],
              ],
            ),
    );
  }
}

class _SettingsForm extends StatelessWidget {
  const _SettingsForm({
    required this.theme,
    required this.voiceSpeed,
    required this.notificationsEnabled,
    required this.microphoneEnabled,
    required this.speakerEnabled,
    required this.enabled,
    required this.onThemeChanged,
    required this.onVoiceSpeedChanged,
    required this.onNotificationsChanged,
    required this.onMicrophoneChanged,
    required this.onSpeakerChanged,
  });

  final String theme;
  final double voiceSpeed;
  final bool notificationsEnabled;
  final bool microphoneEnabled;
  final bool speakerEnabled;
  final bool enabled;
  final ValueChanged<String?> onThemeChanged;
  final ValueChanged<double> onVoiceSpeedChanged;
  final ValueChanged<bool> onNotificationsChanged;
  final ValueChanged<bool> onMicrophoneChanged;
  final ValueChanged<bool> onSpeakerChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      DropdownButtonFormField<String>(
        key: const ValueKey('settings-theme'),
        initialValue: ['light', 'dark', 'system'].contains(theme)
            ? theme
            : null,
        items: [
          for (final option in ['light', 'dark', 'system'])
            DropdownMenuItem(value: option, child: Text(option)),
        ],
        onChanged: enabled ? onThemeChanged : null,
        decoration: const InputDecoration(labelText: 'Tema'),
      ),
      const SizedBox(height: 20),
      Text('Velocidade da voz: ${voiceSpeed.toStringAsFixed(1)}x'),
      Slider(
        key: const ValueKey('settings-voice-speed'),
        value: voiceSpeed.clamp(0.5, 3.0),
        min: 0.5,
        max: 3.0,
        divisions: 25,
        label: '${voiceSpeed.toStringAsFixed(1)}x',
        onChanged: enabled ? onVoiceSpeedChanged : null,
      ),
      _SettingsSwitch(
        'NotificaÃ§Ãµes',
        notificationsEnabled,
        enabled,
        onNotificationsChanged,
      ),
      _SettingsSwitch(
        'Microfone',
        microphoneEnabled,
        enabled,
        onMicrophoneChanged,
      ),
      _SettingsSwitch(
        'Alto-falante',
        speakerEnabled,
        enabled,
        onSpeakerChanged,
      ),
    ],
  );
}

class _SettingsSwitch extends StatelessWidget {
  const _SettingsSwitch(this.title, this.value, this.enabled, this.onChanged);

  final String title;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile.adaptive(
    key: ValueKey('settings-$title'),
    contentPadding: EdgeInsets.zero,
    title: Text(title),
    value: value,
    onChanged: enabled ? onChanged : null,
  );
}

class _UnconfiguredNotice extends StatelessWidget {
  const _UnconfiguredNotice();

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        'PreferÃªncias ainda nÃ£o configuradas. Escolha suas opÃ§Ãµes e salve para persistir.',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    ),
  );
}

class _ReadOnlyValue extends StatelessWidget {
  const _ReadOnlyValue({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) => InputDecorator(
    decoration: InputDecoration(labelText: label),
    child: Text(value == null || value!.isEmpty ? '-' : value!),
  );
}

class _SettingsError extends StatelessWidget {
  const _SettingsError({
    required this.isUpdateError,
    required this.message,
    required this.onRetry,
  });

  final bool isUpdateError;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        isUpdateError
            ? 'NÃ£o foi possÃ­vel salvar as configuraÃ§Ãµes.'
            : 'NÃ£o foi possÃ­vel carregar as configuraÃ§Ãµes.',
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
      const SizedBox(height: 4),
      Text(message),
      const SizedBox(height: 8),
      OutlinedButton(
        key: const ValueKey('settings-retry'),
        onPressed: onRetry,
        child: const Text('Tentar novamente'),
      ),
    ],
  );
}
