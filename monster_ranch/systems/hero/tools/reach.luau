--!native
--[[
	Which angles bring her right hand to a place: shoulder and elbow for the forehead, the mouth, the hip ... For writing a pose
	of an act (packages/Wear/Acts); the left arm has the same with Y and Z turned round.

		lune run systems/hero/tools/reach                 the places below
		lune run systems/hero/tools/reach x y z           a place of your own: studs from the middle of the head, right up ahead
]]
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Figure = Loader.get("Packages.Wear").Figure
local V3, CFrame = require("@lune/roblox").Vector3, require("../../../scripts/runtime/FixedCFrame")
local M, INDEX = Figure.M, Figure.INDEX

local PLACES = {
	{ "brow", 0.34, 0.42, 0.98 },
	{ "eyes", 0.3, -0.05, 1.06 },
	{ "cheek", 0.72, -0.35, 0.82 },
	{ "mouth", 0.16, -0.5, 1.02 },
	{ "chin", 0.14, -0.86, 0.86 },
	{ "ear", 1.12, 0, 0.1 },
	{ "crown", 0.62, 0.95, 0.1 },
	{ "roof", 0.42, 1.12, 0.3 },
	{ "back", 0.6, -0.1, -0.95 },
	{ "heart", 0.14, -1.55, 0.95 },
	{ "belly", 0.16, -2.05, 0.72 },
	{ "hip", 0.72, -2.3, 0.02 },
	{ "arms crossed", -0.22, -1.6, 0.66 },
}
if process.args[3] then
	PLACES = {
		{ "yours", tonumber(process.args[1]), tonumber(process.args[2]), tonumber(process.args[3]) },
	} :: any
end
local function near(p: any, a: any, b: any): number
	local d = b - a
	return (p - a - d * math.clamp((p - a):Dot(d) / d:Dot(d), 0, 1)).Magnitude
end
local out = Figure.rest()
local angles = {}
local function try(goal: any, s: any, e: any): (number, number)
	angles.rightshoulder, angles.rightelbow = s, e
	local at = Figure.solve(CFrame.new(), angles, out)
	local function spot(joint: string, x: number, y: number, z: number): any
		return (at[INDEX[joint]] * CFrame.new(x, y, z)).Position
	end
	local head = spot("neck", 0, M.head.Y - M.neckY, 0)
	local hand, elbow = spot("rightwrist", 0, -0.24, 0), spot("rightelbow", 0, 0, 0)
	local wrist = spot("rightwrist", 0, 0, 0)
	local want = head + V3.new(goal[2], goal[3], -goal[4])
	local far = (hand - want).Magnitude
	local bad = 0
	for _, p in { hand, wrist, elbow } do
		bad += math.max(0, 1.12 - (p - head).Magnitude)
		bad += math.max(0, 0.56 - near(p, spot("waist", 0, 0, 0), spot("neck", 0, -0.4, 0)))
		bad += math.max(0, 0.5 - near(p, spot("righthip", 0, 0, 0), spot("rightknee", 0, 0, 0)))
	end
	-- An elbow that hangs looks easier than one that is lifted.
	return far + 3 * bad + 0.0011 * math.abs(s.Z) + 0.0006 * math.abs(e.Z), far
end
for _, goal in PLACES do
	local best, score, miss = nil, math.huge, 0
	for x = -60, 180, 24 do
		for z = -30, 130, 20 do
			for e = 0, 130, 26 do
				for t = -100, 60, 32 do
					local s, l = V3.new(x, 0, z), V3.new(e, 0, t)
					local n, far = try(goal, s, l)
					if n < score then
						best, score, miss = { s, l }, n, far
					end
				end
			end
		end
	end
	local step = 12
	while step > 0.7 do
		local moved = false
		for i = 1, 2 do
			for _, way in { V3.new(step, 0, 0), V3.new(-step, 0, 0), V3.new(0, 0, step), V3.new(0, 0, -step) } do
				local s = { best[1], best[2] }
				s[i] += way
				if s[2].X >= 0 and s[2].X <= 132 then
					local n, far = try(goal, s[1], s[2])
					if n < score then
						best, score, miss, moved = s, n, far, true
					end
				end
			end
		end
		if not moved then
			step /= 2
		end
	end
	print(
		string.format(
			"%-13s S = v(%.0f, 0, %.0f), E = v(%.0f, 0, %.0f)   %.2f studs away",
			goal[1],
			best[1].X,
			best[1].Z,
			best[2].X,
			best[2].Z,
			miss
		)
	)
end
