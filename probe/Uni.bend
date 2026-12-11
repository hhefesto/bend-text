import Base
import ../Uni.bend as U

# probe/Uni.bend: Uni.bend's tx.uni.k at both ends of every range in
# probe/uni.txt (GHC's classes of the code points): "N same, M differ",
# and each range it differs on.
#
#   bend probe/Uni.bend -o uni && ./uni probe/uni.txt
#
# Every def is prefixed `up.` (a program's defs share one namespace).

type up.T is Data:
  up.T{+s: Nat, +d: Nat, +t: String}

def up.num(s: String) -> U32:
  Maybe.default(&2, U32, U32.read(s), 0)

def up.one(+lo: U32, +hi: U32, +k: U32, r: up.T) -> up.T:
  match r:
    case up.T{+s, +d, +t}:
      Bool.pick(up.T, U32.is_eq(U.tx.uni.k(lo), k) && U32.is_eq(U.tx.uni.k(hi), k), up.T{1n+s, d, t},
        up.T{s, 1n+d, U32.show(lo) ++ ".." ++ U32.show(hi) ++ " want " ++ U32.show(k) ++ " got " ++ U32.show(U.tx.uni.k(lo)) ++ "," ++ U32.show(U.tx.uni.k(hi)) ++ "\n" ++ t})

def up.line(ws: List<&2, String>, +r: up.T) -> up.T:
  match ws:
    case Con{+tag, Con{lo, Con{hi, Con{k, t}}}}:
      Bool.pick(up.T, String.eq(tag, "R"), up.one(up.num(lo), up.num(hi), up.num(k), r), r)
    case x:
      r

def up.go(ls: List<&2, String>) -> up.T:
  match ls:
    case Nil{}:
      up.T{0n, 0n, ""}
    case Con{l, t}:
      up.line(String.split(l, ' '), up.go(t))

def up.report(r: up.T) -> String:
  match r:
    case up.T{+s, +d, +t}:
      Nat.show(s) ++ " same, " ++ Nat.show(d) ++ " differ\n" ++ t

def up.got(r: File & Result<&1, &1, U32 & String, String>) -> IO(Unit):
  match r:
    case (f, Fail{e}):
      do IO<Unit>:
        File.close(f)
        IO.print("UNREAD")
    case (f, Done{+t}):
      do IO<Unit>:
        File.close(f)
        IO.print(up.report(up.go(String.split(t, '\n'))))

def up.sized(r: File & Result<&1, &1, U32 & String, U32>) -> IO(Unit):
  match r:
    case (f, Fail{e}):
      do IO<Unit>:
        File.close(f)
        IO.print("UNREAD")
    case (f, Done{+n}):
      do IO<Unit>:
        r2 : File & Result<&1, &1, U32 & String, String> <- File.read(f, (n + 16 : U32))
        up.got(r2)

def up.opened(r: Result<&1, &1, U32 & String, File>) -> IO(Unit):
  match r:
    case Fail{e}:
      IO.print("UNREAD")
    case Done{f}:
      do IO<Unit>:
        r2 : File & Result<&1, &1, U32 & String, U32> <- File.size(f)
        up.sized(r2)

def up.own(xs: List<String>) -> List<&2, String>:
  match xs:
    case Nil{}:
      []
    case Con{x, t}:
      x <> up.own(t)

def up.args(as: List<&2, String>) -> IO(Unit):
  match as:
    case Con{prog, Con{+p, t}}:
      do IO<Unit>:
        r : Result<&1, &1, U32 & String, File> <- File.open(p, "r")
        up.opened(r)
    case x:
      IO.print("usage: Uni.bend probe/uni.txt")

def main() -> IO(Unit):
  do IO<Unit>:
    as : List<String> <- IO.args()
    up.args(up.own(as))
