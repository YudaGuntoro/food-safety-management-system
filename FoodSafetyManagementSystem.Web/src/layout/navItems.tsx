import React from "react";
import {
  AlertIcon,
  BoxCubeIcon,
  CheckCircleIcon,
  DocsIcon,
  GridIcon,
  GroupIcon,
} from "../icons/index";

export type NavSubItem = {
  name: string;
  path: string;
  pro?: boolean;
  new?: boolean;
};

export type NavItem = {
  name: string;
  icon: React.ReactNode;
  path?: string;
  subItems?: NavSubItem[];
};

export const navItems: NavItem[] = [
  { icon: <GridIcon />, name: "Command Center", path: "/" },
  { icon: <CheckCircleIcon />, name: "FSMS Suite", path: "/fsms" },
  {
    icon: <CheckCircleIcon />,
    name: "Food Safety Operations",
    subItems: [
      { name: "HACCP Study", path: "/haccp" },
      { name: "CCP / OPRP Monitoring", path: "/monitoring" },
      { name: "Traceability", path: "/traceability" },
      { name: "Recall & Mock Recall", path: "/recall" },
    ],
  },
  {
    icon: <BoxCubeIcon />,
    name: "PRP & Product Assurance",
    subItems: [
      { name: "Sanitation, CIP & EMP", path: "/sanitation" },
      { name: "Allergen & Label Control", path: "/allergens" },
      { name: "Laboratory & Release", path: "/laboratory" },
      { name: "Supplier & Food Fraud", path: "/suppliers" },
    ],
  },
  {
    icon: <AlertIcon />,
    name: "Quality & Improvement",
    subItems: [
      { name: "Risk Register", path: "/risks" },
      { name: "Audit Management", path: "/audits" },
      { name: "NCR / CAR / CAPA", path: "/capa" },
      { name: "Customer Complaints", path: "/complaints" },
    ],
  },
  {
    icon: <DocsIcon />,
    name: "Management System",
    subItems: [
      { name: "Document Control", path: "/documents" },
      { name: "Training & Competency", path: "/training" },
      { name: "Objectives & KPI", path: "/objectives" },
      { name: "Organization Toolkit", path: "/organization" },
      { name: "Standards Checklist", path: "/standards" },
    ],
  },
  { icon: <GroupIcon />, name: "Users & Roles", path: "/users" },
];
