--[[
	Abreast: the evening her twelfth light comes (design/wild/DAY14.md 6, hole 4). Twelve is exactly a hill and a house and a horse: her
	three grow once by themselves, one after the other, in a row, and stay so until she changes it. Without a word, once for ever.

		Abreast.start({ ctx, Friends, Big, Land, Mount, Put = fn(player, id, x, z, r), Free = fn(player) -> boolean })

	She rides the first; the other two are set down at her sides, as far away as they will be large. It waits until she is free and stands on
	ground with room for all three. Who has lived the most becomes the hill. What Big does not allow (a light is lent, a hill lies at
	home) becomes one size less. The save says when it was (grown).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rules = require(ReplicatedStorage.Content.Big)

local Abreast = {}

local TEAM = 3 -- with fewer it waits for the third friend
local WAIT = 4 -- seconds after the light has come: first it flies home
local BEAT = 1.2 -- seconds between two of them
local GAP = 6 -- studs of air between two
local SLOW = 6 -- studs a second: she stands or strolls
local STEEP = 0.3 -- of the way: more is a slope, and nobody stands there side by side
local TURNS = { 0, 0.4, -0.4, 0.8, -0.8, 1.2, -1.2, math.pi / 2 }

local function studs(size: number): number
	return Rules.SIZES[size + 1].studs
end

function Abreast.start(env: any)
	local ctx, Friends, Big, Land, Mount = env.ctx, env.Friends, env.Big, env.Land, env.Mount
	local shows: { [any]: any } = {} -- [player] = { at = when it goes on, step, order, size, x, z = where she was a second ago }

	-- Can a body of this size stand there, as high as she does?
	local function room(x: number, z: number, y: number, size: number, way: number): boolean
		local r = 0.4 * studs(size)
		for side = 0, 4 do
			local a = side * 1.2566
			local far = if side == 0 then 0 else r
			local px, pz = x + math.sin(a) * far, z + math.cos(a) * far
			local h = Land:Height(px, pz)
			if h < 0.2 or math.abs(h - y) > STEEP * (way + far) + 2 then
				return false
			end
		end
		return true
	end

	-- Who becomes what, and where the two stand. nil = not here.
	local function plan(player: any, at: any): any
		local team = Friends:Team(player)
		local order = table.clone(team)
		table.sort(order, function(a, b)
			local x, y = Friends:Holds(player, a), Friends:Holds(player, b)
			if x ~= y then
				return x > y
			end
			return (table.find(team, a) or 0) < (table.find(team, b) or 0)
		end)
		local size: { [string]: number } = {}
		for i, id in order do
			size[id] = 4 - i
		end
		local y = Land:Height(at.x, at.z)
		if y < 0.2 then
			return nil
		end
		for _, turn in TURNS do
			local r = (at.r or 0) + turn
			local rx, rz = math.cos(r), -math.sin(r)
			local places, fits = {}, true
			for i = 2, #team do
				local id = team[i]
				local far = 0.5 * (studs(size[team[1]]) + studs(size[id])) + GAP
				local side = if i == 2 then -1 else 1
				local x, z = at.x + rx * far * side, at.z + rz * far * side
				fits = fits and room(x, z, y, size[id], far)
				table.insert(places, { id = id, x = x, z = z, r = r })
			end
			if fits then
				return { order = order, size = size, places = places }
			end
		end
		return nil
	end

	local function grow(player: any, id: string, size: number)
		local body = Friends:Key(player, id)
		for want = size, Big:Size(body) + 1, -1 do
			if Big:SetSize(player, body, want) then
				return
			end
		end
	end

	local function step(player: any)
		local mine = ctx:Section(player)
		if not mine or mine.grown or Big:Pool(player) < Rules.MOST or #mine.team < TEAM then
			shows[player] = nil
			return
		end
		local now = ctx:Exact()
		local show = shows[player]
		if not show then
			show = { at = now + WAIT, step = 0 }
			shows[player] = show
		end
		if now < show.at then
			return
		elseif show.step == 0 then
			local at = Mount:Where(player)
			local still = at and show.x and (at.x - show.x) ^ 2 + (at.z - show.z) ^ 2 < SLOW * SLOW
			if at then
				show.x, show.z = at.x, at.z
			end
			show.at = now + 1
			if not still or not env.Free(player) then
				return
			end
			local made = plan(player, at)
			if not made then
				return
			end
			show.order, show.size, show.step = made.order, made.size, 1
			show.at = now + BEAT
			for _, one in made.places do
				env.Put(player, one.id, one.x, one.z, one.r)
			end
			-- Whoever is larger than it will be gives its lights back first.
			for id, size in made.size do
				local body = Friends:Key(player, id)
				if Big:Size(body) > size then
					Big:SetSize(player, body, size)
				end
			end
			return
		end
		local id = show.order[show.step]
		if not env.Free(player) then
			return -- the beat waits: somebody has her
		end
		if table.find(mine.team, id) then
			grow(player, id, show.size[id])
		end
		show.step += 1
		show.at = now + BEAT
		if show.step > #show.order then
			mine.grown = true
			ctx:Dirty(player, "grown")
			shows[player] = nil
		end
	end

	ctx:Every(0.2, function()
		for _, player in ctx:Players() do
			step(player)
		end
		for player in shows do
			if not ctx:Section(player) then
				shows[player] = nil
			end
		end
	end)
end

return Abreast
