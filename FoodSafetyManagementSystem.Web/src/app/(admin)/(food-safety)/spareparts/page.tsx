"use client";

import { EntityPage } from "@/food-safety/EntityPage";
import { sparepartConfig } from "@/food-safety/entity-config";

export default function Spareparts() {
  return <EntityPage config={sparepartConfig} />;
}
