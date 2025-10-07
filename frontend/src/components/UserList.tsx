import type { User } from "@/types"
import Card from "@/components/Card"

export const UserList = ({users}: {users: User[]}) => {
  return (
    <Card className="w-full">
      <h2 className="text-xl font-semibold mb-6">Users</h2>

      {users.length === 0 ? (
        <p className="text-gray-500 text-sm">No users found.</p>
      ) : (
        <ul className="divide-y divide-gray-200">
          {users.map(u => (
            <li key={u.user_id} className="py-3 flex justify-between items-center">
              <div>
                <p className="text-sm text-gray-600">
                  {u.first_name} {u.last_name}
                </p>
              </div>
              <span
                className={`text-xs font-medium px-3 py-1 rounded-full ${
                  u.role === "admin"
                  ? "text-blue-700"
                  : "text-gray-700"
                }`}
              >
                {u.role}
              </span>
            </li>
          ))}
        </ul>
      )}
    </Card>
  )
}
