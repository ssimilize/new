--[[
	Hats: every own pet wears hers, at every size, kitten and giant. A hat is as wide as her head; when she grows it grows.
		local hats = Hats.new(ctx)       hats:Step(dt)      hats:Clear()
		Hats.fit(critter) -> scale       Hats.put(ctx, critter, recipe, parent) -> function that takes it off again
	The hat her hearts gave her (Critters.Dress) goes off while she wears one of these.
]]

local Hats = {}
Hats.__index = Hats

local LOOK = 0.4
local MOST = { 6, 12, 24 } -- by Prefs.Quality; the biggest first
local LIFT = 0.12 -- of its size: brows stay free
local TURN = CFrame.Angles(0, math.pi, 0) -- hats look to +z, heads to -z

-- How wide her head is, in studs. (Eyes stand about four sevenths of it apart, as in Critters/Wear.)
function Hats.fit(critter: any): number
	local rig = critter.rig
	local eyes = rig and rig.eyes
	local apart = if eyes then (eyes[1].at - eyes[2].at).Magnitude else 0.3
	return math.max(0.2, math.clamp(apart * 1.75, 0.3, 0.75) * critter.body.k * 0.94)
end

function Hats.recipe(id: string): string
	local world, name = string.match(id, "^(%a+)_(.+)$")
	return world .. "/hat_" .. name
end

function Hats.put(ctx: any, critter: any, id: string, parent: any?): () -> ()
	local Kit = ctx.World.Kit
	local thing, letGo, stop
	local gone = false
	local size = math.round(Hats.fit(critter) * 40) / 40
	thing = Kit:Put(Hats.recipe(id), critter.place, {
		scale = size,
		parent = parent or critter.model,
	})
	local function on()
		letGo = critter:Attach(thing, "head", CFrame.new(0, size * LIFT, 0) * TURN)
	end
	on()
	-- The real one has other parts than the plain one that stood in for it.
	stop = Kit:Watch(thing, function(over)
		if over or gone or critter.gone then
			return
		end
		letGo()
		thing:PivotTo(critter.place)
		on()
	end)
	return function()
		if gone then
			return
		end
		gone = true
		stop()
		if not critter.gone then
			letGo()
			Kit:Drop(thing)
		end
	end
end

function Hats.new(ctx: any)
	return setmetatable({ ctx = ctx, on = {}, next = 0 }, Hats)
end

function Hats:_off(line: string)
	local one = self.on[line]
	self.on[line] = nil
	one.off()
end

function Hats:Step(dt: number)
	self.next -= dt
	if self.next > 0 then
		return
	end
	self.next = LOOK
	local Pets = self.ctx:Get("Pets")
	local worn = self.ctx.Store:Get("profile.Toys.worn") or {}
	local list = {}
	for line, id in if Pets then worn else {} do
		local body = Pets:Body(line)
		if body and not body.gone and not body.hidden then
			table.insert(list, { line = line, id = id, body = body })
		end
	end
	table.sort(list, function(a, b)
		return if a.body.height == b.body.height then a.line < b.line else a.body.height > b.body.height
	end)
	local wanted = {}
	for index = 1, math.min(#list, MOST[self.ctx.Prefs.Quality()] or 12) do
		wanted[list[index].line] = list[index]
	end
	for line, one in self.on do
		local now = wanted[line]
		if
			not now
			or now.id ~= one.id
			or now.body ~= one.body
			or math.abs(now.body.height / one.height - 1) > 0.08
			or now.body.form ~= one.form
		then
			self:_off(line)
		end
	end
	for line, now in wanted do
		local body = now.body
		if body.outfit and body.outfit.hat then
			local outfit = table.clone(body.outfit)
			outfit.hat = nil
			body:Dress(outfit)
		end
		if not self.on[line] then
			self.on[line] = {
				id = now.id,
				body = body,
				height = body.height,
				form = body.form,
				off = Hats.put(self.ctx, body, now.id),
			}
		end
	end
end

function Hats:Clear()
	for line in table.clone(self.on) do
		self:_off(line)
	end
end

return Hats
