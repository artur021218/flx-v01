/*
  Warnings:

  - The values [GENERAL] on the enum `DialogueScenario` will be removed. If these variants are still used in the database, this will fail.
  - The values [NATIVE,POLICE] on the enum `SpeakerRole` will be removed. If these variants are still used in the database, this will fail.

*/
-- AlterEnum
BEGIN;
CREATE TYPE "DialogueScenario_new" AS ENUM ('GREETINGS', 'INTRODUCTION', 'FAMILY', 'FRIENDS', 'SCHOOL', 'OFFICE', 'HOTEL', 'RESTAURANT', 'SHOPPING', 'SUPERMARKET', 'AIRPORT', 'TRAVEL', 'TAXI', 'BUS', 'TRAIN', 'PHONE_CALL', 'DOCTOR', 'EMERGENCY');
ALTER TABLE "fl_dialogue" ALTER COLUMN "scenario" TYPE "DialogueScenario_new" USING ("scenario"::text::"DialogueScenario_new");
ALTER TYPE "DialogueScenario" RENAME TO "DialogueScenario_old";
ALTER TYPE "DialogueScenario_new" RENAME TO "DialogueScenario";
DROP TYPE "public"."DialogueScenario_old";
COMMIT;

-- AlterEnum
BEGIN;
CREATE TYPE "SpeakerRole_new" AS ENUM ('TEACHER', 'STUDENT', 'RECEPTIONIST', 'WAITER', 'CUSTOMER', 'CASHIER', 'FRIEND', 'POLICE_OFFICER', 'DOCTOR', 'NURSE', 'HOTEL_GUEST', 'FLIGHT_ATTENDANT', 'IMMIGRATION_OFFICER', 'SHOP_ASSISTANT', 'NARRATOR');
ALTER TABLE "fl_dialogue_line" ALTER COLUMN "speaker" TYPE "SpeakerRole_new" USING ("speaker"::text::"SpeakerRole_new");
ALTER TYPE "SpeakerRole" RENAME TO "SpeakerRole_old";
ALTER TYPE "SpeakerRole_new" RENAME TO "SpeakerRole";
DROP TYPE "public"."SpeakerRole_old";
COMMIT;

-- AlterTable
ALTER TABLE "fl_vocabulary" ADD COLUMN     "audioUrl" TEXT,
ADD COLUMN     "example" TEXT,
ADD COLUMN     "phonetic" TEXT;
