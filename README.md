# text: Data.Text on Bend's String (text, Data.Char)

What the backend does with Data.Text: `isSpace` (Latin-1 and Unicode's
space separators), strip, words, lines, splitOn, breakOn, breakOnEnd
(`tx.break.on.end`), prefixes and
suffixes, isInfixOf (`tx.is.infix`), from the end, case (`tx.lower`,
`tx.upper`, `tx.title`, `tx.fold`) and what
Data.Char says a code point is (`tx.is.letter`, ...), and bytes read as
UTF-8 as `decodeUtf8Lenient` reads them (`tx.utf8.lenient`). Each means
Data.Text's function of that name.

**Case.** `tx.lower` and `tx.upper` are Data.Text's `toLower` and
`toUpper`: each code point's default case mapping in Unicode (16.0),
unconditional (no Final_Sigma, no locale), so a code point may become
several (U+0130 to `i̇`, U+00DF to `SS`). `Case.bend` holds the mappings of
every code point, as runs looked up in a balanced tree (ASCII first, about
eight comparisons past it); it is written by `probe/casegen.mjs` from the
JavaScript engine's own tables (Bend has no copy of Unicode's data), and
`probe/case.mjs` checks the compiled module against that engine on all
1,112,064 code points and on texts. `tx.lower.spec` and `tx.upper.spec` are
the definitions (a code point's case, then the rest's); `tx.lower` and
`tx.upper` do it in a loop (each code point's case reversed onto what they
have made, the whole reversed once), so a text of any length: the
definition, compiled to JavaScript, is a call deep per character and
overflowed node's stack at 9,000 characters (a page lower-casing a
patient's joined diagnoses for its search); the loop did 300,000 in 0.18 s.

**Title case and classes.** `tx.title` is Data.Text's `toTitle`: in each
word (a run of characters that are not spaces) the characters up to its
first letter title cased, the rest lower cased (`"o'neil and 1st place"`
is `"O'neil And 1St Place"`; U+01C6 becomes U+01C5, U+FB01 `Fi`).
`tx.is.letter`, `tx.is.mark`, `tx.is.number` and `tx.is.alnum` are
Data.Char's `isLetter`, `isMark`, `isNumber` and `isAlphaNum`. Both come
from `Uni.bend`: each code point's class (1903 ranges) and its title case
where it is not its upper case (135 code points), each a balanced tree of
comparisons (about 11 for any code point). It is written by
`probe/UniGen.bend` from `probe/uni.txt`, which `probe/UniDump.hs` dumps
from GHC 9.10.3's base (Unicode 15.1) and text 2.1.3, the libraries the
Haskell backends this is for were built with (Bend has no copy of
Unicode's data). Checked: `probe/Uni.bend`, the class at both ends of
every range (1903 of 1903, `nix flake check`'s `uni`); `probe/Title.bend`,
`tx.title` against Data.Text's `toTitle` on every code point, each as a
word of its own twice (title cased, then lower cased in its word):
`runghc probe/TitleDump.hs > title.txt && ./title title.txt`, 4352 of 4352
lines the same (by hand: it needs GHC).

**Case fold.** `tx.fold` is Data.Text's `toCaseFold` (Unicode's full case
folding, to compare text without regard to case): each code point's
`toLower` but for 297 (U+00DF `ss`, final sigma `σ`, U+FB01 `fi`, the
Cherokee lower case letters their upper case, ...), which `Uni.bend`'s
fold tree holds (`probe/uni.txt`'s F lines). A loop, as `tx.lower`.
Checked: `probe/Fold.bend`, `tx.fold` against `toCaseFold` on every code
point: `runghc probe/FoldDump.hs > fold.txt && ./fold fold.txt`, 4352 of
4352 lines the same (by hand).

**UTF-8.** `Utf8.bend`'s `tx.utf8.lenient` is Data.Text.Encoding's
`decodeUtf8Lenient` on bytes (a list of U32, as bend-wire and bend-files
have them): well-formed UTF-8 (the shortest form only, no surrogate,
nothing past U+10FFFF) is its code points, and a byte that is part of no
well-formed sequence is U+FFFD, one for each such byte. Where a sequence
fails, text 2.1.3 replaces its first byte and reads on from the next, so
`E2 82 20` is two U+FFFD and a space, `ED A0 80` three, and a sequence the
end cuts short one for each byte it had (not one for the sequence, as a
browser's decoder gives). A loop over the bytes, so of any length. Checked
against a Haskell backend's answers for the bytes of the laws below
(xpsoasis's manual reader, which reads an HTML file this way).

**Laws** (`PROPOSED.bend`, proved in `PROOF.bend`; `bend PROOF.bend
--verdict`: ALL PROOFS CHECK): case is a morphism of text, the case of two
pieces joined is their cases joined (`lower_append`, `upper_append`), and
the empty text's is the empty text (`lower_empty`, `upper_empty`); with the
values `lower_names` and `upper_names` (Latin-1, a code point that becomes
two); and the loops make what the definitions make (`lower_spec`,
`upper_spec`: what a loop has made, reversed onto the rest, is what it
started from, then the definition's text, then the rest); and so the case
fold (`fold_append`, `fold_spec`, `fold_empty`, `fold_names`: "Straße ΣΑΣ
ς ﬁ Ꭰ ꭰ İ" is "strasse σασ σ fi Ꭰ Ꭰ i̇", as GHC has it); and
`infix_names` (a piece inside, at either end, the empty text in the empty
text; not one that runs past the end, nor one in another case);
`break_end_names` (breakOnEnd at the last needle, of one character or
more; of two that overlap, the one that ends last; none: "" and the whole
text); and of
`tx.utf8.lenient`, `utf8_empty`, `utf8_names` (each length's first and last
code point, both sides of the surrogates) and `utf8_marks` (a stray byte, a
sequence broken or cut short, longer forms than needed, a surrogate, past
U+10FFFF, a first byte of none: U+FFFD for each byte). Mutants
(`./mutants.sh`, each caught): break-end-halves-swapped,
break-end-none-whole-first, fold-keeps-sharp-s, fold-loop-lowers,
infix-past-end, lower-ascii-only, lower-forgets-rest,
lower-loop-not-reversed, lower-spec-forgets-rest, upper-empty-is-a-space,
upper-latin1-shifted, upper-loop-keeps-case, utf8-broken-one-mark,
utf8-cut-short-dropped, utf8-surrogates-read.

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

## From the Bend hub

Published as `hhefesto-text@1.4.0.0` (`0xd540f80fb3fc67996fd02d84dd2be6c5`, public and permanent, MIT), the package
`nix build .#hub` makes (`checks.hub` checks it alone, under --verdict):

```python
import hhefesto-text@1.4.0.0/Text.bend as M
```

Every module is in it at the path it has here (`hub/Package.bend`, its
entry, imports them all). Version 1.0.0.0 (2026-11-22) has no tx.lower or tx.upper; 1.0.1.0 (2026-12-09, `0xb11290fe1d6fdc33cbc0dc7dbbe423e4`) no tx.title or Uni.bend; 1.1.0.0 (2026-12-11, `0x94b1bbc26dd43f84f84a73c8f8594930`) no tx.fold; 1.2.0.0 (2026-12-11, `0x3ae624b70460f2de079f60f2e668331c`) no tx.is.infix; 1.3.0.0 (2026-12-11, `0xfb98e2e9abd5c7efaa400e52f3fda1dc`) no tx.utf8.lenient or tx.break.on.end. Fetched from the hub into an empty
`BEND_LIB`, it checks and runs under Bend 2.0.39 (2026-12-11).
To publish a new version, in a writable copy of `nix build .#hub`:
`bend Package.bend --publish hhefesto-text@VERSION` (after `bend login`).
