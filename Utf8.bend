import Base

# Utf8: bytes read as text the way Data.Text.Encoding's decodeUtf8Lenient
# reads them (text 2.1.3). Well-formed UTF-8 (Unicode's table 3-7: the
# shortest form only, no surrogate, nothing past U+10FFFF) is its code
# points. A byte that is not part of a well-formed sequence is U+FFFD, one
# for each such byte: where a sequence fails, text replaces its first byte
# and reads on from the next one, so the bytes a broken sequence had held
# are each replaced, and so are those of a sequence the end cuts short.
#
# Bytes are a list of U32 (each under 256), as bend-wire and bend-files
# have them.
#
# Every def is prefixed `tx.utf8.` (a program's defs share one namespace).

# how many bytes must follow a first byte that begins a sequence of
# several: C2..DF one, E0..EF two, F0..F4 three
def tx.utf8.need(+b: U32) -> U32:
  Bool.pick(U32, U32.is_lt(b, 224), 1, Bool.pick(U32, U32.is_lt(b, 240), 2, 3))

# the bits of the code point a first byte holds
def tx.utf8.bits(+b: U32) -> U32:
  Bool.pick(U32, U32.is_lt(b, 224), U32.and(b, 31), Bool.pick(U32, U32.is_lt(b, 240), U32.and(b, 15), U32.and(b, 7)))

# the bounds of the byte after a first one: 80..BF, but after E0 not below
# A0 and after F0 not below 90 (a shorter form exists), after ED not above
# 9F (the surrogates), after F4 not above 8F (past U+10FFFF)
def tx.utf8.lo(+b: U32) -> U32:
  Bool.pick(U32, U32.is_eq(b, 224), 160, Bool.pick(U32, U32.is_eq(b, 240), 144, 128))

def tx.utf8.hi(+b: U32) -> U32:
  Bool.pick(U32, U32.is_eq(b, 237), 159, Bool.pick(U32, U32.is_eq(b, 244), 143, 191))

# the read so far: the bytes the sequence being read still needs (0: none
# is being read), its code point so far, the bounds of its next byte, how
# many of its bytes are held, and the text made, the newest first
type tx.utf8.St is Data:
  tx.utf8.St{need: U32, code: U32, lo: U32, hi: U32, held: U32, out: String}

# U+FFFD for each held byte of a sequence that failed (one to three)
def tx.utf8.bad(none: Bool, one: Bool, two: Bool, out: String) -> String:
  match none one two:
    case True{} _ _:
      out
    case False{} True{} _:
      SCon{Chr{65533}, out}
    case False{} False{} True{}:
      SCon{Chr{65533}, SCon{Chr{65533}, out}}
    case False{} False{} False{}:
      SCon{Chr{65533}, SCon{Chr{65533}, SCon{Chr{65533}, out}}}

def tx.utf8.marks(+held: U32, out: String) -> String:
  tx.utf8.bad(U32.is_eq(held, 0), U32.is_eq(held, 1), U32.is_eq(held, 2), out)

# a byte with none held: itself under 80, the first of a sequence from C2
# to F4, U+FFFD otherwise (80..C1 begin nothing, F5..FF nothing in range)
def tx.utf8.begin.at(ascii: Bool, lead: Bool, +b: U32, out: String) -> tx.utf8.St:
  match ascii lead:
    case True{} _:
      tx.utf8.St{0, 0, 0, 0, 0, SCon{Chr{b}, out}}
    case False{} True{}:
      tx.utf8.St{tx.utf8.need(b), tx.utf8.bits(b), tx.utf8.lo(b), tx.utf8.hi(b), 1, out}
    case False{} False{}:
      tx.utf8.St{0, 0, 0, 0, 0, SCon{Chr{65533}, out}}

def tx.utf8.begin(+b: U32, out: String) -> tx.utf8.St:
  tx.utf8.begin.at(U32.is_lt(b, 128), U32.is_ge(b, 194) && U32.is_le(b, 244), b, out)

# a byte after held ones: within the bounds it is the sequence's next (its
# last makes the code point); outside them each held byte is U+FFFD and
# this byte is read as a first one
def tx.utf8.step.at(none: Bool, fits: Bool, last: Bool, +need: U32, +code: U32, +held: U32, +b: U32, out: String) -> tx.utf8.St:
  match none fits last:
    case True{} _ _:
      tx.utf8.begin(b, out)
    case False{} True{} True{}:
      tx.utf8.St{0, 0, 0, 0, 0, SCon{Chr{U32.or(U32.shln(code, 6n), U32.and(b, 63))}, out}}
    case False{} True{} False{}:
      tx.utf8.St{(need - 1 : U32), U32.or(U32.shln(code, 6n), U32.and(b, 63)), 128, 191, (held + 1 : U32), out}
    case False{} False{} _:
      tx.utf8.begin(b, tx.utf8.marks(held, out))

def tx.utf8.step(st: tx.utf8.St, +b: U32) -> tx.utf8.St:
  match st:
    case tx.utf8.St{+need, +code, +lo, +hi, +held, out}:
      tx.utf8.step.at(U32.is_eq(need, 0), U32.is_ge(b, lo) && U32.is_le(b, hi), U32.is_eq(need, 1), need, code, held, b, out)

# the end: what a sequence cut short held is U+FFFD a byte
def tx.utf8.end(st: tx.utf8.St) -> String:
  match st:
    case tx.utf8.St{need, code, lo, hi, +held, out}:
      String.reverse(tx.utf8.marks(held, out))

def tx.utf8.go(bs: List<&2, U32>, st: tx.utf8.St) -> String:
  match bs:
    case Nil{}:
      tx.utf8.end(st)
    case Con{+b, t}:
      tx.utf8.go(t, tx.utf8.step(st, b))

# decodeUtf8Lenient: a loop over the bytes, so of any length
def tx.utf8.lenient(bs: List<&2, U32>) -> String:
  tx.utf8.go(bs, tx.utf8.St{0, 0, 0, 0, 0, ""})
