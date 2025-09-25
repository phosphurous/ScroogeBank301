import { Routes, Route } from "react-router-dom";
import Auth from "./pages/Auth";
import ClientsPage from "./pages/Clients";
import BackendTest from "./components/BackendTest";
import PageNotFound from "./pages/PageNotFound";
import Navbar from "./nav/Navbar";
import CreateClientPage from "./pages/CreateClient";
import ClientPage from "./pages/ViewClientDetails";
import UsersPage from "./pages/Users";
import Chatbot from "./components/Chatbot";

import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import EditClientPage from "./pages/EditClient";
import { ReactQueryDevtools } from "@tanstack/react-query-devtools";
import CreateAccountPage from "./pages/CreateAccount";
import AccountPage from "./pages/ViewAccountDetails";

const queryClient = new QueryClient();

function App() {
  return (
    <QueryClientProvider client={queryClient}>
      <ReactQueryDevtools />
      <div className="w-screen h-dvh">
        <Navbar />
        <Routes>
          <Route
            path="/"
            element={
              <>
                <p>frontend</p>
                <BackendTest />
              </>
            }
          />
          <Route path="/auth" element={<Auth />} />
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
          <Route path="/clients/:clientId/edit" element={<EditClientPage />} />
          <Route path="/clients/create" element={<CreateClientPage />} />
          <Route path="/users" element={<UsersPage />} />
          <Route path="*" element={<PageNotFound />} />
        </Routes>
        <Chatbot />
      </div>
    </QueryClientProvider>
  );
}

export default App;
