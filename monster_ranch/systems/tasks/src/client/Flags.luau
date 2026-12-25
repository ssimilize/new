--[[
	Flags, client: the line with three flags beside a place with a clock or a score. What I have won there flies, the others are only a pale
	idea of themselves: a paw = done, a star = quick, a heart = without one bump. In the fourth place hangs the paw of whoever is
	quicker than me on this server, in her own colour. Below the paw hangs a ribbon for each great weather in which I have won here
	(profile.Caps.stripes, a bit for each row of content/Coats), always in the same place of the ten.

		local line = Flags.new(shelf, place, view) -> line | nil       nil: a kind without flags
		line:Step(dt)      line:Won(new)       new = the flags of this time as the server says them: they fly from me onto the line
		line:Destroy()
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ease = require(ReplicatedStorage.Packages.Ease)
local Coats = require(ReplicatedStorage.Content.Coats)
local Config = require(ReplicatedStorage.Systems.Tasks.Config)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local SIGNS = { "toon/task_flag_done", "toon/task_flag_well", "toon/task_flag_clean" }
local SLOT = { V(-5.1, 6.65, 0), V(-1.7, 6.35, 0), V(1.7, 6.35, 0), V(5.1, 6.65, 0) }
local PALE = 0.22 -- how much there is of a flag that is still to be won
local WAIT, APART, FLIES = 1.1, 0.3, 0.6 -- seconds: after the feast has begun, between two flags, from me to the line
local RIBBON, GAP = "toon/task_dyed", 0.38 -- studs from one ribbon to the next; they hang along the lower edge of the paw's flag
local LOOKS = 1 -- seconds between two looks at who is quickest

-- Where it stands: studs to the right and ahead in the frame of the place, and its turn; or what the view says.
local STANDS: { [string]: any } = {
	race = function(view)
		return view.frame * CF(10, 0, -4) * TURN(0, math.pi - 0.3, 0)
	end,
	herd = function(view)
		return view.pen and view.pen:GetPivot() * CF(16, 0, 0)
	end,
	dash = { 10, -6, -0.3 },
	sumo = { 34, 30, 0.9 },
	seek = { -13, -6, 0.5 },
	copy = { -22, 4, 0.8 },
	picture = { 16, -12, -0.4 },
	scales = { 0, -12, 0 },
	trail = { 11, -7, -0.4 },
	zip = { -30, 14, 0.4 },
	mould = { 0, -17, 0 },
	turnip = { -20, -14, 0.5 },
	parcel = { -15, 3, 0.4 },
	night = { -17, 2, 0.5 },
	organ = { 30, 6, -0.6 },
	machine = { -25, 14, 0.5 },
}

local function hem(n: number): CFrame
	local x = (n - (#Coats.List + 1) / 2) * GAP
	return CF(x, math.min(0.93 * math.abs(x) - 3.75, -2.4), if n % 2 == 0 then 0.16 else -0.16)
end

local Flags = {}
Flags.__index = Flags

-- 1 = as it was made (jelly is never quite solid), 0 = nothing of it.
function Flags:_veil(flag: any, share: number)
	local parts = flag:GetDescendants()
	table.insert(parts, flag)
	for _, part in parts do
		if part:IsA("BasePart") then
			self.made[part] = self.made[part] or part.Transparency
			part.Transparency = 1 - (1 - self.made[part]) * share
		end
	end
end

function Flags.new(shelf: any, place: any, view: any): any
	if not Config.KINDS[place.kind].well then
		return nil
	end
	local stand = STANDS[place.kind]
	local at: CFrame
	if type(stand) == "function" then
		at = stand(view)
	else
		at = CF(place.x, 0, place.z)
			* TURN(0, place.turn or 0, 0)
			* CF(stand[1], 0, stand[2])
			* TURN(0, stand[3], 0)
	end
	local spot = at.Position
	at = CF(spot.X, shelf.Ground(spot.X, spot.Z), spot.Z) * at.Rotation
	local self = setmetatable(
		{ shelf = shelf, place = place, at = at, time = 0, looked = -9, flags = {}, flies = {}, made = {} },
		Flags
	) :: any
	self.pen = view.pen -- of a herd: the next one has it elsewhere
	self.ribbons = {}
	self.line = shelf.Kit:Put("toon/task_flagline", at)
	for n, sign in SIGNS do
		self.flags[n] = shelf.Kit:Put(sign, at * CF(SLOT[n]))
	end
	self:_look()
	self:_dye(false)
	return self
end

-- fresh: what is new now has been won just now, and comes flying after the flags.
function Flags:_dye(fresh: boolean)
	local bits = self.shelf.ctx.Store:Get("profile.Caps.stripes." .. self.place.id) or 0
	if bits == self.bits then
		return
	end
	self.bits = bits
	local order = 0
	for _ in self.flies do
		order += 1
	end
	for n, coat in Coats.List do
		if bit32.btest(bits, 2 ^ (n - 1)) and not self.ribbons[n] then
			local ribbon =
				self.shelf.Kit:Put(RIBBON, self.at * CF(SLOT[1]) * hem(n), { colour = coat.colour })
			self.ribbons[n] = { body = ribbon }
			if fresh then
				self:_veil(ribbon, 0)
				self.ribbons[n].fly = { at = self.time + WAIT + order * APART, order = order }
				order += 1
			end
		end
	end
end

function Flags:_look()
	local Store, task = self.shelf.ctx.Store, self.place.id
	local mine = Store:Get("profile.Tasks.flags." .. task)
	local won = if mine then mine.won else 0
	if won ~= self.won then
		self.won = won
		for n, flag in self.flags do
			if not self.flies[n] then
				self:_veil(flag, if bit32.btest(won, 2 ^ (n - 1)) then 1 else PALE)
			end
		end
	end
	local quick = Store:Get("global.Tasks.quick." .. task)
	local other = quick
		and quick.user ~= self.shelf.Me
		and (not mine or not mine.s or quick.s < mine.s)
		and quick.user
	if other ~= self.other then
		self.other = other
		if self.theirs then
			self.shelf.Kit:Drop(self.theirs)
			self.theirs = nil
		end
		if other then
			local colour = Color3.fromHSV((other * 0.381966) % 1, 0.45, 1)
			self.theirs = self.shelf.Kit:Put(SIGNS[1], self.at * CF(SLOT[4]), { colour = colour })
		end
	end
end

function Flags:Won(new: number)
	local order = 0
	for n in SIGNS do
		if bit32.btest(new, 2 ^ (n - 1)) then
			self.flies[n] = { at = self.time + WAIT + order * APART, order = order }
			order += 1
			self:_veil(self.flags[n], PALE) -- the save may have come before the good news
		end
	end
end

-- One that flies from me to its place: where it is now (nil: it hangs), and how much it still swings.
function Flags:_fly(fly: any, body: any, slot: CFrame): (CFrame?, number)
	local stage, t = self.shelf.Stage, (self.time - fly.at) / FLIES
	if t < 0 then
		return nil, 0
	elseif t < 1 then
		if not fly.from then
			fly.from = self.shelf.Mount:Place().Position + V(0, 4, 0)
			self:_veil(body, 1)
			stage.Sound:Play("whoosh", { at = fly.from, pitch = 1.3 + fly.order * 0.15 })
		end
		local u = Ease.inOutSine(t)
		local spot = fly.from:Lerp(slot.Position, u) + V(0, math.sin(u * math.pi) * 9, 0)
		return CF(spot) * slot.Rotation * TURN(0, (1 - u) * 12, 0), 0
	elseif not fly.there then
		fly.there = true
		self:_veil(body, 1) -- also when one frame was longer than the whole flight
		stage.Sound:Play("pick", { at = slot.Position, pitch = 1 + fly.order * 0.2 })
		stage.Fx:Burst("sparkle", slot.Position - V(0, 2, 0), { size = 1 })
	end
	local late = (t - 1) * FLIES
	fly.over = late > 3
	return nil, math.sin(late * 13) * 0.9 * math.exp(-late * 2.6)
end

function Flags:Step(dt: number)
	self.time += dt
	local time = self.time
	if time - self.looked > LOOKS then
		self.looked = time
		self:_look()
		self:_dye(true)
	end
	local paw = self.at * CF(SLOT[1])
	for n, flag in self.flags do
		local slot = self.at * CF(SLOT[n])
		local sway = math.sin(time * 2.1 + n * 1.3) * 0.12
		local fly = self.flies[n]
		if fly then
			local there, swing = self:_fly(fly, flag, slot)
			if there then
				flag:PivotTo(there)
				continue
			end
			sway += swing
			if fly.over then
				self.flies[n] = nil
			end
		end
		flag:PivotTo(slot * TURN(sway, 0, 0))
		if n == 1 then
			paw = slot * TURN(sway, 0, 0)
		end
	end
	for n, one in self.ribbons do
		local slot, swing = paw * hem(n), 0
		if one.fly then
			local there
			there, swing = self:_fly(one.fly, one.body, slot)
			if there then
				one.body:PivotTo(there)
				continue
			elseif one.fly.over then
				one.fly = nil
			end
		end
		one.body:PivotTo(slot * TURN(math.sin(time * 2.7 + n * 0.9) * 0.16 + swing, 0, 0))
	end
	if self.theirs then
		self.theirs:PivotTo(self.at * CF(SLOT[4]) * TURN(math.sin(time * 2.1 + 5) * 0.12, 0, 0))
	end
end

function Flags:Destroy()
	for _, flag in self.flags do
		self:_veil(flag, 1) -- it goes back to the kit as it came
		self.shelf.Kit:Drop(flag)
	end
	for _, one in self.ribbons do
		self:_veil(one.body, 1)
		self.shelf.Kit:Drop(one.body)
	end
	if self.theirs then
		self.shelf.Kit:Drop(self.theirs)
	end
	self.shelf.Kit:Drop(self.line)
	self.flags, self.ribbons, self.theirs = {}, {}, nil
end

return Flags
