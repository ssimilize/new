--[[
	Gifts: what all three lines of one trick give in the same way, because it is a rule: whoever sees it knows what is on.
	  on(s)   once        run(s, t, left)   every frame while it is on        off(s)   once
	The gift of a line comes on top. What it may set: `gust` (the look of the wind of an Updraft), `halo` (what stars wear
	under a Bloom), `drain(s) -> CFrame` (where a black hole is), `twin` (a colour for the twin of an Echo).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TrickRows = require(ReplicatedStorage.Content.Tricks)

local min, max, sin, pi = math.min, math.max, math.sin, math.pi

-- Is another one of the same kind still on?
local function alone(s: any): boolean
	for _, act in s._t._acts do
		if act ~= s and act.use.id == s.use.id and not act.done and act.given then
			return false
		end
	end
	return true
end

return {
	bolt = {
		on = function(s)
			s._t.stage.Fx:Lines(0.9)
			s:Kick(14)
		end,
		off = function(s)
			if alone(s) then
				s._t.stage.Fx:Lines(0)
			end
		end,
	},
	-- One gust for each ring it counts: they come from below, go through the child, and hang on the string.
	updraft = {
		on = function(s)
			s:Kick(12)
			local count = s.use.amount
			if s.use.duet then
				count += math.ceil(count * (TrickRows.DUET_LONGER - 1))
			end
			s.gusts = min(count, 8)
		end,
		run = function(s, t)
			for index = 1, s.gusts do
				local u = (t - 0.12 - index * 0.42 / s.gusts) / 0.38
				local key = "gust" .. index
				if u > 0 and u < 1 then
					local look = s.gift.gust or "flight/gust"
					s:Put(
						key,
						look,
						s:Way(-7 + 13 * u) * CFrame.Angles(0, 0, index + u * 2),
						0.2 + 0.85 * sin(u * pi),
						s.light
					)
				elseif u >= 1 and s._props[key] then
					s:Drop(key)
					s._t.stage.Sound:Note(index + 2, { volume = 0.9 })
					s:Burst("ring", s:Child(), 0.32)
				end
			end
		end,
	},
	comet = {
		on = function(s)
			s:Loop("fire", "comet", 1.7, s.glow, "child")
			s._t.stage.Fx:Flash(s.light, 0.2, 0.35)
		end,
	},
	float = {
		on = function(s)
			s._t.items.Grow = TrickRows.FLOAT_SCALE[s.use.strength]
		end,
		off = function(s)
			if alone(s) then
				s._t.items.Grow = 1
			end
		end,
	},
	blackhole = {
		on = function(s)
			s:Edge(0.45, s.deep)
		end,
		run = function(s)
			s._t.items.Drain = if s.gift.drain then s.gift.drain(s) else s:Way(26, 0, 5)
		end,
		off = function(s)
			if alone(s) then
				s._t.items.Drain = nil
			end
		end,
	},
	-- Slow: the seconds of the course are half as long, so the rule ends it, not a clock.
	cloud = {
		on = function(s)
			s.cancel = s._t.stage.Slow(0.5, 30)
			s:Edge(0.5, s.light)
		end,
		off = function(s)
			s.cancel()
		end,
	},
	bloom = {
		on = function(s)
			s._t.items.Halo = { name = s.gift.halo or "flight/halo", colour = s.gift.haloColour or s.glow }
			s:Edge(0.35)
		end,
		off = function(s)
			if alone(s) then
				s._t.items.Halo = nil
			end
		end,
	},
	echo = {
		on = function(s)
			s._t.twin(true, s.gift.twin or s.glow)
		end,
		run = function(s, _, left)
			if left < 0.3 then
				s._t.stage.Fx:Edge(s.glow, max(0, left))
				s._edged = true
			end
		end,
		off = function(s)
			if alone(s) then
				s._t.twin(false)
			end
		end,
	},
	bubble = {},
	slam = {},
	lasso = {},
	copy = {},
}
