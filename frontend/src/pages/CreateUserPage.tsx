import Button from "@/components/Button";
import Card from "@/components/Card";
import { Breadcrumb, Form, Input, Select, Space, type FormProps } from "antd";
import { Link, useNavigate } from "react-router-dom"
import { lengthRule, onlyLettersAndSpacesRule, requiredRule, validateEmailRule } from "@/utils/helper";
import { createUser } from "@/api/users.query";

type CurrentUserCtx = {
  role: "admin" | "agent";
  isRootAdmin: boolean;
}

type CreateUserInput = {
  firstName: string;
  lastName: string;
  email: string;
  role: "admin" | "agent";
};

const { Option } = Select;

const layout = {
  labelCol: {span: 8},
  wrapperCol: {span: 8},
};

const tailLayout = {
  wrapperCol: {offset: 8, span: 16},
};

export default function CreateUserPage(props?: Partial<CurrentUserCtx>) {
  const currentUserRole: "admin" | "agent" = props?.role ?? "admin";
  const isRootAdmin: boolean = props?.isRootAdmin ?? false;

  const [form] = Form.useForm<CreateUserInput>()
  const { mutate } = createUser();
  const navigate = useNavigate();
  
  if (currentUserRole !== "admin") {
    return (
      <div className="grid grid-cols-12">
        <div className="col-start-3 col-span-8 my-8">
          <Breadcrumb 
            items={[
              {title: <a href="/users">Users</a>},
              {title: "Create User"},
            ]}
          />
        </div>
        <div className="col-start-4 col-span-6">
            <Card>
              <p className="text-lg font-semibold mb-2">Unauthorized</p>
              <p className="text-sm text-gray-600">Only admins can create users. If you think this is a mistake, contact an administrator.</p>
              <div className="mt-4">
                <Button>
                  <Link to="/users">
                    <p>Back to Users Page</p>
                  </Link>
                </Button>
              </div>
            </Card>
        </div>
      </div>
    )
  }

  const onFinish: FormProps<CreateUserInput>["onFinish"] = (values: any) => {
    const payload = isRootAdmin ? values : { ...values, role: "agent" as const }

    mutate(payload, {
      onSuccess: () => {
        form.resetFields();
        navigate("/users");
      },
      onError(error: any) {
        console.error("Failed to create user: ", error?.message ?? error)
      },
    })
  }

  const onFinishFailed: FormProps<CreateUserInput>["onFinishFailed"] = (errorInfo: any) => {
    console.log("Form failed: ", errorInfo)
  }

  return (
    <Form
      {...layout}
      form={form}
      onFinish={onFinish}
      onFinishFailed={onFinishFailed}
      scrollToFirstError={{ behavior: "instant", block: "end", focus: true }}
      initialValues={{
        role: "agent"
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

            <Card className="w-full">
              <Form.Item<CreateUserInput>
                label="First Name"
                name="firstName"
                rules={[requiredRule, ...lengthRule(2, 50), onlyLettersAndSpacesRule]}
              > 
                <Input />
              </Form.Item>

              <Form.Item<CreateUserInput>
                label="Last Name"
                name="lastName"
                rules={[requiredRule, ...lengthRule(2, 50), onlyLettersAndSpacesRule]}
              >
                <Input />
              </Form.Item>

              <Form.Item<CreateUserInput>
                label="Email"
                name="email"
                rules={[requiredRule, validateEmailRule]}
              >
                <Input />
              </Form.Item>

              <Form.Item<CreateUserInput>
                label="Role"
                name="role"
                rules={[requiredRule]}
                tooltip={
                  isRootAdmin
                    ? "Root Admin can create both Admins and Agents"
                    : "Only Root Admins can create Admins"
                }
              >
                <Select disabled={!isRootAdmin}>
                  <Option value="agent">Agent</Option>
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
  )
}