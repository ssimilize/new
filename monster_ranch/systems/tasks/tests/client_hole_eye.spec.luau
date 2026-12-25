-- The eye at a mouse hole, with every system of this version started: it is always in the same world as she is, frame by frame, and whoever
-- comes out sees herself and the meadow at once, whichever way she leaves. The holes: under Granny Bun and beside or under every Hill
-- that sleeps in Toon, and one with a way through. First play in Studio (25 Dec 2026): all green below, all black afterwards.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local phone = require("./Phone")(t)
	local FRAME, DEEP = 1 / 30, -60

	describe("The eye at a mouse hole, in the whole game", function()
		local Config, Fit = t.Shared("Tasks", "Config"), t.Shared("Tasks", "Fit")
		local Hills = t.Shared("Hills", "Config")
		local r, c, h, p = phone(3, 262, -240, true)
		local mount = c.kernel:Get("Mount")
		local function eye(): any
			return c.globals.workspace.CurrentCamera.CFrame
		end
		-- frame by frame; says the first picture that is wrong
		local function watch(seconds: number, what: string)
			for n = 1, math.ceil(seconds / FRAME) do
				c:Advance(FRAME, FRAME)
				local her, from = mount:Place().Position, eye().Position
				local wrong = (her.Y < DEEP) ~= (from.Y < DEEP) or (her - from).Magnitude > 60
				if wrong then
					error(`{what}, frame {n}: she is at {her}, the eye at {from}`)
				end
			end
		end
		-- she is in the picture, and the eye is on the meadow's side of the hole and not in its mound
		local function sees(place: any, what: string)
			local her, at = mount:Place().Position + t.Roblox.Vector3.new(0, 1, 0), eye()
			local there = at:PointToObjectSpace(her)
			local _, ahead = Fit.into(place, at.Position.X, at.Position.Z)
			local fine = there.Z < 0 and math.abs(there.X) < -there.Z and math.abs(there.Y) < -there.Z
			expect({ what, fine, ahead > 9, at.Position.Y > r.Land:Height(at.X, at.Z) }).toEqual({
				what,
				true,
				true,
				true,
			})
		end
		local function goes(id: string): any
			local place = r.Tasks:Place(id)
			r:Size(0)
			r:Go(Fit.out(place, 0, 12))
			c:Advance(1.5, FRAME)
			-- whatever is asleep there for her is awake
			local Caps = h:System("Caps")
			if not Caps:Awake(p, "hole") then
				Caps:Wake(p, "hole")
			end
			r:Ask(id)
			watch(2, id .. " in")
			expect({ id, h:Session(p, "Tasks").now ~= false }).toEqual({ id, true })
			expect({ id, mount:Place().Position.Y < -200 }).toEqual({ id, true })
			return place
		end

		-- the nearest hole of every Hill that sleeps in this land, and the way through
		local ids: { string } = { "posy_root" }
		for _, hill in Hills.Rows do
			local best, least = nil, 200
			for _, place in Config.PLACES.toon do
				local far = math.sqrt((place.x - hill.x) ^ 2 + (place.z - hill.z) ^ 2)
				if hill.land == "toon" and place.kind == "hole" and not place.through and far < least then
					best, least = place.id, far
				end
			end
			if best and not table.find(ids, best) then
				table.insert(ids, best)
			end
		end
		for _, place in Config.PLACES.toon do
			if place.kind == "hole" and place.through then
				table.insert(ids, place.id)
			end
		end

		for _, id in ids do
			it("below and out again by the red ribbon: " .. id, function()
				local place = goes(id)
				h:Call(p, "Tasks.Leave")
				watch(0.5, id .. " out")
				expect(h:Session(p, "Tasks").now).toBe(false)
				sees(place, id)
				-- and also if she does not take a step for a while
				watch(3, id .. " waits")
				sees(place, id .. " later")
			end)
		end

		it("the end of the time brings her up", function()
			local place = goes("posy_root")
			local this = h:Session(p, "Tasks").now
			this.at -= Config.LOST + 1
			this.deed = this.at
			watch(1, "too long")
			expect(h:Session(p, "Tasks").now).toBe(false)
			sees(place, "too long")
		end)

		for _, why in { "call", "fight" } do
			it("a " .. why .. " takes her away, and the hole does not pull her back", function()
				local place = goes("posy_root")
				local x, z = place.x + 40, place.z + 260
				if why == "fight" then
					expect(r.Mount:Take(p, "fight")).toBe(true)
				end
				r.Mount:Put(p, x, r.Land:Height(x, z), z, why)
				watch(0.5, why)
				watch(3, why .. " later")
				local at = r.Mount:Where(p)
				expect((at.x - x) ^ 2 + (at.z - z) ^ 2 < 30 ^ 2).toBe(true)
				expect(h:Session(p, "Tasks").now).toBe(false)
				expect(r:View("posy_root") == nil or r:View("posy_root").rooms == nil).toBe(true)
				if why == "fight" then
					r.Mount:Give(p, "fight")
				end
				c:Advance(1, FRAME)
			end)
		end

		it("breaks nothing", function()
			expect(c:Problems()).toEqual({})
		end)
	end)
end
