import type { Metadata } from "next";
import CatalogClient from "./catalog-client";
import type { CollectionCategory } from "@/lib/catalog";

export const metadata: Metadata = {
  title: "Collection 001",
  description: "ATLASEN ilk koleksiyonu: kadın ve unisex giyim için özgün tasarım çalışmaları."
};

type Props = {
  searchParams: Promise<{ category?: string }>;
};

export default async function CollectionPage({ searchParams }: Props) {
  const params = await searchParams;
  const category = params.category === "women" || params.category === "unisex"
    ? params.category as CollectionCategory
    : "all";

  return <CatalogClient initialCategory={category} />;
}
