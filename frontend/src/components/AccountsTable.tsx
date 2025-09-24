import { Table, Tag } from "antd";
import type { ColumnsType } from "antd/es/table";
import Card from "./Card";

type Account = {
  accountId: string;
  clientId: string;
  accountType: "Savings" | "Checking" | "Business";
  accountStatus: "Active" | "Inactive" | "Pending";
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
      title: "Client ID",
      dataIndex: "clientId",
      key: "clientId",
    },
    {
      title: "Account Status",
      dataIndex: "accountStatus",
      key: "accountStatus",
      render: (status: "Active" | "Inactive" | "Pending") => {
        return (
          <Tag
            color={status === "Active" ? "green" : status === "Inactive" ? "red" : "orange"}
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
        pagination={false}
        bordered={false}
        className="[&_th]:!bg-white [&_.ant-table-cell]:!border-l-0 [&_.ant-table-cell]:!border-r-0"
      />
    </Card>
  );
}