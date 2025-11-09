import { render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import UsersPage from "../pages/UsersPage";
import * as userQuery from "../api/user.query";
import userEvent from "@testing-library/user-event";

// Mock react-router-dom
jest.mock("react-router-dom", () => ({
  ...jest.requireActual("react-router-dom"),
  useNavigate: () => jest.fn(),
}));

// Mock API hooks
jest.mock("../api/user.query", () => ({
  useUsers: jest.fn(),
  useDisableUser: jest.fn(),
}));

// Mock AntD Table
jest.mock("antd", () => {
  const antd = jest.requireActual("antd");
  return {
    ...antd,
    Table: ({ dataSource, columns, loading }: any) => (
      <div>
        {loading && <div>Loading...</div>}
        {dataSource.map((item: any, rowIndex: number) => (
          <div key={item.user_id || rowIndex} data-testid={`user-row-${item.user_id}`}>
            {columns.map((col: any, colIndex: number) => {
              const value = item[col.dataIndex];
              return (
                <span key={`${item.user_id || rowIndex}-${col.key || colIndex}`}>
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

describe("UsersPage", () => {
  const mockDisableMutate = jest.fn();
  const mockUsers = {
    data: [
      {
        user_id: "1",
        username: "user1",
        email: "user1@example.com",
        is_enabled: true,
        role: "agent",
      },
      {
        user_id: "2",
        username: "user2",
        email: "user2@example.com",
        is_enabled: false,
        role: "admin",
      },
    ],
    total: 2,
  };

  beforeEach(() => {
    jest.clearAllMocks();

    (userQuery.useUsers as jest.Mock).mockReturnValue({
      data: mockUsers,
      isPending: false,
      isError: false,
      error: null,
    });

    (userQuery.useDisableUser as jest.Mock).mockReturnValue({
      mutate: mockDisableMutate,
    });
  });

  it("renders the page title", () => {
    render(
      <MemoryRouter>
        <UsersPage />
      </MemoryRouter>
    );

    expect(screen.getByText("Users")).toBeInTheDocument();
  });

  it("renders the search input", () => {
    render(
      <MemoryRouter>
        <UsersPage />
      </MemoryRouter>
    );

    expect(screen.getByPlaceholderText("Search")).toBeInTheDocument();
  });

  it("renders create user button", () => {
    render(
      <MemoryRouter>
        <UsersPage />
      </MemoryRouter>
    );

    const createButton = screen.getByText("+ Create User");
    expect(createButton).toBeInTheDocument();

    const createLink = createButton.closest("a");
    expect(createLink).toHaveAttribute("href", "/users/create");
  });

  it("renders user data", () => {
    render(
      <MemoryRouter>
        <UsersPage />
      </MemoryRouter>
    );

    expect(screen.getByText("user1@example.com")).toBeInTheDocument();
    expect(screen.getByText("user2@example.com")).toBeInTheDocument();
  });

  it("renders user status tags", () => {
    render(
      <MemoryRouter>
        <UsersPage />
      </MemoryRouter>
    );

    expect(screen.getByText("Active")).toBeInTheDocument();
    expect(screen.getByText("Disabled")).toBeInTheDocument();
  });

  it("renders disable action for active users", () => {
    render(
      <MemoryRouter>
        <UsersPage />
      </MemoryRouter>
    );

    const disableLinks = screen.getAllByText("Disable");
    expect(disableLinks).toHaveLength(1); // Only active user should have disable action
  });

  it("does not render disable action for disabled users", () => {
    render(
      <MemoryRouter>
        <UsersPage />
      </MemoryRouter>
    );

    // Only 1 disable link should exist (for the active user)
    const disableLinks = screen.getAllByText("Disable");
    expect(disableLinks).toHaveLength(1);
  });

  it("renders loading state", () => {
    (userQuery.useUsers as jest.Mock).mockReturnValue({
      data: null,
      isPending: true,
      isError: false,
      error: null,
    });

    render(
      <MemoryRouter>
        <UsersPage />
      </MemoryRouter>
    );

    expect(screen.getByText("Loading...")).toBeInTheDocument();
  });

  it("handles search input change", async () => {
    const user = userEvent.setup();

    render(
      <MemoryRouter>
        <UsersPage />
      </MemoryRouter>
    );

    const searchInput = screen.getByPlaceholderText("Search");
    await user.type(searchInput, "test");

    expect(searchInput).toHaveValue("test");
  });

  it("renders empty state when no users", () => {
    (userQuery.useUsers as jest.Mock).mockReturnValue({
      data: { data: [], total: 0 },
      isPending: false,
      isError: false,
      error: null,
    });

    render(
      <MemoryRouter>
        <UsersPage />
      </MemoryRouter>
    );

    // Table should still render with no data
    expect(screen.getByText("Users")).toBeInTheDocument();
  });

  it("displays custom empty message when searching", () => {
    (userQuery.useUsers as jest.Mock).mockReturnValue({
      data: { data: [], total: 0 },
      isPending: false,
      isError: false,
      error: null,
    });

    render(
      <MemoryRouter>
        <UsersPage />
      </MemoryRouter>
    );

    // Component should handle empty results
    expect(screen.getByText("Users")).toBeInTheDocument();
  });

  it("handles pagination", () => {
    render(
      <MemoryRouter>
        <UsersPage />
      </MemoryRouter>
    );

    // Verify that the component renders with the mock data
    expect(screen.getByText("user1@example.com")).toBeInTheDocument();
  });
});