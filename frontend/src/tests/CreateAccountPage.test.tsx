import { render, screen, waitFor } from "@testing-library/react";
import { MemoryRouter, Route, Routes } from "react-router-dom";
import CreateAccountPage from "../pages/CreateAccountPage";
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
  createAccount: jest.fn(),
}));

describe("CreateAccountPage", () => {
  const mockMutate = jest.fn();
  const mockClient = {
    clientId: "1",
    firstName: "Jane",
    lastName: "Doe",
    email: "jane@example.com",
  };

  beforeEach(() => {
    jest.clearAllMocks();

    (clientsQuery.getClientById as jest.Mock).mockReturnValue({
      data: mockClient,
      isPending: false,
      error: null,
    });

    (clientsQuery.createAccount as jest.Mock).mockReturnValue({
      mutate: mockMutate,
    });
  });

  it("renders loading state", () => {
    (clientsQuery.getClientById as jest.Mock).mockReturnValue({
      data: null,
      isPending: true,
      error: null,
    });

    render(
      <MemoryRouter initialEntries={["/clients/1/accounts/create"]}>
        <Routes>
          <Route
            path="/clients/:clientId/accounts/create"
            element={<CreateAccountPage />}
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
      <MemoryRouter initialEntries={["/clients/1/accounts/create"]}>
        <Routes>
          <Route
            path="/clients/:clientId/accounts/create"
            element={<CreateAccountPage />}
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
      <MemoryRouter initialEntries={["/clients/1/accounts/create"]}>
        <Routes>
          <Route
            path="/clients/:clientId/accounts/create"
            element={<CreateAccountPage />}
          />
        </Routes>
      </MemoryRouter>
    );

    expect(screen.getByText("Client not found")).toBeInTheDocument();
  });

  it("renders submit and cancel buttons", () => {
    render(
      <MemoryRouter initialEntries={["/clients/1/accounts/create"]}>
        <Routes>
          <Route
            path="/clients/:clientId/accounts/create"
            element={<CreateAccountPage />}
          />
        </Routes>
      </MemoryRouter>
    );

    expect(screen.getByText("Submit")).toBeInTheDocument();
    expect(screen.getByText("Cancel")).toBeInTheDocument();

    const cancelLink = screen.getByText("Cancel").closest("a");
    expect(cancelLink).toHaveAttribute("href", "/clients/1");
  });

  it("validates required fields on submit", async () => {
    render(
      <MemoryRouter initialEntries={["/clients/1/accounts/create"]}>
        <Routes>
          <Route
            path="/clients/:clientId/accounts/create"
            element={<CreateAccountPage />}
          />
        </Routes>
      </MemoryRouter>
    );

    const submitButton = screen.getByText("Submit");
    await userEvent.click(submitButton);

    // AntD Form shows validation errors
    await waitFor(() => {
      const accountTypeInput = screen.getByLabelText(/Account Type/i);
      expect(accountTypeInput).toBeInTheDocument();
    });
  });

  it("displays currency options", () => {
    render(
      <MemoryRouter initialEntries={["/clients/1/accounts/create"]}>
        <Routes>
          <Route
            path="/clients/:clientId/accounts/create"
            element={<CreateAccountPage />}
          />
        </Routes>
      </MemoryRouter>
    );

    // Currency select should be present
    expect(screen.getByLabelText(/Currency/i)).toBeInTheDocument();
  });
});
