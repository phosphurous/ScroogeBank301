import { useParams } from "react-router-dom";
import Card from "../components/Card";
import TransactionsTable from "../components/TransactionsTable";
import type { Transaction } from "@/types";
import { getClientById } from "../api/clients.query";
import { Breadcrumb, Spin } from "antd";
import { useTransactionsByClientAndAccount } from "@/api/transactions.query";

export default function AccountPage() {
  const {clientId, accountId} = useParams()

  if(!clientId) return <div>Invalid Client ID</div>
  if (!accountId) return <div>Invalid Account ID</div>;

  const {data: clientData, isPending: clientIsPending, error} = getClientById(clientId)

  const {data: txData, isPending: txIsPending} = useTransactionsByClientAndAccount(clientId, accountId, { page: 0, size: 50, q: "" })

  if(clientIsPending) return <Spin data-testid="spinner"/>
  if(error) return <div>{error.message}</div>
  if(!clientData) return <div>Client not found</div>

  const rows: Transaction[] = (txData ?? []).map((t: Transaction) => ({
    ...t,
    date: t.date instanceof Date ? t.date : new Date(t.date)
  }))

  return (
    <div className="grid grid-cols-12">
      <div className="col-start-2 col-span-10 my-8">
        <Breadcrumb 
          items={[
            {"title": <a href="/clients">Clients</a>},
            {"title": <a href={`/clients/${clientId}`}>{clientData.firstName} {clientData.lastName}</a>},
            {"title": `Account`}
          ]}
        />
      </div>

      <div className="col-start-3 col-span-8 flex flex-col gap-4">
        <p className="poppins-semibold text-3xl text-center w-full">Account {accountId}</p>
        <div className="pt-8">
          <h2 className="text-2xl font-semibold">Transactions</h2>
        </div>
        <Card className="p-0 overflow-hidden w-full">
          <div className="mt-2 px-2 sm:px-8 pb-2">
            <TransactionsTable rows={rows} loading={txIsPending}/>
          </div>
        </Card>
      </div>
    </div>
  );
}
