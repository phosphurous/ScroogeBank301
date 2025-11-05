import { render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import PageNotFoundPage from "../pages/PageNotFoundPage";

describe("PageNotFoundPage", () => {
  it("renders 404 page", () => {
    render(
      <MemoryRouter>
        <PageNotFoundPage />
      </MemoryRouter>
    );

    expect(screen.getByText("404 Page Not Found")).toBeInTheDocument();
  });
});
