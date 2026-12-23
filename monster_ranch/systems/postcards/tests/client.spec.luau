-- Postcards, client: the whole photo mode through the page, and everybody free again however it ends.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Vector2 = t.Roblox.Vector2
	local Laws = t.Content("Laws")
	local FRAME = 1 / 30
	local SERVER =
		{ "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor", "milestones", "postcards" }

	local function start(options: any?): any
		local o = options or {}
		local h = t.TestKernel.new({ systems = SERVER })
		local p = h:Join()
		for line, kg in { staticat = 60, budling = 20, bubblin = 900 } do
			h:System("Pets"):Welcome(p, line)
			h:Section(p, "Pets").pets[line].eaten = Laws.eatenFor(kg)
		end
		h:Section(p, "Worlds").open = o.open or 2
		p = h:Rejoin(p, 5)
		h:Advance(3)
		local c = t.ClientHarness.new(h, p, {
			clients = { "pets", "postcards" },
			viewport = o.viewport or Vector2.new(568, 320),
			touch = true,
			localeId = o.localeId,
			network = o.network,
		})
		c:Advance(2.5, FRAME)
		local w = { h = h, p = p, c = c, Router = c.kernel.Router }
		w.Hud = c.kernel.Core.UI.Hud
		w.Pets = c.kernel:Get("Pets")
		function w.find(name: string): any
			return c.playerGui:FindFirstChild(name, true)
		end
		function w.click(name: string, seconds: number?)
			local button = w.find(name)
			assert(button, "there is no " .. name)
			c:Click(button)
			c:Advance(seconds or 0.4, FRAME)
		end
		function w.open()
			c.kernel:Get("Postcards"):OpenMore()
			c:Advance(3.5, FRAME)
		end
		-- Can another system have every pet?
		function w.free(): boolean
			for _, line in { "staticat", "budling", "bubblin" } do
				if not w.Pets:Borrow(line, "Test") then
					return false
				end
				w.Pets:GiveBack(line)
			end
			return true
		end
		return w
	end
	local function sticker(w: any, icon: string): any
		return w.find("Stuck_" .. icon)
	end

	describe("Postcards client", function()
		it("everybody comes, looks into the camera, poses; the shot gives the stamp", function()
			local w = start()
			w.open()
			expect(w.Router:IsOpen("Postcards.Photo")).toBe(true)
			expect(w.Hud.Now()).toBe("off")
			local root = w.c.character.PrimaryPart.Position
			for _, line in { "staticat", "budling", "bubblin" } do
				expect((w.Pets:Body(line).place.Position - root).Magnitude < 14).toBe(true)
			end
			w.click("Photo_Pose")
			for _, row in t.Shared("Postcards", "Config").POSES do
				w.click("Pose_" .. row.id)
			end
			w.click("Photo_Papers")
			w.click("Paper_2")
			expect(w.c:HasText("Hello from Jelly Lagoon!")).toBe(true)
			w.click("Paper_5")
			expect(w.c:HasText("Hello from Jelly Lagoon!")).toBe(true)
			expect(w.c:HasText("Fly there first.")).toBe(true)
			w.click("Photo_Shoot", 0.5)
			expect(w.find("Controls").Visible).toBe(false)
			expect(w.find("Stamp").Visible).toBe(true)
			w.c:Advance(4, FRAME)
			expect(w.h:System("Postcards"):Stamps(w.p)).toEqual({ 2 })
			w.click("Photo_Again")
			expect(w.find("Controls").Visible).toBe(true)
			expect(w.find("Stamp").Visible).toBe(false)
			w.click("Photo_Close", 1)
			expect(w.Router:IsOpen("Postcards.Photo")).toBe(false)
			expect(w.Hud.Now()).toBe("ranch")
			expect(w.free()).toBe(true)
			expect(w.c:Problems()).toEqual({})
		end)

		it("a sticker is carried by a finger, a tap makes it bigger, off the card it is gone", function()
			local w = start()
			w.open()
			w.click("Photo_Stickers")
			w.click("Sticker_star")
			w.click("Photo_Stickers")
			local paper = w.find("Paper")
			local function middle(gui: any): any
				return gui.AbsolutePosition + gui.AbsoluteSize / 2
			end
			local at = middle(sticker(w, "star"))
			local big = sticker(w, "star").AbsoluteSize.Y
			local finger = w.c:Finger(at)
			w.c:Advance(0.05, FRAME)
			finger:Up()
			w.c:Advance(0.2, FRAME)
			expect(sticker(w, "star").AbsoluteSize.Y > big * 1.3).toBe(true)
			finger = w.c:Finger(at)
			finger:Move(at + Vector2.new(90, 60))
			w.c:Advance(0.4, FRAME)
			finger:Up()
			w.c:Advance(0.2, FRAME)
			local there = middle(sticker(w, "star"))
			expect((there - at - Vector2.new(90, 60)).Magnitude < 12).toBe(true)
			finger = w.c:Finger(there)
			finger:Move(Vector2.new(there.X, paper.AbsolutePosition.Y - 5))
			w.c:Advance(0.4, FRAME)
			finger:Up()
			w.c:Advance(0.2, FRAME)
			expect(sticker(w, "star")).toBeNil()
			-- Never more than eight.
			w.click("Photo_Stickers")
			for _ = 1, 12 do
				w.click("Sticker_heart", 0.1)
			end
			local count = 0
			for _, one in paper:GetDescendants() do
				count += if one.Name == "Stuck_heart" then 1 else 0
			end
			expect(count).toBe(8)
			expect(w.c:Problems()).toEqual({})
		end)

		it("a finger on the picture turns the camera", function()
			local w = start()
			w.open()
			local camera = w.c.world.workspace.CurrentCamera
			local before = camera.CFrame
			local finger = w.c:Finger(Vector2.new(300, 60))
			finger:Move(Vector2.new(180, 90))
			w.c:Advance(1, FRAME)
			finger:Up()
			expect((camera.CFrame.Position - before.Position).Magnitude > 3).toBe(true)
			w.click("Photo_Near", 1)
			expect(w.c:Problems()).toEqual({})
		end)

		it("it ends by itself when the character is gone, in the middle of a shot too", function()
			local w = start()
			w.open()
			w.click("Photo_Shoot", 0.3)
			w.c.character:Destroy()
			w.c:Advance(3, FRAME)
			expect(w.Router:IsOpen("Postcards.Photo")).toBe(false)
			expect(w.Hud.Now()).toBe("ranch")
			expect(w.free()).toBe(true)
			expect(w.c:Problems()).toEqual({})
		end)

		it("it does not open during a show", function()
			local w = start()
			w.Hud:Mode("show")
			w.open()
			expect(w.Router:IsOpen("Postcards.Photo")).toBe(false)
		end)

		it("in Spanish and Portuguese no word is missing", function()
			for _, locale in { "es-mx", "pt-br" } do
				local w = start({ localeId = locale, open = 9 })
				w.open()
				w.click("Photo_Papers")
				for place = 1, 9 do
					w.click("Paper_" .. place, 0.1)
				end
				w.click("Photo_Shoot", 3)
				expect(w.c.kernel.Core.UI.Gaps()).toEqual({})
			end
		end)

		it("ten pictures leave nothing behind", function()
			local w = start()
			local function round()
				w.open()
				w.click("Photo_Stickers")
				w.click("Sticker_star", 0.1)
				w.click("Photo_Shoot", 2.5)
				w.click("Photo_Done", 1.5)
			end
			round()
			round()
			local gui, world = #w.c.playerGui:GetDescendants(), #w.c.world.workspace:GetDescendants()
			for _ = 1, 10 do
				round()
			end
			expect(#w.c.playerGui:GetDescendants() <= gui).toBe(true)
			expect(#w.c.world.workspace:GetDescendants() <= world + 12).toBe(true)
			expect(w.free()).toBe(true)
			expect(w.c:Problems()).toEqual({})
		end)
	end)
end
