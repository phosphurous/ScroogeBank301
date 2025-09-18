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
