-- The tiny one with the suitcase, on the phone: it waits before the plank, moves in when its house stands there, and they build (client/World/Tiny).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Rules, Tiny =
		t.Shared("Home", "Config"), t.Shared("Home", "Rules"), t.Shared("Home", "Tiny")
	local CFrame = t.Roblox.CFrame
	local FRAME = 1 / 30

	local function boot(tiny, bag)
		local h = t.TestKernel.new({
			systems = { "big", "bag", "home" },
			stubs = {
				Land = {
					Height = function()
						return 0
					end,
				},
				Mount = {
					Where = function()
						return nil
					end,
					Busy = function()
						return nil
					end,
				},
				Friends = {
					List = function()
						return {}
					end,
					Team = function()
						return {}
					end,
				},
			},
		})
		local p = h:Join()
		for id, n in bag or {} do
			h:System("Bag"):Add(p, "thing", id, n, "test")
		end
		h:Step()
		local w: any = { h = h, p = p }
		function w.save(tiny_)
			h:Section(p, "Home").tiny = tiny_
			h.kernel.State:Dirty(p, { "profile", "Home", "tiny" })
			h:Step()
		end
		w.save(tiny)
		local c = t.ClientHarness.new(h, p)
		c:Advance(1.2, FRAME)
		w.c, w.home = c, c.kernel:Get("Home")
		w.yard = w.home:Yard()
		c.character.PrimaryPart.CFrame = Rules.frame(w.home:Mine())
			* CFrame.new(Config.TOWN.x + 8, 3, Config.TOWN.z + 12)
		c:Advance(2, FRAME)
		w.show = w.yard.extras.tiny
		return w
	end

	describe("Home, the tiny one with the suitcase", function()
		it("is chosen from what she has and is small, never what stands near the plank already", function()
			local pieces =
				{ p1 = { recipe = "toon/cottage", x = Config.TOWN.x, z = Config.TOWN.z, turn = 0, size = 0 } }
			expect(Tiny.pick(pieces, {}, 100, 7)).toBeNil()
			expect(Tiny.pick({}, {}, 100, 7)).toBeNil()
			expect(Tiny.pick({}, { ["toon/cottage"] = 1 }, 100, 7)).toBe("toon/cottage")
			expect(Tiny.pick({}, { home_seed = 3 }, 100, 7)).toBeNil()
			expect(Tiny.met(pieces, "toon/cottage")).toBe("p1")
			pieces.p1.x += 60
			expect(Tiny.met(pieces, "toon/cottage")).toBeNil()
			expect(#Tiny.built(2)).toBe(2)
			expect(#Tiny.built(40)).toBe(#Tiny.BUILDS)
			expect(Tiny.feast(5) and Tiny.feast(10) and not Tiny.feast(4) and not Tiny.feast(0)).toBe(true)
		end)

		it(
			"waits before the plank, moves in when its house stands there, and then something new is on the plank",
			function()
				local w = boot({ n = 1, day = 1, want = "toon/cottage" }, { ["toon/cottage"] = 1 })
				expect(w.show.one ~= nil).toBe(true)
				expect(w.show.parts.lamp ~= nil).toBe(true)
				expect(w.show.parts.ladder).toBeNil()
				local slot = w.h:System("Home"):Add(w.p, "toon/cottage", Config.TOWN.x, Config.TOWN.z + 6)
				w.save({ n = 2, day = 1, want = false, slot = slot })
				w.c:Advance(1, FRAME)
				expect(w.show.one ~= nil and w.show.one.moving == slot).toBe(true)
				w.c:Advance(9, FRAME)
				expect(w.show.one).toBeNil()
				expect(w.show.parts.ladder ~= nil).toBe(true)
				expect(w.c:Problems()).toEqual({})
			end
		)

		it("nobody stands there without a wish, and all of it goes with the ranch", function()
			local w = boot({ n = 5, day = 1, want = false })
			expect(w.show.one).toBeNil()
			local count = 0
			for _ in w.show.parts do
				count += 1
			end
			expect(count).toBe(5)
			w.yard:Destroy()
			expect(next(w.show.parts)).toBeNil()
			expect(w.c:Problems()).toEqual({})
		end)
	end)
end
