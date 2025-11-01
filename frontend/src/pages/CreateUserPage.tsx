import Button from "@/components/Button";
import Card from "@/components/Card";
import {
  Breadcrumb,
  Form,
  Input,
  Select,
  Space,
  type FormProps,
  Alert,
  message,
} from "antd";
import { Link, useNavigate } from "react-router-dom";
import { requiredRule, validateEmailRule } from "@/utils/helper";
import { useCreateUser } from "@/api/user.query";
import type { CreateUserForm } from "@/types";
import { useState } from "react";
import { useAuth } from "@/context/AuthContext";

const { Option } = Select;

const layout = {
  labelCol: { span: 8 },
  wrapperCol: { span: 8 },
};

const tailLayout = {
  wrapperCol: { offset: 8, span: 16 },
};

export default function CreateUserPage() {
  const { hasRole } = useAuth();

  // const isRootAdmin: boolean = props?.isRootAdmin ?? false;
  const isRootAdmin: boolean = hasRole(["superadmin"]);

  const [form] = Form.useForm<CreateUserForm>();
  const { mutate } = useCreateUser();
  const navigate = useNavigate();

  const [submitError, setSubmitError] = useState(null);

  const onFinish: FormProps<CreateUserForm>["onFinish"] = (values: any) => {
    setSubmitError(null);

    const payload = isRootAdmin
      ? values
      : { ...values, role: "agent" as const };
    console.log(payload);

    mutate(payload, {
      onSuccess: (res) => {
        form.resetFields();
        navigate("/users");
        console.log(res);
      },
      onError(error: any) {
        const msg = error?.message ?? "Failed to create user.";
        setSubmitError(msg);
        message.error(msg);
        console.error("Failed to create user: ", msg);
      },
    });
  };

  const onFinishFailed: FormProps<CreateUserForm>["onFinishFailed"] = (
    errorInfo: any
  ) => {
    message.error("Please fix the errors below.");
    console.log("Form failed: ", errorInfo);
  };

  return (
    <Form
      {...layout}
      form={form}
      onFinish={onFinish}
      onFinishFailed={onFinishFailed}
      scrollToFirstError={{ behavior: "instant", block: "end", focus: true }}
      initialValues={{
        role: "agent",
      }}
    >
      <div className="grid grid-cols-12">
        <div className="col-start-2 col-span-10 my-8">
          <Breadcrumb
            items={[
              { title: <a href="/users">Users</a> },
              { title: "Create User" },
            ]}
          />
        </div>

        <div className="col-start-3 col-span-8 flex flex-col items-center gap-4">
          <p className="poppins-semibold text-3xl text-center w-full">
            Create User
          </p>

          {submitError && (
            <Alert
              type="error"
              showIcon
              message="Submission failed"
              description={submitError}
              className="w-full"
            />
          )}

          <Card className="w-full">
            <Form.Item<CreateUserForm>
              label="Email"
              name="email"
              rules={[requiredRule, validateEmailRule]}
            >
              <Input />
            </Form.Item>

            <Form.Item<CreateUserForm>
              label="Role"
              name="role"
              rules={[requiredRule]}
              tooltip={
                isRootAdmin
                  ? "Root Admin can create both Admins and Agents"
                  : "Only Root Admins can create Admins"
              }
            >
              <Select disabled>
                <Option value="agent" disabled={isRootAdmin}>
                  Agent
                </Option>
                <Option value="admin" disabled={!isRootAdmin}>
                  Admin
                </Option>
              </Select>
            </Form.Item>

            <Form.Item {...tailLayout} style={{ marginBottom: 0 }}>
              <Space>
                <Button type="secondary">
                  <Link to="/users">
                    <p>Cancel</p>
                  </Link>
                </Button>
                <Button htmlType="submit">Create</Button>
              </Space>
            </Form.Item>
          </Card>
        </div>
      </div>
    </Form>
  );
}
