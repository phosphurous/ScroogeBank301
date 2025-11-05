import { render, screen, waitFor } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import AuthRedirectPage from "../pages/AuthRedirectPage";
import * as userQuery from "../api/user.query";
import * as AuthContext from "../context/AuthContext";

// Mock react-router-dom navigate
const mockNavigate = jest.fn();
jest.mock("react-router-dom", () => ({
  ...jest.requireActual("react-router-dom"),
  useNavigate: () => mockNavigate,
}));

// Mock API hooks
jest.mock("../api/user.query", () => ({
  useAuthCallback: jest.fn(),
}));

// Mock AuthContext
jest.mock("../context/AuthContext", () => ({
  useAuth: jest.fn(),
}));

// Mock window.location
delete (window as any).location;
window.location = { search: "?code=test123" } as any;

describe("AuthRedirectPage", () => {
  const mockSetAuthStatus = jest.fn();

  beforeEach(() => {
    jest.clearAllMocks();
    window.location.search = "?code=test123";

    (AuthContext.useAuth as jest.Mock).mockReturnValue({
      setAuthStatus: mockSetAuthStatus,
    });
  });

  it("renders loading state", () => {
    (userQuery.useAuthCallback as jest.Mock).mockReturnValue({
      data: null,
      isLoading: true,
      isError: false,
    });

    render(
      <MemoryRouter>
        <AuthRedirectPage />
      </MemoryRouter>
    );

    expect(screen.getByText("Auth Callback page")).toBeInTheDocument();
    expect(screen.getByText("Loading ...")).toBeInTheDocument();
  });

  it("renders error state when isError is true", () => {
    (userQuery.useAuthCallback as jest.Mock).mockReturnValue({
      data: null,
      isLoading: false,
      isError: true,
    });

    render(
      <MemoryRouter>
        <AuthRedirectPage />
      </MemoryRouter>
    );

    expect(screen.getByText("Auth Callback page")).toBeInTheDocument();
    expect(screen.getByText("Error")).toBeInTheDocument();
  });

  it("renders error state when data is missing tokens", () => {
    (userQuery.useAuthCallback as jest.Mock).mockReturnValue({
      data: { data: { access_token: null, refresh_token: null } },
      isLoading: false,
      isError: false,
    });

    render(
      <MemoryRouter>
        <AuthRedirectPage />
      </MemoryRouter>
    );

    expect(screen.getByText("Error")).toBeInTheDocument();
  });

  it("sets auth status and navigates on successful auth", async () => {
    const mockTokens = {
      access_token: "access123",
      refresh_token: "refresh456",
    };

    (userQuery.useAuthCallback as jest.Mock).mockReturnValue({
      data: { data: mockTokens },
      isLoading: false,
      isError: false,
    });

    render(
      <MemoryRouter>
        <AuthRedirectPage />
      </MemoryRouter>
    );

    await waitFor(() => {
      expect(mockSetAuthStatus).toHaveBeenCalledWith({
        accessToken: "access123",
        refreshToken: "refresh456",
      });
      expect(mockNavigate).toHaveBeenCalledWith("/");
    });
  });
  
  it("renders redirecting state with valid tokens", () => {
    (userQuery.useAuthCallback as jest.Mock).mockReturnValue({
      data: { data: { access_token: "token", refresh_token: "refresh" } },
      isLoading: false,
      isError: false,
    });

    render(
      <MemoryRouter>
        <AuthRedirectPage />
      </MemoryRouter>
    );

    expect(screen.getByText("Redirecting ...")).toBeInTheDocument();
  });
});
