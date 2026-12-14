import { getIntegrationStatus } from "@/lib/integrations";

export const metadata = { title: "Integration architecture — ATLASEN Studio" };

export default function IntegrationsPage() {
  const integrations = getIntegrationStatus();
  return (
    <main style={{ minHeight: "100vh", background: "#eeece5", color: "#20211e", padding: "56px max(6vw, 24px)", fontFamily: "Arial, sans-serif" }}>
      <a href="/" style={{ fontSize: 11, letterSpacing: ".16em", textDecoration: "none", color: "inherit" }}>← ATLASEN</a>
      <p style={{ marginTop: 70, fontSize: 10, letterSpacing: ".2em" }}>ATLASEN STUDIO / SYSTEMS</p>
      <h1 style={{ fontSize: "clamp(42px, 7vw, 76px)", fontWeight: 400, letterSpacing: "-.06em", maxWidth: 760, lineHeight: 1.02 }}>One brand.<br/><i>Connected operations.</i></h1>
      <p style={{ maxWidth: 620, lineHeight: 1.8, color: "#66675f", fontSize: 14 }}>The systems behind the ATLASEN experience. Provider credentials are checked on the server; secret values are never displayed.</p>
      <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit,minmax(250px,1fr))", gap: 12, marginTop: 55 }}>
        {integrations.map((item) => <article key={item.key} style={{ border: "1px solid rgba(32,33,30,.2)", padding: 22, minHeight: 150, display: "flex", flexDirection: "column", justifyContent: "space-between" }}><div><div style={{ fontSize: 16, fontWeight: 600 }}>{item.name}</div><p style={{ color: "#73746d", fontSize: 12, lineHeight: 1.6 }}>{item.purpose}</p></div><div style={{ fontSize: 9, letterSpacing: ".14em", color: item.enabled ? "#3e6a4a" : "#8b6b43" }}>{item.enabled ? "CONFIGURED / ENABLED" : item.configured ? "CONFIGURED / DISABLED" : "AWAITING SERVER CONFIGURATION"}</div></article>)}
      </div>
      <p style={{ marginTop: 45, fontSize: 11, color: "#73746d", lineHeight: 1.7 }}>Creative production platforms such as Canva, Magnific, Everygen, Creative Claw, HeyGen, Higgsfield and ElevenLabs are operated through approved studio workflows. They are not exposed as public storefront credentials.</p>
    </main>
  );
}
