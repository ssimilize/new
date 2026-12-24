--!native
--!optimize 2
--[[
	The back of a hero, quickly and without a browser.

		lune run systems/hero_wings/tools/back <look> <views> [out] [seconds]
	Several views in one go: "sheet,wear,flight"; then out is the name before the view (hw_surge -> hw_surge_wear). She is dressed and
	painted once for all of them; only "far" is another hero and stands alone.
	look    a set ("surge": its colours, all pieces that say set = "surge", a plain suit for the rest) or a look of
	        systems/hero Looks; "+wings/ember+tail/fox" puts other pieces on, "-hair" takes a slot off
	views   sheet    front, three-quarter, side, back, as large as in the drawn sheet (tools/beside.py lays both together)
	        flight   the camera of the flight: gliding, beating up and down, the dive; from near, and as large as on a phone
	        poses    stand, run, ready, brace, tuck, fall, open, land, cheer, power, gather, carry
	        beat     eight moments of one stroke, from behind and below
	        rest     eight moments of standing still, from behind (seconds: how long)
	        back     large, from behind, from the side, from above and from below
	        far      the version for others, front and back
	        film     in motion: walking from the front and from behind, running from the side, a hop, sitting, a wave: does cloth
	                 go through legs, does anything open that is closed in the bind pose
	        wear     the clothes alone, large (systems/hero_wear/tools/beside.py lays the sheet above it)
	SKY=toon|moon|clay|paper   TALL=7: studs from below to above in sheet and rest   INK=gold|neon   NEAR=27: opening of the camera in flight and beat
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Loader = require("../../../scripts/runtime/Loader")
local draw = require("./draw")
local png = require("../../hero/tools/png")

local V3, CFrame = roblox.Vector3, require("../../../scripts/runtime/FixedCFrame")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear = Loader.get("Packages.Wear")
local Palettes = Loader.get("Systems.HeroWings.Palettes")
local Figure = Wear.Figure
local rad = math.rad

local name, set, out =
	process.args[1] or "surge",
	process.args[2] or "sheet",
	process.args[3] or "hw_" .. (process.args[2] or "sheet")
local seconds = tonumber(process.args[4])

local SKIES = {
	toon = { { 84, 164, 245 }, { 190, 226, 250 } },
	moon = { { 22, 20, 58 }, { 74, 58, 128 } },
	clay = { { 255, 176, 120 }, { 255, 226, 186 } },
	paper = { { 218, 218, 220 }, { 218, 218, 220 } },
}

-- ─── The look ────────────────────────────────────────────────────────────────────────

local places, of = {}, {}
for _, folder in fs.readDir("systems") do
	local home = "systems/" .. folder .. "/src/shared/Wear"
	if string.sub(folder, 1, 4) == "hero" and fs.isDir(home) then
		local system = string.gsub("_" .. folder, "_(%l)", string.upper)
		for _, slot in fs.readDir(home) do
			for _, file in if fs.isDir(home .. "/" .. slot) then fs.readDir(home .. "/" .. slot) else {} do
				local id = string.match(file, "^(%w+)%.luau$")
				if id then
					places[slot .. "/" .. id] = "Systems." .. system .. ".Wear." .. slot .. "." .. id
				end
			end
		end
	end
end
for path in places do
	table.insert(of, path)
end
table.sort(of)
local function piece(path: string): any
	return Loader.get(places[path] or error("no piece is called " .. path, 0))
end
local EFFECT = { aura = true, trail = true, steps = true, entrance = true, awakening = true }
local PLAIN = { hair = "hair/spark", top = "top/nova", bottom = "bottom/drift", shoes = "shoes/strider" }

local words = string.split((string.gsub(name, "%-", "+-")), "+")
local look
if Palettes[words[1]] then
	look = table.clone(Palettes[words[1]])
	look.pieces, look.body = {}, { shoes = true }
	local has = {}
	for _, path in of do
		local slot = string.match(path, "^%w+")
		if not EFFECT[slot] then
			local fine, one = pcall(piece, path)
			if not fine then
				print("broken: " .. path .. " " .. tostring(one))
			elseif one.set == words[1] and not has[slot] then
				has[slot] = true
				table.insert(look.pieces, path)
			end
		end
	end
	for slot, path in PLAIN do
		if not has[slot] then
			table.insert(look.pieces, path)
		end
	end
else
	look =
		table.clone(Loader.get("Systems.Hero.Looks")[words[1]] or error("there is no look " .. words[1], 0))
	look.pieces = table.clone(look.pieces)
end
for i = 2, #words do
	local off = string.sub(words[i], 1, 1) == "-"
	local slot = string.match(words[i], if off then "^%-(%w+)" else "^%w+")
	for n = #look.pieces, 1, -1 do
		if string.match(look.pieces[n], "^%w+") == slot then
			table.remove(look.pieces, n)
		end
	end
	if not off then
		table.insert(look.pieces, words[i])
	end
end
look.awake = process.env.AWAKE ~= nil
-- The two sets of colours every piece must stand: white with gold, black with neon.
if process.env.INK == "gold" then
	look.colours = {
		skin = 0xF3C9A5,
		hair = 0xFFFDF6,
		tip = 0xF2C04A,
		main = 0xFFFDF6,
		second = 0xEFE6D2,
		accent = 0xF2C04A,
		metal = 0xF2C04A,
		glow = 0xFFE58A,
	}
elseif process.env.INK == "neon" then
	look.colours = {
		skin = 0xC98D6B,
		hair = 0x17181F,
		tip = 0x19F0C8,
		main = 0x17181F,
		second = 0x2B2D3A,
		accent = 0x19F0C8,
		metal = 0xFF3FA4,
		glow = 0xFF3FA4,
	}
end

local began = os.clock()
local many = string.split(set, ",")
local far = set == "far"
local hero = Wear.dress(look, piece, far)
for _, why in hero.failed or {} do
	print("FAILED " .. why)
end
local mine = {}
for _, one in hero.pieces do
	for _, path in look.pieces do
		if one.piece and string.match(path, "/(%w+)") == one.piece then
			local sum = mine[path] or { 0, 0 }
			mine[path] = sum
			sum[1] += one.triangles
			sum[2] += one.ink
		end
	end
end
local said = {}
for path, sum in mine do
	table.insert(said, string.format("%s %d+%d", path, sum[1], sum[2]))
end
table.sort(said)
print(
	string.format(
		"%s: %d triangles, %d bones, %.2f s | %s",
		name,
		hero.triangles,
		hero.bones,
		os.clock() - began,
		table.concat(said, "  ")
	)
)

-- ─── The views ───────────────────────────────────────────────────────────────────────

-- Runs a pose for a while; way(t) = the CFrame of her feet.
-- Without a pose she stands as in the drawn sheets, straight.
local PLAINLY = { leftshoulder = V3.new(4, 0, -13), rightshoulder = V3.new(4, 0, 13) }
local FOLDED = { up = -20, sweep = 6, bend = -10, beat = 2.5, pace = 1.6, flat = 0 }
local function live(poses: { any }?, way: (number) -> any, wind: any): (any, any, any)
	if not poses then
		local sway = Wear.Sway.new(hero.chains)
		local now = Figure.solve(CFrame.new(0, Figure.FOOT, 0), PLAINLY, {})
		for _ = 1, 40 do
			sway:Step(1 / 60, now, { wings = FOLDED, wind = wind })
		end
		return now, table.clone(sway.warps), "neutral"
	end
	local mover, sway = Wear.Poses.new(poses[1][1]), Wear.Sway.new(hero.chains)
	local now, t = {}, 0
	for _, one in poses do
		mover:Set(one[1])
		for _ = 1, math.max(1, math.ceil(one[2] * 60)) do
			t += 1 / 60
			mover:Step(1 / 60)
			now = Figure.solve(mover:Root(way(t)), mover.angles, {})
			sway:Step(1 / 60, now, {
				wings = mover.wings,
				hands = mover.hands,
				wind = wind,
				lift = if process.env.AWAKE then 0.3 else 0,
			})
		end
	end
	return now, table.clone(sway.warps), mover.face
end

local function orbit(at: any, yaw: number, up: number, far_: number): any
	return CFrame.new(at)
		* CFrame.Angles(0, rad(yaw), 0)
		* CFrame.Angles(rad(-up), 0, 0)
		* CFrame.new(0, 0, far_)
end
local function away(tall: number, fov: number): number
	return tall / 2 / math.tan(rad(fov / 2))
end
local function still(yaw: number, more: any?): any
	local o = more or {}
	local tall, fov = o.tall or tonumber(process.env.TALL) or 7, 16
	local now, warps, face = live(if o.pose then { { o.pose, o.after or 1.2 } } else nil, function()
		return CFrame.new()
	end, o.wind)
	return {
		now = now,
		warps = warps,
		face = o.face or face,
		eye = orbit(o.at or V3.new(0, tall / 2 - 0.45, 0), yaw, o.up or 4, away(tall, fov)),
		fov = fov,
		wide = o.wide or 400,
		high = o.high or 533,
		sky = SKIES[process.env.SKY or "paper"],
	}
end

-- systems/flight/src/client/Film.luau, climb and dive, for one who flies in the middle.
local function flight(pose: string, pitch: number, after: number, sky: string, near: number?): any
	local way = CFrame.Angles(rad(pitch), 0, 0)
	local speed = if pose == "dive" then 62 else 44
	local function frame(t: number): any
		return way * CFrame.new(0, 0, -speed * t)
	end
	local list = if pose == "dive" then { { "fly", 0.6 }, { "dive", after } } else { { pose, after } }
	local whole = 0
	for _, one in list do
		whole += math.max(1, math.ceil(one[2] * 60)) / 60
	end
	local now, warps, face = live(list, function(t)
		return frame(t) * CFrame.new(0, -2.86, 0)
	end)
	local middle = frame(whole).Position
	local down = pose == "dive"
	local steep = if down then math.max(pitch + 8, -68) else math.min(pitch - 26, 52)
	local look = V3.new(0, math.sin(rad(steep)), -math.cos(rad(steep)))
	local from = middle - look * (if down then 17 else 14.5)
	local right = V3.new(1, 0, 0)
	local eye = CFrame.fromMatrix(from, right, right:Cross(look), -look)
	local fov = if down then 80 else 79
	if near then
		eye = CFrame.fromMatrix(from + V3.new(0, 0.2, 0), right, right:Cross(look), -look)
		fov = near
	else
		eye *= CFrame.Angles(rad(if down then -2 else 10), 0, 0)
	end
	return {
		now = now,
		warps = warps,
		face = face,
		eye = eye,
		fov = fov,
		wide = if near then 420 else 568,
		high = if near then 420 else 320,
		sky = SKIES[sky],
	}
end

local near = tonumber(process.env.NEAR) or 27

local function show(set: string, out: string)
	local views, columns = {}, 4
	if set == "sheet" or set == "far" then
		views = { still(180), still(145), still(90), still(0) }
	elseif set == "wear" then
		for i, yaw in { 180, 145, 90, 0 } do
			views[i] = still(yaw, { tall = 3.4, wide = 525, high = 800, up = 0, at = V3.new(0, 1.7, 0) })
		end
	elseif set == "back" then
		local o = { tall = 4.6, wide = 520, high = 520, at = V3.new(0, 2.9, 0) }
		local function with(more: any): any
			local new = table.clone(o)
			for key, value in more do
				new[key] = value
			end
			return new
		end
		views = {
			still(0, with({})),
			still(-50, with({})),
			still(60, with({})),
			still(-15, with({ up = -40 })),
			still(20, with({ up = 50 })),
			still(180, with({})),
		}
		columns = 3
	elseif set == "flight" then
		for _, sky in { "toon", "moon", "clay" } do
			table.insert(views, flight("fly", 58, 1.05, sky, near))
			table.insert(views, flight("fly", 40, 1.6, sky, near))
			table.insert(views, flight("dive", -66, 1, sky, near - 3))
		end
		columns = 3
	elseif set == "phone" then
		for _, sky in { "toon", "moon", "clay" } do
			table.insert(views, flight("fly", 58, 1.05, sky))
			table.insert(views, flight("dive", -66, 1, sky))
		end
		columns = 2
	elseif set == "beat" then
		for i = 0, 7 do
			table.insert(
				views,
				flight(
					process.env.POSE or "fly",
					50,
					1.2 + i * (seconds or 1.12) / 8,
					process.env.SKY or "toon",
					near
				)
			)
		end
	elseif set == "rest" then
		for i = 0, 7 do
			table.insert(
				views,
				still(
					tonumber(process.env.YAW) or 0,
					{ after = 1 + i * (seconds or 4) / 8, pose = process.env.POSE or "stand" }
				)
			)
		end
	elseif set == "poses" then
		local list = {
			{ "stand", -30 },
			{ "run", -60 },
			{ "ready", -40 },
			{ "brace", -30 },
			{ "tuck", -40 },
			{ "fall", -30, V3.new(0, 18, 0) },
			{ "open", 0, V3.new(0, 8, 0) },
			{ "land", -40 },
			{ "cheer", 0 },
			{ "power", 180 },
			{ "gather", 150 },
			{ "carry", 160 },
		}
		for _, one in list do
			table.insert(
				views,
				still(one[2], {
					pose = one[1],
					wind = one[3],
					tall = 8.6,
					wide = 400,
					high = 440,
					at = V3.new(0, 3.1, 0),
					after = 1.4,
				})
			)
		end
	elseif set == "film" then
		-- { pose, from where, after how many seconds, from how high }
		local list = {}
		for i = 0, 3 do
			table.insert(list, { "walk", 150, 1.6 + i * 0.17 })
		end
		for i = 0, 3 do
			table.insert(list, { "walk", -25, 1.7 + i * 0.17 })
		end
		for i = 0, 3 do
			table.insert(list, { "run", if i % 2 == 0 then 95 else 170, 1.2 + i * 0.11 })
		end
		for _, one in
			{ { "sit", 150, 1.6 }, { "sit", -30, 1.6, 20 }, { "hop", 160, 1.1 }, { "wave", 190, 1.3 } }
		do
			table.insert(list, one)
		end
		for _, one in list do
			table.insert(
				views,
				still(one[2], {
					pose = if Wear.Poses.ROWS[one[1]] then one[1] else "run",
					after = one[3],
					up = one[4],
					tall = 5.4,
					wide = 380,
					high = 400,
					at = V3.new(0, 2.1, 0),
				})
			)
		end
	else
		error("no views are called " .. set, 0)
	end

	columns = math.min(columns, #views)
	local wide, high = views[1].wide, views[1].high
	local rows = math.ceil(#views / columns)
	local sheet = buffer.create(columns * wide * rows * high * 4)
	for i, view in views do
		local one = draw(hero, Wear, view)
		local x, y = (i - 1) % columns * wide, (i - 1) // columns * high
		for row = 0, high - 1 do
			buffer.copy(sheet, ((y + row) * columns * wide + x) * 4, one, row * wide * 4, wide * 4)
		end
	end
	png("build/shots/" .. out .. ".png", sheet, columns * wide, rows * high)
	print(string.format("%.1f s: build/shots/%s.png", os.clock() - began, out))
end

for _, one in many do
	show(one, if #many > 1 then out .. "_" .. one else out)
end
