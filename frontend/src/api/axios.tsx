import axios from "axios";

export const clientService = axios.create({
  baseURL: import.meta.env.VITE_CLIENT_SERVICE,
  headers: {
    "Content-Type": "application/json",
  },
});

// Use an interceptor to dynamically set the header
clientService.interceptors.request.use(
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

export const chatbotService = axios.create({
  baseURL: import.meta.env.VITE_CHATBOT_SERVICE,
  headers: {
    "Content-Type": "application/json",
  },
});

// Use an interceptor to dynamically set the header
chatbotService.interceptors.request.use(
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

export const userService = axios.create({
  baseURL: import.meta.env.VITE_USER_SERVICE,
  headers: {
    "Content-Type": "application/json",
  },
});

// Use an interceptor to dynamically set the header
userService.interceptors.request.use(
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
