import { Breadcrumb, Spin } from "antd";
import { getClientById } from "../api/clients.query";
import { Link, useParams } from "react-router-dom";
import ClientDetailsCard from "../components/ClientDetailsCard"
import AccountsTable from "../components/AccountsTable";
import Button from "../components/Button";

export default function ClientPage() {
  const { clientId } = useParams();

  if (!clientId) {
    return <div>Invalid Client Id</div>;
  }
  
  const { data, isPending, error } = getClientById(clientId)

  if (isPending) return <Spin />;
  if (error) return <div>{error.message}</div>;
  if (!data) return <div>Client not found</div>;

  const accounts = [
    {
      accountId: "A123",
      clientId: "1",
      accountType: "Savings",
      accountStatus: "Active",
      openingDate: "2023-01-01",
      initialDeposit: 5000.0,
      currency: "SGD",
      branchId: "BR001",
    },
    {
      accountId: "A124",
      clientId: "1",
      accountType: "Business",
      accountStatus: "Inactive",
      openingDate: "2022-06-15",
      initialDeposit: 15000.0,
      currency: "SGD",
      branchId: "BR002",
    },
    {
      accountId: "A125",
      clientId: "2",
      accountType: "Checking",
      accountStatus: "Pending",
      openingDate: "2023-03-10",
      initialDeposit: 1000.0,
      currency: "SGD",
      branchId: "BR003",
    },
  ];

  return (
    <div className="grid grid-cols-12">
      <div className="col-start-2 col-span-10 my-8">
        <Breadcrumb
          items={[
            {
              title: <a href="/clients">Clients</a>,
            },
            {
              title: `${data.firstName} ${data.lastName}`,
            },
          ]}
        />
      </div>

      <div className="col-start-3 col-span-8 flex flex-col items-center gap-4">
        <p className="poppins-semibold text-3xl text-center w-full">
          {data.firstName} {data.lastName}
        </p>
      </div>

      <div className="col-start-3 col-span-8 flex flex-col gap-8 py-4">
          <ClientDetailsCard 
            data={{
              firstName: data.firstName,
              lastName: data.lastName,
              email: data.email,
              phoneNo: data.phoneNo,
              country: data.country,
              city: data.city,
              address: data.address,
              state: data.state,
              postalCode: data.postalCode,
              dateOfBirth: (data as any).dateOfBirth,
              gender: (data as any).gender,
            }}/>

          <div className="mt-8">
            <div className="flex justify-between items-center mb-4">
              <h3 className="text-xl font-bold">Accounts</h3>
              <Button>
                <Link to="/clients/create-account">+ Create Account</Link>
              </Button>
            </div>
            <AccountsTable data={accounts}/>
          </div>
      </div>
    </div>
  );
}
