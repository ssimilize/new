--[[
	Small: small life beside the big. Fish that jump on the beat, the frog king who wants to sit on heads, the bell everybody turns
	to, the footprints of giants that fill with water, and a belly one can bounce on.

		local small = Small.new(ctx, plot, { put, drop, friends, own, mama() })
		small:Splash()             all fish at once
		small:Leap()               the frog looks for a head: the player's, else a pet's, else the next leaf
		small:Bell()
		small:Print(place, studs)  a giant stood there
		small.wet = 0 to 1         rain: prints fill at once and stay
		small:Step(dt, me)
]]

local replicated = game:GetService("ReplicatedStorage")
local Ranch = require(replicated.Content.Ranch)

local Ground = require(script.Parent.Ground)

local Small = {}
Small.__index = Small

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local FISH = {
	{ tint = 0xFF8A4C, turn = 0.4, long = 9, high = 4.4 },
	{ tint = 0xFFD23F, turn = 2.3, long = 7, high = 3.2 },
	{ tint = 0xFF8AC8, turn = 4.1, long = 10, high = 5.6 },
}
local LEAVES = {
	Vector3.new(4.4, Ground.WATER, 2.2),
	Vector3.new(-4.6, Ground.WATER, 3.4),
	Vector3.new(0.6, Ground.WATER, -4.8),
}
local HOPS = 2 -- beats in the air
local PRINTS = 10
local HEAVY = 13 -- studs from which on the grass remembers a foot

function Small.new(ctx: any, plot: CFrame, tools: any)
	local self = setmetatable({
		ctx = ctx,
		plot = plot,
		tools = tools,
		fish = {},
		leaves = {},
		prints = {},
		feet = {},
		wet = 0,
		time = 0,
		look = 0,
		ring = 0,
		pool = CFrame.new(Ground.POND),
	}, Small)
	for index, row in FISH do
		self.fish[index] = {
			row = row,
			next = 4 + index * 3,
			thing = tools.put("toon/fish", CFrame.new(Ground.POND - Vector3.new(0, 6, 0)), {
				colour = rgb(row.tint),
				shadow = false,
			}),
		}
	end
	for index, at in LEAVES do
		self.leaves[index] =
			tools.put("toon/lily", self.pool * CFrame.new(at) * CFrame.Angles(0, index * 2, 0), {
				scale = 0.9 + 0.1 * index,
				shadow = false,
				live = { bob = 0.12, sway = 2, period = 5, phase = index * 0.3 },
			})
	end
	self.leaf = 1
	self.frog = tools.put("toon/frog_king", self:_sits(1), { scale = 0.85, shadow = false })
	local function touch(
		name: string,
		spot: Vector3,
		size: number,
		icon: string,
		order: number,
		act: () -> ()
	)
		return ctx.UI.Touch({
			Name = name,
			At = (plot * CFrame.new(spot)).Position,
			Size = size,
			Far = 90,
			Near = 12,
			Icon = icon,
			Order = order,
			Do = act,
		})
	end
	self.stops = {
		touch("Pond", Ground.POND + Vector3.new(0, 0.6, 0), 13, "drop", 0, function()
			self:Splash()
		end),
		touch("Bell", Ground.BELL + Vector3.new(1.4, 6, 0), 5, "note", 1, function()
			self:Bell()
		end),
		ctx.UI.Touch({
			Name = "Frog",
			At = function()
				return self.frog:GetPivot().Position + Vector3.new(0, 1.2, 0)
			end,
			Size = 4,
			Far = 90,
			Near = 12,
			Icon = "crown",
			Order = 6,
			Do = function()
				self:Leap()
			end,
		}),
	}
	return self
end

-- ─── The pond ────────────────────────────────────────────────────────────────────────

function Small:_beat(): number
	return self.ctx.Stage.Beat()
end

function Small:Splash()
	local Stage = self.ctx.Stage
	local at = (self.plot * self.pool).Position + Vector3.new(0, 0.6, 0)
	Stage.Sound:Play("splash", { at = at })
	Stage.Fx:Burst("splash", at, { size = 1.6 })
	Stage.Buzz("light")
	for index, fish in self.fish do
		if not fish.from then
			fish.next = self:_beat() + 0.25 * index
		end
	end
end

function Small:_swim(near: boolean)
	local beat = self:_beat()
	local Stage = self.ctx.Stage
	for index, fish in self.fish do
		if not fish.from then
			if beat >= fish.next then
				fish.from = fish.next
				fish.turn = (fish.turn or fish.row.turn) + 2.4
			else
				continue
			end
		end
		local u = (beat - fish.from) / HOPS
		local row = fish.row
		local a = fish.turn
		local way = Vector3.new(math.cos(a), 0, math.sin(a))
		local side = Vector3.new(-way.Z, 0, way.X) * (index - 2) * 1.6
		local x = (math.clamp(u, 0, 1) - 0.5) * row.long
		local at = way * x + side + Vector3.new(0, Ground.WATER - 0.8 + 4 * row.high * u * (1 - u), 0)
		if u >= 0 and not fish.out then
			fish.out = true
			if near then
				Stage.Fx:Burst("splash", (self.plot * self.pool * CFrame.new(at)).Position, { size = 0.5 })
			end
		end
		if u >= 1 then
			if near then
				Stage.Fx:Burst("splash", (self.plot * self.pool * CFrame.new(at)).Position, { size = 0.8 })
				Stage.Sound:Play(
					"splash",
					{ at = (self.plot * self.pool).Position, volume = 0.25, pitch = 1.4 }
				)
			end
			fish.from, fish.out = nil, false
			fish.next = math.ceil(beat / 4) * 4 + 4 * index + (index * 4) % 8 -- the first beat of some bar
			fish.thing:PivotTo(self.plot * self.pool * CFrame.new(0, -6, 0))
		else
			local climb = math.atan2(4 * row.high * (1 - 2 * u), row.long)
			fish.thing:PivotTo(
				self.plot
					* self.pool
					* CFrame.new(at)
					* CFrame.Angles(0, math.atan2(way.X, way.Z), 0)
					* CFrame.Angles(-climb, 0, 0.3 * math.sin(beat * 12))
			)
		end
	end
end

-- ─── The frog king ───────────────────────────────────────────────────────────────────

function Small:_sits(leaf: number): CFrame
	return self.pool * CFrame.new(LEAVES[leaf] + Vector3.new(0, 0.25, 0)) * CFrame.Angles(0, math.rad(70), 0)
end

-- Where he sits now or wants to sit, in the world.
function Small:_seat(): CFrame?
	local head = self.head
	if head == "player" then
		local character = self.ctx.Player.Character
		local top = character and character:FindFirstChild("Head") or character and character.PrimaryPart
		if not top or not self.me then
			return nil
		end
		local _, turn = top.CFrame:ToOrientation()
		return CFrame.new(top.Position + Vector3.new(0, top.Size.Y / 2, 0))
			* CFrame.Angles(0, turn + math.pi, 0)
	elseif head then
		if head.gone then
			return nil
		end
		local at = head:Anchor("head").WorldPosition
		return head.place.Rotation * CFrame.Angles(0, math.pi, 0) + at + Vector3.new(0, 0.1 * head.height, 0)
	end
	return self.plot * self:_sits(self.leaf)
end

function Small:Leap()
	if self.air then
		return
	end
	local ctx = self.ctx
	local from = self.frog:GetPivot()
	self.air = { from = from, u = 0 }
	if self.head then
		self.head = nil
		self.leaf = self.leaf % #LEAVES + 1
	else
		local me = self.me
		if me and (me - Ground.POND).Magnitude < 28 and self.last ~= "player" then
			self.head = "player"
		else
			for _, critter in ctx.Critters.Near(from.Position, 45) do
				if
					critter.height > 1.6
					and critter.height < 14
					and critter ~= self.last
					and not critter.portrait
				then
					self.head = critter
					break
				end
			end
			if not self.head then
				self.leaf = self.leaf % #LEAVES + 1
			end
		end
		self.last = self.head -- the next ride is on somebody else
	end
	self.stay = 9
	ctx.Stage.Sound:Play("honk", { at = from.Position, pitch = 1.7, volume = 0.6 })
	ctx.Stage.Buzz("light")
end

function Small:_frog(dt: number)
	local air = self.air
	if not air then
		if self.head then
			local seat = self:_seat()
			self.stay -= dt
			if not seat or self.stay <= 0 then
				self:Leap()
			else
				self.frog:PivotTo(seat)
			end
		end
		return
	end
	air.u = math.min(1, air.u + dt / 0.75)
	local to = self:_seat()
	if not to then
		self.head = nil
		to = self.plot * self:_sits(self.leaf)
	end
	local u = air.u
	local at = air.from.Position:Lerp(to.Position, u) + Vector3.new(0, 4 * 6 * u * (1 - u), 0)
	self.frog:PivotTo(to.Rotation * CFrame.Angles(-2 * math.pi * u, 0, 0) + at)
	if u >= 1 then
		self.air = nil
		local Stage = self.ctx.Stage
		self.frog:PivotTo(to)
		if self.head then
			Stage.Sound:Play("giggle", { at = at, pitch = 0.8 })
			Stage.Fx:Burst("stars", at, { size = 0.6 })
			if self.head ~= "player" then
				self.head:Squash(0.2)
			end
		else
			Stage.Sound:Play("splash", { at = at, volume = 0.4 })
			Stage.Fx:Burst("splash", at, { size = 0.6 })
		end
	end
end

-- ─── The bell ────────────────────────────────────────────────────────────────────────

function Small:Bell()
	local Stage = self.ctx.Stage
	local at = self.plot * CFrame.new(Ground.BELL + Vector3.new(1.4, 6, 0))
	self.tools.own:Ring()
	Stage.Sound:Play("bell", { at = at.Position })
	Stage.Fx:Burst("ring", at.Position, { size = 0.7, normal = at.LookVector })
	Stage.Buzz("light")
	if self.time < self.ring then
		return -- they are looking already
	end
	self.ring = self.time + 3
	local friends = self.tools.friends
	for index, line in friends:Near(at.Position, 160, 6, 14) do
		local guest = friends:Take(line, 2.8)
		if guest then
			guest.body:Face(at.Position)
			guest.body:LookAt(at.Position)
			task.delay(0.25 + 0.14 * index, function()
				if not guest.gone and not guest.body.gone then
					guest.body:Do("hop")
				end
			end)
			guest.over = function()
				if not guest.body.gone then
					guest.body:LookAt(nil)
				end
			end
		end
	end
end

-- ─── Footprints ──────────────────────────────────────────────────────────────────────

function Small:Print(place: CFrame, studs: number)
	local here = self.plot:ToObjectSpace(place)
	local scale = math.clamp(studs / 9, 1.2, 4)
	if #self.prints >= PRINTS then
		local old = table.remove(self.prints, 1)
		self.tools.drop(old.print)
		self.tools.drop(old.water)
	end
	local foot = CFrame.new(here.Position.X, 0.11, here.Position.Z) -- on all that grows flat
		* here.Rotation
		* CFrame.Angles(0, math.pi, 0)
	table.insert(self.prints, {
		at = foot,
		scale = scale,
		full = 0,
		age = 0,
		print = self.tools.put("toon/print", foot, { scale = scale, shadow = false }),
		water = self.tools.put(
			"toon/puddle",
			foot * CFrame.new(0, -0.6, 0),
			{ scale = scale, shadow = false }
		),
	})
end

function Small:_giants()
	for _, critter in self.ctx.Critters.List() do
		if critter.height >= HEAVY and not critter.portrait and not critter.gone then
			local here = self.plot:PointToObjectSpace(critter.place.Position)
			if math.abs(here.X) < 56 and math.abs(here.Z) < 56 and here.Y < 1.2 then
				local last = self.feet[critter]
				if not last then
					self.feet[critter] = here
				elseif (last - here).Magnitude > critter.height * 0.42 then
					self.feet[critter] = here
					local side = if (self.step or 0) % 2 == 0 then 1 else -1
					self.step = (self.step or 0) + 1
					self:Print(critter.place * CFrame.new(side * critter.height * 0.13, 0, 0), critter.height)
				end
			end
		end
	end
	for critter in self.feet do
		if critter.gone then
			self.feet[critter] = nil
		end
	end
end

function Small:_puddles(dt: number)
	for index = #self.prints, 1, -1 do
		local one = self.prints[index]
		one.age += dt * (if self.wet > 0.3 then 0.1 else 1)
		if one.age > 60 then
			-- The grass stands up again.
			table.remove(self.prints, index)
			self.tools.drop(one.print)
			self.tools.drop(one.water)
			continue
		end
		if one.full < 1 then
			one.full = math.min(1, one.full + dt / (if self.wet > 0.3 then 1.2 else 5))
			one.water:PivotTo(self.plot * one.at * CFrame.new(0, 0.05 - 0.4 * (1 - one.full), 0))
		end
		local me = self.me
		if me and one.full > 0.6 and me.Y < 6 then
			local far = Vector3.new(me.X - one.at.X, 0, me.Z - one.at.Z).Magnitude
			local inside = far < 1.7 * one.scale
			if inside and not one.inside then
				local Stage = self.ctx.Stage
				Stage.Sound:Play("splash", { at = (self.plot * one.at).Position, pitch = 1.3 })
				Stage.Fx:Burst("splash", (self.plot * one.at).Position, { size = 1 })
				one.full = 0.45 -- some of it is on the grass now
			end
			one.inside = inside
		end
	end
end

-- ─── The player ──────────────────────────────────────────────────────────────────────

function Small:_feet(me: Vector3)
	local Stage = self.ctx.Stage
	local character = self.ctx.Player.Character
	local root = character and character.PrimaryPart
	-- Through the water: it splashes.
	local wet = Vector3.new(me.X - Ground.POND.X, 0, me.Z - Ground.POND.Z).Magnitude < 7.6 and me.Y < 6
	if wet and self.waded and (me - self.waded).Magnitude > 3 or wet and not self.waded then
		self.waded = me
		Stage.Sound:Play("splash", { at = root.Position, volume = 0.5, pitch = 1.2 })
		Stage.Fx:Burst("splash", root.Position - Vector3.new(0, 2, 0), { size = 0.8 })
	elseif not wet then
		self.waded = nil
	end
	-- Into her blanket: there is a lot of mother under it, and she is soft.
	local mama = self.tools.mama()
	if mama and (mama.State == "sleep" or mama.State == "doze") and self.time > (self.soft or 0) then
		local far = Vector3.new(me.X - Ranch.HILL.X, 0, me.Z - Ranch.HILL.Z)
		if far.Magnitude < 10.5 and me.Y > 6 and me.Y < 19 then
			self.soft = self.time + 0.5
			local out = if far.Magnitude > 0.5 then far.Unit else Vector3.zAxis
			local push = self.plot:VectorToWorldSpace(out * 24)
			root.AssemblyLinearVelocity = Vector3.new(push.X, 78, push.Z)
			mama.body:Squash(0.2)
			mama.moved = mama.moved or 0
			Stage.Sound:Play("bounce", { at = root.Position, pitch = 0.6 })
			Stage.Sound:Play("giggle", { at = mama.bed.Position, pitch = 0.5 })
			Stage.Buzz("medium")
		end
	end
end

function Small:Step(dt: number, me: Vector3?)
	self.time += dt
	self.me = me
	self:_frog(dt)
	if not me then
		return
	end
	self:_swim((me - Ground.POND).Magnitude < 70)
	self:_puddles(dt)
	self:_feet(me)
	self.look -= dt
	if self.look <= 0 then
		self.look = 0.2
		self:_giants()
	end
end

function Small:Destroy()
	for _, stop in self.stops do
		stop()
	end
end

return Small
