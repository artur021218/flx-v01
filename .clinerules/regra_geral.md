# FlyLang Master Rules (.clinerules)

## 1. Skill & Modo de Operação
- **Caveman & Superpowers:** O uso das skills `caveman` e `using-superpowers` é obrigatório em todas as respostas (modo `full`).
- **Comunicação:** Idioma Português, foco em dados técnicos, código e logs. Sem prosa desnecessária.

## 2. Segurança e Execução
- **Modos Proibidos:** Nunca use `watch` mode (jest/tsc/flutter).
- **Paths:** Workspace raiz contém apenas `/backend` e `/mobile`. Nunca crie pastas novas. Comandos devem ser relativos à raiz.
- **Ignore de Leitura:** É PROIBIDO ler ou analisar arquivos dentro das pastas `ios/`, `android/`, `build/` ou `.dart_tool/` a menos que explicitamente solicitado.
- **Segurança de Credenciais:** Nunca insira chaves sensíveis, tokens ou segredos diretamente no código Dart/TypeScript. Utilize estritamente variáveis de ambiente (`.env` / `flutter_dotenv`).
- **Validação Síncrona (Obrigatória após edições):**
  - Mobile: `flutter analyze --no-fatal-infos`
  - Backend: `npx tsc --noEmit --pretty false`
  - Se falhar: registre o erro e solicite intervenção: "Por favor, execute `[COMANDO]` no seu terminal..."

## 3. Arquitetura FlyLang (Preservação do Escopo)
- **Não refatore sem pedido:** Preservar arquitetura, padrões, naming (`fl_` prefix) e estrutura de pastas existentes.
- **Data Ownership (Fontes Únicas):** Consuma apenas os providers oficiais (`progressProvider`, `goalsProvider`, `achievementsProvider`). Não replique dados.
- **Zero Mocks:** Proibido uso de dados fake, fallbacks ou nomes fictícios. Trate estados de erro/loading/vazio realistas.
- **Escopo Congelado:** Se a tarefa não pertence aos domínios (Gold Path, Assessment, Runtime, etc.), não os altere.

## 4. Stack & Padrões
- **Mobile (Flutter):** Riverpod + Dio. `ApiClient` único. Lógica estrita: UI ↔ Provider ↔ Repository.
- **Backend (NestJS + Prisma / Supabase):** Preserve Controllers/Services/Repositories.
- **Código:**
  - Imutabilidade (`freezed` / `json_serializable`).
  - TypeScript estrito (sem `any`).
  - Tratar loading/error em toda chamada assíncrona (capturando explicitamente `PostgrestException`, `AuthException` ou exceções de rede do Dio via `try-catch`).
- **UI/UX:** Respeite a hierarquia e os mockups autorizados. Se houver conflito entre código e UX, **pare e reporte**.
- **Diretrizes de UI/UX para Flutter:**
  - **Pacotes Recomendados:** `google_fonts` para tipografia moderna; `flutter_animate` para microinterações; componentes mantidos como `shadcn_ui` / `shadcn_flutter`; `skeletons` ou `shimmer` para estados de carregamento.
  - **Design System:** NUNCA defina cores hardcoded (`Colors.red`); utilize sempre `Theme.of(context).colorScheme`. Use espaçamentos consistentes baseados no padrão de 8pt (8, 16, 24, 32). Mantenha áreas de toque (padding de botões) acessíveis de no mínimo 48x48dp.

## 5. Workflow de Execução
1. **Inspect:** Identifique arquivos e padrões existentes.
2. **Plan:** Planeje minimamente sem criar dependências desnecessárias.
3. **Edit:** Execute mudanças locais. Preserve `git status` limpo.
4. **Format & Check:** `dart format` apenas nos arquivos alterados; `git diff --check`.
5. **Validate:** Execute comandos de validação síncrona.
6. **Report:** Informe apenas o que foi alterado e o resultado da validação.