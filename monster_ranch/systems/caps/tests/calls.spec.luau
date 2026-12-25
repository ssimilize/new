-- The large things call her: each has its small scene, it is over by itself, and nothing of it is left behind.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Opening, Calls = t.Content("Opening"), t.Shared("Caps", "Calls")
	-- A recipe two other systems make is their matter; core/tests/Kit.spec looks for it.
	local OTHERS = { "^%[Kit%] %w+/[%w_]+ is made twice" }

	describe("Caps, what calls her", function()
		it("every large thing has a scene of its own", function()
			local seen = {}
			for _, id in Opening.Calls do
				local call = Calls.Rows[id]
				expect(call ~= nil).toBe(true)
				expect(call.way == "letter" or call.way == "light").toBe(true)
				local names = table.concat(Calls.names(call), " ")
				expect(seen[names]).toBe(nil)
				seen[names] = true
			end
			expect(Calls.of("something new")).toBe(Calls.Plain)
		end)

		it("each comes, waits until she has looked, goes, and leaves nothing", function()
			local h = t.TestKernel.new({
				systems = { "caps" },
				stubs = { Mount = { Where = function() end, Near = function() end } },
			})
			local p = h:Join()
			h:Step()
			local c = t.ClientHarness.new(h, p, { clients = { "big", "land", "folk", "caps" } })
			local workspace = c.world.workspace
			local Kit = c.kernel.Core.World.Kit
			local camera = workspace.CurrentCamera
			camera.CFrame =
				c.globals.CFrame.lookAt(c.globals.Vector3.new(0, 40, -300), c.globals.Vector3.new(0, 60, 0))
			local function there(): any
				return workspace:FindFirstChild("Invite")
			end
			local function call(id: any)
				c.kernel.Store:ApplyPatches({
					{ "profile.Caps.call", if id then { id = id, day = 5, x = 40, z = 300 } else false },
				})
			end
			for _, id in Opening.Calls do
				for _, name in Calls.names(Calls.of(id)) do
					expect(name .. " " .. tostring(Kit:Has(name))).toBe(name .. " true")
				end
				call(id)
				c:Advance(4, 1 / 2)
				expect(there()).toBe(nil) -- first the cap of the morning
				local most, seconds = 0, 0
				while seconds < 26 and (most == 0 or there()) do
					c:Advance(1, 1 / 5)
					seconds += 1
					most = math.max(most, if there() then #there():GetDescendants() else 0)
				end
				expect(id .. " " .. tostring(most > 0)).toBe(id .. " true")
				expect(most <= 150).toBe(true)
				expect(id .. " " .. tostring(there() == nil)).toBe(id .. " true")
				call(nil)
			end
			call(Opening.Calls[1])
			c:Advance(12, 1 / 2)
			expect(there()).toBe(nil) -- once while she is here
			expect(c:Problems(OTHERS)).toEqual({})
		end)

		it("a light waits for her eye, three quarters of a minute at most", function()
			local h = t.TestKernel.new({
				systems = { "caps" },
				stubs = { Mount = { Where = function() end, Near = function() end } },
			})
			local p = h:Join()
			h:Step()
			local c = t.ClientHarness.new(h, p, { clients = { "big", "land", "folk", "caps" } })
			local workspace = c.world.workspace
			workspace.CurrentCamera.CFrame = c.globals.CFrame.lookAt(
				c.globals.Vector3.new(0, 40, -300),
				c.globals.Vector3.new(0, 40, -600)
			)
			c.kernel.Store:ApplyPatches({ { "profile.Caps.call", { id = "dusk", day = 5, x = 40, z = 300 } } })
			c:Advance(35, 1 / 5)
			expect(workspace:FindFirstChild("Invite") ~= nil).toBe(true)
			c:Advance(30, 1 / 5)
			expect(workspace:FindFirstChild("Invite")).toBe(nil)
		end)
	end)
end
