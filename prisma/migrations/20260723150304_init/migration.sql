-- CreateEnum
CREATE TYPE "Vertical" AS ENUM ('RESTAURANT', 'HOTEL', 'DENTAL', 'RETAIL');

-- CreateEnum
CREATE TYPE "BackendProvider" AS ENUM ('TOAST', 'CLOVER', 'SQUARE', 'CLOUDBEDS', 'DENTRIX', 'SHOPIFY');

-- CreateEnum
CREATE TYPE "CallOutcome" AS ENUM ('COMPLETED', 'ABANDONED', 'ESCALATED');

-- CreateEnum
CREATE TYPE "TransactionType" AS ENUM ('ORDER', 'BOOKING', 'APPOINTMENT');

-- CreateEnum
CREATE TYPE "TransactionStatus" AS ENUM ('PENDING', 'CONFIRMED', 'FAILED');

-- CreateTable
CREATE TABLE "Tenant" (
    "id" TEXT NOT NULL,
    "businessName" TEXT NOT NULL,
    "legalName" TEXT,
    "vertical" "Vertical" NOT NULL,
    "timezone" TEXT NOT NULL,
    "phoneNumbers" TEXT[],
    "status" TEXT NOT NULL DEFAULT 'onboarding',
    "servicesOffered" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "primaryContactName" TEXT,
    "primaryContactEmail" TEXT,
    "primaryContactPhone" TEXT,

    CONSTRAINT "Tenant_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "LegalInfo" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "entityType" TEXT,
    "fein" TEXT,
    "w9OnFile" BOOLEAN NOT NULL DEFAULT false,
    "w9DocumentUrl" TEXT,
    "billingEmail" TEXT,
    "billingAddress" TEXT,
    "verifiedAt" TIMESTAMP(3),

    CONSTRAINT "LegalInfo_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "SpiceLevel" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "key" TEXT NOT NULL,
    "label" TEXT NOT NULL,
    "description" TEXT,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "SpiceLevel_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "CateringSizeTier" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "peopleCount" INTEGER NOT NULL,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "CateringSizeTier_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "BackendConnection" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "provider" "BackendProvider" NOT NULL,
    "credentials" JSONB NOT NULL,
    "lastSyncAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "BackendConnection_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "CatalogItem" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "backendItemId" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "price" DECIMAL(65,30),
    "category" TEXT,
    "available" BOOLEAN NOT NULL DEFAULT true,
    "lastSyncedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "CatalogItem_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "CatalogOverlay" (
    "id" TEXT NOT NULL,
    "catalogItemId" TEXT NOT NULL,
    "allergens" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "serves" TEXT,
    "pieceCount" TEXT,
    "spiceLevelKey" TEXT,
    "cateringQuantities" JSONB,
    "agentNotes" TEXT,
    "reviewed" BOOLEAN NOT NULL DEFAULT false,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "CatalogOverlay_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "BusinessFaq" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "question" TEXT NOT NULL,
    "answer" TEXT NOT NULL,
    "category" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "BusinessFaq_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "AgentConfig" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "greetingScript" TEXT NOT NULL,
    "tone" TEXT NOT NULL DEFAULT 'friendly',
    "allergyStrictness" TEXT NOT NULL DEFAULT 'always_defer',
    "fallbackNumber" TEXT NOT NULL,
    "supportedLanguages" TEXT[] DEFAULT ARRAY['en']::TEXT[],
    "languageMode" TEXT NOT NULL DEFAULT 'auto_detect',
    "staffReviewLanguage" TEXT NOT NULL DEFAULT 'en',

    CONSTRAINT "AgentConfig_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "CallLog" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "callerNumber" TEXT NOT NULL,
    "startedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "durationSeconds" INTEGER,
    "outcome" "CallOutcome",
    "escalationReason" TEXT,
    "recordingUrl" TEXT,
    "detectedLanguage" TEXT,
    "transcript" JSONB,
    "transcriptTranslated" JSONB,

    CONSTRAINT "CallLog_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Transaction" (
    "id" TEXT NOT NULL,
    "callId" TEXT NOT NULL,
    "tenantId" TEXT NOT NULL,
    "type" "TransactionType" NOT NULL,
    "backendReferenceId" TEXT,
    "status" "TransactionStatus" NOT NULL DEFAULT 'PENDING',
    "amount" DECIMAL(65,30),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Transaction_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "LegalInfo_tenantId_key" ON "LegalInfo"("tenantId");

-- CreateIndex
CREATE INDEX "SpiceLevel_tenantId_idx" ON "SpiceLevel"("tenantId");

-- CreateIndex
CREATE UNIQUE INDEX "SpiceLevel_tenantId_key_key" ON "SpiceLevel"("tenantId", "key");

-- CreateIndex
CREATE INDEX "CateringSizeTier_tenantId_idx" ON "CateringSizeTier"("tenantId");

-- CreateIndex
CREATE UNIQUE INDEX "CateringSizeTier_tenantId_peopleCount_key" ON "CateringSizeTier"("tenantId", "peopleCount");

-- CreateIndex
CREATE INDEX "BackendConnection_tenantId_idx" ON "BackendConnection"("tenantId");

-- CreateIndex
CREATE INDEX "CatalogItem_tenantId_idx" ON "CatalogItem"("tenantId");

-- CreateIndex
CREATE UNIQUE INDEX "CatalogItem_tenantId_backendItemId_key" ON "CatalogItem"("tenantId", "backendItemId");

-- CreateIndex
CREATE UNIQUE INDEX "CatalogOverlay_catalogItemId_key" ON "CatalogOverlay"("catalogItemId");

-- CreateIndex
CREATE INDEX "BusinessFaq_tenantId_idx" ON "BusinessFaq"("tenantId");

-- CreateIndex
CREATE UNIQUE INDEX "AgentConfig_tenantId_key" ON "AgentConfig"("tenantId");

-- CreateIndex
CREATE INDEX "CallLog_tenantId_idx" ON "CallLog"("tenantId");

-- CreateIndex
CREATE UNIQUE INDEX "Transaction_callId_key" ON "Transaction"("callId");

-- AddForeignKey
ALTER TABLE "LegalInfo" ADD CONSTRAINT "LegalInfo_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SpiceLevel" ADD CONSTRAINT "SpiceLevel_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CateringSizeTier" ADD CONSTRAINT "CateringSizeTier_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "BackendConnection" ADD CONSTRAINT "BackendConnection_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CatalogItem" ADD CONSTRAINT "CatalogItem_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CatalogOverlay" ADD CONSTRAINT "CatalogOverlay_catalogItemId_fkey" FOREIGN KEY ("catalogItemId") REFERENCES "CatalogItem"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "BusinessFaq" ADD CONSTRAINT "BusinessFaq_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AgentConfig" ADD CONSTRAINT "AgentConfig_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CallLog" ADD CONSTRAINT "CallLog_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Transaction" ADD CONSTRAINT "Transaction_callId_fkey" FOREIGN KEY ("callId") REFERENCES "CallLog"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
