import { render, screen, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { BrowserRouter } from "react-router-dom";
import userEvent from "@testing-library/user-event";
import ClientsPage from "../pages/ClientsPage";
import { getClients, deleteClient, usePrefetchClientPage } from "../api/clients.query";
import type { Client } from "@/types";

// Mock the API functions
jest.mock("../api/clients.query", () => ({
  getClients: jest.fn(),
  deleteClient: jest.fn(),
  usePrefetchClientPage: jest.fn(),
}));

jest.mock("react-router-dom", () => ({
  ...jest.requireActual("react-router-dom"),
  useNavigate: jest.fn(),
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

const mockGetClients = getClients as jest.MockedFunction<typeof getClients>;
const mockDeleteClient = deleteClient as jest.MockedFunction<typeof deleteClient>;
const mockUsePrefetchClientPage = usePrefetchClientPage as jest.MockedFunction<
  typeof usePrefetchClientPage
>;
const mockNavigate = jest.fn();

// Mock data
const mockClients: Client[] = [
  {
    clientId: "1",
    firstName: "John",
    lastName: "Doe",
    dob: new Date("1990-01-15"),
    gender: "Male",
    email: "john.doe@example.com",
    phoneNo: "1234567",
    countryCode: "+1",
    address: "123 Main St",
    city: "New York",
    state: "NY",
    country: "USA",
    postalCode: "10001",
  },
  {
    clientId: "2",
    firstName: "Jane",
    lastName: "Smith",
    dob: new Date("1985-05-20"),
    gender: "Female",
    email: "jane.smith@example.com",
    phoneNo: "7654321",
    countryCode: "+44",
    address: "456 Oak Ave",
    city: "London",
    state: "England",
    country: "UK",
    postalCode: "SW1A 1AA",
  },
];

const mockResponse = {
  items: mockClients,
  total: 2,
  page: 0,
  size: 5,
};

describe("ClientsPage", () => {
  let queryClient: QueryClient;

  beforeEach(() => {
    queryClient = new QueryClient({
      defaultOptions: {
        queries: { retry: false },
        mutations: { retry: false },
      },
    });

    // Setup default mocks
    mockGetClients.mockReturnValue({
      data: mockResponse,
      isPending: false,
      isError: false,
      error: null,
    } as any);

    mockDeleteClient.mockReturnValue({
      mutate: jest.fn(),
      isPending: false,
    } as any);

    mockUsePrefetchClientPage.mockReturnValue(Promise.resolve());

    const { useNavigate } = require("react-router-dom");
    useNavigate.mockReturnValue(mockNavigate);
  });

  afterEach(() => {
    jest.clearAllMocks();
  });

  const renderComponent = () => {
    return render(
      <QueryClientProvider client={queryClient}>
        <BrowserRouter>
          <ClientsPage />
        </BrowserRouter>
      </QueryClientProvider>
    );
  };

  describe("Rendering", () => {
    it("should render the page title", () => {
      renderComponent();
      expect(screen.getByText("Clients")).toBeInTheDocument();
    });

    it("should render the search input", () => {
      renderComponent();
      expect(screen.getByPlaceholderText("Search")).toBeInTheDocument();
    });

    it("should render the create client button", () => {
      renderComponent();
      expect(screen.getByText("+ Create Client")).toBeInTheDocument();
    });

    it("should render the clients table with data", () => {
      renderComponent();
      expect(screen.getByText("John")).toBeInTheDocument();
      expect(screen.getByText("Doe")).toBeInTheDocument();
      expect(screen.getByText("Jane")).toBeInTheDocument();
      expect(screen.getByText("Smith")).toBeInTheDocument();
    });
  });

  describe("Table Columns", () => {
    it("should format phone numbers correctly", () => {
      renderComponent();
      expect(screen.getByText("+11234567")).toBeInTheDocument();
      expect(screen.getByText("+447654321")).toBeInTheDocument();
    });

    it("should display edit and delete actions", () => {
      renderComponent();
      const editLinks = screen.getAllByText("Edit");
      const deleteLinks = screen.getAllByText("Delete");
      
      expect(editLinks).toHaveLength(2);
      expect(deleteLinks).toHaveLength(2);
    });
  });

  describe("Search Functionality", () => {
    it("should update search input on typing", async () => {
      const user = userEvent.setup();
      renderComponent();

      const searchInput = screen.getByPlaceholderText("Search");
      await user.type(searchInput, "John");

      expect(searchInput).toHaveValue("John");
    });

    it("should debounce search and call getClients after 500ms", async () => {
      jest.useFakeTimers();
      const user = userEvent.setup({ delay: null });
      renderComponent();

      const searchInput = screen.getByPlaceholderText("Search");
      await user.type(searchInput, "John");

      // Should not call immediately
      expect(mockGetClients).toHaveBeenCalledWith({ page: 0, size: 5, q: "" });

      // Fast-forward time
      jest.advanceTimersByTime(500);

      await waitFor(() => {
        expect(mockGetClients).toHaveBeenCalledWith({ page: 0, size: 5, q: "John" });
      });

      jest.useRealTimers();
    });

    it("should reset to first page when searching", async () => {
      jest.useFakeTimers();
      const user = userEvent.setup({ delay: null });
      renderComponent();

      const searchInput = screen.getByPlaceholderText("Search");
      await user.type(searchInput, "test");

      jest.advanceTimersByTime(500);

      await waitFor(() => {
        expect(mockGetClients).toHaveBeenCalledWith({ page: 0, size: 5, q: "test" });
      });

      jest.useRealTimers();
    });
  });

  describe("Delete Functionality", () => {
    it("should show delete confirmation popconfirm", async () => {
      const user = userEvent.setup();
      renderComponent();

      const deleteButtons = screen.getAllByText("Delete");
      await user.click(deleteButtons[0]);

      await waitFor(() => {
        expect(screen.getByText("Are you sure you want to delete this client?")).toBeInTheDocument();
      });
    });

    it("should call delete mutation on confirm", async () => {
      const mockMutate = jest.fn();
      mockDeleteClient.mockReturnValue({
        mutate: mockMutate,
        isPending: false,
      } as any);

      const user = userEvent.setup();
      renderComponent();

      const deleteButtons = screen.getAllByText("Delete");
      await user.click(deleteButtons[0]);

      await waitFor(() => {
        expect(screen.getByText("Yes")).toBeInTheDocument();
      });

      const confirmButton = screen.getByText("Yes");
      await user.click(confirmButton);

      await waitFor(() => {
        expect(mockMutate).toHaveBeenCalledWith("1");
      });
    });

    it("should not delete on cancel", async () => {
      const mockMutate = jest.fn();
      mockDeleteClient.mockReturnValue({
        mutate: mockMutate,
        isPending: false,
      } as any);

      const user = userEvent.setup();
      renderComponent();

      const deleteButtons = screen.getAllByText("Delete");
      await user.click(deleteButtons[0]);

      await waitFor(() => {
        expect(screen.getByText("No")).toBeInTheDocument();
      });

      const cancelButton = screen.getByText("No");
      await user.click(cancelButton);

      expect(mockMutate).not.toHaveBeenCalled();
    });
  });

  describe("Navigation", () => {
    it("should have correct link to edit page", () => {
      renderComponent();

      const editLinks = screen.getAllByText("Edit");
      expect(editLinks[0].closest("a")).toHaveAttribute("href", "/clients/1/edit");
      expect(editLinks[1].closest("a")).toHaveAttribute("href", "/clients/2/edit");
    });

    it("should have correct link to create page", () => {
      renderComponent();

      const createLink = screen.getByText("+ Create Client").closest("a");
      expect(createLink).toHaveAttribute("href", "/clients/create");
    });
  });

  describe("Edge Cases", () => {
    it("should handle undefined data gracefully", () => {
      mockGetClients.mockReturnValue({
        data: undefined,
        isPending: false,
        isError: false,
        error: null,
      } as any);

      renderComponent();

      // Should not crash and should show empty table
      expect(screen.getByText("Clients")).toBeInTheDocument();
    });
  });
});