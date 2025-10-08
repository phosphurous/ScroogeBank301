import { useAuthCallback } from "../api/user.query";
import { useNavigate } from "react-router-dom";
import Card from "../components/Card";
import { useEffect } from "react";

export default function AuthRedirectPage() {
    // Get the full query string from URL
    const queryString = window.location.search; // e.g. "?code=abc123&state=xyz"
    const urlParams = new URLSearchParams(queryString);
    const code = urlParams.get('code');
    console.log('Authorization Code:', code);

    const { data, isLoading, isError } = useAuthCallback(code);
    const navigate = useNavigate();

  useEffect(() => {
    // Redirect after component mounted (end of render)
    if (!isLoading && !isError && data) {
        const { access_token, refresh_token } = data.data
        console.log(data.data)
        sessionStorage.setItem('access_token', access_token);
        sessionStorage.setItem('refresh_token', refresh_token);
        if (access_token && refresh_token) {
            navigate("/");
        }
    }
  }, [navigate, data, isError, isLoading]);

  if (isLoading) {
    return (
      <div>
        <h1>Auth Callback page</h1>
        <Card>Loading ...</Card>
      </div>
    );
  }
  if (isError || !data || !data.data.access_token || !data.data.refresh_token) {
    return (
      <div>
        <h1>Auth Callback page</h1>
        <Card>Error</Card>
      </div>
    );
  }

  return (
    <div>
        <h1>Auth Callback page</h1>
        <Card>Redirecting ...</Card>
    </div>
  );
}
