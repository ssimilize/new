--!native
--!optimize 2
--[[
	Many pieces side by side, each on the same plain hero: what one has to compare is in one picture.

		python tools/slot.py view lune run systems/hero_wear/tools/row neck/frostscarf,neck/emberscarf [views] [out] [look]
	views   front, back, side, run, small (as large as she is while one plays), top (the head alone), hand; joined with commas: every piece
	        is a column, every view a row. More than five pieces go on in the next block of rows
	look    a set whose colours and suit she wears (default stillwet's colours over the plain suit)
	Picture: build/shots/<out>.png (default row)
]]
local process = require("@lune/process")
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local Loader = require("../../../scripts/runtime/Loader")
local draw = require("../../hero_wings/tools/draw")
local png = require("../../hero/tools/png")
local V3, CFrame = roblox.Vector3, require("../../../scripts/runtime/FixedCFrame")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear = Loader.get("Packages.Wear")
local Palettes = Loader.get("Systems.HeroWings.Palettes")
local Figure = Wear.Figure
local rad = math.rad

local paths = string.split(process.args[1] or error("which pieces?", 0), ",")
local views = string.split(process.args[2] or "front,back", ",")
local out = process.args[3] or "row"
local SKY = { { 84, 164, 245 }, { 190, 226, 250 } }
local GREY = { { 218, 218, 220 }, { 218, 218, 220 } }

local places = {}
for _, folder in fs.readDir("systems") do
	local home = "systems/" .. folder .. "/src/shared/Wear"
	if string.sub(folder, 1, 4) == "hero" and fs.isDir(home) then
		local system = string.gsub("_" .. folder, "_(%l)", string.upper)
		for _, slot in fs.readDir(home) do
			for _, file in if fs.isDir(home .. "/" .. slot) then fs.readDir(home .. "/" .. slot) else {} do
				local id = string.match(file, "^(%w+)%.luau$")
				if id then
					places[slot .. "/" .. id] = "Systems." .. system .. ".Wear." .. slot .. "." .. id
				end
			end
		end
	end
end
local function piece(path: string): any
	return Loader.get(places[path] or error("no piece is called " .. path, 0))
end

local SUIT = { hair = "hair/spark", top = "top/nova", bottom = "bottom/drift", shoes = "shoes/strider" }
local VIEWS = {
	front = { yaw = 160, tall = 4.4, at = V3.new(-0.55, 2.75, 0) },
	back = { yaw = -18, tall = 4.4, at = V3.new(-0.55, 2.75, 0) },
	side = { yaw = -80, tall = 4.4, at = V3.new(0, 2.75, 0.5) },
	run = {
		yaw = -70,
		tall = 5.6,
		at = V3.new(0, 2.5, 0.6),
		pose = "run",
		wind = V3.new(0, 0, 17),
		sky = SKY,
	},
	small = { yaw = -25, tall = 34, at = V3.new(0, 6, 0), pose = "run", wind = V3.new(0, 0, 17), sky = SKY },
	top = { yaw = 160, tall = 3.6, at = V3.new(0, 4.9, 0) },
	hand = { yaw = 165, tall = 6.4, at = V3.new(0, 2.9, 0) },
}
local WIDE, HIGH, ACROSS = 330, 330, 5

local function shoot(hero: any, o: any): any
	local mover, sway = Wear.Poses.new(o.pose or "stand"), Wear.Sway.new(hero.chains)
	local now = {}
	for i = 1, 84 do
		mover:Step(1 / 60)
		-- (She really goes: the wind of her own way is in the cloth.)
		local at = CFrame.new(0, 0, if o.pose then -17 * (i - 84) / 60 else 0)
		now = Figure.solve(mover:Root(at), mover.angles, {})
		sway:Step(1 / 60, now, { wings = mover.wings, hands = mover.hands })
	end
	local fov = 16
	return draw(hero, Wear, {
		now = now,
		warps = table.clone(sway.warps),
		face = "neutral",
		eye = CFrame.new(o.at)
			* CFrame.Angles(0, rad(o.yaw), 0)
			* CFrame.Angles(rad(-(o.up or 6)), 0, 0)
			* CFrame.new(0, 0, o.tall / 2 / math.tan(rad(fov / 2))),
		fov = fov,
		wide = WIDE,
		high = HIGH,
		sky = o.sky or GREY,
	})
end

local blocks = math.ceil(#paths / ACROSS)
local columns = math.min(#paths, ACROSS)
local stride = columns * WIDE
local sheet = buffer.create(stride * blocks * #views * HIGH * 4)
buffer.fill(sheet, 0, 255)
for i, path in paths do
	local look = table.clone(Palettes[process.args[4] or "stillwet"])
	look.pieces, look.body = {}, { shoes = true }
	local mine = string.match(path, "^%w+")
	for slot, other in SUIT do
		if slot ~= mine then
			table.insert(look.pieces, other)
		end
	end
	table.insert(look.pieces, path)
	local hero = Wear.dress(look, piece, false)
	for _, why in hero.failed or {} do
		print("FAILED " .. why)
	end
	for k, view in views do
		local one = shoot(hero, VIEWS[view] or error("no view is called " .. view, 0))
		local x = (i - 1) % ACROSS * WIDE
		local y = ((i - 1) // ACROSS * #views + k - 1) * HIGH
		for row = 0, HIGH - 1 do
			buffer.copy(sheet, ((y + row) * stride + x) * 4, one, row * WIDE * 4, WIDE * 4)
		end
	end
	print(i .. " " .. path)
end
png("build/shots/" .. out .. ".png", sheet, stride, blocks * #views * HIGH)
print("build/shots/" .. out .. ".png")
