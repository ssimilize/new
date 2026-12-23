--[[
	Lights: somebody else on this server has hatched somebody rare. A light stands over that ranch for a few seconds, blue
	for a rare one and gold for a legendary one, tall enough to be seen from anywhere, also out of the sky. Who it is, it
	does not say: whoever wants to know walks over.

		local lights = Lights.new(ctx, mine)      mine = number of the own plot, which has its own show
		lights:Step(dt)   lights:Destroy()

	Nothing is sent for it: `global.Ranch.plots` tells everybody who lives where, and a newcomer or one more twin there means
	an egg. Rows that were there when they were first seen are not news, nor is a plot that has changed hands.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lines = require(ReplicatedStorage.Content.Lines)
local Ranch = require(ReplicatedStorage.Content.Ranch)
local Sky = require(ReplicatedStorage.Content.Sky)

type Any = any

local Lights = {}
Lights.__index = Lights

local FROM = 3 -- rarity
local LATER = 4.5 -- the row changes when the flight has landed; her owner is still tapping
local LONG = { [3] = 6, [4] = 10 }
local MOST = 3
local TALL = { [3] = 150, [4] = 420 }
local WIDE = { [3] = 7, [4] = 12 }

function Lights.new(ctx: Any, mine: number): Any
	local self: Any = setmetatable({
		_ctx = ctx,
		_mine = "p" .. mine,
		_known = {}, -- [plot] = { user, [line] = twins }
		_list = {},
		_time = 0,
	}, Lights)
	self:_read(ctx.Store:Get("global.Ranch.plots"))
	self._stop = ctx.Store:Watch("global.Ranch.plots", function(plots)
		self:_read(plots)
	end)
	return self
end

function Lights:_read(plots: Any)
	local known = {}
	for key, row in plots or {} do
		local before = self._known[key]
		local now = { user = row.user, lines = {} }
		local best = 0
		for line, pet in row.pets or {} do
			local twins = pet.twins or 0
			now.lines[line] = twins
			local kind = Lines.ById[line]
			local was = before and before.user == row.user and before.lines[line]
			local news = before and before.user == row.user and (was == nil or twins > was)
			if news and kind and kind.rarity > best then
				best = kind.rarity
			end
		end
		known[key] = now
		if best >= FROM and key ~= self._mine then
			self:_soon(key, best, row.name)
		end
	end
	self._known = known
end

function Lights:_soon(key: string, rarity: number, name: any)
	if #self._list < MOST then
		table.insert(self._list, { key = key, rarity = rarity, name = name, at = self._time + LATER })
	end
end

local function pillar(parent: Instance, colour: Color3): BasePart
	local part = Instance.new("Part")
	part.Name = "Pillar"
	part.Shape = Enum.PartType.Cylinder
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow =
		true, false, false, false, false
	part.Material = Enum.Material.Neon
	part.Color = colour
	part.Transparency = 1
	part.Parent = parent
	return part
end

function Lights:_begin(light: Any)
	local Stage = self._ctx.Stage
	local colour = Lines.Rarities[light.rarity].colour
	local plot = Sky.plot(tonumber(string.sub(light.key, 2)) :: number)
	light.base = (plot * CFrame.new(Ranch.CRADLE)).Position
	light.folder = Instance.new("Folder")
	light.folder.Name = "HatchLight"
	light.folder.Parent = workspace
	light.outer = pillar(light.folder, colour)
	light.inner = pillar(light.folder, colour:Lerp(Color3.new(1, 1, 1), 0.6))
	light.next = 0
	Stage.Sound:Play(if light.rarity == 4 then "legendary" else "rare", { volume = 0.35 })
	if light.rarity == 4 and light.name and self._ctx.UI.Hud.Now() ~= "flight" then
		self._ctx.UI.Toast({
			Text = { "A legendary egg at %s's ranch!", tostring(light.name) },
			Icon = "egg",
		})
	end
end

function Lights:Step(dt: number)
	self._time += dt
	for index = #self._list, 1, -1 do
		local light = self._list[index]
		local time = self._time - light.at
		if time < 0 then
			continue
		end
		if not light.folder then
			self:_begin(light)
		end
		local long = LONG[light.rarity]
		if time >= long then
			light.folder:Destroy()
			table.remove(self._list, index)
			continue
		end
		-- Shoots up, breathes, grows thin and is gone.
		local up = 1 - (1 - math.min(1, time / 0.6)) ^ 3
		local gone = math.clamp((time - long + 1.6) / 1.6, 0, 1)
		local tall = TALL[light.rarity] * up
		local wide = WIDE[light.rarity] * (1 - 0.85 * gone) * (1 + 0.08 * math.sin(time * 5))
		local at = CFrame.new(light.base + Vector3.new(0, tall / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		light.outer.Size = Vector3.new(tall, wide, wide)
		light.inner.Size = Vector3.new(tall, wide * 0.35, wide * 0.35)
		light.outer.CFrame, light.inner.CFrame = at, at
		light.outer.Transparency = 0.72 + 0.28 * gone
		light.inner.Transparency = 0.25 + 0.75 * gone
		if time >= light.next and gone == 0 then
			light.next = time + 1.1
			self._ctx.Stage.Fx:Burst("stars", light.base + Vector3.new(0, 6 + 5 * light.next, 0), {
				size = 3 + light.rarity,
				colour = Lines.Rarities[light.rarity].colour,
			})
		end
	end
end

function Lights:Destroy()
	self._stop:Disconnect()
	for _, light in self._list do
		if light.folder then
			light.folder:Destroy()
		end
	end
	table.clear(self._list)
end

return Lights
