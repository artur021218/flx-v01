# Profile Contract & Audit Report (Sprint B4-10)

> Auditoria do contrato REAL entre **Backend (NestJS + Prisma)**, **Banco de Dados (PostgreSQL/Supabase)** e **Flutter (Riverpod + Dio)** para o domínio **Profile**.
> Método: leitura de código + **validação dinâmica via HTTP** (registro/login reais + chamadas aos endpoints com JWT em `localhost:3000`, ambiente dev; payloads sanitizados).
> Escopo congelado respeitado: nenhum código, DTO, schema, migration ou teste foi alterado nesta sprint.

---

## 1. Backend Endpoints

Todos os endpoints de Profile vivem em `backend/src/modules/profile/` (`ProfileController`), protegidos por `JwtAuthGuard`. Identidade vive em `backend/src/modules/identity/` (`AuthController`, `UsersController`).

| Método | Endpoint | Controller / Service | Status (Ativo / Incompleto / Ausente) |
|---|---|---|---|
| GET | `/profile/me` | `ProfileController.getMe` → `ProfileService.getMe` | **Ativo** — validado via HTTP (200, payload real) |
| PUT | `/profile/me` | `ProfileController.update` → `ProfileService.update` | **Ativo** — validado via HTTP; DTO aceita apenas `firstName`, `lastName`, `avatarUrl`, `language`, `timeZone` |
| GET | `/profile/onboarding` | `ProfileController.getOnboardingStatus` → `OnboardingService.getStatus` | **Ativo** — validado via HTTP |
| POST | `/profile/onboarding/start` | `ProfileController.startOnboarding` → `OnboardingService.start` | **Ativo** — validado via HTTP; retorna `400 Bad Request` quando `onboardingCompleted=true` (guard correto) |
| PATCH | `/profile/onboarding` | `ProfileController.updateOnboarding` → `OnboardingService.complete` | **Ativo** — validado via HTTP (`completed:true`, `nextStep:'home'`) |
| GET | `/profile/learning` | `ProfileController.getLearningProfile` → `ProfileService.getLearningProfile` | **Ativo** — validado via HTTP; retorna corpo `null` quando não há linha em `fl_learning_profile` |
| PUT | `/profile/learning` | `ProfileController.updateLearningProfile` → `ProfileService.updateLearningProfile` | **Ativo** — validado via HTTP (upsert) |
| GET | `/profile/preferences` | `ProfileController.getPreferences` → `ProfileService.getPreferences` | **Ativo** — validado via HTTP; retorna corpo `null` quando não há linha em `fl_preferences` |
| PUT | `/profile/preferences` | `ProfileController.updatePreferences` → `ProfileService.updatePreferences` | **Ativo** — validado via HTTP (upsert) |
| GET | `/users/me` | `UsersController.me` (módulo `identity`) → `UserResponse` | **Ativo** — validado via HTTP; escopo **identidade** (User/Auth), não perfil |
| POST | `/auth/register|/auth/login|/auth/refresh|/auth/logout` | `AuthController` → `AuthService` | **Ativo** — `register` cria `User` + `Profile` + `LearningState` em transação e vincula curso default |
| POST | `/auth/forgot-password` | `AuthController` → stub `{ success: true }` | **Incompleto** (pré-existente, fora do domínio Profile) |

**Separação de responsabilidade User/Auth × Profile:**
- `fl_user` (identity): credenciais e segurança — `email`, `passwordHash`, `isActive`, `isEmailVerified`. Responsável por **identidade**.
- `fl_profile` (perfil do estudante): dados pedagógicos e de apresentação — idiomas, objetivo, nível, interesses, avatar, onboarding.
- **Ponto de atenção:** `firstName`/`lastName` gravados em **ambas** as tabelas no `register` (`auth.service.ts` linhas 83-97) — redundância de dados (ver Gaps → D4).

## 2. Database Schema (Prisma)

Fonte: `backend/prisma/schema.prisma`. Nenhuma alteração executada (FROZEN).

### Model `Profile` (linhas 144-192)
- **Tabela:** `fl_profile`

| Campo | Tipo (Prisma/SQL) | Nullable | Descrição |
|---|---|---|---|
| `userId` | `String @id` → `user_id` (PK, FK → `fl_user.id`, onDelete: Cascade) | Required | Identificador = PK do usuário |
| `firstName` | `String?` → `first_name` | Optional | Primeiro nome (espelho de `fl_user`) |
| `lastName` | `String?` → `last_name` | Optional | Último nome (espelho de `fl_user`) |
| `avatarUrl` | `String?` → `avatar_url` | Optional | Identificador do preset de avatar (`avatar_f1.png` — asset local) |
| `avatarBackgroundColor` | `String?` → `avatar_background_color` | Optional | Cor de fundo do avatar em `#AARRGGBB` |
| `language` | `String @default("pt-PT")` | Required | Idioma da interface |
| `nativeLanguage` | `String?` → `native_language` | Optional | Idioma nativo |
| `targetLanguage` | `String?` → `target_language` | Optional | Idioma-alvo de aprendizado |
| `goal` | `String?` | Optional | Objetivo (`travel`/`conversation`/`business`/`exam`/`culture` no DTO) |
| `dailyMinutes` | `Int?` → `daily_minutes` | Optional | Meta diária em minutos (5-180 no DTO) |
| `proficiencyLevel` | `String?` → `proficiency_level` | Optional | Nível de proficiência |
| `interests` | `Json?` (`@db.JsonB`) | Optional | Array de interesses (máx. 3 no DTO) |
| `country` | `String?` | Optional | País do estudante |
| `timeZone` | `String?` → `time_zone` | Optional | Fuso horário |
| `onboardingCompleted` | `Boolean @default(false)` → `onboarding_completed` | Required | Flag de conclusão do onboarding |
| `currentCourseId` | `String?` → `current_course_id` | Optional | FK → `fl_course.id` (onDelete: SetNull) |
| `createdAt` | `DateTime @default(now())` → `created_at` | Required | — |
| `updatedAt` | `DateTime @updatedAt` → `updated_at` | Required | — |

Relacionamentos: `user` (1:1 → `fl_user`), `currentCourse` (→ `fl_course`), `learningProfile` (1:1), `preferences` (1:1). Índices: `onboardingCompleted`, `language`.

### model `LearningProfile` (linhas 208-224)
- **Tabela:** `fl_learning_profile`
- `userId` (PK/FK), `learningStyle?`, `interactionStyle?`, `difficultyPreference?` (`@default "balanced"`), `feedbackStyle?`, `updatedAt`.

### model `Preferences` (linhas 226-244)
- **Tabela:** `fl_preferences`
- `userId` (PK/FK), `notificationsEnabled` (`@default(true)`), `theme` (`@default "system"`), `voiceSpeed` (`Float @default 1.0`), `microphoneEnabled` (`@default(true)`), `speakerEnabled` (`@default(true)`), `updatedAt`.

### model `User` (identidade; linhas 11-29)
- **Tabela:** `fl_user`
- `id` (uuid PK), `email` (unique), `passwordHash`, `firstName?`, `lastName?`, `birthday?` (`DATE`, 5–99 anos), `gender?` (`male|female|other`), `isActive`, `isEmailVerified`, `createdAt`, `updatedAt`. `birthday`/`gender` nuláveis no banco (legados sem backfill) e obrigatórios no `POST /auth/register` (RegisterDto).

**Ausente em todas as camadas:** campo **`bio`** → **`NOT_AVAILABLE`** (decisão pendente, ver Gaps → D2).

## 3. Real HTTP Payload (Sanitizado)

Validação dinâmica em `localhost:3000` (backend dev + PostgreSQL real). Usuário descartável `audit.b410.<ts>@flylang.test` criado e descartado; UUIDs/emails/tokens omitidos ou substituídos.

### `GET /profile/me` — aluno novo (pré-onboarding)
```json
{
  "userId": "<uuid>",
  "firstName": "Audit",
  "lastName": "B410",
  "language": "pt-PT",
  "interests": [],
  "onboardingCompleted": false,
  "currentCourseId": "<uuid>",
  "timeZone": null,
  "createdAt": "2026-08-15T12:29:59.216Z",
  "updatedAt": "2026-08-15T12:29:59.216Z"
}
```
> Quando `null`, campos opcionais (`avatarUrl`, `nativeLanguage`, `goal`, `dailyMinutes`, etc.) são **omitidos** do JSON (mapping `?? undefined` em `ProfileResponse`), não serializados como `null`.

### `GET /profile/me` — após `PATCH /profile/onboarding` (contrato cheio)
```json
{
  "userId": "<uuid>",
  "firstName": "AuditUpdated",
  "lastName": "B410",
  "avatarUrl": "avatar_f1.png",
  "avatarBackgroundColor": "#FFFF9800",
  "language": "pt-PT",
  "nativeLanguage": "pt-PT",
  "targetLanguage": "en-US",
  "goal": "conversation",
  "dailyMinutes": 15,
  "proficiencyLevel": "Iniciante",
  "interests": ["Viagens", "Tecnologia"],
  "onboardingCompleted": true,
  "currentCourseId": "<uuid>",
  "timeZone": "Europe/Lisbon",
  "createdAt": "2026-08-15T12:29:59.216Z",
  "updatedAt": "2026-08-15T12:30:01.840Z"
}
```

### `GET /profile/onboarding` (pré-onboarding)
```json
{
  "onboardingCompleted": false,
  "nativeLanguage": null,
  "targetLanguage": null,
  "goal": null,
  "dailyMinutes": null,
  "proficiencyLevel": null,
  "interests": [],
  "avatarUrl": null,
  "avatarBackgroundColor": null,
  "timezone": null,
  "country": null
}
```
> **Inconsistência REAL de contrato:** esta resposta usa chave **`timezone`** (minúscula) enquanto `/profile/me` usa **`timeZone`** (maiúscula). `OnboardingProfile.fromJson` no mobile já lida ambos (`json['timezone'] ?? json['timeZone']`).

### `PATCH /profile/onboarding` (conclusão) → resposta
```json
{ "studentId": "<uuid>", "completed": true, "nextStep": "home" }
```

### `GET /profile/learning` e `GET /profile/preferences` (sem linha persistida)
```json
null
```
> **200 OK com corpo `null`** quando a linha ainda não existe (`findUnique` retorna `null` no repository). `.fromJson`/modelo tipado precisa tratar esse caso. Após `PUT` (upsert), payloads reais:

`PUT /profile/preferences` →
```json
{
  "userId": "<uuid>",
  "notificationsEnabled": true,
  "theme": "dark",
  "voiceSpeed": 1.25,
  "microphoneEnabled": true,
  "speakerEnabled": true,
  "updatedAt": "2026-08-15T12:30:01.316Z"
}
```

`PUT /profile/learning` →
```json
{
  "userId": "<uuid>",
  "learningStyle": "visual",
  "interactionStyle": "active",
  "difficultyPreference": "balanced",
  "feedbackStyle": "encouraging",
  "updatedAt": "2026-08-15T12:30:01.546Z"
}
```

### `GET /users/me` (identidade — escopo separado)
```json
{
  "id": "<uuid>",
  "email": "audit.***@***.test",
  "firstName": "Audit",
  "lastName": "B410",
  "isActive": true,
  "isEmailVerified": false,
  "createdAt": "2026-08-15T12:29:59.117Z"
}
```

### Nota de validação
`POST /profile/onboarding/start` após onboarding concluído retornou **400 Bad Request** — comportamento esperado do guard (`OnboardingService.start`), confirmado em código.

## 4. UI Field Traceability Matrix

Fontes: `mobile/lib/features/profile/`, `mobile/lib/features/home/presentation/`, `mobile/lib/features/onboarding/`, `mobile/lib/features/learning_profile/`, `mobile/lib/features/startup/`, `mobile/lib/features/auth/`.

| UI Field | Mobile Provider/Model | Endpoint | Backend Service/Model | Classificação (REAL/MOCK/DERIVED/NOT_AVAILABLE) |
|---|---|---|---|---|
| Saudação Home `Good morning, {firstName}` (`ux_020_030_jornada_2_tela_1.dart:89` → `_GreetingHeader`) | `profileProvider` (FutureProvider) → `Profile.firstName` | `GET /profile/me` | `ProfileService.getMe` → `ProfileResponse` → `fl_profile.first_name` | **REAL** |
| Fallback "estudante" na saudação (`ux_020_030...:221-223`) | fallback local `_GreetingHeader` | — | — | **DERIVED** (placeholder de apresentação, não persistido) |
| Streak "🔥 N dias" (Home) | `progressProvider` → `progress.streak` | `GET /progress` | domínio Progress | **REAL** (fonte dona = Progress; não é Profile) |
| Minutos de hoje / meta diária (Home) | `progressProvider` + `goalsProvider` | `GET /progress`, `GET /goals/current` | domínios Progress/Goals | **REAL** |
| Seleção de avatar (onboarding) | `onboardingProvider` → `avatar` + `avatarBackgroundColor` | `GET`/`PATCH /profile/onboarding` | `OnboardingService` → `Profile` | **REAL** |
| Catálogo fixo de avatares `avatar_f1..m2.png` + cores (`avatar_selection_step.dart:20-33`) | mapa estático → assets locais | — | presets aceitos como `avatarUrl` (sem upload) | **DERIVED** (presets de produto + assets reais) |
| Nome/e-mail em registro/login | `authProvider` → `UserModel` | `/auth/register`, `/auth/login`, `/users/me` | `AuthService`/`UserResponse` → `fl_user` | **REAL** (identidade) |
| Perfil de Aprendizagem (estilo/interação) | `learningProfileProvider` (chamada crua via `ApiClient`, sem model/repo tipado) | `PUT /profile/learning` | `ProfileService.updateLearningProfile` → `LearningProfile` | **REAL** (back 200) / **Incompleto** no mobile (sem DTO/repo/model) |
| Preferências (tema/notificações/voz/mic) | `startupProvider` faz `GET /profile/preferences` e **descarta o payload**; sem UI de Settings nem provider/modelo | `GET`/`PUT /profile/preferences` | `ProfileService.(get\|update)Preferences` → `Preferences` | **REAL** no backend / **NOT_AVAILABLE** na UI |
| Item "Profile" da barra inferior (Home + telas mock) | `_NavItem(label:'Profile', ...)` com handler nulo | — | — | **NOT_AVAILABLE** (rota `/profile` não existe; handler inerte) |
| Avatar do usuário exibido no Home/Header | `UxAvatar` → ícone genérico (`ux_jornada_2_mockup_widgets.dart:73`) | — | sem vínculo com `fl_profile.avatar_url` | **MOCK** (substituir por `Profile.avatarUrl` no B4-20) |
| Edição de nome/avatar/bio | inexistente (sem screen, rota ou `repository.updateProfile`) | `PUT /profile/me` existe e funciona | `ProfileService.update` (aceita só firstName, lastName, avatarUrl, language, timeZone) | **NOT_AVAILABLE** (UI ausente; backend parcial) |
| Bio do estudante | inexistente | — | — | **NOT_AVAILABLE** (ausente em todas as camadas) |
| `HomePage` e `WelcomeHeader` (código morto) | `home_page.dart` + `widgets/welcome_header.dart` (não roteados; usam `profileProvider`) | `GET /profile/me` | `ProfileService` | **DERIVED** (duplicação/legado — decidir remoção ou wiring no B4-20) |

## 5. Mocks Mapeados na UI

Valores estáticos/inertes ligados ao domínio **Profile** que devem ser removidos ou re-vinculados aos providers reais no **B4-20**:

| Arquivo | Linha(s) | Conteúdo | Motivo |
|---|---|---|---|
| `mobile/lib/features/home/presentation/ux_jornada_2_mockup_widgets.dart` | 43 | `_NavItem('Profile', ..., () {})` — handler vazio | Item "Profile" sem destino; identificar rota real `/profile` |
| `mobile/lib/features/home/presentation/ux_020_030_jornada_2_tela_1.dart` | 1010 | `_NavItem(label: 'Profile', ...)` sem ação | Idem (inerte) |
| `mobile/lib/features/home/presentation/ux_020_030_jornada_2_tela_2.dart` | 253 | `_JourneyNavItem(... label: 'Profile')` | Idem |
| `mobile/lib/features/home/presentation/ux_020_030_jornada_2_tela_3.dart` | 568 | Idem | Idem |
| `mobile/lib/features/home/presentation/ux_jornada_2_mockup_widgets.dart` | 73-88 | `UxAvatar` — avatar decorativo por ícone, sem vínculo com `fl_profile.avatar_url` | Placeholder visual; substituir por `Profile.avatarUrl`/preset real |
| `mobile/lib/features/home/presentation/home_page.dart` + `widgets/welcome_header.dart` | arquivo inteiro | `HomePage` e `WelcomeHeader` — vinculam-se a `profileProvider`, porém **não roteados** (rota `/home` usa `Ux020030Jornada2Tela1`) | Não é mock em si; duplicação/legado a decidir (remover ou rotear) |

> Os valores estáticos da onboarding (`'avatar_f1.png'`, `Colors.blue`, paleta de cores, mapa `avatar_f1..m2.png → Icons`) são **presets de produto com assets reais** (`mobile/assets/images/avatars/*.png`) — **NÃO são mock** e devem ser mantidos.

## 6. Gaps & Decisões Arquiteturais (Profile vs. Settings)

### Fronteira Profile × Settings (diagnóstico)
- **Dados de perfil** (nome, avatar, idiomas, nível, interesses, objetivo, onboarding) → `Profile` (`fl_profile`) + endpoints `/profile/*`. REAL e funcional no backend.
- **Dados de configurações** (tema, notificações, `voiceSpeed`, `microphoneEnabled`, `speakerEnabled`) → modelados em `fl_preferences` e expostos **dentro do `ProfileController`** (`/profile/preferences`). Conceitualmente é domínio **Settings**, mas **não existe** feature/screen `settings` no mobile nem módulo backend separado.
- **Audio setup da onboarding** (`audio_setup_step.dart`) testa microfone local e **não persiste** `microphoneEnabled`/`speakerEnabled` — preferência de áudio fica sem fonte.

### Gaps e decisões pendentes
- **D1 — Tela de edição de perfil ausente:** sem `ProfileScreen`/rota `/profile`; `ProfileRepository` sem `updateProfile()`. Backend `PUT /profile/me` aceita só um subconjunto. → **DECISION REQUIRED**: criar screen + repo + provider de edição (nome, avatar, línguas); avaliar extensão de `UpdateProfileDto` (`avatarBackgroundColor`, `nativeLanguage`, `targetLanguage`).
- **D2 — Campo `bio` inexistente:** ausente em `fl_profile`, DTOs e mobile → **NOT_AVAILABLE**. → **DECISION REQUIRED**: definir contrato completo (coluna + DTO validado + atualização coordenada mobile) antes de qualquer UI de bio.
- **D3 — Settings não existe:** sem feature/screen/biblioteca; `startupProvider` chama `GET /profile/preferences` e **descarta resposta**; onboarding não persiste áudio. → **DECISION REQUIRED**: criar feature Settings com model `Preferences` + provider + repository, ou consumir/preencher de fato as preferências; remover ou corrigir o GET solto no startup.
- **D4 — Duplicação `firstName`/`lastName`:** gravados em `fl_user` **e** `fl_profile` no `register`. Qual é a canônica (identidade vs perfil)? → **DECISION REQUIRED**.

- **D5 — Respostas `null` (200) em `GET /profile/learning` e `GET /profile/preferences`:** sem linha, retorno é corpo `null`; mobile sem model/repo dedicado, e `LearningProfile` apenas faz PUT cru via `ApiClient`. → **DECISION REQUIRED**: criar models tipados (`LearningProfileModel`, `Preferences`) + repository e tratar estados `loading/success/error/empty`.
- **D6 — Inconsistência de chave `timezone` vs `timeZone`:** `GET /profile/onboarding` (minúscula) vs `/profile/me` (`timeZone`). → **DECISION REQUIRED**: padronizar contrato upstream ou manter compat dinâmico (atual: `OnboardingProfile.fromJson` lê ambos).
- **D7 — Avatar apenas por presets:** `avatarUrl` é string de asset local (`avatar_f*.png`); não há upload. → **DECISION REQUIRED**: manter presets fechados ou evoluir para Storage (Supabase) em B4-30+.
- **D8 — Código morto no Home:** `HomePage` e `WelcomeHeader` não roteados (rota `/home` usa `Ux020030Jornada2Tela1`). Sem autorização não removo nada (FROZEN); registrar como cleanup pendente para B4-20.

### Regras mantidas (data ownership / erro)
- Streak, minutos e competências vêm **sempre** de `progressProvider`/`goalsProvider` — nunca cachear cópia no provider de Profile.
- Mocks proibidos em produção: falta de dado deve manter estado `error` ou placeholder neutro (`-`, `estudante`), como já feito em `_GreetingHeader`.
- FROZEN preservado: nenhum código, DTO, schema, migration ou teste foi alterado nesta auditoria.

---

## Anexo: fontes verificadas

- `backend/src/modules/profile/` — `profile.controller.ts`, `profile.service.ts`, `onboarding.service.ts`, `profile.repository.ts`, `responses/profile.response.ts`, DTOs (`update-profile`, `onboarding`, `preferences`, `learning-profile`).
- `backend/src/modules/identity/` — `controllers/auth.controller.ts`, `controllers/users.controller.ts`, `services/auth.service.ts` (register cria User+Profile+LearningState), `responses/user.response.ts`.
- `backend/prisma/schema.prisma` — models `Profile`/`User`/`LearningProfile`/`Preferences`.
- `mobile/lib/features/profile/` — `models/profile.dart`, `models/onboarding_profile.dart`, `repositories/profile_repository.dart`, `providers/profile_provider.dart`.
- `mobile/lib/features/home/presentation/` — `ux_020_030_jornada_2_tela_1.dart` (Home funcional), `ux_jornada_2_mockup_widgets.dart`, `home_page.dart`, `widgets/welcome_header.dart`.
- `mobile/lib/features/onboarding/` — `onboarding_provider.dart`, `onboarding_screen.dart`, `steps/avatar_selection_step.dart`, `steps/audio_setup_step.dart`, `steps/summary_step.dart`.
- `mobile/lib/features/learning_profile/` — `learning_profile_screen.dart`, `learning_profile_provider.dart`.
- `mobile/lib/features/startup/startup_provider.dart` — leitura de `/profile/onboarding` (decide fluxo de navegação) + `GET /profile/preferences` (payload descartado).
- **Evidência dinâmica:** validação HTTP real desta sprint (usuário descartável criado/descartado; payloads sanitizados incluídos na Seção 3).