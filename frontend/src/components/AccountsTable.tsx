import { Table, Tag } from "antd";
import type { ColumnsType } from "antd/es/table";
import Card from "./Card";

type AccountType = "Savings" | "Checking" | "Business";
type AccountStatus = "Active" | "Inactive" | "Pending";

const accountTypeColors: Record<AccountType, string> = {
  Savings: "green",
  Checking: "red",
  Business: "orange",
};

const accountStatusColors: Record<AccountStatus, string> = {
  "Active": "green",
  "Inactive": "red",
  "Pending": "orange"
}

type Account = {
  accountId: string;
  clientId: string;
  accountType: AccountType;
  accountStatus: AccountStatus;
  openingDate: string;
  initialDeposit: number;
  currency: string;
  branchId: string;
}

type AccountsTableProps = {
  data: Account[];
}

export default function AccountsTable({data}: AccountsTableProps) {
  const columns: ColumnsType<Account> = [
    {
      title: "Account ID",
      dataIndex: "accountId",
      key: "accountId",
    },
    {
      title: "Branch ID",
      dataIndex: "branchId",
      key: "branchId",
    },
    {
      title: "Account Type",
      dataIndex: "accountType",
      key: "accountType",
      render: (type: AccountType) => {
        return (
          <Tag
            color={accountTypeColors[type]}
          >
            {type}
          </Tag>
        );
      },
    },
     {
      title: "Currency",
      dataIndex: "currency",
      key: "currency",
    },
    {
      title: "Account Status",
      dataIndex: "accountStatus",
      key: "accountStatus",
      render: (status: AccountStatus) => {
        return (
          <Tag
            color={accountStatusColors[status]}
          >
            {status}
          </Tag>
        );
      },
    },
  ];

  return (
    <Card className="rounded-2xl !p-2">
      <Table
        dataSource={data}
        columns={columns}
        rowKey="accountId"
        className="[&_th]:!bg-white [&_.ant-table-cell]:!border-l-0 [&_.ant-table-cell]:!border-r-0"
      />
    </Card>
  );
}