import { useQuery, useMutation } from "@tanstack/react-query"
import { transactionsService } from "./axios"
import type { Transaction, Pagination } from "@/types";

// getByClient(): /client/{clientId}
export function useTransactionsByClient(
    clientId: string,
    { page, size, q = "" }: Pagination
) {
    const qs = new URLSearchParams({
        page: String(page),
        size: String(size),
        q: q ?? ""
    }).toString();

    return useQuery({
        queryKey: ["transactions", { clientId, page, size, q }],
        queryFn: async () => {
            const res = await transactionsService.get(`/client/${clientId}?${qs}`)
            return res.data as Transaction[]
        },
        enabled: !!clientId
    })
}

// getAll: /
export function useTransactions({ page, size, q = "" }: Pagination) {
    const qs = new URLSearchParams({
        page: String(page),
        size: String(size),
        q: q ?? ""
    }).toString();

    return useQuery({
        queryKey: ["transactions", { page, size, q }],
        queryFn: async () => {
            const res = await transactionsService.get(`?${qs}`)
            return res.data as Transaction[]
        }
    })
}

// getByClientAccount(): /client/{clientId}/account/{accountId}
export function useTransactionsByClientAndAccount(
    clientId: string,
    accountId: string,
    { page, size, q = "" }: Pagination
) {
    const qs = new URLSearchParams({
        page: String(page),
        size: String(size),
        q: q ?? ""
    }).toString();

    return useQuery({
        queryKey: ["transactions", { clientId, accountId, page, size, q }],
        queryFn: async () => {
            const res = await transactionsService.get(`/client/${clientId}/account/${accountId}`, {
                params: { page, size, q },
            });
            const data = res.data;
            return Array.isArray(data)
                ? data
                : (data?.data || data?.items || []);
        },
        enabled: !!clientId && !!accountId,
    })
}

// getById(): /{id}
export function useTransactionById(
    transactionId: string
) {
    return useQuery({
        queryKey: ["transactions", { transactionId }],
        queryFn: async () => {
            const res = await transactionsService.get(`/${transactionId}`)
            return res.data as Transaction
        },
        enabled: !!transactionId,
    })
}

// delete(): /{id}
export function useDeleteTransactionById(transactionId: string) {
    return useMutation({
        mutationFn: async () => {
            const res = await transactionsService.delete(`/${transactionId}`)
            return res.data
        }
    })
}