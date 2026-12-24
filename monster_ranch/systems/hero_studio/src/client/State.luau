--[[
	State: what is being tried on. Everything Live; the screen, the room and the little pictures only read it.

		local state = State.new(ctx)
		state.Look()                the look in the mirror, borrowed pieces included
		state.Page  state.Slot  state.Paint  state.Filter    where the child is
		state.Locks()               { [page] = true }: what the dice leave alone
		state.Only                  Live: colours go to the one piece of this slot and not to all she wears
		state:Shade(part)           Live-aware: the colour the paint shows now, of all or of the one
		state:Plain()               the piece takes the colours of all again
		state:Stuff()               Live-aware: the fabric the paint shows now, of all or of the one; nil = plain cloth
		state:Fabric(id?)           this one, or plain again when it is that already
		state:Put(path)             on, or off again when she wears it and may do without. Under what was only borrowed is hers again
		state:Colour(part, n)       state:Palette(parts, row)       state:Dice()      state:Undo()     state:Set(set)
		state:Owns(path)            Live-aware        state:Borrowed() -> { row }     what she only tries on
		state:Wear(n)               the outfit of hanger n; an empty hanger takes what she wears now. Tells the server
		state:Read(code) -> ok      tries on the look of a code
		state:Keep()                what she wears goes to its hanger on the server, if it is another than before
		state:Near(path)            Live-aware
		state:Code()                the look as it will be kept: where something is borrowed, what she had there of her own (shared/Hers)
		state:Today(row)            Live-aware: can this mirror sell it now? In the open world only what lies in the window of the shop today
		state:Hands()               Live-aware: how many the shop sells her now
		state.Changed               signal (what, row?, old?): "put" "off" "colour" "dice" "undo" "set" "wear";
		                            old = what was in that slot before
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)
local Signal = require(ReplicatedStorage.Packages.Signal)
local shared = ReplicatedStorage.Systems.HeroStudio
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Config = require(shared.Config)
local Hers = require(shared.Hers)
local Look = require(shared.Look)
local Rows = require(shared.Rows)
local Rules = require(shared.Rules)
local Slots = require(shared.Slots)

local State = {}
State.__index = State

local function peek(value: any): any
	return Live.Untrack(function()
		return value()
	end)
end

function State.new(ctx: any): any
	local save = ctx:Use("profile.HeroStudio")
	local self: any = setmetatable({
		ctx = ctx,
		Save = save,
		Look = Live.Value(Rules.look(peek(save))),
		mine = Rules.look(peek(save)), -- what is in the mirror, with her own things where it shows borrowed ones
		On = Live.Value(peek(save).on),
		Page = Live.Value("outfit"),
		Slot = Live.Value("top"),
		Paint = Live.Value(nil :: string?),
		Filter = Live.Value("all"),
		Locks = Live.Value({}),
		Only = Live.Value(false),
		Depth = Live.Value(0),
		Changed = Signal.new(),
		undo = {},
		chance = Random.new(),
	}, State)
	return self
end

function State:_set(look: any, what: string, row: any?, old: string?)
	local before = peek(self.Look)
	table.insert(self.undo, { look = before, mine = self.mine })
	if #self.undo > Config.UNDO then
		table.remove(self.undo, 1)
	end
	self.Depth(#self.undo)
	self.mine = Hers.follow(self.mine, before, look, what, Rules.can(peek(self.Save)))
	self.Look(look)
	self.Changed:Fire(what, row, old)
end

function State:Owns(path: string): boolean
	return Rules.owns(self.Save(), path)
end

-- The slot whose piece gets colours of its own, or nil when the paint is for all.
function State:_one(): string?
	local slot = self.Slot()
	local look = self.Look()
	return if self.Only()
			and Look.paints(slot)
			and look.wear[slot]
			and self.Page() == Slots.ById[slot].page
		then slot
		else nil
end

function State:Shade(part: string): number
	local look, one = self.Look(), self:_one()
	local own = one and look.paint and look.paint[one]
	return own and own[part] or look[part]
end

function State:Stuff(): string?
	local look, one = self.Look(), self:_one()
	local own = one and look.paint and look.paint[one]
	if own then
		return own.fabric
	end
	return if not one or Look.cloth(one) then look.wear.fabric else nil
end

local function own(look: any, slot: string): any
	look.paint = look.paint or {}
	if not look.paint[slot] then
		look.paint[slot] = { fabric = if Look.cloth(slot) then look.wear.fabric else nil }
		for _, part in Look.PAINT do
			look.paint[slot][part] = look[part]
		end
	end
	return look.paint[slot]
end

function State:Plain()
	local look = Look.copy(peek(self.Look))
	local slot = peek(self.Slot)
	if look.paint and look.paint[slot] then
		look.paint[slot] = nil
		look.paint = if next(look.paint) then look.paint else nil
		self:_set(look, "colour")
	end
end

function State:Fabric(id: string?)
	local one = Live.Untrack(function()
		return self:_one()
	end)
	local now = Live.Untrack(function()
		return self:Stuff()
	end)
	id = if id == now then nil else id
	if not one then
		self:Put("fabric/" .. (id or now))
		return
	end
	local look = Look.copy(peek(self.Look))
	own(look, one).fabric = id
	local row = Rows.ById["fabric/" .. (id or now)]
	self.last = row.path
	self:_set(look, if id then "put" else "off", row)
end

function State:Go(page: string)
	for _, row in Slots.PAGES do
		if row.id == page then
			self.Paint(nil)
			self.Page(page)
			for _, slot in row.slots do
				if #Rows.Slot[slot] > 0 then
					self.Slot(slot)
					break
				end
			end
		end
	end
end

function State:Put(path: string)
	local row = Rows.ById[path]
	local look = Look.copy(peek(self.Look))
	local slot = Slots.ById[row.slot]
	if look.paint then
		look.paint[row.slot] = nil -- it belonged to the piece that goes
		look.paint = if next(look.paint) then look.paint else nil
	end
	local mine = self.mine
	if look.wear[row.slot] == row.id and mine.wear[row.slot] ~= row.id then
		look.wear[row.slot] = mine.wear[row.slot]
		if mine.paint and mine.paint[row.slot] then
			look.paint = look.paint or {}
			look.paint[row.slot] = table.clone(mine.paint[row.slot])
		end
		self:_set(look, "off", row)
	elseif look.wear[row.slot] == row.id then
		if slot.must or slot.kind == "face" and #Rows.Slot[row.slot] == 1 then
			self.Changed:Fire("keep", row)
			return
		end
		look.wear[row.slot] = nil
		self:_set(look, "off", row)
	else
		local old = look.wear[row.slot]
		look.wear[row.slot] = row.id
		self.last = path
		self:_set(look, "put", row, old)
	end
end

function State:Colour(part: string, place: number)
	local look = Look.copy(peek(self.Look))
	local one = Live.Untrack(function()
		return self:_one()
	end)
	local where = if one and table.find(Look.PAINT, part) then own(look, one) else look
	if where[part] ~= place then
		where[part] = place
		self:_set(look, "colour")
	end
end

function State:Palette(parts: { string }, ready: any)
	local look = Look.copy(peek(self.Look))
	local one = Live.Untrack(function()
		return self:_one()
	end)
	if one then
		local where = own(look, one)
		for _, part in Look.PAINT do
			where[part] = ready[part]
		end
	else
		for _, part in parts do
			look[part] = ready[part]
		end
	end
	self:_set(look, "colour")
end

function State:Set(set: string)
	local look = Look.copy(peek(self.Look))
	local best = nil
	for _, row in Rows.Set[set] or {} do
		look.wear[row.slot] = row.id
		best = if not best or row.tier > best.tier then row else best
	end
	look.paint, look.wear.fabric = nil, nil -- a set is worn in the colours and the cloth it was made for
	self:_set(look, "set", best)
end

function State:Dice()
	local save = peek(self.Save)
	local chance = self.chance
	self:_set(
		Look.dice(peek(self.Look), function(a, b)
			return chance:NextInteger(a, b)
		end, peek(self.Locks), Rules.can(save)),
		"dice"
	)
end

function State:Undo()
	local one = table.remove(self.undo)
	if one then
		self.Depth(#self.undo)
		self.mine = one.mine
		self.Look(one.look)
		self.Changed:Fire("undo")
	end
end

function State:Lock(page: string)
	local locks = table.clone(peek(self.Locks))
	locks[page] = if locks[page] then nil else true
	self.Locks(locks)
end

function State:Borrowed(): { any }
	local out, look = {}, self.Look()
	for _, slot in Slots.LIST do
		local id = look.wear[slot.id]
		local path = id and slot.id .. "/" .. id
		if path and not self:Owns(path) then
			table.insert(out, Rows.ById[path])
		end
		local fabric = look.paint and look.paint[slot.id] and look.paint[slot.id].fabric
		local row = fabric and Rows.ById["fabric/" .. fabric]
		if row and not self:Owns(row.path) and not table.find(out, row) then
			table.insert(out, row)
		end
	end
	-- What was tapped last is what one wants to know about.
	table.sort(out, function(a, b)
		return a.path == self.last and b.path ~= self.last
	end)
	return out
end

function State:Near(path: string): boolean
	local decor = self.ctx:Get("Decor")
	local highest = self.ctx:Use("profile.Worlds.open")() or 1
	local day = Calendar.day(self.ctx:Now())
	return Rules.near(self.Save(), path, if decor then decor:Hearts() else 0, highest, day)
end

function State:Today(row: any): boolean
	return row.way.kind == "hearts"
		or row.way.kind == "shop"
			and table.find(Rules.offer(self.Save(), "shop", Calendar.day(self.ctx:Now())), row.path) ~= nil
end

function State:Hands(): number
	return Rules.hands(self.Save(), "shop", self.ctx:Now())
end

-- A code from a friend: pieces one does not have are borrowed, as always. False when it is none.
function State:Read(code: string): boolean
	local look = Look.read(code)
	if look then
		self:_set(look, "wear")
	end
	return look ~= nil
end

function State:Keep(leaving: boolean?)
	local save = peek(self.Save)
	local code = self:Code()
	-- (A hanger that was never written holds the hero one began with.)
	if save and (code ~= Look.code(Rules.look(save)) or leaving and not save.looks[peek(self.On)]) then
		task.spawn(function()
			self.ctx.Net:Request("Save", { outfit = peek(self.On), code = code })
		end)
	end
end

function State:Wear(n: number)
	if n == peek(self.On) then
		return
	end
	self:Keep(true)
	local save = peek(self.Save)
	local hung = save.looks[n] and Look.read(save.looks[n])
	self.On(n)
	if hung then
		self:_set(Look.clean(hung, Rules.can(save)), "wear")
		task.spawn(function()
			self.ctx.Net:Request("Wear", { outfit = n })
		end)
	else
		local code = self:Code()
		self.Changed:Fire("hang")
		task.spawn(function()
			self.ctx.Net:Request("Save", { outfit = n, code = code })
		end)
	end
	-- What was tried before belongs to another hanger.
	table.clear(self.undo)
	self.Depth(0)
end

function State:Code(): string
	return Look.code(Hers.keep(peek(self.Look), self.mine, Rules.can(peek(self.Save))))
end

return State
