# Settings Contract & Audit Report (Sprint B4-30)

> Auditoria do contrato REAL do domínio **Settings** (Backend `GET/PUT /profile/preferences`, Prisma `fl_preferences`, Flutter `startupProvider`).
> Escopo congelado respeitado: **nenhum código, DTO, schema, migration ou teste foi alterado nesta sprint** — apenas documentação (`docs/settings-contract.md`).
> Validação dinâmica real executada com usuário descartável (`audit.b430.<ts>@flylang.test`) contra backend dev (`localhost:3000`, PostgreSQL real). Payloads sanitizados.

---

## 1. Endpoint Matrix

| Método | Endpoint | Controller | Service | Requisição (DTO) | Resposta | Status |
|---|---|---|---|---|---|---|
| GET | `/profile/preferences` | `ProfileController.getPreferences` | `ProfileService.getPreferences` | sem corpo (auth via `JwtAuthGuard`) | `Preferences` (Prisma) ou **200 com corpo vazio** | **Ativo** |
| PUT | `/profile/preferences` | `ProfileController.updatePreferences` | `ProfileService.updatePreferences` | `UpdatePreferencesDto` | `Preferences` (upsert) | **Ativo** |

**Regras gerais (chave de contrato):**
- **Auth obrigatória:** `JwtAuthGuard` — sem token ou token inválido ⇒ **401** (validado via HTTP).
- **Perfil obrigatório:** `ProfileService` valida `findByUserId` antes de `get/upsert`; usuário sem `Profile` ⇒ **404** `"Profile not found"`.
- **Validação estrita global:** `ValidationPipe` (`whitelist: true, forbidNonWhitelisted: true, transform: true`) — campo desconhecido no `PUT` ⇒ **400**.
- **Upsert Prisma:** `prisma.preferences.upsert({ where: { userId }, create: { userId, ...data }, update: data })`.

### Prisma (`backend/prisma/schema.prisma`, model `Preferences`, linhas 226-244)
- **Tabela:** `fl_preferences`
- Campos: `userId` (PK/FK → `fl_profile.userId`, Cascade), `notificationsEnabled` `Boolean @default(true)`, `theme` `String @default("system")`, `voiceSpeed` `Float @default(1.0)`, `microphoneEnabled` `Boolean @default(true)`, `speakerEnabled` `Boolean @default(true)`, `updatedAt` `DateTime @updatedAt`.

### DTO (`backend/src/modules/profile/dto/preferences.dto.ts`)
`UpdatePreferencesDto` — **todos os campos `@IsOptional()`**:
- `notificationsEnabled?: boolean` (`@IsBoolean`)
- `theme?: 'light' | 'dark' | 'system'` (`@IsString` + `@IsIn(['light','dark','system'])`)
- `voiceSpeed?: number` (`@IsNumber`, `@Min(0.5)`, `@Max(3.0)`)
- `microphoneEnabled?: boolean` (`@IsBoolean`)
- `speakerEnabled?: boolean` (`@IsBoolean`)

> **Repositório** (`ProfileRepository.upsertPreferences`/`getPreferences`) → `fl_preferences`; sem DTO de resposta próprio — a resposta é o raw Prisma `Preferences`.

## 2. Real Payloads (Sanitizados)

### 2.1 `GET /profile/preferences` sem registro prévio

Usuário autenticado recém-criado, antes de qualquer `PUT`:

```text
HTTP/1.1 200 OK
Content-Type: application/json
Content-Length: 0
```

**Corpo real:** vazio (`0 bytes`). Não é JSON `null`, não é `{}`, não é `[]`.

> Em abstrações que exibem `response.data`, corpo vazio pode parecer `null`/valor vazio conforme adapter; contrato HTTP observado com `curl` foi **200 + zero bytes**. Causa: `findUnique` retorna `null` e Nest serializa retorno `undefined`/vazio nessa rota. Não há fallback/default artificial implementado.

### 2.2 `PUT /profile/preferences` completo (upsert de registro)

**Request JSON real:**
```json
{
  "notificationsEnabled": false,
  "theme": "dark",
  "voiceSpeed": 1.25,
  "microphoneEnabled": false,
  "speakerEnabled": true
}
```

**Response JSON real (`200 OK`):**
```json
{
  "userId": "<uuid>",
  "notificationsEnabled": false,
  "theme": "dark",
  "voiceSpeed": 1.25,
  "microphoneEnabled": false,
  "speakerEnabled": true,
  "updatedAt": "2026-08-15T14:11:55.315Z"
}
```

### 2.3 `PUT /profile/preferences` parcial (upsert/update)

**Request:**
```json
{
  "theme": "light"
}
```

**Response real (`200 OK`):**
```json
{
  "userId": "<uuid>",
  "notificationsEnabled": false,
  "theme": "light",
  "voiceSpeed": 1.25,
  "microphoneEnabled": false,
  "speakerEnabled": true,
  "updatedAt": "2026-08-15T14:11:55.507Z"
}
```

O `PUT` parcial atualiza apenas propriedades enviadas. No primeiro `PUT`, propriedades ausentes recebem defaults Prisma; em registro existente, permanecem valores anteriores.

### 2.4 `GET /profile/preferences` após upsert

```json
{
  "userId": "<uuid>",
  "notificationsEnabled": false,
  "theme": "light",
  "voiceSpeed": 1.25,
  "microphoneEnabled": false,
  "speakerEnabled": true,
  "updatedAt": "2026-08-15T14:11:55.507Z"
}
```

### 2.5 Respostas de validação observadas

| Caso | Status observado | Comportamento |
|---|---:|---|
| Sem `Authorization` | **401** | `JwtAuthGuard` bloqueia |
| Campo desconhecido (`fontScale`) | **400** | `forbidNonWhitelisted` rejeita |
| `theme: "blue"` | **400** | `@IsIn` rejeita |
| `voiceSpeed: 9` | **400** | `@Max(3.0)` rejeita |

## 3. Comportamento de Ausência de Dados (Null Handling)

1. `ProfileService.getPreferences(userId)` confirma que `fl_profile` existe.
2. `ProfileRepository.getPreferences(userId)` executa `prisma.preferences.findUnique({ where: { userId } })`.
3. Sem linha em `fl_preferences`, Prisma retorna `null` internamente.
4. Validação HTTP real observou `GET /profile/preferences` como **200 OK com corpo vazio, 0 bytes**.
5. Não existe `PreferencesResponse`, fallback, mock ou defaults aplicados pelo serviço.
6. Defaults (`true`, `"system"`, `1.0`, `true`, `true`) são aplicados pelo Prisma **somente no create do upsert**, não são resposta de `GET` sem registro.
7. `startupProvider` ignora o body: marca `loadingPreferences`, chama `_api.get('/profile/preferences')`, captura qualquer erro e segue para `completed`. Não há armazenamento, model ou estado de Settings.

**Implicação para B4-40:** binding não pode interpretar ausência como preferências carregadas nem fabricar valores. Deve diferenciar `empty` (resposta sem registro), `data`, `loading` e `error`, conforme decisão arquitetural.

---

## 4. Matriz de Contrato Obrigatória

| Campo | GET | PUT | Tipo | Nullable | Prisma Source | Flutter Consumer | Classificação (REAL/DERIVED/MOCK/NOT_AVAILABLE) |
|---|---|---|---|---|---|---|---|
| `userId` | Retornado após registro | **Não aceito** no DTO (derivado de JWT) | `String` / UUID | Required | `Preferences.userId` → `fl_preferences.user_id` PK/FK | Nenhum consumer; `startupProvider` descarta body | **REAL** no backend / **NOT_AVAILABLE** no Flutter |
| `notificationsEnabled` | Retornado se registro existe | Aceito, opcional | `Boolean` | Required no Prisma (`@default(true)` no create) | `Preferences.notificationsEnabled` → `notifications_enabled` | Nenhum; body GET descartado | **REAL** no backend / **NOT_AVAILABLE** no Flutter |
| `theme` | Retornado se registro existe | Aceito, opcional; `light|dark|system` | `String` | Required no Prisma (`@default("system")` no create) | `Preferences.theme` → `theme` | Nenhum; body GET descartado | **REAL** no backend / **NOT_AVAILABLE** no Flutter |
| `voiceSpeed` | Retornado se registro existe | Aceito, opcional; range `0.5..3.0` | `Float` | Required no Prisma (`@default(1.0)` no create) | `Preferences.voiceSpeed` → `voice_speed` | Nenhum; body GET descartado | **REAL** no backend / **NOT_AVAILABLE** no Flutter |
| `microphoneEnabled` | Retornado se registro existe | Aceito, opcional | `Boolean` | Required no Prisma (`@default(true)` no create) | `Preferences.microphoneEnabled` → `microphone_enabled` | `audio_setup_step.dart` usa microfone local, mas não lê/persiste este campo | **REAL** no backend / **DERIVED** no UI local (não é binding Settings) |
| `speakerEnabled` | Retornado se registro existe | Aceito, opcional | `Boolean` | Required no Prisma (`@default(true)` no create) | `Preferences.speakerEnabled` → `speaker_enabled` | Nenhum consumer Flutter identificado | **REAL** no backend / **NOT_AVAILABLE** no Flutter |
| `updatedAt` | Retornado se registro existe | Não aceito diretamente; Prisma atualiza | `DateTime` ISO-8601 | Required | `Preferences.updatedAt` → `updated_at` | Nenhum; body GET descartado | **REAL** no backend / **NOT_AVAILABLE** no Flutter |

**Contagem:** 7 campos de resposta (incluindo `userId`/`updatedAt`); 5 campos editáveis pelo `UpdatePreferencesDto`; 2 campos read-only/gerenciados (`userId`, `updatedAt`); nenhum campo nullable no Prisma; 5 campos sem consumer Flutter real.

## 5. Flutter Audit

### Arquivos verificados

| Arquivo / área | Evidência |
|---|---|
| `mobile/lib/features/startup/startup_provider.dart:96-106` | `StartupNotifier.start()` entra em `StartupStatus.loadingPreferences`, executa `_api.get('/profile/preferences')`, descarta resposta e captura qualquer exceção sem alterar estado para erro |
| `mobile/lib/features/profile/` | Feature existe por causa de Profile B4-10/B4-20; não possui `Preferences` model, repository ou provider |
| `mobile/lib/features/settings/` | **Diretório não existe** — nenhuma tela, model, repository ou provider Settings |
| `mobile/lib/core/api/api_client.dart` | `ApiClient` existente é infraestrutura usada pelo startup; não há cliente paralelo |
| `mobile/lib/features/onboarding/steps/audio_setup_step.dart` | Teste local de microfone (`record`); não faz GET/PUT preferences nem persiste `microphoneEnabled`/`speakerEnabled` |
| `mobile/lib/app/` | Router não possui rota Settings; nenhum binding de `/profile/preferences` além do startup |

### Fluxo atual

```text
StartupNotifier.start()
  -> GET /profile/onboarding
  -> se onboarding concluído:
       state = loadingPreferences
       GET /profile/preferences
       descarta response.data
       catch (_) {}       // erro não muda estado
       state = completed
```

**Classificação do consumo atual:** chamada HTTP é **REAL**, mas sem binding de dados; todos os campos Settings são **NOT_AVAILABLE** no Flutter. O teste local de áudio é **DERIVED**, não substitui contrato remoto.

---

## 6. Gaps & Itens Postergados

Formato obrigatório: **GAP / IMPACT / DECISION REQUIRED**.

### GAP-01 — Sem domínio Settings no Flutter
- **GAP:** não existe `mobile/lib/features/settings/`; nenhum model tipado, repository ou provider de Preferences.
- **IMPACT:** Flutter não exibe nem altera `notificationsEnabled`, `theme`, `voiceSpeed`, `microphoneEnabled` ou `speakerEnabled`; `startupProvider` descarta payload.
- **DECISION REQUIRED:** B4-40 deve criar binding Settings usando `ApiClient`/JWT existentes, com estado explícito `loading`, `empty`, `data`, `error`, `updating`.

### GAP-02 — Ausência retorna HTTP 200 com corpo vazio
- **GAP:** `GET /profile/preferences` sem registro não retorna JSON `null`/`{}`; retorna **200 + 0 bytes**.
- **IMPACT:** adapters Flutter podem expor `null`, string vazia ou comportamento específico; parser ingênuo pode tratar como JSON inválido.
- **DECISION REQUIRED:** definir no B4-40 representação mobile de `empty` sem inventar defaults; somente `PUT`/upsert deve materializar defaults Prisma.

### GAP-03 — Startup falha silenciosamente
- **GAP:** `startupProvider` captura erro do GET Preferences e continua como `completed`.
- **IMPACT:** indisponibilidade de Settings fica invisível; usuário não sabe se dados carregaram.
- **DECISION REQUIRED:** B4-40 deve decidir se Settings é bloqueante no startup ou carregamento independente; não mascarar erro como sucesso de dados.

### GAP-04 — Defaults existem só na persistência
- **GAP:** Prisma possui defaults no create (`true`, `system`, `1.0`, `true`, `true`), mas GET sem registro não os retorna.
- **IMPACT:** UI não pode assumir defaults como dados remotos nem converter ausência em sucesso.
- **DECISION REQUIRED:** decidir se B4-40 solicita upsert explícito, apresenta estado `empty`, ou recebe defaults por contrato futuro; não alterar schema nesta sprint.

### GAP-05 — Endpoint vive no módulo Profile
- **GAP:** Settings conceitualmente separado, mas controller/service/repository ficam em `modules/profile` e rota é `/profile/preferences`.
- **IMPACT:** fronteira arquitetural Profile × Settings permanece acoplada; mover endpoint seria breaking change.
- **DECISION REQUIRED:** manter ownership atual para B4-40 ou planejar migração versionada futura; não criar endpoint alternativo nesta sprint.

### GAP-06 — DTO de resposta não existe
- **GAP:** `GET/PUT` retornam objeto Prisma diretamente; não há `PreferencesResponse` explícito.
- **IMPACT:** contrato público depende de shape Prisma e pode expor mudança de persistência ao Flutter.
- **DECISION REQUIRED:** criar DTO de resposta em sprint futura somente com aprovação de contrato; B4-30 não altera backend.

### GAP-07 — Audio setup não integra Preferences
- **GAP:** `audio_setup_step.dart` testa capability local, mas não vincula `microphoneEnabled`/`speakerEnabled` remoto.
- **IMPACT:** estado local de hardware e preferência persistida podem divergir.
- **DECISION REQUIRED:** B4-40 deve definir ownership e momento de sincronização; não alterar Speech/Audio nesta sprint (FROZEN).

### GAP-08 — Sem UI/rota Settings
- **GAP:** Router não possui rota Settings.
- **IMPACT:** mesmo com contrato backend ativo, usuário não tem superfície de leitura/edição.
- **DECISION REQUIRED:** B4-40, fora desta auditoria (sem redesign/telas novas em B4-30).

---

## 7. Escopo e Integridade

- Nenhum arquivo em `backend/src/modules/profile/`, `backend/prisma/schema.prisma`, `mobile/lib/features/profile/`, `mobile/lib/features/settings/`, `mobile/lib/features/startup/` ou `mobile/lib/app/` foi alterado nesta sprint.
- D5 (null/ausência), domínio Profile × Settings e decisões de integração ficam documentados; nenhum fallback fake criado.
- B4-10/B4-20 permanecem congelados.

