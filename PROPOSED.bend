# Text's laws, proposed (for the human to move into a LAWS.bend, reword or
# drop): PROOF.bend proves them.

import Base
import ./Text.bend as X
import ./Utf8.bend as U8

# Case is a morphism of text (Elliott's type class morphism, for the monoid
# of text): the lower case of two pieces joined is their lower cases joined,
# and so for the upper case. With the empty text's case being the empty
# text, this pins toLower and toUpper down to what each does to one code
# point.
law lower_append:
  for +a: String
  for +b: String
  {X.tx.lower(String.append(a, b)) == String.append(X.tx.lower(a), X.tx.lower(b)) : String}

law upper_append:
  for +a: String
  for +b: String
  {X.tx.upper(String.append(a, b)) == String.append(X.tx.upper(a), X.tx.upper(b)) : String}

# The loops make what the definitions make: tx.lower (a loop, for text of
# any length) is tx.lower.spec (the definition, a call deep per
# character), and so tx.upper.
law lower_spec:
  for +s: String
  {X.tx.lower(s) == X.tx.lower.spec(s) : String}

law upper_spec:
  for +s: String
  {X.tx.upper(s) == X.tx.upper.spec(s) : String}

law lower_empty:
  {X.tx.lower("") == "" : String}

law upper_empty:
  {X.tx.upper("") == "" : String}

# What it does to code points, on a name as patients' names are written
# (ASCII, Latin-1, a code point that becomes two)
law lower_names:
  {X.tx.lower("ÁLVAREZ Núñez İ") == "álvarez núñez i̇" : String}

law upper_names:
  {X.tx.upper("Weiß ÿ çé") == "WEISS Ÿ ÇÉ" : String}

# The case fold is a morphism of text too, its loop is its definition, and
# it folds what toLower would not (U+00DF, final sigma, a ligature, the
# Cherokee lower case) as Data.Text's toCaseFold does (GHC 9.10.3, text
# 2.1.3: "strasse σασ σ fi Ꭰ Ꭰ i̇")
law fold_append:
  for +a: String
  for +b: String
  {X.tx.fold(String.append(a, b)) == String.append(X.tx.fold(a), X.tx.fold(b)) : String}

law fold_spec:
  for +s: String
  {X.tx.fold(s) == X.tx.fold.spec(s) : String}

law fold_empty:
  {X.tx.fold("") == "" : String}

# isInfixOf: a piece inside, at the start, at the end, the empty text in
# the empty text; not a piece that runs past the end, nor one in another
# case
law infix_names:
  {[X.tx.is.infix("ick", "nickel"), X.tx.is.infix("ni", "nickel"), X.tx.is.infix("kel", "nickel"), X.tx.is.infix("", ""), X.tx.is.infix("kels", "nickel"), X.tx.is.infix("Ni", "nickel")] == [True{}, True{}, True{}, True{}, False{}, False{}] : List<&2, Bool>}

# breakOnEnd: at the last needle, a needle of one character or more, the
# one that ends last when two overlap, none ("" and the whole text); each
# pair as its two texts
law break_end_names:
  {[X.tx.break.end.a("/", "a/b/c"), X.tx.break.end.b("/", "a/b/c"), X.tx.break.end.a("::", "a::b::c"), X.tx.break.end.b("::", "a::b::c"), X.tx.break.end.a("aa", "aaa"), X.tx.break.end.b("aa", "aaa"), X.tx.break.end.a("/", "abc"), X.tx.break.end.b("/", "abc"), X.tx.break.end.a("/g/", "x/g/g/5"), X.tx.break.end.b("/g/", "x/g/g/5")] == ["a/b/", "c", "a::b::", "c", "aaa", "", "", "abc", "x/g/g/", "5"] : List<&2, String>}

law fold_names:
  {X.tx.fold("Straße ΣΑΣ ς ﬁ Ꭰ ꭰ İ") == "strasse σασ σ fi Ꭰ Ꭰ i̇" : String}

# decodeUtf8Lenient: no bytes are no text; well-formed UTF-8 is its code
# points (each length's first and last, both sides of the surrogates); and
# a byte that is part of no well-formed sequence is U+FFFD, each one: a
# stray byte, a sequence broken (its held bytes each, the breaking byte
# read anew) or cut short by the end, a longer form than needed (C0 AF,
# E0 9F BF, F0 8F BF BF, C1 BF), a surrogate (ED A0 80), past U+10FFFF
# (F4 90 80 80), a first byte of none (F8): what text 2.1.3 answers
law utf8_empty:
  {U8.tx.utf8.lenient([]) == "" : String}

law utf8_names:
  {U8.tx.utf8.lenient([97, 195, 169, 226, 130, 172, 240, 159, 152, 128, 0, 127, 194, 128, 223, 191, 224, 160, 128, 237, 159, 191, 238, 128, 128, 239, 191, 191, 240, 144, 128, 128, 244, 143, 191, 191]) == "a\u{E9}\u{20AC}\u{1F600}\u{0}\u{7F}\u{80}\u{7FF}\u{800}\u{D7FF}\u{E000}\u{FFFF}\u{10000}\u{10FFFF}" : String}

law utf8_marks:
  {U8.tx.utf8.lenient([97, 255, 98, 226, 130, 32, 192, 175, 32, 237, 160, 128, 32, 244, 144, 128, 128, 32, 248, 136, 128, 128, 128, 32, 224, 159, 191, 32, 240, 143, 191, 191, 32, 193, 191, 32, 240, 159, 152, 65, 226, 130, 226, 130, 172, 240, 159, 152]) == "a\u{FFFD}b\u{FFFD}\u{FFFD} \u{FFFD}\u{FFFD} \u{FFFD}\u{FFFD}\u{FFFD} \u{FFFD}\u{FFFD}\u{FFFD}\u{FFFD} \u{FFFD}\u{FFFD}\u{FFFD}\u{FFFD}\u{FFFD} \u{FFFD}\u{FFFD}\u{FFFD} \u{FFFD}\u{FFFD}\u{FFFD}\u{FFFD} \u{FFFD}\u{FFFD} \u{FFFD}\u{FFFD}\u{FFFD}A\u{FFFD}\u{FFFD}\u{20AC}\u{FFFD}\u{FFFD}\u{FFFD}" : String}
