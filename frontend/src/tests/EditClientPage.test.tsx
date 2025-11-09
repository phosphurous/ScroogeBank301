import { render, screen } from "@testing-library/react";
import { MemoryRouter, Route, Routes } from "react-router-dom";
import EditClientPage from "../pages/EditClientPage";
import * as clientsQuery from "../api/clients.query";

// Mock react-router-dom navigate
const mockNavigate = jest.fn();
jest.mock("react-router-dom", () => ({
  ...jest.requireActual("react-router-dom"),
  useNavigate: () => mockNavigate,
}));

// Mock API hooks
jest.mock("../api/clients.query", () => ({
  getClientById: jest.fn(),
  updateClient: jest.fn(),
}));

describe("EditClientPage", () => {
  const mockMutate = jest.fn();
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

  beforeEach(() => {
    jest.clearAllMocks();

    (clientsQuery.getClientById as jest.Mock).mockReturnValue({
      data: mockClient,
      isPending: false,
      isError: false,
      error: null,
    });

    (clientsQuery.updateClient as jest.Mock).mockReturnValue({
      mutate: mockMutate,
    });
  });

  it("renders loading state", () => {
    (clientsQuery.getClientById as jest.Mock).mockReturnValue({
      data: null,
      isPending: true,
      isError: false,
      error: null,
    });

    render(
      <MemoryRouter initialEntries={["/clients/1/edit"]}>
        <Routes>
          <Route path="/clients/:clientId/edit" element={<EditClientPage />} />
        </Routes>
      </MemoryRouter>
    );

    expect(screen.getByTestId('spinner')).toBeInTheDocument();
  });

  it("renders error state", () => {
    const errorMessage = "Failed to load client";
    (clientsQuery.getClientById as jest.Mock).mockReturnValue({
      data: null,
      isPending: false,
      isError: true,
      error: { message: errorMessage },
    });

    render(
      <MemoryRouter initialEntries={["/clients/1/edit"]}>
        <Routes>
          <Route path="/clients/:clientId/edit" element={<EditClientPage />} />
        </Routes>
      </MemoryRouter>
    );

    expect(screen.getByText(errorMessage)).toBeInTheDocument();
  });

  it("renders client not found when no data", () => {
    (clientsQuery.getClientById as jest.Mock).mockReturnValue({
      data: null,
      isPending: false,
      isError: false,
      error: null,
    });

    render(
      <MemoryRouter initialEntries={["/clients/1/edit"]}>
        <Routes>
          <Route path="/clients/:clientId/edit" element={<EditClientPage />} />
        </Routes>
      </MemoryRouter>
    );

    expect(screen.getByText("Client not found")).toBeInTheDocument();
  });

  it("renders submit and cancel buttons", () => {
    render(
      <MemoryRouter initialEntries={["/clients/1/edit"]}>
        <Routes>
          <Route path="/clients/:clientId/edit" element={<EditClientPage />} />
        </Routes>
      </MemoryRouter>
    );

    expect(screen.getByText("Submit")).toBeInTheDocument();
    expect(screen.getByText("Cancel")).toBeInTheDocument();

    const cancelLink = screen.getByText("Cancel").closest("a");
    expect(cancelLink).toHaveAttribute("href", "/clients");
  });
});
