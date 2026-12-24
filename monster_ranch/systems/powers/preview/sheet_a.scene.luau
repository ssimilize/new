-- updraft, copy, comet: four bodies, two moments each. python tools/shot.py powers/sheet_a --size 568x320 --scale 1
return require("../tools/four")(
	{ "updraft", "copy", "comet" },
	nil,
	{ { 0.4, 1.6 }, { 0.6, 2 }, { 0.7, 2.4 }, { 1.6, 4.5 } }
)
