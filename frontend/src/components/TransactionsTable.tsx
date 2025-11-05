import {
  ArrowDownCircleIcon,
  ArrowUpCircleIcon,
} from "@heroicons/react/24/outline";
import { Table, Space, Tag } from "antd";
import type { ColumnsType } from "antd/es/table";
import type { Transaction, TransactionStatus } from "@/types";

const currency = new Intl.NumberFormat("en-SG", {
  style: "currency",
  currency: "SGD",
  maximumFractionDigits: 2,
});

const transactionStatusColors: Record<TransactionStatus, string> = {
  COMPLETED: "green",
  FAILED: "red",
  PENDING: "orange",
};

export default function TransactionsTable({
  rows,
  loading,
}: {
  rows: Transaction[];
  loading?: boolean;
}) {
  const columns: ColumnsType<Transaction> = [
    {
      title: "Transaction",
      dataIndex: "transaction",
      key: "transaction",
      render: (t) => (
        <Space>
          {t === "D" ? (
            <ArrowDownCircleIcon style={{ color: "#10b981" }} />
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
      sorter: (a, b) => a.amount - b.amount,
      render: (_, r) => (
        <span
          className={
            r.transaction === "D" ? "text-emerald-500" : "text-rose-500"
          }
        >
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
      render: (d) =>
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
      render: (type: TransactionStatus) => {
        return <Tag color={transactionStatusColors[type]}>{type}</Tag>;
      },
    },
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
      scroll={{ x: "max-content" }}
      className="[&_th]:!bg-white [&_.ant-table-cell]:!border-l-0 [&_.ant-table-cell]:!border-r-0"
    />
  );
}
