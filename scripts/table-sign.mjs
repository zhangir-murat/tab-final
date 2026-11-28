import { readFile, writeFile } from "node:fs/promises";
import QRCode from "qrcode";

const [, , link, output] = process.argv;
if (!link || !output) {
  throw new Error(
    "Usage: npm run table-sign -- 'https://YOUR_HOST/?table=CODE' sign.svg",
  );
}

const url = new URL(link);
const codes = url.searchParams.getAll("table");
if (
  url.protocol !== "https:" ||
  url.username ||
  url.password ||
  codes.length !== 1
) {
  throw new Error("Supply an HTTPS link with one table code.");
}

const tables = JSON.parse(
  await readFile(new URL("../dist/tab-tables.json", import.meta.url)),
);
const table = tables.find(({ code }) => code === codes[0]);
if (!table) throw new Error("The URL does not match a table in the TAB build.");

const escape = (text) =>
  text.replaceAll("&", "&amp;").replaceAll("<", "&lt;").replaceAll(">", "&gt;");
const qr = (
  await QRCode.toString(url.href, {
    type: "svg",
    errorCorrectionLevel: "M",
    margin: 4,
  })
).replace("<svg ", '<svg x="102" y="138" width="196" height="196" ');

await writeFile(
  output,
  `<svg xmlns="http://www.w3.org/2000/svg" width="100mm" height="115mm" viewBox="0 0 400 460">
  <title>TAB table sign for ${escape(table.venue.name)} – ${escape(table.label)}</title>
  <rect width="400" height="460" fill="#fff"/>
  <g fill="#16112f" font-family="Arial, sans-serif" text-anchor="middle">
    <text x="200" y="54" font-size="38" font-weight="bold">tab</text>
    <text x="200" y="91" font-size="23" font-weight="bold">${escape(table.venue.name)}</text>
    <text x="200" y="120" font-size="18">${escape(table.label)}</text>
    <text x="200" y="371" font-size="20" font-weight="bold">Tap or scan to order</text>
    <text x="200" y="408" font-size="14">Demo menu and ordering</text>
    <text x="200" y="434" font-size="12">${escape(url.host)}</text>
  </g>
  ${qr}
</svg>\n`,
  { flag: "wx" },
);
