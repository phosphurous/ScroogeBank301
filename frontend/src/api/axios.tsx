import axios, { type AxiosInstance } from "axios";

type AppCfg = {
  API_BASE?: string;
  USERS_PATH?: string;
  TRANSACTIONS_PATH?: string;
  CLIENTS_PATH?: string;
  CHATBOT_PATH?: string;
};

const cfg: AppCfg = (window as any).__APP_CFG__ || {};

const join = (base: string, path: string) =>
  `${base.replace(/\/+$/, "")}/${path.replace(/^\/+/, "")}`;

const API_BASE =
  cfg.API_BASE ??
  String(import.meta.env.VITE_API_BASE || "");

function makeService(path: string): AxiosInstance {
  const instance = axios.create({
    baseURL: join(API_BASE, path),
    headers: { "Content-Type": "application/json" },
  });

  instance.interceptors.request.use(
    (config) => {
      const token = sessionStorage.getItem("access_token");
      if (token) config.headers.Authorization = `Bearer ${token}`;
      return config;
    },
    (error) => Promise.reject(error)
  );

  return instance;
}

export const clientService = makeService(
  cfg.CLIENTS_PATH ?? String(import.meta.env.VITE_CLIENTS_PATH || "/api/clients")
);

export const chatbotService = makeService(
  cfg.CHATBOT_PATH ?? String(import.meta.env.VITE_CHATBOT_PATH || "/api/chatbot")
);

export const userService = makeService(
  cfg.USERS_PATH ?? String(import.meta.env.VITE_USERS_PATH || "/api/users")
);

export const transactionsService = makeService(
  cfg.TRANSACTIONS_PATH ?? String(import.meta.env.VITE_TRANSACTIONS_PATH || "/api/transactions")
);
