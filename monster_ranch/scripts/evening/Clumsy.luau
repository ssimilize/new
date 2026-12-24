--[[
	Clumsy: the bot as somebody who gets everything wrong first. Nobody may be stuck for good because of that: she still arrives, later.

		Clumsy.take(bot)          from now on (scripts/evening --clumsy)
		Clumsy.report(bot) -> line

	What she does wrong: another body first, the wrong way first, the first fights with the worst answers, strokes that miss, of each kind
	of task the first one left in the middle, stands about, and in some steps the game is closed in the middle and opened again.
	A step that ends badly is tried again twice, as a person would; the table says so.
]]

local QUITS = {
	mama = 14,
	bridge = 6,
	friend = 4,
	gap = 9,
	hole = 7,
	race = 12,
	hill = 60,
	hollow = 4,
	giant = 30,
	eye = 8,
} -- step = seconds into it
local LOST = 3 -- so many fights she answers as badly as one can: in the first the game is closed, then it helps her

local Clumsy = {}

function Clumsy.take(bot: any)
	local rng = bot.rng
	local had: { [string]: boolean }, fights, count, closes = {}, 0, {}, nil
	bot.clumsy = count
	local function wrong(what: string)
		count[what] = (count[what] or 0) + 1
	end

	local be, walk, fight, pass = bot.Be, bot.Walk, bot.Fight, bot._pass

	function bot:Be(size: number, borrow: boolean?)
		if self:Size() ~= size and rng:Chance(0.35) then
			local other = rng:Int(0, 2)
			if other ~= size and self:Try("Big.Size", { key = self:Key(), size = other }) then
				wrong("another body first")
				self:Wait(0.8)
			end
		end
		be(self, size, borrow)
	end

	function bot:Walk(x: number, z: number, near: number?, till: (() -> boolean)?)
		if self:Far(x, z) > 60 and not till and rng:Chance(0.2) then
			local at = self:At()
			wrong("the wrong way first")
			for _ = 1, 15 do
				self:Toward(at.x + (at.x - x) * 0.5, at.z + (at.z - z) * 0.5)
			end
		end
		walk(self, x, z, near, till)
	end

	function bot:Fight(): boolean
		fights += 1
		self.worst = fights <= LOST
		if self.worst then
			wrong("a fight answered as badly as one can")
		end
		local won = fight(self)
		self.worst = false
		return won
	end

	-- Called in the middle of a task: the first of each kind she just leaves.
	function bot:Slip(kind: string)
		if had[kind] then
			return
		end
		had[kind] = true
		wrong("a task left in the middle")
		local at = self:At()
		self:Wait(2)
		self:Try("Tasks.Leave")
		for _ = 1, 15 do
			self:Toward(at.x + 90, at.z)
		end
		self:Wait(6)
		self:Walk(at.x, at.z, 8)
	end

	-- The game is closed so many seconds into a step.
	function bot:Begins(step: string)
		self:Wait(rng:Int(2, 14))
		closes = QUITS[step] and self:Now() + QUITS[step]
		QUITS[step] = nil
	end

	function bot:_pass(seconds: number)
		pass(self, seconds)
		if closes and self:Now() >= closes then
			closes = nil
			wrong("the game closed in the middle")
			local away = rng:Int(5, 40)
			self.player = self.h:Rejoin(self.player, away)
			self.start += away -- time away is not time played
			self.h:Advance(1)
		end
	end
end

function Clumsy.report(bot: any): string
	local list = {}
	for what, n in bot.clumsy do
		table.insert(list, string.format("%s %d", what, n))
	end
	table.sort(list)
	return "- Done wrong: " .. table.concat(list, ", ")
end

return Clumsy
