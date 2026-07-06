"use client";

import { EntityPage } from "@/food-safety/EntityPage";
import { userConfig } from "@/food-safety/entity-config";

export default function Users() {
  return <EntityPage config={userConfig} />;
}
