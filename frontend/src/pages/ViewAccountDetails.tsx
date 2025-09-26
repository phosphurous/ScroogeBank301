import TransactionSummaryCard from "../components/TransactionSummaryCard";

const total_balance = 5423

export default function AccountPage() {
  return (
    <div className="grid grid-cols-12 mt-12">
      <div className="col-start-3 col-span-8 flex flex-col items-center gap-4">
        <p className="poppins-semibold text-3xl text-center w-full">
          Account
        </p>
        <TransactionSummaryCard data={total_balance}/>
      </div>
    </div>
  );
}
