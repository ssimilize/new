-- One cap, over its place, large enough to be seen from everywhere, gone when she is there, and nothing of it is left behind.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Caps", "Rules")
	local Firsts, Lands = t.Content("Firsts"), t.Content("Lands")

	-- A recipe two other systems make is their matter; core/tests/Kit.spec looks for it.
	local OTHERS = { "^%[Kit%] %w+/[%w_]+ is made twice" }

	local function game()
		local w = { at = {} }
		w.h = t.TestKernel.new({
			systems = { "caps" },
			stubs = {
				Mount = {
					Where = function(_, player)
						return w.at[player]
					end,
					Near = function(_, player, x, z, reach)
						local at = w.at[player]
						return at ~= nil and (at.x - x) ^ 2 + (at.z - z) ^ 2 <= reach * reach
					end,
				},
				Tasks = {},
			},
		})
		w.p = w.h:Join()
		w.at[w.p] = { x = -600, y = 0, z = -600 }
		w.h:Step()
		w.c = t.ClientHarness.new(w.h, w.p, { clients = { "big", "land", "folk", "caps" } })
		w.workspace = w.c.world.workspace
		w.c:Advance(0.3, 1 / 30)
		function w.Caps()
			local n = 0
			for _, child in w.workspace:GetChildren() do
				n += if child.Name == "Cap" then 1 else 0
			end
			return n
		end
		function w.Up()
			return w.h:System("Caps"):Up(w.p)
		end
		function w.Eye(far)
			local up = w.Up()
			local camera = w.workspace.CurrentCamera
			camera.CFrame = t.Roblox.CFrame.new(up.x + far, 12, up.z)
		end
		-- What the eye sees of the finished cap: how many pixels high, and how high over the eye it hangs.
		function w.Seen(): (number, number)
			local camera = w.workspace.CurrentCamera
			local eye = camera.CFrame.Position
			local low, high, far = math.huge, -math.huge, 0
			for _, one in w.workspace:FindFirstChild("Cap"):GetDescendants() do
				if one:IsA("BasePart") and one.Transparency < 1 and one.Parent.Name ~= "caps/bow" then
					low = math.min(low, one.Position.Y - one.Size.Y / 2)
					high = math.max(high, one.Position.Y + one.Size.Y / 2)
					far = (one.Position - eye).Magnitude
				end
			end
			local screen = 2 * far * math.tan(math.rad(camera.FieldOfView) / 2)
			return (high - low) / screen * camera.ViewportSize.Y, low - eye.Y
		end
		function w.Come()
			local up = w.Up()
			w.at[w.p] = { x = up.x + 20, y = 0, z = up.z }
			w.c:Advance(1.5, 1 / 10)
			w.at[w.p] = { x = -600, y = 0, z = -600 }
		end
		return w
	end

	-- One client for all of it: the land behind it takes long to start.
	local w: any

	describe("A cap on the screen", function()
		it("flies up when the server says so, hangs alone, and is gone when she is there", function()
			w = game()
			expect(w.Caps()).toBe(0)
			w.h:Advance(1)
			w.c:Advance(0.2, 1 / 10)
			expect(w.Up() ~= nil).toBe(true)
			w.Eye(150)
			w.c:Advance(3.5, 1 / 10) -- at most three seconds for its pieces, then it flies
			expect(w.Caps()).toBe(1)
			w.c:Advance(3, 1 / 10)
			expect(w.Caps()).toBe(1)
			w.Come()
			expect(w.Up()).toBe(nil)
			w.c:Advance(2, 1 / 10)
			expect(w.Caps()).toBe(0)
			expect(w.c:Problems(OTHERS)).toEqual({})
		end)

		it("is at least 28 pixels high from everywhere and never in the ground", function()
			w.h:Advance(Lands.DAY)
			w.c:Advance(0.2, 1 / 10)
			local band = "caps/" .. Rules.band(Firsts.ById[w.Up().id].cap[3])
			local names, ready = { "caps/cap", "caps/trim", "caps/bow", band }, false
			for _ = 1, 600 do
				w.c.world:Run(function()
					ready = w.c.kernel.Core.World.Kit:Expect(names)
				end)
				if ready then
					break
				end
				w.c:Advance(1 / 10, 1 / 10)
			end
			expect(ready).toBe(true)
			w.c:Advance(4, 1 / 10)
			local wrong, was = {}, w.c.world.viewport
			for _, screen in { t.Roblox.Vector2.new(568, 320), t.Roblox.Vector2.new(1280, 720) } do
				w.c.world.viewport = screen
				expect(w.workspace.CurrentCamera.ViewportSize.Y).toBe(screen.Y)
				for _, far in { 60, 200, 600, 1300, 2600 } do
					w.Eye(far)
					w.c:Advance(1 / 30, 1 / 30)
					local pixels, over = w.Seen()
					if not (pixels >= 28 and pixels < 200 and over > 0) then
						table.insert(wrong, string.format("%d/%d: %.1f, %.1f", screen.Y, far, pixels, over))
					end
				end
			end
			w.c.world.viewport = was
			expect(wrong).toEqual({})
			w.Come()
		end)

		it("leaves nothing behind after ten sunrises", function()
			for _ = 1, 10 do
				w.h:Advance(Lands.DAY)
				w.c:Advance(0.2, 1 / 10)
				expect(w.Up() ~= nil).toBe(true)
				w.Eye(100)
				w.c:Advance(3.5, 1 / 10)
				expect(w.Caps()).toBe(1)
				w.Come()
				w.c:Advance(3, 1 / 10)
				expect(w.Caps()).toBe(0)
				local left = 0
				for _, one in w.workspace:GetDescendants() do
					left += if string.sub(one.Name, 1, 5) == "caps/" then 1 else 0
				end
				expect(left).toBe(0)
			end
			expect(w.c:Problems(OTHERS)).toEqual({})
		end)

		it("anybody may have one for a head or a line", function()
			local Caps = w.c.kernel:Get("Caps")
			w.c.world:Run(function()
				for _, row in Firsts.List do
					local cap = Caps:Cap(row.id)
					cap:At(t.Roblox.CFrame.new(0, 5, 0), 2)
					cap:Destroy()
				end
			end)
			expect(w.workspace:FindFirstChild("caps/cap")).toBe(nil)
			expect(w.c:Problems(OTHERS)).toEqual({})
		end)
	end)
end
