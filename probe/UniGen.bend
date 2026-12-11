import Base

# probe/UniGen.bend: writes Uni.bend from probe/uni.txt (probe/UniDump.hs's
# dump of what GHC's base and text know of each code point):
#
#   bend probe/UniGen.bend -o unigen && ./unigen probe/uni.txt > Uni.bend
#
# Uni.bend's tx.uni.k(c) is the class of the code point c (1 a letter, 2 a
# mark, 3 a number, 0 none), found by comparing c with the ranges' starts
# down a balanced tree (a def for each of its nodes: about 11 comparisons
# for any c); tx.title.c(c) is Data.Text's toTitle of c alone (its toUpper
# but for the code points uni.txt's T lines name, found the same way);
# tx.fold.c(c) is Data.Text's toCaseFold of c alone (its toLower but for
# the code points uni.txt's F lines name).
#
# Every def is prefixed `ug.` (a program's defs share one namespace).

def ug.if(-A: Data, b: Bool, t: Unit -> A, e: Unit -> A) -> A:
  match b:
    case True{}:
      t(Unit{})
    case False{}:
      e(Unit{})

# A range's start and class; a code point and its title case
type ug.R is Data:
  ug.R{+lo: U32, +k: U32}

type ug.T is Data:
  ug.T{+c: U32, +ds: List<&2, U32>}

# Reading uni.txt
# ---------------

def ug.num(s: String) -> U32:
  Maybe.default(&2, U32, U32.read(s), 0)

def ug.nums(ws: List<&2, String>) -> List<&2, U32>:
  match ws:
    case Nil{}:
      []
    case Con{w, t}:
      ug.num(w) <> ug.nums(t)

def ug.ws.keep(+w: String, +rest: List<&2, String>) -> List<&2, String>:
  Bool.pick(List<&2, String>, String.is_empty(w), rest, w <> rest)

def ug.words(ws: List<&2, String>) -> List<&2, String>:
  match ws:
    case Nil{}:
      []
    case Con{+w, t}:
      ug.ws.keep(w, ug.words(t))

def ug.r.of(ws: List<&2, String>) -> List<&2, ug.R>:
  match ws:
    case Con{r, Con{lo, Con{hi, Con{k, t}}}}:
      Bool.pick(List<&2, ug.R>, String.eq(r, "R"), [ug.R{ug.num(lo), ug.num(k)}], [])
    case x:
      []

def ug.t.of(ws: List<&2, String>) -> List<&2, ug.T>:
  match ws:
    case Con{+t, Con{c, ds}}:
      Bool.pick(List<&2, ug.T>, String.eq(t, "T"), [ug.T{ug.num(c), ug.nums(ds)}], [])
    case x:
      []

def ug.ranges(ls: List<&2, String>) -> List<&2, ug.R>:
  match ls:
    case Nil{}:
      []
    case Con{l, t}:
      List.append(&2, ug.R, ug.r.of(ug.words(String.split(l, ' '))), ug.ranges(t))

def ug.titles(ls: List<&2, String>) -> List<&2, ug.T>:
  match ls:
    case Nil{}:
      []
    case Con{l, t}:
      List.append(&2, ug.T, ug.t.of(ug.words(String.split(l, ' '))), ug.titles(t))

# the F lines: a code point and its case fold, as the T lines
def ug.f.of(ws: List<&2, String>) -> List<&2, ug.T>:
  match ws:
    case Con{+t, Con{c, ds}}:
      Bool.pick(List<&2, ug.T>, String.eq(t, "F"), [ug.T{ug.num(c), ug.nums(ds)}], [])
    case x:
      []

def ug.folds(ls: List<&2, String>) -> List<&2, ug.T>:
  match ls:
    case Nil{}:
      []
    case Con{l, t}:
      List.append(&2, ug.T, ug.f.of(ug.words(String.split(l, ' '))), ug.folds(t))

# Writing the trees
# -----------------

# A subtree: the defs it needs and the expression that is its answer
type ug.N is Data:
  ug.N{+defs: String, +expr: String}

def ug.name(+tree: String, +start: Nat, +n: Nat) -> String:
  "tx." ++ tree ++ ".a" ++ Nat.show(start) ++ "b" ++ Nat.show(n)

def ug.node(+name: String, +ty: String, +mid: U32, l: ug.N, r: ug.N) -> ug.N:
  match l r:
    case ug.N{+ld, +le} ug.N{+rd, +re}:
      ug.N{ld ++ rd ++ "def " ++ name ++ "(+c: U32) -> " ++ ty ++ ":\n  tx.uni.if(" ++ ty ++ ", U32.is_lt(c, " ++ U32.show(mid) ++ "), u => " ++ le ++ ",\n    u => " ++ re ++ ")\n\n", name ++ "(c)"}

def ug.r.lo(m: Maybe<&2, ug.R>) -> U32:
  match m:
    case Some{ug.R{+lo, k}}:
      lo
    case None{}:
      0

def ug.r.k(m: Maybe<&2, ug.R>) -> U32:
  match m:
    case Some{ug.R{lo, +k}}:
      k
    case None{}:
      0

# the class tree over the ranges rs (n of them, the first the start-th)
def ug.k.tree(+fuel: Nat, +rs: List<&2, ug.R>, +n: Nat, +start: Nat) -> ug.N:
  match fuel:
    case 0n:
      ug.N{"", "0"}
    case 1n+f:
      ug.if(ug.N, Nat.is_le(n, 1n), u => ug.N{"", U32.show(ug.r.k(List.get(&2, ug.R, rs, 0n)))},
        u => ug.node(ug.name("uni.k", start, n), "U32", ug.r.lo(List.get(&2, ug.R, rs, Nat.div(n, 2n))),
          ug.k.tree(f, List.take(&2, ug.R, rs, Nat.div(n, 2n)), Nat.div(n, 2n), start),
          ug.k.tree(f, List.drop(&2, ug.R, rs, Nat.div(n, 2n)), Nat.sub(n, Nat.div(n, 2n)), Nat.add(start, Nat.div(n, 2n)))))

def ug.str(ds: List<&2, U32>) -> String:
  match ds:
    case Nil{}:
      "\"\""
    case Con{+d, t}:
      "SCon{Chr{" ++ U32.show(d) ++ "}, " ++ ug.str(t) ++ "}"

def ug.t.c(m: Maybe<&2, ug.T>) -> U32:
  match m:
    case Some{ug.T{+c, ds}}:
      c
    case None{}:
      0

# a leaf: c's own string if it is the code point m names, else the
# fallback (els: "K.tx.upper.c(c)" for the title tree, "K.tx.lower.c(c)"
# for the fold tree)
def ug.t.leaf(+els: String, m: Maybe<&2, ug.T>) -> String:
  match m:
    case Some{ug.T{+c, +ds}}:
      "tx.uni.if(String, U32.is_eq(c, " ++ U32.show(c) ++ "), u => " ++ ug.str(ds) ++ ", u => " ++ els ++ ")"
    case None{}:
      els

# the tree (named tree) over the code points ts names (n of them, from
# start), each other code point's answer els
def ug.t.tree(+tree: String, +els: String, +fuel: Nat, +ts: List<&2, ug.T>, +n: Nat, +start: Nat) -> ug.N:
  match fuel:
    case 0n:
      ug.N{"", els}
    case 1n+f:
      ug.if(ug.N, Nat.is_le(n, 1n), u => ug.N{"", ug.t.leaf(els, List.get(&2, ug.T, ts, 0n))},
        u => ug.node(ug.name(tree, start, n), "String", ug.t.c(List.get(&2, ug.T, ts, Nat.div(n, 2n))),
          ug.t.tree(tree, els, f, List.take(&2, ug.T, ts, Nat.div(n, 2n)), Nat.div(n, 2n), start),
          ug.t.tree(tree, els, f, List.drop(&2, ug.T, ts, Nat.div(n, 2n)), Nat.sub(n, Nat.div(n, 2n)), Nat.add(start, Nat.div(n, 2n)))))

def ug.top(+name: String, +ty: String, t: ug.N) -> String:
  match t:
    case ug.N{+d, +e}:
      d ++ "def " ++ name ++ "(+c: U32) -> " ++ ty ++ ":\n  " ++ e ++ "\n"

def ug.head() -> String:
  "import Base\nimport ./Case.bend as K\n\n# Uni: what GHC's base (9.10.3: Unicode 15.1) and text (2.1.3) know of a\n# code point beside its case (Case.bend): tx.uni.k(c), its class (1 a\n# letter, isLetter; 2 a mark, isMark; 3 a number, isNumber; 0 none of\n# these), and tx.title.c(c), Data.Text's toTitle of c alone (its toUpper\n# but for 135 code points: the digraphs, Georgian, the ligatures and the\n# Greek letters with ypogegrammeni), and tx.fold.c(c), Data.Text's\n# toCaseFold of c alone (its toLower but for 297 code points: U+00DF ss,\n# final sigma, Cherokee, the ligatures, ...).\n#\n# Generated by probe/UniGen.bend from probe/uni.txt (probe/UniDump.hs): do\n# not edit. Each is a balanced tree of comparisons, a def for each node.\n#\n# Every def is prefixed `tx.` (a program's defs share one namespace).\n\n# a choice whose branches are computed only when taken\ndef tx.uni.if(-A: Data, b: Bool, t: Unit -> A, e: Unit -> A) -> A:\n  match b:\n    case True{}:\n      t(Unit{})\n    case False{}:\n      e(Unit{})\n\n"

def ug.gen(+src: String) -> String:
  ug.head()
    ++ ug.top("tx.uni.k", "U32", ug.k.tree(32n, ug.ranges(String.split(src, '\n')), List.length(&2, ug.R, ug.ranges(String.split(src, '\n'))), 0n))
    ++ "\n"
    ++ ug.top("tx.title.c", "String", ug.t.tree("title.t", "K.tx.upper.c(c)", 32n, ug.titles(String.split(src, '\n')), List.length(&2, ug.T, ug.titles(String.split(src, '\n'))), 0n))
    ++ "\n"
    ++ ug.top("tx.fold.c", "String", ug.t.tree("fold.t", "K.tx.lower.c(c)", 32n, ug.folds(String.split(src, '\n')), List.length(&2, ug.T, ug.folds(String.split(src, '\n'))), 0n))

# Reading the file
# ----------------

def ug.got(+path: String, r: File & Result<&1, &1, U32 & String, String>) -> IO(Unit):
  match r:
    case (f, Fail{e}):
      do IO<Unit>:
        File.close(f)
        IO.print("UNREAD " ++ path)
    case (f, Done{+t}):
      do IO<Unit>:
        File.close(f)
        IO.print(ug.gen(t))

def ug.sized(+path: String, r: File & Result<&1, &1, U32 & String, U32>) -> IO(Unit):
  match r:
    case (f, Fail{e}):
      do IO<Unit>:
        File.close(f)
        IO.print("UNREAD " ++ path)
    case (f, Done{+n}):
      do IO<Unit>:
        r2 : File & Result<&1, &1, U32 & String, String> <- File.read(f, (n + 16 : U32))
        ug.got(path, r2)

def ug.opened(+path: String, r: Result<&1, &1, U32 & String, File>) -> IO(Unit):
  match r:
    case Fail{e}:
      IO.print("UNREAD " ++ path)
    case Done{f}:
      do IO<Unit>:
        r2 : File & Result<&1, &1, U32 & String, U32> <- File.size(f)
        ug.sized(path, r2)

def ug.own(xs: List<String>) -> List<&2, String>:
  match xs:
    case Nil{}:
      []
    case Con{x, t}:
      x <> ug.own(t)

def ug.args(as: List<&2, String>) -> IO(Unit):
  match as:
    case Con{prog, Con{+p, t}}:
      do IO<Unit>:
        r : Result<&1, &1, U32 & String, File> <- File.open(p, "r")
        ug.opened(p, r)
    case x:
      IO.print("usage: UniGen.bend probe/uni.txt")

def main() -> IO(Unit):
  do IO<Unit>:
    as : List<String> <- IO.args()
    ug.args(ug.own(as))
