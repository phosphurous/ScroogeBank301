import UserServicePage from "./[Sample]UserServicePage";

export default function UsersPage() {
  return (
    <div className="grid grid-cols-12 mt-12">
      <div className="col-start-3 col-span-8 flex flex-col items-center gap-4">
        <p className="poppins-semibold text-3xl text-center w-full">Users</p>
        <UserServicePage/>
      </div>
    </div>
  );
}
