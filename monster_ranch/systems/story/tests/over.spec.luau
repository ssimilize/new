-- The bale on the way to the bridge: over it by herself, through the ring with a tap, at every speed. Numbers only.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Motion, Solids = t.Shared("Mount", "Motion"), t.Shared("Mount", "Solids")
	local Config, Over = t.Shared("Story", "Config"), t.Shared("Story", "Over")
	local Big = t.Content("Big")
	local C, DT = Config.HOP, 1 / 60
	local far = math.sqrt((C.ring.x - C.bale.x) ^ 2 + (C.ring.z - C.bale.z) ^ 2)

	-- Runs along the row from 60 studs before the bale; tap = seconds after the throw. -> how it went
	local function run(size: number, share: number, side: number, tap: number?): any
		local solids = Solids.new()
		solids:Set(
			"bale",
			"toon/bale",
			C.bale.x,
			C.bale.up,
			C.bale.z,
			math.rad(C.bale.turn),
			C.bale.scale,
			{}
		)
		local way, over = Over.WAY, Over.new()
		local world = {
			ground = function()
				return 0
			end,
		}
		for _, name in { "Floor", "Push", "Roof" } do
			world[string.lower(name)] = function(...)
				return solids[name](solids, ...)
			end
		end
		local me = Motion.new(
			C.bale.x - way.X * 60 - way.Z * side,
			0,
			C.bale.z - way.Z * 60 + way.X * side,
			math.atan2(-way.X, -way.Z),
			size
		)
		local out = { most = 0, bale = nil :: number?, ring = nil :: number?, thrown = 0, still = 0 }
		local since: number? = nil
		for _ = 1, 60 * 6 do
			local input = { x = way.X * share, z = way.Z * share, hold = false }
			if since and tap and since >= tap and since < tap + DT then
				input.press = true
			end
			Motion.step(me, input, DT, world)
			local what, vy = over:Step(
				DT,
				t.Roblox.Vector3.new(me.x, me.y, me.z),
				Big.SIZES[size + 1].studs,
				me.vx,
				me.vz,
				input.press == true,
				C.ring.up
			)
			if vy then
				Motion.fling(me, vy)
			end
			since = if what == "throw" then 0 elseif since then since + DT else nil
			local along = (me.x - C.bale.x) * way.X + (me.z - C.bale.z) * way.Z
			out.most = math.max(out.most, me.y)
			if math.abs(along - far) < 1.5 then
				out.under = math.max(out.under or 0, me.y)
			end
			if what == "throw" then
				out.thrown += 1
			elseif what == "ring" then
				out.ring = me.y + Big.SIZES[size + 1].studs * 0.45 - C.ring.up
			end
			if not out.bale and along > 0 then
				out.bale = me.y
			end
			out.along, out.y = along, me.y
		end
		return out
	end

	describe("The bale and the ring", function()
		it("throws a horse over the bale, and through the ring with a tap", function()
			for _, share in { 0.55, 0.8, 1 } do
				for _, side in { -7, 0, 7 } do
					local plain, tapped = run(1, share, side), run(1, share, side, 0.2)
					local name = string.format("%.2f %d: ", share, side)
					expect(name .. plain.thrown .. " " .. tostring(plain.ring)).toBe(name .. "1 nil")
					expect(plain.bale > 8.6).toBe(true) -- over it, not against it
					-- Her head and his below the rim of the ring: without a tap she runs through under it.
					expect(plain.under + 13 < C.ring.up - 4.7 * C.ring.scale).toBe(true)
					expect(plain.along > 60).toBe(true)
					expect(plain.y).toBe(0)
					expect(tapped.ring ~= nil and math.abs(tapped.ring) < 3).toBe(true)
					expect(tapped.along > 60).toBe(true)
				end
			end
		end)

		it("leaves alone who is slow, or runs past it", function()
			expect(run(1, 1, 16).thrown).toBe(0)
			expect(run(0, 1, 0).thrown).toBe(0)
		end)

		it("lies on the way: the bale and the ring in the short row, the puddle in the long one", function()
			local short, long = math.huge, math.huge
			for _, drop in Config.GOLD do
				short = math.min(short, math.abs(drop[1] - C.bale.x) + math.abs(drop[2] - C.bale.z))
				long = math.min(long, math.abs(drop[1] - C.puddle.x) + math.abs(drop[2] - C.puddle.z))
			end
			expect(short < 1 and long < 1).toBe(true)
		end)
	end)
end
