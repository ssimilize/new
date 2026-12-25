--[[
	Lamp, server: way 14. At home stands one lamp more than she has put up. When somebody grows to a house in the middle of the yard the ground
	shakes, everything she has built hops, and one of them holds on to the ground with both hands.

	Save      lamp = false | { recipe, x, z, turn, size, day, shakes }        the one too many, in the frame of the ranch (Home.pieces)
	Told      shake { shakes }              it holds on for a while (Config.LAMP.clings)
	          mine { line, stuff }          tapped: it lets go
	Only her own phone draws it: it is not in the plan of the ranch, so nobody can move it, pocket it or lose anything by it.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Config = require(ReplicatedStorage.Systems.Odd.Config)

local WAY = "extraLamp"
local LAMP = Config.LAMP
local EDGE = 42 -- studs from the middle, on each side
local AWAY = 110 -- studs from her ranch: she does not see it being put there

local Lamp = {}
Lamp.__index = Lamp

function Lamp.new(shelf: any): any
	local self = setmetatable({ shelf = shelf, clings = {} }, Lamp) :: any
	shelf.ctx.Net:Handle("Tap", function(player)
		return self:_tap(player)
	end)
	return self
end

function Lamp:_home(): any
	return self.shelf.ctx:GetSystem("Home")
end

local function count(pieces: any): number
	local n = 0
	for _ in pieces do
		n += 1
	end
	return n
end

-- ─── One more ────────────────────────────────────────────────────────────────────────

-- The kind she has most of, and where one more of it would not be noticed.
function Lamp:_plan(player: any): any
	local Things = require(ReplicatedStorage.Systems.Home.Things) :: any
	local pieces = self:_home():Pieces(player)
	local kinds, best = {}, nil
	for slot, piece in pieces do
		if not piece.on and Things.get(piece.recipe) and Things.get(piece.recipe).kind ~= "work" then
			local list = kinds[piece.recipe] or {}
			kinds[piece.recipe] = list
			table.insert(list, slot)
			local n = #list
			if not best or n > #kinds[best] or n == #kinds[best] and piece.recipe < best then
				best = piece.recipe
			end
		end
	end
	if not best then
		return nil
	end
	table.sort(kinds[best])
	local thing = Things.get(best)
	local rng = self.shelf.ctx.Rng
	for try = 1, 60 do
		local like = pieces[kinds[best][try % #kinds[best] + 1]]
		local size = like.size or thing.natural
		local wide = Things.wide(thing, size)
		local a, d = rng:Next() * 2 * math.pi, wide * 2 + 2 + rng:Next() * 14
		local x, z = math.round(like.x + math.sin(a) * d), math.round(like.z + math.cos(a) * d)
		local good = math.abs(x) <= EDGE and math.abs(z) <= EDGE - 8
		for _, piece in if good then pieces else {} do
			local other = Things.get(piece.recipe)
			if other and not piece.on then
				local room = wide + Things.wide(other, piece.size or other.natural) + 0.5
				good = good and (piece.x - x) ^ 2 + (piece.z - z) ^ 2 > room * room
			end
		end
		if good then
			return { recipe = best, x = x, z = z, turn = like.turn or 0, size = size }
		end
	end
	return nil
end

function Lamp:Begin(player: any): boolean
	local Home = self:_home()
	if not Home or not Home:Site(player) then
		return false
	end
	local plan = self:_plan(player)
	if not plan then
		return false
	end
	local ctx = self.shelf.ctx
	plan.day, plan.shakes = Calendar.day(ctx:Now()), 0
	ctx:Section(player).lamp = plan
	ctx:Dirty(player, "lamp")
	self.clings[player] = nil
	return true
end

function Lamp:Now(player: any): any
	return self.shelf.ctx:Section(player).lamp or nil
end

function Lamp:Look(_: number, player: any)
	local shelf, Home = self.shelf, self:_home()
	if not Home or not Home:Site(player) or Home:Busy(player) then
		return
	end
	local lamp = shelf.ctx:Section(player).lamp
	if lamp and (lamp.day == Calendar.day(shelf.ctx:Now()) or lamp.shakes > 0) then
		return
	end
	local x, z = Home:Spot(player, 0, 0)
	if shelf.Mount:Near(player, x, z, AWAY) then
		return
	end
	if lamp or shelf.Capped(player, WAY) or count(Home:Pieces(player)) >= LAMP.pieces then
		self:Begin(player)
	end
end

-- Its cap hangs over the middle of her ranch: which one it is she has to find out.
function Lamp:Where(player: any, land: string?): any
	local Home = self:_home()
	if not Home or not Home:Site(player) or count(Home:Pieces(player)) < LAMP.same then
		return nil
	end
	local x, z = Home:Spot(player, 0, 0)
	return if x and (not land or self.shelf.Land:At(x, z) == land) then { x = x, z = z } else nil
end

-- ─── It holds on ─────────────────────────────────────────────────────────────────────

-- Whoever grows in the middle of a yard shakes it, the owner or a guest.
function Lamp:Sized(player: any, size: number, was: number)
	local shelf, Home = self.shelf, self:_home()
	local body = Home and size >= LAMP.shake and size > was and shelf.Body(player)
	local owner = body and Home:Owner(body.x, body.z)
	local save = owner and shelf.ctx:Section(owner)
	if not save or not save.lamp then
		return
	end
	local x, z = Home:Spot(owner, 0, 0)
	if (body.x - x) ^ 2 + (body.z - z) ^ 2 > LAMP.middle ^ 2 then
		return
	end
	save.lamp.shakes = math.min(save.lamp.shakes + 1, 99)
	shelf.ctx:Dirty(owner, "lamp", "shakes")
	self.clings[owner] = shelf.ctx:Exact() + LAMP.clings
	shelf.ctx.Net:Fire(owner, "Told", { way = WAY, what = "shake", shakes = save.lamp.shakes })
end

function Lamp:_tap(player: any): any
	local shelf, Home = self.shelf, self:_home()
	local ctx = shelf.ctx
	local lamp, at = ctx:Section(player).lamp, shelf.Mount:Where(player)
	if not Home or not lamp or not at then
		ctx:Fail("Nobody is there.")
	end
	local x, z = Home:Spot(player, lamp.x, lamp.z)
	local lead = shelf.Mount:Lead(player)
	local tall = if lead then Big.SIZES[shelf.Big:Size(lead) + 1].studs else 0
	if
		not x
		or (at.x - x) ^ 2 + (at.z - z) ^ 2 > (LAMP.reach + tall / 2 + Big.SIZES[lamp.size + 1].studs / 2) ^ 2
	then
		ctx:Fail("Too far away.")
	end
	-- A lamp that does nothing is a lamp: it has to have been seen holding on.
	if (self.clings[player] or 0) < ctx:Exact() then
		return { right = false }
	end
	self.clings[player] = nil
	ctx:Section(player).lamp = false
	ctx:Dirty(player, "lamp")
	local who = shelf.Who(player, WAY, shelf.Land:At(at.x, at.z))
	ctx.Net:Fire(player, "Told", { way = WAY, what = "mine", line = who.line, stuff = who.stuff })
	shelf.Give(player, WAY, who, Config.EGG, LAMP.comes)
	return { right = true }
end

function Lamp:Gone(player: any)
	self.clings[player] = nil
end

return Lamp
