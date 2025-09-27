import { render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import ClientPage from "../pages/ClientPage";
import * as clientsQuery from "../api/clients.query";

// Mock useParams
jest.mock("react-router-dom", () => ({
  ...jest.requireActual("react-router-dom"),
  useParams: () => ({ clientId: "1" }),
  useNavigate: () => jest.fn(),
}));

// Mock API hook
jest.mock("../api/clients.query", () => ({
  getClientById: jest.fn(),
  getClientAccounts: jest.fn(),
}));

// Mock AntD Popconfirm to auto-confirm
jest.mock("antd", () => {
  const antd = jest.requireActual("antd");
  return {
    ...antd,
    Table: ({ dataSource, columns }: any) => (
      <div>
        {dataSource.map((item: any, rowIndex: number) =>
          columns.map((col: any, colIndex: number) => {
            const value = item[col.dataIndex];
            return (
              <span
                key={`${item.accountId || rowIndex}-${col.key || colIndex}`}
              >
                {col.render ? col.render(value, item, rowIndex) : value}
              </span>
            );
          })
        )}
      </div>
    ),
  };
});

describe("ClientPage", () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });

  it("renders client data", async () => {
    (clientsQuery.getClientById as jest.Mock).mockReturnValue({
      data: {
        clientId: "1",
        firstName: "Jane",
        lastName: "Doe",
        email: "jane@example.com",
        phoneNo: "123456",
        countryCode: "+65",
      },
      isPending: false,
      error: null,
    });

    (clientsQuery.getClientAccounts as jest.Mock).mockReturnValue({
      data: {
        items: [
          {
            accountId: "1",
            accountType: "Savings",
            accountStatus: "Active",
            openingDate: "2020-01-15",
            initialDeposit: 1000.0,
            currency: "SGD",
            branchId: "BR001",
          },
        ],
      },
      isPending: false,
      error: null,
    });

    render(
      <MemoryRouter>
        <ClientPage />
      </MemoryRouter>
    );

    expect(screen.getByTestId("client-name")).toHaveTextContent("Jane Doe");
    expect(screen.getByText("+ Create Account")).toBeInTheDocument();
    expect(screen.getByText("jane@example.com")).toBeInTheDocument();
    expect(screen.getByText("+65123456")).toBeInTheDocument();

    expect(screen.getByText("Savings")).toBeInTheDocument();
    expect(screen.getByText("Active")).toBeInTheDocument();
    expect(screen.getByText("SGD")).toBeInTheDocument();
    expect(screen.getByText("BR001")).toBeInTheDocument();
  });

  it("renders loading state", () => {
    (clientsQuery.getClientById as jest.Mock).mockReturnValue({
      data: null,
      isPending: true,
      error: null,
    });

    render(
      <MemoryRouter>
        <ClientPage />
      </MemoryRouter>
    );

    expect(document.querySelector('[aria-busy="true"]')).toBeInTheDocument(); // Antd Spin
  });

  it("renders error state", () => {
    (clientsQuery.getClientById as jest.Mock).mockReturnValue({
      data: null,
      isPending: false,
      error: { message: "Failed to fetch" },
    });

    render(
      <MemoryRouter>
        <ClientPage />
      </MemoryRouter>
    );

    expect(screen.getByText("Failed to fetch")).toBeInTheDocument();
  });
});
