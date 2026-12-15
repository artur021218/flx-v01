-- AlterTable
-- Adiciona birthday/gender em fl_user como NULLABLE: usuários legados ficam
-- com NULL sem backfill (não inserimos dados fictícios). Novos registros são
-- obrigados pelo RegisterDto a enviar ambos.
ALTER TABLE "fl_user" ADD COLUMN "birthday" DATE,
ADD COLUMN "gender" TEXT;