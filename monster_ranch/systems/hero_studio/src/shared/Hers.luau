--!strict
--[[
	Hers: what stays when somebody only tried things on. Beside the look in the mirror goes a second one, `mine`, in which everything
	is hers. A borrowed hat is in the mirror; in `mine` her own hat is still on her head, in its own colours. Pure; the mirror of the
	studio (client/State) uses it.

		Hers.follow(mine, before, after, what, owns) -> mine      the mirror went from before to after
		    what   "set": somebody else's whole outfit. As long as a piece of it is borrowed, her other pieces keep their colours and
		           she keeps her fabric.   "dice" "wear": all of it is meant, not only what is different from before
		Hers.keep(look, mine, owns) -> look                       what goes to the hanger; a borrowed piece that was bought since is in it
]]

local Look = require(script.Parent.Look)
local Slots = require(script.Parent.Slots)

type Any = any
type Owns = (string) -> boolean

local Hers = {}

local function same(a: Any, b: Any): boolean
	if a == nil or b == nil then
		return a == b
	end
	for _, part in Look.PAINT do
		if a[part] ~= b[part] then
			return false
		end
	end
	return a.fabric == b.fabric
end

-- The colours of one piece; a fabric that is only borrowed gives way to the one that was there.
local function paint(out: Any, slot: string, colours: Any, owns: Owns)
	local all = out.paint or {}
	local old = all[slot]
	local new = colours and table.clone(colours)
	if new and new.fabric and not owns("fabric/" .. new.fabric) then
		new.fabric = old and old.fabric
	end
	all[slot] = new
	out.paint = if next(all) then all else nil
end

function Hers.follow(mine: Any, before: Any, after: Any, what: string, owns: Owns): Any
	local out = Look.copy(mine)
	local all = what == "dice" or what == "wear"
	local looking = false
	for slot, id in if what == "set" then after.wear else {} do
		looking = looking or not owns(slot .. "/" .. id)
	end
	for _, part in Look.PARTS do
		if all or before[part] ~= after[part] then
			out[part] = after[part]
		end
	end
	for _, slot in Slots.LIST do
		local id = after.wear[slot.id]
		local now = after.paint and after.paint[slot.id]
		if all or before.wear[slot.id] ~= id then
			if if id then owns(slot.id .. "/" .. id) else not looking then
				out.wear[slot.id] = id
				paint(out, slot.id, now, owns)
			end
		elseif id and out.wear[slot.id] == id and not looking then
			if not same(before.paint and before.paint[slot.id], now) then
				paint(out, slot.id, now, owns)
			end
		end
	end
	return out
end

function Hers.keep(look: Any, mine: Any, owns: Owns): Any
	local out = Look.copy(mine)
	for slot, id in look.wear do
		local now = look.paint and look.paint[slot]
		local cloth = now and now.fabric
		if not owns(slot .. "/" .. id) then
			continue
		elseif out.wear[slot] ~= id then
			out.wear[slot] = id
			paint(out, slot, now, owns)
		elseif cloth and owns("fabric/" .. cloth) then
			paint(out, slot, now, owns)
		end
	end
	return (Look.clean(out, owns))
end

return Hers
