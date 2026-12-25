--[[
	Night: the lagoon shines from below, three lights in Medusa breathe with her song, its small jellyfish rise as lamps and light Medusa and the water, and in the canes of the candy
	wood hang kittens of light. Rules: shared/Night.

		local night = Night.new(ctx)
		night:Step(at, dark, t, pulse)        at = where I am, dark = Land:Dark(), t = the time all have in common, pulse = Clock.pulse
		night:Clear()                  as by day
]]

local Shared = game:GetService("ReplicatedStorage").Systems.Jelly
local Face = require(Shared.Face)
local Place = require(Shared.Place)
local Rules = require(Shared.Night)
local Thing = require(script.Parent.Thing)

local Night = {}
Night.__index = Night

local V, CF, ANGLES = Vector3.new, CFrame.new, CFrame.Angles
local MIDDLE = V(Place.X, 0, Place.Z)
local TINTS = { Color3.fromRGB(255, 140, 214), Color3.fromRGB(120, 246, 232), Color3.fromRGB(196, 160, 255) }
local WARM = Color3.fromRGB(255, 226, 150)
local HOOK = V(4, 21.4, 0) -- on the crook of jelly/cane, before scaling; its lamp hangs under it
local TOUCH = 15

function Night.new(ctx: any): any
	return setmetatable({ ctx = ctx, on = false, lamps = nil, canes = nil, kittens = {} }, Night)
end

local function lamp(ctx: any, colour: Color3, range: number, size: number?): any
	local part = Instance.new("Part")
	part.Name, part.Anchored, part.Transparency = "NightLamp", true, 1
	part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
	part.Size = V(1, 1, 1)
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows = colour, range, 0, false
	light.Parent = part
	if size then
		local glow = Instance.new("ParticleEmitter") -- one slow ball of light at a time
		ctx.Stage.Fx:Sprite(glow, "glow")
		glow.Color = ColorSequence.new(colour)
		glow.LightEmission, glow.LightInfluence = 0.5, 0
		glow.Size = NumberSequence.new(size)
		glow.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.45),
			NumberSequenceKeypoint.new(1, 1),
		})
		glow.Lifetime = NumberRange.new(2.4)
		glow.Rate = 2 / 2.4
		glow.Speed = NumberRange.new(0)
		glow.LockedToPart = true
		glow.Parent = part
	end
	part.Parent = workspace
	return { part = part, light = light }
end

-- The rows of the land: who rises, and where the hooks are.
function Night:_find()
	self.sleepers, self.canes = {}, {}
	local bed, wood = Rules.SHALLOWS, Rules.CANDY
	for _, row in self.ctx:Get("Land"):Rows("jelly") do
		local x, z = row.x - Place.X, row.z - Place.Z
		if row.recipe == "jelly/medusa" and (x - bed.x) ^ 2 + (z - bed.z) ^ 2 < bed.r * bed.r then
			table.insert(self.sleepers, { row = row, home = V(x, 0, z) })
		elseif row.recipe == "jelly/cane" and (x - wood.x) ^ 2 + (z - wood.z) ^ 2 < wood.r * wood.r then
			table.insert(self.canes, row)
		end
	end
end

function Night:_build()
	self.on = true
	self.lamps = {}
	for n, one in self.sleepers do
		local colour = TINTS[(n - 1) % #TINTS + 1]
		self.lamps[n] = {
			row = one.row,
			home = one.home,
			light = lamp(self.ctx, colour, 58, 22),
			pool = Thing.new(self.ctx, "jelly/night_pool", CF(MIDDLE), { colour = colour }),
		}
	end
	self.glow = Thing.new(self.ctx, "jelly/night_glow", CF(MIDDLE))
	self.hearts = {}
	for n, one in Rules.HEARTS do
		local skin = MIDDLE + V(one.x, Face.skin(one.x, one.z), one.z)
		-- Its lamp hangs over her: a light under her skin would only light her from the wrong side.
		local light = lamp(self.ctx, Color3.fromRGB(255, 150, 220), 60)
		light.part.CFrame = CF(skin + V(0, 20, 0))
		self.hearts[n] =
			{ light = light, thing = Thing.new(self.ctx, "jelly/night_heart_" .. n, CF(skin)), at = skin }
	end
	self.under = {}
	for n = 1, 6 do
		local a = n / 6 * 2 * math.pi
		local one = lamp(self.ctx, TINTS[n % 2 + 1], 60)
		one.part.CFrame = CF(MIDDLE + V(math.sin(a) * 136, 3, math.cos(a) * 136))
		self.under[n] = one
	end
end

function Night:_wood(at: Vector3, dark: number, t: number)
	local wood = Rules.CANDY
	local near = dark > 0.35
		and (at.X - Place.X - wood.x) ^ 2 + (at.Z - Place.Z - wood.z) ^ 2 < (wood.r + 260) ^ 2
	if not near then
		for n, one in self.kittens do
			one.thing:Drop()
			self.kittens[n] = nil
		end
		return
	end
	local Land = self.ctx:Get("Land")
	for n, row in self.canes do
		local one = self.kittens[n]
		if not one then
			local frame = Land:Place(row, 1)
			one = {
				thing = Thing.new(self.ctx, "jelly/light_kitten", frame),
				at = frame,
				scale = frame and row.scale or 1,
			}
			self.kittens[n] = one
		end
		local root = Land:RootOf(row)
		local frame = if root then root:GetPivot() else one.at
		local size = row.scale or 1
		local hook = frame * CF(HOOK * size)
		if
			(at - hook.Position).Magnitude < TOUCH + 4 * size and (not one.woke or t - one.woke > Rules.WAKES)
		then
			one.woke = t
			self.ctx.Stage.Sound:Voice("bubblin", "happy", { kg = 3, at = hook.Position })
			self.ctx.Stage.Fx:Burst("sparkle", hook.Position, { size = 4, colour = WARM })
		end
		local swing, glow = Rules.kitten(n, t, one.woke and t - one.woke)
		one.thing:Set(hook * ANGLES(math.rad(swing), math.pi / 2, 0), size)
		one.thing:Fade(glow * math.clamp((dark - 0.35) * 3, 0, 1))
	end
end

function Night:Step(at: Vector3, dark: number, t: number, pulse: number)
	if not self.sleepers then
		self:_find()
	end
	self:_wood(at, dark, t)
	if dark <= 0.02 then
		self:_day()
		return
	elseif not self.on then
		self:_build()
	end
	local Land = self.ctx:Get("Land")
	local places = {}
	for n, one in self.lamps do
		local share = Rules.share(n, dark)
		local where = Rules.lamp(n, #self.lamps, t, share, one.home)
		places[n] = where
		local move = where - one.home
		local over = MIDDLE + one.home
		-- It leans into its way, and turns a little.
		Land:Lay(
			one.row,
			CF(over + move) * ANGLES(0.12 * share * math.sin(t * 0.7 + n), t * 0.1 * share, 0) * CF(-over)
		)
		one.light.part.CFrame = CF(over + move + V(0, 7, 0))
		one.light.light.Brightness = 2.2 * share
		local wide, strong = Rules.pool(where.Y)
		one.pool:Set(CF(over.X + move.X, 0.5, over.Z + move.Z), V(wide, 1, wide))
		one.pool:Fade(strong * share)
	end
	for n, one in self.hearts do
		local strong = Rules.heart(n, dark, pulse, places)
		one.thing:Set(CF(one.at), 1)
		one.thing:Fade(strong)
		one.light.light.Brightness = 2.4 * strong
	end
	local breath = 0.86 + 0.14 * math.sin(t * 0.8)
	self.glow:Set(
		CF(MIDDLE + V(0, 0.4, 0)) * ANGLES(0, t * 0.01, 0),
		V(0.96 + 0.04 * breath, 1, 0.96 + 0.04 * breath)
	)
	self.glow:Fade(dark * breath)
	for _, one in self.under do
		one.light.Brightness = 1.7 * dark * breath
	end
end

function Night:_day()
	if not self.on then
		return
	end
	self.on = false
	local Land = self.ctx:Get("Land")
	for _, one in self.lamps do
		Land:Lay(one.row, nil)
		one.light.part:Destroy()
		one.pool:Drop()
	end
	for _, one in self.under do
		one.part:Destroy()
	end
	for _, one in self.hearts do
		one.light.part:Destroy()
		one.thing:Drop()
	end
	self.glow:Drop()
	self.lamps, self.under, self.glow, self.hearts = nil, nil, nil, nil
end

function Night:Clear()
	self:_day()
	for n, one in self.kittens do
		one.thing:Drop()
		self.kittens[n] = nil
	end
end

return Night
