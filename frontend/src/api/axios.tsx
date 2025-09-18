import axios from "axios";

export const clientService = axios.create({
  baseURL: "http://" + import.meta.env.CLIENT_SERVICE,
  headers: {
    "Content-Type": "application/json",
  },
});