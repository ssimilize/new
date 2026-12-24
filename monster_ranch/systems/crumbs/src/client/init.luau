--[[
	Crumbs, client: what lies there for her, and how it comes to her. Four sizes find it in four ways:

	  kitten   they lie between the blades and glitter by turns; she walks into one and it flies into the bag
	  horse    her hooves kick one loose: it hops ahead of her, twice, and she catches up
	  house    one hides in what stands there (a glint high up tells which); she brushes against it, and three fall out. Where nothing
	           stands it lies in the grass
	  hill     the ground around her paw jumps, and three fly up

	The server decides (event Found). Here it is only shown at once, because feet and eyes are here; a crumb that was not hers after all
	lies there again a little later.

	  Crumbs:Lying() -> { { x, y, z } }      those one can see now
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Config = require(ReplicatedStorage.Systems.Crumbs.Config)
local Rules = require(ReplicatedStorage.Systems.Crumbs.Rules)

local V3 = Vector3.new
local sin, cos, min, max = math.sin, math.cos, math.min, math.max

local Crumbs = { Name = "Crumbs", Dependencies = { "Bag", "Big", "Land", "Mount" } }

local LOOK = 0.2 -- seconds between two looks around
local PLACES = 6 -- new cells a look may read
local WAIT = 3 -- seconds in which the server has to say yes
local POP = 0.35 -- seconds in which one comes up
local GLINT = 1.1 -- seconds between two glints
local HOPS = 0.3 -- seconds of one hop in front of a horse
local FLY = 0.42 -- seconds into the bag
local FALL = 0.5 -- seconds out of a tree

local ctx: any
local lying: { [number]: any } = {} -- [cell] = { crumb, thing | nil, age, turn }
local flying: { any } = {}
local mine: { [number]: number } = {} -- [cell] = when it was taken here; math.huge: the server has said yes
local purse: any
local today, size = -1, 0
local gold = false -- golden light here: they are as big as apples and none hides
local look, glint, clock = 0, 0, 0
local was: Vector3? = nil

local function scale(): number
	return Config.SCALE[size + 1] * (if gold then Config.GOLD.big else 1)
end

local function name(land: string): string
	local own = land .. "/stuff_bit"
	return if ctx.World.Kit:Has(own) then own else "toon/stuff_bit"
end

local function put(land: string, at: Vector3, big: number): any
	return ctx.World.Kit:Put(name(land), CFrame.new(at), { scale = big, shadow = false })
end

local function lift(id: number)
	local one = lying[id]
	if one and one.thing then
		ctx.World.Kit:Drop(one.thing)
	end
	lying[id] = nil
end

local function clear()
	for id in lying do
		lift(id)
	end
end

function Crumbs:Lying(): { any }
	local list = {}
	for _, one in lying do
		table.insert(list, one.crumb)
	end
	return list
end

-- ─── It comes to her ─────────────────────────────────────────────────────────────────

-- way: the places it goes through, each { Vector3, seconds, how high the arc is }; then it flies to her, wherever she is by then.
local function send(land: string, stuff: string, from: Vector3, way: { any }, late: number, big: number)
	table.insert(flying, {
		thing = put(land, from, big),
		land = land,
		big = big,
		stuff = stuff,
		from = from,
		way = way,
		step = 1,
		t = -late,
		spin = sin(from.X * 7 + #flying) * 9,
	})
end

local function ground(x: number, z: number): number
	return ctx:Get("Land"):Floor(x, z)
end

local function take(id: number, crumb: any)
	local Mount = ctx:Get("Mount")
	local me = Mount:Place().Position
	local n, big = Config.N[size + 1], scale()
	local at = V3(crumb.x, crumb.y + 0.45 * big, crumb.z)
	local Fx = ctx.Stage.Fx
	lift(id)
	mine[id] = clock
	if not ctx.Prefs.Motion() then
		for i = 1, n do
			send(crumb.land, crumb.stuff, at, {}, i * 0.08, big)
		end
	elseif size == 0 then
		send(crumb.land, crumb.stuff, at, { { at + V3(0, 1.4, 0), 0.16, 0.2 } }, 0, big)
	elseif size == 1 then
		-- Ahead of her, a little aside, twice: at a run she needs just as long as they hop.
		local going = if was then (me - was) else V3()
		going = V3(going.X, 0, going.Z) / max(LOOK, 0.01)
		if going.Magnitude < 8 then
			going = V3(cos(id), 0, sin(id)) * 8
		end
		for i = 1, n do
			local aside = going:Cross(Vector3.yAxis).Unit * (i * 2 - n - 1) * 2.2
			local a = at + going * HOPS * 1.25 + aside
			local b = a + going * HOPS * 1.05 + aside * 0.4
			a, b = V3(a.X, ground(a.X, a.Z) + 0.45 * big, a.Z), V3(b.X, ground(b.X, b.Z) + 0.45 * big, b.Z)
			send(crumb.land, crumb.stuff, at, { { a, HOPS, 3.2 }, { b, HOPS * 0.85, 2 } }, i * 0.04, big)
		end
		Fx:Burst("dust", at, { size = 0.8 })
	elseif size == 2 then
		local tree = if gold then nil else crumb.tree
		local top = if tree then V3(tree.x, crumb.y + tree.tall * 0.72, tree.z) else at
		for i = 1, n do
			local a = i / n * 2 * math.pi + id
			local out = (if tree then tree.wide * 0.5 else 0) + 4
			local x, z = top.X + cos(a) * out, top.Z + sin(a) * out
			local foot = V3(x, ground(x, z) + 0.45 * big, z)
			send(
				crumb.land,
				crumb.stuff,
				top,
				{ { foot, FALL, 5 }, { foot + V3(cos(a), 0, sin(a)) * 2.5, 0.28, 2.6 } },
				i * 0.09,
				big
			)
		end
		Fx:Burst("poof", top, { size = 2.4 })
	else
		for i = 1, n do
			local a = i / n * 2 * math.pi + id
			local x, z = me.X + cos(a) * 34, me.Z + sin(a) * 34
			local foot = V3(x, ground(x, z), z)
			send(crumb.land, crumb.stuff, foot, { { foot + V3(0, 26, 0), 0.42, 4 } }, i * 0.07, big)
			Fx:Burst("land", foot, { size = 9 })
		end
	end
end

local function fly(dt: number)
	local Mount, Kit = ctx:Get("Mount"), ctx.World.Kit
	local me = Mount:Place().Position + V3(0, Big.SIZES[size + 1].studs * 0.6, 0)
	for i = #flying, 1, -1 do
		local one = flying[i]
		one.t += dt
		local leg = one.way[one.step]
		local seconds = if leg then leg[2] else FLY
		if one.t >= seconds then
			one.t -= seconds
			one.step += 1
			if leg then
				one.from = leg[1]
				leg = one.way[one.step]
				seconds = if leg then leg[2] else FLY
			else
				Kit:Drop(one.thing)
				table.remove(flying, i)
				ctx.Stage.Sound:Play("crumb", { stuff = one.stuff, body = size, at = me })
				ctx.Stage.Fx:Burst("sparkle", me, { size = 0.5 * Big.SIZES[size + 1].studs ^ 0.5 })
				continue
			end
		end
		local t = max(0, one.t / seconds)
		local to, high = if leg then leg[1] else me, if leg then leg[3] else 0
		local ease = if leg then t else t * t
		local at = one.from:Lerp(to, ease) + V3(0, 4 * high * t * (1 - t), 0)
		one.thing:PivotTo(CFrame.new(at) * CFrame.Angles(one.t * one.spin, one.t * 5, 0))
		if not leg then -- into the bag: it gets small on the way
			local k = max(0.3, 1 - 0.7 * t)
			if math.abs(k - (one.k or 1)) > 0.08 then
				one.k = k
				ctx.World.Kit:Drop(one.thing)
				one.thing = put(one.land, at, one.big * k)
			end
		end
	end
end

-- ─── What lies there ─────────────────────────────────────────────────────────────────

local function around(me: Vector3, day: number)
	local see = math.max(Config.SEE[size + 1], if gold then Config.GOLD.see else 0)
	local cx, cz = Rules.cell(me.X, me.Z)
	local wide = math.ceil(see / Config.CELL)
	local list, new = {}, 0
	for x = cx - wide, cx + wide do
		for z = cz - wide, cz + wide do
			local id = Rules.id(x, z)
			if mine[id] then
				continue
			end
			local crumb = Rules.at(x, z, day)
			if crumb then
				local far = (crumb.x - me.X) ^ 2 + (crumb.z - me.Z) ^ 2
				if far < see * see then
					table.insert(list, { id = id, crumb = crumb, far = far })
				end
			end
		end
	end
	table.sort(list, function(a, b)
		return a.far < b.far
	end)
	local keep = {}
	for i = 1, min(Config.SHOW, #list) do
		local one = list[i]
		keep[one.id] = true
		if not lying[one.id] and new < PLACES then
			new += 1
			lying[one.id] = { crumb = one.crumb, age = 0, turn = one.id % 7 }
		end
	end
	for id in lying do
		if not keep[id] then
			lift(id)
		end
	end
end

local function dress(dt: number)
	local still = not ctx.Prefs.Motion()
	for _, one in lying do
		if size == 2 and one.crumb.tree and not gold then
			continue -- it hides in there
		end
		one.age += dt
		local crumb, big = one.crumb, scale()
		if not one.thing then
			one.thing = put(crumb.land, V3(crumb.x, crumb.y, crumb.z), big)
		end
		local t = min(1, one.age / POP)
		local up = 0.45 * big * (if t < 1 then t * (2.6 - 1.6 * t) else 1)
		local bob = if still then 0 else 0.07 * big * sin(clock * 2.2 + one.turn)
		one.thing:PivotTo(
			CFrame.new(crumb.x, crumb.y + up + bob, crumb.z)
				* CFrame.Angles(0, one.turn + (if still then 0 else clock * 0.8), 0)
		)
	end
end

local function shine(me: Vector3)
	local best, near = nil, math.huge
	for _, one in lying do -- the one that has not glittered for longest, among those near by
		local crumb = one.crumb
		local far = (V3(crumb.x, 0, crumb.z) - V3(me.X, 0, me.Z)).Magnitude
			+ 40 * (one.shone or -10)
			- 40 * clock
		if far < near then
			best, near = one, far
		end
	end
	if best then
		best.shone = clock
		local crumb, big = best.crumb, scale()
		local at = V3(crumb.x, crumb.y + 1.1 * big, crumb.z)
		if size == 2 and crumb.tree and not gold then
			at = V3(crumb.tree.x, crumb.y + crumb.tree.tall * 0.8, crumb.tree.z)
		end
		ctx.Stage.Fx:Burst("sparkle", at, { size = 0.7 * big })
	end
end

local function step(dt: number)
	clock += dt
	local Mount = ctx:Get("Mount")
	local lead = Mount:Lead()
	local me = Mount:Place().Position
	local now = ctx:Now()
	fly(dt)
	if lead == nil or Mount:Busy() or Mount:Size() ~= size then
		clear()
		size, was = Mount:Size(), nil
		return
	end
	look -= dt
	if look <= 0 then
		look = LOOK
		local shines = ctx:Get("Land"):WeatherAt(me.X, me.Z) == "golden"
		if shines ~= gold then
			clear()
			gold = shines
		end
		local day = Rules.day(now)
		if day ~= today then
			today = day
			table.clear(mine)
			clear()
		end
		for id, at in mine do
			if at + WAIT < clock then
				mine[id] = nil
			end
		end
		local n = Config.N[size + 1]
		-- As long as the server would give nothing, nothing lies there: nobody runs after what he cannot have.
		if Rules.left(purse, now) < n or me.Y - ground(me.X, me.Z) > Config.HIGH[size + 1] then
			clear()
		else
			around(me, day)
			local from = was or me
			if (from - me).Magnitude > Config.LEAP then
				from = me
			end
			Rules.around(from.X, from.Z, me.X, me.Z, size, function(cx, cz)
				local id = Rules.id(cx, cz)
				local crumb = not mine[id] and Rules.at(cx, cz, day)
				if
					crumb
					and Rules.left(purse, now) >= n
					and Rules.meets(crumb, size, from.X, from.Z, me.X, me.Z, 0, gold)
				then
					Rules.take(purse, now, n)
					take(id, crumb)
				end
			end)
		end
		was = me
	end
	dress(dt)
	glint -= dt
	if glint <= 0 then
		glint = GLINT
		shine(me)
	end
end

function Crumbs.Init(context)
	ctx = context
end

function Crumbs.Start()
	purse = Rules.purse(ctx:Now())
	ctx.Net:On("Found", function(found)
		local id = Rules.id(found.x, found.z)
		if not mine[id] then -- the server was faster, or saw her a little nearer
			local crumb = Rules.at(found.x, found.z, Rules.day(ctx:Now()))
			if crumb then
				take(id, crumb)
			end
		end
		mine[id] = math.huge
		purse.has, purse.at = found.left, found.at
	end)
	ctx:OnStep(step, { name = "Look" })
end

return Crumbs
