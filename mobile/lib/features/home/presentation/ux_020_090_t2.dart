import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';


const _purple = Color(0xFF5427F5);
const _ink = Color(0xFF1A1745);
const _muted = Color(0xFF5D5A7A);
const _border = Color(0xFFE8E6F0);

class UX020090Screen2 extends StatelessWidget {
  const UX020090Screen2({super.key});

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
                      'Resumo da Jornada 2',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Center(
                      child: _Ring(
                        value: .85,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '85%',
                              style: TextStyle(
                                color: _ink,
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Desempenho geral',
                              style: TextStyle(color: _muted, fontSize: 11),
                            ),
                            Text(
                              'Excelente! 🎉',
                              style: TextStyle(color: _muted, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'Desempenho por habilidade',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _panel(
                      const Column(
                        children: [
                          _Skill('Fluência', '90/100', .90, Color(0xFF14A96A)),
                          SizedBox(height: 16),
                          _Skill(
                            'Vocabulário',
                            '82/100',
                            .82,
                            Color(0xFF14A96A),
                          ),
                          SizedBox(height: 16),
                          _Skill('Gramática', '78/100', .78, Color(0xFFFF9418)),
                          SizedBox(height: 16),
                          _Skill('Pronúncia', '88/100', .88, Color(0xFF14A96A)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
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
        onPressed: () => context.go('/ux-020-090/1'),
        icon: const Icon(Icons.arrow_back_rounded),
        color: _ink,
        tooltip: 'Voltar',
      ),
      const Expanded(
        child: Text(
          'Seu desempenho',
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
    label: '[ MOCKUP ] Ver detalhes completos',
    child: SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: () => context.go('/ux-020-090/3'),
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
                '[ MOCKUP ] Ver detalhes completos',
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

  static Widget _panel(Widget child) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: _border),
      borderRadius: BorderRadius.circular(12),
    ),
    child: child,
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

class _Ring extends StatelessWidget {
  const _Ring({required this.value, required this.child});
  final double value;
  final Widget child;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 170,
    height: 170,
    child: Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 158,
          height: 158,
          child: CircularProgressIndicator(
            value: value,
            strokeWidth: 12,
            strokeCap: StrokeCap.round,
            color: _purple,
            backgroundColor: const Color(0xFFE8E4F7),
          ),
        ),
        child,
      ],
    ),
  );
}

class _Skill extends StatelessWidget {
  const _Skill(this.label, this.score, this.value, this.color);
  final String label;
  final String score;
  final double value;
  final Color color;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: _ink,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            score,
            style: const TextStyle(
              color: _ink,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(
          value: value,
          minHeight: 7,
          color: color,
          backgroundColor: const Color(0xFFE3F0EE),
        ),
      ),
    ],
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
