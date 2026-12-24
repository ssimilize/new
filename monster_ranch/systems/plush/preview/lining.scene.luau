-- Under the quilt: the open zip, the street, a pocket turned out, the knot, daylight at her chin.
-- python tools/shot.py plush/lining --size 568x320 --scale 1 --strip 3
return function(s)
	local w = require("../../../labs/plush/Setup")(s)
	local C, L = w.Config, w.Config.LINING
	local row = C.ById.zip
	w.size(2)
	w.put(row.x + 6, row.z)
	w.Client:Grab("zip")
	w.walk(-1, 0, 2.6)
	w.look({ -120, 50, 80 }, { -172, 16, -9 }, 62)
	s:Shot("a house pulls, and the mouse believes it is he")
	w.walk(-1, 0, 1)
	w.Client:Let()
	w.size(1)
	w.put(-60, 40)
	w.look({ -120, 60, 110 }, { -170, 4, -9 }, 64)
	s:Shot("the zip is open")
	w.put(-160, row.z)
	w.walk(0, 0, 2)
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
