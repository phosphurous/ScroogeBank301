import { useLogin, useLogout } from "../api/user.query";
import Card from "../components/Card";

export default function AuthPage() {
  return <>
    <h1>Auth Page</h1>
    <LoginComponent/>
    <LogoutComponent/>
  </>
}

const LoginComponent = () => {
  const { data, isLoading, isError } = useLogin();
  if (isLoading || isError || !data) {
    return (
      <div>
        <h2>Logout component</h2>
        <Card>Loading ...</Card>
      </div>
    );
  }
  console.log(data)
  const { auth_url } = data.data
  console.log(auth_url)
  return (
    <div>
      <h2>Logout component</h2>
      <a
        href={auth_url}
      >
        <button className="border-1 p-2">login</button>
      </a>
    </div>
  );
}

const LogoutComponent = () => {
  const { data, isLoading, isError } = useLogout();
  if (isLoading || isError || !data) {
    return (
      <div>
        <h2>Logout component</h2>
        <Card>Loading ...</Card>
      </div>
    );
  }
  console.log(data)
  const { logout_url } = data.data
  console.log(logout_url)
  return (
    <div>
      <h2>Logout component</h2>
      <a
        href={logout_url}
      >
        <button className="border-1 p-2">logout</button>
      </a>
    </div>
  );
}