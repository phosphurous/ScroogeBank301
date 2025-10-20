import type { User } from "@/types";
import Button from "@/components/Button";
import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { Input, Table, Tag } from "antd";
import { getUsers } from "@/api/user.query";
import Card from "@/components/Card";
import type { ColumnsType, TablePaginationConfig } from "antd/es/table";

const users: User[] = [
  {
    user_id: "1",
    first_name: "Alice",
    last_name: "Tan",
    email: "alice@example.com",
    role: "admin",
  },
  {
    user_id: "2",
    first_name: "Bob",
    last_name: "Lim",
    email: "bob@example.com",
    role: "agent",
  },
  {
    user_id: "3",
    first_name: "Clara",
    last_name: "Ng",
    email: "clara@example.com",
    role: "admin",
  },
];

const roleColors: Record<User["role"], string> = {
  admin: "blue",
  agent: "purple",
  superadmin: "green",
};

const columns: ColumnsType<User> = [
  {
    title: "User ID",
    dataIndex: "user_id",
    key: "user_id",
  },
  {
    title: "Email",
    dataIndex: "email",
    key: "email",
  },
  {
    title: "Role",
    dataIndex: "role",
    key: "role",
    render: (role: User["role"]) => {
      return <Tag color={roleColors[role]}>{role}</Tag>;
    },
  },
  {
    title: "Action",
    key: "action",
    render: () => <a>Disable</a>,
  },
];

export default function UsersPage() {
  // Pagination state
  const [page, setPage] = useState(1);
  const [size, setSize] = useState(5);

  // Search state + debounced search
  const [search, setSearch] = useState("");
  const [debouncedSearch, setDebouncedSearch] = useState("");

  useEffect(() => {
    const handler = setTimeout(() => {
      setDebouncedSearch(search);
      setPage(1); // reset to first page when searching
    }, 500); // debounce delay

    return () => clearTimeout(handler);
  }, [search]);

  const { data, isPending } = getUsers({ page, size, q: debouncedSearch });
  console.log(data);

  // Pagination handler
  const handleTableChange = (pagination: TablePaginationConfig) => {
    setPage((pagination.current ?? 1) - 1);
    setSize(pagination.pageSize || 10);
  };

  return (
    <div className="grid grid-cols-6 mt-12">
      <div className="col-start-2 col-span-4 flex flex-col items-center gap-4">
        <p className="poppins-semibold text-3xl text-center w-full">Users</p>
        <div className="flex flex-row gap-4 w-full">
          <Input
            name="search"
            placeholder="Search"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            className="border border-gray-300 bg-white rounded-lg px-4 py-2 focus:outline-none focus:ring-1 focus:ring-theme-500 w-full"
          />
          <Button>
            <Link to="/users/create">
              <p>+ Create User</p>
            </Link>
          </Button>
        </div>

        <Card className="w-full">
          {users.length === 0 ? (
            <p className="text-gray-500 text-sm">No users found.</p>
          ) : (
            <ul className="divide-y divide-gray-200">
              <Table
                dataSource={users}
                columns={columns}
                rowKey="user_id"
                className="[&_th]:!bg-white [&_.ant-table-cell]:!border-l-0 [&_.ant-table-cell]:!border-r-0"
                loading={isPending}
                pagination={{
                  current: page + 1,
                  pageSize: size,
                  total: data?.total,
                }}
                onChange={handleTableChange}
              />
            </ul>
          )}
        </Card>
      </div>
    </div>
  );
}
