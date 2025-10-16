// based on https://www.robinwieruch.de/react-router-private-routes/

import { Navigate, Outlet } from "react-router-dom";
import { useAuth } from "./AuthContext";

interface ProtectedRouteProps {
  children?: React.ReactNode;
  redirectTo?: string;
}

// A wrapper for <Route> that redirects to the login page
export const ProtectedRoute = ({
  children,
  redirectTo = "/auth",
}: ProtectedRouteProps) => {
  const { isAuthenticated, isLoading } = useAuth();

  if (isLoading) {
    // If the AuthProvider hasn't finished checking the token, render a loading state or nothing
    return <div className="p-8 text-center text-indigo-500">Authenticating...</div>; 
  }

  if (isAuthenticated) {
    return children ? children : <Outlet />;
  }

  return <Navigate to={redirectTo} replace />;
};

interface ProtectedComponentProps {
  children?: React.ReactNode;
}

// A wrapper for components that should only be visible when authenticated
export const ProtectedComponent = ({ children }: ProtectedComponentProps) => {
  const { isAuthenticated } = useAuth();

  if (isAuthenticated) {
    return children;
  }

  return <></>;
};
