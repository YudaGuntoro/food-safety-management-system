import SignInPage from "@/food-safety/SignInPage";
import { Metadata } from "next";

export const metadata: Metadata = {
  title: "Sign In",
  description: "Food Safety Management System sign in",
};

export const dynamic = "force-dynamic";
export const revalidate = 0;

export default function SignIn() {
  return <SignInPage />;
}
