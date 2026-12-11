# bend-text on the Bend hub: every module of it, so that an import of any
# one (hhefesto-text@VERSION/FILE.bend) finds it: Text.bend (Data.Text's
# functions on Bend's String: isSpace, strip, words, lines, splitOn,
# breakOn, prefixes and suffixes, toLower, toUpper, toTitle and
# toCaseFold; isLetter, isMark, isNumber, isAlphaNum), Case.bend (every
# code point's default case mapping, Unicode 16), Uni.bend (every code
# point's class, title case and case fold, as GHC 9.10.3's base and text
# 2.1.3 have them), Utf8.bend (decodeUtf8Lenient on bytes); the laws in
# PROPOSED.bend, proved in PROOF.bend.
#
# The README, tests and probes: https://github.com/hhefesto/bend-text.
# Checked with Bend 2.0.39 and 2.0.40.
import Base
import ./Case.bend as Case
import ./Uni.bend as Uni
import ./Text.bend as Text
import ./Utf8.bend as Utf8
import ./PROOF.bend as PROOF
import ./PROPOSED.bend as PROPOSED
