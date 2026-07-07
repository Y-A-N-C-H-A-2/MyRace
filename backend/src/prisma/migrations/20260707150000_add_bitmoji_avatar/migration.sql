-- Snapchat Bitmoji (Snap Kit) link
ALTER TABLE "User" ADD COLUMN "bitmojiAvatarUrl" TEXT;
ALTER TABLE "User" ADD COLUMN "snapExternalId" TEXT;
CREATE UNIQUE INDEX "User_snapExternalId_key" ON "User"("snapExternalId");
