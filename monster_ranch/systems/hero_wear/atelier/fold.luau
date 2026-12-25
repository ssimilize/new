--!native
--!optimize 2
--[[
	From how she stands in the drawing (arms down) to the pose in which the game binds clothes to bones (arms out).
		lune run systems/hero_wear/atelier/fold <set>        called by pack.py
	build/tailor/<set>/fold.json { { bind, at, count } } and stand.bin { x, y, z, nx, ny, nz } -> bind.bin, the same
	A corner's bones depend on where it is in the bind pose, and that on its bones: found in a few rounds.
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local Loader = require("../../../scripts/runtime/Loader")
local V3, CFrame = roblox.Vector3, require("../../../scripts/runtime/FixedCFrame")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear = Loader.get("Packages.Wear")
local Cloth = Loader.get("Systems.HeroWear.Build.Cloth")
local Figure = Wear.Figure

local home = "build/tailor/" .. process.args[1]
local jobs = serde.decode("json", fs.readFile(home .. "/fold.json"))
local text = fs.readFile(home .. "/stand.bin")
local from = buffer.fromstring(text)
local to = buffer.create(#text)

local PLAINLY = { leftshoulder = V3.new(4, 0, -13), rightshoulder = V3.new(4, 0, 13) }
local now = Figure.solve(CFrame.new(0, Figure.FOOT, 0), PLAINLY, {})
local rows = {}
for i in Figure.JOINTS do
	rows[i] = { Figure.warp(now, CFrame.new(), i):GetComponents() }
end

-- Undoes a mixture of warps: m = { place, nine numbers }.
local function back(m: { number }, x: number, y: number, z: number, way: boolean): (number, number, number)
	local a, b, c, d, e, f, g, h, i = m[4], m[5], m[6], m[7], m[8], m[9], m[10], m[11], m[12]
	local det = a * (e * i - f * h) - b * (d * i - f * g) + c * (d * h - e * g)
	if not way then
		x, y, z = x - m[1], y - m[2], z - m[3]
	end
	return ((e * i - f * h) * x + (c * h - b * i) * y + (b * f - c * e) * z) / det,
		((f * g - d * i) * x + (a * i - c * g) * y + (c * d - a * f) * z) / det,
		((d * h - e * g) * x + (b * g - a * h) * y + (a * e - b * d) * z) / det
end

local w = Wear.new({ main = 0 })
local worst = 0
for _, job in jobs do
	local bind = Cloth.bind(w, job.bind)
	local out, m = table.create(16, 0), table.create(12, 0)
	for n = 0, job.count - 1 do
		local at = (job.at + n * 6) * 4
		local x, y, z = buffer.readf32(from, at), buffer.readf32(from, at + 4), buffer.readf32(from, at + 8)
		local px, py, pz = x, y, z
		local moved = 1
		for round = 1, 24 do
			local ids, shares = Wear.Bind.pack(out, bind(px, py, pz, out))
			for k = 1, 12 do
				m[k] = 0
			end
			for k, id in ids do
				for c = 1, 12 do
					m[c] += rows[id][c] * shares[k]
				end
			end
			local ax, ay, az = back(m, x, y, z, false)
			moved = math.abs(ax - px) + math.abs(ay - py) + math.abs(az - pz)
			local soft = if round < 8 then 1 else 0.5
			px, py, pz = px + (ax - px) * soft, py + (ay - py) * soft, pz + (az - pz) * soft
			if moved < 1e-4 then
				break
			end
		end
		worst = math.max(worst, moved)
		local a, b, c = back(
			m,
			buffer.readf32(from, at + 12),
			buffer.readf32(from, at + 16),
			buffer.readf32(from, at + 20),
			true
		)
		local long = math.max(math.sqrt(a * a + b * b + c * c), 1e-6)
		for k, value in { px, py, pz, a / long, b / long, c / long } do
			buffer.writef32(to, at + k * 4 - 4, value)
		end
	end
end
fs.writeFile(home .. "/bind.bin", to)
print(string.format("folded %d garments, the worst corner misses by %.4f studs", #jobs, worst))
