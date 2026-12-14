# ATLASEN — Master Brand & Digital Product Brief

**Role:** Source of truth for confirmed brand choices, product direction, storefront rules and planned technical systems. Update this document when the owner makes new decisions.

## 1. Brand definition

ATLASEN is intended to become an independent, Turkey-origin fashion house with an internationally scalable premium fashion and lifestyle identity. It is not a reseller, marketplace storefront or multi-brand boutique. Products should be conceived and developed for ATLASEN and sold under the ATLASEN identity. External production is acceptable during the early stage only while ATLASEN retains agreed design, brand, product-development and intellectual-property control.

Long-term ambition includes an in-house design and product-development team, a controlled supplier/production network, collections, a customer community, digital commerce infrastructure, global sales and (when justified by volume and capital) owned production capability.

## 2. Confirmed creative direction

- Brand signature: **FORM FOLLOWS ATTITUDE.**
- Collection concept: **ATLASEN — ANATOMICAL HEART / THE ART OF CONTRAST.**
- Position: contemporary classic + refined luxury streetwear, with architectural and artistic detail.
- Audience: women and unisex; balanced starting point.
- Palette: earth tones — stone, chalk, espresso, olive, charcoal and deep burgundy. Do not restrict the brand to black and white.
- Design rule: from a distance, pieces look clear, confident and restrained; up close, construction, texture, lining, labels, embroidery and hardware reward attention.
- Products must be comfortable, wearable and practical for ordinary use. Visual impact must not make a garment impractical.
- Do not copy another brand's designs, logos, graphics or signature trade dress. Study principles, then create original ATLASEN work.

## 3. Signature design language

The three-piece capsule **ANATOMICAL HEART / THE ART OF CONTRAST** gives each item a distinct, non-repeating graphic role:

1. **Zip hoodie:** anatomical heart and vessels, star-heart detail, hidden/burgundy lining story, high-neck/double-layer hood, two-way metal zip, ergonomic seam panels and high-density embroidery. Early target: 350–420 GSM.
2. **Heavy tee:** star map and restrained symbols, boxy-relaxed fit. Early target: approximately 230 GSM.
3. **Panel trouser:** architectural seams/panels and small embroidery detail, relaxed wide-leg silhouette. Early target: 300–380 GSM.

These figures are design targets only. They are not production specifications, supplier quotes or verified fabric claims. Final values require fabric sourcing, pattern samples, size grading, wash/shrinkage, pilling, seam-strength and wear testing.

## 4. Product-development standards

Every product should eventually include:
- Product code, collection, category and design revision.
- Technical pack, measurements, tolerances, fit notes and graded size chart.
- Fabric composition, GSM, finishing, lining, trims, care instructions and substantiated country-of-origin data.
- Supplier, sample status, approved sample reference and production batch.
- Quality-control criteria and test evidence.
- Product photos, detail views, fit images and honest availability.
- Version history for design and pattern revisions.

Generated campaign imagery is art direction or a design concept. It is not proof of a manufactured product, exact fit, fabric quality or stock. Clearly label conceptual imagery until physical samples are photographed.

## 5. Storefront and customer experience

The website must feel like a premium fashion store, not a news portal or generic agency landing page.

- Mobile-first, fast, accessible and visually quiet.
- Clear shopping hierarchy: collection, women, unisex, product page, size/fit, materials, delivery/returns and customer support.
- Product cards show useful product information and clear availability.
- Product pages explain silhouette, fabric, GSM, construction, fit, care, size and product story.
- No fake prices, invented reviews, false stock counts, fake urgency or simulated checkout success.
- Wishlist, cart, accounts, loyalty, referral and checkout must appear only after the real backend is implemented.
- Turkish first; architecture should support English and additional locales.
- TRY first, with future multi-currency price books rather than naïve live-FX conversion.

## 6. Commerce platform target

Target architecture: TypeScript + Next.js server rendering, modular monolith, PostgreSQL/Neon, typed validation, secure server-only integrations and a mobile-friendly admin.

Planned modules:
- Products, collections, variants, SKUs, media and price books.
- Inventory, stock movements, reservations and low-stock policies.
- Customers, addresses, consent records and support.
- Orders, order lines, payments, refunds, shipment, tracking and webhook events.
- Authentication, role-based access, MFA for privileged accounts and audit trail.
- Promotions, discount stacking, invitation codes and abuse controls.
- Product authenticity/passport identifiers and serial/batch tracking.
- Finance, margin, tax, shipping cost, cash-flow and operational analytics.
- Admin workflows for catalog, orders, inventory, content, suppliers and returns.
- Multi-language, multi-currency and export-ready operations.

Do not accept card data directly in ATLASEN. Use an approved payment service provider and verify webhook signatures, idempotency and refund states. Provider choice, legal entity details and keys are required before live transactions.

## 7. Designer collaboration / marketplace concept

A future design submission programme should allow an outside designer to submit concept images, a detailed explanation and optional contact details. AI-assisted first review may identify spam, missing information and low-quality/irrelevant submissions, but must not make final IP or commercial decisions without a human reviewer.

- ATLASEN approval is required before a concept proceeds to sampling.
- The contributor must agree to clear written terms before production, use or sale.
- Ownership/licensing, originality warranties, third-party rights, attribution and permitted uses must be explicit and legally reviewed.
- ATLASEN brand identity and logo remain the default customer-facing product identity.
- Optional designer credit/label is a configurable paid service only after the commercial model and disclosure are approved.
- Designer dashboard should show submissions, review state, views, comments, approved cost inputs, sales, fees and earnings.
- Cost models must itemise production, shipping, packaging, warehousing, labour/operations, payment fees, taxes, returns and ATLASEN platform margin.

Example amounts discussed previously (shipping 200 TL, production 500 TL, ATLASEN share 10%, operational commission 5%, sample retail price 1,000 TL) are illustrative assumptions only. They are not approved rates or current costs.

## 8. Invitation and referral concept

After a qualifying order, the proposed customer gift system provides six unique invitation codes: three digital and three surprise physical cards in the package. Initial benefit concept: 15% total recipient benefit split into 10% friend gift + 5% ATLASEN welcome. A separate 15% + 5% = 20% test scenario was also requested.

Before launch, define eligibility, expiry, minimum order, exclusions, stacking, refunds/chargebacks, self-referral, multiple-account abuse, attribution and reporting. Track issued, shared, activated, redeemed, refunded and expired invitations. Never silently alter the split or stacking rules.

## 9. Digital and creative ecosystem

Intended roles:
- **GitHub:** code, migrations and technical documentation source of truth.
- **Vercel:** builds, hosting, preview/production deployments and runtime observability.
- **Neon:** PostgreSQL database and future object storage.
- **Klaviyo:** consent-based lifecycle and campaign messaging.
- **HubSpot:** CRM and support/commercial pipeline where appropriate.
- **PostHog:** privacy-conscious product analytics and funnel measurement.
- **Canva:** brand templates and design operations.
- **Magnific, Creative Claw, Everygen, HeyGen, Higgsfield, ElevenLabs:** creative assets, campaign images/video and voice workflows.
- **Daybreak Defense Factory:** security reviews and vulnerability remediation.

Tool availability in ChatGPT does not mean the public website is connected to that provider. A real integration requires the provider API, server-side credentials, environment configuration, consent/legal review and verification. Never expose credentials to client code or commit them to Git.

## 10. Security, privacy and quality

- Keep secrets server-side; never return environment values from health/status endpoints.
- Validate and normalise untrusted input; rate-limit public forms and authentication endpoints.
- Use least-privilege roles, MFA for admins, secure sessions, CSRF protection where relevant and audit sensitive operations.
- Verify webhook signatures and process events idempotently.
- Obtain and record marketing consent; implement unsubscribe and privacy requests.
- Minimise analytics data and avoid sensitive personal data in events.
- Add automated build/type checks, dependency review, security scans, backups and restore tests.
- Do not deploy destructive database changes without a tested migration and explicit approval for the target database.
- Legal pages, return policy, seller identity, tax and consumer disclosures must use verified company details and receive legal review before live selling.

## 11. Delivery sequence

1. Premium storefront and collection discovery.
2. Product-concept pages and design system.
3. Product catalogue schema, variants, sizes, pricing and inventory.
4. Secure customer account, admin roles and order workflow.
5. Payment, shipping, email and returns integrations.
6. Legal/compliance and operational readiness.
7. Designer submission and review marketplace.
8. Referral/invitation programme and customer club.
9. Creative production pipeline and localised/global storefront.
10. Security, performance, observability, backup and scale tests.

## 12. Current implementation notes

- Next.js storefront is hosted in Vercel project `atlasen-studio`, source repository `cumaliatlas1980-eng/Deneme-site`.
- Homepage has been redesigned around ATLASEN's earth-tone fashion-house direction and generated campaign imagery.
- Collection 001 catalogue and concept detail routes are in source.
- Product imagery and descriptive specs are concept-stage content, not a promise of final production.
- Real customer accounts, live inventory, cart/checkout, payments, shipping, legal/company disclosures and designer marketplace are not yet complete.
- Existing integration dashboard reports configuration readiness only; it does not prove a third-party API is authenticated or operational.

**Engineering principle:** Build the smallest real, secure, verifiable version of each module. Avoid decorative mockups that imply functionality which does not exist.
