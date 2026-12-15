---
sidebar_position: 1
---

# Gold Path — FlyLang MVP 0.1

Caminho crítico validado de ponta a ponta (backend real + Supabase). Toda mudança que
tocar qualquer um destes contratos exige rerodar a suíte Gold Path antes de merge.

## Fluxo

```
Login -> Home -> ActivitySession -> RuntimeAttempt -> Assessment -> Feedback -> Recommendation -> NextActivity
```

## Etapas

| # | Etapa | Método | Endpoint | Tela | Notas |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | Auth | POST | `/auth/register` → `/auth/login` | Login | JWT Bearer nos demais |
| 2 | Home / Progress | GET | `/progress`, `/activities`, `/recommendation/current` | 110 | Catálogo real; recomendação opcional |
| 3 | Activity Session | POST | `/activity-session` | 110 → 120 | Devolve `sessionId` canônico |
| 4 | Runtime Attempt | POST | `/runtime/:sessionId/attempt` | 120 | Body: `sessionId, topicId, transcript, confidence, durationMs` |
| 5 | Assessment | POST | `/assessment/:sessionId/generate` | 130 (B50) | Derivado dos attempts persistidos; idempotente |
| 6 | Summary | POST | `/activity-session/:sessionId/summary` | 140 | XP + scores reais |
| 7 | Feedback | GET | `/assessment/:sessionId` | 150 | Dados reais; sem mock estático |
| 8 | Recommendation | GET | `/recommendation/current` | 160 (B70) | Lê `fl_recommendation`; geração pós-assessment |
| 9 | Próxima atividade | POST | `/activity-session` | 160 → 110 | Nova sessão com `sessionId` novo |

## Confidence — classificação (B2-70)

| Camada | Fonte | Valor |
| :--- | :--- | :--- |
| Producer (gold path) | `speech.service.ts` (`POST /speech/transcribe`, Whisper-1) | `1.0` PROXY_FIXED — resposta default `{text}` não expõe confidence por token nem métrica fonética |
| Transport | `SpeechResponse` / `POST /runtime/:sessionId/attempt` | valor do producer |
| Persistence | `RuntimeAttempt.confidence` (`fl_runtime_attempt`) | Float |

Separação conceitual: **Transcription Confidence** (sinal transportado aqui)
≠ **Pronunciation Quality** (avaliação fonética/acústica — **DEFERRED**, engine
dedicada pós-MVP; sem storage de áudio no MVP). `0.92`/`0.85` observados em
testes e2e foram fixtures injection via attempt, não produção (produção = `1.0`).

Web Speech API (debug-only `speech_test_screen`, fora do gold path): o plugin
`speech_to_text` expõe `result.confidence` real (0..1, -1 se ausente),
mas o runtime NÃO o consome — áudio real segue para o proxy Whisper.

Classificação: **PROXY (FIXED)** — valores `1.0` hardcoded como proxy explícito,
não como nota de pronúncia real; upgrade p/ `TRANSCRIPTION_CONFIDENCE` real ou
engine fonética fica DEFERRED.

## Suíte crítica

```bash
cd backend && npm run test:gold-path
```

Cobre: `assessment.service.spec`, `recommendation.service.spec`,
`recommendation_integration.e2e-spec` (requer Supabase real + seed).

## Build reprodutível

```bash
cd backend
npm run build   # clean dist + tsc -p tsconfig.build.json
npm start:prod  # node dist/src/main.js
```