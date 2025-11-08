import { render, screen } from "@testing-library/react";
import { MemoryRouter, Route, Routes } from "react-router-dom";
import ClientPage from "../pages/ClientPage";
import * as clientsQuery from "../api/clients.query";
import userEvent from "@testing-library/user-event";

// Mock react-router-dom navigate
const mockNavigate = jest.fn();
jest.mock("react-router-dom", () => ({
  ...jest.requireActual("react-router-dom"),
  useNavigate: () => mockNavigate,
}));

// Mock API hooks
jest.mock("../api/clients.query", () => ({
  getClientById: jest.fn(),
  getClientAccounts: jest.fn(),
  deleteAccount: jest.fn(),
}));

// Mock AntD Table
jest.mock("antd", () => {
  const antd = jest.requireActual("antd");
  return {
    ...antd,
    Table: ({ dataSource, columns, onRow }: any) => (
      <div>
        {dataSource.map((item: any, rowIndex: number) => (
          <div
            key={item.accountId || rowIndex}
            onClick={() => onRow?.(item)?.onClick?.()}
            data-testid={`table-row-${item.accountId}`}
          >
            {columns.map((col: any, colIndex: number) => {
              const value = item[col.dataIndex];
              return (
                <span
                  key={`${item.accountId || rowIndex}-${col.key || colIndex}`}
                >
                  {col.render ? col.render(value, item, rowIndex) : value}
                </span>
              );
            })}
          </div>
        ))}
      </div>
    ),
  };
});

describe("ClientPage", () => {
  const mockDeleteMutate = jest.fn();
  const mockClient = {
    clientId: "1",
    firstName: "Jane",
    lastName: "Doe",
    email: "jane@example.com",
    phoneNo: "123456",
    countryCode: "+65",
    dob: "1990-01-01",
    gender: "Female",
    address: "123 Test St",
    city: "Singapore",
    state: "Central",
    country: "Singapore",
    postalCode: "123456",
  };

  const mockAccounts = {
    items: [
      {
        accountId: "acc1",
        accountType: "Savings",
        accountStatus: "Active",
        openingDate: "2020-01-15",
        initialDeposit: 1000.0,
        currency: "SGD",
        branchId: "BR001",
      },
      {
        accountId: "acc2",
        accountType: "Checking",
        accountStatus: "Inactive",
        openingDate: "2021-03-20",
        initialDeposit: 500.0,
        currency: "USD",
        branchId: "BR002",
      },
    ],
    total: 2,
  };

  beforeEach(() => {
    jest.clearAllMocks();

    (clientsQuery.getClientById as jest.Mock).mockReturnValue({
      data: mockClient,
      isPending: false,
      error: null,
    });

    (clientsQuery.getClientAccounts as jest.Mock).mockReturnValue({
      data: mockAccounts,
      isPending: false,
    });

    (clientsQuery.deleteAccount as jest.Mock).mockReturnValue({
      mutate: mockDeleteMutate,
    });
  });

  it("renders loading state", () => {
    (clientsQuery.getClientById as jest.Mock).mockReturnValue({
      data: null,
      isPending: true,
      error: null,
    });

    render(
      <MemoryRouter initialEntries={["/clients/1"]}>
        <Routes>
          <Route path="/clients/:clientId" element={<ClientPage />} />
        </Routes>
      </MemoryRouter>
    );

    expect(screen.getByTestId("spinner")).toBeInTheDocument();
  });

  it("renders error state", () => {
    const errorMessage = "Failed to fetch client";
    (clientsQuery.getClientById as jest.Mock).mockReturnValue({
      data: null,
      isPending: false,
      error: { message: errorMessage },
    });

    render(
      <MemoryRouter initialEntries={["/clients/1"]}>
        <Routes>
          <Route path="/clients/:clientId" element={<ClientPage />} />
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
      <MemoryRouter initialEntries={["/clients/1"]}>
        <Routes>
          <Route path="/clients/:clientId" element={<ClientPage />} />
        </Routes>
      </MemoryRouter>
    );

    expect(screen.getByText("Client not found")).toBeInTheDocument();
  });

  it("renders client details and accounts", () => {
    render(
      <MemoryRouter initialEntries={["/clients/1"]}>
        <Routes>
          <Route path="/clients/:clientId" element={<ClientPage />} />
        </Routes>
      </MemoryRouter>
    );

    // Client name
    expect(screen.getByTestId("client-name")).toHaveTextContent("Jane Doe");

    // Client details
    expect(screen.getByText("jane@example.com")).toBeInTheDocument();
    expect(screen.getByText("+65123456")).toBeInTheDocument();

    // Account section
    expect(screen.getByText("Accounts")).toBeInTheDocument();
    expect(screen.getByText("+ Create Account")).toBeInTheDocument();

    // Account data
    expect(screen.getByText("Savings")).toBeInTheDocument();
    expect(screen.getByText("Active")).toBeInTheDocument();
    expect(screen.getByText("SGD")).toBeInTheDocument();
    expect(screen.getByText("BR001")).toBeInTheDocument();

    expect(screen.getByText("Checking")).toBeInTheDocument();
    expect(screen.getByText("Inactive")).toBeInTheDocument();
    expect(screen.getByText("USD")).toBeInTheDocument();
    expect(screen.getByText("BR002")).toBeInTheDocument();
  });

  it("renders breadcrumb navigation", () => {
    render(
      <MemoryRouter initialEntries={["/clients/1"]}>
        <Routes>
          <Route path="/clients/:clientId" element={<ClientPage />} />
        </Routes>
      </MemoryRouter>
    );

    expect(screen.getByText("Clients")).toBeInTheDocument();

    const clientsLink = screen.getByText("Clients").closest("a");
    expect(clientsLink).toHaveAttribute("href", "/clients");
  });

  it("renders create account button with correct link", () => {
    render(
      <MemoryRouter initialEntries={["/clients/1"]}>
        <Routes>
          <Route path="/clients/:clientId" element={<ClientPage />} />
        </Routes>
      </MemoryRouter>
    );

    const createAccountLink = screen
      .getByText("+ Create Account")
      .closest("a");
    expect(createAccountLink).toHaveAttribute(
      "href",
      "/clients/1/accounts/create"
    );
  });

  it("navigates to account page when account row is clicked", async () => {
    render(
      <MemoryRouter initialEntries={["/clients/1"]}>
        <Routes>
          <Route path="/clients/:clientId" element={<ClientPage />} />
        </Routes>
      </MemoryRouter>
    );

    const accountRow = screen.getByTestId("table-row-acc1");
    await userEvent.click(accountRow);

    expect(mockNavigate).toHaveBeenCalledWith("/clients/1/accounts/acc1");
  });

  it("renders delete action for each account", () => {
    render(
      <MemoryRouter initialEntries={["/clients/1"]}>
        <Routes>
          <Route path="/clients/:clientId" element={<ClientPage />} />
        </Routes>
      </MemoryRouter>
    );

    const deleteLinks = screen.getAllByText("Delete");
    expect(deleteLinks).toHaveLength(2);
  });

  it("renders loading state for accounts table", () => {
    (clientsQuery.getClientAccounts as jest.Mock).mockReturnValue({
      data: mockAccounts,
      isPending: true,
    });

    render(
      <MemoryRouter initialEntries={["/clients/1"]}>
        <Routes>
          <Route path="/clients/:clientId" element={<ClientPage />} />
        </Routes>
      </MemoryRouter>
    );

    // Spin component should be rendered
    expect(screen.getByTestId("spinner")).toBeInTheDocument();
  });

  it("renders account type with correct tags", () => {
    render(
      <MemoryRouter initialEntries={["/clients/1"]}>
        <Routes>
          <Route path="/clients/:clientId" element={<ClientPage />} />
        </Routes>
      </MemoryRouter>
    );

    expect(screen.getByText("Savings")).toBeInTheDocument();
    expect(screen.getByText("Checking")).toBeInTheDocument();
  });

  it("renders account status with correct tags", () => {
    render(
      <MemoryRouter initialEntries={["/clients/1"]}>
        <Routes>
          <Route path="/clients/:clientId" element={<ClientPage />} />
        </Routes>
      </MemoryRouter>
    );

    expect(screen.getByText("Active")).toBeInTheDocument();
    expect(screen.getByText("Inactive")).toBeInTheDocument();
  });
});
