-- HeroStudio in the open world, the client: Gulp comes home, four questions, the wardrobe sewn of cloth, and no name of an account.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Look, Rows = t.Shared("HeroStudio", "Look"), t.Shared("HeroStudio", "Rows")
	local Vector2 = t.Roblox.Vector2
	local FRAME = 1 / 15

	local function start(options)
		local o = options or {}
		local h = t.TestKernel.new({ systems = { "bag", "hero_studio" }, stubs = o.stubs })
		local p = h:Join()
		if o.known then
			h:Call(p, "HeroStudio.Save", { outfit = 1, code = h:System("HeroStudio"):Code(p) })
		end
		h:Advance(1)
		local c = t.ClientHarness.new(h, p, {
			clients = o.clients or { "bag", "hud", "hero_studio" },
			viewport = o.viewport or Vector2.new(568, 320),
			touch = true,
			localeId = o.localeId,
		})
		c:Advance(1, FRAME)
		local w = { h = h, p = p, c = c, own = c.kernel:Get("HeroStudio") }
		function w.find(name)
			return c.playerGui:FindFirstChild(name, true)
		end
		function w.click(name, seconds)
			c:Click(assert(w.find(name), "there is no " .. name))
			c:Advance(seconds or 0.4, FRAME)
		end
		return w
	end
	local function count(root)
		local many = 0
		for _, one in root:GetDescendants() do
			many += if one:IsA("GuiObject") then 1 else 0
		end
		return many
	end

	describe("HeroStudio client in the open world", function()
		it("four questions, only touch, and she is who was chosen", function()
			local w = start()
			expect(w.own:New()).toBe(true)
			local done = false
			w.own:First(function()
				done = true
			end)
			w.c:Advance(1, FRAME)
			local began = w.c.world.now
			for _, n in { 2, 1, 3, 2 } do
				w.click("Pick_" .. n, 1.3)
			end
			w.click("Done", 1.4)
			expect(done).toBe(true)
			expect(w.own:New()).toBe(false)
			expect(Look.read(w.h:System("HeroStudio"):Code(w.p)) ~= nil).toBe(true)
			expect(began == nil or w.c.world.now - began < 90).toBe(true)
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)

		it("every page of the wardrobe is of cloth, on a phone and on a tablet", function()
			for _, size in { Vector2.new(568, 320), Vector2.new(1024, 768) } do
				local w = start({ known = true, viewport = size })
				w.own:Open("outfit")
				w.c:Advance(1, FRAME)
				for _, page in { "face", "hair", "outfit", "back", "motion", "sets" } do
					w.click("Page_" .. page, 0.5)
					local many = count(w.find("HeroStudio"))
					if size.X < 600 then
						expect(many < 1400).toBe(true)
					end
				end
				w.click("Page_outfit")
				w.click("Paint")
				w.click("Pot_3")
				w.click("Tool_Hangers")
				w.click("Close", 1.4)
				expect(w.c:Problems({ "left out" })).toEqual({})
			end
		end)

		it("what is not hers yet says where it is, and the shop sells for stars", function()
			local w = start({ known = true })
			w.own:Open("outfit")
			w.c:Advance(1, FRAME)
			local piece = Rows.From.shop[1]
			w.c.world:Run(function()
				w.own.State:Put(Rows.From["tailor/toon"][1].path)
			end)
			w.c:Advance(1, FRAME)
			expect(w.find("Borrowed") ~= nil).toBe(true)
			w.h:System("Bag"):Add(w.p, "star", "all", 100000, "test")
			w.c.world:Run(function()
				w.own.State:Put(piece.path)
				w.own:Buy(piece.path)
			end)
			w.c:Advance(1, FRAME)
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)

		it("the tailor pins it on for nothing and sews it for the stuff of his land", function()
			-- where she stands: in Toon Meadows
			local w = start({
				known = true,
				stubs = {
					Mount = {
						Where = function()
							return { land = "toon", x = 0, y = 0, z = 0 }
						end,
					},
				},
			})
			local bag = w.h:System("Bag")
			local row = Rows.From["tailor/toon"][1]
			w.own:Tailor("toon")
			w.c:Advance(1, FRAME)
			local name = "Piece_" .. row.slot .. "_" .. row.id
			w.click(name, 1)
			w.click("Sew", 0.5) -- without any: he shakes his head
			expect(w.h:System("HeroStudio"):Has(w.p, row.path)).toBe(false)
			bag:Add(w.p, "stuff", "ink", row.way.n + 5, "test")
			w.c:Advance(0.5, FRAME)
			w.click("Sew", 4)
			expect(w.h:System("HeroStudio"):Has(w.p, row.path)).toBe(true)
			expect(bag:Count(w.p, "stuff", "ink")).toBe(5)
			expect(Look.read(w.h:System("HeroStudio"):Code(w.p)).wear[row.slot]).toBe(row.id)
			expect(w.find(name)).toBeNil() -- the next one of the set hangs there
			w.click("Close", 1)
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)

		it("her dances lie in the tray between the thumbs, only while they are asked for", function()
			local w = start({ known = true, clients = { "bag", "hud", "hero", "hero_studio" } })
			local Hud = w.c.kernel:Get("Hud")
			for _ = 1, 60 do
				local mine = w.c.kernel:Get("Hero"):Mine()
				if mine and mine:Ready() then
					break
				end
				w.c:Advance(0.2, FRAME)
			end
			expect(Hud:Find("tray")).toBeNil()
			w.c.world:Run(function()
				w.own.Moves:Toggle()
			end)
			w.c:Advance(0.6, FRAME)
			local tray = Hud:Find("tray")
			expect(tray ~= nil).toBe(true)
			expect(tray.Size.X.Offset <= 190).toBe(true)
			local dance
			for _, row in Rows.Slot.dance do
				if row.way.kind == "start" then
					dance = dance or row
				end
			end
			w.click("Move_dance_" .. dance.id, 0.6)
			expect(w.c.kernel:Get("Hero"):Of():Dancing()).toBe(dance.id)
			w.c.world:Run(function()
				w.own.Moves:Toggle()
			end)
			w.c:Advance(0.5, FRAME)
			expect(Hud:Find("tray")).toBeNil()
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)

		it("neither the picture nor the show says the name of the account", function()
			local w = start({ known = true })
			w.own:Open("outfit")
			w.c:Advance(1, FRAME)
			w.click("Shoot", 1)
			for _, frame in { "instant", "cover", "card" } do
				w.click("Tray_frame", 0.3)
				if not w.find("Frame_" .. frame) then
					w.click("Tray_frame", 0.3)
				end
				w.click("Frame_" .. frame, 0.5)
				for _, one in w.c.playerGui:GetDescendants() do
					if one:IsA("TextLabel") then
						for _, name in { w.p.Name, w.p.DisplayName } do
							expect(name ~= "" and string.find(one.Text, name, 1, true) ~= nil).toBe(false)
						end
					end
				end
			end
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)

		it("speaks Spanish and Portuguese", function()
			for _, language in { "es-mx", "pt-br" } do
				local w = start({ known = true, localeId = language })
				for _, page in { "face", "hair", "outfit", "back", "motion", "sets" } do
					w.own:Open(page)
					w.c:Advance(0.3, FRAME)
				end
				local gaps
				w.c.world:Run(function()
					gaps = w.c.kernel.Core.UI.Gaps()
				end)
				expect(gaps).toEqual({})
			end
		end)
	end)
end
