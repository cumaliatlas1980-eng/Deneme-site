-- ATLASEN commerce core schema
-- This migration is prepared for review. It is NOT applied to Neon automatically.
-- Monetary values are integer minor units (TRY kuruş, EUR cents, etc.).
-- Store all timestamps as timestamptz and all persisted instants in UTC.

BEGIN;

DO $$ BEGIN
  CREATE TYPE product_status AS ENUM ('draft', 'concept', 'review', 'active', 'archived');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN
  CREATE TYPE merchandise_category AS ENUM ('women', 'men', 'unisex', 'accessories', 'lifestyle');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN
  CREATE TYPE order_status AS ENUM ('pending_payment', 'paid', 'processing', 'partially_shipped', 'shipped', 'delivered', 'cancelled', 'refunded', 'partially_refunded');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN
  CREATE TYPE payment_status AS ENUM ('created', 'pending', 'authorized', 'captured', 'failed', 'cancelled', 'partially_refunded', 'refunded');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN
  CREATE TYPE shipment_status AS ENUM ('label_created', 'ready_for_pickup', 'in_transit', 'out_for_delivery', 'delivered', 'exception', 'returned', 'cancelled');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN
  CREATE TYPE admin_role AS ENUM ('owner', 'admin', 'catalog_manager', 'fulfillment', 'support', 'finance', 'read_only');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN
  CREATE TYPE submission_status AS ENUM ('submitted', 'ai_screening', 'needs_information', 'human_review', 'rejected', 'approved_for_sampling', 'sampling', 'approved_for_production', 'published', 'withdrawn');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

CREATE TABLE IF NOT EXISTS admin_users (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  auth_subject text NOT NULL UNIQUE,
  email_normalized text NOT NULL UNIQUE,
  display_name text NOT NULL,
  role admin_role NOT NULL DEFAULT 'read_only',
  is_active boolean NOT NULL DEFAULT true,
  mfa_enforced boolean NOT NULL DEFAULT true,
  last_login_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS collections (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  slug text NOT NULL UNIQUE,
  collection_code text NOT NULL UNIQUE,
  name text NOT NULL,
  description text,
  status product_status NOT NULL DEFAULT 'draft',
  season_label text,
  sort_order integer NOT NULL DEFAULT 0,
  published_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS products (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  collection_id uuid REFERENCES collections(id) ON DELETE SET NULL,
  slug text NOT NULL UNIQUE,
  product_code text NOT NULL UNIQUE,
  name text NOT NULL,
  subtitle text,
  description text,
  category merchandise_category NOT NULL,
  status product_status NOT NULL DEFAULT 'concept',
  fit_description text,
  fabric_composition text,
  gsm_target_min integer CHECK (gsm_target_min IS NULL OR gsm_target_min > 0),
  gsm_target_max integer CHECK (gsm_target_max IS NULL OR (gsm_target_max > 0 AND (gsm_target_min IS NULL OR gsm_target_max >= gsm_target_min))),
  care_instructions text,
  origin_country_code char(2),
  is_concept_only boolean NOT NULL DEFAULT true,
  published_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS product_media (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  product_id uuid NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  media_url text NOT NULL,
  alt_text text NOT NULL,
  media_kind text NOT NULL DEFAULT 'image' CHECK (media_kind IN ('image', 'video', 'model_view', 'detail')),
  is_concept_art boolean NOT NULL DEFAULT true,
  sort_order integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS product_variants (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  product_id uuid NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
  sku text NOT NULL UNIQUE,
  size_label text NOT NULL,
  color_name text NOT NULL,
  color_code text,
  option_values jsonb NOT NULL DEFAULT '{}'::jsonb,
  barcode text UNIQUE,
  weight_grams integer CHECK (weight_grams IS NULL OR weight_grams > 0),
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS product_prices (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  variant_id uuid NOT NULL REFERENCES product_variants(id) ON DELETE CASCADE,
  currency char(3) NOT NULL CHECK (currency ~ '^[A-Z]{3}$'),
  amount_minor bigint NOT NULL CHECK (amount_minor >= 0),
  compare_at_minor bigint CHECK (compare_at_minor IS NULL OR compare_at_minor >= amount_minor),
  valid_from timestamptz NOT NULL DEFAULT now(),
  valid_until timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (valid_until IS NULL OR valid_until > valid_from)
);
CREATE INDEX IF NOT EXISTS product_prices_lookup_idx ON product_prices(variant_id, currency, valid_from DESC);

CREATE TABLE IF NOT EXISTS inventory_locations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE,
  name text NOT NULL,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS inventory_balances (
  variant_id uuid NOT NULL REFERENCES product_variants(id) ON DELETE RESTRICT,
  location_id uuid NOT NULL REFERENCES inventory_locations(id) ON DELETE RESTRICT,
  on_hand integer NOT NULL DEFAULT 0 CHECK (on_hand >= 0),
  reserved integer NOT NULL DEFAULT 0 CHECK (reserved >= 0 AND reserved <= on_hand),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (variant_id, location_id)
);

CREATE TABLE IF NOT EXISTS inventory_movements (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  variant_id uuid NOT NULL REFERENCES product_variants(id) ON DELETE RESTRICT,
  location_id uuid NOT NULL REFERENCES inventory_locations(id) ON DELETE RESTRICT,
  quantity_delta integer NOT NULL CHECK (quantity_delta <> 0),
  movement_type text NOT NULL CHECK (movement_type IN ('receipt', 'sale', 'reservation', 'release', 'return', 'damage', 'adjustment', 'transfer_in', 'transfer_out')),
  reference_type text,
  reference_id uuid,
  idempotency_key text UNIQUE,
  note text,
  created_by uuid REFERENCES admin_users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS inventory_movements_variant_date_idx ON inventory_movements(variant_id, created_at DESC);

CREATE TABLE IF NOT EXISTS inventory_reservations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  variant_id uuid NOT NULL REFERENCES product_variants(id) ON DELETE RESTRICT,
  location_id uuid NOT NULL REFERENCES inventory_locations(id) ON DELETE RESTRICT,
  order_id uuid,
  quantity integer NOT NULL CHECK (quantity > 0),
  status text NOT NULL CHECK (status IN ('active', 'committed', 'released', 'expired')),
  expires_at timestamptz NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS inventory_reservations_expiry_idx ON inventory_reservations(status, expires_at);

CREATE TABLE IF NOT EXISTS customers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email_normalized text NOT NULL UNIQUE,
  email_display text NOT NULL,
  full_name text,
  phone_e164 text,
  preferred_locale text NOT NULL DEFAULT 'tr-TR',
  preferred_currency char(3) NOT NULL DEFAULT 'TRY' CHECK (preferred_currency ~ '^[A-Z]{3}$'),
  email_verified_at timestamptz,
  disabled_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS customer_addresses (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id uuid NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
  address_type text NOT NULL CHECK (address_type IN ('shipping', 'billing')),
  recipient_name text NOT NULL,
  phone_e164 text,
  country_code char(2) NOT NULL,
  city text NOT NULL,
  district text,
  postal_code text,
  address_line_1 text NOT NULL,
  address_line_2 text,
  company_name text,
  tax_office text,
  tax_number text,
  is_default boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS customer_addresses_customer_idx ON customer_addresses(customer_id);

CREATE TABLE IF NOT EXISTS orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_number text NOT NULL UNIQUE,
  customer_id uuid REFERENCES customers(id) ON DELETE SET NULL,
  customer_email text NOT NULL,
  status order_status NOT NULL DEFAULT 'pending_payment',
  currency char(3) NOT NULL CHECK (currency ~ '^[A-Z]{3}$'),
  subtotal_minor bigint NOT NULL CHECK (subtotal_minor >= 0),
  discount_minor bigint NOT NULL DEFAULT 0 CHECK (discount_minor >= 0),
  shipping_minor bigint NOT NULL DEFAULT 0 CHECK (shipping_minor >= 0),
  tax_minor bigint NOT NULL DEFAULT 0 CHECK (tax_minor >= 0),
  total_minor bigint NOT NULL CHECK (total_minor >= 0),
  shipping_address_snapshot jsonb NOT NULL,
  billing_address_snapshot jsonb,
  customer_note text,
  source text NOT NULL DEFAULT 'storefront' CHECK (source IN ('storefront', 'admin', 'marketplace')),
  placed_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (total_minor = subtotal_minor - discount_minor + shipping_minor + tax_minor)
);
CREATE INDEX IF NOT EXISTS orders_customer_date_idx ON orders(customer_id, placed_at DESC);
CREATE INDEX IF NOT EXISTS orders_status_date_idx ON orders(status, placed_at DESC);

DO $ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'inventory_reservations_order_fk') THEN
    ALTER TABLE inventory_reservations
      ADD CONSTRAINT inventory_reservations_order_fk
      FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE SET NULL;
  END IF;
END $;

CREATE TABLE IF NOT EXISTS order_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid NOT NULL REFERENCES orders(id) ON DELETE RESTRICT,
  product_id uuid REFERENCES products(id) ON DELETE SET NULL,
  variant_id uuid REFERENCES product_variants(id) ON DELETE SET NULL,
  sku_snapshot text NOT NULL,
  product_name_snapshot text NOT NULL,
  variant_snapshot jsonb NOT NULL DEFAULT '{}'::jsonb,
  quantity integer NOT NULL CHECK (quantity > 0),
  unit_amount_minor bigint NOT NULL CHECK (unit_amount_minor >= 0),
  discount_minor bigint NOT NULL DEFAULT 0 CHECK (discount_minor >= 0),
  line_total_minor bigint NOT NULL CHECK (line_total_minor >= 0),
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (line_total_minor = (unit_amount_minor * quantity) - discount_minor)
);

CREATE TABLE IF NOT EXISTS order_status_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid NOT NULL REFERENCES orders(id) ON DELETE RESTRICT,
  from_status order_status,
  to_status order_status NOT NULL,
  note text,
  actor_admin_id uuid REFERENCES admin_users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS order_status_events_order_idx ON order_status_events(order_id, created_at);

CREATE TABLE IF NOT EXISTS payments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid NOT NULL REFERENCES orders(id) ON DELETE RESTRICT,
  provider text NOT NULL,
  provider_payment_id text,
  status payment_status NOT NULL DEFAULT 'created',
  amount_minor bigint NOT NULL CHECK (amount_minor > 0),
  currency char(3) NOT NULL CHECK (currency ~ '^[A-Z]{3}$'),
  idempotency_key text NOT NULL UNIQUE,
  captured_at timestamptz,
  refunded_minor bigint NOT NULL DEFAULT 0 CHECK (refunded_minor >= 0 AND refunded_minor <= amount_minor),
  provider_payload_redacted jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(provider, provider_payment_id)
);

CREATE TABLE IF NOT EXISTS refunds (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  payment_id uuid NOT NULL REFERENCES payments(id) ON DELETE RESTRICT,
  order_id uuid NOT NULL REFERENCES orders(id) ON DELETE RESTRICT,
  provider_refund_id text,
  idempotency_key text NOT NULL UNIQUE,
  amount_minor bigint NOT NULL CHECK (amount_minor > 0),
  currency char(3) NOT NULL CHECK (currency ~ '^[A-Z]{3}
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid NOT NULL REFERENCES orders(id) ON DELETE RESTRICT,
  provider text NOT NULL,
  provider_shipment_id text,
  tracking_number text,
  tracking_url text,
  status shipment_status NOT NULL DEFAULT 'label_created',
  shipped_at timestamptz,
  delivered_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(provider, provider_shipment_id)
);

CREATE TABLE IF NOT EXISTS shipment_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  shipment_id uuid NOT NULL REFERENCES shipments(id) ON DELETE RESTRICT,
  provider_event_id text,
  event_code text NOT NULL,
  event_description text,
  occurred_at timestamptz,
  received_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(shipment_id, provider_event_id)
);
CREATE INDEX IF NOT EXISTS shipment_events_shipment_date_idx ON shipment_events(shipment_id, received_at DESC);

CREATE TABLE IF NOT EXISTS provider_webhook_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  provider text NOT NULL,
  provider_event_id text NOT NULL,
  event_type text NOT NULL,
  signature_verified boolean NOT NULL DEFAULT false,
  payload_redacted jsonb NOT NULL,
  processing_status text NOT NULL DEFAULT 'received' CHECK (processing_status IN ('received', 'processing', 'processed', 'failed', 'ignored')),
  processing_error text,
  received_at timestamptz NOT NULL DEFAULT now(),
  processed_at timestamptz,
  UNIQUE(provider, provider_event_id)
);
CREATE INDEX IF NOT EXISTS provider_webhook_pending_idx ON provider_webhook_events(processing_status, received_at);

CREATE TABLE IF NOT EXISTS promotion_codes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code_normalized text NOT NULL UNIQUE,
  description text,
  discount_type text NOT NULL CHECK (discount_type IN ('percentage', 'fixed_amount', 'free_shipping')),
  discount_value integer NOT NULL CHECK (discount_value > 0),
  currency char(3) CHECK (currency IS NULL OR currency ~ '^[A-Z]{3}$'),
  minimum_subtotal_minor bigint NOT NULL DEFAULT 0 CHECK (minimum_subtotal_minor >= 0),
  max_redemptions integer CHECK (max_redemptions IS NULL OR max_redemptions > 0),
  redeemed_count integer NOT NULL DEFAULT 0 CHECK (redeemed_count >= 0),
  starts_at timestamptz,
  ends_at timestamptz,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (ends_at IS NULL OR starts_at IS NULL OR ends_at > starts_at),
  CHECK (discount_type <> 'percentage' OR discount_value <= 100)
);

CREATE TABLE IF NOT EXISTS invitation_codes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  issuer_customer_id uuid REFERENCES customers(id) ON DELETE SET NULL,
  code_normalized text NOT NULL UNIQUE,
  benefit_percent smallint NOT NULL CHECK (benefit_percent BETWEEN 0 AND 100),
  friend_gift_percent smallint NOT NULL CHECK (friend_gift_percent BETWEEN 0 AND 100),
  atlasen_welcome_percent smallint NOT NULL CHECK (atlasen_welcome_percent BETWEEN 0 AND 100),
  status text NOT NULL DEFAULT 'issued' CHECK (status IN ('issued', 'shared', 'activated', 'redeemed', 'refunded', 'expired', 'disabled')),
  max_uses integer NOT NULL DEFAULT 1 CHECK (max_uses > 0),
  use_count integer NOT NULL DEFAULT 0 CHECK (use_count >= 0 AND use_count <= max_uses),
  expires_at timestamptz,
  redeemed_order_id uuid REFERENCES orders(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (benefit_percent = friend_gift_percent + atlasen_welcome_percent)
);
CREATE INDEX IF NOT EXISTS invitation_codes_issuer_idx ON invitation_codes(issuer_customer_id, created_at DESC);

CREATE TABLE IF NOT EXISTS designer_submissions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  submission_code text NOT NULL UNIQUE,
  designer_name text,
  contact_email text NOT NULL,
  contact_phone text,
  title text NOT NULL,
  description text NOT NULL,
  category merchandise_category NOT NULL,
  reference_assets jsonb NOT NULL DEFAULT '[]'::jsonb,
  ai_screening_status text NOT NULL DEFAULT 'pending' CHECK (ai_screening_status IN ('pending', 'passed', 'needs_information', 'flagged', 'failed')),
  ai_screening_score numeric(5,2) CHECK (ai_screening_score IS NULL OR ai_screening_score BETWEEN 0 AND 100),
  ai_screening_notes text,
  human_review_status submission_status NOT NULL DEFAULT 'submitted',
  rights_agreement_version text,
  rights_agreement_accepted_at timestamptz,
  proposed_retail_minor bigint CHECK (proposed_retail_minor IS NULL OR proposed_retail_minor >= 0),
  currency char(3) NOT NULL DEFAULT 'TRY' CHECK (currency ~ '^[A-Z]{3}$'),
  reviewed_by uuid REFERENCES admin_users(id) ON DELETE SET NULL,
  reviewed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS designer_submissions_review_idx ON designer_submissions(human_review_status, created_at DESC);

CREATE TABLE IF NOT EXISTS designer_submission_costs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  submission_id uuid NOT NULL REFERENCES designer_submissions(id) ON DELETE CASCADE,
  cost_type text NOT NULL CHECK (cost_type IN ('production', 'shipping', 'packaging', 'warehouse', 'labour', 'payment_fee', 'tax', 'marketing', 'atlasen_share', 'other')),
  description text NOT NULL,
  amount_minor bigint NOT NULL CHECK (amount_minor >= 0),
  currency char(3) NOT NULL CHECK (currency ~ '^[A-Z]{3}$'),
  approved_by uuid REFERENCES admin_users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS designer_earnings_ledger (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  submission_id uuid NOT NULL REFERENCES designer_submissions(id) ON DELETE RESTRICT,
  order_item_id uuid REFERENCES order_items(id) ON DELETE SET NULL,
  entry_type text NOT NULL CHECK (entry_type IN ('sale_accrual', 'refund_reversal', 'manual_adjustment', 'payout')),
  amount_minor bigint NOT NULL,
  currency char(3) NOT NULL CHECK (currency ~ '^[A-Z]{3}
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  variant_id uuid NOT NULL REFERENCES product_variants(id) ON DELETE RESTRICT,
  serial_number text NOT NULL UNIQUE,
  production_batch text,
  country_of_origin char(2),
  manufacture_date date,
  issued_at timestamptz NOT NULL DEFAULT now(),
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'revoked', 'replaced'))
);
CREATE INDEX IF NOT EXISTS product_passports_variant_idx ON product_passports(variant_id);

CREATE TABLE IF NOT EXISTS customer_consents (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id uuid REFERENCES customers(id) ON DELETE CASCADE,
  email_normalized text,
  consent_type text NOT NULL CHECK (consent_type IN ('marketing_email', 'marketing_sms', 'analytics', 'personalization')),
  is_granted boolean NOT NULL,
  consent_source text NOT NULL,
  policy_version text NOT NULL,
  recorded_at timestamptz NOT NULL DEFAULT now(),
  ip_address_hash text,
  user_agent_hash text,
  CHECK (customer_id IS NOT NULL OR email_normalized IS NOT NULL)
);
CREATE INDEX IF NOT EXISTS customer_consents_subject_idx ON customer_consents(customer_id, consent_type, recorded_at DESC);

CREATE TABLE IF NOT EXISTS admin_audit_log (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_admin_id uuid REFERENCES admin_users(id) ON DELETE SET NULL,
  action text NOT NULL,
  resource_type text NOT NULL,
  resource_id uuid,
  request_id text,
  before_redacted jsonb,
  after_redacted jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS admin_audit_resource_idx ON admin_audit_log(resource_type, resource_id, created_at DESC);

CREATE OR REPLACE FUNCTION atlasen_set_updated_at()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

DO $$ DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY[
    'admin_users','collections','products','product_variants','inventory_balances',
    'inventory_reservations','customers','customer_addresses','orders','payments',
    'shipments','designer_submissions'
  ] LOOP
    EXECUTE format('DROP TRIGGER IF EXISTS %I ON %I', 'set_updated_at', t);
    EXECUTE format('CREATE TRIGGER %I BEFORE UPDATE ON %I FOR EACH ROW EXECUTE FUNCTION atlasen_set_updated_at()', 'set_updated_at', t);
  END LOOP;
END $$;

COMMIT;
),
  status text NOT NULL CHECK (status IN ('pending', 'succeeded', 'failed', 'cancelled')),
  reason text,
  processed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(provider_refund_id)
);
CREATE INDEX IF NOT EXISTS refunds_order_idx ON refunds(order_id, created_at DESC);

CREATE TABLE IF NOT EXISTS shipments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid NOT NULL REFERENCES orders(id) ON DELETE RESTRICT,
  provider text NOT NULL,
  provider_shipment_id text,
  tracking_number text,
  tracking_url text,
  status shipment_status NOT NULL DEFAULT 'label_created',
  shipped_at timestamptz,
  delivered_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(provider, provider_shipment_id)
);

CREATE TABLE IF NOT EXISTS provider_webhook_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  provider text NOT NULL,
  provider_event_id text NOT NULL,
  event_type text NOT NULL,
  signature_verified boolean NOT NULL DEFAULT false,
  payload_redacted jsonb NOT NULL,
  processing_status text NOT NULL DEFAULT 'received' CHECK (processing_status IN ('received', 'processing', 'processed', 'failed', 'ignored')),
  processing_error text,
  received_at timestamptz NOT NULL DEFAULT now(),
  processed_at timestamptz,
  UNIQUE(provider, provider_event_id)
);
CREATE INDEX IF NOT EXISTS provider_webhook_pending_idx ON provider_webhook_events(processing_status, received_at);

CREATE TABLE IF NOT EXISTS promotion_codes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code_normalized text NOT NULL UNIQUE,
  description text,
  discount_type text NOT NULL CHECK (discount_type IN ('percentage', 'fixed_amount', 'free_shipping')),
  discount_value integer NOT NULL CHECK (discount_value > 0),
  currency char(3) CHECK (currency IS NULL OR currency ~ '^[A-Z]{3}$'),
  minimum_subtotal_minor bigint NOT NULL DEFAULT 0 CHECK (minimum_subtotal_minor >= 0),
  max_redemptions integer CHECK (max_redemptions IS NULL OR max_redemptions > 0),
  redeemed_count integer NOT NULL DEFAULT 0 CHECK (redeemed_count >= 0),
  starts_at timestamptz,
  ends_at timestamptz,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (ends_at IS NULL OR starts_at IS NULL OR ends_at > starts_at),
  CHECK (discount_type <> 'percentage' OR discount_value <= 100)
);

CREATE TABLE IF NOT EXISTS invitation_codes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  issuer_customer_id uuid REFERENCES customers(id) ON DELETE SET NULL,
  code_normalized text NOT NULL UNIQUE,
  benefit_percent smallint NOT NULL CHECK (benefit_percent BETWEEN 0 AND 100),
  friend_gift_percent smallint NOT NULL CHECK (friend_gift_percent BETWEEN 0 AND 100),
  atlasen_welcome_percent smallint NOT NULL CHECK (atlasen_welcome_percent BETWEEN 0 AND 100),
  status text NOT NULL DEFAULT 'issued' CHECK (status IN ('issued', 'shared', 'activated', 'redeemed', 'refunded', 'expired', 'disabled')),
  max_uses integer NOT NULL DEFAULT 1 CHECK (max_uses > 0),
  use_count integer NOT NULL DEFAULT 0 CHECK (use_count >= 0 AND use_count <= max_uses),
  expires_at timestamptz,
  redeemed_order_id uuid REFERENCES orders(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (benefit_percent = friend_gift_percent + atlasen_welcome_percent)
);
CREATE INDEX IF NOT EXISTS invitation_codes_issuer_idx ON invitation_codes(issuer_customer_id, created_at DESC);

CREATE TABLE IF NOT EXISTS designer_submissions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  submission_code text NOT NULL UNIQUE,
  designer_name text,
  contact_email text NOT NULL,
  contact_phone text,
  title text NOT NULL,
  description text NOT NULL,
  category merchandise_category NOT NULL,
  reference_assets jsonb NOT NULL DEFAULT '[]'::jsonb,
  ai_screening_status text NOT NULL DEFAULT 'pending' CHECK (ai_screening_status IN ('pending', 'passed', 'needs_information', 'flagged', 'failed')),
  ai_screening_score numeric(5,2) CHECK (ai_screening_score IS NULL OR ai_screening_score BETWEEN 0 AND 100),
  ai_screening_notes text,
  human_review_status submission_status NOT NULL DEFAULT 'submitted',
  rights_agreement_version text,
  rights_agreement_accepted_at timestamptz,
  proposed_retail_minor bigint CHECK (proposed_retail_minor IS NULL OR proposed_retail_minor >= 0),
  currency char(3) NOT NULL DEFAULT 'TRY' CHECK (currency ~ '^[A-Z]{3}$'),
  reviewed_by uuid REFERENCES admin_users(id) ON DELETE SET NULL,
  reviewed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS designer_submissions_review_idx ON designer_submissions(human_review_status, created_at DESC);

CREATE TABLE IF NOT EXISTS designer_submission_costs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  submission_id uuid NOT NULL REFERENCES designer_submissions(id) ON DELETE CASCADE,
  cost_type text NOT NULL CHECK (cost_type IN ('production', 'shipping', 'packaging', 'warehouse', 'labour', 'payment_fee', 'tax', 'marketing', 'atlasen_share', 'other')),
  description text NOT NULL,
  amount_minor bigint NOT NULL CHECK (amount_minor >= 0),
  currency char(3) NOT NULL CHECK (currency ~ '^[A-Z]{3}$'),
  approved_by uuid REFERENCES admin_users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS product_passports (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  variant_id uuid NOT NULL REFERENCES product_variants(id) ON DELETE RESTRICT,
  serial_number text NOT NULL UNIQUE,
  production_batch text,
  country_of_origin char(2),
  manufacture_date date,
  issued_at timestamptz NOT NULL DEFAULT now(),
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'revoked', 'replaced'))
);
CREATE INDEX IF NOT EXISTS product_passports_variant_idx ON product_passports(variant_id);

CREATE TABLE IF NOT EXISTS customer_consents (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id uuid REFERENCES customers(id) ON DELETE CASCADE,
  email_normalized text,
  consent_type text NOT NULL CHECK (consent_type IN ('marketing_email', 'marketing_sms', 'analytics', 'personalization')),
  is_granted boolean NOT NULL,
  consent_source text NOT NULL,
  policy_version text NOT NULL,
  recorded_at timestamptz NOT NULL DEFAULT now(),
  ip_address_hash text,
  user_agent_hash text,
  CHECK (customer_id IS NOT NULL OR email_normalized IS NOT NULL)
);
CREATE INDEX IF NOT EXISTS customer_consents_subject_idx ON customer_consents(customer_id, consent_type, recorded_at DESC);

CREATE TABLE IF NOT EXISTS admin_audit_log (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_admin_id uuid REFERENCES admin_users(id) ON DELETE SET NULL,
  action text NOT NULL,
  resource_type text NOT NULL,
  resource_id uuid,
  request_id text,
  before_redacted jsonb,
  after_redacted jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS admin_audit_resource_idx ON admin_audit_log(resource_type, resource_id, created_at DESC);

CREATE OR REPLACE FUNCTION atlasen_set_updated_at()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

DO $$ DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY[
    'admin_users','collections','products','product_variants','inventory_balances',
    'inventory_reservations','customers','customer_addresses','orders','payments',
    'shipments','designer_submissions'
  ] LOOP
    EXECUTE format('DROP TRIGGER IF EXISTS %I ON %I', 'set_updated_at', t);
    EXECUTE format('CREATE TRIGGER %I BEFORE UPDATE ON %I FOR EACH ROW EXECUTE FUNCTION atlasen_set_updated_at()', 'set_updated_at', t);
  END LOOP;
END $$;

COMMIT;
),
  reference_key text NOT NULL UNIQUE,
  available_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS designer_earnings_submission_idx ON designer_earnings_ledger(submission_id, created_at DESC);

CREATE TABLE IF NOT EXISTS product_passports (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  variant_id uuid NOT NULL REFERENCES product_variants(id) ON DELETE RESTRICT,
  serial_number text NOT NULL UNIQUE,
  production_batch text,
  country_of_origin char(2),
  manufacture_date date,
  issued_at timestamptz NOT NULL DEFAULT now(),
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'revoked', 'replaced'))
);
CREATE INDEX IF NOT EXISTS product_passports_variant_idx ON product_passports(variant_id);

CREATE TABLE IF NOT EXISTS customer_consents (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id uuid REFERENCES customers(id) ON DELETE CASCADE,
  email_normalized text,
  consent_type text NOT NULL CHECK (consent_type IN ('marketing_email', 'marketing_sms', 'analytics', 'personalization')),
  is_granted boolean NOT NULL,
  consent_source text NOT NULL,
  policy_version text NOT NULL,
  recorded_at timestamptz NOT NULL DEFAULT now(),
  ip_address_hash text,
  user_agent_hash text,
  CHECK (customer_id IS NOT NULL OR email_normalized IS NOT NULL)
);
CREATE INDEX IF NOT EXISTS customer_consents_subject_idx ON customer_consents(customer_id, consent_type, recorded_at DESC);

CREATE TABLE IF NOT EXISTS admin_audit_log (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_admin_id uuid REFERENCES admin_users(id) ON DELETE SET NULL,
  action text NOT NULL,
  resource_type text NOT NULL,
  resource_id uuid,
  request_id text,
  before_redacted jsonb,
  after_redacted jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS admin_audit_resource_idx ON admin_audit_log(resource_type, resource_id, created_at DESC);

CREATE OR REPLACE FUNCTION atlasen_set_updated_at()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

DO $$ DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY[
    'admin_users','collections','products','product_variants','inventory_balances',
    'inventory_reservations','customers','customer_addresses','orders','payments',
    'shipments','designer_submissions'
  ] LOOP
    EXECUTE format('DROP TRIGGER IF EXISTS %I ON %I', 'set_updated_at', t);
    EXECUTE format('CREATE TRIGGER %I BEFORE UPDATE ON %I FOR EACH ROW EXECUTE FUNCTION atlasen_set_updated_at()', 'set_updated_at', t);
  END LOOP;
END $$;

COMMIT;
),
  status text NOT NULL CHECK (status IN ('pending', 'succeeded', 'failed', 'cancelled')),
  reason text,
  processed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(provider_refund_id)
);
CREATE INDEX IF NOT EXISTS refunds_order_idx ON refunds(order_id, created_at DESC);

CREATE TABLE IF NOT EXISTS shipments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid NOT NULL REFERENCES orders(id) ON DELETE RESTRICT,
  provider text NOT NULL,
  provider_shipment_id text,
  tracking_number text,
  tracking_url text,
  status shipment_status NOT NULL DEFAULT 'label_created',
  shipped_at timestamptz,
  delivered_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(provider, provider_shipment_id)
);

CREATE TABLE IF NOT EXISTS provider_webhook_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  provider text NOT NULL,
  provider_event_id text NOT NULL,
  event_type text NOT NULL,
  signature_verified boolean NOT NULL DEFAULT false,
  payload_redacted jsonb NOT NULL,
  processing_status text NOT NULL DEFAULT 'received' CHECK (processing_status IN ('received', 'processing', 'processed', 'failed', 'ignored')),
  processing_error text,
  received_at timestamptz NOT NULL DEFAULT now(),
  processed_at timestamptz,
  UNIQUE(provider, provider_event_id)
);
CREATE INDEX IF NOT EXISTS provider_webhook_pending_idx ON provider_webhook_events(processing_status, received_at);

CREATE TABLE IF NOT EXISTS promotion_codes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code_normalized text NOT NULL UNIQUE,
  description text,
  discount_type text NOT NULL CHECK (discount_type IN ('percentage', 'fixed_amount', 'free_shipping')),
  discount_value integer NOT NULL CHECK (discount_value > 0),
  currency char(3) CHECK (currency IS NULL OR currency ~ '^[A-Z]{3}$'),
  minimum_subtotal_minor bigint NOT NULL DEFAULT 0 CHECK (minimum_subtotal_minor >= 0),
  max_redemptions integer CHECK (max_redemptions IS NULL OR max_redemptions > 0),
  redeemed_count integer NOT NULL DEFAULT 0 CHECK (redeemed_count >= 0),
  starts_at timestamptz,
  ends_at timestamptz,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (ends_at IS NULL OR starts_at IS NULL OR ends_at > starts_at),
  CHECK (discount_type <> 'percentage' OR discount_value <= 100)
);

CREATE TABLE IF NOT EXISTS invitation_codes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  issuer_customer_id uuid REFERENCES customers(id) ON DELETE SET NULL,
  code_normalized text NOT NULL UNIQUE,
  benefit_percent smallint NOT NULL CHECK (benefit_percent BETWEEN 0 AND 100),
  friend_gift_percent smallint NOT NULL CHECK (friend_gift_percent BETWEEN 0 AND 100),
  atlasen_welcome_percent smallint NOT NULL CHECK (atlasen_welcome_percent BETWEEN 0 AND 100),
  status text NOT NULL DEFAULT 'issued' CHECK (status IN ('issued', 'shared', 'activated', 'redeemed', 'refunded', 'expired', 'disabled')),
  max_uses integer NOT NULL DEFAULT 1 CHECK (max_uses > 0),
  use_count integer NOT NULL DEFAULT 0 CHECK (use_count >= 0 AND use_count <= max_uses),
  expires_at timestamptz,
  redeemed_order_id uuid REFERENCES orders(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (benefit_percent = friend_gift_percent + atlasen_welcome_percent)
);
CREATE INDEX IF NOT EXISTS invitation_codes_issuer_idx ON invitation_codes(issuer_customer_id, created_at DESC);

CREATE TABLE IF NOT EXISTS designer_submissions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  submission_code text NOT NULL UNIQUE,
  designer_name text,
  contact_email text NOT NULL,
  contact_phone text,
  title text NOT NULL,
  description text NOT NULL,
  category merchandise_category NOT NULL,
  reference_assets jsonb NOT NULL DEFAULT '[]'::jsonb,
  ai_screening_status text NOT NULL DEFAULT 'pending' CHECK (ai_screening_status IN ('pending', 'passed', 'needs_information', 'flagged', 'failed')),
  ai_screening_score numeric(5,2) CHECK (ai_screening_score IS NULL OR ai_screening_score BETWEEN 0 AND 100),
  ai_screening_notes text,
  human_review_status submission_status NOT NULL DEFAULT 'submitted',
  rights_agreement_version text,
  rights_agreement_accepted_at timestamptz,
  proposed_retail_minor bigint CHECK (proposed_retail_minor IS NULL OR proposed_retail_minor >= 0),
  currency char(3) NOT NULL DEFAULT 'TRY' CHECK (currency ~ '^[A-Z]{3}$'),
  reviewed_by uuid REFERENCES admin_users(id) ON DELETE SET NULL,
  reviewed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS designer_submissions_review_idx ON designer_submissions(human_review_status, created_at DESC);

CREATE TABLE IF NOT EXISTS designer_submission_costs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  submission_id uuid NOT NULL REFERENCES designer_submissions(id) ON DELETE CASCADE,
  cost_type text NOT NULL CHECK (cost_type IN ('production', 'shipping', 'packaging', 'warehouse', 'labour', 'payment_fee', 'tax', 'marketing', 'atlasen_share', 'other')),
  description text NOT NULL,
  amount_minor bigint NOT NULL CHECK (amount_minor >= 0),
  currency char(3) NOT NULL CHECK (currency ~ '^[A-Z]{3}$'),
  approved_by uuid REFERENCES admin_users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS product_passports (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  variant_id uuid NOT NULL REFERENCES product_variants(id) ON DELETE RESTRICT,
  serial_number text NOT NULL UNIQUE,
  production_batch text,
  country_of_origin char(2),
  manufacture_date date,
  issued_at timestamptz NOT NULL DEFAULT now(),
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'revoked', 'replaced'))
);
CREATE INDEX IF NOT EXISTS product_passports_variant_idx ON product_passports(variant_id);

CREATE TABLE IF NOT EXISTS customer_consents (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id uuid REFERENCES customers(id) ON DELETE CASCADE,
  email_normalized text,
  consent_type text NOT NULL CHECK (consent_type IN ('marketing_email', 'marketing_sms', 'analytics', 'personalization')),
  is_granted boolean NOT NULL,
  consent_source text NOT NULL,
  policy_version text NOT NULL,
  recorded_at timestamptz NOT NULL DEFAULT now(),
  ip_address_hash text,
  user_agent_hash text,
  CHECK (customer_id IS NOT NULL OR email_normalized IS NOT NULL)
);
CREATE INDEX IF NOT EXISTS customer_consents_subject_idx ON customer_consents(customer_id, consent_type, recorded_at DESC);

CREATE TABLE IF NOT EXISTS admin_audit_log (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_admin_id uuid REFERENCES admin_users(id) ON DELETE SET NULL,
  action text NOT NULL,
  resource_type text NOT NULL,
  resource_id uuid,
  request_id text,
  before_redacted jsonb,
  after_redacted jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS admin_audit_resource_idx ON admin_audit_log(resource_type, resource_id, created_at DESC);

CREATE OR REPLACE FUNCTION atlasen_set_updated_at()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

DO $$ DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY[
    'admin_users','collections','products','product_variants','inventory_balances',
    'inventory_reservations','customers','customer_addresses','orders','payments',
    'shipments','designer_submissions'
  ] LOOP
    EXECUTE format('DROP TRIGGER IF EXISTS %I ON %I', 'set_updated_at', t);
    EXECUTE format('CREATE TRIGGER %I BEFORE UPDATE ON %I FOR EACH ROW EXECUTE FUNCTION atlasen_set_updated_at()', 'set_updated_at', t);
  END LOOP;
END $$;

COMMIT;
