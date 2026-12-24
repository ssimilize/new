--[[
	Grown: what only grows (Config.SEED): the seed in its pot, which hums while a light shines in it, and the bell flower it becomes.

		Grown.act(id) -> act | nil
]]

local Config = require(game:GetService("ReplicatedStorage").Systems.Home.Config)

local Grown = {}

local V = Vector3.new
local TUNE = { 0, 2, 4, 7, 4, 2 } -- steps of the scale of the song

local seed = {
	idle = { body = { sway = 1.2, period = 3.6 } },
	start = function(p)
		p.State.next = 1
	end,
	step = function(p)
		-- Lit: it is larger than it was made to be by nature.
		if p.clock > (p.State.next or 0) then
			p.State.next = p.clock + 2.4
			if p.Scale > 1 then
				p:Kick("body", "fat", 0.06)
				p:Burst("sparkle", V(0, 2.6, 0), { size = 0.8 })
			end
		end
	end,
	touch = function(p)
		p:Kick("body", "roll", 3)
		p:Sound("purr", 1.7, 0.5)
	end,
}

local bloom = {
	idle = { body = { sway = 1.4, period = 4.8 } },
	touch = function(p)
		local n = (p.State.n or 0) + 1
		p.State.n = n
		p:Busy(0.5)
		p:Kick("body", "roll", 4)
		p:Note(TUNE[n % #TUNE + 1])
		p:Burst("petals", V(-2.4, 5, 0), { size = 1.4 })
	end,
}

function Grown.act(id: string): any
	if id == Config.SEED.id then
		return seed
	end
	return if string.find(id, "^home_bloom_") then bloom else nil
end

return Grown
