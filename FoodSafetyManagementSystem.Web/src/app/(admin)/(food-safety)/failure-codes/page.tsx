"use client";

import { EntityPage } from "@/food-safety/EntityPage";
import { failureCodeConfig } from "@/food-safety/entity-config";

export default function FailureCodes() {
  return <EntityPage config={failureCodeConfig} />;
}
