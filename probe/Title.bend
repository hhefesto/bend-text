import Base
import ../Text.bend as X

# probe/Title.bend: tx.title against Data.Text's toTitle on every code
# point (probe/TitleDump.hs's lines: each a line of words, then its
# toTitle). Prints "N same, M differ" and, for each line that differs, the
# first code points where it does.
#
#   runghc probe/TitleDump.hs > title.txt
#   bend probe/Title.bend -o title && ./title title.txt
#
# Every def is prefixed `tp.` (a program's defs share one namespace).

type tp.T is Data:
  tp.T{+s: Nat, +d: Nat, +t: String}

def tp.cps(n: Nat, s: String) -> String:
  match n s:
    case 0n x:
      ""
    case 1n+m SNil{}:
      "(end)"
    case 1n+m SCon{Chr{+c}, t}:
      " " ++ U32.show(c) ++ tp.cps(m, t)

# where a and b first differ: the code points from there on (a few)
def tp.diff(a: String, b: String) -> String:
  match a b:
    case SCon{Chr{+x}, +ta} SCon{Chr{+y}, +tb}:
      Bool.pick(String, U32.is_eq(x, y), tp.diff(ta, tb), "got" ++ tp.cps(6n, SCon{Chr{x}, ta}) ++ " want" ++ tp.cps(6n, SCon{Chr{y}, tb}))
    case p q:
      "got" ++ tp.cps(6n, p) ++ " want" ++ tp.cps(6n, q)

def tp.one(+got: String, +want: String, r: tp.T) -> tp.T:
  match r:
    case tp.T{+s, +d, +t}:
      Bool.pick(tp.T, String.eq(got, want), tp.T{1n+s, d, t}, tp.T{s, 1n+d, tp.diff(got, want) ++ "\n" ++ t})

def tp.go(ls: List<&2, String>) -> tp.T:
  match ls:
    case Con{+l, Con{+w, t}}:
      tp.one(X.tx.title(l), w, tp.go(t))
    case x:
      tp.T{0n, 0n, ""}

def tp.report(r: tp.T) -> String:
  match r:
    case tp.T{+s, +d, +t}:
      Nat.show(s) ++ " same, " ++ Nat.show(d) ++ " differ\n" ++ t

def tp.got(r: File & Result<&1, &1, U32 & String, String>) -> IO(Unit):
  match r:
    case (f, Fail{e}):
      do IO<Unit>:
        File.close(f)
        IO.print("UNREAD")
    case (f, Done{+t}):
      do IO<Unit>:
        File.close(f)
        IO.print(tp.report(tp.go(String.split(t, '\n'))))

def tp.sized(r: File & Result<&1, &1, U32 & String, U32>) -> IO(Unit):
  match r:
    case (f, Fail{e}):
      do IO<Unit>:
        File.close(f)
        IO.print("UNREAD")
    case (f, Done{+n}):
      do IO<Unit>:
        r2 : File & Result<&1, &1, U32 & String, String> <- File.read(f, (n + 16 : U32))
        tp.got(r2)

def tp.opened(r: Result<&1, &1, U32 & String, File>) -> IO(Unit):
  match r:
    case Fail{e}:
      IO.print("UNREAD")
    case Done{f}:
      do IO<Unit>:
        r2 : File & Result<&1, &1, U32 & String, U32> <- File.size(f)
        tp.sized(r2)

def tp.own(xs: List<String>) -> List<&2, String>:
  match xs:
    case Nil{}:
      []
    case Con{x, t}:
      x <> tp.own(t)

def tp.args(as: List<&2, String>) -> IO(Unit):
  match as:
    case Con{prog, Con{+p, t}}:
      do IO<Unit>:
        r : Result<&1, &1, U32 & String, File> <- File.open(p, "r")
        tp.opened(r)
    case x:
      IO.print("usage: Title.bend title.txt")

def main() -> IO(Unit):
  do IO<Unit>:
    as : List<String> <- IO.args()
    tp.args(tp.own(as))
