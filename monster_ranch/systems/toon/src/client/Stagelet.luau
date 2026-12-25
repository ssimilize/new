--[[
	Stagelet: the inside of the film on the bed sheet: a small stage in a ViewportFrame, 40 high, seen from far away so that it is flat as paper.
	The players are real monsters with their own coats, the props are the things of the land (shared/Film says who stands where).

	  Stagelet.new(ctx, view, shape) -> stage      shape = width / height of the picture
	  stage:Cast(scene | { scenes })               who plays; the old ones go
	  stage:Show(picture, h)                       where everybody is now (Film.pose); h = how tall
	  stage:Clear()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Film = require(ReplicatedStorage.Systems.Toon.Film)
local Sizes = require(ReplicatedStorage.Systems.Land.Sizes)

local HIGH = 40
local LENS = 12
local AWAY = HIGH / 2 / math.tan(math.rad(LENS / 2))
local QUARTER = math.rad(24) -- so far they turn to whoever looks
local V3 = Vector3.new

local Stagelet = {}
Stagelet.__index = Stagelet

function Stagelet.new(ctx: any, view: any, shape: number): any
	local camera = Instance.new("Camera")
	camera.FieldOfView = LENS
	camera.CFrame = CFrame.lookAt(V3(0, HIGH / 2 + 2, AWAY), V3(0, HIGH / 2, 0))
	camera.Parent = view
	view.CurrentCamera = camera
	local room = Instance.new("WorldModel")
	room.Parent = view
	return setmetatable({
		ctx = ctx,
		wide = HIGH * shape,
		camera = camera,
		room = room,
		pets = {},
		props = {},
	}, Stagelet)
end

function Stagelet:Clear()
	for _, pet in self.pets do
		pet:Destroy()
	end
	for _, prop in self.props do
		self.ctx.World.Kit:Drop(prop.thing)
	end
	self.pets, self.props = {}, {}
end

function Stagelet:_pet(who: any)
	local pet = self.ctx.Critters.New({
		line = who.line,
		form = who.size + 1,
		size = HIGH * Film.TALL[who.size + 1],
		stuff = who.stuff,
		coat = who.coat or nil,
		own = false,
		still = true,
		quiet = true,
		portrait = true,
		parent = self.room,
	})
	pet.home = self.room
	pet.portrait = { camera = self.camera, Measure = function() end } -- her stars look at whoever looks at the picture
	pet:Place(CFrame.new(-self.wide, 0, 0))
	table.insert(self.pets, pet)
end

function Stagelet:Cast(scenes: { any })
	self:Clear()
	for _, scene in scenes do
		self:_pet(scene)
		if scene.other then
			self:_pet({ line = scene.other, size = scene.size })
		end
	end
	local one = scenes[1]
	local prop = one and (Film.PROPS[one.what] or one.prop and { one.prop, 0.36 })
	if prop then
		local tall = (Sizes[prop[1]] or {})[2] or prop[3] or 10
		local scale = prop[2] * HIGH / tall
		self.props[1] = {
			at = CFrame.Angles(0, prop[4] or 0, 0),
			thing = self.ctx.World.Kit:Put(
				prop[1],
				CFrame.new(-self.wide * 2, 0, 0),
				{ parent = self.room, scale = scale, shadow = false }
			),
		}
		local top = prop[5] -- a second piece that sits on it: { recipe, up, pitch }
		if top then
			self.props[2] = {
				at = CFrame.Angles(0, prop[4] or 0, 0)
					* CFrame.new(0, top[2] * scale, 0)
					* CFrame.Angles(top[3], 0, 0),
				thing = self.ctx.World.Kit:Put(
					top[1],
					CFrame.new(-self.wide * 2, 0, 0),
					{ parent = self.room, scale = scale, shadow = false }
				),
			}
		end
	end
end

function Stagelet:Show(picture: any, tall: number)
	local wide = self.wide
	for i, pet in self.pets do
		local now = picture.pets[i]
		if now then
			local h = now[3] * HIGH
			-- Upright she looks along -z: a quarter turn, and a little less, so that one sees her face.
			local turn = if tall < 0
				then math.pi
				elseif now[5] then math.pi / 2 + QUARTER
				else -math.pi / 2 - QUARTER
			pet:Place(
				CFrame.new((now[1] - 0.5) * wide, (1 - now[2]) * HIGH + h / 2, 0)
					* CFrame.Angles(0, 0, -math.rad(now[4]))
					* CFrame.new(0, -h / 2, 0)
					* CFrame.Angles(0, turn, 0)
			)
		else
			pet:Place(CFrame.new(-wide, 0, 0))
		end
	end
	local at = picture.prop
	if at then
		local base = CFrame.new((at[1] - 0.5) * wide, (1 - at[2]) * HIGH, -9)
			* CFrame.Angles(0, 0, -math.rad(at[4]))
		for _, prop in self.props do
			prop.thing:PivotTo(if at[3] > 0 then base * prop.at else CFrame.new(-wide * 2, 0, 0))
		end
	end
end

return Stagelet
