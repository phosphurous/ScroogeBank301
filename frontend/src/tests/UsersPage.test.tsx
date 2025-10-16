import { render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import UsersPage from "../pages/UsersPage";

describe("UsersPage", () => {
    it("renders the UsersPage with the correct title", () => {
        render(
            <MemoryRouter>
                <UsersPage />
            </MemoryRouter>
        );

        expect(screen.getByText("Users")).toBeInTheDocument();
    });

    it("renders the search input and create user button", () => {
        render(
            <MemoryRouter>
                <UsersPage />
            </MemoryRouter>
        );

        expect(screen.getByPlaceholderText("Search")).toBeInTheDocument();
        expect(screen.getByText("+ Create User")).toBeInTheDocument();
    });
});