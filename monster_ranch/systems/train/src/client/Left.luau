--[[
	Left: what stays in the land until the next sunrise. When he was stopped: his hat, as large as a hut, and on its brim his train, as large as a toy,
	that goes round and round. When nobody came: the folk sit in matchboxes and hold their house up to whoever has a light.

		Left.Names(left) -> { recipe }     Left.new(ctx, left)     left:Step(dt)     left:Destroy()
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Train
local Config = require(Shared.Config)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local FOLK = { toon = "nib", plush = "tuck", jelly = "drip" }
local HAT = 5.2 -- so many times as large as on his head
local BRIM = 1.62 -- of the hat
local TOY = 0.13

local Left = {}
Left.__index = Left

function Left.Names(left: any): { string }
	if left.rows then
		return { "train/matchbox" }
	end
	return {
		"toon/baron_hat",
		"train/engine",
		"train/funnel",
		"train/car_1",
		"train/car_2",
		"train/car_3",
		"train/rail",
	}
end

function Left.new(ctx: any, left: any): any
	local self = setmetatable({ ctx = ctx, of = left.till, time = 0, rows = {} }, Left) :: any
	self.folder = Instance.new("Folder")
	self.folder.Name = "TrainLeft"
	self.folder.Parent = workspace
	local Land, Folk = ctx:Get("Land"), ctx:Get("Folk")
	if not left.rows then
		self.at = CF(left.x, Land:Height(left.x, left.z), left.z) * TURN(0, left.r, 0)
		self.hat = Folk:Thing("toon/baron_hat", self.folder, { shadow = true })
		self.train = {}
		for n, name in { "train/engine", "train/car_1", "train/car_2", "train/car_3" } do
			self.train[n] = Folk:Thing(name, self.folder, { shadow = true })
		end
		self.funnel = Folk:Thing("train/funnel", self.folder)
		return self
	end
	for n, row in left.rows do
		if row.home then
			continue
		end
		local side = n % 2 * 2 - 1
		local x, z = row.x + 15 * math.cos(n * 2.1), row.z + 15 * math.sin(n * 2.1)
		local at = CF(x, Land:Height(x, z), z) * TURN(0, n * 1.7, 0)
		local thing = Land:Thing(row.key)
		self.rows[n] = {
			key = row.key,
			at = at,
			side = side,
			box = ctx.World.Kit:Put(
				"train/matchbox",
				at,
				{ parent = self.folder, scale = 1.7, shadow = true }
			),
			body = Folk:Body(self.folder, FOLK[left.land]),
			tiny = thing and Folk:Thing(thing.recipe, self.folder),
			hit = self:_hit("r_box_" .. n, at),
			scale = (thing and thing.scale or 1) * 0.09,
			thing = thing,
		}
	end
	return self
end

-- What a finger finds: slide it up, and its house is a house again.
function Left:_hit(key: string, at: CFrame): any
	local hit = Instance.new("Part")
	hit.Name, hit.Anchored, hit.CanCollide, hit.CanTouch = "TrainBody", true, false, false
	hit.Transparency, hit.CastShadow, hit.Size = 1, false, V(11, 12, 12)
	hit:SetAttribute("Body", key)
	hit:SetAttribute("Natural", 0)
	hit.CFrame = at * CF(0, 6, 0)
	hit.Parent = self.folder
	return hit
end

function Left:_box(n: number, row: any, dt: number)
	local state = self.ctx.Store:Get("global.Train.box")
	local now = state and state.rows[n]
	local Land = self.ctx:Get("Land")
	if row.thing and not (now and now.home) then
		Land:Lay(row.thing, CF(0, -300, 0)) -- it is in his hand, not in the garden
	end
	if now and now.home then
		if not row.done then
			row.done = self.time
			row.hit:Destroy()
			if row.thing then
				Land:Lay(row.thing, nil)
			end
			local at = row.at.Position + V(0, 8, 0)
			self.ctx.Stage.Sound:Play("cheer", { at = at, pitch = 1.3 })
			self.ctx.Stage.Fx:Burst("hearts", at, { size = 3 })
			if row.tiny then
				row.tiny:Destroy()
				row.tiny = nil
			end
		end
		local t = self.time - row.done
		row.body:Mood("cheer")
		if t > 5 then
			row.body:Destroy()
			self.ctx.World.Kit:Drop(row.box)
			self.rows[n] = nil
			return
		end
	end
	local me = self.ctx:Get("Mount"):Place()
	local near = me and (me.Position - row.at.Position).Magnitude < 70
	local hop = if near and not row.done then math.abs(math.sin(self.time * 5 + n)) * 0.7 else 0
	row.body:Place(row.at * CF(0, 1.6 + hop, -1.4))
	if not row.done then
		row.body:Mood(if near then "show" else "sulk")
		row.body:Look(near and me and me.Position + V(0, 4, 0) or nil)
	end
	row.body:Step(dt)
	if row.tiny then
		local hand = row.body:Hand(2)
		local place = if typeof(hand) == "CFrame" then hand.Position else hand
		row.tiny:At(CF(place + V(0, 0.4, 0)) * TURN(0, self.time * 0.8, 0), row.scale)
	end
end

function Left:Step(dt: number)
	self.time += dt
	if not self.hat then
		for n, row in self.rows do
			self:_box(n, row, dt)
		end
		return
	end
	-- It lies on its brim, breathes a little, and the smallest railway of the world goes round it.
	local see = self.ctx.Store:Get("global.Train.now")
	local fall = 1
	if see and see.phase == "popped" then
		fall = math.clamp((self.ctx:Now() - see.since - Config.POP.hold) / 2.6, 0, 1)
	end
	local up = 90 * 4 * fall * (1 - fall) * (if fall < 1 then 1 else 0)
	local puff = 1 + 0.015 * math.sin(self.time * 2)
	self.hat:At(
		self.at * CF(0, 0.6 + up, 0) * TURN((1 - fall) * 12, 0, (1 - fall) * 5),
		HAT * (0.2 + 0.8 * fall),
		V(1, puff, 1)
	)
	if fall >= 1 and not self.lies then
		self.lies = true
		if see then
			self.ctx.Stage.Sound:Play("thud", { at = self.at.Position, pitch = 0.8 })
			self.ctx.Stage.Fx:Burst("dust", self.at.Position, { size = 6, ground = self.at.Y })
		end
	end
	local show = fall >= 1 and not (see and see.phase == "popped" and self.ctx:Now() - see.since < 14)
	local r = BRIM * HAT
	for n, one in self.train do
		one:Show(show)
		if show then
			local a = self.time * 0.9 + (if n == 1 then 0 else (n * 29 + 5) - 29) * TOY / r
			a = self.time * 0.9 - ({ 0, 34, 63, 92 })[n] * TOY / r
			local at = self.at
				* TURN(0, a, 0)
				* CF(r, 1 + 0.12 * math.abs(math.sin(self.time * 9 + n)), 0)
				* TURN(0, math.pi, 0)
			one:At(at, TOY)
			if n == 1 then
				self.funnel:Show(true)
				self.funnel:At(at * CF(0, 16.4 * TOY, 6.5 * TOY), TOY)
			end
		elseif n == 1 then
			self.funnel:Show(false)
		end
	end
	if show and math.floor(self.time / 5) ~= self.tooted then
		self.tooted = math.floor(self.time / 5)
		self.ctx.Stage.Sound:Play("honk", { at = self.at.Position, pitch = 2.6, volume = 0.35 })
	end
end

function Left:Destroy()
	if self.hat then
		self.hat:Destroy()
		self.funnel:Destroy()
		for _, one in self.train do
			one:Destroy()
		end
	end
	for _, row in self.rows do
		if row.thing then
			self.ctx:Get("Land"):Lay(row.thing, nil)
		end
		row.body:Destroy()
		if row.tiny then
			row.tiny:Destroy()
		end
		self.ctx.World.Kit:Drop(row.box)
	end
	self.folder:Destroy()
end

return Left
