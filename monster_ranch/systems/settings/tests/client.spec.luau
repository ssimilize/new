-- Settings, client: the page through its controls, the fan, a bad line, and nothing left behind.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Vector2 = t.Roblox.Vector2
	local FRAME = 1 / 30

	local function start(options: any?): any
		local o = options or {}
		local h = o.h or t.TestKernel.new({ systems = { "settings" } })
		local p = o.p or h:Join()
		if o.save then
			h:Call(p, "Settings.Set", o.save)
			p = h:Rejoin(p, 1)
		end
		local c = t.ClientHarness.new(h, p, {
			clients = { "settings" },
			viewport = o.viewport or Vector2.new(568, 320),
			touch = true,
			network = o.network,
			set = o.set or "sky", -- the round button and its fan belong to the old game
		})
		c:Advance(1, FRAME)
		local w = { h = h, p = p, c = c, Prefs = c.kernel.Prefs, Router = c.kernel.Router }
		function w.find(name: string): any
			return c.playerGui:FindFirstChild(name, true)
		end
		function w.click(name: string)
			c:Click(w.find(name))
			c:Advance(0.6, FRAME)
		end
		return w
	end

	describe("Settings client", function()
		it("More opens a fan, the fan opens the page", function()
			local w = start()
			w.c:Click(w.c.kernel.Core.UI.Hud:Find("settings_more"):FindFirstChild("More", true))
			w.c:Advance(0.8, FRAME)
			expect(w.Router:Current()).toBe("Settings.More")
			expect(w.find("More_Settings") ~= nil).toBe(true)
			expect(w.find("More_Shop")).toBeNil() -- there is no shop: no button
			w.click("More_Settings")
			expect(w.Router:Current()).toBe("Settings.Settings")
			expect(w.c:Problems()).toEqual({})
		end)

		it("the open world has no round button: its gear is on the map", function()
			local w = start({ set = "wild" })
			expect(w.c.kernel.Core.UI.Hud:Find("settings_more")).toBeNil()
			w.Prefs.Haptics(false) -- the page of the hud writes Prefs, and this keeps them
			w.c:Advance(3, FRAME)
			expect(w.c:Store("profile.Settings").buzz).toBe(false)
			expect(w.c:Problems()).toEqual({})
		end)

		it("every switch works at once and is there again after a rejoin", function()
			local w = start()
			w.Router:Open("Settings.Settings")
			w.c:Advance(0.6, FRAME)
			w.click("Switch_buzz")
			w.click("Switch_left")
			w.click("Switch_motion")
			w.click("Tab_3")
			w.click("Tab_pt")
			expect({ w.Prefs.Haptics(), w.Prefs.LeftHanded(), w.Prefs.Motion() }).toEqual({
				false,
				true,
				false,
			})
			expect({ w.Prefs.Auto(), w.Prefs.Quality(), w.Prefs.Language() }).toEqual({ false, 3, "pt" })
			w.Prefs.Music(0.2)
			w.c:Advance(2, FRAME)
			local want =
				{ buzz = false, left = true, motion = false, quality = 3, language = "pt", music = 0.2 }
			expect(w.c:Store("profile.Settings")).toEqual(want)
			expect(w.c:Problems()).toEqual({})
			local again = start({ h = w.h, p = w.h:Rejoin(w.p, 5) })
			expect({ again.Prefs.LeftHanded(), again.Prefs.Quality(), again.Prefs.Music() }).toEqual({
				true,
				3,
				0.2,
			})
			expect(again.Prefs.Language()).toBe("pt")
		end)

		it("nothing is sent while nobody changes anything, and a turned knob is one message", function()
			local w = start({ save = { music = 0.5 } })
			local calls = 0
			local net = w.c.kernel.Net
			local old = net.Request
			net.Request = function(...)
				calls += 1
				return old(...)
			end
			w.c:Advance(3, FRAME)
			expect(calls).toBe(0)
			for i = 1, 10 do
				w.Prefs.Music(i / 10)
				w.c:Advance(0.1, FRAME)
			end
			w.c:Advance(3, FRAME)
			expect(calls).toBe(1)
			expect(w.c:Store("profile.Settings.music")).toBe(1)
		end)

		it("on a bad line it arrives in the end", function()
			local w = start({ network = { lag = 0.3, loss = 0.5 } })
			w.Prefs.LeftHanded(true)
			w.c:Advance(40, FRAME)
			expect(w.h:Section(w.p, "Settings").left).toBe(true)
			expect(w.c:Problems()).toEqual({})
		end)

		it("in three languages every word has its line", function()
			local w = start()
			for _, language in { "es", "pt" } do
				w.Prefs.Language(language)
				for _, screen in { "Settings.More", "Settings.Settings" } do
					w.Router:Open(screen)
					w.c:Advance(0.6, FRAME)
				end
			end
			expect(w.c.kernel.Core.UI.Gaps()).toEqual({})
		end)

		it("ten times open and shut leaves nothing behind", function()
			local w = start()
			local function round()
				w.Router:Open("Settings.More")
				w.c:Advance(0.8, FRAME)
				w.Router:Open("Settings.Settings")
				w.c:Advance(0.6, FRAME)
				w.Router:Close()
				w.c:Advance(0.5, FRAME)
			end
			round()
			round()
			local before = #w.c.playerGui:GetDescendants()
			for _ = 1, 10 do
				round()
			end
			expect(#w.c.playerGui:GetDescendants() <= before).toBe(true)
			expect(w.c:Problems()).toEqual({})
		end)
	end)
end
