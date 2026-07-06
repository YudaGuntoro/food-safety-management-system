import MyTasksPage from "@/food-safety/MyTasksPage";
import { Metadata } from "next";

export const metadata: Metadata = {
  title: "My Task | Food Safety Management System",
  description: "Assigned maintenance work orders",
};

export default function MyTasks() {
  return <MyTasksPage />;
}
