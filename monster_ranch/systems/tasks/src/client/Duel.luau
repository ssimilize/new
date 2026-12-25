--[[
	Duel, client: two players on the pancake (shared/Duel). The server says who has pushed whom; each phone throws its own player, and
	everybody sees the smack. For every round won a berry goes round over her head.

		local duel = Duel.new(shelf, place, top)      top = the middle of the pancake, where one stands
		duel:Show(now.duel)   duel:Step(dt)   duel:Wide() -> studs   duel:Referee(thing) -> how high he hops now   duel:Destroy()
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Plan = require(ReplicatedStorage.Systems.Tasks.Duel)

local V, CF = Vector3.new, CFrame.new
local BERRY = 0.22 -- so small one is over a head

local Duel = {}
Duel.__index = Duel

function Duel.new(shelf: any, place: any, top: CFrame): any
	return setmetatable({
		shelf = shelf,
		place = place,
		top = top,
		time = 0,
		berries = {}, -- [u<id>] = { model }
		beat = 0,
		clap = -9,
	}, Duel)
end

function Duel:_thrown(hit: any)
	local shelf = self.shelf
	local stage, Me, at = shelf.Stage, shelf.Me, (self.top * CF(hit.x, 0, hit.z)).Position
	local mine = hit.by == Me or hit.to == Me
	if mine then
		local up, along = Plan.throws(hit.what, hit.by == Me)
		if up and along then
			shelf.Mount:Fling(up, hit.dx * along, hit.dz * along)
		end
		stage.Buzz(if hit.to == Me and hit.what == "flies" then "heavy" else "medium")
	end
	if hit.what == "under" then
		stage.Sound:Play("whoosh", { at = at, pitch = 0.8 })
		stage.Fx:Burst("splash", at, { size = 1.6 })
		stage.Fx:Burst("stars", at + V(0, 2, 0), { size = 0.7 })
	elseif hit.what == "wall" then
		stage.Sound:Play("thud", { at = at, pitch = 0.7 })
		stage.Fx:Burst("impact", at, { size = 1.4 })
	else
		local flies = hit.what == "flies"
		stage.Sound:Play("bounce", { at = at, pitch = if flies then 0.8 else 1.1 })
		stage.Fx:Burst("smack", at + V(0, 4, 0), { size = if flies then 1.8 else 1 })
		if flies then
			stage.Sound:Play("giggle", { at = at, pitch = 0.9 })
		end
	end
	for _, user in { hit.by, hit.to } do
		local body = shelf.Mount:Body(user)
		if body then
			body:Squash(0.3)
		end
	end
	self.clap = self.time
end

function Duel:Show(state: any)
	local stage = self.shelf.Stage
	local hit = state.hit
	-- a view that is new does not play what is long over
	if hit and hit.n ~= self.hit then
		self.hit = hit.n
		if self.shelf.Now() - hit.at < 1.5 then
			self:_thrown(hit)
		end
	end
	if state.over and (not self.over or self.over ~= state.n) then
		self.over, self.clap = state.n, self.time
		local body = state.over.user ~= 0 and self.shelf.Mount:Body(state.over.user)
		if body then
			body:Do("cheer", { seconds = 1.6 })
			stage.Fx:Burst("confetti", body:Anchor("head").WorldPosition, { size = 1.4 })
			stage.Sound:Play("cheer", { at = self.top.Position })
		else
			stage.Sound:Play("squeak", { at = self.top.Position, pitch = 0.7 })
		end
	end
	if self.round ~= state.n then
		self.round, self.told = state.n, 0
	end
	self.state = state
	for who, points in state.points do
		local list = self.berries[who] or {}
		self.berries[who] = list
		while #list < points do
			table.insert(
				list,
				self.shelf.Kit:Put("toon/task_berry", self.top * CF(0, -30, 0), { scale = BERRY })
			)
		end
	end
end

function Duel:_since(): number
	return self.shelf.Now() - self.state.at
end

function Duel:Wide(): number
	local state = self.state
	return Plan.wide(
		if state.over then state.over.at - state.at elseif next(state.inn) then self:_since() else 0
	)
end

-- He stamps before a round, three times, and claps when somebody flies.
function Duel:Referee(thing: any): number
	local since = self:_since()
	if since < 0 and since > -Plan.READY then
		return math.abs(math.sin(since * math.pi)) * 5
	elseif self.time - self.clap < 1.6 then
		if thing.model and not self.glad then
			self.glad = true
			thing.model:Mood("excited")
		end
		return math.abs(math.sin(self.time * 11)) * 3
	end
	self.glad = false
	return math.max(0, math.sin(self.time * 3.4)) * 0.8
end

function Duel:Step(dt: number)
	self.time += dt
	local shelf, state, since = self.shelf, self.state, self:_since()
	if since < 0 and not state.over then
		local n = Plan.READY - math.floor(-since)
		if n > self.told and n > 0 then
			self.told = n
			shelf.Stage.Sound:Note(1, { volume = 0.9 })
			shelf.Stage.Buzz("light")
		end
	elseif next(state.inn) and self.told < 9 then
		self.told = 9
		if since < 1 then
			shelf.Stage.Sound:Note(5, { volume = 1 })
			shelf.Stage.Fx:Burst("smoke", self.top.Position, { size = 3 })
		end
	end
	for who, list in self.berries do
		local user = tonumber(string.sub(who, 2)) :: number
		local body, seen = shelf.Mount:Body(user), shelf.Mount:Seen(user)
		for n, berry in list do
			if body then
				local head = body:Anchor("head").WorldPosition
				local a = self.time * 2 + n * math.pi
				local up = 2 + (if seen then seen.tall else 8) * 0.3
				berry:PivotTo(CF(head + V(math.sin(a) * up * 0.6, up, math.cos(a) * up * 0.6)))
			else
				berry:PivotTo(self.top * CF(0, -30, 0))
			end
		end
	end
end

function Duel:Destroy()
	for _, list in self.berries do
		for _, berry in list do
			self.shelf.Kit:Drop(berry)
		end
	end
	self.berries = {}
end

return Duel
