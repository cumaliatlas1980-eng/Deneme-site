import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "ATLASEN — Form Follows Attitude",
  description: "Contemporary forms. Considered essentials. Discover the ATLASEN collection.",
  alternates: { canonical: "/" },
  metadataBase: new URL("https://atlasen-studio.vercel.app"),
  openGraph: {
    title: "ATLASEN — Form Follows Attitude",
    description: "A study in form, movement and modern expression.",
    type: "website"
  }
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="tr"><body>{children}</body></html>;
}