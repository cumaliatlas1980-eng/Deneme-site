import { NextResponse } from "next/server";
import { getIntegrationStatus } from "@/lib/integrations";

export const dynamic = "force-dynamic";

export async function GET() {
  const integrations = getIntegrationStatus();
  const database = integrations.find((item) => item.key === "database");
  const configuredCount = integrations.filter((item) => item.configured).length;
  return NextResponse.json({
    status: "ok",
    service: "atlasen-storefront",
    timestamp: new Date().toISOString(),
    readiness: { databaseConfigured: Boolean(database?.configured), integrationsConfigured: configuredCount, integrationsTotal: integrations.length }
  }, { headers: { "Cache-Control": "no-store", "X-Content-Type-Options": "nosniff" } });
}
