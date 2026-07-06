"use client";

import { EntityPage } from "@/food-safety/EntityPage";
import { assetConfig } from "@/food-safety/entity-config";

export default function Assets() {
  return <EntityPage config={assetConfig} />;
}
