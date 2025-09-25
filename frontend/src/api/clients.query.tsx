import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import { clientService } from "./axios";
import type { Client } from "../pages/Clients";

export function getClients() {
  return useQuery({
    queryKey: ["clients"],
    queryFn: async () => {
      const response = await clientService.get("/clients");
      return response.data;
    },
  });
}

export function getClientById(clientId: string) {
  return useQuery({
    queryKey: ["client", clientId],
    queryFn: async () => {
      const response = await clientService.get(`/clients/${clientId}`);
      return response.data;
    },
    enabled: !!clientId,
  });
}

export function createClient() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async (clientData: Client) => {
      const response = await clientService.post("/clients", clientData);
      console.log(response);
      return response.data;
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["clients"] });
    },
  });
}

export function updateClient() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async (clientData: Client) => {
      console.log(clientData)
      const response = await clientService.put(
        `/clients/${clientData.clientId}`,
        clientData
      );
      return response.data;
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["clients"] });
    },
  });
}

export function deleteClient() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async (clientId: string) => {
      const response = await clientService.delete(`/clients/${clientId}`);
      console.log(response);
      return response.data;
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["clients"] });
    },
  });
}

