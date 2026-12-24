--[[
	How a thing in her hand stands, in numbers, without a picture: lune run systems/hero_wear/tools/stance justincase neverdry
	For each pose: where its top (+Y), its right (+X) and its front (-Z) look in the world (x: her right, y: up, z: behind her), how
	broad its picture is from ahead and from her right side (1 = flat before the eye, 0 = edge-on), and how much of her face it hides
	from ahead (a face is an oval with 100 places). A judge names a thing across the mouth every time.
]]
local process = require("@lune/process")
local fs = require("@lune/fs")
local Loader = require("../../../scripts/runtime/Loader")
local roblox = require("@lune/roblox")
local CFrame, Vector3 = roblox.CFrame, roblox.Vector3
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear = Loader.get("Packages.Wear")
local PALETTES = Loader.get("Systems.HeroWings.Palettes")
local Poses, Figure, Sway = Wear.Poses, Wear.Figure, Wear.Sway

local function find(id: string): any
	for _, folder in fs.readDir("systems") do
		if
			string.sub(folder, 1, 4) == "hero"
			and fs.isFile("systems/" .. folder .. "/src/shared/Wear/hand/" .. id .. ".luau")
		then
			local system = string.gsub("_" .. folder, "_(%l)", string.upper)
			return Loader.get("Systems." .. system .. ".Wear.hand." .. id)
		end
	end
	error("no thing called " .. id)
end

for _, id in process.args do
	local piece = find(id)
	local w = Wear.new((PALETTES[piece.set] or PALETTES.stillwet).colours)
	w.flat = "cloth"
	w:Make(piece, PALETTES[piece.set] or PALETTES.stillwet)
	local hero = w:Finish()
	local own
	for _, chain in hero.chains do
		own = if chain.name == "held" then chain else own
	end
	print(id)
	for _, name in { "stand", "walk", "ready", "cheer", "gather", "carry" } do
		local mover, sway = Poses.new(name), Sway.new(hero.chains)
		mover.Hold = true
		mover:Set(name)
		local out = Figure.rest()
		for _ = 1, 84 do
			mover:Step(1 / 60)
			Figure.solve(mover:Root(CFrame.new()), mover.angles, out)
			sway:Step(1 / 60, out, { wings = mover.wings, hands = mover.hands, wind = Vector3.zero })
		end
		local at = sway.warps[own.bones[1]].Rotation * w.Hand.HOLD.Rotation
		local top, right, front = at.YVector, at.XVector, -at.ZVector
		-- The face: an oval ahead of the head's middle, in the head's own axes.
		local head = Figure.warp(out, CFrame.identity, Figure.INDEX.neck)
		local skull = head * Figure.M.head
		local hidden, seen = {}, 0
		local eye = Vector3.new(skull.X, skull.Y, skull.Z - 14)
		for _, group in hero.groups do
			if group.ink then
				continue
			end
			local v, c, spots = group.vertices, group.centre, {}
			for n = 1, #v // 3 do
				local x = Vector3.new(v[n * 3 - 2] + c.X, v[n * 3 - 1] + c.Y, v[n * 3] + c.Z)
				local sum = Vector3.zero
				for k, bone in group.ids[n] do
					if sway.warps[bone] then
						sum += sway.warps[bone] * x * group.shares[n][k]
					end
				end
				spots[n] = sum
			end
			local f = group.face
			for i = 1, #f, 3 do
				local a, b, d = spots[f[i]], spots[f[i + 1]], spots[f[i + 2]]
				if not (a and b and d) or (a.Z + b.Z + d.Z) / 3 > skull.Z then
					continue
				end
				for g = 0, 6 do
					for h = 0, 6 - g do
						local p = a * (g / 6) + b * (h / 6) + d * ((6 - g - h) / 6)
						local share = (eye.Z - skull.Z + 0.8) / (eye.Z - p.Z)
						local u = (eye.X + (p.X - eye.X) * share - skull.X) / 0.86
						local q = (eye.Y + (p.Y - eye.Y) * share - skull.Y + 0.22) / 0.62
						if u * u + q * q < 1 then
							local key = math.floor((u + 1) * 5.6) * 100 + math.floor((q + 1) * 5.6)
							if not hidden[key] then
								hidden[key] = true
								seen += 1
							end
						end
					end
				end
			end
		end
		print(
			string.format(
				"  %-7s top %5.2f %5.2f %5.2f   right %5.2f %5.2f %5.2f   ahead %.2f  side %.2f   hides %d of 100",
				name,
				top.X,
				top.Y,
				top.Z,
				right.X,
				right.Y,
				right.Z,
				math.abs(front.Z),
				math.abs(front.X),
				seen
			)
		)
	end
end
