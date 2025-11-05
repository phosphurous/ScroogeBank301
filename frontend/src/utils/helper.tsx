import type { Rule } from "antd/es/form";

export function classNames(...classes: Array<string>) {
  return classes.filter(Boolean).join(" ");
}

export const requiredRule: Rule = {
  required: true,
  message: `This field is required!`,
};

export const lengthRule = (min: number, max: number): Rule[] => [
  {
    min,
    message: `Must be at least ${min} characters long`,
  },
  {
    max,
    message: `Must not be longer than ${max} characters`,
  },
];

export const onlyLettersAndSpacesRule: Rule = {
  pattern: /^[A-Za-z\s]+$/,
  message: "Must only contain letters and spaces",
};

export const validateEmailRule: Rule = {
  type: "email",
  message: `Please enter a valid email!`,
};

export const validateNumberRule = {
  validator(_: any, value: string) {
    if (!value || /^\d+$/.test(value)) {
      return Promise.resolve();
    }
    return Promise.reject(new Error("Please enter only numbers"));
  },
};

export const validateDateRule: Rule = {
  validator: (_, value: Date) => {
    if (!value) return Promise.resolve();

    const today = new Date();
    const dob = new Date(value);
    if (dob >= today) {
      return Promise.reject(new Error("Date must be in the past"));
    }
    return Promise.resolve();
  },
};

export function getJwtPayload<T = Record<string, any>>(token?: string | null): T | null {
  if (!token) {
    return null
  }
  const [, payload] = token.split(".")
  return JSON.parse(atob(payload)) as T
}

export function getUserIdFromToken(token?: string | null): string | null {
  const p = getJwtPayload(token)
  if (!p) {
    return null
  }
  console.log(p)
  return null
}