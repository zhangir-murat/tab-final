import { drinks, venues } from "./data";

const tableLocations = {
  a7k2: { venueId: "house-of-yes", label: "Table 12" },
  m3p8: { venueId: "elsewhere", label: "Table 4" },
} as const;

export function findTable(code: string) {
  if (!Object.hasOwn(tableLocations, code)) return undefined;
  const location = tableLocations[code as keyof typeof tableLocations];
  const venue = venues.find((venue) => venue.id === location.venueId);
  if (!venue) throw new Error(`Unknown venue for table ${code}`);
  return { code, label: location.label, venue };
}

export function readTableLink(url: URL) {
  const codes = url.searchParams.getAll("table");
  if (codes.length === 0) return null;
  const table = codes.length === 1 ? findTable(codes[0]) : undefined;
  if (!table) return { kind: "invalid" } as const;
  const item = drinks.find(
    (drink) => drink.id === url.searchParams.get("item"),
  );
  return { kind: "table", table, item } as const;
}

export function tableCatalog() {
  const menu = drinks.map(({ id, name, description, price, category }) => ({
    id,
    name,
    description,
    price,
    category,
  }));
  return Object.keys(tableLocations).map((code) => ({
    ...findTable(code)!,
    menu,
  }));
}
