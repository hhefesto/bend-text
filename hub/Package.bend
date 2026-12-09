# bend-text on the Bend hub: every module of it, so that an import of any
# one (hhefesto-text@VERSION/FILE.bend) finds it: Text.bend (Data.Text's
# functions on Bend's String: isSpace, strip, words, lines, splitOn,
# breakOn, prefixes and suffixes, toLower and toUpper), Case.bend (every
# code point's default case mapping, Unicode 16); the laws in PROPOSED.bend,
# proved in PROOF.bend.
#
# The README, tests and probes: https://github.com/hhefesto/bend-text.
# Checked with Bend 2.0.39 and 2.0.40.
import Base
import ./Case.bend as Case
import ./Text.bend as Text
import ./PROOF.bend as PROOF
import ./PROPOSED.bend as PROPOSED
