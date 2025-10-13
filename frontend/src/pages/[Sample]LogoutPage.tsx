
const LogoutPage = () => {
    sessionStorage.removeItem('access_token');
    sessionStorage.removeItem('refresh_token');
  return (
    <div>
      <h1>logout page</h1>
    </div>
  )
}

export default LogoutPage