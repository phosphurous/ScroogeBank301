import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { userService } from "./axios";
import type { AuthCallbackResponse, DisableForm, LoginResponse, LogoutResponse, CreateUserForm, Pagination, User, ResetPasswordForm } from "@/types";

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
    retry: false, // Do not retry on failure
  });
}

export function useCreateUser() {
  return useMutation({
    mutationFn: async (signUpForm: CreateUserForm) => {
      console.log(signUpForm);

      const response = await userService.post(
        `/admin/create`,
        signUpForm
      );
      return response.data;
    },
  });
}

export function useDisableUser() {
  const queryClient = useQueryClient();
  
  return useMutation({
    mutationFn: async (disableForm: DisableForm) => {
      console.log(disableForm);

      const response = await userService.post(
        `/admin/disable`,
        disableForm
      );
      return response.data;
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["users"] });
    },
  });
}

export function useUsers({ page, size, q = "" }: Pagination) {
  const qs = new URLSearchParams({
    page: String(page),
    per_page: String(size),
    q: q ?? ""
  }).toString();

  return useQuery({
    queryKey: ["users", page, size, q],
    queryFn: async () => {
      const response = await userService.get(`admin/usergroup/agent?${qs}`);
      return response.data as { data: User[]; total: number }
    },
  })
}

export function useResetPassword() {
  return useMutation({
    mutationFn: async (resetPasswordForm: ResetPasswordForm) => {
      console.log(resetPasswordForm);

      const response = await userService.post(
        `/unauthenticated/reset`,
        resetPasswordForm
      );
      return response.data;
    },
  });
  
}