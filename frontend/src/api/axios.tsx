import axios, { type AxiosInstance } from "axios";

const join = (base: string, path: string) =>
  `${base.replace(/\/+$/, "")}/${path.replace(/^\/+/, "")}`;

const DEFAULT_BASE = String(import.meta.env.VITE_API_BASE || "");

function makeService(path: string, base?: string): AxiosInstance {
  const instance = axios.create({
    baseURL: join(base ?? DEFAULT_BASE, path),
    headers: { "Content-Type": "application/json" },
    withCredentials: true,
  });
  instance.interceptors.request.use((config) => {
    const token = sessionStorage.getItem("access_token");
    if (token) config.headers.Authorization = `Bearer ${token}`;
    return config;
  });
  return instance;
}

export const userService = makeService(
  String(import.meta.env.VITE_USERS_PATH || "/api/users"),
  String(import.meta.env.VITE_USERS_BASE || "")
);
export const transactionsService = makeService(
  String(import.meta.env.VITE_TRANSACTIONS_PATH || "/api/transactions"),
  String(import.meta.env.VITE_TRANSACTIONS_BASE || "")
);
export const clientService = makeService(
  String(import.meta.env.VITE_CLIENTS_PATH || "/api/clients"),
  String(import.meta.env.VITE_CLIENTS_BASE || "")
);

export const chatbotService = axios.create({
  baseURL: import.meta.env.VITE_CHATBOT_BASE,
  headers: {
    "Content-Type": "application/json",
  },
});