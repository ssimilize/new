-- Found by reading (previews/reports/inputs.md, 25 Dec): building at home with a gamepad alone. The screen chooses the first button of every
-- tray for a pad (hud, Answer); home leaves A to whatever is chosen (home, World/Pad): so A never reaches the lawn.
-- "control" is green and shows that the case itself is sound; the others are red until the fault is mended. Whoever mends it may take it along.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("../../systems/odd/tests/Phone")
	local FRAME = 1 / 30

	-- One phone for all cases (it takes half a minute). closed = she stands on her ranch with the pad in her hand and does not build yet.
	local made: any = nil
	local function boot(closed: boolean?)
		if not made then
			made = Phone.boot(t, { more = { "home" } })
			local x, z = made:Ranch()
			made:Go(x, z + 6)
			made.c:Advance(1.5, FRAME)
			made.c:UseGamepad(true)
		end
		local r = made
		local home = r.c.kernel:Get("Home")
		local build = home:_parts().build
		r.c.world:Run(function()
			build:Close()
		end)
		r.c:Advance(1.5, FRAME)
		expect(build.On()).toBe(false)
		if closed then
			return r, build
		end
		r.c.world:Run(function()
			home:Build()
		end)
		r.c:Advance(0.1, FRAME)
		expect(build.On()).toBe(true)
		return r, build
	end
	local function count(r): number
		local n = 0
		for _ in r.h:System("Home"):Pieces(r.p) do
			n += 1
		end
		return n
	end
	local function chosen(r): string
		local gui = r.c:Selected()
		return if gui then gui.Name else "nothing"
	end
	local function any(build): string
		local slots = {}
		for slot, spot in build.yard.want do
			if not spot.on and string.sub(spot.recipe, 1, 4) ~= "work" then
				table.insert(slots, slot)
			end
		end
		table.sort(slots)
		return slots[1] or error("no piece")
	end

	describe("Building with a gamepad alone", function()
		it(
			"control: as long as no button is chosen, A takes what lies in the middle and sets it down again",
			function()
				local r, build = boot()
				local has = count(r)
				r.c.world.game:GetService("GuiService").SelectedObject = nil
				r.c:Press("ButtonA")
				expect(build.it ~= nil).toBe(true)
				r.c.world.game:GetService("GuiService").SelectedObject = nil
				r.c:Press("ButtonA")
				expect(build.it).toBeNil()
				r.c:Advance(1, FRAME)
				expect(count(r)).toBe(has)
			end
		)

		it("a second after building has begun, A takes what lies in the middle", function()
			local r, build = boot()
			r.c:Advance(1.5, FRAME)
			local on = chosen(r)
			r.c:Press("ButtonA")
			expect({ took = build.it ~= nil, A_was_for = on }).toEqual({ took = true, A_was_for = "nothing" })
		end)

		it("A sets down what she holds, and does not put it into the bag", function()
			local r, build = boot()
			local has, slot = count(r), any(build)
			r.c.world:Run(function()
				build:Choose(slot)
			end)
			r.c:Advance(1.5, FRAME)
			expect(build.it ~= nil).toBe(true)
			local on = chosen(r)
			r.c:Press("ButtonA")
			r.c:Advance(1.5, FRAME)
			expect({ pieces = count(r), A_was_for = on }).toEqual({ pieces = has, A_was_for = "nothing" })
		end)

		-- The button with the house has no key of its own, and nothing on the glass is chosen while she rides. What the engine does with
		-- the Select button of the pad (it walks over all buttons of the glass) is not tried here.
		it("some button of the pad begins to build", function()
			local r, build = boot(true)
			local by = "nothing"
			for _, name in
				{
					"ButtonA",
					"ButtonX",
					"ButtonY",
					"ButtonL1",
					"ButtonR1",
					"ButtonL2",
					"ButtonR2",
					"ButtonL3",
					"ButtonR3",
				}
			do
				r.c:Press(name)
				r.c:Advance(0.4, FRAME)
				if build.On() then
					by = name
					break
				end
				r.c:Press("ButtonB")
				r.c:Advance(0.4, FRAME)
			end
			for _, name in { "DPadUp", "DPadLeft", "DPadRight", "DPadDown" } do
				if by == "nothing" then
					r.c:KeyDown(name) -- held: to the right (a short press there is the map, as everywhere)
					r.c:Advance(0.5, FRAME)
					r.c:KeyUp(name)
					r.c:Advance(0.4, FRAME)
					by = if build.On() then name else by
					r.c:Press("ButtonB")
					r.c:Advance(0.6, FRAME)
				end
			end
			expect(by ~= "nothing").toBe(true)
		end)
	end)
end
