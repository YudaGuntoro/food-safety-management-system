import QmsPortalPage from "@/qms/QmsPortalPage";
import { moduleMeta } from "@/qms/data";
import { notFound } from "next/navigation";

export function generateStaticParams() {
  return Object.keys(moduleMeta).map((module) => ({ module }));
}

export async function generateMetadata({ params }: { params: Promise<{ module: string }> }) {
  const { module } = await params;
  const meta = moduleMeta[module];
  return { title: meta?.title || "Food Safety Management System" };
}

export default async function ModulePage({ params }: { params: Promise<{ module: string }> }) {
  const { module } = await params;
  if (!moduleMeta[module]) notFound();
  return <QmsPortalPage module={module} />;
}
