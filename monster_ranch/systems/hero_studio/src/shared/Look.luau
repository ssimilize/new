--!strict
--[[
	Look: how a hero looks, as a small table and as a short code. Pure: the same on the server, on a client and in a spec.

		look = { skin, hair, tip, brow, eye, eye2, main, second, accent, metal, glow = places in Colours, wear = { [slot] = id },
		         paint = { [slot] = { main, second, accent, fabric? } } or nil: pieces with colours of their own, and of another
		         fabric than the rest }

		Look.first(n?)              a good one to begin with (three of them)
		Look.born(n)                whoever comes for the first time: thrown together by the dice of her user id, always the same
		                            and always good: colours come as palettes, clothes from what everybody has
		Look.clean(any, owns?)      -> look, dropped   whatever comes in, a whole look comes out: what is no colour, no piece or not
		                            owned (owns(path) -> boolean) gives way to what she had to begin with
		Look.code(look) -> string   13 to 26 letters, some more with colours and fabrics of its own on single pieces; the
		                            same look always gives the same code
		Look.read(code) -> look?    nil when it is no code: a letter wrong, too short, of a time to come. Spaces and lines do not count
		Look.dress(look) -> hero    for Hero.New: { colours, face, pieces, body, effects, pose, idle, go, fly, dance, fabric, paints, code }. The same table for the
		                            same look, so that two who look alike share their meshes
		Look.shape(look) -> code    the code of what is sewn and painted of her: without effects and ways to move. hero.shape is
		                            one table for all looks with the same (core/client/Hero/Make)
		Look.glitter(look) -> set?  three pieces of one set are worn: they sparkle (aura/glitter), unless she wears an aura
		Look.same(a, b)  Look.copy(look)  Look.dice(look, rng, locks, rows)
]]

local Colours = require(script.Parent.Colours)
local Config = require(script.Parent.Config)
local Numbers = require(script.Parent.Numbers)
local Rows = require(script.Parent.Rows)
local Slots = require(script.Parent.Slots)

type Any = any
export type Look = { [string]: any }

local Look = {}

local PARTS = { "skin", "hair", "tip", "brow", "eye", "eye2", "main", "second", "accent", "metal", "glow" }
local HAIR, EYES, CLOTHES =
	{ "hair", "tip", "brow" }, { "eye", "eye2" }, { "main", "second", "accent", "metal", "glow" }
local PAINT = { "main", "second", "accent" } -- what a single piece may have of its own; metal and light are one for all
Look.PARTS, Look.HAIR, Look.EYES, Look.CLOTHES, Look.PAINT = PARTS, HAIR, EYES, CLOTHES, PAINT
local MOST = 8 -- pieces with colours of their own

-- Clothes and wings can be painted one by one; hair and face have their own colours anyway.
function Look.paints(slot: string): boolean
	local row = Slots.ById[slot]
	return row ~= nil and row.kind == "wear" and (row.page == "outfit" or row.page == "back")
end

-- What is of the fabric she has chosen for all. (packages/Wear/init: CLOTHES.)
local CLOTH = {
	top = true,
	bottom = true,
	shoes = true,
	gloves = true,
	neck = true,
	hat = true,
	cape = true,
	pack = true,
}
function Look.cloth(slot: string): boolean
	return CLOTH[slot] == true
end

local function top(part: string): number
	return if part == "skin" then #Colours.SKINS else #Colours.BOX
end

-- ─── To begin with ───────────────────────────────────────────────────────────────────

local PLAIN = { eyes = true, brows = true } -- of the face, what nobody is without
local function first(slot: string): string
	return Rows.Slot[slot][1].id
end

local function begin(
	skin: number,
	hair: number,
	eyes: number,
	clothes: number,
	wear: { [string]: string }
): Look
	local out: Look = { skin = skin, wear = {} }
	for part, place in Colours.HAIR[hair] :: Any do
		out[part] = place
	end
	for part, place in Colours.EYES[eyes] :: Any do
		out[part] = place
	end
	local set: Any = Colours.CLOTHES[clothes]
	for _, part in CLOTHES do
		out[part] = set[part]
	end
	for _, slot in { "hair", "top", "bottom", "shoes", "eyes", "brows" } do
		out.wear[slot] = first(slot)
	end
	for slot, id in wear do
		out.wear[slot] = id
	end
	return out
end

local FIRST: { () -> Look } = {
	function()
		return begin(2, 1, 1, 1, { gloves = "spark" })
	end,
	function()
		return begin(4, 2, 2, 2, {})
	end,
	function()
		return begin(8, 10, 8, 4, { gloves = "spark" })
	end,
}

function Look.copy(look: Look): Look
	local out = table.clone(look)
	out.wear = table.clone(look.wear)
	if look.paint then
		local paint = {}
		for slot, colours in look.paint do
			paint[slot] = table.clone(colours)
		end
		out.paint = paint
	end
	return out
end

function Look.first(n: number?): Look
	return Look.clean(FIRST[((n or 1) - 1) % #FIRST + 1]())
end

function Look.clean(value: any, owns: ((string) -> boolean)?): (Look, { string })
	local from = if type(value) == "table" then value else {}
	local base = FIRST[1]()
	local out: Look, dropped = { wear = {} }, {}
	for _, part in PARTS do
		local n = from[part]
		local good = type(n) == "number" and n == math.floor(n) and n >= 1 and n <= top(part)
		out[part] = if good then n else base[part]
	end
	local worn = if type(from.wear) == "table" then from.wear else {}
	for _, slot in Slots.LIST do
		local id = worn[slot.id]
		if type(id) == "string" then
			local path = slot.id .. "/" .. id
			if Rows.ById[path] and (not owns or owns(path)) then
				out.wear[slot.id] = id
			else
				table.insert(dropped, path)
			end
		end
		if out.wear[slot.id] == nil and (slot.must or PLAIN[slot.id]) then
			out.wear[slot.id] = first(slot.id)
		end
	end
	local painted = if type(from.paint) == "table" then from.paint else {}
	local many, paint = 0, {}
	for _, slot in Slots.LIST do
		local own = painted[slot.id]
		if type(own) == "table" and many < MOST and out.wear[slot.id] and Look.paints(slot.id) then
			local good, colours: Any = true, {}
			for _, part in PAINT do
				local n = own[part]
				good = good and type(n) == "number" and n == math.floor(n) and n >= 1 and n <= #Colours.BOX
				colours[part] = n
			end
			if type(own.fabric) == "string" then
				local path = "fabric/" .. own.fabric
				if Rows.ById[path] and (not owns or owns(path)) then
					colours.fabric = own.fabric
				else
					table.insert(dropped, path)
				end
			end
			if good then
				many += 1
				paint[slot.id] = colours
			end
		end
	end
	out.paint = if many > 0 then paint else nil
	return out, dropped
end

-- ─── The short code ──────────────────────────────────────────────────────────────────

local LETTERS = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz0123456789+*!?="
assert(#LETTERS == 64, "one letter for six bits")
local VALUE: { [string]: number } = {}
for i = 1, 64 do
	VALUE[string.sub(LETTERS, i, i)] = i - 1
end
local VERSION = 1
local FAR = 31
local LONGEST = 140 -- letters; every slot filled with pieces that have no number is more, and nobody shares that

local function hash(text: string): number
	local h = 5381
	for i = 1, #text do
		h = (h * 33 + string.byte(text, i)) % 0x1000000
	end
	return h
end

local number: { [string]: number } = {}
local byNumber: { [string]: string } = {}
local byHash: { [string]: { [number]: string } } = {}
for slot, list in Numbers do
	for n, id in list do
		number[slot .. "/" .. id] = n
		byNumber[slot .. " " .. n] = id
	end
end
for _, row in Rows.List do
	byHash[row.slot] = byHash[row.slot] or {}
	byHash[row.slot][hash(row.id)] = row.id
end

local function writer()
	local bits: { number } = {}
	return bits,
		function(value: number, many: number)
			for i = many - 1, 0, -1 do
				table.insert(bits, bit32.extract(value, i))
			end
		end
end

-- A row of colours: the place of a ready palette, or every colour by itself.
local function put(write: (number, number) -> (), look: Look, parts: { string }, ready: Any, many: number)
	for n, row in ready do
		local all = true
		for _, part in parts do
			all = all and row[part] == look[part]
		end
		if all and n <= 2 ^ many then
			write(1, 1)
			write(n - 1, many)
			return
		end
	end
	write(0, 1)
	for _, part in parts do
		write(look[part] - 1, 6)
	end
end

-- 1..62: the number of the piece; 63: its name as 24 bits follow (nobody has given it a number yet).
-- 0: nothing there, as in the small pictures, which leave out what one does not see.
local function piece(write: (number, number) -> (), slot: string, id: string?)
	if not id then
		write(0, 6)
		return
	end
	local n = number[slot .. "/" .. id]
	if n and n <= 62 then
		write(n, 6)
	else
		write(63, 6)
		write(hash(id), 24)
	end
end

function Look.code(look: Look): string
	local bits, write = writer()
	write(look.skin - 1, 5)
	put(write, look, HAIR, Colours.HAIR, 5)
	put(write, look, EYES, Colours.EYES, 5)
	put(write, look, CLOTHES, Colours.CLOTHES, 6)
	for i = 1, Slots.MUST do
		local slot = Slots.LIST[i].id
		piece(write, slot, look.wear[slot])
	end
	local more = {}
	for i = Slots.MUST + 1, #Slots.LIST do
		local slot = Slots.LIST[i]
		local id = look.wear[slot.id]
		-- The plain eyes and brows are left out.
		if id and not (PLAIN[slot.id] and id == first(slot.id)) then
			table.insert(more, slot)
		end
	end
	for _, slot in more do
		-- Five bits hold 1..30; 31 says that the rest of the number follows.
		write(math.min(slot.number, FAR), 5)
		if slot.number >= FAR then
			write(slot.number - FAR, 5)
		end
		piece(write, slot.id, look.wear[slot.id])
	end
	-- A slot number 0 ends the list; behind it stands what has colours of its own.
	local own = look.paint
	if own and next(own) then
		write(0, 5)
		for _, slot in Slots.LIST do
			local colours = own[slot.id]
			if colours and look.wear[slot.id] and slot.number < FAR then
				write(slot.number, 5)
				put(write, colours, PAINT, Colours.CLOTHES, 6)
			end
		end
		-- Once more a 0, and behind it what is of another fabric than the rest.
		local begun = false
		for _, slot in Slots.LIST do
			local colours = own[slot.id]
			if colours and colours.fabric and look.wear[slot.id] and slot.number < FAR then
				if not begun then
					begun = true
					write(0, 5)
				end
				write(slot.number, 5)
				piece(write, "fabric", colours.fabric)
			end
		end
	end
	while #bits % 6 ~= 0 do
		table.insert(bits, 0)
	end
	local out, sum = { string.sub(LETTERS, VERSION + 1, VERSION + 1) }, VERSION
	for i = 1, #bits, 6 do
		local value = 0
		for j = 0, 5 do
			value = value * 2 + bits[i + j]
		end
		sum = (sum * 37 + value + 11) % 4093
		table.insert(out, string.sub(LETTERS, value + 1, value + 1))
	end
	table.insert(out, string.sub(LETTERS, sum % 64 + 1, sum % 64 + 1))
	table.insert(out, string.sub(LETTERS, sum // 64 + 1, sum // 64 + 1))
	return table.concat(out)
end

-- One reader for every version there has ever been, found by the first letter of the code. Saved outfits are codes: a reader
-- is never taken away or changed, and a new format gets a new VERSION and a reader of its own (look.spec keeps old codes).
local READ: { [number]: (code: string) -> Look? } = {}

-- Version 1 always writes these four, whatever the slots that must not be empty are by now.
local ALWAYS1 = { "hair", "top", "bottom", "shoes" }

READ[1] = function(code: string): Look?
	local values, sum = {}, 1
	for i = 2, #code do
		local value = VALUE[string.sub(code, i, i)]
		if not value then
			return nil
		end
		if i <= #code - 2 then
			sum = (sum * 37 + value + 11) % 4093
		end
		table.insert(values, value)
	end
	if values[#values - 1] ~= sum % 64 or values[#values] ~= sum // 64 then
		return nil
	end
	local at, last = 0, (#values - 2) * 6
	local function take(many: number): number
		local value = 0
		for _ = 1, many do
			local bit = if at < last then bit32.extract(values[at // 6 + 1], 5 - at % 6) else 0
			value = value * 2 + bit
			at += 1
		end
		return value
	end
	local look: Look = { skin = take(5) + 1, wear = {} }
	local function colours(parts: { string }, ready: Any, many: number)
		if take(1) == 1 then
			local row = ready[take(many) + 1] or ready[1]
			for _, part in parts do
				look[part] = row[part]
			end
		else
			for _, part in parts do
				look[part] = take(6) + 1
			end
		end
	end
	colours(HAIR, Colours.HAIR, 5)
	colours(EYES, Colours.EYES, 5)
	colours(CLOTHES, Colours.CLOTHES, 6)
	local function id(slot: string): string?
		local n = take(6)
		if n == 63 then
			return (byHash[slot] or {})[take(24)]
		end
		return byNumber[slot .. " " .. n]
	end
	for _, slot in ALWAYS1 do
		look.wear[slot] = id(slot)
	end
	while at + 11 <= last do
		local n = take(5)
		local slot = Slots.LIST[if n == FAR then FAR + take(5) else n]
		if not slot then
			break
		end
		look.wear[slot.id] = id(slot.id)
	end
	while at + 12 <= last do
		local slot = Slots.LIST[take(5)]
		if not slot then
			break
		end
		look.paint = look.paint or {}
		look.paint[slot.id] = {}
		if take(1) == 1 then
			local row: Any = Colours.CLOTHES[take(6) + 1] or Colours.CLOTHES[1]
			for _, part in PAINT do
				look.paint[slot.id][part] = row[part]
			end
		else
			for _, part in PAINT do
				look.paint[slot.id][part] = take(6) + 1
			end
		end
	end
	while at + 11 <= last do
		local slot = Slots.LIST[take(5)]
		if not slot then
			break
		end
		local fabric = id("fabric")
		if look.paint and look.paint[slot.id] then
			look.paint[slot.id].fabric = fabric
		end
	end
	return (Look.clean(look))
end

function Look.read(text: any): Look?
	if type(text) ~= "string" or #text > 2 * LONGEST then
		return nil
	end
	local code = string.gsub(text, "[%s%-_]", "")
	local reader = #code >= 10 and #code <= LONGEST and READ[VALUE[string.sub(code, 1, 1)] or -1]
	return if reader then reader(code) else nil
end

function Look.same(a: Look, b: Look): boolean
	return Look.code(a) == Look.code(b)
end

-- ─── For the figure ──────────────────────────────────────────────────────────────────

function Look.glitter(look: Look): string?
	local count, best = {}, nil
	for slot, id in look.wear do
		local row = Rows.ById[slot .. "/" .. id]
		if row and row.set and Rows.Set[row.set] and Slots.ById[slot].kind ~= "motion" then
			count[row.set] = (count[row.set] or 0) + 1
			if count[row.set] >= Config.SPARK and (not best or count[row.set] > count[best]) then
				best = row.set
			end
		end
	end
	return best
end

local SHAPE = { wear = true, face = true, stuff = true }
function Look.shape(look: Look): string
	local out = table.clone(look)
	out.wear = {}
	for slot, id in look.wear do
		if SHAPE[Slots.ById[slot].kind] then
			out.wear[slot] = id
		end
	end
	return Look.code(out)
end

local shapes: { [string]: Any } = setmetatable({}, { __mode = "v" }) :: any
local dressed: { [string]: Any } = {}
local kept: { string } = {}
local KEPT = 60 -- looks that are remembered; who forgets one only makes it again

function Look.dress(look: Look): Any
	local code = Look.code(look)
	local known = dressed[code]
	if known then
		return known
	end
	local function hex(part: string): number
		return if part == "skin" then Colours.SKINS[look.skin] else Colours.BOX[look[part]].hex
	end
	local colours = {}
	for _, part in { "skin", "hair", "tip", "main", "second", "accent", "metal", "glow" } do
		colours[part] = hex(part)
	end
	local wear = look.wear
	local face = { eye = hex("eye"), eye2 = hex("eye2"), brow = hex("brow"), glow = colours.glow }
	-- (Face knows its rows by these words.)
	local out: Any = { colours = colours, face = face, pieces = {}, effects = {}, code = code }
	for _, slot in Slots.LIST do
		local id = wear[slot.id]
		if id then
			if slot.kind == "wear" then
				table.insert(out.pieces, slot.id .. "/" .. id)
			elseif slot.kind == "face" then
				(face :: Any)[slot.id] = id
			elseif slot.kind == "fx" then
				out.effects[slot.id] = slot.id .. "/" .. id
			else
				out[slot.id] = id
			end
		end
	end
	if look.paint then
		out.paints = {}
		for slot, own in look.paint do
			local set = {}
			for _, part in PAINT do
				set[part] = Colours.BOX[own[part]].hex
			end
			set.fabric = own.fabric
			out.paints[slot] = set
		end
	end
	if not out.effects.aura and Look.glitter(look) then
		out.effects.aura = "aura/glitter"
	end
	out.body = { shoes = wear.shoes ~= nil }
	local plain = Look.shape(look)
	local shape = shapes[plain]
	if shape then
		out.colours, out.face, out.pieces, out.body, out.paints =
			shape.colours, shape.face, shape.pieces, shape.body, shape.paints
	else
		shape = {
			colours = colours,
			face = face,
			pieces = out.pieces,
			body = out.body,
			fabric = out.fabric,
			paints = out.paints,
			code = plain,
		}
		shapes[plain] = shape
	end
	out.shape = shape
	dressed[code] = out
	table.insert(kept, code)
	if #kept > KEPT then
		dressed[table.remove(kept, 1) :: string] = nil
	end
	return out
end

-- ─── Whoever is new ──────────────────────────────────────────────────────────────────

local CALM = { eyes = true, brows = true, mouth = true } -- of the face: the rest she chooses herself
function Look.born(n: number): Look
	local seed = n % 0x7FFFFFFF
	local function pick(list: Any): Any
		seed = (seed * 48271 + 11) % 0x7FFFFFFF
		return list[seed // 7 % #list + 1]
	end
	local out = Look.first(1)
	out.skin = table.find(Colours.SKINS, pick(Colours.SKINS)) or 1
	for _, both in { { HAIR, Colours.HAIR }, { EYES, Colours.EYES }, { CLOTHES, Colours.CLOTHES } } :: Any do
		local row = pick(both[2])
		for _, part in both[1] do
			out[part] = row[part]
		end
	end
	out.wear = {}
	for _, slot in Slots.LIST do
		if slot.must or CALM[slot.id] then
			local list = {}
			for _, row in Rows.Slot[slot.id] do
				if row.way.kind == "start" and row.tier <= (if slot.kind == "face" then 1 else 5) then
					table.insert(list, row.id)
				end
			end
			out.wear[slot.id] = if #list > 0 then pick(list) else nil
		end
	end
	return Look.clean(out)
end

-- ─── Dice ────────────────────────────────────────────────────────────────────────────

--[[
	Another look, by chance but never ugly: colours come as ready palettes. locks = { [page] = true } what stays as it is;
	owns(path): only what one has, so that a throw can always be kept. int(a, b) is the chance.
]]
function Look.dice(
	look: Look,
	int: (number, number) -> number,
	locks: { [string]: boolean },
	owns: (string) -> boolean
): Look
	local out = Look.copy(look)
	local function colours(parts: { string }, ready: Any)
		local row = ready[int(1, #ready)]
		for _, part in parts do
			out[part] = row[part]
		end
	end
	if not locks.hair then
		colours(HAIR, Colours.HAIR)
	end
	if not locks.face then
		colours(EYES, Colours.EYES)
	end
	if not locks.outfit then
		colours(CLOTHES, Colours.CLOTHES)
	end
	-- What gets another piece gets the colours of all again.
	for slot in table.clone(out.paint or {}) do
		if not locks[Slots.ById[slot].page] then
			out.paint[slot] = nil
		end
	end
	if out.paint and next(out.paint) == nil then
		out.paint = nil
	end
	for _, slot in Slots.LIST do
		if locks[slot.page] or slot.kind == "motion" then
			continue
		elseif slot.kind == "stuff" and int(1, 3) > 1 then
			out.wear[slot.id] = nil -- most of the time cloth is cloth
			continue
		end
		local list = {}
		for _, row in Rows.Slot[slot.id] do
			if owns(row.path) then
				table.insert(list, row.id)
			end
		end
		-- What may be missing is there every second time: a hero with everything on at once is a Christmas tree.
		if #list == 0 or not (slot.must or PLAIN[slot.id]) and int(1, 2) == 1 then
			out.wear[slot.id] = nil
		else
			out.wear[slot.id] = list[int(1, #list)]
		end
	end
	return out
end

return Look
