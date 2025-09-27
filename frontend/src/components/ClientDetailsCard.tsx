import type { Client } from "../pages/ClientsPage";
import Card from "./Card";
import dayjs from "dayjs";

const fields: Array<{
  label: string;
  key: keyof Client;
  render?: (record: Client) => string;
}> = [
  { label: "First Name", key: "firstName" },
  { label: "Last Name", key: "lastName" },
  { label: "Email", key: "email" },
  {
    label: "Phone Number",
    key: "phoneNo",
    render: (record) => `${record.countryCode}${record.phoneNo}`,
  },
  {
    label: "Date of Birth",
    key: "dob",
    render: (record) => dayjs(record.dob).format("YYYY-MM-DD"),
  },
  { label: "Gender", key: "gender" },
  { label: "Address", key: "address" },
  { label: "City", key: "city" },
  { label: "State", key: "state" },
  { label: "Postal Code", key: "postalCode" },
  { label: "Country", key: "country" },
];

export default function ClientDetails({ data }: { data: Client }) {
  return (
    <Card>
      <dl className="grid grid-cols-1 gap-x-8 gap-y-4 sm:grid-cols-2 lg:grid-cols-3">
        {fields.map(({ label, key, render }) => {
          const rawValue = data[key];
          const value = render ? render(data) : rawValue ?? "";
          return (
            <div className="flex flex-col" key={String(key)}>
              <dt className="text-sm font-bold text-gray-800">{label}</dt>
              <dd className="text-sm text-gray-900 truncate">
                <span>{String(value)}</span>
              </dd>
            </div>
          );
        })}
      </dl>
    </Card>
  );
}
