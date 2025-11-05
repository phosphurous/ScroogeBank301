import {
  useQuery,
  useMutation,
  useQueryClient,
  QueryClient,
} from "@tanstack/react-query";
import { clientService } from "./axios";
import type { Client } from "@/types";
import type { Pagination } from "@/types";

export function getClients({ page, size, q }: Pagination) {
  return useQuery({
    queryKey: ["clients", page, size, q],
    queryFn: async () => {
      const response = await clientService.get(
        `/clients?page=${page}&size=${size}&q=${q}`
      );
      return response.data;
    },
    staleTime: 30000,
  });
}

async function fetchClientAccounts(
  clientId: string,
  { page, size }: Pagination
) {
  const response = await clientService.get(
    `/clients/${clientId}/accounts?page=${page}&size=${size}`
  );
  return response.data;
}

export function getClientAccounts(
  clientId: string,
  { page, size, q }: Pagination
) {
  return useQuery({
    queryKey: ["accounts", clientId, page, size, q],
    queryFn: async () => fetchClientAccounts(clientId, { page, size, q }),
  });
}

async function fetchClientById(clientId: string) {
  const response = await clientService.get(`/clients/${clientId}`);
  return response.data;
}

export function getClientById(clientId: string) {
  return useQuery({
    queryKey: ["client", clientId],
    queryFn: async () => fetchClientById(clientId),
    enabled: !!clientId,
  });
}

export async function usePrefetchClientPage(
  queryClient: QueryClient,
  clientId: string,
  pagination: Pagination
) {
  await queryClient.prefetchQuery({
    queryKey: ["client", clientId],
    queryFn: async () => fetchClientById(clientId),
  });

  await queryClient.prefetchQuery({
    queryKey: ["accounts", clientId],
    queryFn: async () => fetchClientAccounts(clientId, pagination),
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
      console.log(clientData);
      const response = await clientService.put(
        `/clients/${clientData.clientId}`,
        clientData
      );
      return response.data;
    },
    onSuccess: (_, clientData) => {
      queryClient.invalidateQueries({ queryKey: ["clients"] });
      queryClient.invalidateQueries({
        queryKey: ["client", clientData.clientId],
      });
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

export function createAccount() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async ({
      clientId,
      payload,
    }: {
      clientId: string;
      payload: any;
    }) => {
      const res = await clientService.post(
        `/clients/${clientId}/accounts`,
        payload
      );
      return res.data;
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["clients"] });
    },
  });
}

export function deleteAccount(clientId: string) {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: async (accountId: string) => {
      const response = await clientService.delete(`/accounts/${accountId}`);
      console.log(response);
      return response.data;
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["accounts", clientId] });
    },
  });
}
