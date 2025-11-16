import axios from "axios";

/* ***************** SERVICES ******************** */
export const clientService = axios.create({
  baseURL: import.meta.env.VITE_CLIENT_SERVICE,
  headers: {
    "Content-Type": "application/json",
  },
});

export const chatbotService = axios.create({
  baseURL: import.meta.env.VITE_CHATBOT_SERVICE,
  headers: {
    "Content-Type": "application/json",
  },
});

export const userService = axios.create({
  baseURL: import.meta.env.VITE_USER_SERVICE,
  headers: {
    "Content-Type": "application/json",
  },
});

export const transactionsService = axios.create({
  baseURL: import.meta.env.VITE_TRANSACTIONS_SERVICE,
  headers: {
    "Content-Type": "application/json",
  },
});
/* ***************** SERVICES ******************** */


const services = [clientService, chatbotService, userService, transactionsService]

services.forEach(service => {
  // Use an interceptor to dynamically set the header
  service.interceptors.request.use(
    (config) => {
      const accessToken = sessionStorage.getItem("access_token");
      if (accessToken) {
        config.headers.Authorization = `Bearer ${accessToken}`;
      }
      return config;
    },
    (error) => {
      return Promise.reject(error);
    }
  );
})
