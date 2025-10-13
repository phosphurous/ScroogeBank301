import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import { userService } from "./axios";  // http://HOST:PORT/api/users
import type { Pagination } from "@/types";

export type CreateUserInput = {
  firstName: string;
  lastName: string;
  email: string;
  role: "admin" | "agent";
}

export function getUsers({page, size, q}: Pagination) {
  return useQuery({
    queryKey: ["users", page, size, q],
    queryFn: async () => {
      const response = await userService.get(
        `?page=${page}&size=${size}${q ? `&q=${encodeURIComponent(q)}` : ""}`
      );
      return response.data;
    }
  })
}

export function createUser() {
  const queryClient = useQueryClient()

  return useMutation({
    mutationFn: async (payload: CreateUserInput) => {
      const response = await userService.post("", payload)
      return response.data;
    },
    onSuccess: () => {
      queryClient.invalidateQueries({queryKey: ["users"]})
    }
  })
}