import { Card } from "antd";
import { useAuthenticated, useCreateUser, useDisableUser } from "../api/user.query";

const UserServicePage = () => {
  return (
    <div>
      <h1>User services</h1>
      <CreateUserComponent/>
      <GetUserComponent/>
      <DisableUserComponent/>
    </div>
  )
}

export default UserServicePage


const CreateUserComponent = () => {
  const access_token = sessionStorage.getItem("access_token");

  const { mutate } = useCreateUser(access_token);

  return (
    <div>
      <button className="border-1 p-2" onClick={() => mutate({
            "email": "hello2@gmail.com",
            "role": "admin"
        }, 
        {
            onSuccess: (res) => {
                console.log(res)
            },
            onError: (err) => {
                console.log(err)
            }
        }
        )}>create user</button>
    </div>
  );
}

const DisableUserComponent = () => {
  const access_token = sessionStorage.getItem("access_token");
  const { mutate } = useDisableUser(access_token);

  return (
    <div>
        {/* username is returned when u create that user */}
        {/* hopefully somebody stores the username somewhere eg. primary key of accounts db since 1 user maps to multiple acc? or else lmk i probably create a get username from email */}
      <button className="border-1 p-2" onClick={() => mutate({
            "username": "66f9af0e-5baf-4d27-a381-4d43bab4493a",
            "status": "disabled"
        }, 
        {
            onSuccess: (res) => {
                console.log(res)
            },
            onError: (err) => {
                console.log(err)
            }
        }
        )}>disable user</button>
    </div>
  );
}

const GetUserComponent = () =>  {
  const access_token = sessionStorage.getItem("access_token");
  const { data, isLoading, isError } =  useAuthenticated(access_token)

  if (isLoading || isError) {
    return (
      <div>
        <Card>Fallback page</Card>
      </div>
    );
  }

  console.log(data.message)
  console.log(data.data)
  return (
    <div>
        <Card>
            <p>Self</p>
            <p>username: {data.data.username}</p>
        </Card>
    </div>
  );
}