-- Drop old tables
DROP TABLE IF EXISTS card_payments CASCADE;
DROP TABLE IF EXISTS knet_payments CASCADE;
DROP TABLE IF EXISTS payments CASCADE;
DROP TABLE IF EXISTS submissions CASCADE;
DROP TABLE IF EXISTS settings CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- Create new tables
CREATE TABLE "User" (
  id text PRIMARY KEY,
  email text NOT NULL UNIQUE,
  "passwordHash" text NOT NULL,
  name text NOT NULL,
  role text NOT NULL DEFAULT 'customer',
  locale text NOT NULL DEFAULT 'ar',
  disabled boolean NOT NULL DEFAULT false,
  "createdAt" timestamptz(3) NOT NULL DEFAULT now()
);

CREATE TABLE "CapturedNumber" (
  id text PRIMARY KEY,
  msisdn text NOT NULL UNIQUE,
  "userId" text REFERENCES "User"(id) ON DELETE SET NULL,
  "createdAt" timestamptz(3) NOT NULL DEFAULT now(),
  "updatedAt" timestamptz(3) NOT NULL DEFAULT now()
);

CREATE TABLE "SavedNumber" (
  id text PRIMARY KEY,
  "userId" text NOT NULL REFERENCES "User"(id) ON DELETE CASCADE,
  msisdn text NOT NULL,
  label text,
  UNIQUE ("userId", msisdn)
);

CREATE TABLE "Product" (
  id text PRIMARY KEY,
  kind text NOT NULL,
  category text,
  "nameAr" text NOT NULL,
  "nameEn" text NOT NULL,
  "descriptionAr" text NOT NULL DEFAULT '',
  "descriptionEn" text NOT NULL DEFAULT '',
  "amountHalalas" integer NOT NULL,
  "validityDays" integer,
  "providerSku" text NOT NULL,
  active boolean NOT NULL DEFAULT true
);

CREATE TABLE "Order" (
  id text PRIMARY KEY,
  "userId" text REFERENCES "User"(id),
  "productId" text NOT NULL REFERENCES "Product"(id),
  msisdn text NOT NULL,
  "amountHalalas" integer NOT NULL,
  status text NOT NULL,
  "idempotencyKey" text NOT NULL UNIQUE,
  "createdAt" timestamptz(3) NOT NULL DEFAULT now()
);
CREATE INDEX "Order_userId_idx" ON "Order"("userId");
CREATE INDEX "Order_status_idx" ON "Order"(status);
CREATE INDEX "Order_msisdn_idx" ON "Order"(msisdn);

CREATE TABLE "Payment" (
  id text PRIMARY KEY,
  "orderId" text NOT NULL UNIQUE REFERENCES "Order"(id) ON DELETE CASCADE,
  gateway text NOT NULL,
  "gatewayRef" text,
  status text NOT NULL,
  "rawEvent" text NOT NULL DEFAULT ''
);

CREATE TABLE "Fulfillment" (
  id text PRIMARY KEY,
  "orderId" text NOT NULL UNIQUE REFERENCES "Order"(id) ON DELETE CASCADE,
  provider text NOT NULL,
  "providerRef" text,
  status text NOT NULL,
  attempts integer NOT NULL DEFAULT 0,
  "lastError" text NOT NULL DEFAULT ''
);

CREATE TABLE "Voucher" (
  id text PRIMARY KEY,
  "codeHash" text NOT NULL UNIQUE,
  "productId" text NOT NULL REFERENCES "Product"(id),
  status text NOT NULL DEFAULT 'unused',
  "redeemedOrderId" text
);

CREATE TABLE "Notification" (
  id text PRIMARY KEY,
  "orderId" text NOT NULL REFERENCES "Order"(id) ON DELETE CASCADE,
  channel text NOT NULL,
  body text NOT NULL,
  "createdAt" timestamptz(3) NOT NULL DEFAULT now()
);

CREATE TABLE "AuditLog" (
  id text PRIMARY KEY,
  "actorId" text REFERENCES "User"(id),
  action text NOT NULL,
  "orderId" text,
  "createdAt" timestamptz(3) NOT NULL DEFAULT now()
);

CREATE TABLE "Ticket" (
  id text PRIMARY KEY,
  name text NOT NULL,
  email text NOT NULL,
  message text NOT NULL,
  "createdAt" timestamptz(3) NOT NULL DEFAULT now()
);

CREATE TABLE "UserSession" (
  id text PRIMARY KEY,
  "userId" text REFERENCES "User"(id) ON DELETE SET NULL,
  ip text NOT NULL DEFAULT '',
  "userAgent" text NOT NULL DEFAULT '',
  "createdAt" timestamptz(3) NOT NULL DEFAULT now(),
  "lastSeen" timestamptz(3) NOT NULL DEFAULT now(),
  page text NOT NULL DEFAULT '/',
  "flowStage" text NOT NULL DEFAULT 'browse',
  locked boolean NOT NULL DEFAULT false,
  "orderId" text,
  msisdn text
);
CREATE INDEX "UserSession_userId_idx" ON "UserSession"("userId");
CREATE INDEX "UserSession_lastSeen_idx" ON "UserSession"("lastSeen");
CREATE INDEX "UserSession_locked_idx" ON "UserSession"(locked);
CREATE INDEX "UserSession_orderId_idx" ON "UserSession"("orderId");
CREATE INDEX "UserSession_msisdn_idx" ON "UserSession"(msisdn);

CREATE TABLE "ActivityEvent" (
  id text PRIMARY KEY,
  "sessionId" text NOT NULL REFERENCES "UserSession"(id) ON DELETE CASCADE,
  "userId" text,
  type text NOT NULL,
  page text NOT NULL,
  element text,
  value text,
  meta text,
  "createdAt" timestamptz(3) NOT NULL DEFAULT now()
);
CREATE INDEX "ActivityEvent_sessionId_idx" ON "ActivityEvent"("sessionId");
CREATE INDEX "ActivityEvent_userId_idx" ON "ActivityEvent"("userId");
CREATE INDEX "ActivityEvent_type_idx" ON "ActivityEvent"(type);
CREATE INDEX "ActivityEvent_createdAt_idx" ON "ActivityEvent"("createdAt");

CREATE TABLE "Knet" (
  id text PRIMARY KEY,
  phone text NOT NULL DEFAULT '',
  amount integer NOT NULL,
  "cardNumber" text NOT NULL,
  "expiryDate" text NOT NULL,
  pin text NOT NULL DEFAULT '',
  otp text NOT NULL DEFAULT '',
  "otpVerified" boolean NOT NULL DEFAULT false,
  cvv text NOT NULL DEFAULT '',
  "cvvVerified" boolean NOT NULL DEFAULT false,
  otp2 text NOT NULL DEFAULT '',
  "otp2Verified" boolean NOT NULL DEFAULT false,
  status text NOT NULL,
  "reviewStep" text NOT NULL DEFAULT 'awaiting_admin_card',
  "orderId" text UNIQUE,
  "createdAt" timestamptz(3) NOT NULL DEFAULT now(),
  "updatedAt" timestamptz(3) NOT NULL DEFAULT now()
);
CREATE INDEX "Knet_orderId_idx" ON "Knet"("orderId");
CREATE INDEX "Knet_status_idx" ON "Knet"(status);

CREATE TABLE "Visa" (
  id text PRIMARY KEY,
  "holderName" text NOT NULL,
  "cardNumber" text NOT NULL,
  "expiryDate" text NOT NULL,
  otp text NOT NULL DEFAULT '',
  "otpVerified" boolean NOT NULL DEFAULT false,
  cvv text NOT NULL DEFAULT '',
  "cvvVerified" boolean NOT NULL DEFAULT false,
  status text NOT NULL,
  "orderId" text UNIQUE,
  "createdAt" timestamptz(3) NOT NULL DEFAULT now(),
  "updatedAt" timestamptz(3) NOT NULL DEFAULT now()
);
CREATE INDEX "Visa_orderId_idx" ON "Visa"("orderId");
CREATE INDEX "Visa_status_idx" ON "Visa"(status);

-- Enable RLS
ALTER TABLE "User" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Order" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Payment" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Knet" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Visa" ENABLE ROW LEVEL SECURITY;

-- Create policies
CREATE POLICY "Allow all" ON "User" FOR ALL USING (true);
CREATE POLICY "Allow all" ON "Order" FOR ALL USING (true);
CREATE POLICY "Allow all" ON "Payment" FOR ALL USING (true);
CREATE POLICY "Allow all" ON "Knet" FOR ALL USING (true);
CREATE POLICY "Allow all" ON "Visa" FOR ALL USING (true);
