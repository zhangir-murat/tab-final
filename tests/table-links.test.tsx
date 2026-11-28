import { render, screen, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, expect, it } from "vitest";
import App from "../src/App";
import { tableCatalog } from "../src/table-links";

afterEach(() => window.history.replaceState(null, "", "/"));

it("opens the scanned venue and saves the table with the demo order", async () => {
  window.history.replaceState(null, "", "/?table=a7k2");
  const user = userEvent.setup();
  render(<App />);

  expect(screen.getByRole("heading", { name: "House of Yes" })).toBeTruthy();
  expect(screen.getByText(/Table 12/)).toBeTruthy();
  expect(JSON.parse(localStorage.getItem("tab-app-v1")!).tab).toBeNull();

  await user.click(screen.getByRole("button", { name: /Disco Paloma.*16/ }));
  await user.click(screen.getByRole("button", { name: /Add to round/ }));
  await user.click(screen.getByRole("button", { name: /Review your round/ }));
  await user.click(
    screen.getByRole("button", { name: "Open tab & send round" }),
  );
  await user.click(screen.getByRole("button", { name: "Open my tab" }));
  await user.click(screen.getByRole("button", { name: "Pay with Apple Pay" }));
  await user.click(
    screen.getByRole("button", { name: "Authorize & open tab" }),
  );

  expect(screen.getByText(/House of Yes · Table 12 · Tonight/)).toBeTruthy();
  expect(JSON.parse(localStorage.getItem("tab-app-v1")!).tab.tableCode).toBe(
    "a7k2",
  );
});

it("opens an item selected in the App Clip and returns to the correct menu", async () => {
  window.history.replaceState(null, "", "/?table=m3p8&item=paloma");
  const user = userEvent.setup();
  render(<App />);

  expect(screen.getByRole("heading", { name: "Disco Paloma" })).toBeTruthy();
  expect(screen.getByText(/Elsewhere · Table 4/)).toBeTruthy();
  await user.click(screen.getByRole("button", { name: "Go back" }));
  expect(screen.getByRole("heading", { name: "Elsewhere" })).toBeTruthy();
});

it.each(["unknown", "constructor", "a7k2&table=m3p8"])(
  "rejects an invalid or ambiguous table link (%s)",
  (code) => {
    window.history.replaceState(null, "", `/?table=${code}`);
    render(<App />);
    expect(
      screen.getByRole("heading", { name: "Table link unavailable" }),
    ).toBeTruthy();
    expect(screen.queryByRole("button", { name: /Open a tab/ })).toBeNull();
  },
);

it("opens the table when its link is pasted in the TAB scanner", async () => {
  const user = userEvent.setup();
  render(<App />);
  await user.click(
    within(screen.getByRole("navigation")).getByRole("button", {
      name: "Scan a TAB code",
    }),
  );
  await user.type(
    screen.getByLabelText("Or paste a TAB link"),
    "https://tab.example/?table=m3p8",
  );
  await user.click(screen.getByRole("button", { name: "Open TAB link" }));
  expect(screen.getByRole("heading", { name: "Elsewhere" })).toBeTruthy();
  expect(screen.getAllByText(/Table 4/)).toHaveLength(2);
});

it("exposes the matching native catalog", () => {
  expect(
    tableCatalog().map(({ code, label, venue }) => [code, label, venue.id]),
  ).toEqual([
    ["a7k2", "Table 12", "house-of-yes"],
    ["m3p8", "Table 4", "elsewhere"],
  ]);
});
