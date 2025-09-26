import { render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import ClientPage from "../pages/ClientPage";
import * as clientsQuery from "../api/clients.query";

// Mock useParams
jest.mock("react-router-dom", () => ({
  ...jest.requireActual("react-router-dom"),
  useParams: () => ({ clientId: "1" }),
}));

// Mock API hook
jest.mock("../api/clients.query", () => ({
  getClientById: jest.fn(),
}));

// Mock child components
jest.mock("../components/ClientDetailsCard", () => ({
  __esModule: true,
  default: ({ data }: any) => <div>ClientDetailsCard: {data.firstName}</div>,
}));

jest.mock("../components/AccountsTable", () => ({
  __esModule: true,
  default: ({ data }: any) => <div>AccountsTable: {data?.length}</div>,
}));

jest.mock("../components/Button", () => ({
  __esModule: true,
  default: ({ children }: any) => <button>{children}</button>,
}));

describe("ClientPage", () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });

  it("renders client data", async () => {
    (clientsQuery.getClientById as jest.Mock).mockReturnValue({
      data: {
        firstName: "Jane",
        lastName: "Doe",
        accounts: [{ id: 1 }, { id: 2 }],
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
    expect(screen.getByText("ClientDetailsCard: Jane")).toBeInTheDocument();
    expect(screen.getByText("AccountsTable: 2")).toBeInTheDocument();
    expect(screen.getByText("+ Create Account")).toBeInTheDocument();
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
