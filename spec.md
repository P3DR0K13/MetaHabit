# Especificação Final do Sistema — Meta (MetaHabit)

> **Versão:** 1.0.0 (Final)  
> **Repositório:** [https://github.com/P3DR0K13/MetaHabit](https://github.com/P3DR0K13/MetaHabit)  
> **Status:** Implementado, testado, documentado e preparado para execução local e em nuvem (Vercel + Neon).

---

## 1. Objetivo

O **Meta (MetaHabit)** é um sistema de produtividade pessoal que reúne hábitos recorrentes e projetos orientados a objetivos em uma única aplicação. Seu propósito é transformar objetivos amplos em missões e tarefas concretas, ajudar o usuário a decidir o que fazer em cada dia através da tela central **"O que faço agora?"** e manter o acompanhamento do progresso por meio de experiência (XP), níveis, ranks, moedas e recompensas personalizadas.

A Inteligência Artificial participa da criação e da adaptação dos projetos considerando objetivo, prazo, disponibilidade, dificuldades e materiais fornecidos pelo usuário. O usuário mantém controle total sobre o planejamento (**human-in-the-loop**) e precisa aprovar explicitamente as sugestões antes que elas alterem seus projetos.

---

## 2. Usuários e Controle de Acesso

- **Visitante (Não autenticado):**
  - Acessa a landing page pública (`/`), a tela de cadastro (`/cadastro`) e a tela de login (`/login`).
  - Não pode consultar dados internos nem acessar rotas protegidas (interceptadas pelo middleware em `src/middleware.ts`).
- **Usuário Cadastrado e Autenticado:**
  - Gerencia seus próprios hábitos, projetos, tarefas, solicitações à IA, progresso e recompensas pessoais.
  - **Controle de acesso no servidor (RF03):** toda consulta e alteração valida no servidor a propriedade do registro (`where: { userId: user.id }`), impedindo acesso ou alteração de dados de terceiros por manipulação de URLs ou IDs.

---

## 3. Casos de Uso Principais

- **CU01 — Criar conta:** visitante informa nome, e-mail e senha e cria uma conta.
- **CU02 — Entrar e sair:** usuário realiza login e encerra sua sessão com segurança.
- **CU03 — Cadastrar hábito:** usuário cria uma atividade recorrente com frequência e descrição opcional.
- **CU04 — Acompanhar hábito:** usuário consulta hábitos previstos e registra conclusão ou não realização por data.
- **CU05 — Criar projeto:** usuário registra objetivo, prazo, disponibilidade e dificuldades conhecidas.
- **CU06 — Fornecer material de referência:** usuário informa instruções, edital ou conteúdo de apoio para contextualizar o plano da IA.
- **CU07 — Gerar plano com IA:** usuário solicita que a IA proponha etapas e tarefas executáveis.
- **CU08 — Revisar plano gerado:** usuário edita, remove, adiciona ou aprova sugestões antes de salvá-las.
- **CU09 — Gerenciar tarefas:** usuário cria, conclui, reagenda ou registra obstáculos em tarefas de projetos.
- **CU10 — Consultar "O que faço agora?":** usuário visualiza em uma tela diária os hábitos do dia e tarefas prioritárias.
- **CU11 — Registrar resultado e dificuldade:** usuário conclui atividade ou relata obstáculo com opção de reagendamento.
- **CU12 — Receber progresso e recompensas:** atividades válidas concedem XP e moedas (sem duplicidade), atualizando nível e rank.
- **CU13 — Gerenciar loja pessoal:** usuário cria e exclui recompensas pessoais definindo custo em moedas.
- **CU14 — Resgatar recompensa:** usuário troca moedas por recompensas e consulta seu histórico de resgates.
- **CU15 — Ajustar projeto com IA:** usuário relata atrasos/imprevistos e recebe proposta de adaptação das tarefas pendentes para revisão.
- **CU16 — Acompanhar evolução:** usuário visualiza estatísticas de hábitos, tarefas, projetos, XP, nível, rank e auditoria de recompensas.

---

## 4. Requisitos Funcionais e Não Funcionais Implementados

### Requisitos Funcionais (RF01–RF22)
- **RF01–RF03 (Conta e Acesso):** cadastro com validação Zod e bloqueio de e-mail duplicado; autenticação por e-mail/senha; isolamento estrito por `userId` no servidor.
- **RF04–RF05 (Hábitos):** criação, edição, pausa/reativação e exclusão de hábitos (`ACTIVE`, `PAUSED`); registro diário em `habit_logs` com restrição única `(habit_id, completed_date)` impedindo duplicidade.
- **RF06–RF07 (Projetos e Contexto):** criação e exclusão de projetos com prazo, disponibilidade, dificuldades e campo para material de referência/edital.
- **RF08–RF10 (IA e Aprovação):** geração estruturada de tarefas via Google Gemini (`src/lib/ai/gemini.ts`); perguntas de esclarecimento quando os dados são vagos (`needsClarification`); modal de revisão obrigatória antes da gravação no banco.
- **RF11–RF13 (Tarefas e Tela Diária):** gestão de tarefas vinculadas a projetos com prazo, minutos estimados, prioridade e dificuldade; tela diária `/hoje` ("O que faço agora?"); registro de obstáculo e reagendamento.
- **RF14–RF18 (Gamificação e Loja):** concessão atômica de XP e moedas via `activity_rewards` com trava de unicidade `(user_id, activity_type, activity_id)`; cálculo de nível (`floor(sqrt(XP / 50)) + 1`) e ranks (Bronze a Lendário); loja pessoal com bloqueio transacional contra saldo negativo; painel `/progresso`.
- **RF19–RF20 (Adaptação com IA):** proposta de reorganização de prazos e escopo mediante relato de dificuldades, exigindo confirmação explícita.
- **RF21–RF22 (Persistência e Resiliência):** persistência relacional em PostgreSQL; fallback inteligente local caso a API de IA esteja indisponível ou sem chave configurada, mantendo o restante do sistema 100% funcional.

### Requisitos Não Funcionais
- **Segurança de senhas:** hash irreversível com `bcryptjs` (12 salt rounds).
- **Sessão:** tokens JWT assinados com `jose`, armazenados em cookie `httpOnly` (`sameSite: "lax"`, `secure` em produção).
- **Banco de dados:** ORM Prisma v7 com consultas parametrizadas (proteção contra SQL Injection).
- **Credenciais:** isoladas em variáveis de ambiente (`.env` / `.env.local` listados no `.gitignore`; nunca versionados).
- **Mensagens de erro:** amigáveis, sem exposição de queries SQL, chaves ou stack traces para o cliente.

---

## 5. Modelo de Dados

O sistema utiliza um banco relacional **PostgreSQL** gerenciado via **Prisma ORM v7** (`prisma/schema.prisma`) e espelhado no script SQL puro `database/schema.sql`.

| Tabela | Campos principais | Chave primária | Relacionamentos |
|---|---|---|---|
| `users` | `id`, `name`, `email`, `password_hash`, `experience_points`, `level`, `rank`, `coins`, `created_at` | `id` | — |
| `habits` | `id`, `user_id`, `name`, `description`, `frequency`, `status`, `created_at` | `id` | `user_id` → `users.id` |
| `habit_logs` | `id`, `habit_id`, `completed_date`, `status`, `notes`, `created_at` | `id` | `habit_id` → `habits.id` |
| `projects` | `id`, `user_id`, `title`, `objective`, `description`, `deadline`, `available_time`, `difficulties`, `status`, `created_at` | `id` | `user_id` → `users.id` |
| `tasks` | `id`, `project_id`, `title`, `description`, `due_date`, `estimated_minutes`, `priority`, `difficulty`, `status`, `completed_at`, `obstacle`, `created_at` | `id` | `project_id` → `projects.id` |
| `activity_rewards` | `id`, `user_id`, `activity_type`, `activity_id`, `experience_points`, `coins`, `created_at` | `id` | `user_id` → `users.id` |
| `rewards` | `id`, `user_id`, `name`, `description`, `coin_cost`, `created_at` | `id` | `user_id` → `users.id` |
| `reward_redemptions` | `id`, `reward_id`, `user_id`, `coin_cost_at_redemption`, `redeemed_at` | `id` | `reward_id` → `rewards.id`, `user_id` → `users.id` |

---

## 6. Critérios de Aceite Atendidos

- **CA01–CA03:** cadastro valida campos e impede e-mail repetido; login autentica e bloqueia acessos não autorizados no servidor.
- **CA04–CA05:** hábitos persistem no banco e o registro diário não permite duplicidade na mesma data.
- **CA06–CA11:** projetos e tarefas persistem com contexto; geração de plano pela IA pergunta esclarecimentos quando necessário e só salva os itens aprovados pelo usuário.
- **CA12–CA15:** tela `/hoje` exibe hábitos e tarefas prioritárias; conclusões concedem XP/moedas uma única vez e atualizam nível e rank.
- **CA16–CA18:** loja isola recompensas por usuário, bloqueia resgate sem saldo e registra histórico; painel `/progresso` exibe evolução real.
- **CA19–CA22:** adaptação de projeto pela IA requer confirmação explícita; falhas na API de IA preservam os dados e não impedem o uso manual.

---

## 7. Decisão de Stack e Deploy

- **Aplicação Full-Stack:** Next.js 16 (App Router + Server Actions) com TypeScript.
- **Estilização:** Tailwind CSS v4.
- **Banco de Dados:** PostgreSQL 16+ (hospedado no **Neon** em produção / PostgreSQL local para desenvolvimento).
- **ORM:** Prisma ORM v7 com driver adapter `@prisma/adapter-pg`.
- **Autenticação:** e-mail e senha com `bcryptjs` + JWT (`jose`).
- **Inteligência Artificial:** API Google Gemini (`@google/genai`) executada exclusivamente no servidor, com fallback resiliente.
- **Hospedagem:** Vercel (aplicação Next.js) + Neon (PostgreSQL).

---

## 8. Instalação e Execução

Siga rigorosamente os passos abaixo para clonar, configurar e executar o MetaHabit localmente do zero.

### 8.1. Ambiente
- **Linguagem / Runtime:** Node.js **v22.22.0** (compatível com **Node.js 20+ LTS**) e TypeScript 5.
- **Servidor local:** servidor de desenvolvimento do Next.js (`npm run dev`), executando na porta `3000`.
- **Dependências:** gerenciadas pelo `npm` via `package.json` (`next`, `react`, `prisma`, `@prisma/client`, `@prisma/adapter-pg`, `pg`, `bcryptjs`, `jose`, `@google/genai`, `zod`, `lucide-react`, `tailwindcss`). Comando de instalação: `npm install`.
- **Sistema operacional testado:** Windows 11 (PowerShell) — compatível também com Linux e macOS.

### 8.2. Banco de dados
- **SGBD e versão:** **PostgreSQL 16+** (ou **PostgreSQL 15+** / **Neon Serverless Postgres**).
- **Nome do banco de dados:** `metahabit` (no ambiente local) ou o banco padrão do projeto no Neon (`neondb`).
- **Script SQL no repositório:** [`database/schema.sql`](database/schema.sql).
- **Como executar o script SQL:**
  - **Via terminal (`psql`):**
    ```bash
    psql -U postgres -c "CREATE DATABASE metahabit;"
    psql -U postgres -d metahabit -f database/schema.sql
    ```
  - **Alternativa via Prisma (ou Neon SQL Editor):** cole e execute o conteúdo de `database/schema.sql` no SQL Editor do Neon/pgAdmin, ou execute `npx prisma db push` após configurar a `DATABASE_URL` no `.env`.
- **Dados iniciais:** o sistema funciona sem nenhum dado prévio (basta criar uma conta em `/cadastro`). Ainda assim, o script `database/schema.sql` já insere automaticamente **1 usuário fictício de teste**, 1 hábito, 1 projeto com tarefa e 1 recompensa inicial de demonstração (de forma idempotente com `ON CONFLICT DO NOTHING`).

### 8.3. Variáveis de ambiente
O arquivo de exemplo está na raiz do repositório em [`.env.example`](.env.example). Para rodar localmente, copie-o para `.env` (ou `.env.local`) e preencha:

```env
DATABASE_URL="postgresql://postgres:sua_senha@localhost:5432/metahabit"
JWT_SECRET="substitua-por-uma-chave-secreta-aleatoria-de-32-caracteres"
GEMINI_API_KEY=""
```

- **`DATABASE_URL`** *(obrigatória)*: string de conexão do PostgreSQL local (ex.: `postgresql://postgres:1234@localhost:5432/metahabit`) ou a URL fornecida pelo painel do Neon para nuvem.
- **`JWT_SECRET`** *(obrigatória)*: texto aleatório de pelo menos 32 caracteres usado para assinar os tokens JWT das sessões dos usuários.
- **`GEMINI_API_KEY`** *(opcional)*: chave gratuita do Google AI Studio (`https://aistudio.google.com/`). Caso fique vazia (`""`), o sistema continua funcionando normalmente utilizando o gerador de planos de fallback local (RF22).

### 8.4. Passo a passo de instalação

1. **Clonar o repositório:**
   ```bash
   git clone https://github.com/P3DR0K13/MetaHabit.git
   cd MetaHabit
   ```
2. **Instalar as dependências:**
   ```bash
   npm install
   ```
3. **Criar o banco de dados `metahabit` e importar `database/schema.sql`:**
   ```bash
   psql -U postgres -c "CREATE DATABASE metahabit;"
   psql -U postgres -d metahabit -f database/schema.sql
   ```
   *(Caso utilize o Neon na nuvem, basta colar o conteúdo de `database/schema.sql` no SQL Editor do painel Neon e copiar a string de conexão.)*
4. **Configurar as variáveis de ambiente:**
   - No Windows (PowerShell):
     ```powershell
     Copy-Item .env.example .env
     ```
   - No Linux/macOS:
     ```bash
     cp .env.example .env
     ```
   - Abra o arquivo `.env` e preencha `DATABASE_URL` com sua senha/banco do PostgreSQL e defina um `JWT_SECRET`.
5. **Gerar o Prisma Client:**
   ```bash
   npx prisma generate
   ```
6. **Iniciar o servidor de desenvolvimento:**
   ```bash
   npm run dev
   ```
7. **Abrir a aplicação no navegador:**
   Acesse **[http://localhost:3000](http://localhost:3000)**.

### 8.5. Como testar

#### Usuário de teste fictício (criado por `database/schema.sql`)
- **E-mail:** `teste@metahabit.local`
- **Senha:** `teste123`
*(Alternativamente, você pode clicar em **"Criar Conta"** na página inicial para registrar um novo usuário do zero.)*

#### Roteiro do fluxo principal
1. Acesse **`http://localhost:3000`** e clique em **Entrar** usando o usuário de teste (ou cadastre uma conta nova em `/cadastro`).
2. Na tela principal **`/hoje` ("O que faço agora?")**:
   - Clique no check-in do hábito *"Ler 15 páginas de estudo técnico"*.
   - Observe a notificação de **`+20 XP • +5 moedas`** e a atualização do nível/moedas no cabeçalho.
   - Clique novamente para desmarcar e remarcar para confirmar que o sistema **impede ganho duplicado de XP/moedas** na mesma data.
3. Acesse **`/habitos`**, crie um novo hábito, pause/ative ou edite suas informações.
4. Acesse **`/projetos`**, entre no projeto existente (ou crie um novo) e clique em **"Gerar Plano com IA"**:
   - Teste o envio de contexto/material de apoio, revise as tarefas sugeridas no modal (edite ou remova um item) e clique em **"Aprovar e Salvar no Projeto"**.
   - Em seguida, clique em **"Adaptar com IA"**, relate um imprevisto e confirme ou cancele a reorganização proposta.
5. Conclua uma tarefa do projeto e verifique o acúmulo de XP e moedas.
6. Acesse **`/loja`**, utilize as moedas acumuladas para resgatar a recompensa *"1 hora livre para jogos ou série"* e confira a dedução do saldo e o registro no **Histórico de Resgates**.
7. Acesse **`/progresso`** para visualizar seu nível atual, barra de XP, escada de ranks e auditoria de atividades pontuadas.

#### Problemas conhecidos e limitações atuais
- **Upload de arquivos na criação de projetos:** na versão 1.0, o envio de materiais de referência (editais, instruções ou ementas) é feito via campo de texto no modal de planejamento da IA, sem upload de PDF binário.
- **Uso sem chave de IA:** quando `GEMINI_API_KEY` não é informada no ambiente, a IA opera com um gerador estruturado de fallback local para não bloquear o fluxo principal.
- **Execução do script de verificação (`scripts/verify-metahabit.ts`):** exige uma instância PostgreSQL ativa configurada em `.env` ou `.env.local` para validar a camada de persistência.
