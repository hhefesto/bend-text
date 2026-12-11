import Base
import ../Text.bend as X

# probe/Fold.bend: tx.fold against Data.Text's toCaseFold on every code
# point (probe/FoldDump.hs's lines: each a line of 256 code points, then
# its toCaseFold). Prints "N same, M differ" and, for each line that
# differs, the first code points where it does.
#
#   runghc probe/FoldDump.hs > fold.txt
#   bend probe/Fold.bend -o fold && ./fold fold.txt
#
# Every def is prefixed `fp.` (a program's defs share one namespace).

type fp.T is Data:
  fp.T{+s: Nat, +d: Nat, +t: String}

def fp.cps(n: Nat, s: String) -> String:
  match n s:
    case 0n x:
      ""
    case 1n+m SNil{}:
      "(end)"
    case 1n+m SCon{Chr{+c}, t}:
      " " ++ U32.show(c) ++ fp.cps(m, t)

# where a and b first differ: the code points from there on (a few)
def fp.diff(a: String, b: String) -> String:
  match a b:
    case SCon{Chr{+x}, +ta} SCon{Chr{+y}, +tb}:
      Bool.pick(String, U32.is_eq(x, y), fp.diff(ta, tb), "got" ++ fp.cps(6n, SCon{Chr{x}, ta}) ++ " want" ++ fp.cps(6n, SCon{Chr{y}, tb}))
    case p q:
      "got" ++ fp.cps(6n, p) ++ " want" ++ fp.cps(6n, q)

def fp.one(+got: String, +want: String, r: fp.T) -> fp.T:
  match r:
    case fp.T{+s, +d, +t}:
      Bool.pick(fp.T, String.eq(got, want), fp.T{1n+s, d, t}, fp.T{s, 1n+d, fp.diff(got, want) ++ "\n" ++ t})

def fp.go(ls: List<&2, String>) -> fp.T:
  match ls:
    case Con{+l, Con{+w, t}}:
      fp.one(X.tx.fold(l), w, fp.go(t))
    case x:
      fp.T{0n, 0n, ""}

def fp.report(r: fp.T) -> String:
  match r:
    case fp.T{+s, +d, +t}:
      Nat.show(s) ++ " same, " ++ Nat.show(d) ++ " differ\n" ++ t

def fp.got(r: File & Result<&1, &1, U32 & String, String>) -> IO(Unit):
  match r:
    case (f, Fail{e}):
      do IO<Unit>:
        File.close(f)
        IO.print("UNREAD")
    case (f, Done{+t}):
      do IO<Unit>:
        File.close(f)
        IO.print(fp.report(fp.go(String.split(t, '\n'))))

def fp.sized(r: File & Result<&1, &1, U32 & String, U32>) -> IO(Unit):
  match r:
    case (f, Fail{e}):
      do IO<Unit>:
        File.close(f)
        IO.print("UNREAD")
    case (f, Done{+n}):
      do IO<Unit>:
        r2 : File & Result<&1, &1, U32 & String, String> <- File.read(f, (n + 16 : U32))
        fp.got(r2)

def fp.opened(r: Result<&1, &1, U32 & String, File>) -> IO(Unit):
  match r:
    case Fail{e}:
      IO.print("UNREAD")
    case Done{f}:
      do IO<Unit>:
        r2 : File & Result<&1, &1, U32 & String, U32> <- File.size(f)
        fp.sized(r2)

def fp.own(xs: List<String>) -> List<&2, String>:
  match xs:
    case Nil{}:
      []
    case Con{x, t}:
      x <> fp.own(t)

def fp.args(as: List<&2, String>) -> IO(Unit):
  match as:
    case Con{prog, Con{+p, t}}:
      do IO<Unit>:
        r : Result<&1, &1, U32 & String, File> <- File.open(p, "r")
        fp.opened(r)
    case x:
      IO.print("usage: Fold.bend fold.txt")

def main() -> IO(Unit):
  do IO<Unit>:
    as : List<String> <- IO.args()
    fp.args(fp.own(as))
