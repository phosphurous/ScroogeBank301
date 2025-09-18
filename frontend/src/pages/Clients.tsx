import Button from "../components/Button";
import Card from "../components/Card";
import { Popconfirm, Space, Table, type TableProps } from "antd";
import { Input } from "@headlessui/react";
import { Link, useNavigate } from "react-router-dom";

export interface Client {
  clientId: string;
  firstName: string;
  lastName: string;
  dateOfBirth: Date;
  gender: string;
  emailAddress: string;
  phoneNumber: string;
  address: string;
  city: string;
  state: string;
  country: string;
  postalCode: string;
}

const data: Client[] = [
  {
    clientId: "1",
    firstName: "John",
    lastName: "Doe",
    dateOfBirth: new Date("1990-01-01"),
    gender: "Male",
    emailAddress: "john@example.com",
    phoneNumber: "123-456-7890",
    address: "123 Main St",
    city: "Anytown",
    state: "CA",
    country: "USA",
    postalCode: "12345",
  },
  {
    clientId: "2",
    firstName: "Jane",
    lastName: "Smith",
    dateOfBirth: new Date("1985-05-15"),
    gender: "Female",
    emailAddress: "jane@example.com",
    phoneNumber: "123-456-7890",
    address: "123 Main St",
    city: "Anytown",
    state: "CA",
    country: "USA",
    postalCode: "12345",
  },
];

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
    dataIndex: "emailAddress",
    key: "emailAddress",
  },
  {
    title: "Phone Number",
    dataIndex: "phoneNumber",
    key: "phoneNumber",
  },
  {
    title: "Action",
    key: "action",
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
        >
          <a
            onClick={(e) => e.stopPropagation()} // Prevent row click
          >
            Delete
          </a>
        </Popconfirm>
      </Space>
    ),
  },
];

export default function ClientsPage() {
  const navigate = useNavigate();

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
            dataSource={data}
            columns={columns}
            className="w-full"
            onRow={(record) => ({
              onClick: () => navigate(`/clients/${record.clientId}`),
              style: { cursor: "pointer" },
            })}
          />
        </Card>
      </div>
    </div>
  );
}
