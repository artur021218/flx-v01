import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SubscriptionScreen extends StatelessWidget {
  final String? plan;
  final String? status;
  final int? trialDaysLeft;
  final String? renewDate;
  final VoidCallback? onUpgrade;
  final VoidCallback? onCancel;

  const SubscriptionScreen({
    super.key,
    this.plan,
    this.status,
    this.trialDaysLeft,
    this.renewDate,
    this.onUpgrade,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Minha Assinatura')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Current plan
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.card_membership,
                    size: 48,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    plan ?? 'Plano Free',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: status == 'ACTIVE'
                          ? Colors.green.shade100
                          : Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      status ?? 'ATIVO',
                      style: TextStyle(
                        color: status == 'ACTIVE'
                            ? Colors.green.shade800
                            : Colors.orange.shade800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Trial info
          if (trialDaysLeft != null && trialDaysLeft! > 0)
            Card(
              child: ListTile(
                leading: const Icon(Icons.timer_outlined),
                title: Text('$trialDaysLeft dias restantes do Trial'),
                subtitle: const Text('Período gratuito'),
              ),
            ),
          if (renewDate != null)
            Card(
              child: ListTile(
                leading: const Icon(Icons.date_range),
                title: Text('Renovação: $renewDate'),
              ),
            ),
          const SizedBox(height: 16),

          // Resources
          Text('Recursos', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          _resourceTile(
            context,
            'Atividades por dia',
            plan == 'Premium' ? 'Ilimitado' : '5',
            plan == 'Premium',
          ),
          _resourceTile(
            context,
            'Reconhecimento de voz',
            plan == 'Premium' ? 'Ilimitado' : 'Básico',
            plan == 'Premium',
          ),
          _resourceTile(
            context,
            'Feedback detalhado',
            plan == 'Premium' ? 'Completo' : 'Resumido',
            plan == 'Premium',
          ),
          _resourceTile(
            context,
            'Suporte',
            plan == 'Premium' ? 'Prioritário' : 'E-mail',
            plan == 'Premium',
          ),
          const SizedBox(height: 24),

          // Actions
          if (plan != 'Premium')
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  if (onUpgrade != null) {
                    onUpgrade!();
                  } else {
                    context.go('/checkout');
                  }
                },
                child: const Text('Alterar plano'),
              ),
            ),
          const SizedBox(height: 8),
          if (plan == 'Premium')
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onCancel,
                child: const Text('Cancelar assinatura'),
              ),
            ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => context.go('/home'),
              child: const Text('Voltar'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _resourceTile(
    BuildContext context,
    String label,
    String value,
    bool available,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(
          available ? Icons.check_circle : Icons.cancel,
          color: available ? Colors.green : Colors.grey,
        ),
        title: Text(label),
        trailing: Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: available ? null : Colors.grey,
          ),
        ),
      ),
    );
  }
}

class CheckoutScreen extends StatelessWidget {
  final String? planName;
  final double? price;
  final VoidCallback? onSubscribe;

  const CheckoutScreen({
    super.key,
    this.planName,
    this.price,
    this.onSubscribe,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Finalizar assinatura')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    planName ?? 'Premium',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'R\$${price?.toStringAsFixed(2) ?? '29,90'}/mês',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('• Atividades ilimitadas'),
                  const Text('• Reconhecimento de voz avançado'),
                  const Text('• Feedback detalhado'),
                  const Text('• Suporte prioritário'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Resumo',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Plano'),
                      Text(planName ?? 'Premium'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Valor'),
                      Text(
                        'R\$${price?.toStringAsFixed(2) ?? '29,90'}/mês',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                if (onSubscribe != null) onSubscribe!();
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Assinatura confirmada!'),
                    content: const Text('Seu plano foi ativado.'),
                    actions: [
                      FilledButton(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          context.go('/subscription');
                        },
                        child: const Text('OK'),
                      ),
                    ],
                  ),
                );
              },
              child: const Text('Assinar Agora'),
            ),
          ),
        ],
      ),
    );
  }
}

class TrialExpiredScreen extends StatelessWidget {
  final VoidCallback? onViewPlans;
  const TrialExpiredScreen({super.key, this.onViewPlans});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.hourglass_empty, size: 80, color: Colors.orange),
              const SizedBox(height: 24),
              Text(
                'Seu período gratuito terminou.',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(
                'Continue aprendendo assinando um plano.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () {
                  if (onViewPlans != null) {
                    onViewPlans!();
                  } else {
                    context.go('/subscription');
                  }
                },
                child: const Text('Ver Planos'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.go('/login'),
                child: const Text('Sair'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class UpgradePremiumScreen extends StatelessWidget {
  final VoidCallback? onUpgrade;
  const UpgradePremiumScreen({super.key, this.onUpgrade});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Premium')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 16),
          const Icon(Icons.workspace_premium, size: 64, color: Colors.amber),
          const SizedBox(height: 16),
          Text(
            'Torne-se Premium',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          _compareRow('Atividades', '5/dia', 'Ilimitado'),
          _compareRow('Voz', 'Básico', 'Avançado'),
          _compareRow('Feedback', 'Resumido', 'Detalhado'),
          _compareRow('Suporte', 'E-mail', 'Prioritário'),
          _compareRow('Preço', 'Grátis', 'R\$29,90/mês'),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                if (onUpgrade != null) {
                  onUpgrade!();
                } else {
                  context.go('/checkout');
                }
              },
              child: const Text('Quero ser Premium'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _compareRow(String label, String free, String premium) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: Text(
                free,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
            Expanded(
              child: Text(
                premium,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.amber,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AccountBlockedScreen extends StatelessWidget {
  final VoidCallback? onContact;
  const AccountBlockedScreen({super.key, this.onContact});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.shield_outlined, size: 80, color: Colors.red),
              const SizedBox(height: 24),
              Text(
                'Sua conta foi bloqueada.',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(
                'Entre em contato com o suporte.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () {
                  if (onContact != null) onContact!();
                },
                child: const Text('Contato'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.go('/login'),
                child: const Text('Logout'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AccountDisabledScreen extends StatelessWidget {
  final VoidCallback? onContact;
  const AccountDisabledScreen({super.key, this.onContact});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.person_off, size: 80, color: Colors.grey),
              const SizedBox(height: 24),
              Text(
                'Sua conta está desativada.',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(
                'Caso queira retornar entre em contato.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () {
                  if (onContact != null) onContact!();
                },
                child: const Text('Contato'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.go('/login'),
                child: const Text('Novo Cadastro'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
