import 'package:dio/dio.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/ui/fl_button.dart';
import '../../../core/ui/fl_text_field.dart';
import '../../auth/domain/registration_rules.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../../auth/presentation/providers/auth_state.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _birthdayController = TextEditingController();
  DateTime? _birthday;
  String? _gender;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _termsAccepted = false;

  /// Parse e valida data no formato DD/MM/YYYY
  DateTime? _parseBirthDateBr(String? text) {
    if (text == null || text.isEmpty) return null;

    final parts = text.split('/');
    if (parts.length != 3) return null;

    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);

    if (day == null || month == null || year == null) return null;
    if (year < 1000 || year > 9999) return null; // Ano deve ter 4 dígitos
    if (month < 1 || month > 12) return null;
    if (day < 1 || day > 31) return null;

    try {
      final date = DateTime(year, month, day);
      // Verifica se a data é válida (ex: 31/02/1961 não é válida)
      if (date.day != day || date.month != month || date.year != year) {
        return null;
      }
      return date;
    } catch (e) {
      return null;
    }
  }

  /// Valida se a data está dentro da faixa de idade permitida (3 a 99 anos)
  String? _validateBirthDateRange(DateTime? date) {
    if (date == null) return 'A data de nascimento é obrigatória';

    final today = DateTime.now();
    final minDate = DateTime(
      today.year - 99,
      today.month,
      today.day,
    ).add(const Duration(days: 1));
    final maxDate = DateTime(today.year - 3, today.month, today.day);

    if (date.isAfter(maxDate)) {
      return 'É necessário ter pelo menos 3 anos';
    }

    if (date.isBefore(minDate)) {
      return 'A idade deve ser inferior a 100 anos';
    }

    return null;
  }

  /// Handler para quando o usuário digita no campo de data
  void _onBirthdayChanged(String value) {
    final date = _parseBirthDateBr(value);
    if (date != null) {
      // Atualiza o estado interno apenas se a data for válida
      setState(() {
        _birthday = date;
      });
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _birthdayController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthday() async {
    final today = DateTime.now();
    final reference = DateTime(today.year, today.month, today.day);
    // Idade permitida: >= 3 e < 100 anos (máx. 99).
    final firstDate = DateTime(
      reference.year - 100,
      reference.month,
      reference.day,
    ).add(const Duration(days: 1));
    final lastDate = DateTime(
      reference.year - 3,
      reference.month,
      reference.day,
    );

    // Se a data já escolhida saiu da faixa (app aberto por muito tempo),
    // volta para o limite válido para não estourar o assert do picker.
    DateTime initialDate = lastDate;
    if (_birthday != null &&
        !_birthday!.isBefore(firstDate) &&
        !_birthday!.isAfter(lastDate)) {
      initialDate = _birthday!;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: 'Data de nascimento',
    );
    if (picked == null) return;
    setState(() {
      _birthday = picked;
      _birthdayController.text = formatBirthDateBr(picked);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_termsAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Você deve aceitar os termos de serviço.'),
        ),
      );
      return;
    }

    try {
      await ref
          .read(authProvider.notifier)
          .register(
            email: _emailController.text.trim(),
            password: _passwordController.text,
            firstName: _firstNameController.text.trim(),
            lastName: _lastNameController.text.trim(),
            birthday: formatBirthDateIso(_birthday!),
            gender: _gender!,
          );
    } catch (e, s) {
      if (!mounted) return;
      final msg = _errorMessage(e);
      // Mantemos o stack trace disponível para debug (dev), mas não o exibimos.
      debugPrint('REGISTER ERROR: $e');
      debugPrintStack(stackTrace: s);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  /// Traduce erro técnico de Dio a mensagem amigável antes de mostrar na UI.
  /// Sólo HTTP 409 + body indicando e-mail já registrado recibe a mensagem
  /// específica. Demás errores continúam no su contexto (commodity DioException
  /// -> message do backend; otros -> toString sem stack).
  String _errorMessage(Object error) {
    if (error is DioException) {
      final status = error.response?.statusCode;
      final data = error.response?.data;
      final message = (data is Map) && data['message'] != null
          ? data['message'].toString()
          : null;

      if (status == 409 &&
          message != null &&
          _looksLikeEmailRegistered(message)) {
        return 'Este e-mail já está cadastrado. Entre na sua conta ou use outro e-mail.';
      }
      if (message != null && message.isNotEmpty) return message;
    }
    return error.toString();
  }

  bool _looksLikeEmailRegistered(String message) {
    final lower = message.toUpperCase();
    return lower.contains('EMAIL') &&
        (lower.contains('REGISTERED') ||
            lower.contains('CADASTRADO') ||
            lower.contains('EXISTS') ||
            lower.contains('EXISTE'));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authProvider, (_, state) {
      if (state.status == AuthStatus.authenticated) {
        context.go('/welcome');
      }
    });

    final authState = ref.watch(authProvider);
    final isLoading = authState.isAuthenticating;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Criar conta'),
        leading: BackButton(onPressed: () => context.pop()),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Crie sua conta',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Comece a aprimorar sua fala hoje mesmo.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 32),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: FLTextField(
                          controller: _firstNameController,
                          labelText: 'Nome',
                          textInputAction: TextInputAction.next,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Informe seu nome.'
                              : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: FLTextField(
                          controller: _lastNameController,
                          labelText: 'Sobrenome',
                          textInputAction: TextInputAction.next,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Informe seu sobrenome.'
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FLTextField(
                    controller: _emailController,
                    labelText: 'Email',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Informe o email.';
                      }
                      if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(v.trim())) {
                        return 'Informe um email válido.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  FLTextField(
                    controller: _passwordController,
                    labelText: 'Senha',
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.next,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                    validator: (v) => (v == null || v.length < 6)
                        ? 'A senha deve ter no mínimo 6 caracteres.'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  FLTextField(
                    controller: _confirmPasswordController,
                    labelText: 'Confirmar senha',
                    obscureText: _obscureConfirm,
                    textInputAction: TextInputAction.done,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirm
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () =>
                          setState(() => _obscureConfirm = !_obscureConfirm),
                    ),
                    validator: (v) {
                      if (v != _passwordController.text) {
                        return 'As senhas não coincidem.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _birthdayController,
                    readOnly: false,
                    decoration: InputDecoration(
                      labelText: 'Data de nascimento',
                      hintText: 'DD/MM/AAAA',
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.calendar_today_outlined),
                        onPressed: _pickBirthday,
                      ),
                    ),
                    onChanged: _onBirthdayChanged,
                    validator: (value) {
                      // Se o usuário digitou algo, valida o formato e a data
                      if (value != null && value.isNotEmpty) {
                        final date = _parseBirthDateBr(value);
                        if (date == null) {
                          return 'Data inválida. Use o formato DD/MM/AAAA';
                        }
                        return _validateBirthDateRange(date);
                      }
                      // Se não digitou nada, verifica se tem data selecionada pelo calendário
                      return _birthday == null
                          ? 'A data de nascimento é obrigatória'
                          : _validateBirthDateRange(_birthday);
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _gender,
                    decoration: const InputDecoration(
                      labelText: 'Sexo',
                      hintText: 'Selecione',
                    ),
                    items: const [
                      DropdownMenuItem(value: 'male', child: Text('Masculino')),
                      DropdownMenuItem(
                        value: 'female',
                        child: Text('Feminino'),
                      ),
                      DropdownMenuItem(value: 'other', child: Text('Outros')),
                    ],
                    onChanged: (value) => setState(() => _gender = value),
                    validator: (value) =>
                        value == null ? regGenderRequiredMessage : null,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 24.0,
                        width: 24.0,
                        child: Checkbox(
                          value: _termsAccepted,
                          onChanged: (val) =>
                              setState(() => _termsAccepted = val ?? false),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 2.5),
                          child: RichText(
                            text: TextSpan(
                              style: theme.textTheme.bodySmall,
                              children: [
                                const TextSpan(
                                  text: 'Eu li e concordo com os ',
                                ),
                                TextSpan(
                                  text: 'Termos de Serviço',
                                  style: const TextStyle(
                                    decoration: TextDecoration.underline,
                                  ),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      // TODO: Navigate to Terms of Service
                                    },
                                ),
                                const TextSpan(text: ' e a '),
                                TextSpan(
                                  text: 'Política de Privacidade',
                                  style: const TextStyle(
                                    decoration: TextDecoration.underline,
                                  ),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      // TODO: Navigate to Privacy Policy
                                    },
                                ),
                                const TextSpan(text: '.'),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  FLButton(
                    onPressed: isLoading || !_termsAccepted ? null : _submit,
                    loading: isLoading,
                    child: const Text('Criar conta'),
                  ),
                  const SizedBox(height: 24),
                  Align(
                    alignment: Alignment.center,
                    child: TextButton(
                      onPressed: () => context.pop(),
                      child: RichText(
                        text: TextSpan(
                          style: theme.textTheme.bodyMedium,
                          children: [
                            const TextSpan(text: 'Já tem uma conta? '),
                            TextSpan(
                              text: 'Entrar',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
