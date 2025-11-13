import { Alert, Spin } from "antd";
import Button from "../components/Button";
import Card from "../components/Card";
import { useLogin } from "../api/user.query";

export default function AuthPage() {
  const { data, isLoading, isError, error } = useLogin();

  return (
    <div className="grid grid-cols-12 mt-12">
      <div className="col-start-5 col-span-4 flex flex-col items-center gap-4">
        <Card className="mt-16 flex flex-col items-center gap-8 p-8">
          {isError && (
            <Alert
              message="Error"
              description={error.message || "An error occurred."}
              type="error"
              showIcon
            />
          )}
          {isLoading ? (
            <Spin data-testid="spinner" />
          ) : (
            <>
              <h1 className="poppins-bold text-3xl text-center w-full tracking-tight">
                Scrooge Global Bank CRM
              </h1>
              <p className="text-sm text-slate-500">
                Secure Partner Access Portal
              </p>
              <a href={data?.data?.auth_url}>
                <Button className="w-full py-4">Login to CRM</Button>
              </a>
              <p className="text-center text-xs text-slate-400">
                All access is logged and protected by Single Sign-On (SSO).
              </p>
            </>
          )}
        </Card>

        <footer className="w-full text-center p-4 text-xs text-slate-400">
          &copy; 2025 Scrooge Global Bank. All Rights Reserved.
        </footer>
      </div>
    </div>
  );
}
