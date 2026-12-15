-- CreateTable
CREATE TABLE "fl_language_variant" (
    "id" TEXT NOT NULL,
    "language_id" TEXT NOT NULL,
    "code" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "native_name" TEXT,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "is_default" BOOLEAN NOT NULL DEFAULT false,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "fl_language_variant_pkey" PRIMARY KEY ("id")
);

-- AddForeignKey
ALTER TABLE "fl_language_variant" ADD CONSTRAINT "fl_language_variant_language_id_fkey" FOREIGN KEY ("language_id") REFERENCES "fl_language"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- CreateIndex
CREATE UNIQUE INDEX "fl_language_variant_language_id_code_key" ON "fl_language_variant"("language_id", "code");

-- AlterTable (compat: usuários existentes seguem válidos sem variante)
ALTER TABLE "fl_profile" ADD COLUMN "native_variant" TEXT;
ALTER TABLE "fl_profile" ADD COLUMN "target_variant" TEXT;