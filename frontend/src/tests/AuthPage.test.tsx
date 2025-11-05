import { render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import AuthPage from "../pages/AuthPage";
import * as userQuery from "../api/user.query";

// Mock react-router-dom
jest.mock("react-router-dom", () => ({
  ...jest.requireActual("react-router-dom"),
  useNavigate: () => jest.fn(),
}));

// Mock API hooks
jest.mock("../api/user.query", () => ({
  useLogin: jest.fn(),
}));

describe("AuthPage", () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });

  it("renders loading state", () => {
    (userQuery.useLogin as jest.Mock).mockReturnValue({
      data: null,
      isLoading: true,
      isError: false,
      error: null,
    });

    render(
      <MemoryRouter>
        <AuthPage />
      </MemoryRouter>
    );

    expect(screen.getByTestId("spinner")).toBeInTheDocument();
  });

  it("renders error state", () => {
    const errorMessage = "Failed to load auth URL";
    (userQuery.useLogin as jest.Mock).mockReturnValue({
      data: null,
      isLoading: false,
      isError: true,
      error: { message: errorMessage },
    });

    render(
      <MemoryRouter>
        <AuthPage />
      </MemoryRouter>
    );

    expect(screen.getByText("Error")).toBeInTheDocument();
    expect(screen.getByText(errorMessage)).toBeInTheDocument();
  });

  it("renders login page with auth URL", () => {
    const mockAuthUrl = "https://example.com/auth";
    (userQuery.useLogin as jest.Mock).mockReturnValue({
      data: { data: { auth_url: mockAuthUrl } },
      isLoading: false,
      isError: false,
      error: null,
    });

    render(
      <MemoryRouter>
        <AuthPage />
      </MemoryRouter>
    );

    expect(screen.getByText("Scrooge Global Bank CRM")).toBeInTheDocument();
    expect(screen.getByText("Secure Partner Access Portal")).toBeInTheDocument();
    expect(screen.getByText("Login to CRM")).toBeInTheDocument();

    const loginLink = screen.getByText("Login to CRM").closest("a");
    expect(loginLink).toHaveAttribute("href", mockAuthUrl);
  });

  it("renders footer text", () => {
    (userQuery.useLogin as jest.Mock).mockReturnValue({
      data: { data: { auth_url: "https://example.com/auth" } },
      isLoading: false,
      isError: false,
      error: null,
    });

    render(
      <MemoryRouter>
        <AuthPage />
      </MemoryRouter>
    );

    expect(
      screen.getByText(/All access is logged and protected by Single Sign-On/i)
    ).toBeInTheDocument();
    expect(
      screen.getByText(/© 2025 Scrooge Global Bank. All Rights Reserved./i)
    ).toBeInTheDocument();
  });
});
