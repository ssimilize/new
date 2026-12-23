--[[
	Pour: feeding before the server has answered. Pure; the caller gives it the world and the way to ask:

		local pour = Pour.new({
			jar = function() return stars end,             what the server last said
			pet = function(line) return pet end,           the same: { eaten, rank } or nil
			ask = function(action, payload) return ok, data end,   may yield
			refused = function(line, why) end,             the server said no: the stars are back in the jar
		})
		pour:Begin(line)      the thumb came down
		pour:Hold(dt)         -> stars that left the jar in this frame
		pour:End()
		pour:Step(dt)         sends: one call in the air, GAP seconds between two, the rest as soon as it can
		pour:Jar()            what the player sees in the jar
		pour:Eaten(line)      pour:Kg(line)
		pour:Settled()        nothing under way: only then may bowls be swapped

	Every star that left the jar is in exactly one place: `waiting` (not sent), `flying` (one call in the air) or in
	what the server said. An answer that got lost is the hard case: nobody knows whether she ate, and the patches that
	came with it are never sent again. It stays on the screen as eaten (`doubt`), and before anything else is poured the
	pet is asked for: a Dress without coat and gift changes nothing and brings her row. Then it either was eaten, or it
	waits to be sent again. So no star is poured twice and none is lost.
]]

local shared = game:GetService("ReplicatedStorage").Systems.Pets
local Config = require(shared.Config)
local Rules = require(shared.Rules)

local GAP = 0.25 -- the server takes five calls a second
local AGAIN = 0.5 -- after a lost answer

local Pour = {}
Pour.__index = Pour

function Pour.new(world: any)
	return setmetatable({
		_world = world,
		_waiting = {} :: { [string]: number },
		_order = {} :: { string }, -- who waits, first come first
		_flying = nil :: any, -- { line, stars, base }
		_doubt = nil :: any, -- the same, answer lost
		_owed = 0, -- stars the server has taken out of the jar without us hearing of it ...
		_owedAt = 0, -- ... while the jar we know held this much
		_asking = false,
		_since = math.huge,
		_now = nil :: any, -- the thumb: { line, jar, held, gone }
	}, Pour)
end

local function eatenOf(self: any, line: string): number
	local pet = self._world.pet(line)
	return if pet then pet.eaten else 0
end

-- What of a call is not in the server's number yet.
local function open(self: any, call: any, line: string): number
	if not call or call.line ~= line then
		return 0
	end
	return math.max(0, call.stars - math.max(0, eatenOf(self, line) - call.base))
end

local function pending(self: any, line: string): number
	return (self._waiting[line] or 0) + open(self, self._flying, line) + open(self, self._doubt, line)
end

function Pour:Jar(): number
	local jar = self._world.jar()
	if self._owed > 0 and jar == self._owedAt then
		jar -= self._owed
	end
	for _, stars in self._waiting do
		jar -= stars
	end
	for _, call in { self._flying or false, self._doubt or false } do
		if call then
			jar -= open(self, call, call.line)
		end
	end
	return math.max(0, jar)
end

function Pour:Eaten(line: string): number
	return eatenOf(self, line) + pending(self, line)
end

function Pour:Kg(line: string): number
	local pet = self._world.pet(line)
	return if pet then Rules.kg({ eaten = self:Eaten(line), rank = pet.rank } :: any) else 0
end

function Pour:Settled(): boolean
	return self._now == nil and not self._asking and self._doubt == nil and next(self._waiting) == nil
end

function Pour:Line(): string?
	return self._now and self._now.line
end

-- ─── The thumb ───────────────────────────────────────────────────────────────────────

-- most: no more than this may leave the jar (while stars are on their way the player sees fewer than there are).
function Pour:Begin(line: string, most: number?)
	self._now = { line = line, jar = math.min(self:Jar(), most or math.huge), held = 0, gone = 0 }
end

function Pour:Hold(dt: number): number
	local now = self._now
	if not now then
		return 0
	end
	now.held += dt
	local line = now.line
	local room = math.min(self:Jar(), Config.MOST - self:Eaten(line))
	local stars = math.min(Rules.pour(now.jar, now.held) - now.gone, room)
	if stars < 1 then
		return 0
	end
	now.gone += stars
	if not self._waiting[line] then
		self._waiting[line] = 0
		table.insert(self._order, line)
	end
	self._waiting[line] += stars
	return stars
end

function Pour:End()
	self._now = nil
end

-- ─── The server ──────────────────────────────────────────────────────────────────────

local function wait(self: any, line: string, stars: number)
	if stars < 1 then
		return
	end
	if not self._waiting[line] then
		table.insert(self._order, 1, line)
	end
	self._waiting[line] = (self._waiting[line] or 0) + stars
end

-- The pet has been heard of again: was the lost call served?
local function clear(self: any)
	local call = self._doubt
	local left = open(self, call, call.line)
	self._doubt = nil
	if left > 0 then
		wait(self, call.line, left)
	end
	local taken = call.stars - left
	if taken > 0 and self._world.jar() == call.jar then
		-- Two answers in a row can get lost before the jar is heard of again.
		self._owed = (if self._owedAt == call.jar then self._owed else 0) + taken
		self._owedAt = call.jar
	end
end

local LOST = "Connection problem" -- what NetClient says when nothing came back

local function send(self: any)
	self._asking = true
	self._since = 0
	if self._doubt then
		local call = self._doubt
		local ok, data = self._world.ask("Dress", { line = call.line })
		if self._doubt == call then
			if ok then
				clear(self)
			elseif string.sub(tostring(data), 1, #LOST) == LOST then
				self._since = GAP - AGAIN
			end
		end
	else
		local line = table.remove(self._order, 1) :: string
		local call = {
			line = line,
			stars = self._waiting[line],
			base = eatenOf(self, line),
			jar = self._world.jar(),
		}
		self._waiting[line] = nil
		self._flying = call
		local ok, data = self._world.ask("Feed", { line = line, stars = call.stars })
		self._flying = nil
		if ok then
			if data.fed > 0 then
				self._owed = 0 -- the jar came with the answer
			end
		elseif data == "TooFast" or data == "NotReady" then
			wait(self, line, call.stars)
		elseif string.sub(tostring(data), 1, #LOST) == LOST then
			self._doubt = call
			self._since = GAP - AGAIN
		else
			self._world.refused(line, data)
		end
	end
	self._asking = false
end

function Pour:Step(dt: number)
	self._since += dt
	if self._world.jar() ~= self._owedAt then
		self._owed = 0 -- the jar has been heard of
	end
	if self._asking or self._since < GAP then
		return
	end
	if self._doubt or #self._order > 0 then
		task.spawn(send, self)
	end
end

return Pour
