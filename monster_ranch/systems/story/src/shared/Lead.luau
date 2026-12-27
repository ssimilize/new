--[[
	Lead: the one goal the light on her shoulder holds on to. Pull.where says what would be best from where she stands, and that is another thing
	at every corner; somebody of eight who follows a light has to come out at something. So the first answer stays until she has done it, until it
	is gone, or until she plainly does not want it. (Seen by eye on 24 Dec: 45 seconds behind a light that changed sides five times.)

		local lead = Lead.new()
		lead:Step(dt, state, free) -> said | nil      once a second. state as for Pull; free = her hands are, only then she can be impatient.
		      "new"    there is a goal, lead.goal          "there"  she stands before it          "left"  she has walked away from it, it stays the goal
		      "done"   she has done it (lead.was)          "gone"   it is no more, or she does not want it (lead.was)
		lead.goal     what Pull.where gave, x and z always where it is now       lead.there      she is there
		lead.idle     seconds she has been there and nothing has come of it      lead:Moved()    something has: it counts anew
		lead:Points() -> boolean      a finger may show it now: twice, for some seconds. A finger that never leaves is a riddle
		lead:Pass(state) -> "gone" | nil      she has tried in vain: something else now
		Lead.forget(shown, new)      it may ask again: new = for what she has never done (something was new to her), else for the rest (after
		                             LEAD.forget seconds). A thing she has given up on calls no more today
		lead:Drop()   another day, another film: forget it
]]

local Pull = require(script.Parent.Pull)
local Config = require(script.Parent.Config)

local NEVER = 1000 -- today
local Lead = {}
Lead.__index = Lead

local NEAR: { [string]: number } = {
	hill = 130,
	hideout = 30,
	home = 70,
	grow = 24,
	place = 70,
	work = 70,
	eye = 70,
	came = 60,
	show = 80,
	errand = 25,
}

function Lead.new(): any
	return setmetatable(
		{ goal = nil, was = nil, kept = nil, there = false, idle = 0, rest = 0, best = 0, slack = 0 },
		Lead
	)
end

function Lead.near(goal: any): number
	return NEAR[goal.id] or Config.LEAD.there
end

function Lead:_take(goal: any): string
	self.goal, self.there, self.idle, self.slack, self.best = goal, false, 0, 0, math.huge
	return "new"
end

function Lead:_end(said: string): string
	self.was, self.goal, self.there, self.idle = self.goal, nil, false, 0
	self.rest = if said == "done" then Config.LEAD.thanks else 1
	return said
end

function Lead:Moved()
	self.idle = 0
end

function Lead:Drop()
	self.goal, self.was, self.kept, self.there, self.idle, self.rest = nil, nil, nil, false, 0, 0
end

function Lead:Step(dt: number, state: any, free: boolean): string?
	local LEAD, goal = Config.LEAD, self.goal
	if not goal then
		self.rest -= dt
		if self.rest > 0 then
			return nil
		end
		-- What was interrupted comes first, if it is still something.
		local kept = self.kept
		self.kept = nil
		local next = Pull.where(state)
		if kept and not Pull.urgent(kept, next) then
			local how, x, z = Pull.still(state, kept)
			if how == "on" then
				kept.x, kept.z = x, z
				next = kept
			end
		end
		return next and self:_take(next) or nil
	end
	local how, x, z = Pull.still(state, goal)
	if how ~= "on" then
		return self:_end(how)
	end
	goal.x, goal.z = x, z
	local far = math.sqrt((goal.x - state.at.x) ^ 2 + (goal.z - state.at.z) ^ 2)
	if not self.there or self.idle > LEAD.helps then
		local next = Pull.where(state)
		if Pull.urgent(goal, next) then
			self.kept = goal
			return self:_take(next)
		end
	end
	if self.there then
		if far > Lead.near(goal) + LEAD.leaves then
			self.there, self.idle, self.best, self.slack = false, 0, far, 0
			return "left"
		end
		if free then -- in the middle of it she needs no help, and it takes as long as it takes
			self.idle += dt
		end
		if self.idle > LEAD.tires then
			return self:_tire(state, true)
		end
		return nil
	elseif far <= Lead.near(goal) then
		self.there, self.idle = true, 0
		return "there"
	end
	if far < self.best - 15 then
		self.best, self.slack = far, 0
	elseif free then
		self.slack += dt
		if self.slack > LEAD.tires then
			return self:_tire(state, true)
		end
	end
	return nil
end

function Lead:Points(): boolean
	local LEAD, since = Config.LEAD, self.idle - Config.LEAD.helps
	return self.there
		and since >= 0
		and since < 2 * LEAD.points + LEAD.pause
		and since % (LEAD.points + LEAD.pause) < LEAD.points
end

-- She has tried and it was not to be (a fight lost): it lets go, and calls there again later.
function Lead:Pass(state: any): string?
	return if self.goal then self:_tire(state) else nil
end

-- She does not want it, or cannot: for a while it calls no more. The steps of the first evening have no other place to be, they stay.
function Lead:_tire(state: any, never: boolean?): string?
	local key = Pull.key(self.goal)
	self.idle, self.slack = 0, 0
	if not key then
		return nil
	end
	if state.shown then
		-- One certain thing that she has stood before, or passed by, for more than a minute: enough of it for today.
		local one = never and string.find(key, " ", 1, true) ~= nil
		state.shown[key] = math.max(state.shown[key] or 0, if one then NEVER else Config.LEAD.most)
	end
	return self:_end("gone")
end

function Lead.forget(shown: { [string]: number }, new: boolean)
	for id, n in shown do
		if n < NEVER and (string.sub(id, 1, 4) == "new ") == new then
			shown[id] = if new then nil else 0
		end
	end
end

return Lead
