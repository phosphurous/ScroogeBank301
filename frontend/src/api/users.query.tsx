import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import { usersService } from "./axios";  // http://HOST:PORT/api/users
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
      const response = await usersService.get(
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
      const response = await usersService.post("", payload)
      return response.data;
    },
    onSuccess: () => {
      queryClient.invalidateQueries({queryKey: ["users"]})
    }
  })
}