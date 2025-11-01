import { Navigate, Outlet, useParams } from "react-router-dom"
import { useAuth } from "./AuthContext"


export const RequireRole = ({
    roles,
    redirectTo = "/",
    children,
}: {
    roles: Array<"superadmin" | "admin" | "agent">;
    redirectTo?: string;
    children?: React.ReactNode;
}) => {
    const {isAuthenticated, user} = useAuth();
    if(!isAuthenticated) {
        return <Navigate to="/auth" replace/>
    }

    if(!user || !roles.includes(user.role)) {
        return <Navigate to={redirectTo} replace />
    }

    return children ? <>{children}</> : <Outlet />;
}