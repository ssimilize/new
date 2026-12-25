-- Hide and seek between two players, as one of them sees it on her phone.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Real = require("./Real")
	local Plan = t.Shared("Tasks", "Kinds.Seek")
	local FRAME, ID = 1 / 20, "stump_count"

	local function start(): any
		local h = t.TestKernel.new({ systems = Real.SERVER })
		local p, q = h:Join(), h:Join()
		Real.ready(h, p)
		Real.ready(h, q)
		local c = t.ClientHarness.new(h, p, {
			clients = Real.CLIENT,
			viewport = t.Roblox.Vector2.new(568, 320),
		})
		c:Advance(1, FRAME)
		local r, friend = Real.new(h, c, p, 4), Real.new(h, c, q, 4)
		friend:Body(q.UserId)
		local place = h:System("Tasks"):Place(ID)
		r:Go(place.x + 12, place.z)
		friend:Go(place.x - 12, place.z)
		c:Advance(1.5, FRAME)
		local function hide(one: any, who: any)
			local spot = h:System("Tasks"):Hint(who, ID)
			one:Go(spot.x, spot.z)
			one.Big:SetSize(who, one.Mount:Lead(who), spot.size)
			c:Advance(Plan.STILL + 1, FRAME)
			local now, at = h.kernel.State:GlobalRoot("Tasks").open[ID].now, one.Mount:Where(who)
			if not now.hid["u" .. who.UserId] then
				local may = now.may["u" .. who.UserId]
				local since = h.adapters.Clock.Unix() - now.at
				error(
					`she is nothing: may {may}, {since} of {now.count} s, wanted {spot.x} {spot.z} size {spot.size}, `
						.. `is at {at.x} {at.z} size {one.Big:Size(one.Mount:Lead(who))}, busy {one.Mount:Busy(
							who
						)}`
				)
			end
		end
		return { h = h, c = c, p = p, q = q, r = r, friend = friend, hide = hide, view = r:View(ID) }
	end

	describe("Hide and seek on a phone", function()
		it("whoever counts sees the friend go, and later one thing too many", function()
			local w = start()
			local Mount = w.c.kernel:Get("Mount")
			w.r:Ask(ID)
			w.c:Advance(1, FRAME)
			expect(Mount:Hidden(w.q.UserId)).toBe(true)
			w.hide(w.friend, w.q)
			local row = w.view.hid["u" .. w.q.UserId]
			expect({ row.mask, row.dress ~= nil }).toEqual({ true, false }) -- not while I count
			w.c:Advance(Plan.LONG, FRAME)
			expect({ Mount:Hidden(w.q.UserId), row.dress ~= nil, row.tail ~= nil }).toEqual({
				true,
				true,
				true,
			})
			-- she moves: there she is
			local at = w.friend.Mount:Where(w.q)
			w.friend:Go(at.x + 30, at.z)
			w.c:Advance(0.6, FRAME)
			expect({ Mount:Hidden(w.q.UserId), row.dress ~= nil }).toEqual({ false, false })
		end)

		it("I am a thing on my own screen too, and nothing of it stays when I ride away", function()
			local w = start()
			local Mount = w.c.kernel:Get("Mount")
			w.h:Invoke(w.q, "Tasks.Begin", { task = ID })
			w.c:Advance(0.5, FRAME)
			w.hide(w.r, w.p)
			local row = w.view.hid["u" .. w.p.UserId]
			expect({ row.mask, row.dress ~= nil, Mount:Hidden(w.p.UserId) }).toEqual({ true, true, true })
			w.r:Go(-900, 900)
			w.c:Advance(1.5, FRAME)
			expect({ w.r:View(ID) == nil, Mount:Hidden(w.p.UserId) }).toEqual({ true, false })
		end)
	end)
end
