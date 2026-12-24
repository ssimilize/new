--[[
	Config: the clock and the numbers of a fight (design/wild/NUMBERS.md 3). How long a beat lasts is in content/Big (`beat`).

	One beat:   clash ── the wild one changes (LAG) ─────────── answers close (CLOSE before) ── clash
]]

local Big = require(game:GetService("ReplicatedStorage").Content.Big)

local Config = {
	BOW = 2.4, -- seconds from the bow to the first clash
	CLOSE = 0.2, -- answers close so long before the clash: both run at each other
	GRACE = 0.15, -- a tap that was on its way when they closed still counts
	LEAD = 0.3, -- the server says what the wild one becomes so long before it does: it pops on the music everywhere
	LAG = { 0.5, 1.4 }, -- seconds after the clash until the wild one changes: in the first hour, and with twelve lights
	LEAST = 0.8, -- seconds between its change and the closing, however short the beat is
	SHOW = 1.7, -- somebody becomes smaller or sits down: the next beat waits for it
	REST = 2, -- one of a team sits down and the next one hops in
	OVER = 1.4, -- the last star turns round its head, then the fight is gone
	MOST = 4, -- players against one
	REACH = 46, -- studs from the wild one's skin to the player
	SILENT = 4, -- beats in a row without an answer: she has gone
	ASK = 25, -- seconds a friend has to say yes to a fight
	-- The first win over a wild one each day, by the size it began with.
	STARS = { 15, 30, 50, 90 },
	STUFF = 2,
}

-- Seconds of a beat while the largest body in it is this big.
function Config.beat(size: number): number
	return Big.SIZES[size + 1].beat
end

-- The more Big a player has, the later the wild one shows what it becomes.
function Config.lag(pool: number): number
	local share = math.clamp((pool - Big.START) / (Big.MOST - Big.START), 0, 1)
	return Config.LAG[1] + (Config.LAG[2] - Config.LAG[1]) * share
end

return Config
