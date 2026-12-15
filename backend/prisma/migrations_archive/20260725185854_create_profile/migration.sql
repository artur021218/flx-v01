-- CreateTable
CREATE TABLE "fl_profile" (
    "user_id" TEXT NOT NULL,
    "first_name" TEXT,
    "last_name" TEXT,
    "avatar_url" TEXT,
    "language" TEXT NOT NULL DEFAULT 'pt-PT',
    "time_zone" TEXT NOT NULL DEFAULT 'Europe/Lisbon',
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_profile_pkey" PRIMARY KEY ("user_id")
);

-- AddForeignKey
ALTER TABLE "fl_profile" ADD CONSTRAINT "fl_profile_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "fl_user"("id") ON DELETE CASCADE ON UPDATE CASCADE;
