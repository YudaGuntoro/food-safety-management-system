const roleAllowedPaths: Partial<Record<string, Set<string>>> = {
  OPERATOR: new Set(["/", "/fsms", "/documents", "/monitoring", "/sanitation", "/allergens", "/training"]),
  TECHNICIAN: new Set(["/", "/fsms", "/documents", "/monitoring", "/sanitation", "/allergens", "/laboratory", "/capa", "/training"]),
};

export function normalizePathname(pathname?: string | null) {
  const path = pathname || "/";
  return path !== "/" ? path.replace(/\/+$/, "") : path;
}

export function canAccessPathForRole(role: string | null | undefined, pathname?: string | null) {
  const allowedPaths = role ? roleAllowedPaths[role] : null;
  if (!allowedPaths) {
    return true;
  }

  return allowedPaths.has(normalizePathname(pathname));
}
