import { useMutation, useQuery } from "@tanstack/react-query";
import { userService } from "./axios";
import type { AuthCallbackResponse, DisableForm, LoginResponse, LogoutResponse, CreateUserForm } from "@/types";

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
    queryKey: ["user", "authenticated", access_token],
    queryFn: async () => {
      if (!access_token) {
        throw new Error("No access token provided"); 
      }
      const response = await userService.get(
        `/authenticated`,
        {
          headers: {
            Authorization: `Bearer ${access_token}`,
          },
        }
      );
      return response.data;
    },
  });
}

export function useCreateUser(access_token: string | null) {
  return useMutation({
    mutationFn: async (signUpForm: CreateUserForm) => {
      console.log(signUpForm);

      if (!access_token) {
        throw new Error("No access token provided"); 
      }
      const response = await userService.post(
        `/admin/create`,
        signUpForm,
        {
          headers: {
            Authorization: `Bearer ${access_token}`,
          },
        }
      );
      return response.data;
    },
  });
}

export function useDisableUser(access_token: string | null) {
  return useMutation({
    mutationFn: async (disableForm: DisableForm) => {
      console.log(disableForm);

      if (!access_token) {
        throw new Error("No access token provided"); 
      }
      const response = await userService.post(
        `/admin/disable`,
        disableForm,
        {
          headers: {
            Authorization: `Bearer ${access_token}`,
          },
        }
      );
      return response.data;
    },
  });
}
