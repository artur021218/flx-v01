-- B11-A — Time metrics (nullable, legado preservado)
-- RuntimeAttempt.startedAt: início da gravação (null para registros antigos).
-- ActivitySession.lastActiveAt: heartbeat de última atividade (null para legado).
ALTER TABLE "fl_runtime_attempt" ADD COLUMN "started_at" TIMESTAMP(3);
ALTER TABLE "fl_activity_session" ADD COLUMN "last_active_at" TIMESTAMP(3);