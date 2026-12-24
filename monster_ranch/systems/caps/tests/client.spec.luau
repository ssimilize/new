-- One cap, over its place, large enough to be seen from everywhere, gone when she is there, and nothing of it is left behind.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Caps", "Rules")
	local Firsts, Lands = t.Content("Firsts"), t.Content("Lands")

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
		w.at[w.p] = { x = 9, y = 0, z = -9000 }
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
		-- What the eye sees: how many pixels high, and how high over the place it hangs.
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
		return w
	end

	describe("A cap on the screen", function()
		it("flies up when the server says so, hangs alone, and is gone when she is there", function()
			local w = game()
			expect(w.Caps()).toBe(0)
			w.h:Advance(1)
			w.c:Advance(0.2, 1 / 30)
			expect(w.Up() ~= nil).toBe(true)
			w.Eye(150)
			w.c:Advance(0.3, 1 / 30)
			expect(w.Caps()).toBe(1)
			w.Eye(150)
			w.c:Advance(3, 1 / 30)
			expect(w.Caps()).toBe(1)
			local up = w.Up()
			w.at[w.p] = { x = up.x + 20, y = 0, z = up.z }
			w.c:Advance(1.5, 1 / 30)
			expect(w.Up()).toBe(nil)
			w.c:Advance(2, 1 / 30)
			expect(w.Caps()).toBe(0)
			expect(w.c:Problems()).toEqual({})
		end)

		it("is at least 28 pixels high from everywhere and never in the ground", function()
			local w = game()
			w.h:Advance(1)
			w.c:Advance(4, 1 / 30)
			for _, far in { 60, 200, 600, 1300, 2600 } do
				w.Eye(far)
				w.c:Advance(1 / 30, 1 / 30)
				w.Eye(far)
				w.c:Advance(1 / 30, 1 / 30)
				local pixels, over = w.Seen()
				expect(pixels >= 28).toBe(true)
				expect(over > 0).toBe(true)
			end
		end)

		it("leaves nothing behind after ten sunrises", function()
			local w = game()
			local after = {}
			for n = 1, 10 do
				w.h:Advance(Lands.DAY)
				w.c:Advance(0.3, 1 / 30)
				local up = w.Up()
				expect(up ~= nil).toBe(true)
				w.Eye(100)
				w.c:Advance(3, 1 / 30)
				expect(w.Caps()).toBe(1)
				w.at[w.p] = { x = up.x, y = 0, z = up.z }
				w.c:Advance(1.4, 1 / 30)
				w.at[w.p] = { x = 9, y = 0, z = -9000 }
				w.c:Advance(12, 1 / 10) -- also the pools of the effects are empty again
				expect(w.Caps()).toBe(0)
				after[n] = 0
				for _, one in w.workspace:GetDescendants() do
					after[n] += if string.sub(one.Name, 1, 5) == "caps/" then 1 else 0
				end
				expect(after[n]).toBe(0)
			end
			expect(w.c:Problems()).toEqual({})
		end)

		it("anybody may have one for a head or a line", function()
			local w = game()
			local Caps = w.c.kernel:Get("Caps")
			w.c.world:Run(function()
				for _, row in Firsts.List do
					local cap = Caps:Cap(row.id)
					cap:At(t.Roblox.CFrame.new(0, 5, 0), 2)
					cap:Destroy()
				end
			end)
			expect(w.workspace:FindFirstChild("caps/cap")).toBe(nil)
			expect(#Rules.Bands).toBe(13)
			expect(w.c:Problems()).toEqual({})
		end)
	end)
end
