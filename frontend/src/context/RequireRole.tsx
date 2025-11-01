import { Navigate, Outlet } from "react-router-dom"
import { useAuth } from "./AuthContext"
import type { UserRole } from "@/types";


export const RequireRole = ({
    roles,
    redirectTo = "/",
}: {
    roles: UserRole[];
    redirectTo?: string;
    children?: React.ReactNode;
}) => {
    const {isAuthenticated, user, hasRole } = useAuth();

    if(!isAuthenticated) {
        return <Navigate to="/auth" replace/>
    }

    if(!user || !hasRole(roles)) {
        return <Navigate to={redirectTo} replace />
    }

    return <Outlet />;
}