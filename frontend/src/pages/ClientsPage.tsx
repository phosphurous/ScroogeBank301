import Button from "../components/Button";
import Card from "../components/Card";
import { Popconfirm, Space, Table, type TableProps } from "antd";
import { Input } from "@headlessui/react";
import { Link, useNavigate } from "react-router-dom";
import { getClients, deleteClient } from "../api/clients.query";
import type { Client } from "@/types";

export interface Client {
  clientId: string;
  firstName: string;
  lastName: string;
  dob: Date;
  gender: string;
  email: string;
  phoneNo: string;
  address: string;
  city: string;
  state: string;
  country: string;
  postalCode: string;
  countryCode: string;
}

export default function ClientsPage() {
  const navigate = useNavigate();

  const { data, isPending } = getClients();
  const deleteMutation = deleteClient();

  const columns: TableProps<Client>["columns"] = [
    {
      title: "First Name",
      dataIndex: "firstName",
      key: "firstName",
    },
    {
      title: "Last Name",
      dataIndex: "lastName",
      key: "lastName",
    },
    {
      title: "Email Address",
      dataIndex: "email",
      key: "email",
      ellipsis: true,
      responsive: ["sm"],
    },
    {
      title: "Phone Number",
      key: "phoneNo",
      render: (record) => (<span>{record.countryCode}{record.phoneNo}</span>)
    },
    {
      title: "Action",
      key: "action",
      ellipsis: true,
      responsive: ["md"],
      render: (record) => (
        <Space size="middle">
          <Link
            to={`/clients/${record.clientId}/edit`}
            onClick={(e) => e.stopPropagation()} // Prevent row click
          >
            Edit
          </Link>
          <Popconfirm
            title="Delete Client"
            description="Are you sure you want to delete this client?"
            okText="Yes"
            cancelText="No"
            onConfirm={(e) => {
              e?.stopPropagation(); // Prevent row click
              deleteMutation.mutate(record.clientId);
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
        </Space>
      ),
    },
  ];

  return (
    <div className="grid grid-cols-6 mt-12">
      <div className="col-start-2 col-span-4 flex flex-col items-center gap-4">
        <p className="poppins-semibold text-3xl text-center w-full">Clients</p>
        <div className="flex flex-row gap-4 w-full">
          <Input
            name="search"
            placeholder="Search"
            className="border border-gray-300 bg-white rounded-lg px-4 py-2 focus:outline-none focus:ring-1 focus:ring-theme-500 w-full"
          />
          <Button>
            <Link to="/clients/create">
              <p>+ Create Client</p>
            </Link>
          </Button>
        </div>
        <Card className="w-full">
          <Table
            dataSource={data ?? []}
            columns={columns}
            rowKey="clientId"
            className="[&_th]:!bg-white [&_.ant-table-cell]:!border-l-0 [&_.ant-table-cell]:!border-r-0"
            onRow={(record) => ({
              onClick: () => navigate(`/clients/${record.clientId}`),
              style: { cursor: "pointer" },
            })}
            loading={isPending}
          />
        </Card>
      </div>
    </div>
  );
}
