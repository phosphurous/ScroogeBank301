<<<<<<< HEAD
import {  useLogin } from "../api/user.query";
=======
import { useLogin } from "../api/user.query";
>>>>>>> 60b16a07fd8c0d571c2af0e44a92b6c5f20a9cd8
import Card from "../components/Card";

export default function AuthPage() {
  const { data, isLoading, isError } = useLogin();
  if (isLoading || isError || !data) {
    return (
      <div>
        <h1>Auth Page</h1>
        <Card>Loading ...</Card>
      </div>
    );
  }
  console.log(data)
  const { auth_url } = data.data
  console.log(auth_url)
  return (
    <div>
      <h1>Auth Page</h1>
      <a
        href={auth_url}
      >
        <button>login</button>
      </a>
    </div>
  );
}
