--[[
	Led: somebody who does nothing but follow the light on her shoulder (story client/Guide), with the same rules it goes by (shared/Lead). Every
	goal it gives has to end with something she sees: she has done it, or it was gone before she came. What does not is a line of its own.

		local led = Led(bot, t, called)          called = Pull's `shown`
		led:Next(list) -> idea | nil, goal       what the light wants now, and the idea of Free that lies there; nil, goal = she is there, and
		                                         nothing her hands know lies there
		                                         The step of the page with the name of the goal comes before every idea (bot.steps, Small).
		led:Ended(goal, why?)                    she has been there; why = her hands did not manage
		led:Empty(goal)                          nothing was there
		bot.led = { { at, id, what, far, ended = "done" | "gone" | "lost" | "nothing" | why } }
		Led.report(rows) -> string
]]

local SAME = 16 -- studs: the idea and the goal are one place
local WATCH = 150 -- seconds a wonder or a giant at dusk lasts at most
local HOME = 90 -- something waits at home: whatever lies nearest to its middle

local Led = {}
Led.__index = Led

function Led.new(bot: any, t: any, called: any): any
	bot.led = bot.led or {}
	return setmetatable({
		bot = bot,
		t = t,
		Pull = t.Shared("Story", "Pull"),
		lead = t.Shared("Story", "Lead").new(),
		called = called,
		last = nil,
		fights = 0,
	}, Led)
end

function Led:_step(): string?
	local bot = self.bot
	local now = bot:Now()
	local dt = math.max(1, now - (self.last or now - 1))
	self.last = now
	return self.lead:Step(dt, bot:Light(self.called), false)
end

function Led:Next(list: { any }): (any, any)
	local bot, lead = self.bot, self.lead
	for _ = 1, 8 do
		if lead.goal then
			break
		end
		self:_step()
		if not lead.goal then
			bot:Wait(1)
		end
	end
	local goal = lead.goal
	if not goal then
		return nil, nil
	end
	self.fights = #bot:Heard("Ring.Over")
	if goal.id == "stones" then -- three notes, and either he gets up or his stones go on shining
		self.idea = "calls " .. goal.key
		return {
			kind = "calls a hill",
			id = goal.key,
			x = goal.x,
			z = goal.z,
			run = function()
				local C = self.t.Shared("Hills", "Config")
				local row = C.ByKey[goal.key]
				bot:Walk(row.x, row.z, C.CALL_FROM * 0.7)
				bot:Ask("Hills.Call", { land = goal.land })
				if
					bot:Wait(8, function()
						local up = bot.hands.up()
						return up and up.key == goal.key
					end)
				then
					bot:Hill(row, 480)
				end
			end,
		},
			goal
	end
	local step = (bot.steps or {})[goal.id]
	if step and not bot.h:System("Story"):Did(bot.player, goal.id) then
		return { kind = step.does or goal.id, id = goal.id, x = goal.x, z = goal.z, near = 40, run = step.run },
			goal
	end
	if goal.id == "show" then -- to be there is all of it
		self.idea = "watches " .. goal.show
		return {
			kind = "watches",
			id = goal.show,
			x = goal.x,
			z = goal.z,
			near = 60,
			run = function()
				bot:Wait(WATCH, function()
					return (self.Pull.still(bot:Light(self.called), goal)) ~= "on"
				end)
			end,
		},
			goal
	end
	local best, least = nil, if goal.id == "home" then HOME else SAME
	for _, idea in list do
		if idea.kind == "a trick" or idea.kind == "a treat" then
			continue -- wherever she stands
		end
		local far = math.sqrt((idea.x - goal.x) ^ 2 + (idea.z - goal.z) ^ 2)
		if goal.what and idea.kind == "an egg hatches" then
			continue -- lies beside it by chance
		end
		local mine = idea.id == goal.task
			or goal.rope ~= nil and idea.id == "wash" .. goal.rope
			or goal.what == "seesaw" and idea.kind == "a leap"
			or goal.what == "rival" and idea.kind == "somebody with a sack" and self.bot:Far(goal.x, goal.z) < 400
			or goal.id == "cap" and idea.kind == "under a cap"
			or goal.what ~= nil and idea.id == goal.what
			or goal.stuff ~= nil and idea.id == goal.line .. "_" .. goal.stuff
			or goal.line ~= nil and (idea.id == goal.line or string.sub(idea.id, 1, 4 + #goal.line) == "lamp" .. goal.line)
			or goal.id == "champion" and idea.kind == "a champion" and far < 60
			or goal.id == "hill" and (idea.kind == "wake a hill" or idea.kind == "a hill")
		if mine then
			far = -1
		end
		if far < least then
			best, least = idea, far
		end
	end
	self.idea = best and best.kind .. " " .. tostring(best.id)
	return best, goal
end

function Led:_note(goal: any, ended: string)
	local bot = self.bot
	table.insert(bot.led, {
		at = bot:Now(),
		id = goal.id,
		what = goal.what or goal.rope or goal.task or goal.line or goal.show or goal.cap or "",
		ended = if ended == "done"
				or ended == "gone"
				or ended == "lost"
			then ended
			else string.format("%s [%s]", ended, tostring(self.idea)),
	})
end

function Led:Ended(goal: any, why: string?)
	local said = nil
	local fought = self.bot:Heard("Ring.Over")
	if #fought > self.fights then
		if fought[#fought].won and goal.line then
			self:_note(goal, "done") -- its family trusts her more, one can see that; it need not come along at once
			self:_drop(goal)
			return
		elseif not fought[#fought].won and (goal.line or goal.id == "champion" or goal.id == "stolen") then
			self:_note(goal, "lost") -- she has seen a match to its end; the light lets go
			self.lead:Pass(self.bot:Light(self.called))
			return
		end
	end
	for _ = 1, 4 do
		if self.lead.goal ~= goal then
			break
		end
		said = self:_step()
		if said == "done" or said == "gone" then
			break
		end
		self.bot:Wait(1)
	end
	if said == "done" or said == "gone" then
		self:_note(goal, said)
	else
		self:_note(goal, why or "it is still the goal")
		self:_drop(goal)
	end
end

function Led:Empty(goal: any)
	self:_note(goal, "nothing")
	self:_drop(goal)
end

-- So that it does not want the same thing again at once.
function Led:_drop(goal: any)
	local key = self.Pull.key(goal) or goal.id
	self.called[key] = if string.find(key, " ", 1, true) then 1000 else 9 -- as Lead does when she has given up
	if self.lead.goal == goal then
		self.lead:Drop()
	end
end

function Led.report(rows: { any }): string
	local n, lines = { done = 0, gone = 0, lost = 0 }, {}
	for _, row in rows do
		if n[row.ended] then
			n[row.ended] += 1
		else
			table.insert(
				lines,
				string.format("- %d:%02d %s %s: %s", row.at // 60, row.at % 60, row.id, row.what, row.ended)
			)
		end
	end
	return string.format(
		"\n\nShe followed only the light: %d goals, %d done, %d gone before she came, %d matches lost, %d without anything to see at the end%s",
		#rows,
		n.done,
		n.gone,
		n.lost,
		#lines,
		if #lines > 0 then ":\n" .. table.concat(lines, "\n") else "."
	)
end

return Led
