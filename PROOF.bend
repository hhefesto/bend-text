# The proofs of PROPOSED.bend. Nothing here is trusted: `bend PROOF.bend`
# checks every def, `--verdict` rechecks them with BendTT's kernel.

import Base
import ./Case.bend as K
import ./Uni.bend as U
import ./Text.bend as X
import ./Utf8.bend as U8
import ./PROPOSED.bend as Proposed

# joining text is associative
law append_assoc:
  for +x: String
  for +y: String
  for +z: String
  {String.append(x, String.append(y, z)) == String.append(String.append(x, y), z) : String}

def append_assoc(x, y, z):
  match x:
    case SNil{}:
      {==}
    case SCon{h, t}:
      %append_assoc(t, y, z) : {SCon{h, String.append(t, String.append(y, z))} == SCon{h, _} : String}
      {==}

# nothing joined after a text leaves it as it is
law append_nil:
  for +x: String
  {String.append(x, "") == x : String}

def append_nil(x):
  match x:
    case SNil{}:
      {==}
    case SCon{+h, +t}:
      %append_nil(t) : {SCon{h, String.append(t, "")} == SCon{h, _} : String}
      {==}

# The loops are the definitions
# -----------------------------
#
# A loop writes each code point's case reversed onto what it has written
# (tx.rev.onto), so what it has written, reversed onto the rest y, is what
# it started from (acc), then the definition's text, then y (lower_rev).
# For that: reversing a piece onto a text and the whole onto y is the text,
# then the piece and y (rev_append). From nothing, onto nothing: the
# definition's text (and nothing after it, append_nil).

# R(R(s, a), y) is R(a, s ++ y)
law rev_append:
  for +s: String
  for +a: String
  for +y: String
  {X.tx.rev.onto(X.tx.rev.onto(s, a), y) == X.tx.rev.onto(a, String.append(s, y)) : String}

def rev_append(s, a, y):
  match s:
    case SNil{}:
      {==}
    case SCon{+h, +t}:
      rev_append(t, SCon{h, a}, y)

law lower_rev:
  for s: String
  for +acc: String
  for +y: String
  {X.tx.rev.onto(X.tx.lower.rev(s, acc), y) == X.tx.rev.onto(acc, String.append(X.tx.lower.spec(s), y)) : String}

def lower_rev(s, acc, y):
  match s:
    case SNil{}:
      {==}
    case SCon{Chr{+c}, +t}:
      %append_assoc(K.tx.lower.c(c), X.tx.lower.spec(t), y) : {X.tx.rev.onto(X.tx.lower.rev(SCon{Chr{c}, t}, acc), y) == X.tx.rev.onto(acc, _) : String}
      %rev_append(K.tx.lower.c(c), acc, String.append(X.tx.lower.spec(t), y)) : {X.tx.rev.onto(X.tx.lower.rev(SCon{Chr{c}, t}, acc), y) == _ : String}
      lower_rev(t, X.tx.rev.onto(K.tx.lower.c(c), acc), y)

law upper_rev:
  for s: String
  for +acc: String
  for +y: String
  {X.tx.rev.onto(X.tx.upper.rev(s, acc), y) == X.tx.rev.onto(acc, String.append(X.tx.upper.spec(s), y)) : String}

def upper_rev(s, acc, y):
  match s:
    case SNil{}:
      {==}
    case SCon{Chr{+c}, +t}:
      %append_assoc(K.tx.upper.c(c), X.tx.upper.spec(t), y) : {X.tx.rev.onto(X.tx.upper.rev(SCon{Chr{c}, t}, acc), y) == X.tx.rev.onto(acc, _) : String}
      %rev_append(K.tx.upper.c(c), acc, String.append(X.tx.upper.spec(t), y)) : {X.tx.rev.onto(X.tx.upper.rev(SCon{Chr{c}, t}, acc), y) == _ : String}
      upper_rev(t, X.tx.rev.onto(K.tx.upper.c(c), acc), y)

law fold_rev:
  for s: String
  for +acc: String
  for +y: String
  {X.tx.rev.onto(X.tx.fold.rev(s, acc), y) == X.tx.rev.onto(acc, String.append(X.tx.fold.spec(s), y)) : String}

def fold_rev(s, acc, y):
  match s:
    case SNil{}:
      {==}
    case SCon{Chr{+c}, +t}:
      %append_assoc(U.tx.fold.c(c), X.tx.fold.spec(t), y) : {X.tx.rev.onto(X.tx.fold.rev(SCon{Chr{c}, t}, acc), y) == X.tx.rev.onto(acc, _) : String}
      %rev_append(U.tx.fold.c(c), acc, String.append(X.tx.fold.spec(t), y)) : {X.tx.rev.onto(X.tx.fold.rev(SCon{Chr{c}, t}, acc), y) == _ : String}
      fold_rev(t, X.tx.rev.onto(U.tx.fold.c(c), acc), y)

def Proposed.lower_spec(s):
  %append_nil(X.tx.lower.spec(s)) : {X.tx.lower(s) == _ : String}
  lower_rev(s, "", "")

def Proposed.fold_spec(s):
  %append_nil(X.tx.fold.spec(s)) : {X.tx.fold(s) == _ : String}
  fold_rev(s, "", "")

def Proposed.upper_spec(s):
  %append_nil(X.tx.upper.spec(s)) : {X.tx.upper(s) == _ : String}
  upper_rev(s, "", "")

# Case is a morphism of text
# --------------------------
#
# Proved of the definitions (one code point's case, then the rest's), then
# of the loops, which are the definitions.

law lower_spec_append:
  for +a: String
  for +b: String
  {X.tx.lower.spec(String.append(a, b)) == String.append(X.tx.lower.spec(a), X.tx.lower.spec(b)) : String}

def lower_spec_append(a, b):
  match a:
    case SNil{}:
      {==}
    case SCon{Chr{c}, t}:
      %append_assoc(K.tx.lower.c(c), X.tx.lower.spec(t), X.tx.lower.spec(b)) : {String.append(K.tx.lower.c(c), X.tx.lower.spec(String.append(t, b))) == _ : String}
      %lower_spec_append(t, b) : {String.append(K.tx.lower.c(c), X.tx.lower.spec(String.append(t, b))) == String.append(K.tx.lower.c(c), _) : String}
      {==}

law upper_spec_append:
  for +a: String
  for +b: String
  {X.tx.upper.spec(String.append(a, b)) == String.append(X.tx.upper.spec(a), X.tx.upper.spec(b)) : String}

def upper_spec_append(a, b):
  match a:
    case SNil{}:
      {==}
    case SCon{Chr{c}, t}:
      %append_assoc(K.tx.upper.c(c), X.tx.upper.spec(t), X.tx.upper.spec(b)) : {String.append(K.tx.upper.c(c), X.tx.upper.spec(String.append(t, b))) == _ : String}
      %upper_spec_append(t, b) : {String.append(K.tx.upper.c(c), X.tx.upper.spec(String.append(t, b))) == String.append(K.tx.upper.c(c), _) : String}
      {==}

def Proposed.lower_append(a, b):
  %Equal.sym(String, X.tx.lower(String.append(a, b)), X.tx.lower.spec(String.append(a, b)), Proposed.lower_spec(String.append(a, b))) : {_ == String.append(X.tx.lower(a), X.tx.lower(b)) : String}
  %Equal.sym(String, X.tx.lower(a), X.tx.lower.spec(a), Proposed.lower_spec(a)) : {X.tx.lower.spec(String.append(a, b)) == String.append(_, X.tx.lower(b)) : String}
  %Equal.sym(String, X.tx.lower(b), X.tx.lower.spec(b), Proposed.lower_spec(b)) : {X.tx.lower.spec(String.append(a, b)) == String.append(X.tx.lower.spec(a), _) : String}
  lower_spec_append(a, b)

def Proposed.upper_append(a, b):
  %Equal.sym(String, X.tx.upper(String.append(a, b)), X.tx.upper.spec(String.append(a, b)), Proposed.upper_spec(String.append(a, b))) : {_ == String.append(X.tx.upper(a), X.tx.upper(b)) : String}
  %Equal.sym(String, X.tx.upper(a), X.tx.upper.spec(a), Proposed.upper_spec(a)) : {X.tx.upper.spec(String.append(a, b)) == String.append(_, X.tx.upper(b)) : String}
  %Equal.sym(String, X.tx.upper(b), X.tx.upper.spec(b), Proposed.upper_spec(b)) : {X.tx.upper.spec(String.append(a, b)) == String.append(X.tx.upper.spec(a), _) : String}
  upper_spec_append(a, b)

law fold_spec_append:
  for +a: String
  for +b: String
  {X.tx.fold.spec(String.append(a, b)) == String.append(X.tx.fold.spec(a), X.tx.fold.spec(b)) : String}

def fold_spec_append(a, b):
  match a:
    case SNil{}:
      {==}
    case SCon{Chr{c}, t}:
      %append_assoc(U.tx.fold.c(c), X.tx.fold.spec(t), X.tx.fold.spec(b)) : {String.append(U.tx.fold.c(c), X.tx.fold.spec(String.append(t, b))) == _ : String}
      %fold_spec_append(t, b) : {String.append(U.tx.fold.c(c), X.tx.fold.spec(String.append(t, b))) == String.append(U.tx.fold.c(c), _) : String}
      {==}

def Proposed.fold_append(a, b):
  %Equal.sym(String, X.tx.fold(String.append(a, b)), X.tx.fold.spec(String.append(a, b)), Proposed.fold_spec(String.append(a, b))) : {_ == String.append(X.tx.fold(a), X.tx.fold(b)) : String}
  %Equal.sym(String, X.tx.fold(a), X.tx.fold.spec(a), Proposed.fold_spec(a)) : {X.tx.fold.spec(String.append(a, b)) == String.append(_, X.tx.fold(b)) : String}
  %Equal.sym(String, X.tx.fold(b), X.tx.fold.spec(b), Proposed.fold_spec(b)) : {X.tx.fold.spec(String.append(a, b)) == String.append(X.tx.fold.spec(a), _) : String}
  fold_spec_append(a, b)

def Proposed.fold_empty():
  {==}

def Proposed.fold_names():
  {==}

def Proposed.infix_names():
  {==}

def Proposed.break_end_names():
  {==}

def Proposed.lower_empty():
  {==}

def Proposed.upper_empty():
  {==}

def Proposed.lower_names():
  {==}

def Proposed.upper_names():
  {==}

def Proposed.utf8_empty():
  {==}

def Proposed.utf8_names():
  {==}

def Proposed.utf8_marks():
  {==}
