--!native
--[[
	Do her hands and feet keep out of her own body? Every pose and every act, a whole move of it: how deep a hand goes into a
	thigh, into the trunk or into the head. (In an act a hand may touch: 0.16.)

		lune run systems/hero/tools/clear [pose or act]
]]
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear = Loader.get("Packages.Wear")
local Poses, Figure = Wear.Poses, Wear.Figure
local V3, CFrame = roblox.Vector3, require("../../../scripts/runtime/FixedCFrame")
local M, INDEX = Figure.M, Figure.INDEX

local function near(p: any, a: any, b: any): number
	local d = b - a
	local u = math.clamp((p - a):Dot(d) / d:Dot(d), 0, 1)
	return (p - a - d * u).Magnitude
end

local HAND = V3.new(0, -0.24, 0) -- the middle of a fist, below the wrist
local BALL = 0.2
local rows = {}
local names = {}
for name in Poses.ROWS do
	names[name] = "pose"
end
for name in Poses.ACTS do
	names[name] = "act"
end
for name, kind in names do
	if process.args[1] and process.args[1] ~= name then
		continue
	end
	local act = Poses.ACTS[name]
	local mover = Poses.new(if act then "stand" else name)
	mover:Set(name)
	local out = Figure.rest()
	local worst: { [string]: number } = {}
	local moment = {}
	for step = 1, if act then math.floor(math.min(act.seconds, 12) * 30) else 90 do
		mover:Step(1 / 30)
		if step < 30 and kind == "pose" then
			continue
		end
		local at = Figure.solve(CFrame.new(), mover.angles, out)
		local function spot(joint: string, off: any): any
			return (at[INDEX[joint]] * CFrame.new(off.X, off.Y, off.Z)).Position
		end
		local function note(what: string, deep: number)
			if deep > (worst[what] or -9) then
				worst[what], moment[what] = deep, step / 30
			end
		end
		for _, side in { "left", "right" } do
			local hand = spot(side .. "wrist", HAND)
			for _, leg in { "left", "right" } do
				local hip, knee = spot(leg .. "hip", V3.zero), spot(leg .. "knee", V3.zero)
				note("hand in thigh", BALL + 0.33 - near(hand, hip, knee))
			end
			note(
				"hand in trunk",
				BALL + 0.42 - near(hand, spot("waist", V3.zero), spot("neck", V3.new(0, -0.4, 0)))
			)
			note(
				"hand in head",
				BALL + 0.95 - (hand - spot("neck", V3.new(0, M.head.Y - M.neckY, 0))).Magnitude
			)
		end
	end
	for what, deep in worst do
		if deep > (if act then 0.16 else 0.05) then
			table.insert(
				rows,
				{ deep, string.format("%-12s %s  %.2f at %.1f s", name, what, deep, moment[what]) }
			)
		end
	end
end
table.sort(rows, function(a, b)
	return a[1] > b[1]
end)
for _, row in rows do
	print(row[2])
end
print(#rows .. " places")
