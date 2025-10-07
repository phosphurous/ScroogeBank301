import { useQuery } from "@tanstack/react-query";
import { userService } from "./axios";

export function useHealthCheck() {
  return useQuery({
    queryKey: ["user", "health"],
    queryFn: async () => {
      const response = await userService.get(
        `/health`
      );
      return response.data;
    },
  });
}