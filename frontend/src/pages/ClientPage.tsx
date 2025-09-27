import {
  Breadcrumb,
  Spin,
  Tag,
  Popconfirm,
  Table,
  type TablePaginationConfig,
} from "antd";
import { getClientAccounts, getClientById } from "../api/clients.query";
import { Link, useNavigate, useParams } from "react-router-dom";
import ClientDetailsCard from "../components/ClientDetailsCard";
import Button from "../components/Button";
import { useState } from "react";
import Card from "../components/Card";
import type { ColumnsType } from "antd/es/table";

type AccountType = "Savings" | "Checking" | "Business" | "Investment" | "Student" | "Joint";
type AccountStatus = "Active" | "Inactive" | "Pending";

const accountTypeColors: Record<AccountType, string> = {
  Savings: "green",
  Checking: "red",
  Business: "orange",
  Investment: "blue",
  Student: "purple",
  Joint: "teal",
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

export default function ClientPage() {
  const navigate = useNavigate();
  const { clientId } = useParams<{ clientId: string }>();

  if (!clientId) {
    return <div>Invalid Client Id</div>;
  }

  // Fetch client information
  const { data: client, isPending, error } = getClientById(clientId);

  // Pagination state
  const [page, setPage] = useState(0);
  const [size, setSize] = useState(5);

  // Fetch accounts with pagination
  const { data: accounts, isPending: accountsIsPending } = getClientAccounts(
    clientId,
    { page, size }
  );

  if (isPending) return <Spin />;
  if (error) return <div>{error.message}</div>;
  if (!client) return <div>Client not found</div>;

  // Pagination handler
  const handleTableChange = (pagination: TablePaginationConfig) => {
    setPage((pagination.current ?? 1) - 1);
    setSize(pagination.pageSize || 10);
  };

  return (
    <div className="grid grid-cols-12">
      <div className="col-start-2 col-span-10 my-8">
        <Breadcrumb
          items={[
            {
              title: <a href="/clients">Clients</a>,
            },
            {
              title: `${client.firstName} ${client.lastName}`,
            },
          ]}
        />
      </div>

      <div className="col-start-3 col-span-8 flex flex-col gap-8 py-4">
        <p
          className="poppins-semibold text-3xl text-center w-full"
          data-testid="client-name"
        >
          {client.firstName} {client.lastName}
        </p>

        <ClientDetailsCard data={client} />

        <div>
          <div className="flex justify-between items-center mb-4">
            <h3 className="text-xl font-bold">Accounts</h3>
            <Button>
              <Link to={`/clients/${clientId}/accounts/create`}>
                + Create Account
              </Link>
            </Button>
          </div>
          <Card className="rounded-2xl !p-2">
            {accountsIsPending ? (
              <Spin />
            ) : (
              <Table
                dataSource={accounts.items}
                columns={columns}
                rowKey="accountId"
                className="[&_th]:!bg-white [&_.ant-table-cell]:!border-l-0 [&_.ant-table-cell]:!border-r-0"
                onRow={(record) => ({
                  onClick: () =>
                    navigate(
                      `/clients/${clientId}/accounts/${record.accountId}`
                    ),
                  style: { cursor: "pointer" },
                })}
                pagination={{
                  current: page + 1,
                  pageSize: size,
                  total: accounts?.total,
                }}
                onChange={handleTableChange}
              />
            )}
          </Card>
        </div>
      </div>
    </div>
  );
}
