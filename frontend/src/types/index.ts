export type AccountType = "Savings" | "Checking" | "Business";
export type AccountStatus = "Active" | "Inactive" | "Pending";

export type TransactionType = "D" | "W"; // D = deposit, W = withdrawal
export type TransactionStatus = "completed" | "pending" | "failed";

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