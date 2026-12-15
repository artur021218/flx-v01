-- CreateTable
CREATE TABLE "fl_user" (
    "id" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "passwordHash" TEXT NOT NULL,
    "firstName" TEXT,
    "lastName" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "isEmailVerified" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_user_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fl_refresh_token" (
    "id" TEXT NOT NULL,
    "tokenHash" TEXT NOT NULL,
    "expiresAt" TIMESTAMP(3) NOT NULL,
    "revokedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "userId" TEXT NOT NULL,

    CONSTRAINT "fl_refresh_token_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "fl_user_email_key" ON "fl_user"("email");

-- CreateIndex
CREATE UNIQUE INDEX "fl_refresh_token_tokenHash_key" ON "fl_refresh_token"("tokenHash");

-- CreateIndex
CREATE INDEX "fl_refresh_token_userId_idx" ON "fl_refresh_token"("userId");

-- AddForeignKey
ALTER TABLE "fl_refresh_token" ADD CONSTRAINT "fl_refresh_token_userId_fkey" FOREIGN KEY ("userId") REFERENCES "fl_user"("id") ON DELETE CASCADE ON UPDATE CASCADE;
