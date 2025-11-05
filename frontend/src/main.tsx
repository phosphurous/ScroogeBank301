import { StrictMode } from "react";
import { createRoot } from "react-dom/client";
import { BrowserRouter } from "react-router-dom";
import "./index.css";

async function init() {
  try {
    const res = await fetch("/config.json", { cache: "no-store" });
    (window as any).__APP_CFG__ = await res.json();
  } catch {
    (window as any).__APP_CFG__ = {};
  }

  const { default: App } = await import("./App");

  createRoot(document.getElementById("root")!).render(
  <StrictMode>
    <BrowserRouter>
      <App />
    </BrowserRouter>
  </StrictMode>
);

}

init();