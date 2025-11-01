import { useEffect, useState } from "react";
import Button from "../components/Button";
import Card from "../components/Card";
import {
  Popconfirm,
  Space,
  Table,
  type TablePaginationConfig,
  type TableProps,
} from "antd";
import { Input } from "@headlessui/react";
import { Link, useNavigate } from "react-router-dom";
import { getClients, deleteClient, usePrefetchClientPage } from "../api/clients.query";
import type { Client } from "@/types";
import { useQueryClient } from "@tanstack/react-query";

// TODO: the agent user should see clients under themselves only

export default function ClientsPage() {
  const queryClient = useQueryClient();
  const navigate = useNavigate();

  // Pagination state
  const [page, setPage] = useState(0);
  const [size, setSize] = useState(5);

  // Search state + debounced search
  const [search, setSearch] = useState("");
  const [debouncedSearch, setDebouncedSearch] = useState("");

  useEffect(() => {
    const handler = setTimeout(() => {
      setDebouncedSearch(search);
      setPage(0); // reset to first page when searching
    }, 500); // debounce delay

    return () => clearTimeout(handler);
  }, [search]);

  // Fetch clients with pagination
  const { data, isPending } = getClients({ page, size, q: debouncedSearch });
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
      render: (_: any, record: any) => (
        <span>
          {record.countryCode}
          {record.phoneNo}
        </span>
      ),
    },
    {
      title: "Action",
      key: "action",
      ellipsis: true,
      responsive: ["md"],
      render: (_: any, record: any) => (
        <Space size="middle">
          <Link
            to={`/clients/${record.clientId}/edit`}
            onClick={(e) => e.stopPropagation()}
          >
            Edit
          </Link>
          <Popconfirm
            title="Delete Client"
            description="Are you sure you want to delete this client?"
            okText="Yes"
            cancelText="No"
            onConfirm={(e) => {
              e?.stopPropagation();
              deleteMutation.mutate(record.clientId);
            }}
          >
            <a
              onClick={(e) => {
                e.stopPropagation();
              }}
            >
              Delete
            </a>
          </Popconfirm>
        </Space>
      ),
    },
  ];

  // Pagination handler
  const handleTableChange = (pagination: TablePaginationConfig) => {
    setPage((pagination.current ?? 1) - 1);
    setSize(pagination.pageSize || 10);
  };

  return (
    <div className="grid grid-cols-6 mt-12">
      <div className="col-start-2 col-span-4 flex flex-col items-center gap-4">
        <p className="poppins-semibold text-3xl text-center w-full">Clients</p>
        <div className="flex flex-row gap-4 w-full">
          <Input
            name="search"
            placeholder="Search"
            value={search}
            onChange={(e: any) => setSearch(e.target.value)}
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
            dataSource={data?.items ?? []}
            columns={columns}
            rowKey="clientId"
            className="[&_th]:!bg-white [&_.ant-table-cell]:!border-l-0 [&_.ant-table-cell]:!border-r-0"
            onRow={(record) => ({
              onClick: () => navigate(`/clients/${record.clientId}`),
              style: { cursor: "pointer" },
              onMouseEnter: () => 
                usePrefetchClientPage(queryClient, record.clientId, { page: 0, size: 5})
            })}
            loading={isPending}
            pagination={{
              current: page + 1,
              pageSize: size,
              total: data?.total,
            }}
            onChange={handleTableChange}
          />
        </Card>
      </div>
    </div>
  );
}
