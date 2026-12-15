import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/profile.dart';
import '../providers/profile_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _timeZoneController = TextEditingController();
  ProfileModel? _boundProfile;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(profileNotifierProvider.notifier).load());
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _timeZoneController.dispose();
    super.dispose();
  }

  void _bind(ProfileModel profile) {
    if (_boundProfile == profile) return;
    _boundProfile = profile;
    _firstNameController.text = profile.firstName ?? '';
    _lastNameController.text = profile.lastName ?? '';
    _timeZoneController.text = profile.timeZone ?? '';
  }

  Future<void> _save() async {
    final saved = await ref
        .read(profileNotifierProvider.notifier)
        .update(
          ProfileUpdate(
            firstName: _firstNameController.text.trim(),
            lastName: _lastNameController.text.trim(),
            timeZone: _timeZoneController.text.trim(),
          ),
        );
    if (!mounted || !saved) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Perfil atualizado.')));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileNotifierProvider);
    final profile = state.data;
    if (profile != null) _bind(profile);

    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: state.isLoading && profile == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                if (state.hasError) ...[
                  _ProfileError(
                    message: state.error.toString(),
                    onRetry: () {
                      ref.read(profileNotifierProvider.notifier).load();
                    },
                  ),
                  const SizedBox(height: 16),
                ],
                if (profile == null && !state.isLoading)
                  const _ProfileValue(label: 'Perfil', value: '-')
                else if (profile != null) ...[
                  _EditableField(
                    controller: _firstNameController,
                    label: 'Nome',
                  ),
                  const SizedBox(height: 12),
                  _EditableField(
                    controller: _lastNameController,
                    label: 'Sobrenome',
                  ),
                  const SizedBox(height: 12),
                  _ProfileValue(
                    label: 'Idioma nativo',
                    value: profile.nativeLanguage,
                  ),
                  const SizedBox(height: 12),
                  _ProfileValue(
                    label: 'Idioma-alvo',
                    value: profile.targetLanguage,
                  ),
                  const SizedBox(height: 12),
                  _EditableField(
                    controller: _timeZoneController,
                    label: 'Fuso horário',
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: state.isUpdating ? null : _save,
                    child: state.isUpdating
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Salvar alterações'),
                  ),
                  if (state.hasError) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Não foi possível salvar. Valores anteriores foram mantidos.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ],
            ),
    );
  }
}

class _EditableField extends StatelessWidget {
  const _EditableField({required this.controller, required this.label});

  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    ),
  );
}

class _ProfileValue extends StatelessWidget {
  const _ProfileValue({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) => InputDecorator(
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    ),
    child: Text(value == null || value!.isEmpty ? '-' : value!),
  );
}

class _ProfileError extends StatelessWidget {
  const _ProfileError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Não foi possível carregar o perfil.',
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
      const SizedBox(height: 4),
      Text(message),
      const SizedBox(height: 8),
      OutlinedButton(onPressed: onRetry, child: const Text('Tentar novamente')),
    ],
  );
}
