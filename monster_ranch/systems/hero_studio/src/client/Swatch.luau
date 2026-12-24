--[[
	Swatch: a small cushion of every fabric, in the colours she wears. One picture for all of them, painted by the same rules
	as her clothes (packages/Wear/Stuff), a few milliseconds a frame.

		local swatch = Swatch.new(look, colours)     look = Live look; belongs to the scope it is made in
		swatch.Content()                             Live: the picture, nil until there is one (or where none may be made)
		Swatch.cell(id) -> offset, size              where a fabric is on it; "" = plain cloth
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Live = require(ReplicatedStorage.Packages.Live)
local Shape = require(ReplicatedStorage.Packages.Shape)
local Wear = require(ReplicatedStorage.Packages.Wear)
local Colours = require(ReplicatedStorage.Systems.HeroStudio.Colours)

local Cut, Stuff = Wear.Cut, Wear.Stuff

local Swatch = { Budget = 0.003 }

local SIDE, ACROSS = 80, 6
local WIDE = 0.8 -- studs of cloth in one cushion
local INK = 0x1B1535
local IDS = table.clone(Stuff.IDS)
table.insert(IDS, 1, "")
local DOWN = math.ceil(#IDS / ACROSS)

function Swatch.cell(id: string): (Vector2, Vector2)
	local n = (table.find(IDS, id) or 1) - 1
	return Vector2.new(n % ACROSS * SIDE, n // ACROSS * SIDE), Vector2.new(SIDE, SIDE)
end

-- A cushion seen from the front: round at its rim, flat in the middle, light from the upper left.
local function paint(pixels: buffer, n: number, stuff: any, main: number, rest: () -> ())
	local left, top = (n - 1) % ACROSS * SIDE, (n - 1) // ACROSS * SIDE
	local half = SIDE / 2
	local LX, LY, LZ = Cut.LIGHT[1], Cut.LIGHT[2], Cut.LIGHT[3]
	local dark = Cut.shade(main)
	local scale = SIDE / WIDE
	for row = 0, SIDE - 1 do
		for column = 0, SIDE - 1 do
			local u, v = (column + 0.5 - half) / (half - 1), (row + 0.5 - half) / (half - 1)
			local far = (u ^ 4 + v ^ 4) ^ 0.25
			local inside = (1 - far) * (half - 1) -- pixels
			if inside <= -0.5 then
				continue
			end
			local a, b = u * far ^ 3, -v * far ^ 3
			local c = -math.sqrt(math.max(0.05, 1 - a * a - b * b))
			local long = math.sqrt(a * a + b * b + c * c)
			a, b, c = a / long, b / long, c / long
			local x, y = u * WIDE / 2, -v * WIDE / 2
			local colour = main
			if stuff and stuff.under then
				colour = stuff.under(colour, x, y, 0, a, b, c, scale)
			end
			if a * LX + b * LY + c * LZ < 0.22 then
				colour = if colour == main then dark else Cut.shade(colour)
			end
			if stuff and stuff.over then
				colour = stuff.over(colour, x, y, 0, a, b, c, scale)
			end
			local line = math.clamp(4.5 - inside, 0, 1)
			if line > 0 then
				colour = Shape.Colour.mix(colour, INK, line)
			end
			local red, green, blue = Shape.Colour.split(colour)
			local at = ((top + row) * SIDE * ACROSS + left + column) * 4
			buffer.writeu8(pixels, at, red)
			buffer.writeu8(pixels, at + 1, green)
			buffer.writeu8(pixels, at + 2, blue)
			buffer.writeu8(pixels, at + 3, math.clamp(inside + 0.5, 0, 1) * 255)
		end
		rest()
	end
end

function Swatch.new(look: any): any
	local self = { Content = Live.Value(nil :: any) }
	local turn = 0
	Live.Effect(function()
		local now = look()
		local colours: any = {}
		for _, part in { "main", "second", "accent", "metal", "glow" } do
			colours[part] = Colours.BOX[now[part]].hex
		end
		local key = table.concat({ colours.main, colours.second, colours.accent }, " ")
		if key == self.key then
			return
		end
		self.key = key
		turn += 1
		local mine = turn
		task.spawn(function()
			local Picture = require(Players.LocalPlayer.PlayerScripts.Core.Stage.Picture)
			local pixels = buffer.create(SIDE * ACROSS * SIDE * DOWN * 4)
			local began = os.clock()
			local function rest()
				if os.clock() - began > Swatch.Budget then
					RunService.Heartbeat:Wait()
					began = os.clock()
				end
			end
			for n, id in IDS do
				paint(pixels, n, Stuff.new(id, colours), colours.main, rest)
				if mine ~= turn then
					return -- other colours by now, or nobody looks any more
				end
			end
			local content = Picture.from(pixels, SIDE * ACROSS, SIDE * DOWN)
			if mine == turn and content then
				self.Content(content)
			end
		end)
	end)
	Live.Cleanup(function()
		turn += 1
	end)
	return self
end

return Swatch
