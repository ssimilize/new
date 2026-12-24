import sys
sys.path.insert(0, sys.argv[1])
import stars
part = sys.argv[2]
if part == "a":  # equal sides, ties decided by timing
    for m in (1, 2, 3):
        stars.line("bigger", m, m, 3, 3, True, 1.0)
if part == "b":  # fewer lights than the wild one
    for m1, m2 in ((1, 2), (1, 3), (2, 3)):
        stars.line("bigger", m1, m2, 3, 3, True, 1.0)
if part == "c":  # more lights than the wild one
    for m1, m2 in ((2, 1), (3, 1), (3, 2)):
        stars.line("bigger", m1, m2, 3, 2, True, 1.0)
