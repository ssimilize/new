--# selene: allow(unused_variable)
-- What the pets wish for: bubbles, sentences in three languages, the screen, and how a wish comes true.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Yard = require("./Yard")(t)
	local Config = t.Shared("Ranch", "Config")
	local FRAME = Yard.FRAME

	describe("Wishes", function()
		local function wished(kinds: { string }, options: any?)
			local lines = { "staticat", "budling", "inklet" }
			local o = options or {}
			o.lines, o.clients = lines, { "ranch", "pets" }
			o.before = function(h, p)
				h:Section(p, "Eggs").hatched = 9
				local list = {}
				for index, kind in kinds do
					list[index] =
						{ line = lines[index], kind = kind, place = if kind == "home" then 1 else nil }
				end
				h:Section(p, "Ranch").wishes = list
				h.kernel.State:Dirty(p, { "profile", "Ranch", "wishes" })
				h.kernel.State:Dirty(p, { "profile", "Eggs", "hatched" })
				h.kernel.State:FlushAll()
			end
			return Yard.world(o)
		end

		for index = 1, #Config.Wishes, 3 do
			it(
				"bubbles and sentences of kinds " .. index .. " to " .. index + 2 .. ", in three languages",
				function()
					local kinds = {}
					for step = 0, 2 do
						table.insert(kinds, Config.Wishes[index + step].kind)
					end
					local locale = ({ "en-us", "es-mx", "pt-br" })[(index // 3) % 3 + 1]
					local h, p, c, ranch, parts = wished(kinds, { localeId = locale })
					c:Advance(1, FRAME)
					for _, kind in kinds do
						local button = Yard.named(c, "Wish_" .. kind)
						expect(button ~= nil).toBe(true)
						c:Click(button)
						c:Advance(0.2, FRAME)
					end
					for _, one in parts.wishes.open do
						expect(one.wide).toBe(true)
					end
					c:Open("Ranch.Wishes")
					c:Advance(0.5, FRAME)
					expect(Yard.named(c, "Wish3") ~= nil).toBe(true)
					expect(c.kernel.Core.UI.Gaps()).toEqual({})
					expect(c:Problems()).toEqual({})
				end
			)
		end

		it("eight strokes grant it: the bubble pops, the jar gets the stars once", function()
			local h, p, c, ranch, parts = wished({ "pat" })
			h:Section(p, "Flight").last = 200
			local granted = Yard.heard(c, "Ranch.WishGranted")
			c:Advance(1, FRAME)
			expect(Yard.named(c, "Wish_pat") ~= nil).toBe(true)
			for _ = 1, 8 do
				c:Request("Ranch.Pat", { line = "staticat" })
				c:Advance(0.6, FRAME)
			end
			c:Advance(3, FRAME)
			expect(#granted).toBe(1)
			expect(Yard.named(c, "Wish_pat")).toBe(nil)
			c:Advance(12, FRAME)
			expect(c.kernel:Get("Pets"):Jar()).toBe(h:System("Pets"):Stars(p))
			expect(c:Problems()).toEqual({})
		end)

		it("ten bubbles open and shut leave nothing behind", function()
			local h, p, c, ranch, parts = wished({ "pat", "fly" })
			c:Advance(1, FRAME)
			local function buttons(): number
				local count = 0
				for _, d in c.playerGui:GetDescendants() do
					if string.find(d.Name, "^Wish_") then
						count += 1
					end
				end
				return count
			end
			expect(buttons()).toBe(2)
			for _ = 1, 10 do
				c:Click(Yard.named(c, "Wish_pat"))
				c:Advance(0.1, FRAME)
			end
			c:Advance(4, FRAME)
			expect(buttons()).toBe(2)
			expect(c:Problems()).toEqual({})
		end)

		it("the button comes with the eighth egg; a card flies the camera to her", function()
			local h, p, c, ranch, parts = wished({ "fly" })
			expect(c:IsShown(Yard.named(c, "WishesPlace"))).toBe(true)
			c:Open("Ranch.Wishes")
			c:Advance(0.5, FRAME)
			c:Click(Yard.named(c, "Wish1"))
			c:Advance(0.5, FRAME)
			expect(parts.wishes.flown ~= nil).toBe(true)
			c:Advance(4, FRAME)
			expect(parts.wishes.flown).toBe(nil)
			local _, _, new = Yard.world({ clients = { "ranch", "pets" } })
			expect(new:IsShown(Yard.named(new, "WishesPlace"))).toBe(false)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
