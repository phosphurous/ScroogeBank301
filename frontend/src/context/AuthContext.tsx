import { useAuthenticated } from "../api/user.query";
import { useState, useEffect, useContext, createContext, useMemo } from "react";
import { type User, type UserRole } from "@/types";

// TO DO: add user role
interface AuthContextType {
  accessToken: string | null;
  refreshToken: string | null;
  isAuthenticated: boolean;
  isLoading: boolean;
  user: User | null;
  hasRole: (roles: UserRole[]) => boolean;
  setAuthStatus: (authData: {
    accessToken: string | null;
    refreshToken: string | null;
  }) => void;
  logout: () => void;
}

// --- 1. Define the Auth Context ---
const AuthContext = createContext<AuthContextType>({
  accessToken: null,
  refreshToken: null,
  isAuthenticated: false,
  isLoading: true,
  user: null,
  hasRole: () => false,
  setAuthStatus: () => {},
  logout: () => {},
});

// Custom hook to use the auth context
export const useAuth = () => useContext(AuthContext);

// --- 2. Define the Provider Component ---
// This component manages the state and provides update methods.
export const AuthProvider = ({ children }: { children: React.ReactNode }) => {
  // Initialize state from sessionStorage on component mount
  const [accessToken, setAccessToken] = useState(
    () => sessionStorage.getItem("access_token") || null
  );
  const [refreshToken, setRefreshToken] = useState(
    () => sessionStorage.getItem("refresh_token") || null
  );

  const isAuthenticated = !!accessToken;
  const {
    data: me,
    isError,
    isLoading,
  } = useAuthenticated(accessToken ?? null); // Validate token with user service
  console.log(me);

  // Function called during the login process to update global state and storage
  const setAuthStatus: AuthContextType["setAuthStatus"] = (authData) => {
    if (authData.accessToken && authData.refreshToken) {
      // Set Session Storage
      sessionStorage.setItem("access_token", authData.accessToken);
      sessionStorage.setItem("refresh_token", authData.refreshToken);

      // Set React State (triggers re-render)
      setAccessToken(authData.accessToken);
      setRefreshToken(authData.refreshToken);
    } else {
      logout();
    }
  };

  const logout = () => {
    // Clear Session Storage
    sessionStorage.removeItem("access_token");
    sessionStorage.removeItem("refresh_token");

    // Clear React State (triggers re-render)
    setAccessToken(null);
    setRefreshToken(null);
  };

  // You might want to run a validation check on refresh or startup
  useEffect(() => {
    if (accessToken && isError) {
      console.warn("Token validation failed on mount, logging out.");
      logout();
    }
  }, [accessToken, isError]);

  const user: User | null = useMemo(() => {
    if (!me) return null;
    return {
      user_id: me.data.username,
      roles: me.data.groups,
      email: me.data.attributes.email,
    };
  }, [me]);

  function hasRole(requiredRoles: UserRole[]) {
    if (!user || !user.roles || user.roles.length === 0) {
      return false;
    }

    requiredRoles.forEach((requiredRole) => {
      if (user.roles.includes(requiredRole)) {
        return true
      }
    });
    return false
  }

  const contextValue = {
    accessToken,
    refreshToken,
    isLoading,
    isAuthenticated: isAuthenticated && !isError && !isLoading, // Final auth status
    user,
    hasRole,
    setAuthStatus,
    logout,
  };

  // Prevent rendering protected components until validation is complete
  if (isLoading) {
    return (
      <div className="p-8 text-center text-indigo-500">
        Loading user session...
      </div>
    );
  }

  return (
    <AuthContext.Provider value={contextValue}>{children}</AuthContext.Provider>
  );
};
