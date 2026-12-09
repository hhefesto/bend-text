// probe/case.mjs: tx.lower and tx.upper (Text.bend, compiled to JavaScript)
// against the JavaScript engine's own case mapping, on every code point
// alone (no context: Data.Text's toLower has no Final_Sigma) and on texts.
//
//   bend Text.bend -o text.mjs && node probe/case.mjs ./text.mjs
//
// Prints "case ok" and exits 0 when every one agrees.
import { pathToFileURL } from "node:url";
import { resolve } from "node:path";
const T = (await import(pathToFileURL(resolve(process.argv[2])).href)).default;
const lower = T["tx.lower"], upper = T["tx.upper"];
let bad = 0, n = 0;
const no = (what, s, got, want) => {
  if (bad++ < 10) console.log(what + " of U+" + [...s].map((c) => c.codePointAt(0).toString(16).toUpperCase()).join(" ") + ": " + JSON.stringify(got) + " (wanted " + JSON.stringify(want) + ")");
};
for (let c = 0; c <= 0x10ffff; c++) {
  if (c >= 0xd800 && c <= 0xdfff) continue;
  const s = String.fromCodePoint(c);
  n++;
  const l = lower(s), u = upper(s);
  if (l !== s.toLowerCase()) no("lower", s, l, s.toLowerCase());
  if (u !== s.toUpperCase()) no("upper", s, u, s.toUpperCase());
}
for (const s of ["ÁLVAREZ Núñez", "Weiß", "İstanbul", "ŉ ǰ ΐ ﬃ", "", "MARÍA JOSÉ peña"]) {
  const lw = [...s].map((c) => c.toLowerCase()).join(""), up = [...s].map((c) => c.toUpperCase()).join("");
  if (lower(s) !== lw) no("lower", s, lower(s), lw);
  if (upper(s) !== up) no("upper", s, upper(s), up);
}
console.log(bad === 0 ? "case ok (" + n + " code points)" : bad + " differ");
process.exit(bad === 0 ? 0 : 1);
