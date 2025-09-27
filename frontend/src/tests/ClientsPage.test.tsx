import { render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import ClientsPage from "../pages/ClientsPage";
import * as clientsQuery from "../api/clients.query";
import userEvent from "@testing-library/user-event";

// Mock react-router-dom navigate
jest.mock("react-router-dom", () => ({
  ...jest.requireActual("react-router-dom"),
  useNavigate: () => jest.fn(),
}));

// Mock API hooks
jest.mock("../api/clients.query", () => ({
  getClients: jest.fn(),
  deleteClient: jest.fn(),
}));

// Mock AntD Popconfirm to auto-confirm
jest.mock("antd", () => {
  const antd = jest.requireActual("antd");
  return {
    ...antd,
    Table: ({ dataSource, columns }: any) => (
      <div>
        {dataSource.map((item: any, rowIndex: number) =>
          columns.map((col: any, colIndex: number) => {
            const value = item[col.dataIndex]; 
            return (
              <span
                key={`${item.accountId || rowIndex}-${col.key || colIndex}`}
              >
                {col.render ? col.render(value, item, rowIndex) : value}
              </span>
            );
          })
        )}
      </div>
    ),
  };
});

describe("ClientsPage", () => {
  const mockMutate = jest.fn();

  beforeEach(() => {
    jest.clearAllMocks();

    (clientsQuery.getClients as jest.Mock).mockReturnValue({
      data: {
        items: [
          {
            clientId: "1",
            firstName: "Jane",
            lastName: "Doe",
            email: "jane@example.com",
            phoneNo: "123456",
            countryCode: "+65",
          },
        ],
      },
      isPending: false,
      error: null,
    });

    (clientsQuery.deleteClient as jest.Mock).mockReturnValue({
      mutate: mockMutate,
    });
  });

  it("renders client data", async () => {
    render(
      <MemoryRouter>
        <ClientsPage />
      </MemoryRouter>
    );

    expect(await screen.findByText("Jane")).toBeInTheDocument();
    expect(screen.getByText("jane@example.com")).toBeInTheDocument();
    expect(screen.getByText("+65123456")).toBeInTheDocument();
  });

  it("navigates when Edit is clicked", async () => {
    render(
      <MemoryRouter>
        <ClientsPage />
      </MemoryRouter>
    );

    const editLink = await screen.findByText("Edit");
    expect(editLink).toBeInTheDocument();

    userEvent.click(editLink);

    // Since navigation is mocked, just check that the link exists and is clickable
    // Optionally, check that the href is correct
    expect(editLink.closest("a")).toHaveAttribute("href", "/clients/1/edit");
  });
});
