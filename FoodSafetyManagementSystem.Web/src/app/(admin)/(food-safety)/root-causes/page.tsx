"use client";

import { EntityPage } from "@/food-safety/EntityPage";
import { rootCauseConfig } from "@/food-safety/entity-config";

export default function RootCauses() {
  return <EntityPage config={rootCauseConfig} />;
}
