import { UserList } from "@/components/UserList"
import type { User } from "@/types";

const users: User[] = [
  { user_id: "1", first_name: "Alice", last_name: "Tan", email: "alice@example.com", role: "admin" },
  { user_id: "2", first_name: "Bob", last_name: "Lim", email: "bob@example.com", role: "agent" },
  { user_id: "3", first_name: "Clara", last_name: "Ng", email: "clara@example.com", role: "admin" }
];

const AdminMainPage = () => {
  return (
    <div className="max-w-xl mx-auto mt-10">
      <UserList users={users}/>
    </div>
  )
}

export default AdminMainPage