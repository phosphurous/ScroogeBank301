
import { useAuthenticated } from "../api/user.query";
import Card from "../components/Card";

export default function AuthenticatedPage() {
  const access_token = sessionStorage.getItem("access_token");
  console.log("access_token:", access_token)
  const { data, isLoading, isError } =  useAuthenticated(access_token)

  if (isLoading || isError) {
    return (
      <div>
        <h1>Authenticated page</h1>
        <Card>Fallback page</Card>
      </div>
    );
  }

  console.log(data.message)
  console.log(data.data)
  return (
    <div>
        <h1>Authenticated page</h1>
    </div>
  );
}
