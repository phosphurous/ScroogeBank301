import type { Account } from "../components/AccountsTable";
import Button from "../components/Button";
import Card from "../components/Card";
import {
  Select,
  Form,
  Space,
  Breadcrumb,
  Spin,
  DatePicker,
  InputNumber,
  Input,
  type FormProps,
} from "antd";
import {
  requiredRule,
  validateDateRule,
  validateNumberRule,
} from "../utils/helper";
import { Link, useNavigate, useParams } from "react-router-dom";
import { createAccount, getClientById } from "../api/clients.query";
import dayjs from "dayjs";

const { Option } = Select;

const layout = {
  labelCol: { span: 8 },
  wrapperCol: { span: 8 },
};

const tailLayout = {
  wrapperCol: { offset: 8, span: 16 },
};

const currencies = ["SGD", "USD", "EUR", "JPY", "GBP", "AUD", "CAD"];

export default function CreateAccountPage() {
  const [form] = Form.useForm();
  const navigate = useNavigate();
  const { mutate } = createAccount();
  const { clientId } = useParams<{ clientId: string }>();

  if (!clientId) {
    return <div>Invalid Client Id</div>;
  }

  const { data: client, isPending, error } = getClientById(clientId);

  if (isPending) return <Spin />;
  if (error) return <div>{error.message}</div>;
  if (!client) return <div>Client not found</div>;

  const onFinish: FormProps<Account>["onFinish"] = (values: Account) => {
    values.clientId = clientId;
    console.log(values)
    mutate(values, {
      onSuccess: () => {
        form.resetFields();
        navigate("/clients");
      },
      onError: (error: Error) => {
        console.log(error.message);
      },
    });
  };

  const onFinishFailed: FormProps<Account>["onFinishFailed"] = (errorInfo) => {
    console.log("Failed:", errorInfo);
  };

  return (
    <Form
      {...layout}
      form={form}
      onFinish={onFinish}
      onFinishFailed={onFinishFailed}
      initialValues={{ openingDate: dayjs(), initialDeposit: 0 }}
      scrollToFirstError={{ behavior: "instant", block: "end", focus: true }}
    >
      <div className="grid grid-cols-12">
        <div className="col-start-2 col-span-10 my-8">
          <Breadcrumb
            items={[
              {
                title: <a href="/clients">Clients</a>,
              },
              {
                title: (
                  <a href={`/clients/${clientId}`}>
                    {client.firstName} {client.lastName}
                  </a>
                ),
              },
              {
                title: "Create Account",
              },
            ]}
          />
        </div>
        <div className="col-start-3 col-span-8 flex flex-col items-center gap-4">
          <p className="poppins-semibold text-3xl text-center w-full">
            Create Account
          </p>
          <Card className="w-full">
            <Form.Item<Account>
              name="accountType"
              label="Account Type"
              rules={[requiredRule]}
            >
              <Select>
                <Option value="Savings">Savings</Option>
                <Option value="Checking">Checking</Option>
                <Option value="Business">Business</Option>
              </Select>
            </Form.Item>
            <Form.Item<Account>
              name="accountStatus"
              label="Account Status"
              rules={[requiredRule]}
            >
              <Select>
                <Option value="Active">Active</Option>
                <Option value="Inactive">Inactive</Option>
                <Option value="Pending">Pending</Option>
              </Select>
            </Form.Item>
            <Form.Item<Account>
              label="Opening Date"
              name="openingDate"
              rules={[requiredRule, validateDateRule]}
            >
              <DatePicker className="w-full" />
            </Form.Item>
            <Form.Item<Account>
              label="Initial Deposit"
              name="initialDeposit"
              rules={[requiredRule, validateNumberRule]}
            >
              <InputNumber min={0} style={{ width: "100%" }} />
            </Form.Item>
            <Form.Item<Account>
              name="currency"
              label="Currency"
              rules={[requiredRule]}
            >
              <Select>
                {currencies.map((c) => (
                  <Select.Option key={c} value={c}>
                    {c}
                  </Select.Option>
                ))}
              </Select>
            </Form.Item>
            <Form.Item<Account>
              label="Branch ID"
              name="branchId"
              rules={[requiredRule]}
            >
              <Input />
            </Form.Item>
            <Form.Item {...tailLayout} style={{ marginBottom: 0 }}>
              <Space>
                <Button type="secondary">
                  <Link to={`/clients/${clientId}`}>
                    <p>Cancel</p>
                  </Link>
                </Button>
                <Button htmlType="submit">Submit</Button>
              </Space>
            </Form.Item>
          </Card>
        </div>
      </div>
    </Form>
  );
}
