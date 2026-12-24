--!strict
--[[
	Shade: the soft dark spot on the ground under a hero. Her meshes throw no shadow of the engine (it would lie grey on her
	own face, packages/Wear), so this one is painted: small and dark when she stands, wide and pale the higher she is.

		local shade = Shade.new(parent, skip)       skip: what the ray to the ground passes through
		shade:Step(dt, feet, often, floor?, k?)     k: her size, 1 = normal
		                                                   feet: a CFrame between the soles; often = false looks for the ground
		                                            eight times a second only; floor: its height, where it is known
		shade:Hide()                                until the next step
		shade:Destroy()
]]

local Workspace = game:GetService("Workspace")

local Picture = require(script.Parent.Parent.Stage.Picture)

local Shade = {}
Shade.__index = Shade

local V3 = Vector3.new
local WIDE, REACH = 3.1, 16
local AWAY = CFrame.new(0, -500, 0)
local SIDE = 64

local content: any = nil
local asked = false

-- One picture for all heroes: dark in the middle, melting at the edge.
local function paint(): any
	if asked then
		return content
	end
	asked = true
	local pixels = buffer.create(SIDE * SIDE * 4)
	for y = 0, SIDE - 1 do
		for x = 0, SIDE - 1 do
			local u, v = (x + 0.5) / SIDE * 2 - 1, (y + 0.5) / SIDE * 2 - 1
			local t = math.clamp((1 - math.sqrt(u * u + v * v)) / 0.72, 0, 1)
			local at = (y * SIDE + x) * 4
			buffer.writeu8(pixels, at, 38)
			buffer.writeu8(pixels, at + 1, 34)
			buffer.writeu8(pixels, at + 2, 92)
			buffer.writeu8(pixels, at + 3, 150 * t * t * (3 - 2 * t))
		end
	end
	content = Picture.from(pixels, SIDE)
	return content
end

function Shade.new(parent: Instance, skip: { Instance }): any
	local part = Instance.new("Part")
	part.Name = "Shade"
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
	part.CastShadow, part.Transparency = false, 1
	part.Size, part.CFrame = V3(WIDE, 0.05, WIDE), AWAY
	local decal = Instance.new("Decal")
	decal.Face, decal.Transparency = Enum.NormalId.Top, 1
	decal.Parent = part
	part.Parent = parent
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = skip
	params.RespectCanCollide = true
	local self = setmetatable({
		_part = part,
		_decal = decal,
		_params = params,
		_wait = 0,
		_ground = nil :: any,
		_ready = false,
	}, Shade)
	task.spawn(function()
		local made = paint()
		while asked and not made and not content and part.Parent do
			task.wait(0.2)
			made = content
			if self._tries == 10 then
				return
			end
			self._tries = (self._tries or 0) + 1
		end
		if made then
			(decal :: any).TextureContent = made
			self._ready = true
		end
	end)
	return self
end

function Shade:Hide()
	self._part.CFrame = AWAY
end

function Shade:Step(dt: number, feet: CFrame, often: boolean, floor: number?, k: number?)
	if not self._ready then
		return
	end
	self._wait -= dt
	if floor then
		self._ground = { floor, Vector3.yAxis }
	elseif often or self._wait <= 0 then
		self._wait = 0.125
		local hit = Workspace:Raycast(feet.Position + V3(0, 0.8, 0), V3(0, -REACH, 0), self._params)
		self._ground = if hit then { hit.Position.Y, hit.Normal } else nil
	end
	local ground = self._ground
	if not ground then
		self._part.CFrame = AWAY
		return
	end
	local high = math.clamp((feet.Position.Y - ground[1]) / (REACH - 1), 0, 1)
	local at = V3(feet.Position.X, ground[1] + 0.03, feet.Position.Z)
	local up: Vector3 = ground[2]
	local ahead = feet.LookVector - up * feet.LookVector:Dot(up)
	if ahead.Magnitude < 0.05 then
		ahead = feet.UpVector - up * feet.UpVector:Dot(up)
	end
	self._part.CFrame = CFrame.lookAt(at, at + ahead, up)
	local wide = WIDE * (1 + 0.7 * high) * (k or 1)
	self._part.Size = V3(wide, 0.05, wide * 0.92)
	self._decal.Transparency = high
end

function Shade:Destroy()
	self._part:Destroy()
end

return Shade
