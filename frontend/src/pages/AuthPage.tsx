import { useHealthCheck } from "../api/user.query";
import Card from "../components/Card";

export default function AuthPage() {
  const { data, isLoading, isError } = useHealthCheck();
  if (isLoading || isError) {
    return (
      <div>
        <h1>Auth Page</h1>
        <Card>Loading ...</Card>
      </div>
    );
  }
  console.log(data)
  return (
    <div>
      <h1>Auth Page</h1>
      <Card>Hello</Card>
    </div>
  );
}
