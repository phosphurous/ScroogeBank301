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
  message
} from "antd";
import type { Client } from "@/types";
import {
  lengthRule,
  onlyLettersAndSpacesRule,
  requiredRule,
  validateDateRule,
  validateEmailRule,
  validateNumberRule,
} from "../utils/helper";
import { Link, useNavigate } from "react-router-dom";
import { createClient } from "../api/clients.query";
import { formLayout, formTailLayout } from "../utils/layout";

const { Option } = Select;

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

export default function CreateClientPage() {
  const [form] = Form.useForm();
  const { mutateAsync, isPending } = createClient();
  const navigate = useNavigate();
  console.log("hello")

  const onFinish: FormProps<Client>["onFinish"] = async (values: Client) => {
    const payload = { 
      ...values,
      phoneNo: `${values.countryCode}${values.phoneNo}`,
    };

    try {
      await mutateAsync(payload);
      form.resetFields();
      navigate("/clients", { replace: true });
    } catch(err: any) {
      message.error(err?.message ?? "Failed to create client");
    }
    
  };

  const onFinishFailed: FormProps<Client>["onFinishFailed"] = (errorInfo) => {
    console.log("Failed:", errorInfo);
  };

  return (
    <Form
      {...formLayout}
      form={form}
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
                title: "Create Client",
              },
            ]}
          />
        </div>
        <div className="col-start-3 col-span-8 flex flex-col items-center gap-4">
          <p className="poppins-semibold text-3xl text-center w-full">
            Create Client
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
            <Form.Item {...formTailLayout} style={{ marginBottom: 0 }}>
              <Space>
                <Button type="secondary">
                  <Link to="/clients">
                    <p>Cancel</p>
                  </Link>
                </Button>
                <Button htmlType="submit" loading={isPending}>Submit</Button>
              </Space>
            </Form.Item>
          </Card>
        </div>
      </div>
    </Form>
  );
}
