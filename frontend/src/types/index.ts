export type UserRole = "superadmin" | "admin" | "agent"

export type AccountType = "Savings" | "Checking" | "Business" | "Investment" | "Student" | "Joint";
export type AccountStatus = "Active" | "Inactive" | "Pending";

export type TransactionType = "D" | "W"; // D = deposit, W = withdrawal
export type TransactionStatus = "completed" | "pending" | "failed";

export type CrudOperation = "create" | "read" | "update" | "delete";

export type Pagination = {
  page: number;
  size: number;
  q?: string
};

export type User = {
  user_id: string;
  email: string;
  roles: UserRole[];
}

export type Account = {
  accountId: string;
  clientId: string;
  accountType: AccountType;
  accountStatus: AccountStatus;
  openingDate: Date;
  initialDeposit: number;
  currency: string;
  branchId: string;
};

export type Transaction = {
  id: string,
  clientId: string,
  accountId: string,
  transaction: TransactionType,
  amount: number,
  date: Date,
  status: TransactionStatus,
};

export type Client = {
  clientId: string;
  firstName: string;
  lastName: string;
  dob: Date;
  gender: string;
  email: string;
  phoneNo: string;
  address: string;
  city: string;
  state: string;
  country: string;
  postalCode: string;
  countryCode: string;
}

export type Log = {
  crud_operation: CrudOperation;
  attribute_name: string;
  before_value: string;
  after_value: string;
  agent_id: string;
  client_id: string;
  datetime: Date;
}

export type LoginResponse = {
    message:string,
    data: {
        auth_url: string
    } 
}
export type LogoutResponse = {
    message:string,
    data: {
        logout_url: string
    } 
}
export type AuthCallbackResponse = {
    message:string,
    data: {
        access_token: string,
        token_type: string,
        expires_in: number,
        refresh_token: string,
    } 
}

export type CreateUserForm = {
    first_name: string,
    last_name: string,
    email: string,
    role: UserRole
}

export type DisableForm = {
    username: string,
    status: UserStatus
}
type UserStatus = "disabled" | "enabled"

export type ResetPasswordForm = {
    email: string,
}
export type ResetPasswordResponse = {
    message:string,
    data: {
        destination: string | null,
        delivery_medium: string | null,
        attribute_name: string | null,
    } 
}