import { ArrowDownCircleIcon, ArrowUpCircleIcon } from "@heroicons/react/24/outline";
import { Table, Space } from "antd";
import type { ColumnsType } from "antd/es/table";
import type { Transaction } from "@/types";

function StatusTag({status}: {status: Transaction["status"]} ) {
  const base = "inline-flex items-center rounded-full px-3 py-1 text-sm border"
  if (status === "completed") return <span className={`${base} bg-emerald-50 text-emerald-700 border-emerald-200`}>Completed</span>
  if (status === "pending") return <span className={`${base} bg-amber-50 text-amber-700 border-amber-200`}>Pending</span>
  return <span className={`${base} bg-rose-50 text-rose-700 border-rose-200`}>Failed</span>
}

const currency = new Intl.NumberFormat("en-SG", {style: "currency", currency: "SGD", maximumFractionDigits: 2})

export default function TransactionsTable({
  rows, loading
}: {
  rows: Transaction[];
  loading?: boolean;
}) {
  const columns: ColumnsType<Transaction> = [
    {
      title: "Transaction",
      dataIndex: "transaction",
      key: "transaction",
      render: t => (
        <Space>
          {t === "D" ? (
            <ArrowDownCircleIcon style={{ color: "#10b981" }}/>
          ) : (
            <ArrowUpCircleIcon style={{ color: "#ef4444" }} />
          )}
          <span className="font-medium">
            {t === "D" ? "Deposit" : "Withdrawal"}
          </span>
        </Space>
      ),
    },
    {
      title: "Amount",
      dataIndex: "amount",
      key: "amount",
      sorter: (a, b) => a.amount = b.amount,
      render: (_, r) => (
        <span className={r.transaction === "D" ? "text-emerald-500" : "text-rose-500"}>
          {r.transaction === "D" ? "+" : "-"}
          {currency.format(Math.abs(r.amount))}
        </span>
      ),
    },
    {
      title: "Date",
      dataIndex: "date",
      key: "date",
      sorter: (a, b) => new Date(a.date).getTime() - new Date(b.date).getTime(),
      render: d =>
        new Date(d).toLocaleDateString("en-SG", {
          day: "2-digit",
          month: "short",
          year: "numeric",
        }),
      responsive: ["sm"],
    },
    {
      title: "Status",
      dataIndex: "status",
      key: "status",
      filters: [
        { text: "Completed", value: "completed" },
        { text: "Pending", value: "pending" },
        { text: "Failed", value: "failed" },
      ],
      onFilter: (val, rec) => rec.status === val,
      render: (_, r) => <StatusTag status={r.status} />,
    }
  ];

  return (
    <Table<Transaction>
      rowKey="id"
      columns={columns}
      dataSource={rows}
      loading={loading}
      pagination={false}
      bordered={false}
      size="middle"
      tableLayout="auto"
      scroll={{x: "max-content"}}
      className="[&_th]:!bg-white [&_.ant-table-cell]:!border-l-0 [&_.ant-table-cell]:!border-r-0"
     />
  )
}