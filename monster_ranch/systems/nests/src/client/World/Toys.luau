--[[
	Toys: the two halves of a shell after somebody came out. They fly, bounce and roll until they lie still; a touch or a
	player who walks into one kicks it. Only what moves costs anything.

		local toys = Toys.new(ctx)                          (from systems/eggs; here each lies on the ground where it was opened)
		local toy = toys:Add({ recipe, half = "cup" | "top", scale, colour, floor }, cframe, velocity)     of the middle of the egg
		toy:Kick(velocity)   toy:At() -> Vector3   toy.Still   toy:Take() -> gives it up without letting it vanish
		toys:Step(dt)   toys:Destroy()
]]

local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Puppet = require(script.Parent.Puppet)

type Any = any

local Toys = {}
Toys.__index = Toys
local Toy = {}
Toy.__index = Toy

local MOST = 4
local STAYS = 75 -- seconds
local FALL = 60 -- studs a second, each second
-- Where the middle of each half is in the egg, how round it is, and how high it stands (egg of scale 1).
local HALVES = {
	cup = { middle = -0.95, round = 1.15, stand = 1.05 },
	top = { middle = 1.05, round = 1.1, stand = 1.0 },
}

function Toys.new(ctx: Any)
	return setmetatable({ _ctx = ctx, _list = {}, _rng = Rng.new() }, Toys) :: Any
end

function Toys:Add(what: Any, cframe: CFrame, velocity: Vector3): Any
	local ctx = self._ctx
	while #self._list >= MOST do
		self:_puff(self._list[1])
	end
	local half = HALVES[what.half]
	local scale = what.scale
	local folder = Instance.new("Folder")
	folder.Name = "Shell"
	folder.Parent = workspace
	local host = Instance.new("Part")
	host.Anchored, host.CanCollide, host.CanQuery, host.CanTouch, host.CastShadow =
		true, false, false, false, false
	host.Transparency = 1
	host.Size = Vector3.one * 2 * scale
	host.Parent = folder
	local toy: Any = setmetatable({
		_toys = self,
		_folder = folder,
		_puppet = Puppet.new(ctx, folder),
		_half = half,
		_r = half.round * scale,
		Scale = scale,
		_turn = cframe.Rotation,
		_at = (cframe * CFrame.new(0, half.middle * scale, 0)).Position,
		_speed = velocity,
		_life = 0,
		_floor = what.floor,
		_spin = Vector3.new(velocity.Z, 0, -velocity.X) / (half.round * scale) * 0.7,
		Still = false,
		Host = host,
	}, Toy)
	toy._puppet:Set("half", what.recipe, {
		scale = scale,
		colour = what.colour,
		offset = CFrame.new(0, -half.middle * scale, 0),
	})
	toy._stop = ctx.UI.Touch({
		At = host,
		Size = 2.6 * scale,
		Far = 90,
		Near = 7,
		Name = "Shell",
		Do = function()
			local from = workspace.CurrentCamera.CFrame.LookVector
			toy:Kick(Vector3.new(from.X, 0, from.Z).Unit * 15 + Vector3.new(0, 15, 0))
			ctx.Stage.Sound:Play("bounce", { at = host, pitch = 1.3 })
			ctx.Stage.Buzz("light")
		end,
	})
	toy:_draw()
	table.insert(self._list, toy)
	return toy
end

function Toy:At(): Vector3
	return self._at
end

function Toy:Kick(velocity: Vector3)
	self._speed = velocity
	local rng = self._toys._rng
	self._spin = Vector3.new(velocity.Z, (rng:Next() - 0.5) * 6, -velocity.X) / self._r * 0.7
	self.Still = false
end

function Toy:Place(cframe: CFrame)
	self._at, self._turn = cframe.Position, cframe.Rotation
	self:_draw()
end

function Toy:_draw()
	local at = CFrame.new(self._at) * self._turn
	self._puppet:Draw(at, 1, 1)
	self.Host.CFrame = at
end

function Toy:_step(dt: number)
	local ground = self._floor
	local speed = self._speed
	speed -= Vector3.new(0, FALL * dt, 0)
	local at = self._at + speed * dt
	local floor = ground + self._r
	local flat = Vector3.new(speed.X, 0, speed.Z)
	if at.Y <= floor then
		at = Vector3.new(at.X, floor, at.Z)
		if speed.Y < -7 then
			local loud = math.clamp(-speed.Y / 40, 0.15, 0.7)
			self._toys._ctx.Stage.Sound:Play("bounce", { at = self.Host, pitch = 1.25, volume = loud })
			speed = Vector3.new(speed.X * 0.8, -speed.Y * 0.42, speed.Z * 0.8)
		else
			flat *= math.exp(-1.5 * dt)
			speed = Vector3.new(flat.X, 0, flat.Z)
		end
		-- On the ground it rolls the way it goes.
		self._spin = self._spin:Lerp(Vector3.new(flat.Z, 0, -flat.X) / self._r, math.min(1, dt * 10))
	end
	self._at, self._speed = at, speed
	local spin = self._spin
	if spin.Magnitude > 0.01 then
		self._turn = CFrame.fromAxisAngle(spin.Unit, spin.Magnitude * dt) * self._turn
	end
	if at.Y <= floor + 0.01 and flat.Magnitude < 1.6 and speed.Y == 0 then
		-- It wants to stand on its round side or on its edge, whatever is nearer.
		local up = self._turn.UpVector
		local goal = Vector3.new(0, if up.Y >= 0 then 1 else -1, 0)
		local axis = up:Cross(goal)
		self._speed = flat * math.exp(-4 * dt)
		if axis.Magnitude > 0.03 then
			local angle = math.asin(math.min(1, axis.Magnitude))
			self._turn = CFrame.fromAxisAngle(axis.Unit, angle * math.min(1, dt * 7)) * self._turn
			self._spin = Vector3.zero
		else
			self.Still = true
		end
	end
	self:_draw()
end

function Toy:Destroy()
	if self._gone then
		return
	end
	self._gone = true
	self._stop()
	self._puppet:Destroy()
	self._folder:Destroy()
	local list = self._toys._list
	local index = table.find(list, self)
	if index then
		table.remove(list, index)
	end
end

-- Room for the next egg: whatever lies there hops away.
function Toys:Clear(at: Vector3, radius: number)
	for index, toy in self._list do
		local way = (toy._at - at) * Vector3.new(1, 0, 1)
		if way.Magnitude < radius then
			local out = if way.Magnitude > 0.5
				then way.Unit
				else Vector3.new(math.cos(index * 2.4), 0, math.sin(index * 2.4))
			toy.Held = false
			toy:Kick(out * 11 + Vector3.new(0, 20, 0))
		end
	end
end

function Toys:_puff(toy: Any)
	self._ctx.Stage.Fx:Burst("smoke", toy._at, { size = 0.5, count = 0.6 })
	toy:Destroy()
end

function Toys:Step(dt: number)
	if #self._list == 0 or dt <= 0 then
		return
	end
	local passed = dt
	dt = math.min(dt, 1 / 20)
	local character = self._ctx.Player.Character
	local root = character and character.PrimaryPart
	for index = #self._list, 1, -1 do
		local toy = self._list[index]
		if toy.Held then
			continue
		end
		toy._life += passed
		if toy._life > STAYS then
			self:_puff(toy)
			continue
		end
		if root and toy._life > 1 then
			local way = (toy._at - root.Position) * Vector3.new(1, 0, 1)
			if
				way.Magnitude < 1.6 + toy._r
				and way.Magnitude > 0.01
				and math.abs(toy._at.Y - root.Position.Y) < 6
			then
				toy:Kick(way.Unit * 13 + Vector3.new(0, 7, 0))
			end
		end
		if not toy.Still then
			toy:_step(dt)
		end
	end
end

function Toys:Destroy()
	for _, toy in table.clone(self._list) do
		toy:Destroy()
	end
end

return Toys
