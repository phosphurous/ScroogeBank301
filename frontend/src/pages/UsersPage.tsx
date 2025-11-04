import type { User } from "@/types";
import Button from "@/components/Button";
import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { Alert, Input, Popconfirm, Table, Tag } from "antd";
import { useDisableUser, useUsers } from "@/api/user.query";
import Card from "@/components/Card";
import type { ColumnsType, TablePaginationConfig } from "antd/es/table";

export default function UsersPage() {
  const disableUser = useDisableUser();

  const columns: ColumnsType<User> = [
    {
      title: "Email",
      dataIndex: "email",
      key: "email",
    },
    {
      title: "Status",
      dataIndex: "is_enabled",
      key: "is_enabled",
      render: (is_enabled: boolean) =>
        is_enabled ? <Tag color="green">Active</Tag> : <Tag>Disabled</Tag>,
    },
    {
      title: "Action",
      key: "action",
      render: (_: any, record: any) =>
        record.is_enabled ? (
          <Popconfirm
            title="Disable User"
            description="Are you sure you want to disable this user?"
            okText="Yes"
            cancelText="No"
            onConfirm={(e) => {
              e?.stopPropagation();
              disableUser.mutate({
                username: record.username,
                status: "disabled",
              });
            }}
          >
            <a
              onClick={(e) => {
                e.stopPropagation();
              }}
            >
              Disable
            </a>
          </Popconfirm>
        ) : (
          <></>
        ),
    },
  ];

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

  const { data, isPending, isError, error } = useUsers({
    page,
    size,
    q: debouncedSearch,
  });
  console.log("Users: ", data);

  // Pagination handler
  const handleTableChange = (pagination: TablePaginationConfig) => {
    setPage(pagination.current ?? 1);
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

        {isError && (
          <Alert
            type="error"
            showIcon
            message="Failed to load users"
            description={error?.message ?? "Please try again later"}
            className="w-full"
          />
        )}

        <Card className="w-full">
          <Table<User>
            dataSource={data?.data ?? []}
            columns={columns}
            rowKey={(r) => r.user_id}
            loading={isPending}
            pagination={{
              current: page,
              pageSize: size,
              total: data?.total ?? 0,
              showSizeChanger: true,
              pageSizeOptions: [10, 20, 50],
            }}
            onChange={handleTableChange}
            locale={{
              emptyText: debouncedSearch
                ? `No users found for "${debouncedSearch}"`
                : "No users found",
            }}
            className="[&_th]:!bg-white [&_.ant-table-cell]:!border-l-0 [&_.ant-table-cell]:!border-r-0"
          />
        </Card>
      </div>
    </div>
  );
}
