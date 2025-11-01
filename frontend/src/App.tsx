import { Routes, Route } from "react-router-dom";
import { ReactQueryDevtools } from "@tanstack/react-query-devtools";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { Toaster } from "react-hot-toast";

import AuthPage from "./pages/AuthPage";
import ClientsPage from "./pages/ClientsPage";
import PageNotFoundPage from "./pages/PageNotFoundPage";
import Navbar from "./nav/Navbar";
import CreateClientPage from "./pages/CreateClientPage";
import ClientPage from "./pages/ClientPage";
import UsersPage from "./pages/UsersPage";
import Chatbot from "./components/Chatbot";

import EditClientPage from "./pages/EditClientPage";
import CreateAccountPage from "./pages/CreateAccountPage";
import AccountPage from "./pages/AccountPage";
import AuthRedirectPage from "./pages/AuthRedirectPage";
import CreateUserPage from "./pages/CreateUserPage";
import AuthenticatedPage from "./pages/[Sample]AuthenticatedPage";
import { ProtectedRoute, ProtectedComponent } from "./context/ProtectedRoute";
import { AuthProvider } from "./context/AuthContext";
import { RequireRole } from "./context/Authz";

const queryClient = new QueryClient();

function App() {
  return (
    <QueryClientProvider client={queryClient}>
      <AuthProvider>
        <ReactQueryDevtools />
        <Toaster />
        <ProtectedComponent>
          <Navbar />
          <Chatbot />
        </ProtectedComponent>
        <div className="w-screen h-dvh">
          <Routes>
            <Route path="/auth/callback" element={<AuthRedirectPage />} />
            <Route path="/auth" element={<AuthPage />} />
            <Route path="/authenticated" element={<AuthenticatedPage />} />
            <Route element={<ProtectedRoute />}>
              <Route
                path="/"
                element={
                  <>
                    <p>konnichiwa</p>
                  </>
                }
              />
              <Route path="/clients" element={<ClientsPage />} />
              <Route path="/clients/:clientId" element={<ClientPage />} />
              <Route
                path="/clients/:clientId/accounts/create"
                element={<CreateAccountPage />}
              />
              <Route
                path="/clients/:clientId/accounts/:accountId"
                element={<AccountPage />}
              />
              <Route
                path="/clients/:clientId/edit"
                element={<EditClientPage />}
              />
              <Route path="/clients/create" element={<CreateClientPage />} />

              <Route element={<RequireRole roles={["admin", "superadmin"]} />}>
                <Route path="/users" element={<UsersPage />} />
                <Route path="/users/create" element={<CreateUserPage />} />
              </Route>

            </Route>
            <Route path="*" element={<PageNotFoundPage />} />
          </Routes>
        </div>
      </AuthProvider>
    </QueryClientProvider>
  );
}

export default App;
