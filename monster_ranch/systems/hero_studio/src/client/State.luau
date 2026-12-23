--[[
	State: what is being tried on. Everything Live; the screen, the room and the little pictures only read it.

		local state = State.new(ctx)
		state.Look()                the look in the mirror, borrowed pieces included
		state.Page  state.Slot  state.Paint  state.Filter    where the child is
		state.Locks()               { [page] = true }: what the dice leave alone
		state:Put(path)             on, or off again when she wears it and may do without
		state:Colour(part, n)       state:Palette(parts, row)       state:Dice()      state:Undo()     state:Set(set)
		state:Owns(path)            Live-aware        state:Borrowed() -> { row }     what she only tries on
		state:Wear(n)               the outfit of hanger n; an empty hanger takes what she wears now. Tells the server
		state:Read(code) -> ok      tries on the look of a code
		state:Keep()                what she wears goes to its hanger on the server, if it is another than before
		state:Near(path)            Live-aware
		state:Code()                the look as it will be kept: without what is borrowed
		state.Changed               signal (what, row?): "put" "off" "colour" "dice" "undo" "set" "wear"
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)
local Signal = require(ReplicatedStorage.Packages.Signal)
local shared = ReplicatedStorage.Systems.HeroStudio
local Config = require(shared.Config)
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
		On = Live.Value(peek(save).on),
		Page = Live.Value("outfit"),
		Slot = Live.Value("top"),
		Paint = Live.Value(nil :: string?),
		Filter = Live.Value("all"),
		Locks = Live.Value({}),
		Depth = Live.Value(0),
		Changed = Signal.new(),
		undo = {},
		chance = Random.new(),
	}, State)
	return self
end

function State:_set(look: any, what: string, row: any?)
	table.insert(self.undo, peek(self.Look))
	if #self.undo > Config.UNDO then
		table.remove(self.undo, 1)
	end
	self.Depth(#self.undo)
	self.Look(look)
	self.Changed:Fire(what, row)
end

function State:Owns(path: string): boolean
	return Rules.owns(self.Save(), path)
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
	if look.wear[row.slot] == row.id then
		if slot.must or slot.kind == "face" and #Rows.Slot[row.slot] == 1 then
			self.Changed:Fire("keep", row)
			return
		end
		look.wear[row.slot] = nil
		self:_set(look, "off", row)
	else
		look.wear[row.slot] = row.id
		self.last = path
		self:_set(look, "put", row)
	end
end

function State:Colour(part: string, place: number)
	local look = Look.copy(peek(self.Look))
	if look[part] ~= place then
		look[part] = place
		self:_set(look, "colour")
	end
end

function State:Palette(parts: { string }, ready: any)
	local look = Look.copy(peek(self.Look))
	for _, part in parts do
		look[part] = ready[part]
	end
	self:_set(look, "colour")
end

function State:Set(set: string)
	local look = Look.copy(peek(self.Look))
	for _, row in Rows.Set[set] or {} do
		look.wear[row.slot] = row.id
	end
	self:_set(look, "set")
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
	local look = table.remove(self.undo)
	if look then
		self.Depth(#self.undo)
		self.Look(look)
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
	return Rules.near(self.Save(), path, if decor then decor:Hearts() else 0, highest)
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
	return Look.code((Look.clean(peek(self.Look), Rules.can(peek(self.Save)))))
end

return State
