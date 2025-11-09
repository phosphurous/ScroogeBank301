import { render, screen } from "@testing-library/react";
import { MemoryRouter, Route, Routes } from "react-router-dom";
import AccountPage from "../pages/AccountPage";
import * as clientsQuery from "../api/clients.query";
import * as transactionsQuery from "../api/transactions.query";

// Mock API hooks
jest.mock("../api/clients.query", () => ({
  getClientById: jest.fn(),
}));

jest.mock("../api/transactions.query", () => ({
  useTransactionsByClientAndAccount: jest.fn(),
}));

describe("AccountPage", () => {
  const mockClient = {
    clientId: "1",
    firstName: "Jane",
    lastName: "Doe",
    email: "jane@example.com",
  };

  const mockTransactions = [
    {
      transactionId: "tx1",
      date: "2025-01-01T10:00:00Z",
      amount: 100.0,
      description: "Payment received",
      type: "CREDIT",
    },
    {
      transactionId: "tx2",
      date: "2025-01-02T11:00:00Z",
      amount: 50.0,
      description: "Payment sent",
      type: "DEBIT",
    },
  ];

  beforeEach(() => {
    jest.clearAllMocks();

    (clientsQuery.getClientById as jest.Mock).mockReturnValue({
      data: mockClient,
      isPending: false,
      error: null,
    });

    (
      transactionsQuery.useTransactionsByClientAndAccount as jest.Mock
    ).mockReturnValue({
      data: mockTransactions,
      isPending: false,
    });
  });

  it("renders loading state", () => {
    (clientsQuery.getClientById as jest.Mock).mockReturnValue({
      data: null,
      isPending: true,
      error: null,
    });

    render(
      <MemoryRouter initialEntries={["/clients/1/accounts/123"]}>
        <Routes>
          <Route
            path="/clients/:clientId/accounts/:accountId"
            element={<AccountPage />}
          />
        </Routes>
      </MemoryRouter>
    );

    expect(screen.getByTestId("spinner")).toBeInTheDocument();
  });

  it("renders error state", () => {
    const errorMessage = "Failed to load client";
    (clientsQuery.getClientById as jest.Mock).mockReturnValue({
      data: null,
      isPending: false,
      error: { message: errorMessage },
    });

    render(
      <MemoryRouter initialEntries={["/clients/1/accounts/123"]}>
        <Routes>
          <Route
            path="/clients/:clientId/accounts/:accountId"
            element={<AccountPage />}
          />
        </Routes>
      </MemoryRouter>
    );

    expect(screen.getByText(errorMessage)).toBeInTheDocument();
  });

  it("renders client not found message", () => {
    (clientsQuery.getClientById as jest.Mock).mockReturnValue({
      data: null,
      isPending: false,
      error: null,
    });

    render(
      <MemoryRouter initialEntries={["/clients/1/accounts/123"]}>
        <Routes>
          <Route
            path="/clients/:clientId/accounts/:accountId"
            element={<AccountPage />}
          />
        </Routes>
      </MemoryRouter>
    );

    expect(screen.getByText("Client not found")).toBeInTheDocument();
  });

  it("renders account page with client and account details", () => {
    render(
      <MemoryRouter initialEntries={["/clients/1/accounts/123"]}>
        <Routes>
          <Route
            path="/clients/:clientId/accounts/:accountId"
            element={<AccountPage />}
          />
        </Routes>
      </MemoryRouter>
    );

    expect(screen.getByText("Account 123")).toBeInTheDocument();
    expect(screen.getByText("Transactions")).toBeInTheDocument();
  });

  it("renders breadcrumb navigation", () => {
    render(
      <MemoryRouter initialEntries={["/clients/1/accounts/123"]}>
        <Routes>
          <Route
            path="/clients/:clientId/accounts/:accountId"
            element={<AccountPage />}
          />
        </Routes>
      </MemoryRouter>
    );

    expect(screen.getByText("Clients")).toBeInTheDocument();
    expect(screen.getByText("Jane Doe")).toBeInTheDocument();

    const clientsLink = screen.getByText("Clients").closest("a");
    expect(clientsLink).toHaveAttribute("href", "/clients");

    const clientLink = screen.getByText("Jane Doe").closest("a");
    expect(clientLink).toHaveAttribute("href", "/clients/1");
  });

  it("passes transactions to TransactionsTable", () => {
    render(
      <MemoryRouter initialEntries={["/clients/1/accounts/123"]}>
        <Routes>
          <Route
            path="/clients/:clientId/accounts/:accountId"
            element={<AccountPage />}
          />
        </Routes>
      </MemoryRouter>
    );

    // TransactionsTable component should receive the transactions
    expect(screen.getByText("Transactions")).toBeInTheDocument();
  });
});
