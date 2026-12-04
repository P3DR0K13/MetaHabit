-- ============================================================================
-- Meta (MetaHabit) — Script SQL de Criação do Banco de Dados (PostgreSQL)
-- Compatível com PostgreSQL 15/16+ (local) e Neon Serverless Postgres
-- ============================================================================

-- 1. Tabela de Usuários
CREATE TABLE IF NOT EXISTS "users" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "password_hash" TEXT NOT NULL,
    "experience_points" INTEGER NOT NULL DEFAULT 0,
    "level" INTEGER NOT NULL DEFAULT 1,
    "rank" TEXT NOT NULL DEFAULT 'Bronze (Iniciante)',
    "coins" INTEGER NOT NULL DEFAULT 0,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX IF NOT EXISTS "users_email_key" ON "users"("email");

-- 2. Tabela de Hábitos
CREATE TABLE IF NOT EXISTS "habits" (
    "id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT,
    "frequency" TEXT NOT NULL DEFAULT 'DAILY',
    "status" TEXT NOT NULL DEFAULT 'ACTIVE',
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "habits_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "habits_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE
);

-- 3. Tabela de Registros Diários de Hábitos
CREATE TABLE IF NOT EXISTS "habit_logs" (
    "id" TEXT NOT NULL,
    "habit_id" TEXT NOT NULL,
    "completed_date" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'COMPLETED',
    "notes" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "habit_logs_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "habit_logs_habit_id_fkey" FOREIGN KEY ("habit_id") REFERENCES "habits"("id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE UNIQUE INDEX IF NOT EXISTS "habit_logs_habit_id_completed_date_key" ON "habit_logs"("habit_id", "completed_date");

-- 4. Tabela de Projetos
CREATE TABLE IF NOT EXISTS "projects" (
    "id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "objective" TEXT NOT NULL,
    "description" TEXT,
    "deadline" TIMESTAMP(3),
    "available_time" TEXT,
    "difficulties" TEXT,
    "status" TEXT NOT NULL DEFAULT 'IN_PROGRESS',
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "projects_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "projects_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE
);

-- 5. Tabela de Tarefas dos Projetos
CREATE TABLE IF NOT EXISTS "tasks" (
    "id" TEXT NOT NULL,
    "project_id" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT,
    "due_date" TIMESTAMP(3),
    "estimated_minutes" INTEGER,
    "priority" TEXT NOT NULL DEFAULT 'MEDIUM',
    "difficulty" TEXT NOT NULL DEFAULT 'MEDIUM',
    "status" TEXT NOT NULL DEFAULT 'PENDING',
    "completed_at" TIMESTAMP(3),
    "obstacle" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "tasks_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "tasks_project_id_fkey" FOREIGN KEY ("project_id") REFERENCES "projects"("id") ON DELETE CASCADE ON UPDATE CASCADE
);

-- 6. Tabela de Auditoria de Recompensas por Atividade (previne duplicidade de XP/moedas)
CREATE TABLE IF NOT EXISTS "activity_rewards" (
    "id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "activity_type" TEXT NOT NULL,
    "activity_id" TEXT NOT NULL,
    "experience_points" INTEGER NOT NULL,
    "coins" INTEGER NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "activity_rewards_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "activity_rewards_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE UNIQUE INDEX IF NOT EXISTS "activity_rewards_user_id_activity_type_activity_id_key" ON "activity_rewards"("user_id", "activity_type", "activity_id");

-- 7. Tabela da Loja Pessoal de Recompensas
CREATE TABLE IF NOT EXISTS "rewards" (
    "id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT,
    "coin_cost" INTEGER NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "rewards_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "rewards_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE
);

-- 8. Tabela de Histórico de Resgates
CREATE TABLE IF NOT EXISTS "reward_redemptions" (
    "id" TEXT NOT NULL,
    "reward_id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "coin_cost_at_redemption" INTEGER NOT NULL,
    "redeemed_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "reward_redemptions_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "reward_redemptions_reward_id_fkey" FOREIGN KEY ("reward_id") REFERENCES "rewards"("id") ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT "reward_redemptions_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE
);

-- ============================================================================
-- Dados Fictícios Iniciais para Testes (Usuário de Demonstração)
-- E-mail: teste@metahabit.local
-- Senha:  teste123 (armazenada com hash bcryptjs, 12 rounds)
-- ============================================================================

INSERT INTO "users" ("id", "name", "email", "password_hash", "experience_points", "level", "rank", "coins")
VALUES (
    'demo_user_metahabit_01',
    'Usuário Teste MetaHabit',
    'teste@metahabit.local',
    '$2b$12$WNTRYEdYOpWprY5yeOEqiO3j1cEHEFnrcuq5gnjECU/qI2ia8BoTi',
    50,
    2,
    'Bronze (Iniciante)',
    35
)
ON CONFLICT ("email") DO NOTHING;

INSERT INTO "habits" ("id", "user_id", "name", "description", "frequency", "status")
VALUES (
    'demo_habit_01',
    'demo_user_metahabit_01',
    'Ler 15 páginas de estudo técnico',
    'Manter constância diária pela manhã',
    'DAILY',
    'ACTIVE'
)
ON CONFLICT ("id") DO NOTHING;

INSERT INTO "projects" ("id", "user_id", "title", "objective", "available_time", "difficulties", "status")
VALUES (
    'demo_project_01',
    'demo_user_metahabit_01',
    'Dominar Next.js e Banco Relacional',
    'Construir e publicar uma aplicação web full-stack funcional',
    '1 hora por dia',
    'Conciliar horários durante a semana',
    'IN_PROGRESS'
)
ON CONFLICT ("id") DO NOTHING;

INSERT INTO "tasks" ("id", "project_id", "title", "description", "estimated_minutes", "priority", "difficulty", "status")
VALUES (
    'demo_task_01',
    'demo_project_01',
    'Revisar rotas protegidas e variáveis de ambiente',
    'Conferir middleware e autenticação antes do deploy',
    30,
    'HIGH',
    'MEDIUM',
    'PENDING'
)
ON CONFLICT ("id") DO NOTHING;

INSERT INTO "rewards" ("id", "user_id", "name", "description", "coin_cost")
VALUES (
    'demo_reward_01',
    'demo_user_metahabit_01',
    '1 hora livre para jogos ou série',
    'Recompensa após cumprir metas da semana',
    25
)
ON CONFLICT ("id") DO NOTHING;
