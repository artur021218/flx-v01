---
sidebar_position: 2
---

# Progress & Goals — Contrato de Dados (B2-90)

Auditoria de rastreabilidade: UI → Provider → Endpoint API → Prisma Model → classificação.
Gold Path (B1–B2-80) INTACT — nenhum código de produto alterado nesta sprint.

## Endpoints auditados (HTTP real, token JWT)

| EndPoint | HTTP | Model Prisma (fonte) | Payload (resumo) |
| :--- | :--- | :--- | :--- |
| GET `/progress` | 200 | `fl_learning_state`, `fl_profile`, `fl_activity_session`, `fl_competency_progress` | `{ xp, level, streak, dailyGoal, todayMinutes, studyMinutes, weeklyGoal, weeklyCompleted, competencies[], lastActivities[] }` |
| GET `/goals/current` | 200 | `fl_learning_state` (xp/streak), `fl_activity_session` (sessões) | `{ dailyMinutes, weeklyGoal, weeklyCompleted, monthlyGoal, monthlyCompleted }` |
| GET `/achievements` | 200 | `fl_learning_state`, `fl_activity_session` | `[ { id, title, description, icon, unlocked, progress }, ... ]` |

### Exemplos reais observados (usuário novo, sem histórico)
```
GET /progress        → {"xp":0,"level":"A1","streak":0,"dailyGoal":0,"todayMinutes":0,
                        "studyMinutes":0,"weeklyGoal":90,"weeklyCompleted":0,
                        "competencies":[],"lastActivities":[]}
GET /goals/current   → {"dailyMinutes":0,"weeklyGoal":90,"weeklyCompleted":0,
                        "monthlyGoal":360,"monthlyCompleted":0}
GET /achievements    → [{"id":"first_activity","title":"Primeira Atividade",...,"unlocked":false,"progress":0}, ...]
```

## Matriz de rastreabilidade

| UI Field / Tela | Flutter Provider | Endpoint API | Prisma Model / Fonte | Classificação |
| :--- | :--- | :--- | :--- | :--- |
| Streak atual (desafios) | HomePage/ProgressScreen → `progressProvider` | GET /progress | `fl_learning_state.streak` | REAL |
| XP total (Home/Progresso) | `ProgressState.xp` → `XpCard`/`StatsSection` | GET /progress | `fl_learning_state.xp` | REAL |
| Nível / Level | `ProgressState.level` | GET /progress (derivado de xp no controller) | `fl_learning_state.xp` | DERIVED (calculado no backend) |
| Meta diária (min) — Home `TodayGoalSection` | `ProgressState.weeklyGoal/weeklyCompleted` (usa semanal) | GET /progress | `fl_profile.daily_minutes` (campo dailyGoal) | REAL (campo `dailyGoal` existe no payload; UI hoje exibe semanal — ver nota) |
| Meta semanal | `ProgressScreen` / `GoalsScreen` | GET /progress + GET /goals/current | `fl_activity_session` (soma), `weeklyGoal: 90` fixo | DERIVED (progresso real + meta fixa 90) |
| Meta mensal | `GoalsScreen` | GET /goals/current | `monthlyGoal: 360` fixo | DERIVED (meta fixa + progresso real) |
| Tempo total hoje | `ProgressState.todayMinutes` | GET /progress | `fl_activity_session.duration_seconds` (sessões hoje) | REAL |
| Tempo total estudo | `ProgressState.studyMinutes` | GET /progress | `fl_activity_session.duration_seconds` | REAL |
| Competências | `ProgressScreen`/`CompetenciesScreen` | GET /progress (`competencies`) e GET `/progress/competencies` | `fl_competency_progress` | REAL |
| Últimas atividades | `ProgressState.lastActivities` | GET /progress | `fl_activity_session` + `fl_activity` | REAL |
| Requisitos de compromisso | `StatsSection` — "Lições Concluídas" | — | — | MOCK (`'0'` hardcoded, TODO provider) |
| Vocabulário (dashboard) | `StatsSection` — "Vocabulário" | — | — | MOCK (`'0'` hardcoded, TODO provider) |
| Streak card (Home) | `StreakCard` → `streakCard` | GET /progress | `fl_learning_state.streak` | REAL |
| Dias seguidos (Goals) | `GoalsScreen` | GET /streak (b2-90 note) | `fl_learning_state.streak` | REAL |
| Conquistas (lista) | `AchievementsScreen` | GET /achievements | `fl_learning_state` + `fl_activity_session` | REAL (regras derivadas no backend) |

Nota: `GoalsScreen` e `AchievementsScreen` hoje chamam `apiClient` diretamente no screen (sem Provider formal). Não há `GoalsProvider`/`AchievementsProvider` — apenas `progress_provider.dart`. A sprint B3-10 deve introduzir providers dedicados e remover hardcodes (`StatsSection` "Lições", "Vocabulário").

## Mocks / Hardcoded identificados (a remover em B3-10)

1. `StatsSection` (HomePage): "Lições Concluídas: '0'" e "Vocabulário: '0'" — TODO pendente.
2. `TodayGoalSection` (HomePage): usa `weeklyCompleted/weeklyGoal` como "Today's Goal" — inconsistente com campo `dailyGoal` real de `/progress`.
3. Screen `GoalsScreen`/`AchievementsScreen`: dados carregados inline via `apiClient` no body do widget; sem provider/stave persistente nem estados error/retry dedicados.

## Endpoints complementares

| Endpoint | Uso |
| :--- | :--- |
| GET `/progress/competencies` | Lista consolidada das 5 competências com score/histórico |
| GET `/streak` | `{ current, longest, lastActivity }` (GoalsController) |