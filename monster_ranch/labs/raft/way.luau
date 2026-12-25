-- Prints the way of the raft as CSV for way.py:  lune run labs/raft/way > file      columns: run, t, x, z, r, v, w, side, room
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init(string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", ""))
local Course, Config, Rng =
	Loader.get("Systems.Raft.Course"), Loader.get("Systems.Raft.Config"), Loader.get("Packages.Rng")
local function run(n, s, seconds, wild)
	local rng = Rng.new(7 + n)
	for k = 1, seconds * 4 do
		if wild and k % 60 == 0 then
			s.side, s.sail = rng:Float(-1, 1), Config.SAIL[rng:Int(1, 4)]
		end
		Course.step(s, 0)
		if k % 8 == 0 then
			print(
				string.format(
					"%d,%.1f,%.2f,%.2f,%.3f,%.2f,%.4f,%.2f,%.2f",
					n,
					s.t,
					s.x,
					s.z,
					s.r,
					s.v,
					s.w,
					s.side,
					Course.room(s)
				)
			)
		end
	end
end
run(0, Course.start(0.3, 1, 0), 1800, false)
for n = 1, 6 do
	run(n, Course.start(Rng.new(n):Float(0, 1), 1, 0), 900, true)
end
