--[[
	Every front with every back. A head of hair is a cap, a back and a front (Hair.style), and none of the three looks at
	the others. So each front and each back is made once, the cap once for every pair, and a pair is their sum: what covers
	the scalp, what hangs over the eyes, what it weighs. That is exact and a thousand pairs take seconds.

	mix_1 ... mix_4.spec take a share of the fronts each.
]]
return function(t, share: number, shares: number)
	local describe, expect = t.describe, t.expect
	local Wear = t.Package("Wear")
	local Looks = t.Shared("Hero", "Looks")
	local Files = t.Loader.dirs
	local Vector3 = t.Roblox.Vector3

	local MOST_NEAR, MOST_FAR, OVER_EYES = 10000, 3000, 0.2

	-- ─── The styles ─────────────────────────────────────────────────────────────────

	local styles, piece = {}, {}
	for _, system in Files[t.Root .. "/systems"] do
		if string.sub(system, 1, 4) == "hero" then
			local name = string.gsub("_" .. system, "_(%l)", string.upper)
			for _, file in Files[t.Root .. "/systems/" .. system .. "/src/shared/Wear/hair"] or {} do
				local id = string.match(file, "^(%w+)%.luau$")
				if id then
					piece[id] = t.Shared(name, "Wear.hair." .. id)
					table.insert(styles, id)
				end
			end
		end
	end
	table.sort(styles)

	-- ─── Rays to the middle of the head, as Pieces.luau sends them ──────────────────

	local M = Wear.Figure.M.head
	local rays = {}
	for around = 0, 345, 15 do
		-- In front the hair begins over the brows, behind it hangs over the neck.
		local low = if around <= 45 or around >= 315
			then 55
			elseif around <= 75 or around >= 285 then 40
			else 0
		for height = low, 85, 17 do
			local a, e = math.rad(around), math.rad(height)
			local way = Vector3.new(math.sin(a) * math.cos(e), math.sin(e), -math.cos(a) * math.cos(e))
			local across = way:Cross(Vector3.yAxis).Unit
			local up = way:Cross(across)
			table.insert(rays, {
				name = string.format("%d around, %d up", around, height),
				w = { way.X, way.Y, way.Z },
				a = { across.X, across.Y, across.Z },
				b = { up.X, up.Y, up.Z },
			})
		end
	end

	-- How far out every ray meets the triangles: a list as long as rays, -1 where it meets none.
	local function reach(hero: any, wanted: (any) -> boolean): { number }
		local out = table.create(#rays, -1)
		for _, group in hero.groups do
			if group.ink or not wanted(group) then
				continue
			end
			local v, c, f = group.vertices, group.centre, group.face
			local ox, oy, oz = c.X - M.X, c.Y - M.Y, c.Z - M.Z
			for i, ray in rays do
				local wx, wy, wz = ray.w[1], ray.w[2], ray.w[3]
				local ax, ay, az = ray.a[1], ray.a[2], ray.a[3]
				local bx, by, bz = ray.b[1], ray.b[2], ray.b[3]
				-- Every corner once, seen along the ray.
				local n = #v // 3
				local us, vs, ds = table.create(n), table.create(n), table.create(n)
				for k = 1, n do
					local x, y, z = v[k * 3 - 2] + ox, v[k * 3 - 1] + oy, v[k * 3] + oz
					us[k], vs[k], ds[k] =
						x * ax + y * ay + z * az, x * bx + y * by + z * bz, x * wx + y * wy + z * wz
				end
				local best = out[i]
				for k = 1, #f, 3 do
					local p, q, r = f[k], f[k + 1], f[k + 2]
					local pu, pv, qu, qv, ru, rv = us[p], vs[p], us[q], vs[q], us[r], vs[r]
					local one, two, three = pu * qv - pv * qu, qu * rv - qv * ru, ru * pv - rv * pu
					if (one >= 0 and two >= 0 and three >= 0) or (one <= 0 and two <= 0 and three <= 0) then
						local sum = one + two + three
						if math.abs(sum) > 1e-9 then
							best = math.max(best, (three * ds[q] + two * ds[p] + one * ds[r]) / sum)
						end
					end
				end
				out[i] = best
			end
		end
		return out
	end

	-- Which of 50 points on the two eyes lie behind the hair, seen from the front.
	local function eyes(hero: any): { boolean }
		local out = {}
		for side = -1, 1, 2 do
			for i = -2, 2 do
				for j = -2, 2 do
					local px, py = side * 0.42 + i * 0.08, 4.0 + j * 0.09
					local hidden = false
					for _, group in hero.groups do
						local v, f, c = group.vertices, group.face, group.centre
						if hidden or group.ink then
							continue
						end
						for k = 1, #f, 3 do
							local a, b, d = f[k] * 3, f[k + 1] * 3, f[k + 2] * 3
							if v[a] + c.Z > -0.6 then
								continue
							end
							local ax, ay = v[a - 2] + c.X - px, v[a - 1] + c.Y - py
							local bx, by = v[b - 2] + c.X - px, v[b - 1] + c.Y - py
							local dx, dy = v[d - 2] + c.X - px, v[d - 1] + c.Y - py
							local one, two, three = ax * by - ay * bx, bx * dy - by * dx, dx * ay - dy * ax
							if (one > 0 and two > 0 and three > 0) or (one < 0 and two < 0 and three < 0) then
								hidden = true
								break
							end
						end
					end
					table.insert(out, hidden)
				end
			end
		end
		return out
	end

	-- ─── The three parts ────────────────────────────────────────────────────────────

	local function nothing() end
	local function all(): boolean
		return true
	end
	-- One piece alone on nothing: the parts of a hero and what they weigh.
	local function make(recipe: any, back: any?, far: boolean?): (any, number)
		local w = Wear.new(Looks.storm.colours)
		if far then
			w:Far()
		end
		w:Make(recipe, Looks.storm, back)
		local hero = w:Finish()
		local sum = 0
		for _, own in hero.pieces do
			sum += own.triangles + own.ink
		end
		return hero, sum
	end
	local function capOf(front: string, back: string, far: boolean?): (any, number)
		return make(
			{ id = "mix", slot = "hair", line = piece[front].line, front = nothing },
			{ id = "mix", slot = "hair", cap = piece[back].cap, back = nothing },
			far
		)
	end
	-- side: "front" or "back" of a style, without its cap.
	local function part(id: string, side: string): any
		local recipe = {
			id = id,
			slot = "hair",
			make = function(w, look)
				piece[id][side](w, w.Hair.new(w, { ringAt = (piece[id].cap or {}).ring }), look)
			end,
		}
		local hero, near = make(recipe)
		local _, far = make(recipe, nil, true)
		return { reach = reach(hero, all), eyes = eyes(hero), near = near, far = far }
	end

	local skull
	do
		local w = Wear.new(Looks.storm.colours)
		Wear.Head.make(w, { ears = false })
		skull = reach(w:Finish(), all)
	end

	-- ─── The pairs ──────────────────────────────────────────────────────────────────

	local fronts, backs = {}, {}
	local function backOf(id: string): any
		backs[id] = backs[id] or part(id, "back")
		return backs[id]
	end
	-- What this file counts on: a pair made whole weighs what its three parts weigh.
	t.it("a pair is the sum of its parts (" .. share .. ")", function()
		for i = share, #styles, shares * 3 do
			local a, b = styles[i], styles[(i * 7) % #styles + 1]
			for _, far in { false, true } do
				local _, whole = make(piece[a], piece[b], far)
				local _, cap = capOf(a, b, far)
				local key = if far then "far" else "near"
				local sum = cap + part(a, "front")[key] + part(b, "back")[key]
				if math.abs(whole - sum) > whole * 0.02 then
					error(string.format("%s before %s: %d whole, %d in parts", a, b, whole, sum))
				end
			end
		end
	end)
	describe("Every front with every back", function()
		for i, id in styles do
			if i % shares ~= share - 1 then
				continue
			end
			t.it(id .. " before all " .. #styles .. " backs", function()
				fronts[id] = part(id, "front")
				local front, faults = fronts[id], {}
				for _, other in styles do
					local back = backOf(other)
					local function fault(text: string)
						table.insert(faults, string.format("%s: %s", other, text))
					end
					-- The cap follows the hairline of the front and the neck of the back.
					local hero, near = capOf(id, other)
					local _, far = capOf(id, other, true)
					local cap = reach(hero, all)
					for k, ray in rays do
						if math.max(cap[k], front.reach[k], back.reach[k]) <= skull[k] then
							fault("bald at " .. ray.name)
							break
						end
					end
					local hidden = 0
					for k = 1, #front.eyes do
						hidden += if front.eyes[k] or back.eyes[k] then 1 else 0
					end
					if hidden / #front.eyes > OVER_EYES then
						fault(string.format("hides %d %% of the eyes", hidden * 100 / #front.eyes))
					end
					local sum, low = near + front.near + back.near, far + front.far + back.far
					if sum > MOST_NEAR or low > MOST_FAR then
						fault(string.format("%d triangles near, %d far", sum, low))
					end
				end
				if #faults > 0 then
					error(string.format("%d faults: %s", #faults, table.concat(faults, "; ")))
				end
				expect(#front.eyes).toBe(50)
			end)
		end
	end)
end
