--[[
	Plush: what Baron Most did in the Plush Land, put right by one player (design/wild/lands/plush.md 6). He pulled a red thread out of the
	quilt and wound a ball as large as a hill; the cat has it, and where the thread was there is a hole. A hole cannot be made small, it has
	to be sewn. She takes the end and gallops: the cat comes after it below the quilt and pushes the ball before her. Three times the paw
	shoots out of a tear; whoever is a kitten then, over her it claps shut upon nothing. At the hole she fetches a needle from the tailor,
	rides a star around six posts, and pulls it tight: as a horse, as a house, and at last as a hill, with the Big out of the ball. All
	of it goes into the seam. What stays: a small thing of hers is sewn into the patch, the needle holds a rope to swing on (Swings), and a
	loop of the thread opens the patch: one slides into the lining below the quilt (system plush). (The page has a race of four pulls with friends; alone, the fourth would be nobody's.)

		The story of the land: done.tear1 to .tear3; 1 = the ball lies at the hole; done.needle, .seam1 to .seam6; 2 = the star is sewn;
		done.pull1, .pull2; 3 = it is shut; done.keep_<line> = whose picture is sewn in: who led when it was.

		local plush = Plush.new(shelf)              shelf = { ctx, Story, Big, Mount, Purse }
		plush:Do(player, id) -> boolean             thread, needle, pull, ball, slide, swing
		plush:Step(player, now)                     twice a second: tears, posts, the hole
	Event Thread { what, n }: "held", "up" (the paw, at tear n), "miss", "catch", "post" (the thread hangs on post n), "plip",
	"spilt" (she has been out of the land for longer than AWAY: it has slipped out of her hand),
	"slide" (the patch opens; a moment later she is below it)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Story.Config)
local Rules = require(ReplicatedStorage.Systems.Story.Rules)
local Swings = require(script.Parent.Swings)

local LAND = "plush"
local BALL, STAR = "s_ball", "s_star"
local C = Config.PLUSH
local AWAY = 8 -- seconds: a step over the border and back is nothing
local FALLS = 0.9 -- seconds between the hop into the patch and the lining

local Plush = {}
Plush.__index = Plush

function Plush.new(shelf: any): any
	local self = setmetatable({ shelf = shelf, players = {}, slides = {} }, Plush) :: any
	local function may(player: any): boolean
		local land = shelf.Story:Land(player, LAND)
		return land.step == 2 and land.done.pull2 == true
	end
	shelf.Purse:Add(BALL, { x = C.BALL.x, z = C.BALL.z, natural = 3, may = may })
	-- She pulls at the loop, and that hangs beyond the rim of the hole.
	local far = math.sqrt((C.LOOP.x - C.HOLE.x) ^ 2 + (C.LOOP.z - C.HOLE.z) ^ 2) + C.LOOP.r
	shelf.Purse:Add(STAR, { x = C.HOLE.x, z = C.HOLE.z, natural = 0, may = may, reach = far })
	shelf.ctx.Bus:Subscribe("Big.Sized", function(player, what)
		if player and what.key == STAR and what.size == 3 and may(player) then
			shelf.Story:Turn(player, LAND, 3)
			shelf.Purse:Keep(player, BALL, STAR)
			self:_keeps(player)
		end
	end)
	return self
end

function Plush:_size(player: any): number
	local key = self.shelf.Mount:Lead(player)
	return if key then self.shelf.Big:Size(key) else 0
end

-- Who leads her now is sewn into the patch, for good. Whoever had done it before there was such a thing gets it at the next visit.
function Plush:_keeps(player: any)
	local shelf = self.shelf
	for name in shelf.Story:Land(player, LAND).done do
		if string.sub(name, 1, 5) == "keep_" then
			return
		end
	end
	local key = shelf.Mount:Lead(player)
	local _, id = nil, nil
	if key then
		_, id = shelf.Friends:Of(key)
	end
	local friend = id and shelf.Friends:Get(player, id)
	if friend then
		shelf.Story:Turn(player, LAND, 3, "keep_" .. friend.line)
	end
end

function Plush:_slides(player: any): boolean
	local shelf = self.shelf
	local below = shelf.ctx:GetSystem("Plush")
	if not below or self.slides[player] or self:_size(player) > 1 then -- a house would burst out again at once
		return false
	end
	self.slides[player] = shelf.ctx:Exact() + FALLS
	self:_tell(player, "slide")
	return true
end

function Plush:_tell(player: any, what: string, n: number?)
	self.shelf.ctx.Net:Fire(player, "Thread", { what = what, n = n or 0 })
end

-- The tear that comes next, 4 = all three lie behind her.
function Plush:_tear(done: { [string]: boolean }): number
	for n in C.TEARS do
		if not done["tear" .. n] then
			return n
		end
	end
	return #C.TEARS + 1
end

function Plush:_row(player: any): any
	local row = self.players[player]
	if not row then
		row = { tries = 0 }
		self.players[player] = row
	end
	return row
end

function Plush:Do(player: any, id: string): boolean
	local shelf = self.shelf
	local Story, Mount = shelf.Story, shelf.Mount
	local land = Story:Land(player, LAND)
	local step, done = land.step, land.done
	local function near(at: any): boolean
		return Mount:Near(player, at.x, at.z, at.r)
	end
	if id == "thread" then
		local row = self:_row(player)
		-- The end lies where the cat caught it, or still where she had it from the beginning.
		local at = Rules.loose(self:_tear(done), row.caught)
		if step > 0 or row.held or not near(at) then
			return false
		end
		row.held, row.caught = true, nil
		self:_tell(player, "held")
		return true
	elseif id == "needle" then
		return step == 1 and near(C.NEEDLE) and Story:Turn(player, LAND, 1, "needle") ~= false
	elseif id == "swing" then
		return Swings.lend(shelf, player, LAND)
	elseif id == "slide" then
		return step >= 3 and near(C.SLIDE) and self:_slides(player)
	elseif step ~= 2 then
		return false
	elseif id == "ball" then
		return done.pull2 == true and near(C.BALL) and shelf.Purse:Take(player, BALL)
	elseif id == "pull" and near(C.LOOP) then
		local n = if not done.pull1 then 1 elseif not done.pull2 then 2 else 3
		if self:_size(player) ~= n then
			return false
		elseif n == 3 then
			return shelf.Purse:Pour(player, STAR)
		end
		return Story:Turn(player, LAND, 2, "pull" .. n) ~= false
	end
	return false
end

-- The thread is in her hand: the paw waits below the next tear.
function Plush:_chased(player: any, row: any, done: any, from: any, at: any, now: number)
	local n = self:_tear(done)
	local tear = C.TEARS[n]
	if not tear then
		if Rules.passes(from, at, C.HOLE, C.HOLE.r) then
			row.held = nil
			self.shelf.Story:Turn(player, LAND, 1)
		end
	elseif not row.claps then
		if Rules.passes(from, at, tear, tear.r) then
			-- Whoever was too slow twice gets more time: nobody stays here for ever.
			row.claps = now + math.min(C.CLAP.most, C.CLAP.first + C.CLAP.more * row.tries)
			self:_tell(player, "up", n)
		end
	elseif now >= row.claps then
		row.claps = nil
		if self:_size(player) == 0 and Rules.passes(at, at, tear, C.CLAP.reach) then
			row.tries = 0
			self.shelf.Story:Turn(player, LAND, 0, "tear" .. n)
			self:_tell(player, "miss", n)
		else
			row.tries += 1
			row.held, row.caught = nil, n
			self:_tell(player, "catch", n)
		end
	end
end

function Plush:_sews(player: any, row: any, done: any, from: any, at: any)
	for n, post in C.POSTS do
		if n ~= row.post and Rules.passes(from, at, post, C.STITCH) then
			local seam = row.post and Rules.seam(row.post, n)
			local wrong = row.post ~= nil and not seam
			row.post = n
			if seam and not done["seam" .. seam] then
				self.shelf.Story:Turn(player, LAND, 1, "seam" .. seam)
			end
			self:_tell(player, if wrong then "plip" else "post", n)
			break
		end
	end
	done = self.shelf.Story:Land(player, LAND).done
	for n in C.POSTS do
		if not done["seam" .. n] then
			return
		end
	end
	self.shelf.Story:Turn(player, LAND, 2)
end

function Plush:Step(player: any, now: number)
	local shelf = self.shelf
	local at = shelf.Mount:Where(player)
	if self.slides[player] and now >= self.slides[player] then
		self.slides[player] = nil
		local below = shelf.ctx:GetSystem("Plush")
		if below and at and at.land == LAND then
			below:Under(player)
		end
		return
	end
	if not at or at.land ~= LAND or not shelf.Story:Did(player, "mama") then
		local row = self.players[player]
		if row then
			row.at, row.away = nil, row.away or now
			if now - row.away >= AWAY then
				self.players[player] = nil
				self:_tell(player, "spilt")
			end
		end
		return
	end
	local land = shelf.Story:Land(player, LAND)
	if land.step > 1 then
		self.players[player] = nil
		if land.step >= 3 then
			self:_keeps(player)
		end
		return
	end
	local row = self:_row(player)
	local from = row.at or at
	row.at, row.away = { x = at.x, z = at.z }, nil
	if land.step == 0 and row.held then
		self:_chased(player, row, land.done, from, row.at, now)
	elseif land.step == 1 and land.done.needle then
		self:_sews(player, row, land.done, from, row.at)
	end
end

function Plush:Gone(player: any)
	self.players[player], self.slides[player] = nil, nil
end

return Plush
