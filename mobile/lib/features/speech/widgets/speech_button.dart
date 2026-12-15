import 'package:flutter/material.dart';

class SpeechButton extends StatelessWidget {
  const SpeechButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.mic),
      label: const Text('Speak'),
    );
  }
}
