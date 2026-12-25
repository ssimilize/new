-- Under the quilt: the open zip, the street, a pocket turned out, the knot, daylight at her chin.
-- python tools/shot.py plush/lining --size 568x320 --scale 1 --strip 3
return function(s)
	local w = require("../../../labs/plush/Setup")(s)
	local C, L = w.Config, w.Config.LINING
	local row = C.ById.zip
	w.size(2)
	w.put(row.x + 6, row.z)
	w.Client:Grab("zip")
	local function open(): number
		local zip = (w.h:Client(w.player).global.Plush.cords or {}).zip
		return zip and zip.out or 0
	end
	for _ = 1, 80 do -- until it is as far open as a house gets it
		w.walk(-1, 0, 0.1)
		if open() > 0.48 then
			break
		end
	end
	assert(
		open() > 0.48,
		string.format("the zip is only %.2f open, she stands at %.0f", open(), w.at().X - C.LAND.x)
	)
	w.look({ -120, 50, 80 }, { -172, 16, -9 }, 62)
	s:Shot("a house pulls, and the mouse believes it is he")
	w.Client:Let()
	w.size(1)
	w.put(-60, 40)
	w.look({ -120, 60, 110 }, { -170, 4, -9 }, 64)
	s:Shot("the zip is open")
	local x0, x1 = require(s.game:GetService("ReplicatedStorage").Systems.Plush.Lining).mouth(open())
	w.put((x0 + x1) / 2, row.z)
	for _ = 1, 40 do
		w.walk(0, 0, 0.1)
		if w.h:Session(w.player, "Plush").lining then
			break
		end
	end
	assert(
		w.h:Session(w.player, "Plush").lining,
		string.format("she did not fall in: %.2f open, she stands at %.0f", open(), w.at().X - C.LAND.x)
	)
	w.walk(0, 0, 1.5)
	w.size(0)
	local function deep(from, to, wide)
		local function point(p)
			return Vector3.new(C.LAND.x + p[1], L.y + p[2], C.LAND.z + p[3])
		end
		s:Camera(CFrame.lookAt(point(from), point(to)), wide or 70)
	end
	deep({ -114, 16, 8 }, { -240, 6, -6 })
	s:Shot("the lining")
	for n = 1, 4 do
		local pocket = C.ById["pocket_" .. n]
		local x, z = C.at(pocket.x, pocket.z * 0.88)
		w.Mount:Put(w.player, x, L.y, z, "scene")
		w.walk(0, 0, 0.6)
		w.Client:Grab("pocket_" .. n)
		w.walk(0, if pocket.z > 0 then -1 else 1, 1.2)
		w.Client:Let()
		w.walk(0, 0, 0.6)
		deep({ pocket.x + 24, 13, pocket.z * 0.1 }, { pocket.x - 4, 5, pocket.z * 0.8 }, 64)
		s:Shot("pocket " .. n)
	end
	local x, z = C.at(L.knot + 24, 4)
	w.Mount:Put(w.player, x, L.y, z, "scene")
	w.walk(0, 0, 1)
	deep({ L.knot + 52, 17, 16 }, { L.knot, 9, 8 })
	s:Shot("the knot")
	local order = require(s.game:GetService("ReplicatedStorage").Systems.Plush.Lining).order(1)
	for _, n in order do
		w.h:System("Plush")._lining:Knot(n)
	end
	w.walk(0, 0, 1.5)
	deep({ L.knot + 40, 15, 8 }, { L.west, 9, 0 })
	s:Shot("undone")
end
