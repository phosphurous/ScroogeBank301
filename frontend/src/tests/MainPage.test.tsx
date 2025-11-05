import { render } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import MainPage from "../pages/MainPage";
import * as AuthContext from "../context/AuthContext";

// Mock react-router-dom navigate
const mockNavigate = jest.fn();
jest.mock("react-router-dom", () => ({
  ...jest.requireActual("react-router-dom"),
  useNavigate: () => mockNavigate,
}));

// Mock AuthContext
jest.mock("../context/AuthContext", () => ({
  useAuth: jest.fn(),
}));

describe("MainPage", () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });

  it("does not navigate when user is not authenticated", () => {
    (AuthContext.useAuth as jest.Mock).mockReturnValue({
      hasRole: jest.fn(),
      isAuthenticated: false,
    });

    render(
      <MemoryRouter>
        <MainPage />
      </MemoryRouter>
    );

    expect(mockNavigate).not.toHaveBeenCalled();
  });

  it("navigates to /users when user is admin", () => {
    const mockHasRole = jest.fn((roles) =>
      roles.some((role: string) => ["admin", "superadmin"].includes(role))
    );

    (AuthContext.useAuth as jest.Mock).mockReturnValue({
      hasRole: mockHasRole,
      isAuthenticated: true,
    });

    render(
      <MemoryRouter>
        <MainPage />
      </MemoryRouter>
    );

    expect(mockNavigate).toHaveBeenCalledWith("/users", { replace: true });
  });

  it("navigates to /users when user is superadmin", () => {
    const mockHasRole = jest.fn((roles) =>
      roles.some((role: string) => ["admin", "superadmin"].includes(role))
    );

    (AuthContext.useAuth as jest.Mock).mockReturnValue({
      hasRole: mockHasRole,
      isAuthenticated: true,
    });

    render(
      <MemoryRouter>
        <MainPage />
      </MemoryRouter>
    );

    expect(mockNavigate).toHaveBeenCalledWith("/users", { replace: true });
  });

  it("navigates to /clients when user is agent", () => {
    const mockHasRole = jest.fn((roles) => {
      if (roles.includes("admin") || roles.includes("superadmin")) return false;
      if (roles.includes("agent")) return true;
      return false;
    });

    (AuthContext.useAuth as jest.Mock).mockReturnValue({
      hasRole: mockHasRole,
      isAuthenticated: true,
    });

    render(
      <MemoryRouter>
        <MainPage />
      </MemoryRouter>
    );

    expect(mockNavigate).toHaveBeenCalledWith("/clients", { replace: true });
  });

  it("does not navigate when user has no matching role", () => {
    const mockHasRole = jest.fn(() => false);

    (AuthContext.useAuth as jest.Mock).mockReturnValue({
      hasRole: mockHasRole,
      isAuthenticated: true,
    });

    render(
      <MemoryRouter>
        <MainPage />
      </MemoryRouter>
    );

    expect(mockNavigate).not.toHaveBeenCalled();
  });
});
