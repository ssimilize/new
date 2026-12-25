-- Does one stand on the skin one sees? The lying dog of Toon Meadows: the drawn skin of every piece against Dog.top, every 3 studs.
--   lune run systems/land/tools/skin [x z reach]      with a place: every point there
--   lune run systems/land/tools/skin -- write         puts it into shared/DogSkin.luau, which Dog.lying reads: again after every change of a
--                                                     piece of him (Kit/hound, Kit/hound_head, world_toon Kit/dog, Dog.skin, Dog.LIMBS, HEAD, PAWS, TAIL)
local fs = require("@lune/fs")
local process = require("@lune/process")
local luau = require("@lune/luau")
local Loader = require("../../../scripts/runtime/Loader")
local FixedCFrame = require("../../../scripts/runtime/FixedCFrame")
local Vector3, CFrame = (require("@lune/roblox") :: any).Vector3, FixedCFrame :: any
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local get = Loader.get
local Dog, Ground, Recipes =
	get("Systems.Land.Dog"), get("Systems.Land.Ground"), get("Packages.Craft.Recipes")
get("Systems.Land.Things") -- it says that one stands on him
local args = table.clone(process.args)
if args[1] == "--" then
	table.remove(args, 1)
end
-- What a module of the client sets down: the real source, a kit that only writes it down, and a purse that is never empty.
local up = {}
local fake = {
	Prefs = {
		Quality = function()
			return 3
		end,
	},
	World = {
		Kit = {
			Put = function(_, name, at, options)
				local thing = { name = name, at = at, scale = options.scale }
				function thing:PivotTo(to)
					self.at = to
				end
				function thing:GetPivot()
					return self.at
				end
				up[thing] = true
				return thing
			end,
			Drop = function(_, thing)
				up[thing] = nil
			end,
			Expect = function()
				return true
			end,
		},
	},
}
local function client(name)
	local env = {
		game = Loader.game,
		require = Loader.require,
		script = { Parent = {} },
		Vector3 = Vector3,
		CFrame = CFrame,
	}
	local source = fs.readFile("systems/land/src/client/" .. name .. ".luau")
	source = string.gsub(source, "require%(script%.Parent%.Roof%)", "{ floor = function() return false end }")
	source = string.gsub(
		source,
		'require%(game:GetService%("Players"%)[^\n]+Cover%)',
		"{ Work = function() return function() return true end end }"
	)
	return luau.load(luau.compile(source), { debugName = name, environment = env })()
end
-- The dog of Toon Meadows as he sleeps, or as somebody leans on him from there.
local function hound(lean)
	table.clear(up)
	local Dog = get("Systems.Land.Dog")
	Dog.Leant = nil
	Dog.set(5)
	local it = client("Hound").new(fake)
	Dog.Leant = lean and { at = 0, x = tonumber(lean[1]), z = tonumber(lean[2]) }
	Dog.set(5)
	it:Step(5, 5, Vector3.new(0, 5000, 0))
	Dog.Leant = nil
	Dog.set(5)
	return up
end

local STEP = 3
local SKIP = { "fur", "woods", "tag", "rails", "thighs_fur" }
local made = {}
for _, entry in Recipes.collect(Loader.game:GetService("ReplicatedStorage").Systems) do
	made[entry.name] = entry
end
local skin, lid, who = {}, {}, {} -- [cell] = height
local function cell(i, j)
	return i * 10000 + j
end
for thing in hound() do
	local skip = false
	for _, word in SKIP do
		skip = skip or string.find(thing.name, word) ~= nil
	end
	if not skip and thing.at.Position.Y < 500 then
		for _, piece in Recipes.compute(made[thing.name]).pieces do
			local s, scale = piece.shape, thing.scale or 1
			local x, y, z = {}, {}, {}
			for n = 1, #s.x do
				local p = thing.at:PointToWorldSpace(Vector3.new(s.x[n], s.y[n], s.z[n]) * scale)
				x[n], y[n], z[n] = p.X, p.Y, p.Z
			end
			for n = 1, #s.f, 3 do
				local a, b, c = s.f[n], s.f[n + 1], s.f[n + 2]
				local area = (x[b] - x[a]) * (z[c] - z[a]) - (x[c] - x[a]) * (z[b] - z[a]) -- negative: it looks up
				if math.abs(area) > 1e-6 then
					local into = if area < 0 then skin else lid
					for i = math.ceil(math.min(x[a], x[b], x[c]) / STEP), math.floor(math.max(x[a], x[b], x[c]) / STEP) do
						for j = math.ceil(math.min(z[a], z[b], z[c]) / STEP), math.floor(math.max(z[a], z[b], z[c]) / STEP) do
							local px, pz = i * STEP, j * STEP
							local u = ((x[b] - px) * (z[c] - pz) - (x[c] - px) * (z[b] - pz)) / area
							local v = ((x[c] - px) * (z[a] - pz) - (x[a] - px) * (z[c] - pz)) / area
							local w = 1 - u - v
							if u >= 0 and v >= 0 and w >= 0 then
								local h = u * y[a] + v * y[b] + w * y[c]
								local k = cell(i, j)
								if h > (into[k] or -math.huge) then
									into[k] = h
									if into == skin then
										who[k] = thing.name
									end
								end
							end
						end
					end
				end
			end
		end
	end
end
if args[1] == "write" then
	-- A letter pair for each point: hundredths of a stud in a number system of 90; "~" and a pair: so many points without him.
	local W, H, X, Z = 209, 211, -101, -95 -- points across and down, the first one in steps
	local function pair(n: number): string
		return string.char(35 + n // 90, 35 + n % 90)
	end
	local out, gap = {}, 0
	local function flush()
		while gap > 0 do
			local n = math.min(gap, 8000)
			table.insert(out, "~" .. pair(n))
			gap -= n
		end
	end
	for j = 0, H - 1 do
		for i = 0, W - 1 do
			local h = skin[cell(X + i, Z + j)]
			if h and h > 0.02 then
				flush()
				table.insert(out, pair(math.min(8099, math.round(h * 50))))
			else
				gap += 1
			end
		end
	end
	flush()
	local text = table.concat(out)
	local lines = {}
	for i = 1, #text, 110 do
		table.insert(lines, string.sub(text, i, i + 109))
	end
	fs.writeFile(
		"systems/land/src/shared/DogSkin.luau",
		"-- Written by systems/land/tools/skin.luau (lune run systems/land/tools/skin -- write): how high the lying dog of Toon Meadows is, as he is drawn.\n"
			.. string.format(
				"return { step = %d, wide = %d, deep = %d, x = %d, z = %d, skin = [=====[\n%s\n]=====] }\n",
				STEP,
				W,
				H,
				X * STEP,
				Z * STEP,
				table.concat(lines, "\n")
			)
	)
	print("written", #text)
	return
end
local sums = {}
for k, h in skin do
	local i = math.round(k / 10000)
	local j = k - i * 10000
	local x, z = i * STEP, j * STEP
	local walk = Ground.Height(x, z)
	if h > Ground.Floor(x, z) + 0.3 then
		local sum = sums[who[k]] or { n = 0, sinks = 0, floats = 0, deep = 0, high = 0, lid = 0 }
		sums[who[k]] = sum
		sum.n += 1
		table.insert(sum, h - walk)
		local off = h - walk
		if off > 0.5 then
			sum.sinks += 1
		elseif off < -1.5 then
			sum.floats += 1
		end
		if off > sum.deep then
			sum.deep, sum.at = off, string.format("%d,%d", x, z)
		end
		sum.high = math.max(sum.high, -off)
		sum.lid = math.max(sum.lid, if lid[k] and lid[k] - h < 4 then lid[k] - h else 0)
		if
			args[1]
			and math.abs(x - tonumber(args[1])) < tonumber(args[3])
			and math.abs(z - tonumber(args[2])) < tonumber(args[3])
		then
			print(x, z, string.format("skin %.1f walk %.1f lid %.1f", h, walk, (lid[k] or h) - h), who[k])
		end
	end
end
for name, sum in sums do
	table.sort(sum)
	print(
		string.format(
			"%-22s %5d points, sinks at %4d (most %.1f at %s), floats at %4d (most %.1f), line over it %.1f; a tenth / half / nine tenths: %.1f %.1f %.1f",
			name,
			sum.n,
			sum.sinks,
			sum.deep,
			sum.at or "-",
			sum.floats,
			sum.high,
			sum.lid,
			sum[math.ceil(#sum * 0.1)],
			sum[math.ceil(#sum * 0.5)],
			sum[math.ceil(#sum * 0.9)]
		)
	)
end
