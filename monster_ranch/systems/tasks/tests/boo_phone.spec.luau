-- Boo with a real wild one: it lets a kitten come up from behind, the prompt shows, a tap makes her big, and it jumps.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Real = require("./Real")
	local Look = t.Shared("Tasks", "Boo")
	local FRAME = 1 / 30

	describe("Boo on a phone", function()
		it("lets her sneak up from behind, and pays for the fright", function()
			local server, client = table.clone(Real.SERVER), table.clone(Real.CLIENT)
			table.insert(server, "wild")
			table.insert(client, "wild")
			local h = t.TestKernel.new({ systems = server })
			local p = h:Join()
			Real.ready(h, p)
			local c = t.ClientHarness.new(h, p, {
				clients = client,
				viewport = t.Roblox.Vector2.new(568, 320),
			})
			c:Advance(1, FRAME)
			local r = Real.new(h, c, p, 3)
			local Wild = h:System("Wild")
			local x, z = -140, 160
			r:Go(x, z + 60)
			c:Advance(1.5, FRAME)
			local key = Wild:Spawn({ line = "inklet", stuff = "ink", size = 0, x = x, z = z, life = 120 })
			expect(key ~= nil).toBe(true)
			c:Advance(1, FRAME)
			local before, popped, told, why = r:Stars(), false, {}, {}
			c.kernel:_cue("Hud.Prompted"):Connect(function(id)
				if id then
					told[id] = true
				end
			end)
			for _ = 1, 60 do -- as a child does it: always walk round to its back
				local one = Wild:Get(key)
				r:Go(one.x + math.sin(one.r) * 12, one.z + math.cos(one.r) * 12, one.r)
				c:Advance(0.4, FRAME)
				-- why not, if it does not come off: what her phone knows of it
				c.world:Run(function()
					local at = c.kernel:Get("Mount"):Place().Position
					local seen = c.kernel:Get("Wild"):Near(at, 40)[1]
					local said = seen and Look.look({ x = at.X, z = at.Z }, seen) or "nothing near"
					local holds = c.kernel
						:Get("Friends")
						:Holds(string.match(c.kernel:Get("Mount"):Lead(), "^m_%-?%d+_(.+)$"))
					why[`{said} {seen and seen.act} mine {c.kernel:Get("Mount"):Size()} holds {holds} free {c.kernel
						:Get("Big")
						:Free()}`] =
						true
				end)
				if c.localPlayer.PlayerGui:FindFirstChild("Prompt", true) then
					c:Press("E")
					c:Advance(0.6, FRAME)
					popped = r.Big:Size(r.Mount:Lead(p)) > 0
				end
				if popped then
					break
				end
			end
			expect({ popped, told, if popped then {} else why }).toEqual({ true, { task_boo = true }, {} })
			c:Advance(0.5, FRAME)
			expect(r:Stars() - before).toBe(20) -- a horse behind a kitten: one size up
			expect(c:Problems()).toEqual({})
		end)
	end)
end
