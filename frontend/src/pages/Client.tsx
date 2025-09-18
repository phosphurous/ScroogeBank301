import { Breadcrumb } from "antd";

export default function ClientPage() {
  return (
    <div className="grid grid-cols-12">
      <div className="col-start-2 col-span-10 my-8">
        <Breadcrumb
          items={[
            {
              title: <a href="/clients">Clients</a>,
            },
            {
              title: "Client X",
            },
          ]}
        />
      </div>
      <div className="col-start-3 col-span-8 flex flex-col items-center gap-4">
        <p className="poppins-semibold text-3xl text-center w-full">
          Client X
        </p>
      </div>
    </div>
  );
}
