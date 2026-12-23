--[[
	Play: pets go to the things by themselves; that is what they were bought for. Small ones run there and play, now and then a
	giant leaps over the fence, flattens something and is very proud.

		local play = Play.new(ctx, troupe)
		play:Step(dt)            play:Welcome(piece)     something new stands there: the nearest two come running
		play:Send(line, piece) -> boolean                she goes there now
]]

local Ranch = require(game:GetService("ReplicatedStorage").Content.Ranch)

local Play = {}
Play.__index = Play

local ODD = 9 -- taller than this she is too big for the seat, and plays like a giant
local TALLEST = 46 -- bigger ones would cover the whole ranch
local MOST = { 2, 3, 4 } -- at the same time, by Prefs.Quality

function Play.new(ctx: any, troupe: any)
	return setmetatable({
		ctx = ctx,
		troupe = troupe,
		random = Random.new(),
		next = 3,
		giant = 25,
		clock = 0,
		taken = {},
	}, Play)
end

local function free(self: any, piece: any): boolean
	return not piece.gone
		and not piece.held
		and not self.taken[piece]
		and piece.busy <= piece.clock
		and not (self.troupe.player.ride and self.troupe.player.piece == piece)
end

-- She is there: play, and go home when it is over.
function Play:_begin(guest: any, piece: any)
	local cast = self.troupe.cast
	guest.piece = piece
	guest:Turn(piece.At.Position)
	if piece:Touch(guest, if guest.Studs > ODD then "giant" else "pet") then
		local left = math.max(2.2, piece.busy - piece.clock)
		guest.Till = cast.time + left + 0.8
	else
		-- Somebody was faster: she waits, and has a look.
		guest:Do("sit", 2)
		guest.Till = cast.time + 2
	end
end

function Play:Send(line: string, piece: any): boolean
	local cast = self.troupe.cast
	local guest = cast:Take(line, 14, function()
		self.taken[piece] = nil
	end)
	if not guest then
		return false
	end
	self.taken[piece] = guest
	local body = guest.Body
	local from = body.place.Position
	local way = (from - piece.At.Position) * Vector3.new(1, 0, 1)
	local side = if way.Magnitude > 0.5 then way.Unit else Vector3.zAxis
	local edge = piece.At.Position + side * (piece.Size + math.min(3, body.height * 0.4))
	if way.Magnitude < piece.Size + 5 then
		self:_begin(guest, piece)
		return true
	end
	body:WalkTo(edge, { speed = "run", face = piece.At.Position }):Then(function(handle)
		if handle.Cut or guest.gone or piece.gone then
			return
		end
		self:_begin(guest, piece)
	end)
	return true
end

-- Over the fence, onto it, home again.
function Play:Stomp(line: string, piece: any): boolean
	local me = self.troupe.me()
	local body = self.troupe.cast:Bodies()[line]
	if not body or body.height > TALLEST then
		return false
	end
	if me and ((me - piece.At.Position) * Vector3.new(1, 0, 1)).Magnitude < body.height * 0.55 + 4 then
		return false -- never onto somebody's head
	end
	local guest = self.troupe.cast:Take(line, 9, function()
		self.taken[piece] = nil
	end)
	if not guest then
		return false
	end
	self.taken[piece] = guest
	guest:Turn(piece.At.Position)
	body:Do("jump", {
		to = piece.At.Position,
		height = math.max(12, body.height * 0.6),
		seconds = 1.2,
	}):Then(function(handle)
		if handle.Cut or guest.gone or piece.gone then
			return
		end
		guest.piece = piece
		piece:Touch(guest, "giant")
		self.ctx.Critters.Thump(piece.At.Position, math.min(1, body.height / 30))
		guest.Till = self.troupe.cast.time + 3
	end)
	return true
end

function Play:Welcome(piece: any)
	for _, line in self.troupe.cast:Near(piece.At.Position, 90, 2) do
		self.taken[piece] = nil
		self:Send(line, piece)
	end
end

local function pick(self: any, at: Vector3, far: number): any
	local list = {}
	for _, piece in self.troupe.pieces do
		if free(self, piece) and (piece.At.Position - at).Magnitude < far then
			table.insert(list, piece)
		end
	end
	return if #list > 0 then list[self.random:NextInteger(1, #list)] else nil
end

function Play:Step(dt: number)
	local troupe = self.troupe
	if troupe.quiet or troupe.away() or not next(troupe.pieces) then
		return
	end
	self.next -= dt
	self.giant -= dt
	if self.next <= 0 then
		self.next = self.random:NextNumber(4, 8)
		if troupe.cast:Count() < MOST[self.ctx.Prefs.Quality()] then
			local lines = troupe.cast:Near(troupe.plot.Position, 80, 99)
			if #lines > 0 then
				local line = lines[self.random:NextInteger(1, #lines)]
				local piece = pick(self, troupe.cast:Bodies()[line].place.Position, 70)
				if piece then
					self:Send(line, piece)
				end
			end
		end
	end
	if self.giant <= 0 then
		self.giant = self.random:NextNumber(35, 60)
		local back = (troupe.plot * CFrame.new(Ranch.BACK)).Position
		local lines = troupe.cast:Near(back, 90, 99, true)
		local piece = pick(self, troupe.plot.Position, 80)
		if #lines > 0 and piece then
			self:Stomp(lines[self.random:NextInteger(1, #lines)], piece)
		end
	end
end

return Play
