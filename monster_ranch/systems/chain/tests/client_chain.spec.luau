-- The bricks on the real client: touched, fallen, up again; and what the server makes of it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Home", "Rules")
	local CFrame = t.Roblox.CFrame
	local FRAME = 1 / 30
	local Z = { 0, 2, 8, 28 } -- kitten, horse, house, hill, each within reach of the last

	local function boot(near: boolean?)
		local h = t.TestKernel.new({
			systems = { "big", "bag", "home", "chain" },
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
					Near = function()
						return near ~= false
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
					Key = function(_, player, id)
						return "m_" .. player.UserId .. "_" .. tostring(id)
					end,
				},
			},
		})
		local p = h:Join()
		local Home, slots = h:System("Home"), {}
		for index, z in Z do
			slots[index] = Home:Add(p, "home_brick", 0, z - 20)
			local piece = Home:Pieces(p)[slots[index]]
			piece.x, piece.z = 0, z - 20
		end
		-- A size is a matter of lights: Big has it, home hears of it.
		Home:RegisterLights("spec", function()
			return 60
		end)
		for index, slot in slots do
			if index ~= 2 then
				local ok, why = h:System("Big"):SetSize(p, Rules.key(p.UserId, slot), index - 1)
				expect(why or ok).toBe(true)
			end
			expect(Home:Pieces(p)[slot].size).toBe(index - 1)
		end
		return h, p, slots
	end

	describe("Chain on the server", function()
		it("tells everybody, pays each kind of thing once, and rests until all stand again", function()
			local h, p, slots = boot()
			local site = h:System("Home"):Site(p).id
			local Bag = h:System("Bag")
			local stars, ran = Bag:Count(p, "star", "all"), nil
			h.kernel.Bus:Subscribe("Chain.Ran", function(_, told)
				ran = told
			end)
			h:Call(p, "Chain.Tickle", { site = site, slot = slots[1] })
			expect(ran.links).toBe(4)
			expect(ran.hill).toBe(true)
			expect(t.Shared("Caps", "Rules").proves(t.Content("Firsts").ById.row, ran)).toBe(true) -- the first time of it counts
			expect(ran.owner).toBe(p.UserId)
			expect(Bag:Count(p, "star", "all")).toBe(stars + 15)
			expect(h:Section(p, "Chain").best.slot).toBe(slots[1])
			h:Advance(2)
			expect(h:Reject(p, "Chain.Tickle", { site = site, slot = slots[1] })).toBe(
				"It is still getting up."
			)
			h:Advance(6)
			h:Call(p, "Chain.Tickle", { site = site, slot = slots[1] })
			expect(Bag:Count(p, "star", "all")).toBe(stars + 15)
		end)
		it("wants you to be there", function()
			local h, p, slots = boot(false)
			local site = h:System("Home"):Site(p).id
			expect(h:Reject(p, "Chain.Tickle", { site = site, slot = slots[1] })).toBe("It is too far away.")
			expect(h:Reject(p, "Chain.Tickle", { site = "s99", slot = slots[1] })).toBe("It is too far away.")
		end)
	end)

	describe("Chain on the screen", function()
		it("four bricks fall one after the other and stand again where they stood", function()
			local h, p, slots = boot()
			h.kernel.State:Dirty(p, { "profile", "Home" })
			h:Step()
			local c = t.ClientHarness.new(h, p, { clients = { "big", "bag", "home", "chain" } })
			c:Advance(1, FRAME)
			local Home, Chain = c.kernel:Get("Home"), c.kernel:Get("Chain")
			c.character.PrimaryPart.CFrame = Rules.frame(Home:Mine()) * CFrame.new(56, 3, -20) -- beside the large one, not in it
			c:Advance(2, FRAME)
			local yard = Home:Yard()
			local function up(slot)
				return yard.pieces[slot]:Frame("all").UpVector.Y
			end
			for _, slot in slots do
				expect(yard.pieces[slot] ~= nil).toBe(true)
				expect(up(slot) > 0.99).toBe(true)
			end
			for index, slot in slots do
				expect(yard:Drawn(slot)).toBe(index - 1)
			end
			c.world:Run(function()
				yard:Act(slots[1])
			end)
			expect(Chain:Playing(p.UserId)).toBe(true)
			c:Advance(0.1, FRAME)
			expect(up(slots[1]) < 0.9999 and up(slots[2]) > 0.99).toBe(true)
			-- The picture runs along: near the small one now, low beside the large one later.
			local eye = Chain:Film()
			expect(eye ~= nil).toBe(true)
			local eyes = require("../../../core/tests/BlindHelp")(c)
			local first = (eye.from - yard.pieces[slots[1]].At.Position).Magnitude
			expect(first < 40).toBe(true)
			for _ = 1, 90 do
				c:Advance(1 / 30, FRAME)
				eyes.look(1 / 30)
			end
			eyes.good()
			local back = eye.from - yard.pieces[slots[4]].At.Position
			expect(back.Magnitude > 60 and back.Magnitude < 130).toBe(true)
			expect(back.Y < 20).toBe(true) -- low, looking up at it
			for _, slot in slots do
				expect(up(slot) < 0.5).toBe(true)
			end
			-- The hill never reaches the ground: the paw has it.
			local function count(name: string): number
				local found = 0
				for _, one in c.world.workspace:GetChildren() do
					if one.Name == name then
						found += 1
					end
				end
				return found
			end
			expect(count("toon/chain_paw")).toBe(1)
			local tip = yard.pieces[slots[4]]:Frame("all") * t.Roblox.Vector3.new(0, 96, 0)
			expect(tip.Y > 30 and tip.Y < 55).toBe(true)
			c:Advance(4, FRAME)
			expect(count("toon/chain_paw")).toBe(0)
			-- What it earned hangs at the gate, and the first of them wears a bow.
			expect(count("toon/chain_flag")).toBe(1)
			expect(count("toon/chain_cord_1")).toBe(1)
			expect(count("toon/chain_bow")).toBe(1)
			expect(Chain:Playing(p.UserId)).toBe(false)
			expect(Chain:Film()).toBe(nil)
			for _, slot in slots do
				expect(up(slot) > 0.99).toBe(true)
			end
			expect(#c:Problems()).toBe(0)
		end)
	end)
end
