-- One dream on the screen with the true neighbours: big, friends and riding on both sides. A thumb rides from the first tile to the morning.
local RobloxMock = require("../../../scripts/runtime/RobloxMock")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local function shared(name)
		return t.Shared("Dreams", name)
	end
	local Config, Make = shared("Config"), shared("Make")

	local function start()
		local h = t.TestKernel.new({
			systems = { "big", "bag", "land", "friends", "mount", "wild", "hold", "dreams" },
		})
		local p = h:Join()
		h.kernel.Data:Get(p)._meta.created -= 15 * 86400 -- her own day 15
		p = h:Rejoin(p)
		local Friends = h:System("Friends")
		-- Big Mama is there from the first minute; two more come along.
		local ids = { Friends:Lead(p) }
		for _, new in
			{
				{ line = "pebblet", stuff = "clay", way = "visitor", start = 2 },
				{ line = "mochibun", stuff = "plush", way = "visitor", start = 2 },
			}
		do
			table.insert(ids, (Friends:Join(p, new)))
		end
		for _, land in
			{ "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
		do
			h:System("Big"):Grant(p, land)
		end
		local c = t.ClientHarness.new(h, p, {
			clients = { "big", "land", "friends", "mount", "hud", "world_halls", "world_sugar", "dreams" },
			ground = false,
		})
		c:Advance(1)
		return {
			h = h,
			p = p,
			c = c,
			ids = ids,
			Friends = Friends,
			Dreams = h:System("Dreams"),
			Client = c.kernel:Get("Dreams"),
		}
	end

	describe("Dreams on the screen", function()
		it("falls asleep, finds one bare tile, and the world is dreamt in front of its feet", function()
			local w = start()
			local riding = w.c.kernel:Get("Mount")
			local bed = riding:Place().Position
			w.c.world:Run(function()
				w.Client:Fall(w.ids)
			end)
			w.c:Advance(1.2)
			local row = w.Dreams:Of(w.p)
			expect(row ~= nil).toBe(true)
			expect(w.Client:Now().id).toBe(row.id)
			local folder = w.c.world.workspace:FindFirstChild("Dream")
			expect(folder ~= nil).toBe(true)
			local early = #folder:GetDescendants()
			-- She stands on the tile, not under it.
			local x, y, z = w.Client:At()
			local made = Make.floor(row, row.floor, row.door or nil)
			expect(math.abs(x - made.start.x) < 40 and math.abs(z - made.start.z) < 40).toBe(true)
			expect(math.abs(y - Config.HIGH) < 1).toBe(true)
			expect(w.c:Problems()).toEqual({})
			-- Further on there is nothing yet; it comes when she does.
			local rx, rz = Make.point(made.rooms[2], 0, 20)
			local sx, sz = Config.slot(row.slot)
			w.h:System("Mount"):Put(w.p, sx + rx, Config.HIGH, sz + rz, "dream")
			w.c:Advance(3)
			expect(#folder:GetDescendants() > early).toBe(true)
			-- And back in one's own bed: nothing is left of it.
			w.c.world:Run(function()
				w.Client:Wake()
			end)
			local high = 0
			for _ = 1, 15 do
				w.c:Advance(0.1)
				high = math.max(high, riding:Place().Position.Y - bed.Y)
			end
			expect(high < 3).toBe(true) -- and nothing throws her out of it
			expect(w.Client:Now()).toBeNil()
			expect(w.c.world.workspace:FindFirstChild("Dream")).toBeNil()
			expect(w.c:Problems()).toEqual({})
		end)

		it("rides with the thumb over the first tile into the first room", function()
			local w = start()
			w.c.world:Run(function()
				w.Client:Fall(w.ids)
			end)
			w.c:Advance(1.5)
			local row = w.Dreams:Of(w.p)
			local made = Make.floor(row, row.floor, row.door or nil)
			local human = w.c.character:FindFirstChildOfClass("Humanoid")
			local x, _, z = w.Client:At()
			local gx, gz = Make.point(made.rooms[1], 0, 12)
			local far = math.sqrt((gx - x) ^ 2 + (gz - z) ^ 2)
			RobloxMock.rawSet(
				human,
				"MoveDirection",
				w.c.globals.Vector3.new((gx - x) / far, 0, (gz - z) / far)
			)
			w.c:Advance(3)
			local nx, ny, nz = w.Client:At()
			local left = math.sqrt((gx - nx) ^ 2 + (gz - nz) ^ 2)
			expect(left < far - 20).toBe(true)
			expect(ny > Config.HIGH - 2).toBe(true)
			-- The server believes it.
			local at = w.h:System("Mount"):Where(w.p)
			local sx, sz = Config.slot(row.slot)
			expect(math.abs(at.x - sx - nx) + math.abs(at.z - sz - nz) < 40).toBe(true)
			expect(w.c:Problems()).toEqual({})
		end)

		it("stays inside its budget while all three rooms stand", function()
			local w = start()
			w.c.world:Run(function()
				w.Client:Fall(w.ids)
			end)
			w.c:Advance(1.5)
			local row = w.Dreams:Of(w.p)
			local made = Make.floor(row, row.floor, row.door or nil)
			local folder = w.c.world.workspace:FindFirstChild("Dream")
			local slot = { Config.slot(row.slot) }
			for _, room in made.rooms do
				local x, z = Make.point(room, 0, 85)
				w.h:System("Mount"):Put(w.p, slot[1] + x, Config.HIGH, slot[2] + z, "dream")
				w.c:Advance(3)
			end
			expect(#folder:GetDescendants() <= 1500).toBe(true)
			expect(w.c:Problems()).toEqual({})
		end)
	end)
end
