import { Popconfirm, Table, Tag } from "antd";
import type { ColumnsType } from "antd/es/table";
import Card from "./Card";
import { useNavigate, useParams } from "react-router-dom";

type AccountType = "Savings" | "Checking" | "Business";
type AccountStatus = "Active" | "Inactive" | "Pending";

const accountTypeColors: Record<AccountType, string> = {
  Savings: "green",
  Checking: "red",
  Business: "orange",
};

const accountStatusColors: Record<AccountStatus, string> = {
  Active: "green",
  Inactive: "red",
  Pending: "orange",
};

export type Account = {
  accountId: string;
  clientId: string;
  accountType: AccountType;
  accountStatus: AccountStatus;
  openingDate: string;
  initialDeposit: number;
  currency: string;
  branchId: string;
};

type AccountsTableProps = {
  data: Account[];
};

export default function AccountsTable({ data }: AccountsTableProps) {
  const navigate = useNavigate();
  const { clientId } = useParams<{ clientId: string }>();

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
        return <Tag color={accountTypeColors[type]}>{type}</Tag>;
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
        return <Tag color={accountStatusColors[status]}>{status}</Tag>;
      },
    },
    {
      title: "Action",
      key: "action",
      render: () => (
        <Popconfirm
          title="Delete Account"
          description="Are you sure you want to delete this account?"
          okText="Yes"
          cancelText="No"
          onConfirm={(e) => {
            e?.stopPropagation(); // Prevent row click
          }}
        >
          <a
            onClick={(e) => {
              e.stopPropagation(); // Prevent row click
            }}
          >
            Delete
          </a>
        </Popconfirm>
      ),
    },
  ];

  return (
    <Card className="rounded-2xl !p-2">
      <Table
        dataSource={data}
        columns={columns}
        rowKey="accountId"
        className="[&_th]:!bg-white [&_.ant-table-cell]:!border-l-0 [&_.ant-table-cell]:!border-r-0"
        onRow={(record) => ({
          onClick: () =>
            navigate(`/clients/${clientId}/accounts/${record.accountId}`),
          style: { cursor: "pointer" },
        })}
      />
    </Card>
  );
}
