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
			-- What hangs under a cap of the endless row: every kind has a picture, and every piece of it is made.
			local Signs, News = t.Shared("Caps", "Signs"), t.Shared("Caps", "News")
			local EXAMPLES: any = {
				look = { "budling_golden" },
				coat = { "budling_ink_rainbow" },
				stripe = { "round_dog_frost" },
				giant = { "king", "kitten", "angler" },
				gold = { "toon/bale", "plush/spool", "jelly/cane" },
				body = { "toon/bale_0", "toon/decor_gong_1", "plush/decor_tunnel_2", "jelly/lolly_3" },
				patch = {},
				dream = {},
				toy = { "toon/bale" },
			}
			for n, turn in t.Shared("Folk", "Turns").List do
				if not turn.gone then
					table.insert(EXAMPLES.patch, "r" .. n)
				end
			end
			for _, place in t.Shared("Dreams", "Places").List do
				table.insert(EXAMPLES.dream, place.id)
			end
			for kind in News.WORTH do
				for _, what in EXAMPLES[kind] or { "something" } do
					local signs = Signs.of({ id = "news " .. kind .. " " .. what })
					expect(kind .. " " .. tostring(#signs > 0 or kind == "again")).toBe(kind .. " true")
					for _, sign in signs do
						expect(sign.name .. " " .. tostring(Kit:Has(sign.name))).toBe(sign.name .. " true")
					end
				end
			end
			expect(Signs.of({ id = "race" })).toEqual({})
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
			-- No hill hides it: over the crest of a soft one, in front of a steep one.
			local Invite = c:require(c.systems.Caps.Invite)
			local eye, ahead = c.globals.Vector3.new(0, 10, 0), c.globals.Vector3.new(0, 0, 1)
			local function free(height)
				return Invite._free({ height = height }, eye, ahead, 320)
			end
			local far, crest = free(function()
				return 0
			end)
			expect(far == 320 and crest == 0).toBe(true)
			far, crest = free(function(_, z)
				return if z > 150 and z < 250 then 42 else 0
			end)
			expect(far == 320 and crest > 0.19 and crest < 0.22).toBe(true)
			far = free(function(_, z)
				return if z > 100 then 80 else 0
			end)
			expect(far).toBe(96)
		end)
	end)
end
