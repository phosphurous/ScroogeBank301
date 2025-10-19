import type { User } from "@/types";
import Card from "@/components/Card";
import type { ColumnsType } from "antd/es/table";
import { Tag, Table} from "antd";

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

export const UserList = ({ users }: { users: User[] }) => {
  return (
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
          />
        </ul>
      )}
    </Card>
  );
};
