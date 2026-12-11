import Base
import ./Case.bend as K
import ./Uni.bend as U

# Text: what the Haskell backend does with Data.Text and Data.Char, on
# Bend's String (a list of code points): white space as Data.Char.isSpace
# has it, strip, words, lines, breaking and splitting on a needle, prefixes
# and infixes, cutting from the end, case (toLower, toUpper, toTitle), and
# what Data.Char says a code point is (isLetter, isMark, isNumber,
# isAlphaNum).
#
# What each means is Data.Text's function of the same name, on the same
# code points; probe/Text.bend checks them on examples.
#
# Every def is prefixed `tx.` (a program's defs share one namespace).

# Data.Char.isSpace: the Latin-1 spaces and Unicode's Space_Separator
def tx.space(+c: U32) -> Bool:
  U32.is_eq(c, 32) || (U32.is_ge(c, 9) && U32.is_le(c, 13)) || U32.is_eq(c, 160)
    || (U32.is_ge(c, 5760) && (U32.is_eq(c, 5760) || (U32.is_ge(c, 8192) && U32.is_le(c, 8202)) || U32.is_eq(c, 8239) || U32.is_eq(c, 8287) || U32.is_eq(c, 12288)))


# What Data.Char says a code point is (GHC 9.10.3's base: Unicode 15.1;
# Uni.bend): a letter (isLetter, isAlpha), a mark (isMark), a number
# (isNumber), a letter or number (isAlphaNum)
def tx.is.letter(+c: U32) -> Bool:
  U32.is_eq(U.tx.uni.k(c), 1)

def tx.is.mark(+c: U32) -> Bool:
  U32.is_eq(U.tx.uni.k(c), 2)

def tx.is.number(+c: U32) -> Bool:
  U32.is_eq(U.tx.uni.k(c), 3)

def tx.is.alnum(+c: U32) -> Bool:
  tx.is.letter(c) || tx.is.number(c)

def tx.drop.at(sp: Bool, +c: U32, t: String, more: Unit -> String) -> String:
  match sp:
    case True{}:
      more(Unit{})
    case False{}:
      SCon{Chr{c}, t}

def tx.drop.space(s: String) -> String:
  match s:
    case SNil{}:
      ""
    case SCon{Chr{+c}, +t}:
      tx.drop.at(tx.space(c), c, t, u => tx.drop.space(t))

def tx.strip.start(s: String) -> String:
  tx.drop.space(s)

def tx.strip.end(s: String) -> String:
  String.reverse(tx.drop.space(String.reverse(s)))

def tx.strip(s: String) -> String:
  tx.strip.end(tx.drop.space(s))

# a pair of strings (Data: a Maybe may hold one)
type tx.Two is Data:
  tx.Two{a: String, b: String}

# Words: the runs of what is not white space
def tx.words.push(w: String, ws: List<&2, String>) -> List<&2, String>:
  match w:
    case SNil{}:
      ws
    case SCon{h, t}:
      String.reverse(SCon{h, t}) <> ws

def tx.words.at(sp: Bool, +c: U32, w: String, more: String -> List<&2, String>) -> List<&2, String>:
  match sp:
    case True{}:
      tx.words.push(w, more(""))
    case False{}:
      more(SCon{Chr{c}, w})

def tx.words.go(s: String, w: String) -> List<&2, String>:
  match s:
    case SNil{}:
      tx.words.push(w, [])
    case SCon{Chr{+c}, t}:
      tx.words.at(tx.space(c), c, w, x => tx.words.go(t, x))

def tx.words(s: String) -> List<&2, String>:
  tx.words.go(s, "")

def tx.unwords(ws: List<&2, String>) -> String:
  String.join(ws, " ")

# Lines: cut at "\n", a last empty one dropped (T.lines)
def tx.lines.fix(ls: List<&2, String>) -> List<&2, String>:
  match ls:
    case Nil{}:
      []
    case Con{SNil{}, Nil{}}:
      []
    case Con{l, t}:
      l <> tx.lines.fix(t)

def tx.lines(s: String) -> List<&2, String>:
  tx.lines.fix(String.split(s, '\n'))

def tx.unlines(ls: List<&2, String>) -> String:
  match ls:
    case Nil{}:
      ""
    case Con{l, t}:
      l ++ "\n" ++ tx.unlines(t)

# From the end
def tx.take.end(+n: Nat, +s: String) -> String:
  String.drop(s, Nat.sub(String.length(s), n))

def tx.drop.end(+n: Nat, +s: String) -> String:
  String.take(s, Nat.sub(String.length(s), n))

def tx.nl.at(nl: Bool, +c: U32, more: Unit -> String) -> String:
  match nl:
    case True{}:
      ""
    case False{}:
      SCon{Chr{c}, more(Unit{})}

def tx.upto.nl(s: String) -> String:
  match s:
    case SNil{}:
      ""
    case SCon{Chr{+c}, +t}:
      tx.nl.at(U32.is_eq(c, 10), c, u => tx.upto.nl(t))

# what follows the last "\n" (all of s when none)
def tx.last.line(s: String) -> String:
  String.reverse(tx.upto.nl(String.reverse(s)))

# Prefixes and suffixes
def tx.strip.prefix(+p: String, +s: String) -> Maybe<&2, String>:
  Bool.pick(Maybe<&2, String>, String.starts_with(s, p), Some{String.drop(s, String.length(p))}, None{})

def tx.strip.suffix(+p: String, +s: String) -> Maybe<&2, String>:
  Bool.pick(Maybe<&2, String>, String.ends_with(s, p), Some{String.take(s, Nat.sub(String.length(s), String.length(p)))}, None{})

# Data.Text's isInfixOf: whether n occurs in h (the empty text occurs in
# every text). A loop: from each place of h, whether h goes on with n; the
# rest looked at only when it does not
def tx.infix.at(hit: Bool, more: Unit -> Bool) -> Bool:
  match hit:
    case True{}:
      True{}
    case False{}:
      more(Unit{})

def tx.is.infix(+n: String, h: String) -> Bool:
  match h:
    case SNil{}:
      String.is_empty(n)
    case SCon{c, +t}:
      tx.infix.at(String.starts_with(SCon{c, t}, n), u => tx.is.infix(n, t))

def tx.break.cons(+h: Char, p: tx.Two) -> tx.Two:
  match p:
    case tx.Two{a, b}:
      tx.Two{SCon{h, a}, b}

def tx.break.at(hit: Bool, +h: Char, +t: String, more: Unit -> tx.Two) -> tx.Two:
  match hit:
    case True{}:
      tx.Two{"", SCon{h, t}}
    case False{}:
      tx.break.cons(h, more(Unit{}))

# s at its first `needle`: before it, and from it on ("" when none)
def tx.break.on(+needle: String, s: String) -> tx.Two:
  match s:
    case SNil{}:
      tx.Two{"", ""}
    case SCon{+h, +t}:
      tx.break.at(String.starts_with(SCon{h, t}, needle), h, t, u => tx.break.on(needle, t))

def tx.break.end.of(p: tx.Two, +s: String) -> tx.Two:
  match p:
    case tx.Two{x, SNil{}}:
      tx.Two{"", s}
    case tx.Two{x, y}:
      tx.Two{String.reverse(y), String.reverse(x)}

# Data.Text's breakOnEnd: s at its last `needle` (not empty): up to it and
# with it, and what follows; "" and s when there is none. The last one is
# the one that ends last (of "aa" in "aaa", the one that ends the text):
# the first `needle` reversed in s reversed
def tx.break.on.end(+needle: String, +s: String) -> tx.Two:
  tx.break.end.of(tx.break.on(String.reverse(needle), String.reverse(s)), s)

# breakOnEnd's halves: up to the last needle and with it, what follows
def tx.two.a(p: tx.Two) -> String:
  match p:
    case tx.Two{a, b}:
      a

def tx.two.b(p: tx.Two) -> String:
  match p:
    case tx.Two{a, b}:
      b

def tx.break.end.a(+needle: String, +s: String) -> String:
  tx.two.a(tx.break.on.end(needle, s))

def tx.break.end.b(+needle: String, +s: String) -> String:
  tx.two.b(tx.break.on.end(needle, s))

def tx.split.at(hit: Bool, +h: Char, +t: String, +n: Nat, acc: String, more: String -> List<&2, String>, skip: Unit -> List<&2, String>) -> List<&2, String>:
  match hit:
    case True{}:
      String.reverse(acc) <> skip(Unit{})
    case False{}:
      more(SCon{h, acc})

# s cut at every `needle` (not empty), as T.splitOn: n+1 pieces for n
# needles (fuel: s's length, which every step shortens)
def tx.split.go(+fuel: Nat, +needle: String, s: String, acc: String) -> List<&2, String>:
  match fuel s:
    case 0n x:
      [String.reverse(acc)]
    case 1n+f SNil{}:
      [String.reverse(acc)]
    case 1n+f SCon{+h, +t}:
      tx.split.at(String.starts_with(SCon{h, t}, needle), h, t, String.length(needle), acc,
        a => tx.split.go(f, needle, t, a), u => tx.split.go(f, needle, String.drop(SCon{h, t}, String.length(needle)), ""))

def tx.split.on(+needle: String, +s: String) -> List<&2, String>:
  tx.split.go(String.length(s), needle, s, "")

def tx.replace(+needle: String, +rep: String, s: String) -> String:
  String.join(tx.split.on(needle, s), rep)

def tx.digits(s: String) -> Bool:
  match s:
    case SNil{}:
      True{}
    case SCon{Chr{+c}, t}:
      U32.is_ge(c, 48) && (U32.is_le(c, 57) && tx.digits(t))

# T.lines, then each line stripped of its start's white space
def tx.strip.lines(ls: List<&2, String>) -> List<&2, String>:
  match ls:
    case Nil{}:
      []
    case Con{l, t}:
      tx.strip.start(l) <> tx.strip.lines(t)

# Case
# ----

# Data.Text's toLower: each code point's default lower case (Case.bend:
# Unicode's mapping, unconditional, as Data.Text's; U+0130 becomes two code
# points). It is a morphism of text: the lower case of a ++ b is that of a,
# then that of b (PROPOSED.bend, lower_append). tx.lower.spec says it;
# tx.lower does it in a loop, each piece reversed onto what it has made,
# then the whole reversed (so text of any length: the definition's
# recursion is one call deep per character, past what a browser's stack
# holds for a long text), and is proved to make what the spec makes
# (lower_spec).
def tx.lower.spec(s: String) -> String:
  match s:
    case SNil{}:
      SNil{}
    case SCon{Chr{c}, t}:
      String.append(K.tx.lower.c(c), tx.lower.spec(t))

# s reversed onto acc (a loop)
def tx.rev.onto(s: String, acc: String) -> String:
  match s:
    case SNil{}:
      acc
    case SCon{h, t}:
      tx.rev.onto(t, SCon{h, acc})

# s's lower case, reversed onto acc (a loop)
def tx.lower.rev(s: String, acc: String) -> String:
  match s:
    case SNil{}:
      acc
    case SCon{Chr{c}, t}:
      tx.lower.rev(t, tx.rev.onto(K.tx.lower.c(c), acc))

def tx.lower(s: String) -> String:
  tx.rev.onto(tx.lower.rev(s, ""), "")

# Data.Text's toUpper (U+00DF becomes SS, U+0149 two code points, ...), in
# a loop as tx.lower (upper_spec)
def tx.upper.spec(s: String) -> String:
  match s:
    case SNil{}:
      SNil{}
    case SCon{Chr{c}, t}:
      String.append(K.tx.upper.c(c), tx.upper.spec(t))

# s's upper case, reversed onto acc (a loop)
def tx.upper.rev(s: String, acc: String) -> String:
  match s:
    case SNil{}:
      acc
    case SCon{Chr{c}, t}:
      tx.upper.rev(t, tx.rev.onto(K.tx.upper.c(c), acc))

def tx.upper(s: String) -> String:
  tx.rev.onto(tx.upper.rev(s, ""), "")

# Data.Text's toTitle: in each word (a run of characters that are not
# spaces), the characters up to its first letter title cased (that letter
# too: U+01C6 becomes U+01C5, U+FB01 "Fi"), the ones after it lower cased;
# spaces as they are. So "o'neil and 1st place" is "O'neil And 1St Place".
# A loop, as tx.lower
def tx.title.one(+c: U32, +inword: Bool) -> String:
  Bool.pick(String, tx.space(c), SCon{Chr{c}, ""}, Bool.pick(String, inword, K.tx.lower.c(c), U.tx.title.c(c)))

def tx.title.rev(s: String, +inword: Bool, acc: String) -> String:
  match s:
    case SNil{}:
      acc
    case SCon{Chr{+c}, t}:
      tx.title.rev(t, Bool.not(tx.space(c)) && (inword || tx.is.letter(c)), tx.rev.onto(tx.title.one(c, inword), acc))

def tx.title(s: String) -> String:
  tx.rev.onto(tx.title.rev(s, False{}, ""), "")

# Data.Text's toCaseFold: each code point's full case fold (Unicode's
# CaseFolding, its C and F rows, as Data.Text's): its toLower but for 297
# code points (Uni.bend's tx.fold.c), so U+00DF becomes ss, final sigma
# sigma, U+FB01 fi, and the Cherokee lower case letters their upper case.
# To compare text without regard to case, compare the folds. A loop as
# tx.lower (fold_spec)
def tx.fold.spec(s: String) -> String:
  match s:
    case SNil{}:
      SNil{}
    case SCon{Chr{c}, t}:
      String.append(U.tx.fold.c(c), tx.fold.spec(t))

# s's case fold, reversed onto acc (a loop)
def tx.fold.rev(s: String, acc: String) -> String:
  match s:
    case SNil{}:
      acc
    case SCon{Chr{c}, t}:
      tx.fold.rev(t, tx.rev.onto(U.tx.fold.c(c), acc))

def tx.fold(s: String) -> String:
  tx.rev.onto(tx.fold.rev(s, ""), "")
