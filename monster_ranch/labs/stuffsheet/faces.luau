--[[
	Looks for what lies over an eye or a mouth, without a picture: all 36 families, four bodies, nine stuffs, by numbers.

		python tools/line.py <lane> + view ! lune run labs/stuffsheet/faces -- ink plush jelly
		lune run labs/stuffsheet/faces -- jelly --form 2 --line staticat --all
	    words = stuffs (none = all nine)     --all = also what is fine      --far = the light bodies

	From every spot of every drawing of the face a ray goes out along its normal and one to whoever stands in front of her. What the
	plain body has in the way (a lash, a curl of hair) does not count; what the stuff puts there does. A clear skin is not in the way.
	One line for each body with something in the way: how much of which drawing, and what lies there. At the end how many triangles
	the largest of each stuff has, and how much colour is left (1 = as much as the plain body).
	It sees her as she was built: what a chewing mouth does is on film only.
]]

local process = require("@lune/process")

local ROOT = string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")
local Loader = require("../../scripts/runtime/Loader")
local Native = require("./native")
Loader.init(ROOT)
Native.load(Loader, {
	"core/client/Critters/Stuffs/Form.luau",
	"core/client/Critters/Stuffs/Recipes.luau",
	"core/client/Critters/Unpack.luau",
})
local TestKernel = require("../../scripts/runtime/TestKernel")
local ClientHarness = require("../../scripts/runtime/ClientHarness")

local want: any = { stuffs = {}, forms = { "1", "2", "3", "4" } }
local words = process.args
for i, word in words do
	local before = words[i - 1]
	if before == "--form" then
		want.forms = { want.forms[tonumber(word) :: number] }
	elseif before == "--line" then
		want.line = word
	elseif word == "--all" or word == "--far" then
		want[string.sub(word, 3)] = true
	elseif string.sub(word, 1, 2) ~= "--" then
		want.stuffs[word] = true
	end
end

local h = TestKernel.new({ systems = {} })
local c: any = ClientHarness.new(h, h:Join(), { noBoot = true })
local Critters = c.core.Critters
local Shapes = c:require(Critters.Shapes)
local Recipes = c:require(Critters.Stuffs.Recipes)
local Lines = c.world.game:GetService("ReplicatedStorage").Content.Lines

local rigOf = Shapes.rig
Shapes.rig = function(...)
	local rig = rigOf(...)
	return rig and Native.convert(rig)
end

local V, dot, cross, long = vector.create, vector.dot, vector.cross, vector.magnitude
local lower, upper = vector.min, vector.max
local CELL, FAR, MUCH = 0.05, 0.14, 0.04 -- how far something may hang before the face; the share that is worth a line

local function none() end

-- Triangles in a net of cells, only those near `box`.
local function net(low, high)
	local cells = {}
	local function key(x, y, z)
		return x * 1048576 + y * 1024 + z
	end
	local self = {}
	function self.add(places, faces, name)
		for _, f in faces do
			local a, b, d = places[f[1]], places[f[2]], places[f[3]]
			local lo, hi = lower(a, b, d), upper(a, b, d)
			if
				hi.X < low.X
				or hi.Y < low.Y
				or hi.Z < low.Z
				or lo.X > high.X
				or lo.Y > high.Y
				or lo.Z > high.Z
			then
				continue
			end
			lo, hi = upper(lo, low), lower(hi, high)
			local one = { a, b - a, d - a, name }
			for x = lo.X // CELL, hi.X // CELL do
				for y = lo.Y // CELL, hi.Y // CELL do
					for z = lo.Z // CELL, hi.Z // CELL do
						local k = key(x, y, z)
						local list = cells[k]
						if list then
							table.insert(list, one)
						else
							cells[k] = { one }
						end
					end
				end
			end
		end
	end
	-- What the ray meets that is turned towards whoever looks: its name.
	function self.hit(from, way): string?
		local seen, last = {}, nil
		for step = 0, FAR, CELL / 2 do
			local p = from + way * step
			local k = key(p.X // CELL, p.Y // CELL, p.Z // CELL)
			if k == last then
				continue
			end
			last = k
			for _, one in cells[k] or {} do
				if seen[one] then
					continue
				end
				seen[one] = true
				local e1, e2 = one[2], one[3]
				local n = cross(e1, e2)
				local facing = dot(n, way)
				if facing <= 0 then
					continue
				end
				local q = one[1] - from
				local t = dot(n, q) / facing
				if t < 0.0015 or t > FAR then
					continue
				end
				local r = cross(way, q)
				local u, v = -dot(e2, r) / facing, dot(e1, r) / facing
				if u >= 0 and v >= 0 and u + v <= 1 then
					return one[4]
				end
			end
		end
		return nil
	end
	return self
end

local function check(line: string, form: string, stuff: string, plain: any)
	local shape = Recipes.shape(line, form, stuff, want.far == true, none)
	local bones = shape.rig.bones
	-- The spots.
	local spots, low, high = {}, V(9, 9, 9), V(-9, -9, -9)
	for _, draw in shape.body.draws do
		local part = draw.part
		if part.name == "body" and #shape.body.draws > 1 then
			continue -- the skin around a mouth: its rim goes in under the rest
		end
		for _, f in draw.faces do
			local a, b, d = part.places[f[1]], part.places[f[2]], part.places[f[3]]
			local n = cross(b - a, d - a)
			if long(n) > 1e-7 then
				local mid = (a + b + d) / 3
				local name = bones[part.bones[f[1]][1]].name
				table.insert(spots, { mid, n / long(n), long(n) / 2, name })
				low, high = lower(low, mid), upper(high, mid)
			end
		end
	end
	if #spots == 0 then
		return nil, shape
	end
	local wide = V(FAR, FAR, FAR)
	local before, after = net(low - wide, high + wide), net(low - wide, high + wide)
	-- As she was: a second reading, for the recipe has moved the skin of the first.
	for _, skin in plain.body.skins do
		before.add(skin.part.places, skin.faces, skin.name)
	end
	for _, group in shape.groups do
		if group.alone or group.name == "burr" or (group.look and (group.look.Transparency or 0) > 0) then
			continue -- burr: all fur on end, only while she is cross
		end
		for _, entry in group.entries do
			if not entry.whole then
				after.add(entry.part.places, entry.faces, entry.part.name)
			end
		end
	end
	local whole, lost, by = {}, {}, {}
	for _, spot in spots do
		local mid, n, area, name = spot[1], spot[2], spot[3], spot[4]
		whole[name] = (whole[name] or 0) + area
		for _, way in { n, vector.normalize(n + V(0, 0, -1)) } do
			if way ~= way or dot(way, n) < 0.2 then
				continue
			end
			local what = after.hit(mid, way)
			if what and not before.hit(mid, way) then
				lost[name] = (lost[name] or 0) + area
				by[what] = (by[what] or 0) + area
				break
			end
		end
	end
	local out = {}
	for name, area in lost do
		if area / whole[name] > MUCH then
			table.insert(out, string.format("%s %d%%", name, area / whole[name] * 100))
		end
	end
	table.sort(out)
	local what = {}
	for name in by do
		table.insert(what, name)
	end
	return if #out > 0 then table.concat(out, ", ") .. "  <- " .. table.concat(what, " ") else nil, shape
end

local function colour(c3): number
	return math.max(c3.X, c3.Y, c3.Z) - math.min(c3.X, c3.Y, c3.Z)
end

-- A stuff that changes nothing, to compare with.
Recipes.Of.plain = {
	tint = function(it)
		return it
	end,
	shade = function()
		return function(_, _, it)
			return it
		end
	end,
	look = {},
	move = {},
}

local bad, all = 0, 0
local rows: any = {}
for _, stuff in Recipes.List do
	if not next(want.stuffs) or want.stuffs[stuff] then
		table.insert(rows, { stuff = stuff, most = 0, fat = "", pale = {}, bad = 0, seconds = 0 })
	end
end

local function body(row: any, line: string, form: string, plain: any)
	local name, since = line .. "/" .. form, os.clock()
	local ok, text, shape = pcall(check, line, form, row.stuff, plain)
	row.seconds += os.clock() - since
	all += 1
	local said = string.format("%-6s %-14s ", row.stuff, name)
	if not ok or text then
		bad += 1
		row.bad += 1
		print(said .. (if ok then text else "BROKEN " .. string.sub(tostring(text), 1, 300)))
		if not ok then
			return
		end
	elseif want.all then
		print(said .. "fine")
	end
	local many = 0
	for _, group in shape.groups do
		for _, entry in group.entries do
			many += #entry.faces
		end
	end
	if many > row.most then
		row.most, row.fat = many, name
	end
	local shaded, shade = pcall(shape.recipe.shade, shape.k)
	if not shaded then
		return
	end
	local sum, was, n = 0, 0, 0
	for index, skin in shape.body.skins do
		for i = 1, skin.count, 7 do
			local fine, it = pcall(
				shade,
				skin.places[i],
				skin.normals[i],
				skin.colours[i],
				skin.hollow[i],
				skin.still[i],
				0
			)
			local other = plain.body.skins[index]
			if fine and type(it) == "vector" and other and other.colours[i] then
				sum += colour(it)
				was += colour(other.colours[i])
				n += 1
			end
		end
	end
	if n > 0 and was > 0 then
		table.insert(row.pale, { sum / was, name, sum / n })
	end
end

for _, row in c:require(Lines).List do
	if want.line and row.id ~= want.line or not Shapes.has(row.id) then
		continue
	end
	for _, form in want.forms do
		if Shapes.rig(row.id, form) then
			local plain = Recipes.shape(row.id, form, "plain", want.far == true, none)
			for _, one in rows do
				body(one, row.id, form, plain)
			end
		end
	end
end

for _, row in rows do
	table.sort(row.pale, function(a, b)
		return a[1] < b[1]
	end)
	local least = {}
	for i = 1, math.min(6, #row.pale) do
		local one = row.pale[i]
		table.insert(least, string.format("%s %.2f (%.2f)", one[2], one[1], one[3]))
	end
	print(
		string.format(
			"%-6s %d with something over the face, at most %d triangles (%s), %.1f s; least colour: %s",
			row.stuff,
			row.bad,
			row.most,
			row.fat,
			row.seconds,
			table.concat(least, ", ")
		)
	)
end
print(string.format("%d bodies, %d with something over the face", all, bad))
