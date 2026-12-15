/// Regras de cadastro (idade 5..99 anos, formatação de data).
///
/// Funções puras para validação/teste unitário; a UI (RegisterPage) consome
/// apenas `validateBirthDate`, `formatBirthDateIso` e `formatBirthDateBr`.
const String regBirthDateRequiredMessage = 'A data de nascimento é obrigatória';
const String regBirthDateMinimumAgeMessage = 'É necessário ter pelo menos 5 anos';
const String regBirthDateMaximumAgeMessage = 'A idade deve ser inferior a 100 anos';
const String regBirthDateFutureMessage = 'A data de nascimento não pode ser no futuro';
const String regGenderRequiredMessage = 'O sexo é obrigatório.';

/// Calcula idade exata (ano/mês/dia) de `birthDate` relativa a [asOf]
/// (padrão: hoje). Negativo = data futura.
int calculateAge(DateTime birthDate, {DateTime? asOf}) {
  final today = asOf ?? DateTime.now();
  final reference = DateTime(today.year, today.month, today.day);
  final birthday = DateTime(birthDate.year, birthDate.month, birthDate.day);

  var age = reference.year - birthday.year;
  if (reference.month < birthday.month ||
      (reference.month == birthday.month && reference.day < birthday.day)) {
    age -= 1;
  }
  return age;
}

/// Retorna mensagem de erro de validação ou `null` se a data for válida
/// (idade entre 5 e 99 anos, sem data futura).
String? validateBirthDate({
  required DateTime? birthDate,
  DateTime? asOf,
}) {
  if (birthDate == null) return regBirthDateRequiredMessage;

  final age = calculateAge(birthDate, asOf: asOf);
  if (age < 0) return regBirthDateFutureMessage;
  if (age < 5) return regBirthDateMinimumAgeMessage;
  if (age >= 100) return regBirthDateMaximumAgeMessage;
  return null;
}

/// Formata data como `YYYY-MM-DD` (payload do backend).
String formatBirthDateIso(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Formata data como `DD/MM/AAAA` (exibição no campo).
String formatBirthDateBr(DateTime date) {
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$d/$m/${date.year}';
}