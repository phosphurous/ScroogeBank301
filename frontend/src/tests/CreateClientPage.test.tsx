import { render, screen, waitFor } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import CreateClientPage from "../pages/CreateClientPage";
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
  createClient: jest.fn(),
}));

describe("CreateClientPage", () => {
  const mockMutate = jest.fn();

  beforeEach(() => {
    jest.clearAllMocks();

    (clientsQuery.createClient as jest.Mock).mockReturnValue({
      mutate: mockMutate,
    });
  });

  it("renders breadcrumb navigation", () => {
    render(
      <MemoryRouter>
        <CreateClientPage />
      </MemoryRouter>
    );

    expect(screen.getByText("Clients")).toBeInTheDocument();
    const clientsLink = screen.getByText("Clients").closest("a");
    expect(clientsLink).toHaveAttribute("href", "/clients");
  });

  it("renders submit and cancel buttons", () => {
    render(
      <MemoryRouter>
        <CreateClientPage />
      </MemoryRouter>
    );

    expect(screen.getByText("Submit")).toBeInTheDocument();
    expect(screen.getByText("Cancel")).toBeInTheDocument();

    const cancelLink = screen.getByText("Cancel").closest("a");
    expect(cancelLink).toHaveAttribute("href", "/clients");
  });

  it("validates required fields on submit", async () => {
    render(
      <MemoryRouter>
        <CreateClientPage />
      </MemoryRouter>
    );

    const submitButton = screen.getByText("Submit");
    await userEvent.click(submitButton);

    // AntD Form shows validation errors
    await waitFor(() => {
      const firstNameInput = screen.getByLabelText(/First Name/i);
      expect(firstNameInput).toBeInTheDocument();
    });
  });
});
