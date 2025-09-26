import Card from "../components/Card";
import TransactionsTable from "../components/TransactionsTable";
import type { Transaction } from "@/types";

const demo: Transaction[] = [
  { id: "t1", clientId: "c1", accountId: "SG-1234-5678", transaction: "D", amount: 5423, date: new Date("2025-08-01"), status: "completed" },
  { id: "t2", clientId: "c1", accountId: "SG-1234-5678", transaction: "W", amount: 1893, date: new Date("2025-08-04"), status: "pending" },
  { id: "t3", clientId: "c1", accountId: "SG-1234-5678", transaction: "W", amount: 189,  date: new Date("2025-08-06"), status: "failed" },
];

export default function AccountPage() {
  return (
    <div className="grid grid-cols-12 mt-12">
      <div className="col-start-3 col-span-8 flex flex-col gap-4">
        <p className="poppins-semibold text-3xl text-center w-full">Account</p>
        <div className="pt-8">
          <h2 className="text-2xl font-semibold">Transactions</h2>
        </div>
        <Card className="p-0 overflow-hidden w-full">
          <div className="mt-2 px-2 sm:px-8 pb-2">
            <TransactionsTable rows={demo}/>
          </div>
        </Card>
      </div>
    </div>
  );
}
