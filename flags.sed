# Run with -n on the tasks before the inductive checks split into jobs.
# Each type (including each member of a mutual block) chooses one format.
# Retain a single character between lines.
/^decl|inductive|/!d
/&[^ ]* ?[tf]\{5\} /{
/&[^ ]* [^?]/b bad
s/.*/F/
}
s/^decl|inductive|.*/P/
G
/^F\nP/b bad
/^P\nF/b bad
s/\n.*//
h
d
:bad
s/.*/REJECT: mixed flagged and unflagged inductive types/p
q
