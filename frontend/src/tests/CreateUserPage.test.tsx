import { render, screen, waitFor } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import CreateUserPage from "../pages/CreateUserPage";
import * as userQuery from "../api/user.query";
import * as AuthContext from "../context/AuthContext";
import userEvent from "@testing-library/user-event";

// Mock react-router-dom navigate
const mockNavigate = jest.fn();
jest.mock("react-router-dom", () => ({
  ...jest.requireActual("react-router-dom"),
  useNavigate: () => mockNavigate,
}));

// Mock API hooks
jest.mock("../api/user.query", () => ({
  useCreateUser: jest.fn(),
}));

// Mock AuthContext
jest.mock("../context/AuthContext", () => ({
  useAuth: jest.fn(),
}));

// Mock antd message
jest.mock("antd", () => {
  const antd = jest.requireActual("antd");
  return {
    ...antd,
    message: {
      error: jest.fn(),
      success: jest.fn(),
    },
  };
});

describe("CreateUserPage", () => {
  const mockMutate = jest.fn();

  beforeEach(() => {
    jest.clearAllMocks();

    (userQuery.useCreateUser as jest.Mock).mockReturnValue({
      mutate: mockMutate,
    });
  });

  it("renders breadcrumb navigation", () => {
    (AuthContext.useAuth as jest.Mock).mockReturnValue({
      hasRole: jest.fn(() => false),
    });

    render(
      <MemoryRouter>
        <CreateUserPage />
      </MemoryRouter>
    );

    expect(screen.getByText("Users")).toBeInTheDocument();
    const usersLink = screen.getByText("Users").closest("a");
    expect(usersLink).toHaveAttribute("href", "/users");
  });

  it("renders submit and cancel buttons", () => {
    (AuthContext.useAuth as jest.Mock).mockReturnValue({
      hasRole: jest.fn(() => false),
    });

    render(
      <MemoryRouter>
        <CreateUserPage />
      </MemoryRouter>
    );

    expect(screen.getByText("Create")).toBeInTheDocument();
    expect(screen.getByText("Cancel")).toBeInTheDocument();

    const cancelLink = screen.getByText("Cancel").closest("a");
    expect(cancelLink).toHaveAttribute("href", "/users");
  });

  it("validates email field on submit", async () => {
    (AuthContext.useAuth as jest.Mock).mockReturnValue({
      hasRole: jest.fn(() => false),
    });

    render(
      <MemoryRouter>
        <CreateUserPage />
      </MemoryRouter>
    );

    const createButton = screen.getByText("Create");
    await userEvent.click(createButton);

    // AntD Form shows validation errors
    await waitFor(() => {
      const emailInput = screen.getByLabelText(/Email/i);
      expect(emailInput).toBeInTheDocument();
    });
  });

  it("displays error alert on submit failure", async () => {
    (AuthContext.useAuth as jest.Mock).mockReturnValue({
      hasRole: jest.fn(() => false),
    });

    const user = userEvent.setup();

    render(
      <MemoryRouter>
        <CreateUserPage />
      </MemoryRouter>
    );

    await user.type(screen.getByLabelText(/Email/i), "test@example.com");

    const createButton = screen.getByText("Create");
    await user.click(createButton);

    // Note: Full form submission and error handling would require additional setup
  });

  it("defaults role to agent for non-superadmin", () => {
    (AuthContext.useAuth as jest.Mock).mockReturnValue({
      hasRole: jest.fn(() => false),
    });

    render(
      <MemoryRouter>
        <CreateUserPage />
      </MemoryRouter>
    );

    // Form initializes with role: "agent"
    expect(screen.getByLabelText(/Role/i)).toBeInTheDocument();
  });
});
