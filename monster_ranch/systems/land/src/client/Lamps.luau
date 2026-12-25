--[[
	Lamps: what burns at night. A lamp is a thing of the lands whose recipe has a row here; in the evening they go on one after the
	other, in the morning out. The glass is a piece of its own, dark or of light; only the nearest few throw real light.

		Lamps.new(ctx) -> lamps       lamps:Shown(one)  lamps:Hidden(one)     Stream says which stand: one = { row, at, factor, long }
		lamps:Moved(one, move | nil)  the thing stands at move * its place just now: its glass and its light go along
		lamps:Step(dark, eye)         a few times a second; dark = Air.dark(hour)          lamps:Count() -> all, burning
]]

local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

-- at: the middle of the glass, before scaling. on, off: the glass by night and by day; a lamp that has one of its own has neither here
-- and only throws light; tone: its light is not the warm one of a lamp. WARM is as yellow as the bulb, or it would turn white over the blue of the night.
local WARM = rgb(0xFFA63D)
local ROWS: { [string]: any } = {
	["toon/lantern"] = {
		at = Vector3.new(1.7, 5.4, 0),
		on = "toon/lantern_light",
		off = "toon/lantern_glass",
		lit = rgb(0xFFE08A),
		dark = rgb(0xE4DDF2),
		range = 26,
	},
	["toon/cottage"] = {
		at = Vector3.new(8.75, 6.6, 0),
		on = "toon/window_light",
		lit = rgb(0xFFD873),
		range = 24,
		glow = 6,
	},
	["toon/decor_bouncer_cap"] = {
		at = Vector3.new(0, 0.6, 0),
		lit = rgb(0xFF9AB8),
		tone = rgb(0xFF6FA4),
		range = 22,
		glow = 10,
	},
	["film/lamp"] = { at = Vector3.new(-0.2, 6.6, 0), lit = rgb(0xFFF1CC), range = 26, glow = 9 },
	["film/hut"] = { at = Vector3.new(0, 4, 5.4), lit = rgb(0xFFF1CC), range = 20, glow = 6 },
	["moon/lamp"] = { at = Vector3.new(0, 13, 6.4), lit = rgb(0xFFDB6A), range = 34, glow = 12 },
	["toon/treehouse"] = { at = Vector3.new(1.6, 7.5, 4.4), lit = rgb(0xFFD873), range = 14, glow = 4 },
	["toon/isle_lamp"] = { at = Vector3.new(0, -16, 0), lit = rgb(0xFFE27A), range = 60, glow = 26 },
	["jelly/cane"] = { at = Vector3.new(7, 11.6, 0), lit = rgb(0xFFE27A), range = 24, glow = 7 },
	["plush/lamp"] = { at = Vector3.new(6.4, -4, 0), lit = rgb(0xF2C95A), range = 60, glow = 30 },
	["fluff/decor_igloo"] = { at = Vector3.new(0, 2.6, 6), lit = rgb(0xFFD0A0), range = 20, glow = 6 },
}
local REAL = { 0, 4, 8 } -- real lights by quality
local HEAR = 110

local Lamps = {}
Lamps.__index = Lamps
Lamps.Rows = ROWS

function Lamps.new(ctx: any): any
	return setmetatable({ _ctx = ctx, _all = {}, _count = 0 }, Lamps)
end

-- The middle of its glass now.
local function middle(lamp: any): CFrame
	local one = lamp.one
	local at = one.at * CFrame.new(lamp.row.at * one.row.scale * one.factor)
	return if lamp.move then lamp.move * at else at
end

local function glass(self: any, lamp: any)
	local Kit, row, one = self._ctx.World.Kit, lamp.row, lamp.one
	if lamp.glass then
		Kit:Drop(lamp.glass)
	end
	local size = one.row.scale * one.factor
	local recipe = if lamp.on then row.on else row.off
	lamp.glass = recipe
		and Kit:Put(recipe, middle(lamp), {
			scale = size,
			colour = if lamp.on then row.lit else row.dark,
			shadow = false,
		})
	if lamp.light then
		lamp.light:Destroy()
		lamp.light = nil
	end
	if lamp.glow then
		lamp.glow:Destroy()
		lamp.glow = nil
	end
	if not lamp.on then
		return
	end
	local where = Instance.new("Attachment")
	where.Name = "LampGlow"
	where.Parent = workspace.Terrain
	where.WorldPosition = middle(lamp).Position
	local glow = Instance.new("ParticleEmitter") -- one slow ball of light at a time: it breathes
	self._ctx.Stage.Fx:Sprite(glow, "glow")
	glow.Color = ColorSequence.new(row.tone or WARM)
	glow.LightEmission, glow.LightInfluence = 0.45, 0
	glow.Size = NumberSequence.new((row.glow or 7) * size)
	glow.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})
	glow.Lifetime = NumberRange.new(2.4)
	glow.Rate = 2 / 2.4
	glow.Speed = NumberRange.new(0)
	glow.Parent = where
	lamp.glow = where
end

function Lamps:Shown(one: any)
	local row = ROWS[one.row.recipe]
	if not row then
		return
	end
	local n = Rng.seed("lamp", one.row.x, one.row.z)
	local lamp = {
		one = one,
		row = row,
		when = 0.25 + n % 100 / 100 * 0.45,
		on = (self._dark or 0) > 0.5,
		move = one.laid,
	}
	self._all[one] = lamp
	glass(self, lamp)
end

function Lamps:Moved(one: any, move: CFrame?)
	local lamp = self._all[one]
	if not lamp or lamp.move == move then
		return
	end
	lamp.move = move
	local at = middle(lamp)
	if lamp.glass then
		lamp.glass:PivotTo(at)
	end
	if lamp.glow then
		lamp.glow.WorldPosition = at.Position
	end
end

function Lamps:Hidden(one: any)
	local lamp = self._all[one]
	if not lamp then
		return
	end
	self._all[one] = nil
	if lamp.glass then
		self._ctx.World.Kit:Drop(lamp.glass)
	end
	if lamp.glow then
		lamp.glow:Destroy() -- and the light in it
	end
end

function Lamps:Step(dark: number, eye: Vector3)
	self._dark = dark
	local near = {}
	for one, lamp in self._all do
		local away = (one.at.Position - eye).Magnitude
		local on = dark > lamp.when
		if on ~= lamp.on then
			lamp.on = on
			glass(self, lamp)
			if away < HEAR then
				local Stage = self._ctx.Stage
				local at = one.at.Position + Vector3.new(0, 5, 0)
				Stage.Sound:Play(
					if on then "ding" else "clink",
					{ at = at, pitch = 0.85 + lamp.when * 0.5, volume = 0.5 }
				)
				if on then
					Stage.Fx:Burst("sparks", at, { size = 0.8, colour = lamp.row.lit })
				end
			end
		end
		if on then
			table.insert(near, { away, lamp })
		end
	end
	table.sort(near, function(a, b)
		return a[1] < b[1]
	end)
	local real = REAL[self._ctx.Prefs.Quality()] or 4
	for i, entry in near do
		local lamp = entry[2]
		if i <= real and not lamp.light then
			local light = Instance.new("PointLight")
			light.Color, light.Range, light.Brightness, light.Shadows =
				lamp.row.tone or WARM, lamp.row.range, 2.6, false
			light.Parent = lamp.glow
			lamp.light = light
		elseif i > real + 2 and lamp.light then
			lamp.light:Destroy()
			lamp.light = nil
		end
	end
end

function Lamps:Count(): (number, number)
	local all, burning = 0, 0
	for _, lamp in self._all do
		all += 1
		burning += if lamp.on then 1 else 0
	end
	return all, burning
end

return Lamps
