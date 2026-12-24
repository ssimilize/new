--!native
--[[
	Her two hands from near (packages/Wear/Hands), without the game: pictures in build/shots/<out>.png, in a few seconds.

		lune run systems/hero/tools/hands poses [out] [skin | glove | bare]      every pose, seen from its palm and from its back
		lune run systems/hero/tools/hands hold [out] [skin | glove | bare] [line]     a kitten in them, and one that strokes it
		lune run systems/hero/tools/hands film <pose> [out] [colours]             eight moments of what a pose does
]]
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Bodies = require("./bodies")
local Canvas = require("./canvas")
local Loader = require("../../../scripts/runtime/Loader")
local png = require("./png")

local V3, CFrame = roblox.Vector3, require("../../../scripts/runtime/FixedCFrame")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Hands = Loader.get("Packages.Wear.Hands")
local Figure = Loader.get("Packages.Wear.Figure")

local LOOKS = {
	skin = { skin = 0xFFD9BE, hand = 0xFFD9BE, sleeve = 0xFF6F91, trim = 0xFFF1D6 },
	deep = { skin = 0x9A5B3C, hand = 0x9A5B3C, sleeve = 0x4FC3E8, trim = 0xFFE27A },
	glove = { skin = 0xFFD9BE, hand = 0xFFFAF0, sleeve = 0x3D4B8F, trim = 0xFF6F91 },
	bare = { skin = 0xF2BE98, hand = 0xF2BE98, sleeve = 0xF2BE98 },
}

local args = process.args
local what = args[1] or "poses"
local rad = math.rad
local A = CFrame.Angles
local WIDE, TALL = 250, 270

local made = {}
local function hand(look: string, side: number): any
	if not made[look] then
		local t = os.clock()
		made[look] = Hands.make(LOOKS[look])
		local paint, ink = 0, 0
		for _, group in made[look][1].groups do
			if group.name == "ink" then
				ink += group.triangles
			else
				paint += group.triangles
			end
		end
		print(
			string.format(
				"%s: each %d triangles and %d of ink, both in %.2f s",
				look,
				paint,
				ink,
				os.clock() - t
			)
		)
	end
	return made[look][side]
end

local function draw(canvas: any, look: string, state: any, place: any, k: number)
	local scaled = {}
	for id, warp in state.warps do
		scaled[id] = place * (warp.Rotation + warp.Position)
	end
	canvas:Hero(hand(look, state.side), scaled, Figure.INDEX, place.Position, k, function() end)
end

local function camera(canvas: any, from: any, to: any, fov: number)
	canvas:Camera(CFrame.lookAt(from, to), fov)
	canvas.light = V3.new(0, 0, 0)
end

local function sheet(pictures: { { buffer } }, wide: number, tall: number, name: string)
	local across, down = #pictures[1], #pictures
	local all = buffer.create(across * wide * down * tall * 4)
	for r, row in pictures do
		for c, picture in row do
			for y = 0, tall - 1 do
				buffer.copy(
					all,
					(((r - 1) * tall + y) * across * wide + (c - 1) * wide) * 4,
					picture,
					y * wide * 4,
					wide * 4
				)
			end
		end
	end
	png("build/shots/" .. name .. ".png", all, across * wide, down * tall)
	print("build/shots/" .. name .. ".png")
end

if what == "poses" or what == "film" then
	local look = args[if what == "film" then 4 else 3] or "skin"
	local list = {}
	if what == "film" then
		for i = 0, 7 do
			table.insert(list, { args[2], 0.6 + i * 0.07 })
		end
	else
		for name in Hands.ROWS do
			table.insert(list, { name, 0 })
		end
		table.sort(list, function(a, b)
			return a[1] < b[1]
		end)
		-- Only one of them, large: ONE=grab
		if process.env.ONE then
			list, WIDE, TALL = { { process.env.ONE, 0 } }, 640, 690
		end
	end
	local rows = { {}, {} }
	for _, one in list do
		local state = Hands.new(1)
		state:Pose(one[1], { pace = 1 })
		if one[2] > 0 then
			for _ = 1, one[2] * 60 do
				state:Step(1 / 60)
			end
		else
			state:Step(0, true)
		end
		for r, from in { V3.new(-0.9, 4.2, 2.6), V3.new(1.2, -4.2, 2.2) } do
			local canvas = Canvas.new(WIDE, TALL)
			camera(canvas, from, V3.new(0.1, 0, -0.1), 40)
			draw(canvas, look, state, CFrame.new(), 1)
			table.insert(rows[r], canvas:Done())
		end
	end
	print(table.concat(
		(function()
			local names = {}
			for _, one in list do
				table.insert(names, one[1])
			end
			return names
		end)(),
		" "
	))
	-- Six in a row.
	local laid = {}
	for from = 1, #list, 6 do
		for _, r in rows do
			local line = {}
			for i = from, from + (if process.env.ONE then 0 else 5) do
				table.insert(line, r[i] or buffer.create(WIDE * TALL * 4))
			end
			table.insert(laid, line)
		end
	end
	sheet(laid, WIDE, TALL, args[if what == "film" then 3 else 2] or "hands")
elseif what == "hold" then
	local look, line = args[3] or "skin", args[4] or "staticat"
	local rig, parts = Bodies.rig(line, 1), Bodies.parts(line, 1)
	local bones = {}
	for i, bone in rig.bones do
		bones[i] = CFrame.new(bone.at[1], bone.at[2], bone.at[3])
	end
	local seat = V3.new(0, 3.42, -4.6)
	local rows = { {} }
	for n = 1, 4 do
		local canvas = Canvas.new(560, 320)
		canvas:Camera(CFrame.lookAt(V3.new(0, 5.15, -0.55), seat + V3.new(0, 0.72, 0)), 50)
		canvas.light = V3.new(0, 0, 0)
		canvas:Beast(parts, rig, bones, CFrame.new(seat) * A(0, math.pi, 0), 2)
		for _, side in { -1, 1 } do
			local state = Hands.new(side)
			if n > 1 and side == 1 then
				-- It comes from its own side and a little from below, its back towards us: on a cheek, on the belly, on its head.
				local spot = ({ V3.new(0.36, 1.12, 0.52), V3.new(0.12, 0.5, 0.45), V3.new(0.12, 1.86, 0.12) })[n - 1]
				local turn = ({ 58, 62, 74 })[n - 1]
				local place = CFrame.new(seat + spot)
					* A(0, 0, rad(turn))
					* A(rad(({ -26, -24, -58 })[n - 1]), 0, 0)
					* CFrame.fromMatrix(V3.new(), V3.new(-1, 0, 0), V3.new(0, 0, -1), V3.new(0, -1, 0))
				local head, belly =
					CFrame.new(seat + V3.new(0, 1.3, 0.08)), CFrame.new(seat + V3.new(0, 0.5, 0.05))
				local k = 0.62
				state:Pose("stroke")
				state:Step(0, true)
				local tip = state:Tip()
				local palm = place * CFrame.new(-tip * k)
				local over, under =
					Hands.egg(head, V3.new(0.62, 0.55, 0.5), palm, k),
					Hands.egg(belly, V3.new(0.42, 0.55, 0.42), palm, k)
				state:Pose("stroke", {
					pace = 0.5,
					skin = function(x, y, z)
						return math.min(over(x, y, z), under(x, y, z))
					end,
				})
				state:Step(0, true)
				draw(canvas, look, state, palm, k)
			else
				state:Pose("cup")
				state:Step(0, true)
				draw(
					canvas,
					look,
					state,
					CFrame.new(seat)
						* CFrame.new(side * 0.52, -0.02, 0.1)
						* A(rad(8), rad(side * 24), rad(side * 10)),
					1
				)
			end
		end
		table.insert(rows[(n + 1) // 2] or (function()
			rows[(n + 1) // 2] = {}
			return rows[(n + 1) // 2]
		end)(), canvas:Done())
	end
	sheet(rows, 560, 320, args[2] or "hands_hold")
end
