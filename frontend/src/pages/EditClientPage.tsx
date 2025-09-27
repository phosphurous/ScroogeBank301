import Button from "../components/Button";
import Card from "../components/Card";
import {
  Select,
  Form,
  Input,
  Space,
  DatePicker,
  Breadcrumb,
  type FormProps,
  Spin,
} from "antd";
import {
  lengthRule,
  onlyLettersAndSpacesRule,
  requiredRule,
  validateDateRule,
  validateEmailRule,
  validateNumberRule,
} from "../utils/helper";
import { Link, useNavigate, useParams } from "react-router-dom";
import {
  getClientById,
  updateClient,
} from "../api/clients.query";
import dayjs from "dayjs";
import type { Client } from "./ClientsPage";

const { Option } = Select;

const layout = {
  labelCol: { span: 8 },
  wrapperCol: { span: 8 },
};

const tailLayout = {
  wrapperCol: { offset: 8, span: 16 },
};

const prefixSelector = (
  <Form.Item name="countryCode" noStyle rules={[requiredRule]}>
    <Select style={{ width: 90 }}>
      <Option value="+65">+65</Option>
      <Option value="+1">+1 </Option>
      <Option value="+44">+44</Option>
      <Option value="+61">+61</Option>
      <Option value="+91">+91</Option>
      <Option value="+81">+81</Option>
      <Option value="+49">+49</Option>
      <Option value="+33">+33</Option>
      <Option value="+86">+86</Option>
    </Select>
  </Form.Item>
);

export default function EditClientPage() {
  const { clientId } = useParams<{ clientId: string }>();
  const [form] = Form.useForm();
  const navigate = useNavigate();
  const { mutate } = updateClient();

  if (!clientId) {
    return <div>Invalid Client Id</div>;
  }

  const { data: client, isPending, isError, error } = getClientById(clientId);

  if (isPending) {
    return <Spin />;
  }

  if (isError) {
    return <span>{error?.message}</span>;
  }

  if (!client) {
    return <div>Client not found</div>;
  }

  const onFinish: FormProps<Client>["onFinish"] = (values: Client) => {
    mutate({...values, clientId}, {
      onSuccess: () => {
        form.resetFields();
        navigate("/clients");
      },
      onError: (error: Error) => {
        console.log(error.message);
      },
    });
  };

  const onFinishFailed: FormProps<Client>["onFinishFailed"] = (errorInfo) => {
    console.log("Failed:", errorInfo);
  };

  return (
    <Form
      {...layout}
      form={form}
      initialValues={{
        ...client,
        dob: dayjs(client.dob),
      }}
      onFinish={onFinish}
      onFinishFailed={onFinishFailed}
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
                  <a
                    href={`/clients/${client.clientId}`}
                  >{`${client.firstName} ${client.lastName}`}</a>
                ),
              },
              {
                title: "Edit Client",
              },
            ]}
          />
        </div>
        <div className="col-start-3 col-span-8 flex flex-col items-center gap-4">
          <p className="poppins-semibold text-3xl text-center w-full">
            Edit Client
          </p>
          <Card className="w-full">
            <Form.Item<Client>
              label="First Name"
              name="firstName"
              rules={[
                requiredRule,
                ...lengthRule(2, 50),
                onlyLettersAndSpacesRule,
              ]}
            >
              <Input />
            </Form.Item>
            <Form.Item<Client>
              label="Last Name"
              name="lastName"
              rules={[
                requiredRule,
                ...lengthRule(2, 50),
                onlyLettersAndSpacesRule,
              ]}
            >
              <Input />
            </Form.Item>
            <Form.Item<Client>
              label="Date of Birth"
              name="dob"
              rules={[requiredRule, validateDateRule]}
            >
              <DatePicker className="w-full" />
            </Form.Item>
            <Form.Item
              name="phoneNo"
              label="Phone Number"
              rules={[requiredRule, validateNumberRule]}
            >
              <Input addonBefore={prefixSelector} className="w-full" />
            </Form.Item>
            <Form.Item name="gender" label="Gender" rules={[requiredRule]}>
              <Select>
                <Option value="Male">Male</Option>
                <Option value="Female">Female</Option>
                <Option value="Non-binary">Non-binary</Option>
                <Option value="Prefer not to say">Prefer not to say</Option>
              </Select>
            </Form.Item>
            <Form.Item<Client>
              label="Email Address"
              name="email"
              rules={[requiredRule, validateEmailRule]}
            >
              <Input />
            </Form.Item>
            <Form.Item<Client>
              label="Address"
              name="address"
              rules={[requiredRule, ...lengthRule(5, 100)]}
            >
              <Input />
            </Form.Item>
            <Form.Item<Client>
              label="City"
              name="city"
              rules={[requiredRule, ...lengthRule(2, 50)]}
            >
              <Input />
            </Form.Item>
            <Form.Item<Client>
              label="State"
              name="state"
              rules={[requiredRule, ...lengthRule(2, 50)]}
            >
              <Input />
            </Form.Item>
            <Form.Item<Client>
              label="Country"
              name="country"
              rules={[requiredRule, ...lengthRule(2, 50)]}
            >
              <Input />
            </Form.Item>
            <Form.Item<Client>
              label="Postal Code"
              name="postalCode"
              rules={[requiredRule, validateNumberRule, ...lengthRule(4, 10)]}
            >
              <Input />
            </Form.Item>
            <Form.Item {...tailLayout} style={{ marginBottom: 0 }}>
              <Space>
                <Button type="secondary">
                  <Link to="/clients">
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
