--[[
	Config: the clock and the numbers of a fight (design/wild/NUMBERS.md 3). How long a beat lasts is in content/Big (`beat`).

	One beat:   clash ── the wild one changes (LAG) ─────────── answers close (CLOSE before) ── clash
]]

local Big = require(game:GetService("ReplicatedStorage").Content.Big)

local Config = {
	BOW = 1.1, -- seconds in which both hop in and bow; then the first beat begins
	STAY = 6, -- ... and so many more at most while a body of the two has not come to her phone yet
	CLOSE = 0.2, -- answers close so long before the clash: both run at each other
	GRACE = 0.15, -- a tap that was on its way when they closed still counts
	LEAD = 0.3, -- the server says what the wild one becomes so long before it does: it pops on the music everywhere
	-- Seconds after the clash until a wild one shows its new body: in the first, the third and the last land; old hills later.
	LAG = { 0.5, 0.7, 1 },
	OLD = { 1, 1.3, 1.6 },
	FEINTS = 7, -- from this land on an old hill sometimes becomes something else first
	FEINT = 0.7, -- for so many seconds
	TRICKS = 3, -- from this land on wild ones use the power of their family
	PEOPLE = 2.4, -- the beat of two people, of cups and champions: hidden, both change on it
	FIRST = 10, -- so many fights long the beat waits for the thumb of somebody new
	MELTS = 25, -- ... and from then on that wait grows shorter evenly, until in this one there is none (NUMBERS.md 22.18)
	PATIENCE = 1, -- for so many seconds

	HIC = 2.2, -- in the very first fight the beat waits without end, and so often it hiccups meanwhile
	SWELL = 6, -- seconds of waiting there until the right silhouette breathes
	POINT = 12, -- ... and until a finger of light taps it,
	POINTS = 7, -- for so long, twice; then it leaves her alone
	-- A tie: they stand nose to nose, a ring closes round them, and whoever taps nearest to its touch pushes the other one over.
	NOSE = 0.15, -- seconds they stand there before the ring begins to close
	RING = 0.6, -- seconds until it touches them
	SLOW = 1.2, -- ... in the first ties of a player
	KIND = 2, -- so many of them: whoever taps wins, whoever does not loses nothing
	WIDE = 0.4, -- a tap so many seconds beside the touch is as good as none
	PING = 0.4, -- seconds a tap may have been on its way
	LATE = 0.34, -- in a hidden fight both pop on the beat: the clash waits until one has seen it
	LEAST = 0.8, -- seconds between its change and the closing, however short the beat is
	SHOW = 1.7, -- somebody becomes smaller or sits down: the next beat waits for it
	REST = 2, -- one of a team sits down and the next one hops in
	OVER = 3.5, -- after the last clash: that is played for up to 1.35 s, then one clear picture of who has won, then the fight is gone
	SHRINK = 0.9, -- ... and so much later when it has lost a body in it: that is seen first
	FILM = 0.8, -- ... and so much later when the film has run back
	READ = 2.4, -- so long the end stands there alone, before something else is told
	TELL = 1, -- ... or when she sees for the first time what this stuff does (NUMBERS.md 20.9)

	HUG = 1.2, -- ... or when it has lost all of it in the body it loves: they roll over each other through the grass, and that takes longer

	MOST = 4, -- players against one
	HELP = 60, -- seconds of a fight against a wild one: from then on everybody may walk in

	REACH = 46, -- studs from the wild one's skin to the player
	SILENT = 4, -- beats in a row without an answer: she has gone
	ASLEEP = 3, -- beats in a row in which nobody at all has answered, two people: both laugh, nobody has won
	-- One silent beat against anybody else, or a silent first one of somebody new, and the fight waits for her (Bout:_open). So many
	-- seconds after her last tap it ...
	WAVE = 8, -- waves its paw before her nose, and the right silhouette breathes
	YAWN = 15, -- yawns
	SITS = 30, -- sits down, and yawns now and then
	GONE = 90, -- trots off with a grin, and a label says why: nothing is won and nothing lost
	TROT = 3.2, -- so long one sees it go
	TWICE = 2.5, -- seconds in which B has to be pressed again to leave
	LONGEST = 30, -- beats: the same
	SLOWEST = 1, -- seconds by which other systems may make a beat longer (Ring:Slow)
	ASK = 25, -- seconds a friend has to say yes to a fight

	LOAN = 90, -- seconds the lights of a wild one stay with her
	HOURS = 3600, -- ... in the very first fight, which waits for her without end
	-- The first win over a wild one each day, by the size it began with.
	STARS = { 15, 30, 50, 90 },
	STUFF = 2,
}

-- Seconds of a beat while the largest body in it is this big.
function Config.beat(size: number): number
	return Big.SIZES[size + 1].beat
end

-- So many seconds a beat waits for her thumb when she has begun so many fights before this one, or false.
function Config.patience(fights: number): number | false
	local share = (Config.MELTS - fights) / (Config.MELTS - Config.FIRST)
	return share > 0.05 and Config.PATIENCE * math.min(1, share)
end

-- The how manieth land it is (1 to 9) says how late a wild one shows what it becomes.
function Config.lag(land: number, old: boolean?): number
	local row = if old then Config.OLD else Config.LAG
	local third, last = (land - 1) / 2, (land - 3) / 6
	return if land <= 3 then row[1] + (row[2] - row[1]) * third else row[2] + (row[3] - row[2]) * last
end

return Config
