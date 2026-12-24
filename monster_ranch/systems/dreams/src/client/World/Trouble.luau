--[[
	Trouble: one sees it coming. What the second sleeper's power does wrong shows itself before it happens, and says so when it has.
	The numbers are in shared/Moves (what carries me) and on the server (what changes sizes, event Act); this only draws and sounds.

	  Trouble.new(ctx, made, floor) -> trouble
	  trouble:Step(dt, seconds, me, out)      me = { x, y, z, size, tall, at = Vector3 of my feet in the world, line, form }, out = body.Out
	  trouble:Lent(power | nil, now, me)      a sleeper's power that is borrowed just now, { id, till }: seen for as long as it lasts
	  trouble:Act(act, at)                    at = Vector3 | nil: whom it met
	  trouble:Destroy()
]]

local Shared = game:GetService("ReplicatedStorage").Systems.Dreams
local Config = require(Shared.Config)
local Judge = require(Shared.Judge)
local Make = require(Shared.Make)
local Moves = require(Shared.Moves)

local Trouble = {}
Trouble.__index = Trouble

local V3 = Vector3.new
local LAG = 3 -- seconds the double comes behind
local INK = Color3.fromRGB(58, 40, 84)

-- A soft ball: a cloud, a shadow, a button hole. Few of them, made once.
local function ball(self: any, colour: Color3, size: Vector3, clear: number, material: Enum.Material?): any
	local part: any = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow =
		true, false, false, false, false
	part.Material = material or Enum.Material.SmoothPlastic
	part.Color, part.Transparency = colour, clear
	part.Size = size
	part.Parent = self._folder
	return part
end

-- What each one shows: warn 0..1 before the act, and once at the act itself.
type Show = { warn: ((any, number, any, number) -> ())?, act: ((any, any) -> ())? }
local SHOW: { [string]: Show } = {
	-- A small dark cloud hurries to stand above whoever is tall, and sulks.
	bolt = {
		warn = function(self, share, me, seconds)
			local puffs = self._parts
			if #puffs == 0 then
				for index = 1, 3 do
					puffs[index] = ball(self, INK, Vector3.one * (7 - index), 0.1)
				end
			end
			local shake = if share > 0.6 then math.sin(seconds * 60) * 0.5 else 0
			for index, puff in puffs do
				puff.Position = me.at
					+ V3((index - 2) * 4 + shake, me.tall + 16 - share * 6 + index % 2 * 1.6, 0)
				puff.Size = Vector3.one * (7 - index) * (1 + share * 0.5)
			end
		end,
	},
	updraft = {
		warn = function(self, share, me)
			-- The floor holds its breath: dust runs together under her.
			if share > self._told then
				self._told = share + 0.3
				self._ctx.Stage.Fx:Burst("dust", me.at, { size = 1 + me.size })
			end
		end,
		act = function(self, me)
			self._ctx.Stage.Sound:Play("burp", {})
			self._ctx.Stage.Fx:Wave(me.at, {})
		end,
	},
	bubble = {
		act = function(self, me)
			self._ctx.Stage.Fx:Burst("bubbles", me.at, { size = 2 + me.size })
			self._ctx.Stage.Sound:Play("bubble", {})
		end,
	},
	-- A button hole in the middle of the room. It is only hungry.
	blackhole = {
		warn = function(self, share, me)
			local hole = self._parts[1]
			if not hole then
				hole = ball(self, INK, V3(2, 2, 2), 0)
				self._parts[1] = hole
			end
			local x, z = Make.point(self._made.rooms[me.room], 0, Config.ROOM.long / 2)
			local wide = 4 + share * 14
			hole.Size = V3(wide, wide, wide)
			hole.Position = me.off + V3(x, Config.HIGH + 34, z)
		end,
		act = function(self)
			self._ctx.Stage.Sound:Play("trick.blackhole", {})
		end,
	},
	-- The ceiling comes to count: a shadow grows under everybody, then a thud.
	slam = {
		warn = function(self, share, me)
			local shadow = self._parts[1]
			if not shadow then
				shadow = ball(self, INK, V3(1, 1, 1), 0.55)
				self._parts[1] = shadow
			end
			local wide = me.tall * (0.4 + share)
			shadow.Size = V3(wide, wide, wide)
			shadow.Position = me.at + V3(0, 0.3 - wide / 2, 0)
		end,
		act = function(self)
			self._ctx.Stage.Sound:Play("thud", {})
			self._ctx.Stage.Camera:Shake(0.25)
		end,
	},
	lasso = {
		act = function(self)
			self._ctx.Stage.Sound:Play("trick.lasso", {})
		end,
	},
	copy = {}, -- see _double
	bloom = {
		act = function(self, me)
			self._ctx.Stage.Fx:Burst("petals", me.at, { size = 2 + me.size })
		end,
	},
	echo = {},
	comet = {},
	cloud = {},
	float = {},
}

function Trouble.new(ctx: any, made: any, floor: any): any
	local folder = Instance.new("Folder")
	folder.Name = "DreamTrouble"
	folder.Parent = workspace
	return setmetatable({
		_ctx = ctx,
		_made = made,
		_floor = floor,
		_folder = folder,
		_parts = {},
		_told = 0,
		_turns = {},
		_hot = 0,
		_trail = {},
		_petYaw = 0,
		_hold = {},
		_puffed = 0,
	}, Trouble)
end

function Trouble:_hide()
	for _, part in self._parts do
		part.Position = V3(0, -400, 0)
	end
end

-- The one who was me: where I was three seconds ago somebody who looks like me does it all again.
function Trouble:_double(dt: number, seconds: number, me: any)
	local trail = self._trail
	table.insert(trail, { t = seconds, at = me.at, size = me.size, tall = me.tall })
	while trail[2] and trail[2].t <= seconds - LAG do
		table.remove(trail, 1)
	end
	if seconds < LAG + 0.5 or not me.line then
		return
	end
	local then_ = trail[1]
	local pet = self._pet
	if not pet then
		pet = self._ctx.Critters.New({
			line = me.line,
			form = me.form,
			stuff = "moon",
			size = then_.tall,
			own = false,
			still = true,
			quiet = true,
		})
		self._pet, self._petSize = pet, then_.size
		self._petAt = then_.at
		self._ctx.Stage.Fx:Burst("poof", then_.at, { size = 1 + then_.size })
	end
	if self._petSize ~= then_.size then
		self._petSize = then_.size
		pet:Resize(then_.tall, 0.3)
	end
	local go = then_.at - self._petAt
	local flat = V3(go.X, 0, go.Z)
	if flat.Magnitude > 0.05 then
		self._petYaw = math.atan2(-flat.X, -flat.Z)
	end
	self._petAt = then_.at
	pet:Drive(flat.Magnitude / math.max(dt, 1e-3), 0)
	pet:Place(CFrame.new(then_.at) * CFrame.Angles(0, self._petYaw, 0))
end

function Trouble:Step(dt: number, seconds: number, me: any, out: any)
	local covered = self._made.rooms[me.room].shelter ~= nil
	-- Two troubles at once (from the tenth floor on) share the parts of the first.
	for index, id in self._made.troubles do
		local show = SHOW[id]
		local every = Moves.every(id)
		local turn = math.floor(seconds / math.max(every, 1))
		if every >= 3 and turn > (self._turns[id] or 0) then
			self._turns[id] = turn
			self._told = 0
			self:_hide()
			if show.act and not covered then
				show.act(self, me)
			end
		elseif index == 1 and show.warn then
			local share = Moves.warns(id, seconds)
			if share > 0 and not covered then
				show.warn(self, share, me, seconds)
			elseif share == 0 then
				self:_hide()
			end
		end
		if id == "copy" then
			self:_double(dt, seconds, me)
		end
		if id == "comet" then
			-- Too long in one place: it smokes, then it is hot enough to say so.
			self._hot += dt
			if self._hot > 0.35 and me.still > 0.4 and not covered then
				self._hot = 0
				self._ctx.Stage.Fx:Burst("smoke", me.at, { size = 1 + me.size })
			end
			if out.up > 0 then
				self._ctx.Stage.Sound:Play("sizzle", {})
			end
		end
	end
end

-- ─── Borrowed ───────────────────────────────────────────────────────────────────────

local WHITE, ROPE = Color3.fromRGB(250, 248, 255), Color3.fromRGB(240, 170, 70)

-- once = when it begins, during(self, me, share, parts) = every frame, share 0..1 of its time
type Lend = { burst: string?, during: ((any, any, number, { any }) -> ())? }
local LEND: { [string]: Lend } = {
	bolt = { burst = "sparks" },
	comet = { burst = "smoke" },
	updraft = {
		burst = "dust",
		during = function(self, me, share)
			if share > self._puffed then
				self._puffed = share + 0.2
				self._ctx.Stage.Fx:Wave(me.at, {})
			end
		end,
	},
	bubble = { burst = "bubbles" },
	float = { burst = "feathers" },
	bloom = { burst = "petals" },
	echo = {
		burst = "ring",
		during = function(self, me, share)
			if share > self._puffed then
				self._puffed = share + 0.25
				self._ctx.Stage.Fx:Burst("ring", me.at, { size = 2 + me.size })
			end
		end,
	},
	slam = {
		burst = "land",
		during = function(self, me, share, parts)
			-- The hand of the ceiling rests on the plate as long as it lasts.
			parts[1] = parts[1] or ball(self, INK, V3(40, 40, 40), 0.25)
			local plate = Judge.AT.plate
			local x, z = Make.point(self._made.rooms[me.room], plate.right, plate.ahead)
			local lifts = math.max(0, 1 - share * 8, share * 8 - 7) * 60
			parts[1].Position = me.off + V3(x, Config.HIGH + 20 + lifts, z)
		end,
	},
	blackhole = {
		during = function(self, me, share, parts)
			parts[1] = parts[1] or ball(self, INK, V3(1, 1, 1), 0)
			local x, z = Make.point(self._made.rooms[me.room], 0, Config.ROOM.long / 2)
			local wide = math.min(1, share * 6, (1 - share) * 6) * 26 + 0.1
			parts[1].Size = V3(wide, wide, wide)
			parts[1].Position = me.off + V3(x, Config.HIGH + 30, z)
		end,
	},
	lasso = {
		during = function(self, me, _, parts)
			-- A rope from her middle to the next hem.
			local x, z = Make.point(self._made.rooms[me.room], 0, Config.ROOM.long + 8)
			local from = me.at + V3(0, me.tall * 0.5, 0)
			local to = me.off + V3(x, Config.HIGH + 3, z)
			local rope = parts[1]
			if not rope then
				rope = ball(self, ROPE, V3(1, 1, 1), 0)
				rope.Shape = Enum.PartType.Block
				parts[1] = rope
			end
			local long = (to - from).Magnitude
			rope.Size = V3(0.5, 0.5, math.max(long, 0.1))
			if long > 1 then
				rope.CFrame = CFrame.lookAt(from:Lerp(to, 0.5), to)
			end
		end,
	},
	copy = {
		burst = "poof",
		during = function(self, me)
			local room = self._made.rooms[me.room]
			local right, ahead = 30, 60
			if room.weight then
				right, ahead = Judge.AT.plate.right, Judge.AT.plate.ahead
			end
			local x, z = Make.point(room, right, ahead)
			if not self._stand and me.line then
				self._stand = self._ctx.Critters.New({
					line = me.line,
					form = me.form,
					stuff = "moon",
					size = me.tall,
					own = false,
					still = true,
					quiet = true,
				})
				self._stand:Place(CFrame.new(me.off + V3(x, Config.HIGH, z)))
				self._stand:Do("wave")
			end
		end,
	},
	cloud = {
		during = function(self, me, share, parts)
			-- Quiet clouds lie down over whoever sleeps here.
			for index = 1, 6 do
				parts[index] = parts[index] or ball(self, WHITE, V3(30, 13, 30), 0.35)
				local x, z = Make.point(
					self._made.rooms[me.room],
					(index % 3 - 1) * 46,
					50 + index // 4 * 60 + math.sin(share * 5 + index) * 3
				)
				parts[index].Position = me.off + V3(x, Config.HIGH + 7 + (1 - math.min(1, share * 5)) * 40, z)
			end
		end,
	},
}

function Trouble:Lent(power: any, now: number, me: any)
	if self._lent and (not power or power.till ~= self._lent.till) then
		for _, part in self._hold do
			part:Destroy()
		end
		table.clear(self._hold)
		if self._stand then
			self._ctx.Stage.Fx:Burst("poof", me.at, { size = 2 })
			self._stand:Destroy()
			self._stand = nil
		end
		self._lent = nil
	end
	if not power then
		return
	end
	local show = LEND[power.id]
	if not self._lent then
		self._lent, self._puffed = power, 0
		if show.burst then
			self._ctx.Stage.Fx:Burst(show.burst, me.at, { size = 3 + me.size * 2 })
		end
		self._ctx.Stage.Sound:Play("trick." .. power.id, {})
	end
	if show.during then
		show.during(self, me, math.clamp(1 - (power.till - now) / Config.CALL, 0, 1), self._hold)
	end
end

function Trouble:Act(act: any, at: Vector3?)
	if not at then
		return
	end
	local Stage = self._ctx.Stage
	local size = 2 + (act.size or 1) * 2
	if act.what == "struck" then
		Stage.Fx:Burst("sparks", at, { size = size })
		Stage.Sound:Play("thunder", { volume = 0.6 })
	elseif act.what == "pressed" then
		Stage.Fx:Burst("land", at, { size = size })
	elseif act.what == "bloomed" then
		Stage.Fx:Burst("petals", at, { size = size })
		Stage.Sound:Play("trick.bloom", {})
	elseif act.what == "echoed" then
		Stage.Fx:Burst("ring", at, { size = size })
		Stage.Sound:Play("trick.echo", {})
	end
end

function Trouble:Destroy()
	self._folder:Destroy()
	for _, pet in { self._pet or false, self._stand or false } do
		if pet then
			pet:Destroy()
		end
	end
end

return Trouble
