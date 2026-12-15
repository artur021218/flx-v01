import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';


const _purple = Color(0xFF5427F5);
const _ink = Color(0xFF1A1745);
const _muted = Color(0xFF5D5A7A);
const _border = Color(0xFFE8E6F0);

class UX020090Screen3 extends StatelessWidget {
  const UX020090Screen3({super.key});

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
                      'Seus badges conquistados',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _Badge(
                      Icons.explore_rounded,
                      Color(0xFF9E24D4),
                      'Explorador',
                      'Completou 5 tópicos',
                    ),
                    const SizedBox(height: 12),
                    const _Badge(
                      Icons.local_fire_department_rounded,
                      Color(0xFFFF9800),
                      'Foco diário',
                      'Praticou todos os dias',
                    ),
                    const SizedBox(height: 12),
                    const _Badge(
                      Icons.menu_book_rounded,
                      Color(0xFF00A66A),
                      'Vocabulário em alta',
                      'Aprendeu muitas\npalavras novas',
                    ),
                    const SizedBox(height: 12),
                    const _Badge(
                      Icons.forum_rounded,
                      Color(0xFF2879E8),
                      'Feedback ativo',
                      'Utilizou feedback e evoluiu',
                    ),
                    const SizedBox(height: 24),
                    _panel(
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Recompensas',
                            style: TextStyle(
                              color: _ink,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 18),
                          Row(
                            children: [
                              Icon(
                                Icons.local_fire_department_rounded,
                                color: Color(0xFFFF9800),
                              ),
                              SizedBox(width: 8),
                              Text(
                                '+180 XP',
                                style: TextStyle(
                                  color: _ink,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Spacer(),
                              Icon(
                                Icons.workspace_premium_rounded,
                                color: _purple,
                              ),
                              SizedBox(width: 8),
                              Text(
                                '3 badges',
                                style: TextStyle(
                                  color: _ink,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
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
        onPressed: () => context.go('/ux-020-090/2'),
        icon: const Icon(Icons.arrow_back_rounded),
        color: _ink,
        tooltip: 'Voltar',
      ),
      const Expanded(
        child: Text(
          'Conquistas desta jornada',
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
    label: '[ MOCKUP ] Compartilhar conquista',
    child: SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: () => context.go('/ux-020-090/4'),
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
                '[ MOCKUP ] Compartilhar conquista',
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

class _Badge extends StatelessWidget {
  const _Badge(this.icon, this.color, this.title, this.description);
  final IconData icon;
  final Color color;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: _border),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: color.withValues(alpha: .13),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 31),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(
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
