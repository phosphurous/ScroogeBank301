import { useAuth } from "@/context/AuthContext";
import { useEffect } from "react";
import { useNavigate } from "react-router-dom";

export default function MainPage() {
  const { hasRole, isAuthenticated } = useAuth();
  const navigate = useNavigate();

  useEffect(() => {
    if (!isAuthenticated) {
      return;
    }

    if (hasRole(["admin", "superadmin"])) {
      // Use replace: true to prevent the user from being able to go back to this page
      navigate("/users", { replace: true });
    } else if (hasRole(["agent"])) {
      navigate("/clients", { replace: true });
    }

    // If the user has other roles (or no roles that match the conditions),
    // they stay on the current page
  }, [isAuthenticated, hasRole, navigate]); // Reruns only when user data, hasRole function, or navigate changes

  return <></>;
}
