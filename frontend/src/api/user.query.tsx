import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { userService } from "./axios";
import type { AuthCallbackResponse, DisableForm, LoginResponse, LogoutResponse, CreateUserForm, Pagination } from "@/types";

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

export function useLogin() {
  return useQuery<LoginResponse>({
    queryKey: ["user", "login"],
    queryFn: async () => {
      const response = await userService.get(
        `/unauthenticated/login`
      );
      return response.data;
    },
  });
}

export function useLogout() {
  return useQuery<LogoutResponse>({
    queryKey: ["user", "logout"],
    queryFn: async () => {
      const response = await userService.get(
        `/unauthenticated/logout`
      );
      return response.data;
    },
  });
}

export function useAuthCallback(code: string | null) {
  return useQuery<AuthCallbackResponse>({
    enabled: !!code, // Only run if code is not null/undefined/empty
    queryKey: ["user", "callback", code],
    queryFn: async () => {
      const response = await userService.get(
        `/unauthenticated/auth/callback?code=${code}`
      );
      return response.data;
    },
  });
}

export function useAuthenticated(access_token: string | null) {
  return useQuery({
    enabled: !!access_token,
    queryKey: ["user", "authenticated", access_token],
    queryFn: async () =>
      (
        await userService.get(`/authenticated`, {
          headers: { Authorization: `Bearer ${access_token}` },
        })
      ).data,
    staleTime: 60_000,
    retry: (count, err: any) => {
      const status = err?.response?.status;
      return !(status === 401 || status === 403) && count < 2;
    },
    retry: false, // Do not retry on failure
  });
}

export function useCreateUser() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: async (signUpForm: CreateUserForm) => {
      const response = await userService.post("/admin/create", signUpForm);
      return response.data;
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["users"] })
    },
    onError: (error: any) => {
      console.error("Create failed",
        error?.response?.status,
        error?.response?.data,
        error?.response?.headers
      );
    }
  });
}

export function useDisableUser() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: async (disableForm: DisableForm) => {
      const response = await userService.post(`/admin/disable`, disableForm);
      console.log(response);
      return response.data;
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["users"] });
    }
  });
}

export function getUsers({ page, size, q }: Pagination) {
  return useQuery({
    queryKey: ["users", page, size, q],
    queryFn: async () => {
      const response = await userService.get(
        `/admin/usergroup/admin?page=${page}&size=${size}&q=${q}`
      );
      return response.data;
    },
  });
}
