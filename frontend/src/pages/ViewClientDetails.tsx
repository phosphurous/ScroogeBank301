import { Breadcrumb, Spin } from "antd";
import { getClientById } from "../api/clients.query";
import { useParams } from "react-router-dom";
import ClientDetailsCard from "../components/ClientDetailsCard"

export default function ClientPage() {
  const { clientId } = useParams();

  if (!clientId) {
    return <div>Invalid Client Id</div>;
  }
  
  const { data, isPending, error } = getClientById(clientId)

  if (isPending) {
    return <Spin />;
  }

  if (error) {
    return <div>{error.message}</div>;
  }

  if (!data) {
    return <div>Client not found</div>
  }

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
      </div>
    </div>
  );
}
