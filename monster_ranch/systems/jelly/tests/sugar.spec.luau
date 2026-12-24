-- Sugar for the ants: a kitten that walks behind the crumbs brings all five home; nobody else moves one.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Sugar, Place = t.Shared("Jelly", "Sugar"), t.Shared("Jelly", "Place")
	local DT, SPEED = 1 / 60, 14

	-- She goes round to the far side of the next crumb and pushes it to the road.
	local function bot(run, me)
		local best, far = nil, math.huge
		for _, crumb in run.crumbs do
			if not crumb.home and not crumb.since then
				local d = (crumb.x - me.x) ^ 2 + (crumb.z - me.z) ^ 2
				if d < far then
					best, far = crumb, d
				end
			end
		end
		me.vx, me.vz = 0, 0
		if not best then
			return
		end
		local side = if best.z > 0 then 1 else -1
		local tx, tz = best.x, best.z + side * 3.4
		local dx, dz = tx - me.x, tz - me.z
		local behind = math.abs(me.x - best.x) < 0.5 and (me.z - best.z) * side > 0
		if behind then
			dx, dz = (best.x - me.x) * 4, -side
		elseif (me.z - best.z) * side < 2.9 and math.abs(me.x - best.x) < 3.4 then
			dx, dz = if me.x > best.x then 1 else -1, side * 0.6 -- round it, not through it
		end
		local long = math.max(1e-3, math.sqrt(dx * dx + dz * dz))
		me.vx, me.vz = dx / long * SPEED, dz / long * SPEED
		me.x += me.vx * DT
		me.z += me.vz * DT
	end

	describe("Sugar for the ants", function()
		it("a kitten has the castle in less than a minute, and the ants carry only on the beat", function()
			local run, me = Sugar.new(), { x = 0, z = 18, vx = 0, vz = 0 }
			local seconds, said = 0, {}
			while run.count < 5 and seconds < 180 do
				seconds += DT
				bot(run, me)
				for _, did in Sugar.step(run, DT, seconds * 2, me) do
					said[did[1]] = (said[did[1]] or 0) + 1
				end
				for _, crumb in run.crumbs do
					expect(crumb.x == crumb.x and crumb.x ^ 2 + crumb.z ^ 2 <= (Sugar.FIELD + 2) ^ 2).toBe(
						true
					)
				end
			end
			expect(run.count).toBe(5)
			expect(seconds > 10 and seconds < 60).toBe(true)
			expect({ said.road, said.home, said.castle }).toEqual({ 5, 5, 1 })
			expect(said.rolls > 5).toBe(true)
		end)
		it("lies still without a kitten, and an ant never jumps", function()
			local run = Sugar.new()
			for n = 1, 600 do
				expect(#Sugar.step(run, DT, n * DT * 2, nil)).toBe(0)
			end
			expect({ run.crumbs[1].x, run.crumbs[1].z }).toEqual(Sugar.START[1])
			for i = 1, Sugar.ANTS do
				local x, z = Sugar.ant(i, 0)
				for n = 1, 60 * 60 do
					local nx, nz = Sugar.ant(i, n * DT * 2)
					expect(math.abs(nx - x) < 0.3 and math.abs(nz - z) < 1.5).toBe(true)
					x, z = nx, nz
				end
			end
		end)
		it("pays once a day, a kitten that is there", function()
			local at, size = nil, 1
			local h = t.TestKernel.new({
				systems = { "bag", "jelly" },
				stubs = {
					Big = {
						Size = function()
							return size
						end,
						RegisterKind = function() end,
					},
					Land = { RegisterTop = function() end, RegisterTide = function() end },
					Mount = {
						Lead = function()
							return "x"
						end,
						Near = function(_, _, x, z, r)
							return at ~= nil and (at.x - x) ^ 2 + (at.z - z) ^ 2 <= r * r
						end,
						Where = function()
							return at
						end,
					},
				},
				startTime = 1_800_000_000,
			})
			local p = h:Join()
			expect(h:Reject(p, "Jelly.Sugar")).toBe("Not now.")
			at = { x = Place.X + Sugar.X, z = Place.Z + Sugar.Z }
			h:Advance(2)
			expect(h:Reject(p, "Jelly.Sugar")).toBe("Not now.")
			size = 0
			h:Advance(2)
			expect(h:Call(p, "Jelly.Sugar").stars).toBe(Sugar.STARS)
			h:Advance(2)
			expect(h:Call(p, "Jelly.Sugar").stars).toBe(0)
		end)
	end)
end
