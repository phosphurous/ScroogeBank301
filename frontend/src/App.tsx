import { Routes, Route } from "react-router-dom";
import Auth from "./pages/Auth";
import ClientsPage from "./pages/Clients";
import BackendTest from "./components/BackendTest";
import PageNotFound from "./pages/PageNotFound";
import Navbar from "./nav/Navbar";
import CreateClientPage from "./pages/CreateClient";
import ClientPage from "./pages/Client";

function App() {
  return (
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
        <Route path="/clients/create" element={<CreateClientPage />} />
        <Route path="*" element={<PageNotFound />} />
      </Routes>
    </div>
  );
}

export default App;
