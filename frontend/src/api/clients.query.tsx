import { useQuery } from "@tanstack/react-query";
import { clientService } from "./axios";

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
      console.log(response.data)
      return response.data;
    },
    enabled: !!clientId,
  });
}
