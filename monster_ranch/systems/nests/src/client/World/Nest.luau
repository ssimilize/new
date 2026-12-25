--[[
	Nest: the corner at home where eggs wait. One cradle for each nest the home has, an egg in each, the others in the grass
	around, and a small basket for every stuff one has enough of to make a bed.

		local nest = Nest.new(ctx, act)     act = { open(egg), carry(egg | "none"), bed(egg, stuff), lay(a, b), pour(egg, coat), pair() -> { a, b } | nil,
		                                      hatching() -> the egg that is opening just now | nil }
		nest:Show(save)                     what the server says: { eggs, carry, tail, lived, jars }
		nest:Step(dt)   nest:Destroy()      nest:Egg(id) -> egg, cframe, k       takes it out for a show
		nest:Rock()                         whoever is ready hops in its cradle
		nest:Laid(id)                       feathers fly, and there it is
		Nest.place(site, index) -> x, z     where cradle `index` stands; site = session.Nests.place
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Coats = require(ReplicatedStorage.Content.Coats)
local Stuffs = require(ReplicatedStorage.Content.Stuffs)
local Config = require(ReplicatedStorage.Systems.Nests.Config)
local Rules = require(ReplicatedStorage.Systems.Nests.Rules)

local Egg = require(script.Parent.Egg)
local Me = require(script.Parent.Me)

type Any = any

local Nest = {}
Nest.__index = Nest

local AT = Config.COTS
local FLOOR, K = 0.62, 0.84 -- an egg in its cradle
local SMALL = 0.56 -- ... and in the grass
local NEAR, GONE = 170, 210
local REACH = 8

function Nest.place(site: Any, index: number): (number, number)
	return site.x + AT[index][1], site.z + AT[index][2]
end

function Nest.new(ctx: Any, act: Any): Any
	return setmetatable({
		_ctx = ctx,
		_act = act,
		_save = nil,
		_eggs = {}, -- [id] = { egg, at, k, slot, stop }
		_things = {}, -- [name] = { recipe, thing }
		_offers = {}, -- [name] = { sign, stop }
		_look = 0,
	}, Nest) :: Any
end

function Nest:Show(save: Any)
	self._save = save
	self._fresh = true
end

function Nest:_site(): Any
	return self._ctx.Store:Get("session.Nests.place") or nil
end

local order = Rules.order

-- Which egg lies where: those in bed first, then the oldest.
function Nest:_plan(count: number): { Any }
	local save, list, out = self._save, {}, self._act.hatching()
	for id, egg in save.eggs do
		if id ~= save.carry and id ~= save.tail and id ~= out then
			table.insert(list, { id = id, egg = egg })
		end
	end
	table.sort(list, function(a, b)
		if (a.egg.bed == false) ~= (b.egg.bed == false) then
			return a.egg.bed ~= false
		end
		return order(a.id) < order(b.id)
	end)
	for index, one in list do
		one.slot = if index <= count then index else nil
	end
	return list
end

function Nest:_put(name: string, recipe: string?, at: CFrame?, scale: number?)
	local was = self._things[name]
	if was and was.recipe == recipe then
		return
	elseif was then
		self._ctx.World.Kit:Drop(was.thing)
		self._things[name] = nil
	end
	if recipe then
		self._things[name] =
			{ recipe = recipe, thing = self._ctx.World.Kit:Put(recipe, at, { scale = scale }) }
	end
end

function Nest:_offer(name: string, what: Any?)
	local was = self._offers[name]
	if was and what and was.sign == what.sign then
		return
	end
	if was then
		was.stop()
		self._offers[name] = nil
	end
	local Hud = self._ctx:Get("Hud")
	if what then
		local stops = {}
		if Hud then
			table.insert(
				stops,
				Hud:Offer("nest_" .. name, {
					icon = what.icon,
					x = what.at.X,
					z = what.at.Z,
					reach = what.reach or REACH,
					order = what.order,
					fn = what.fn,
				})
			)
		end
		-- A finger may also touch the thing itself.
		table.insert(
			stops,
			self._ctx.UI.Touch({
				At = function()
					return what.at
				end,
				Size = what.size or 4,
				Far = 60,
				Near = 0,
				Name = "Nest_" .. name,
				Do = what.fn,
			})
		)
		self._offers[name] = {
			sign = what.sign,
			fn = what.fn,
			stop = function()
				for _, stop in stops do
					stop()
				end
			end,
		}
	end
end

function Nest:_build(site: Any)
	local ctx, act, save = self._ctx, self._act, self._save
	local now = ctx:Now()
	local count = site.count
	local plan = self:_plan(count)
	local pair = act.pair()
	local cx, cz = site.x, site.z
	local seen, beds, waiting = {}, 0, nil
	local taken = {}
	for index, one in plan do
		local id, row = one.id, one.egg
		seen[id] = true
		local x, z, k, high
		if one.slot then
			taken[one.slot] = one
			x, z = Nest.place(site, one.slot)
			k, high = K, FLOOR + 2 * K - 0.08
		else
			local a = (index - count) / 9 * 2 * math.pi + 0.4
			x, z = cx + math.cos(a) * 9.4, cz + math.sin(a) * 9.4
			k, high = SMALL, 0.25 + 2 * SMALL
		end
		local at = CFrame.new(x, Me.floor(ctx, x, z) + high, z)
			* CFrame.Angles(0, (order(id) * 0.7) % 1 - 0.5, 0)
		local held = self._eggs[id]
		if not held then
			held = { egg = Egg.new(ctx, { line = row.line, coat = row.coat }) }
			self._eggs[id] = held
		end
		held.egg:Coat(row.coat)
		held.egg:Cap(row.cap)
		held.at, held.k = at, k
		local land, share = Rules.leading(row)
		local ready = row.bed and row.till <= now
		local tonight = row.bed and row.till - now <= Config.BED.night
		if row.bed then
			beds += 1
			land = Stuffs.ById[row.bed].land
			share = if ready then 1 else 1 - (row.till - now) / Config.BED.night
			held.egg:Look(land, Rules.stage(math.clamp(share, 0, 1)))
			held.egg:Ready(ready)
			held.till = row.till
		else
			held.egg:Look(land or false, Rules.stage(share))
			waiting = waiting or id
		end
		self:_offer(
			id,
			if ready
				then {
					sign = "open",
					icon = "heart",
					at = at.Position,
					order = 40,
					fn = function()
						act.open(id)
					end,
				}
				else {
					sign = if tonight then "tonight" else "carry",
					icon = if tonight then "moon" else "egg", -- the one that hatches over night
					at = at.Position,
					-- an egg that sleeps in its bed is left there, unless one means it
					order = if row.bed then 8 else 20,
					reach = if one.slot then REACH else 5,
					fn = function()
						act.carry(id)
					end,
				}
		)
	end
	for id, held in self._eggs do
		if not seen[id] then
			held.egg:Destroy()
			self._eggs[id] = nil
			self:_offer(id, nil)
		end
	end
	for index = 1, 4 do
		local name = "cradle" .. index
		if index > count then
			self:_put(name, nil)
			self:_put("skirt" .. index, nil)
			self:_put("bed" .. index, nil)
			self:_offer(name, nil)
			continue
		end
		local x, z = Nest.place(site, index)
		local at = CFrame.new(x, Me.floor(ctx, x, z), z) * CFrame.Angles(0, index * 1.3, 0)
		local bed = taken[index] and taken[index].egg.bed
		self:_put(name, "toon/cradle", at)
		self:_put("skirt" .. index, "nest/skirt", at)
		self:_put(
			"bed" .. index,
			if bed then "nest/fill_" .. Stuffs.ById[bed].land else "toon/cradle_bed",
			at
		)
		local offer
		if not taken[index] and pair then
			offer = {
				sign = "lay" .. pair[1] .. pair[2],
				icon = "heart",
				order = 28,
				fn = function()
					act.lay(pair[1], pair[2], index)
				end,
			}
			pair = nil -- one is enough
		elseif not taken[index] and save.carry then
			offer = {
				sign = "home",
				icon = "arrowDown",
				order = 18,
				fn = function()
					act.carry("none")
				end,
			}
		end
		if offer then
			offer.at = at.Position + Vector3.new(0, 1.4, 0)
		end
		self:_offer(name, offer)
	end
	-- Baskets: which bed shall it be?
	local egg = save.carry or waiting
	local place = 0
	for _, stuff in Stuffs.List do
		local name = "basket_" .. stuff.id
		local has = ctx.Store:Get("profile.Bag.stuff." .. stuff.id) or 0
		if egg and beds < count and has >= Config.BED.stuff then
			place += 1
			local a = -0.9 + place * 0.36
			local x, z = cx + math.cos(a) * 12, cz + math.sin(a) * 12
			local at = CFrame.new(x, Me.floor(ctx, x, z), z)
			self:_put(name, "nest/basket_" .. stuff.land, at, 1.2)
			self:_offer(name, {
				sign = egg .. place,
				icon = "arrowUp",
				at = at.Position + Vector3.new(0, 1, 0),
				reach = 3.4,
				size = 3,
				order = 26,
				fn = function()
					act.bed(egg, stuff.id)
				end,
			})
		else
			self:_put(name, nil)
			self:_offer(name, nil)
		end
	end
	-- Jars of weather, on the other side: which one goes over it?
	local shelf = 0
	for _, coat in Coats.List do
		local name = "jar_" .. coat.id
		local dressed = egg and save.eggs[egg]
		if (save.jars and save.jars[coat.id] or 0) > 0 then
			shelf += 1
			local a = math.pi - 0.9 + shelf * 0.3
			local x, z = cx + math.cos(a) * 12, cz + math.sin(a) * 12
			local at = CFrame.new(x, Me.floor(ctx, x, z), z)
			self:_put(name, "nest/jar_" .. coat.id, at, 1.2)
			self:_offer(
				name,
				if dressed and dressed.coat ~= coat.id
					then {
						sign = egg .. shelf,
						icon = "drop",
						at = at.Position + Vector3.new(0, 1, 0),
						reach = 3,
						size = 2.6,
						order = 26,
						fn = function()
							act.pour(egg, coat.id)
						end,
					}
					else nil
			)
		else
			self:_put(name, nil)
			self:_offer(name, nil)
		end
	end
end

function Nest:_clear()
	for id, held in self._eggs do
		held.egg:Destroy()
		self._eggs[id] = nil
	end
	for name in table.clone(self._things) do
		self:_put(name, nil)
	end
	for name in table.clone(self._offers) do
		self:_offer(name, nil)
	end
	self._built = false
end

-- Two friends have laid it: a storm of feathers, and out of it falls an egg.
function Nest:Laid(id: string)
	self._new = { id = id, time = 0 }
end

function Nest:Egg(id: string): (Any, CFrame?, number?)
	local held = self._eggs[id]
	if not held then
		return nil, nil, nil
	end
	self._eggs[id] = nil
	self:_offer(id, nil)
	return held.egg, held.at, held.k
end

-- She has just come home: whoever is ready rocks in its cradle.
function Nest:Rock()
	for _, held in self._eggs do
		if held.till and held.till <= self._ctx:Now() then
			held.egg:Hop(1.4)
			held.egg:Kick(1.2)
		end
	end
end

function Nest:Step(dt: number)
	local site = self._save and self:_site()
	if not site then
		if self._built then
			self:_clear()
		end
		return
	end
	self._look -= dt
	if self._look <= 0 or self._fresh then
		self._look = 1
		local feet = Me.feet(self._ctx)
		local x, z = site.x, site.z
		local away = if feet
			then ((feet.Position - Vector3.new(x, 0, z)) * Vector3.new(1, 0, 1)).Magnitude
			else math.huge
		if away < (if self._built then GONE else NEAR) then
			self._built, self._fresh = true, false
			self:_build(site)
		elseif self._built then
			self:_clear()
		end
	end
	local new = self._new
	if new then
		new.time += dt
	end
	for id, held in self._eggs do
		local at, k = held.at, held.k
		if new and new.id == id then
			-- up in the feathers, then down into the straw
			local u = math.clamp(new.time / 0.55, 0, 1)
			at = at + Vector3.new(0, 7 * (1 - u * u), 0)
			if u >= 1 then
				self._new = nil
				held.egg:Squash(-4)
				self._ctx.Stage.Sound:Play("rustle", { at = held.egg.Host })
				self._ctx.Stage.Sound:Play("pop", { at = held.egg.Host, pitch = 1.2 })
				self._ctx.Stage.Fx:Burst("feathers", held.at.Position, { size = 0.9 })
			end
		end
		held.egg:Step(dt)
		held.egg:Place(at, k)
	end
end

function Nest:Destroy()
	self:_clear()
end

return Nest
