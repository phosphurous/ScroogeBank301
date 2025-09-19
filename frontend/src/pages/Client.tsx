import { Breadcrumb, Spin } from "antd";
import { getClientById } from "../api/clients.query";
import { useParams } from "react-router-dom";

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
    </div>
  );
}
