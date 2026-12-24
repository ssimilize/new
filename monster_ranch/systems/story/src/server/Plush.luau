--[[
	Plush: what Baron Most did in the Plush Land, put right by one player (design/wild/lands/plush.md 6). He pulled a red thread out of the
	quilt and wound a ball as large as a hill; the cat has it, and where the thread was there is a hole. A hole cannot be made small, it has
	to be sewn. She takes the end and gallops: the cat comes after it below the quilt and pushes the ball before her. Three times the paw
	shoots out of a tear; whoever is a kitten then, over her it claps shut upon nothing. At the hole she fetches a needle from the tailor,
	rides a star around six posts, and pulls it tight: as a horse, as a house, and at last as a hill, with the Big out of the ball. All
	of it goes into the seam. (The page has a race of four pulls with friends; alone, the fourth would be nobody's.)

		The story of the land: done.tear1 to .tear3; 1 = the ball lies at the hole; done.needle, .seam1 to .seam6; 2 = the star is sewn;
		done.pull1, .pull2; 3 = it is shut.

		local plush = Plush.new(shelf)              shelf = { ctx, Story, Big, Mount, Purse }
		plush:Do(player, id) -> boolean             thread, needle, pull, ball
		plush:Step(player, now)                     twice a second: tears, posts, the hole
	Event Thread { what, n }: "held", "up" (the paw, at tear n), "miss", "catch", "post" (the thread hangs on post n), "plip"
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Story.Config)
local Rules = require(ReplicatedStorage.Systems.Story.Rules)

local LAND = "plush"
local BALL, STAR = "s_ball", "s_star"
local C = Config.PLUSH

local Plush = {}
Plush.__index = Plush

function Plush.new(shelf: any): any
	local self = setmetatable({ shelf = shelf, players = {} }, Plush) :: any
	local function may(player: any): boolean
		local land = shelf.Story:Land(player, LAND)
		return land.step == 2 and land.done.pull2 == true
	end
	shelf.Purse:Add(BALL, { x = C.BALL.x, z = C.BALL.z, natural = 3, may = may })
	shelf.Purse:Add(STAR, { x = C.HOLE.x, z = C.HOLE.z, natural = 0, may = may })
	shelf.ctx.Bus:Subscribe("Big.Sized", function(player, what)
		if player and what.key == STAR and what.size == 3 and may(player) then
			shelf.Story:Turn(player, LAND, 3)
			shelf.Purse:Keep(player, BALL, STAR)
		end
	end)
	return self
end

function Plush:_size(player: any): number
	local key = self.shelf.Mount:Lead(player)
	return if key then self.shelf.Big:Size(key) else 0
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
	elseif step ~= 2 then
		return false
	elseif id == "ball" then
		return done.pull2 == true and near(C.BALL) and shelf.Big:SetSize(player, BALL, 0, true) == true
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
	if not at or at.land ~= LAND or not shelf.Story:Did(player, "mama") then
		self.players[player] = nil
		return
	end
	local land = shelf.Story:Land(player, LAND)
	if land.step > 1 then
		self.players[player] = nil
		return
	end
	local row = self:_row(player)
	local from = row.at or at
	row.at = { x = at.x, z = at.z }
	if land.step == 0 and row.held then
		self:_chased(player, row, land.done, from, row.at, now)
	elseif land.step == 1 and land.done.needle then
		self:_sews(player, row, land.done, from, row.at)
	end
end

function Plush:Gone(player: any)
	self.players[player] = nil
end

return Plush
