import type { Metadata } from "next";
import QmsPortalPage from "@/qms/QmsPortalPage";

export const metadata: Metadata = {
  description: "Integrated quality and food safety management system",
};

export default function Ecommerce() {
  return <QmsPortalPage module="dashboard" />;
}
