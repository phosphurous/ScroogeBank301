import axios from "axios";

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
})
  

export const userService = axios.create({
  baseURL: import.meta.env.VITE_USER_SERVICE,
  headers: {
    "Content-Type": "application/json",
  },
});