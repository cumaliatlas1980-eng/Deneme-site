import type { Metadata } from "next";
import CatalogClient from "./catalog-client";

export const metadata: Metadata = {
  title: "Collection 001",
  description: "ATLASEN ilk koleksiyonu: kadın ve unisex giyim için özgün tasarım çalışmaları."
};

export default function CollectionPage() {
  return <CatalogClient />;
}
