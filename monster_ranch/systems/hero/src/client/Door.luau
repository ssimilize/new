--[[
	Door: what other lanes ask of a hero, one door for all of it (systems/hero/README.md has the list for them).

		Door.new(ctx, system) -> door
		door:Do(name, how?, userId?) -> boolean      false = nobody of that id here, or no such word

	A word is one of WORDS here (it needs its options to know which movement is meant), or any deed (Packages/Wear/Deeds), act or
	pose there is. On a monster her arms, back and head do it and her legs go on riding; on the ground all of her does it.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Poses = require(ReplicatedStorage.Packages.Wear).Poses
local Calls, Deeds, Holds, Jobs = Poses.Calls, Poses.Deeds, Poses.Holds, Poses.Jobs

local Door = {}
Door.__index = Door

-- Never the same of a list twice in a row, and on every screen the same one when somebody says which.
local function one(self: any, list: { string }, key: string, how: any): string
	local n = how.n or self.random:NextInteger(1, #list)
	if not how.n and list[n] == self.last[key] then
		n = n % #list + 1
	end
	n = (n - 1) % #list + 1
	self.last[key] = list[n]
	return list[n]
end

-- The eight feelings of the wheel (HERO.md, 3): what there is of each, so that it is never quite the same.
local FEEL: { [string]: { string } } = {
	wave = { "hello", "call" },
	laugh = { "wonlaugh", "giggle" },
	dance = { "paws", "starshuffle", "washer", "jelly", "moonhop", "sockslide", "idol", "robot" },
	sit = { "rest" },
	cheer = { "victory", "fistpump", "jacks", "wonstar" },
	thank = { "bow", "hug" },
	sorry = { "sorry" },
	sleep = { "doze" },
}
Door.FEEL = FEEL

-- how -> name of the movement, and what of `how` goes along.
local WORDS: { [string]: (any, any) -> string? } = {
	-- a finger holds a thing: { at, want = 0..1, size = its size }
	reach = function(_, how)
		return if (how.size or 0) >= 2 then "reachboth" else "reach"
	end,
	pull = function(_, how) -- { at, count }
		return "pull" .. Deeds.Step(how.count or 1)
	end,
	pour = function(_, how)
		return "pour" .. Deeds.Step(how.count or 1)
	end,
	call = function(_, how) -- { size = 0..3 }
		return Calls.SIZE[(how.size or 0) + 1]
	end,
	power = function(_, how) -- { id = of content/Powers }
		return Calls.POWER[how.id]
	end,
	-- a kitten in her arms: { critter, game = "" | rub scratch rock lift still tickle hum look | sneeze cheek }; walker.Hero:Cradle()
	hold = function(_, how)
		return Holds.NAME[how.game or ""]
	end,
	job = function(_, how) -- { id = a place of systems/work }
		return Jobs.ACT[how.id]
	end,
	won = function(self, how) -- { n? }
		return one(self, Calls.WON, "won", how)
	end,
	lost = function(self, how)
		return one(self, Calls.LOST, "lost", how)
	end,
	feel = function(self, how) -- { id, n? }
		local list = FEEL[how.id]
		return list and one(self, list, how.id, how)
	end,
}

function Door.new(ctx: any, system: any): any
	return setmetatable({ ctx = ctx, system = system, random = Random.new(), last = {} }, Door)
end

function Door:Do(name: string, how: any?, userId: number?): boolean
	local walker = self.system:Of(userId)
	if not walker then
		return false
	end
	local options = how or {}
	if name == "stop" then
		walker:Pose(nil)
		walker.Hero:Do(nil)
		return true
	end
	local word = WORDS[name]
	local id = if word then word(self, options) else name
	local deed = id and Deeds.Any(id)
	if not deed then
		return false
	end
	if deed.whole == id and not walker:Riding() then
		walker:Pose(id, options.seconds)
		if deed.touch then
			walker.Hero:Do(id, options)
		end
		return true
	end
	if deed.whole and not walker:Riding() then
		walker:Pose(deed.whole, options.seconds)
	end
	return walker.Hero:Do(id, options)
end

-- ─── What the game says by itself ────────────────────────────────────────────────────

local function cost(size: number?): number
	return if size then Big.cost(size) else 0
end

--[[
	Light goes through her hands. Big says which size a thing has now; how many lights that was is the way it came or went.
	Into the one she rides: both palms down, and it throws her (Ride does that by itself).
]]
function Door:Start()
	local ctx = self.ctx
	local function lead(): string?
		local Mount = ctx:Get("Mount")
		return Mount and Mount.Lead and Mount:Lead()
	end
	local function place(thing: any): () -> Vector3
		return function()
			return thing.at + Vector3.new(0, (thing.tall or 2) * 0.55, 0)
		end
	end
	ctx.Cue:Subscribe("Big.Sized", function(key: string, size: number?, was: number?)
		-- Somebody else feeds the one they ride: that is in the key. Whose hand pulled a mushroom small, nobody says.
		local user = tonumber(string.match(key, "^m_(%d+)_"))
		if user and user ~= ctx.Player.UserId then
			if cost(size) > cost(was) then
				self:Do("feed", { count = cost(size) - cost(was) }, user)
			end
			return
		end
		local mine = self.system:Of()
		if not mine or not mine.Hero:Ready() then
			return
		end
		local system = ctx:Get("Big")
		local thing = system.Find and system:Find(key)
		if key == lead() then
			local count = cost(size) - cost(was)
			if count > 0 then
				self:Do("feed", { count = count })
			end
			return
		elseif not thing then
			return
		end
		local natural = thing.natural or 0
		local count = cost(size or natural) - cost(was or natural)
		if count ~= 0 then
			self:Do(if count > 0 then "pour" else "pull", { at = place(thing), count = math.abs(count) })
		end
	end)
	ctx.Cue:Subscribe("Big.Refused", function(key: string)
		if key == lead() or self.system:Of() then
			self:Do("no")
		end
	end)
	-- A finger lies on a thing (Big.Held): she has it by the light. false = let go.
	ctx.Cue:Subscribe("Big.Held", function(key: string | boolean, at: Vector3?, tall: number?, want: number?)
		local walker = self.system:Of()
		if not walker then
			return
		end
		local now = walker.Hero:Deeds()
		if not key then
			if now == "reach" or now == "reachboth" then
				walker.Hero:Do(nil)
			end
			return
		end
		if key == lead() or now and now ~= "reach" and now ~= "reachboth" then
			return
		end
		local system = ctx:Get("Big")
		local thing = system.Find and system:Find(key :: any)
		if at or thing then
			self:Do("reach", {
				at = if thing then place(thing) else at,
				size = system:Size(key, thing and thing.natural),
				tall = tall,
				want = want,
			})
		end
	end)
end

return Door
