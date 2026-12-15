/*
  Warnings:

  - Added the required column `sessionId` to the `fl_refresh_token` table without a default value. This is not possible if the table is not empty.

*/
-- AlterTable
ALTER TABLE "fl_refresh_token" ADD COLUMN     "sessionId" TEXT NOT NULL;

-- CreateTable
CREATE TABLE "fl_session" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "deviceId" TEXT,
    "deviceName" TEXT,
    "deviceType" TEXT,
    "platform" TEXT,
    "operatingSystem" TEXT,
    "browser" TEXT,
    "appVersion" TEXT,
    "ipAddress" TEXT,
    "country" TEXT,
    "region" TEXT,
    "city" TEXT,
    "lastSeenAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "revokedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fl_session_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "fl_session_userId_idx" ON "fl_session"("userId");

-- CreateIndex
CREATE INDEX "fl_session_deviceId_idx" ON "fl_session"("deviceId");

-- CreateIndex
CREATE INDEX "fl_refresh_token_sessionId_idx" ON "fl_refresh_token"("sessionId");

-- AddForeignKey
ALTER TABLE "fl_session" ADD CONSTRAINT "fl_session_userId_fkey" FOREIGN KEY ("userId") REFERENCES "fl_user"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fl_refresh_token" ADD CONSTRAINT "fl_refresh_token_sessionId_fkey" FOREIGN KEY ("sessionId") REFERENCES "fl_session"("id") ON DELETE CASCADE ON UPDATE CASCADE;
