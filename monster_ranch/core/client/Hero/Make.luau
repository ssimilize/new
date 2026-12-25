--!native
--[[
	Make: from a look to the parts of a hero. Every look is made once; heroes of the same look share its meshes and faces.

		Make.get(look, rest, options?) -> template    yields; rest() lets a frame pass. options: { far, side, live, crowd }
		    template = { groups, parts = { MeshPart }, chains, faces = { [name] = content }, triangles, pieces, live, side }
		    live: for a hero in the world. Its sheets are live pictures and glow by themselves (Live); they are gone when
		    the template is, so whoever clones its parts holds it. Without: baked pictures, lit by what is around, for a
		    ViewportFrame; whoever has the template can go on with it for ever
		    far = "card": far, but with all her hair, for a small picture of her head
		    crowd: far and live, and without pictures but her face: each corner of a triangle has the colour its place has in
		    the sheet, and Neon shows that as it is. 0.06 MB of pictures instead of 0.75; the crowd around me is made so
		Make.face(template, name, rest) -> content    a face as a baked picture, painted when it is asked for the first time
		Make.rows(template, name, rest) -> rows       the same for a live one: { pixels, from, count, side }, the rows of the
		                                              picture that are not as in "neutral" (that one is there from the start)
		Make.eyes(template, name, rest) -> { left, right, pupil }     the eyes of that face, to be moved (Wear.Gaze)
		Make.use(template, name)                      a face is shown: of those not seen for the longest the pixels are let go
		Make.warm(look, far, side, done?) .ready(look, far)      made ahead, in the background, for a hero in the world;
		                                              far = false, true or "crowd"
		Make.hold(template) .leave(template)          a hero puts it on, takes it off. The last ones that nobody wears are
		                                              kept, live ones (12 MB near) for LINGER seconds, then they are let go
		Make.forget(look)                             lets go of a look at once; who wears it keeps wearing it
		Make.kept() -> near, far                      so many are there now
		Make.shape(look) -> look                      what of a look is made at all: look.shape = the same table for all looks
		                                              that differ only in effects and in how she moves (HeroStudio's Look.dress)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages

local Fill = require(Packages.Wear.Fill)
local Live = require(script.Parent.Live)
local Shelf = require(Packages.Shelf)
local Slices = require(script.Parent.Slices)
local Wear = require(Packages.Wear)

type Any = any

local Make = {}

-- A piece by its path, "hair/spark": a file of any system whose name begins with Hero. Most lie on a shelf until somebody wears
-- them (packages/Shelf): the first time Make.piece waits, and Make.here only sends for it and says nil.
local found: { [string]: Any } = {}
local function placeOf(path: string): (Any, string)
	local slot, id = string.match(path, "^(%w+)/(%w+)$")
	assert(slot, "no piece is called " .. path)
	for _, system in ReplicatedStorage.Systems:GetChildren() do
		local folder = string.sub(system.Name, 1, 4) == "Hero" and system:FindFirstChild("Wear")
		local place = folder and folder:FindFirstChild(slot)
		if place and Shelf.has(place, id :: string) then
			return place, id :: string
		end
	end
	error("there is no piece " .. path, 0)
end

function Make.piece(path: string): Any
	if not found[path] then
		local place, id = placeOf(path)
		found[path] = Shelf.load(place, id) or error("it did not come: " .. path, 0)
	end
	return found[path]
end

function Make.here(path: string): Any
	if not found[path] then
		local place, id = placeOf(path)
		Shelf.soon(place, { id })
		if not place:FindFirstChild(id) then
			return nil
		end
	end
	return Make.piece(path)
end

-- Sends for all that a look wears, in one go.
local function ahead(look: Any)
	for _, paths in { look.pieces or {}, look.effects or {} } do
		for _, path in paths do
			local fine, place, id = pcall(placeOf, path)
			if fine then
				Shelf.soon(place, { id })
			end
		end
	end
end

local known: { [Any]: Any } = {}

-- What nobody wears, the oldest first.
local KEEP = { near = 3, far = 6, card = 6, nearLive = 1, farLive = 3, crowdLive = 6 }
local LINGER = 20
local idle: { [string]: { Any } } =
	{ near = {}, far = {}, card = {}, nearLive = {}, farLive = {}, crowdLive = {} }

-- The thread to it is cut: its parts hang nowhere, so what nobody holds any more is gone. Live pictures have to be told.
local function drop(template: Any)
	local own = known[template.look]
	if own and own[template.key] == template then
		own[template.key] = nil
		if next(own) == nil then
			known[template.look] = nil
		end
	end
	template.dropped = true
	for _, image in template.images do
		Live.free(image)
	end
	table.clear(template.images)
end

local function rests(template: Any)
	local row = idle[template.key]
	table.insert(row, template)
	while #row > KEEP[template.key] do
		drop(table.remove(row, 1))
	end
end

function Make.hold(template: Any)
	template.users += 1
	local row = idle[template.key]
	local at = table.find(row, template)
	if at then
		table.remove(row, at)
	end
end

function Make.leave(template: Any)
	template.users -= 1
	if template.users > 0 then
		return
	end
	if template.gone then
		drop(template)
		return
	end
	rests(template)
	if template.live and not template.dropped then
		template.turn += 1
		local turn = template.turn
		task.delay(LINGER, function()
			local row = idle[template.key]
			local at = table.find(row, template)
			if at and template.turn == turn then
				table.remove(row, at)
				drop(template)
			end
		end)
	end
end

-- A picture for a sheet: as large as asked for, or smaller. Looks that nobody wears make room first. Without any: the side
-- of a picture that can still be baked.
local function picture(most: number, near: boolean, spare: number): (Any, number)
	local side = most
	while side >= 128 do
		local image = Live.image(side, near, spare)
		while not image do
			local old = table.remove(idle.nearLive, 1) or table.remove(idle.farLive, 1)
			if not old then
				break
			end
			drop(old)
			image = Live.image(side, near, spare)
		end
		if image then
			return image, side
		end
		side //= 2
	end
	side = most
	while side > 128 and not Live.room(side) do
		side //= 2
	end
	return nil, side
end

-- What a group is only for its mesh.
local NUMBERS =
	{ "vertices", "normals", "uvs", "face", "faceNormal", "faceColour", "faceUv", "ids", "shares", "colours" }
local CROWD = 128 -- the side of a face in a crowd
local INTO = 0.34 -- so far from its corner to its middle a triangle is asked: on the edge of an island lies another colour

-- The colours of a sheet go into the corners of its triangles: from then on nobody needs the sheet.
local function corners(groups: { Any }, sheet: Any, rest: () -> ())
	local side = sheet.side
	local pixels = sheet:Paint(Fill.exact, rest)
	for _, group in groups do
		if group.sheet ~= sheet.name then
			continue
		end
		local uvs, uv, colour = group.uvs, group.faceUv, group.faceColour
		local colours, known = {}, {}
		for t = 1, #uv, 3 do
			local u, v = 0, 0
			for i = t, t + 2 do
				u += uvs[uv[i] * 2 - 1] / 3
				v += uvs[uv[i] * 2] / 3
			end
			for i = t, t + 2 do
				local x = uvs[uv[i] * 2 - 1]
				local y = uvs[uv[i] * 2]
				local px = math.clamp((x + (u - x) * INTO) * side // 1, 0, side - 1)
				local py = math.clamp((y + (v - y) * INTO) * side // 1, 0, side - 1)
				local at = (py * side + px) * 4
				-- Five bits of each: what differs by less nobody sees from there, and they are fewer.
				local r, g, b =
					buffer.readu8(pixels, at) // 8,
					buffer.readu8(pixels, at + 1) // 8,
					buffer.readu8(pixels, at + 2) // 8
				local value = (r * 33 // 4) * 65536 + (g * 33 // 4) * 256 + b * 33 // 4
				local index = known[value]
				if not index then
					table.insert(colours, value)
					index = #colours
					known[value] = index
				end
				colour[i] = index
			end
			if t % 1500 == 1 then
				rest()
			end
		end
		group.colours, group.sheet = colours, nil
	end
end

function Make.kept(): (number, number)
	local near, far = 0, 0
	for _, own in known do
		near += (if own.near then 1 else 0) + (if own.nearLive then 1 else 0)
		far += (if own.far then 1 else 0) + (if own.card then 1 else 0) + (if own.farLive then 1 else 0) + (if own.crowdLive
			then 1
			else 0)
	end
	return near, far
end

-- A picture without a surface: the engine lights it, whatever the part is made of.
function Make.bare(part: MeshPart, baked: Any)
	part.Material, part.Color = Enum.Material.SmoothPlastic, Color3.new(1, 1, 1);
	(part :: any).TextureContent = baked
end

-- (An awakened look is a copy with other colours: what it says of its shape is not true any more.)
function Make.shape(look: Any): Any
	local shape = look.shape
	return if shape
			and not look.awake
			and shape.colours == look.colours
			and shape.pieces == look.pieces
			and shape.face == look.face
			and shape.paints == look.paints
			and shape.fabric == look.fabric
		then shape
		else look
end

function Make.get(look: Any, rest: () -> (), options: Any?): Any
	ahead(look)
	local o: Any = options or {}
	local entrance = if o.live and not o.far then look.effects and look.effects.entrance else nil
	look = Make.shape(look)
	local key = (
		if o.crowd then "crowd" elseif o.far == "card" then "card" elseif o.far then "far" else "near"
	) .. (if o.live then "Live" else "")
	local own = known[look]
	if not own then
		own = {}
		known[look] = own
	end
	local template = own[key]
	if template then
		while not template.ready do
			if template.broken then
				error(template.broken, 0)
			end
			task.wait(0)
		end
		if template.dropped then -- while this one waited for its turn
			return Make.get(look, rest, options)
		end
		return template
	end
	template =
		{ ready = false, look = look, key = key, users = 0, turn = 0, images = {}, live = o.live == true }
	own[key] = template
	local fine, problem = pcall(function()
		local side = o.side or 1024
		local hero = Wear.dress(look, Make.piece, o.far, side, rest)
		if entrance then -- she comes in with it as soon as she is ready (Worn.Arrive)
			local fine, place, id = pcall(placeOf, entrance)
			if fine then
				Shelf.need(place, id)
			end
		end
		for _, why in hero.failed do
			warn("Hero: a piece is left out: " .. why)
		end
		rest()
		template.groups, template.parts = {}, {}
		template.chains, template.triangles, template.pieces = hero.chains, 0, hero.pieces
		template.lives, template.spots, template.holds = hero.lives, hero.spots, hero.holds
		template.friend, template.hands = hero.friend, hero.hands
		template.face, template.faces = hero.face, {}
		template.side = if o.crowd then CROWD elseif o.far then 256 else 512
		while template.side > 128 and not Live.room(template.side) do
			template.side //= 2
		end
		-- The pictures first: a smaller one moves every place in the meshes.
		local names = {}
		for name in hero.sheets do
			table.insert(names, name)
		end
		table.sort(names)
		for _, name in if o.live and not o.crowd then names else {} do
			local image, size = picture(side, not o.far, template.side)
			template.images[name] = image
			if size ~= side then
				hero.sheets[name]:Pack(size)
				rest()
			end
		end
		if o.crowd then
			for _, name in names do
				corners(hero.groups, hero.sheets[name], rest)
			end
			table.clear(names)
		end
		for _, group in hero.groups do
			local part = Fill.part(group, rest, not o.live)
			table.insert(template.groups, group)
			table.insert(template.parts, part)
			template.triangles += group.triangles
			if group.name == "face" and o.live then
				template.over = Wear.Front.new(group, template.side, rest)
				template.rows, template.eyes, template.used = {}, {}, {}
				Make.rows(template, "neutral", rest)
			elseif group.name == "face" then -- whoever clones it lays a face on it
				part.Material, part.Color = Enum.Material.SmoothPlastic, Color3.new(1, 1, 1)
			end
		end
		for _, name in names do
			local sheet, image = hero.sheets[name], template.images[name]
			local size = sheet.side
			local paint = if image then Fill.tone elseif o.live then Fill.lit else Fill.exact
			local pixels = sheet:Paint(paint, rest)
			local surface, baked = nil, nil
			if image then
				image:WritePixelsBuffer(Vector2.zero, Vector2.new(size, size), pixels)
				rest()
				local made, given = pcall(Live.surface, image)
				if made then
					surface = given
				else
					warn("Hero: her clothes do not glow: " .. tostring(given))
					Live.free(image)
					template.images[name] = nil
					pixels = sheet:Paint(Fill.lit, rest)
				end
			end
			if not surface then
				baked = Fill.picture(pixels, size, rest)
			end
			for i, group in template.groups do
				if group.sheet ~= name then
					continue
				end
				local part = template.parts[i]
				if surface then
					(if surface.Parent then surface:Clone() else surface).Parent = part
				else
					Make.bare(part, baked)
				end
			end
		end
		-- The meshes are made: their numbers were 8 MB of her own and 1.8 of everybody else, for as long as they are worn.
		for _, group in template.groups do
			for _, name in NUMBERS do
				group[name] = nil
			end
		end
		for _, sheet in hero.sheets do
			table.clear(sheet)
		end
	end)
	if not fine then
		drop(template)
		template.broken = problem
		error(problem, 0)
	end
	template.ready = true
	rests(template)
	return template
end

-- Makes it in the background, for a change of clothes that must not wait. done(template) comes in the same breath.
function Make.warm(look: Any, far: any, side: number?, done: ((Any) -> ())?)
	task.spawn(function()
		local template = Make.get(look, Slices.new(), {
			far = far and true,
			crowd = far == "crowd",
			side = side or (if far then 256 else Live.side()),
			live = true,
		})
		if done then
			done(template)
		end
	end)
end

function Make.ready(look: Any, far: any): boolean
	local own = known[Make.shape(look)]
	local template = own and own[if far == "crowd" then "crowdLive" elseif far then "farLive" else "nearLive"]
	return template ~= nil and template.ready
end

function Make.rows(template: Any, name: string, rest: () -> ()): Any
	local all = template.rows
	local own = all[name]
	if own ~= nil then
		return own
	end
	all[name] = false -- being painted
	local side = template.side
	local pixels = template.over(Wear.Face.paint(template.face, name, side, nil, rest))
	rest()
	local first = all.neutral
	local from, to = 0, side - 1
	if first then
		-- Only what is different: brows, eyes, mouth. Half of it need not be kept or sent.
		local function same(y: number): boolean
			for at = y * side * 4, (y + 1) * side * 4 - 4, 4 do
				if buffer.readu32(pixels, at) ~= buffer.readu32(first.pixels, at) then
					return false
				end
			end
			return true
		end
		while from < to and same(from) do
			from += 1
		end
		while to > from and same(to) do
			to -= 1
		end
		rest()
	end
	own = { pixels = pixels, from = from, count = to - from + 1, side = side }
	if own.count < side then
		own.pixels = buffer.create(own.count * side * 4)
		buffer.copy(own.pixels, 0, pixels, from * side * 4, own.count * side * 4)
	end
	all[name] = own
	return own
end

-- What the head throws on the picture around the eyes, laid over white; false: nothing.
local function white(template: Any): any
	if template.white == nil then
		local side = template.side
		local pixels = buffer.create(side * side * 4)
		buffer.fill(pixels, 0, 255)
		template.over(pixels)
		-- The eyes lie between a fifth and four fifths of its height.
		template.white = false
		for at = side // 5 * side * 4, side * 4 // 5 * side * 4, 4 do
			if buffer.readu32(pixels, at) % 16777216 ~= 0xFFFFFF then
				template.white = pixels
				break
			end
		end
	end
	return template.white or nil
end

function Make.eyes(template: Any, name: string, rest: () -> ()): Any
	local own = template.eyes[name]
	if own ~= nil then
		return own
	end
	template.eyes[name] = false -- being painted
	local options = { rest = rest, over = white(template) }
	rest()
	own = {}
	for i = 1, 2 do
		own[i] = Wear.Gaze.new(template.face, name, template.side, i, options)
		own.pupil = own.pupil or own[i].pupil
	end
	template.eyes[name] = own
	Make.use(template, name)
	return own
end

-- Eleven faces at most, and the eyes of six: 7 MB of her own, a quarter of a quarter for somebody else.
local FACES, EYES = 11, 6

function Make.use(template: Any, name: string)
	local used = template.used
	used[name] = os.clock()
	local less = if template.side <= CROWD then 2 else 1 -- thirty of them: small ones are painted again in no time
	for _, pair in { { template.rows, FACES // less }, { template.eyes, EYES // less } } do
		local count, oldest = 0, nil
		for other, one in pair[1] do
			if one then
				count += 1
				if
					other ~= "neutral"
					and other ~= name
					and (not oldest or (used[other] or 0) < (used[oldest] or 0))
				then
					oldest = other
				end
			end
		end
		if count > pair[2] and oldest then
			pair[1][oldest] = nil
		end
	end
end

function Make.face(template: Any, name: string, rest: () -> ()): Any
	local faces = template.faces
	local face = faces[name]
	if face == nil then
		faces[name] = false -- being painted
		face = Fill.picture(Wear.Face.paint(template.face, name, template.side), template.side, rest)
		faces[name] = face
	end
	return face
end

function Make.forget(look: Any)
	for key, template in table.clone(known[Make.shape(look)] or {}) do
		if not template.ready then
			continue
		end
		if template.users > 0 then
			template.gone = true
		else
			local at = table.find(idle[key], template)
			if at then
				table.remove(idle[key], at)
			end
			drop(template)
		end
	end
end

return Make
