import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// ──────────────────────────────────────────────
// UX-030.250 — CERTIFICATE
// ──────────────────────────────────────────────
class CertificateScreen extends StatelessWidget {
  final String? studentName;
  final String? course;
  final String? date;
  final int? hours;
  final String? code;
  final String? pdfUrl;
  final VoidCallback? onDownload;
  final VoidCallback? onShare;

  const CertificateScreen({
    super.key,
    this.studentName,
    this.course,
    this.date,
    this.hours,
    this.code,
    this.pdfUrl,
    this.onDownload,
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Certificado'),
        actions: [
          if (onShare != null)
            IconButton(icon: const Icon(Icons.share), onPressed: onShare),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Card principal
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(Icons.verified, size: 64, color: Colors.teal),
                  const SizedBox(height: 12),
                  Text(
                    'Certificado de Conclusão',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'FlyLang',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 24),
                  if (studentName != null)
                    Text(
                      studentName!,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  const SizedBox(height: 4),
                  if (course != null) Text('Concluiu o curso: $course'),
                  const SizedBox(height: 12),
                  if (date != null)
                    Text(date!, style: TextStyle(color: Colors.grey.shade600)),
                  if (hours != null) Text('Carga horária: ${hours}h'),
                  const Divider(height: 32),
                  if (code != null) ...[
                    Text(
                      'Código de validação',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          code!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (onDownload != null)
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onDownload,
                icon: const Icon(Icons.download),
                label: const Text('Baixar PDF'),
              ),
            ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────
// UX-030.260 — SHARE RESULT
// ──────────────────────────────────────────────
class ShareResultScreen extends StatelessWidget {
  final int? score;
  final String? level;
  final String? activity;
  final VoidCallback? onShare;
  final VoidCallback? onCopyLink;

  const ShareResultScreen({
    super.key,
    this.score,
    this.level,
    this.activity,
    this.onShare,
    this.onCopyLink,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Compartilhar resultado')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Text(
                        '${score ?? 0}%',
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: (score ?? 0) >= 60
                                  ? Colors.green
                                  : Colors.orange,
                            ),
                      ),
                      const SizedBox(height: 8),
                      if (level != null) Text('Nível $level'),
                      if (activity != null)
                        Text(
                          activity!,
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Social buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _socialBtn(Icons.share, 'Compartilhar', () {
                    if (onShare != null) onShare!();
                  }),
                  const SizedBox(width: 12),
                  _socialBtn(Icons.link, 'Copiar link', () {
                    if (onCopyLink != null) onCopyLink!();
                  }),
                ],
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.pop(),
                child: const Text('Cancelar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _socialBtn(IconData icon, String label, VoidCallback onTap) {
    return Column(
      children: [
        IconButton.filled(onPressed: onTap, icon: Icon(icon)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

// ──────────────────────────────────────────────
// UX-030.270 — HELP CENTER
// ──────────────────────────────────────────────
class HelpCenterScreen extends StatelessWidget {
  final VoidCallback? onFaq;
  final VoidCallback? onContact;
  final VoidCallback? onTutorials;
  final VoidCallback? onPrivacy;
  final VoidCallback? onTerms;
  final VoidCallback? onAbout;

  const HelpCenterScreen({
    super.key,
    this.onFaq,
    this.onContact,
    this.onTutorials,
    this.onPrivacy,
    this.onTerms,
    this.onAbout,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajuda')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _menuTile(context, Icons.help_outline, 'FAQ', () {
            if (onFaq != null) {
              onFaq!();
            } else {
              context.go('/faq');
            }
          }),
          _menuTile(context, Icons.mail_outline, 'Fale conosco', onContact),
          _menuTile(context, Icons.school_outlined, 'Tutoriais', () {
            if (onTutorials != null) {
              onTutorials!();
            } else {
              context.go('/tutorial-runtime');
            }
          }),
          const Divider(),
          _menuTile(
            context,
            Icons.privacy_tip_outlined,
            'Privacidade',
            onPrivacy,
          ),
          _menuTile(
            context,
            Icons.description_outlined,
            'Termos de uso',
            onTerms,
          ),
          _menuTile(context, Icons.info_outline, 'Sobre o FlyLang', () {
            if (onAbout != null) {
              onAbout!();
            } else {
              context.go('/about');
            }
          }),
        ],
      ),
    );
  }

  Widget _menuTile(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback? onTap,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

// ──────────────────────────────────────────────
// UX-030.280 — FAQ
// ──────────────────────────────────────────────
class FAQScreen extends StatelessWidget {
  const FAQScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Perguntas frequentes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          ..._faqs.map((faq) => _faqCard(context, faq['q']!, faq['a']!)),
        ],
      ),
    );
  }

  final List<Map<String, String>> _faqs = const [
    {
      'q': 'Como funciona uma atividade?',
      'a': 'Você escuta um áudio, grava sua resposta e recebe feedback da IA.',
    },
    {
      'q': 'Preciso de internet?',
      'a': 'Sim, as atividades requerem conexão para processamento de voz.',
    },
    {
      'q': 'Quanto tempo leva cada atividade?',
      'a': 'Em média 5 minutos por atividade.',
    },
    {
      'q': 'Posso refazer uma atividade?',
      'a': 'Sim, todas as atividades podem ser refeitas.',
    },
    {
      'q': 'Como o nível é definido?',
      'a':
          'Através do teste de nivelamento inicial e seu desempenho nas atividades.',
    },
    {
      'q': 'O que significa Premium?',
      'a': 'Premium dá acesso a atividades ilimitadas e recursos avançados.',
    },
  ];

  Widget _faqCard(BuildContext context, String question, String answer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        title: Text(
          question,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(answer),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────
// UX-030.290 — ABOUT
// ──────────────────────────────────────────────
class AboutScreen extends StatelessWidget {
  final String? version;
  final String? buildNumber;
  final VoidCallback? onLicenses;
  final VoidCallback? onPrivacy;
  final VoidCallback? onTerms;
  final VoidCallback? onContact;

  const AboutScreen({
    super.key,
    this.version,
    this.buildNumber,
    this.onLicenses,
    this.onPrivacy,
    this.onTerms,
    this.onContact,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sobre o FlyLang')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 24),
          const Icon(Icons.auto_awesome, size: 64, color: Colors.indigo),
          const SizedBox(height: 8),
          Text(
            'FlyLang',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'Aprenda idiomas com IA',
            style: TextStyle(color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          _aboutTile(context, 'Versão', version ?? '1.0.0'),
          _aboutTile(context, 'Build', buildNumber ?? '1'),
          const Divider(),
          _menuTile(
            context,
            Icons.code,
            'Licenças de código aberto',
            onLicenses,
          ),
          _menuTile(
            context,
            Icons.privacy_tip_outlined,
            'Política de privacidade',
            onPrivacy,
          ),
          _menuTile(
            context,
            Icons.description_outlined,
            'Termos de uso',
            onTerms,
          ),
          _menuTile(context, Icons.mail_outline, 'Contato', onContact),
        ],
      ),
    );
  }

  Widget _aboutTile(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _menuTile(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback? onTap,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

// ──────────────────────────────────────────────
// UX-030.300 — DEBUG (apenas dev/profile)
// ──────────────────────────────────────────────
class DebugScreen extends StatelessWidget {
  const DebugScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Debug'),
        backgroundColor: Colors.red.shade900,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section(context, 'Ambiente', [
            _item('Environment', 'development'),
            _item('API Base URL', 'http://localhost:3000'),
            _item('Build', 'debug (v1.0.0)'),
          ]),
          _section(context, 'Usuário', [
            _item('ID', '---'),
            _item('JWT', 'eyJ... (oculto)'),
          ]),
          _section(context, 'Testes rápidos', [
            _btn(context, 'Testar Speech', () => context.go('/speech-test')),
            _btn(context, 'Testar Runtime', () {}),
            _btn(context, 'Testar Assessment', () {}),
            _btn(context, 'Testar Recomendação', () {}),
          ]),
          _section(context, 'Diagnóstico', [
            _btn(context, 'Ver logs', () {}),
            _btn(context, 'Ver cache', () {}),
            _btn(context, 'Ver banco local', () {}),
            _btn(context, 'Ver network', () {}),
          ]),
          _section(context, 'Feature Flags', [
            _item('Offline mode', 'true'),
            _item('Speech', 'true'),
            _item('Premium', 'true'),
            _item('Debug enabled', 'true'),
          ]),
          const SizedBox(height: 16),
          Center(
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Nunca disponível em produção',
                style: TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...children,
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _item(String label, String value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            Text(
              value,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _btn(BuildContext context, String label, VoidCallback onTap) {
    return Card(
      child: ListTile(
        title: Text(
          label,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 14),
        ),
        trailing: const Icon(Icons.arrow_forward, size: 16),
        onTap: onTap,
      ),
    );
  }
}
