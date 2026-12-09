# The proofs of PROPOSED.bend. Nothing here is trusted: `bend PROOF.bend`
# checks every def, `--verdict` rechecks them with BendTT's kernel.

import Base
import ./Case.bend as K
import ./Text.bend as X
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

def Proposed.lower_append(a, b):
  match a:
    case SNil{}:
      {==}
    case SCon{Chr{c}, t}:
      %append_assoc(K.tx.lower.c(c), X.tx.lower(t), X.tx.lower(b)) : {String.append(K.tx.lower.c(c), X.tx.lower(String.append(t, b))) == _ : String}
      %Proposed.lower_append(t, b) : {String.append(K.tx.lower.c(c), X.tx.lower(String.append(t, b))) == String.append(K.tx.lower.c(c), _) : String}
      {==}

def Proposed.upper_append(a, b):
  match a:
    case SNil{}:
      {==}
    case SCon{Chr{c}, t}:
      %append_assoc(K.tx.upper.c(c), X.tx.upper(t), X.tx.upper(b)) : {String.append(K.tx.upper.c(c), X.tx.upper(String.append(t, b))) == _ : String}
      %Proposed.upper_append(t, b) : {String.append(K.tx.upper.c(c), X.tx.upper(String.append(t, b))) == String.append(K.tx.upper.c(c), _) : String}
      {==}

def Proposed.lower_empty():
  {==}

def Proposed.upper_empty():
  {==}

def Proposed.lower_names():
  {==}

def Proposed.upper_names():
  {==}
