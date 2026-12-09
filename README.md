# text: Data.Text on Bend's String (text, Data.Char)

What the backend does with Data.Text: `isSpace` (Latin-1 and Unicode's
space separators), strip, words, lines, splitOn, breakOn, prefixes and
suffixes, from the end, and case: `tx.lower` and `tx.upper`. Each means
Data.Text's function of that name.

**Case.** `tx.lower` and `tx.upper` are Data.Text's `toLower` and
`toUpper`: each code point's default case mapping in Unicode (16.0),
unconditional (no Final_Sigma, no locale), so a code point may become
several (U+0130 to `i̇`, U+00DF to `SS`). `Case.bend` holds the mappings of
every code point, as runs looked up in a balanced tree (ASCII first, about
eight comparisons past it); it is written by `probe/casegen.mjs` from the
JavaScript engine's own tables (Bend has no copy of Unicode's data), and
`probe/case.mjs` checks the compiled module against that engine on all
1,112,064 code points and on texts.

**Laws** (`PROPOSED.bend`, proved in `PROOF.bend`; `bend PROOF.bend
--verdict`: ALL PROOFS CHECK): case is a morphism of text, the case of two
pieces joined is their cases joined (`lower_append`, `upper_append`), and
the empty text's is the empty text (`lower_empty`, `upper_empty`); with the
values `lower_names` and `upper_names` (Latin-1, a code point that becomes
two). Mutants (`./mutants.sh`, each caught): lower-ascii-only,
lower-forgets-rest, upper-empty-is-a-space, upper-latin1-shifted.
## This repository

Written for mugen-app (mugen's chat in a browser) as part of its Bend
backend, which replaced a Haskell one: a mention above of `backend/`,
`server/` or `server/test/compare.sh` is that app's. The libraries written
with it: [bend-wire](https://github.com/hhefesto/bend-wire), [bend-route](https://github.com/hhefesto/bend-route), [bend-json](https://github.com/hhefesto/bend-json), [bend-files](https://github.com/hhefesto/bend-files), [bend-md](https://github.com/hhefesto/bend-md), [bend-sha2](https://github.com/hhefesto/bend-sha2), [bend-radix](https://github.com/hhefesto/bend-radix), [bend-time](https://github.com/hhefesto/bend-time), [bend-entropy](https://github.com/hhefesto/bend-entropy), [bend-bcrypt](https://github.com/hhefesto/bend-bcrypt), [bend-bucket](https://github.com/hhefesto/bend-bucket).

**Using it.** Bend imports by path: clone this repository as `bend-text/`
beside your code,
and import it: `import ../bend-text/Text.bend as X`. In a Nix build, copy the flake's
source (or its `packages.default`) there.

**Checks** (`nix flake check`, with the pinned Bend 2.0.39):
`bend PROOF.bend --verdict` (its laws, rechecked by the BendTT kernel);
`./mutants.sh` (each mistake in `probe/mutants/` caught by the laws);
`probe/case.mjs` (case against the JavaScript engine, every code point);
`bend FILE.bend --check-only` on each module.

**License**: MIT (`LICENSE`).
