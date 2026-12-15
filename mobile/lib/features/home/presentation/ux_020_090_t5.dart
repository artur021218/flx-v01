import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';


const _purple = Color(0xFF5427F5);
const _ink = Color(0xFF1A1745);
const _muted = Color(0xFF5D5A7A);
const _border = Color(0xFFE8E6F0);

class UX020090Screen5 extends StatelessWidget {
  const UX020090Screen5({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                  children: [
                    _header(context),
                    const SizedBox(height: 28),
                    const Text(
                      'Escolha seu caminho',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const _Path(
                      Icons.flight_rounded,
                      Color(0xFF2778E8),
                      'Jornada 3 – Viagens\nInternacionais',
                      'Comunicação em aeroportos,\nhotéis, compras e passeios.',
                      'Intermediário',
                    ),
                    const SizedBox(height: 16),
                    const _Path(
                      Icons.business_center_rounded,
                      _purple,
                      'Jornada 3 – Trabalho\ne Carreira',
                      'Reuniões, apresentações,\ne-mails e negociações.',
                      'Intermediário',
                    ),
                    const SizedBox(height: 16),
                    const _Path(
                      Icons.sync_rounded,
                      _purple,
                      'Revisão Inteligente',
                      'Reforce o que aprendeu\nna Jornada 2.',
                      'Personalizado',
                    ),
                    const SizedBox(height: 26),
                    _cta(context),
                  ],
                ),
              ),
            ),
          ),
          _bottomNav(),
        ],
      ),
    ),
  );

  static Widget _header(BuildContext context) => Row(
    children: [
      IconButton(
        onPressed: () => context.go('/ux-020-090/4'),
        icon: const Icon(Icons.arrow_back_rounded),
        color: _ink,
        tooltip: 'Voltar',
      ),
      const Expanded(
        child: Text(
          'Próximos passos',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _ink,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      const SizedBox(width: 48),
    ],
  );

  static Widget _cta(BuildContext context) => Semantics(
    button: true,
    label: '[ MOCKUP ] Escolher próximo desafio',
    child: SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: () => context.go('/home'),
        style: FilledButton.styleFrom(
          backgroundColor: _purple,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                '[ MOCKUP ] Escolher próximo desafio',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ),
            SizedBox(width: 12),
            Icon(Icons.arrow_forward_rounded),
          ],
        ),
      ),
    ),
  );

  static Widget _bottomNav() => Container(
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: _border)),
    ),
    child: const SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Expanded(child: _NavItem('Home', Icons.home_rounded, true)),
            Expanded(
              child: _NavItem(
                'Learning',
                Icons.workspace_premium_outlined,
                false,
              ),
            ),
            Expanded(
              child: _NavItem('Progress', Icons.bar_chart_rounded, false),
            ),
            Expanded(
              child: _NavItem('Profile', Icons.person_outline_rounded, false),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Path extends StatelessWidget {
  const _Path(this.icon, this.color, this.title, this.description, this.level);
  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final String level;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: _border),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Icon(icon, size: 36, color: color),
        ),
        const SizedBox(width: 17),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 15,
                  height: 1.35,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: const TextStyle(
                  color: _muted,
                  fontSize: 14,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F4FC),
                  border: Border.all(color: _border),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  level,
                  style: const TextStyle(
                    color: _purple,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _NavItem extends StatelessWidget {
  const _NavItem(this.label, this.icon, this.selected);
  final String label;
  final IconData icon;
  final bool selected;
  @override
  Widget build(BuildContext context) {
    final color = selected ? _purple : _ink;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 21, color: color),
        const SizedBox(height: 3),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
