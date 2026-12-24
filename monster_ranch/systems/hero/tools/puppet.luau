--!native
--[[
	Movement as a puppet: every act and dance as a row of small figures, a hundred of them in two seconds. For the timing and
	the line of a pose; how she really looks is tools/view (film) and tools/shot.py.

		lune run systems/hero/tools/puppet <act or pose> ... [-- pictures yaw]     writes build/tmp/puppet.json
		python systems/hero/tools/puppet.py [out]                                  draws it: build/shots/<out>.png
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear = Loader.get("Packages.Wear")
local Poses, Figure = Wear.Poses, Wear.Figure
local CFrame = require("../../../scripts/runtime/FixedCFrame")

local names, pictures, yaw = {}, 12, 160
local numbers = false
for _, word in process.args do
	if word == "--" then
		numbers = true
	elseif numbers then
		if tonumber(word) and pictures == 12 and tonumber(word) < 60 then
			pictures = tonumber(word) :: number
		else
			yaw = tonumber(word) or yaw
		end
	elseif word == "dances" then
		for _, name in Poses.Acts.DANCES do
			table.insert(names, name)
		end
	else
		table.insert(names, word)
	end
end

local rows = {}
local look = CFrame.Angles(0, math.rad(yaw), 0)
for _, name in names do
	local act = Poses.ACTS[name]
	local seconds = if act then act.seconds else 2
	local mover = Poses.new("stand")
	mover.Clock = 0
	local out = Figure.rest()
	local row = { name = name, seconds = seconds, pictures = {} }
	local time, step = 0, 1 / 60
	mover:Set(name)
	for i = 1, pictures do
		local at = (i - 0.5) / pictures * seconds
		while time < at do
			mover.Clock = time + step
			mover:Step(step)
			time += step
		end
		Figure.solve(look * mover:Root(CFrame.new()), mover.angles, out)
		local joints = {}
		for joint, index in Figure.INDEX do
			local cframe = out[index]
			local p, f, u, r = cframe.Position, cframe.LookVector, cframe.UpVector, cframe.RightVector
			joints[joint] = { p.X, p.Y, p.Z, f.X, f.Y, f.Z, u.X, u.Y, u.Z, r.X, r.Y, r.Z }
		end
		table.insert(row.pictures, { time = time, joints = joints, face = mover.face or "" })
	end
	table.insert(rows, row)
end
fs.writeFile(
	"build/tmp/puppet.json",
	serde.encode("json", { rows = rows, head = Figure.M.head.Y - Figure.M.neckY })
)
