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
export type LoginResponse = {
    message:string,
    data: {
        auth_url: string
    } 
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
export type AuthCallbackResponse = {
    message:string,
    data: {
        access_token: string,
        token_type: string,
        expires_in: number,
        refresh_token: string,
    } 
}

export function useAuthenticated(access_token: string | null) {
  return useQuery({
    enabled: !!access_token, // Only run if code is not null/undefined/empty
    queryKey: ["user", "authenticated", access_token],
    queryFn: async () => {
      const response = await userService.get(
        `/authenticated/test`,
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
