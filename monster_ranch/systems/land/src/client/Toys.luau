--[[
	Toys: a toy out there (a swing under a cloud, a piano, a chest with a duck in it) does what the same toy does on a ranch: its act
	(systems/decor, Acts) plays when she walks into it, carries her, throws her, or is stamped flat when she is a giant. An eight-year-old
	stood before the swing for nine seconds and it never took her (previews/reports/eyes_fourth.md).

	Only the few beside her are alive: a Piece (decor/World/Piece) stands there then instead of what Stream has put down, part for part in the
	same place; when she goes, it goes back. The twelve golden kinds have an act of their own (client/Golden) and are none of these. What
	happens is only on this phone, as on a ranch; that it carries her everybody sees.

		Toys.new(ctx, stream) -> toys
		toys:Shown(one)  toys:Hidden(one)  toys:Changed(one)     Stream says so: one = { row, at, factor, gone, laid }
		toys:Touch(key) -> boolean     a finger on one of a land: it plays, alone, from afar as well
		toys:Step(dt, beat)          toys:Count() -> all, awake          toys:Destroy()
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Decor = require(ReplicatedStorage.Content.Decor)
local Piece = require(ReplicatedStorage.Systems.Decor.World.Piece)
local Twelve = require(ReplicatedStorage.Systems.Land.Twelve)

local WAKE, SLEEP = 14, 26 -- studs from its rim
local MOST = 3 -- alive at once
local AGAIN = 4 -- seconds before the same toy answers the same feet
local LOOK = 0.1
local GIANT = 20 -- so tall she is for a toy that she stamps on it, in the size the toy was made in
local HEAR = 130
local GOLD = Color3.fromRGB(255, 241, 190)

local Toys = {}
Toys.__index = Toys

local books: { [string]: any } = {}
local function act(id: string): any
	local toy = Decor.ById[id]
	if books[toy.world] == nil then
		local module = ReplicatedStorage.Systems.Decor.Acts:FindFirstChild(toy.world)
		books[toy.world] = if module then require(module) :: any else {}
	end
	return books[toy.world][string.sub(id, #toy.world + 2)]
end

function Toys.new(ctx: any, stream: any): any
	local folder = Instance.new("Folder")
	folder.Name = "Toys"
	folder.Parent = workspace
	local self = setmetatable({
		ctx = ctx,
		folder = folder,
		act = act,
		_stream = stream,
		_all = {}, -- [one] = { one, id, size, piece, inside, since }
		_awake = 0,
		_timers = {},
		_look = 0,
		_parts = {},
		_places = {},
		clock = 0,
	}, Toys)
	self:_stage()
	return self
end

-- What the acts may ask for: the same as on a ranch (home, World/Yard), but nobody lives here who could come and play along.
function Toys:_stage()
	local ctx = self.ctx
	local function mount(): any
		return ctx:Get("Mount")
	end
	function self.away(): boolean
		local Mount = mount()
		local why = Mount and Mount:Busy()
		return Mount == nil or ctx.UI.Hud.Now() ~= "ranch" or (why ~= nil and why ~= "home")
	end
	function self.me(): Vector3?
		return if self.away() then nil else mount():Place().Position
	end
	function self.much(): number
		return if ctx.Prefs.Motion() then 1 else 0.3
	end
	function self.near(piece: any): boolean
		return self._at ~= nil and (piece.At.Position - self._at).Magnitude < HEAR
	end
	local function wardrobe(name: string, ...: any)
		local Wardrobe = ctx:Get("Wardrobe")
		if Wardrobe and Wardrobe[name] then
			Wardrobe[name](Wardrobe, ...)
		end
	end
	function self.pose(what: string?, seconds: number?)
		wardrobe("Act", what, seconds)
	end
	function self.wear(recipe: string, seconds: number)
		wardrobe("Try", recipe, seconds)
	end
	function self.head(scale: number, seconds: number)
		wardrobe("Head", scale, seconds)
	end
	function self.say(text: string, where: any, options: any?)
		local o = options or {}
		local long = o.long or #text > 12
		ctx.Stage.Fx:Pop(if tonumber(text) then text else ctx.UI.Say(text), where, {
			colour = o.colour or GOLD,
			size = if long then 1 else 1.4,
			life = if long then 2.2 else 1.2,
		})
	end
	function self.later(seconds: number, fn: () -> ())
		table.insert(self._timers, { at = self.clock + seconds, fn = fn })
	end
	function self.played() end
	function self.gather(): number
		return 0
	end
	function self.star(piece: any, far: number): Vector3?
		local at = self.me()
		return if at and (at - piece.At.Position).Magnitude < far then at else nil
	end
	function self.time(): any
		return os.date("*t")
	end
end

-- ─── Which of them there are ─────────────────────────────────────────────────────────

function Toys:Shown(one: any)
	local row = one.row
	if row.on or row.toy or row.pitch or row.roll or row.float or row.colour or self._all[one] then
		return
	end
	local world, name = string.match(row.recipe, "^(%l+)/decor_([%w_]+)$")
	local id = world and world .. "_" .. name
	local toy = id and Decor.ById[id]
	if not toy or toy.parts[1][1] ~= name or Twelve.has(row.recipe) or not act(id) then
		return
	end
	self._all[one] = { one = one, id = id, row = toy, since = -99 }
end

function Toys:Hidden(one: any)
	local toy = self._all[one]
	if toy and not toy.piece then -- else it has only made room for its living double
		self._all[one] = nil
	end
end

-- It has another size, is in somebody's pocket, or stands somewhere else for a story: a shell in which somebody sleeps does not snap.
function Toys:Changed(one: any)
	local toy = self._all[one]
	if not toy or not toy.piece then
		return
	elseif one.gone or self._stream:Laid(one.row) then
		self:_rest(toy)
	else
		toy.piece:Resize(one.row.scale * one.factor)
	end
end

function Toys:_wake(toy: any)
	local one = toy.one
	local scale, body = one.row.scale * one.factor, toy.row.parts[1]
	-- What Stream places is its first part; a piece stands around the spot of the whole.
	local at = one.at * CFrame.new(Vector3.new(-(body[2] or 0), -(body[3] or 0), -(body[4] or 0)) * scale)
	toy.piece = Piece.new(self, toy.id, at, { scale = scale })
	toy.inside = true -- whoever stands in it already has not walked into it
	self._awake += 1
	self._stream:Lend(one.row, toy.piece.order[1].thing)
end

function Toys:_rest(toy: any)
	local piece = toy.piece
	if self.player and self.player.piece == piece then
		self.player:Free()
		self.player.piece = nil
	end
	toy.piece = nil
	self._awake -= 1
	self._stream:Lend(toy.one.row, nil)
	piece:Destroy()
end

-- Nobody is carried or thrown by it.
local nobody = {
	__index = function()
		return function() end
	end,
}

function Toys:Touch(key: string): boolean
	if self.away() then
		return false
	end
	for one, toy in self._all do
		if one.row.key == key then
			if not toy.piece then
				if not one.thing or one.swing or self._awake > MOST or self._stream:Laid(one.row) then
					return false
				end
				self:_wake(toy)
			end
			local piece = toy.piece
			if piece.busy <= piece.clock then
				piece:Touch(
					setmetatable({ Kind = "nobody", tall = 8, Studs = 8, close = true }, nobody),
					"tap"
				)
			end
			return true
		end
	end
	return false
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

-- Studs from her to the rim of the toy, and how tall she is.
local function far(self: any, toy: any, at: Vector3): number
	local one = toy.one
	local p = one.at.Position
	return math.sqrt((p.X - at.X) ^ 2 + (p.Z - at.Z) ^ 2)
		- toy.row.size * one.row.scale * one.factor
		- self._tall * 0.25
end

function Toys:_watch(at: Vector3)
	local best, nearest = WAKE, nil
	for one, toy in self._all do
		local away = far(self, toy, at)
		local piece = toy.piece
		if not piece then
			if away < best and one.thing and not one.swing and not self._stream:Laid(one.row) then
				best, nearest = away, toy
			end
		elseif away > SLEEP and not piece:Playing() and not piece.all.awake then
			self:_rest(toy)
		else
			local foot = piece.At.Position.Y
			if toy.inside then
				toy.inside = away < 4
			elseif
				away < 0.5
				and at.Y > foot - 1
				and at.Y < foot + toy.row.size * piece.Scale * 2 + self._tall + 6
				and not self.player.ride
				and self.clock - toy.since > AGAIN
			then
				toy.inside, toy.since = true, self.clock
				self.player.tall = self._tall
				piece:Touch(self.player, if self._tall / piece.Scale >= GIANT then "giant" else "touch")
			end
		end
	end
	if nearest and self._awake < MOST then
		self:_wake(nearest)
		-- She has come just now: the first step into it counts, unless she came down in the middle of it.
		nearest.inside = best < -1
	end
end

function Toys:Step(dt: number, beat: number)
	self.clock += dt
	local index = 1
	while index <= #self._timers do
		if self._timers[index].at <= self.clock then
			table.remove(self._timers, index).fn()
		else
			index += 1
		end
	end
	local Mount = self.ctx:Get("Mount")
	if not Mount or not Mount.Place then
		return
	end
	if not self.player then -- how she is thrown and carried is the same as at home
		local Home = Players.LocalPlayer.PlayerScripts.Systems:FindFirstChild("Home")
		if not Home then
			return
		end
		self.player = require(Home.World.Me).new(self)
	end
	self._look -= dt
	if self._look <= 0 then
		self._look = LOOK
		self._at = Mount:Place().Position
		self._tall = Big.SIZES[Mount:Size() + 1].studs
		if not self.away() then
			self:_watch(self._at)
		end
	end
	if self._awake > 0 then
		local parts, places = self._parts, self._places
		table.clear(parts)
		table.clear(places)
		for _, toy in self._all do
			if toy.piece then
				toy.piece:Step(math.min(dt, 0.1), beat, parts, places)
			end
		end
		if #parts > 0 then
			workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end
end

function Toys:Count(): (number, number)
	local all = 0
	for _ in self._all do
		all += 1
	end
	return all, self._awake
end

function Toys:Destroy()
	for _, toy in table.clone(self._all) do
		if toy.piece then
			self:_rest(toy)
		end
	end
	self.folder:Destroy()
	table.clear(self._all)
end

return Toys
