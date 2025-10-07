import { UserList } from "@/components/UserList"
import type { User } from "@/types";
import Button from "@/components/Button";
import { useState } from "react";
import { Link } from "react-router-dom";
import { Input } from "antd";


const users: User[] = [
  { user_id: "1", first_name: "Alice", last_name: "Tan", email: "alice@example.com", role: "admin" },
  { user_id: "2", first_name: "Bob", last_name: "Lim", email: "bob@example.com", role: "agent" },
  { user_id: "3", first_name: "Clara", last_name: "Ng", email: "clara@example.com", role: "admin" }
];

export default function UsersPage() {
  const [search, setSearch] = useState("")
  
  const q = search.trim().toLowerCase();
  const filteredUsers = users.filter(u =>
    `${u.first_name} ${u.last_name} ${u.email}`
      .toLowerCase()
      .includes(q)
  );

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

        <UserList users={filteredUsers} />
      </div>
    </div>
  )
}