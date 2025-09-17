import { Routes, Route } from "react-router-dom";
import Auth from "./pages/Auth";
import ClientsPage from "./pages/Clients";
import BackendTest from "./components/BackendTest";
import PageNotFound from "./pages/PageNotFound";
import Navbar from "./nav/Navbar";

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
        <Route path="*" element={<PageNotFound />} />
      </Routes>
    </div>
  );
}

export default App;
