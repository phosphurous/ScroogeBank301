// based on https://www.robinwieruch.de/react-router-private-routes/

import { useAuthenticated } from "../api/user.query";
import { Navigate, Outlet } from "react-router-dom";

interface ProtectedRouteProps {
  children?: React.ReactNode;
  redirectTo?: string;
}

const ProtectedRoute = ({
  children,
  redirectTo = "/auth",
}: ProtectedRouteProps) => {
  const access_token = sessionStorage.getItem("access_token");
  console.log("access_token:", access_token)
  const { data, isPending, isError } =  useAuthenticated(access_token)

  if (!access_token || isError) {
    return <Navigate to={redirectTo} replace />;
  }

  if (isPending) {
    return <div>Loading...</div>;
  }

  console.log(data)

  return children ? children : <Outlet />;
};

export default ProtectedRoute;
