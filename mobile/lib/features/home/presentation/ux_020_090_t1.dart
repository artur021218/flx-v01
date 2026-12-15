import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';


const _purple = Color(0xFF5427F5);
const _ink = Color(0xFF1A1745);
const _muted = Color(0xFF5D5A7A);
const _border = Color(0xFFE8E6F0);

class UX020090Screen1 extends StatelessWidget {
  const UX020090Screen1({super.key});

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
                    const Center(
                      child: Text(
                        'Parabéns, Ana! 🎉',
                        style: TextStyle(
                          color: _purple,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Center(
                      child: Text(
                        'Você completou a Jornada 2\ncom muita dedicação!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _ink,
                          fontSize: 14,
                          height: 1.45,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Center(child: _Trophy()),
                    const SizedBox(height: 27),
                    const Row(
                      children: [
                        _MetricTile('Tópicos\nconcluídos', '5'),
                        SizedBox(width: 9),
                        _MetricTile('Tempo total', '1h 32min'),
                        SizedBox(width: 9),
                        _MetricTile('XP ganho', '+180 XP'),
                      ],
                    ),
                    const SizedBox(height: 22),
                    _panel(
                      const Row(
                        children: [
                          _Robot(),
                          SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Você é incrível!',
                                  style: TextStyle(
                                    color: _purple,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(height: 7),
                                Text(
                                  'Cada prática te aproxima da fluência nos seus sonhos. 🚀',
                                  style: TextStyle(
                                    color: _muted,
                                    fontSize: 14,
                                    height: 1.45,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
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
        onPressed: () => context.go('/ux-020-080-tela-5'),
        icon: const Icon(Icons.arrow_back_rounded),
        color: _ink,
        tooltip: 'Voltar',
      ),
      const Expanded(
        child: Text(
          'Jornada concluída',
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
    label: '[ MOCKUP ] Ver meu desempenho',
    child: SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: () => context.go('/ux-020-090/2'),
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
                '[ MOCKUP ] Ver meu desempenho',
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

class _MetricTile extends StatelessWidget {
  const _MetricTile(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 15),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F8FE),
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _muted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _ink,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    ),
  );
}

class _Trophy extends StatelessWidget {
  const _Trophy();

  @override
  Widget build(BuildContext context) => Container(
    width: 155,
    height: 155,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        colors: [Color(0xFF7B35FB), _purple],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: const Icon(
      Icons.workspace_premium_rounded,
      size: 105,
      color: Color(0xFFFFC928),
    ),
  );
}

class _Robot extends StatelessWidget {
  const _Robot();

  @override
  Widget build(BuildContext context) => Container(
    width: 82,
    height: 82,
    decoration: BoxDecoration(
      color: const Color(0xFFE9E3FF),
      borderRadius: BorderRadius.circular(26),
    ),
    child: const Icon(Icons.smart_toy_rounded, size: 58, color: _purple),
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
