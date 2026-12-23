-- Together on a phone: the Great Launch, with somebody who leaves before it goes.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")(t)
	local FRAME = Phone.FRAME

	describe("Together on a phone", function()
		it("joins the Great Launch, flies with the others and comes home", function()
			local h, players, c = Phone.world(4, Phone.QUARTER - 19)
			expect(c:Problems()).toEqual({})
			c:Click(Phone.button(c, "GreatJoin"))
			c:Advance(3, FRAME)
			expect(c:Store("global.Together.great.riders.u" .. players[1].UserId .. ".state")).toBe("in")
			for index = 2, 4 do
				h:Call(players[index], "Together.Join", {})
			end
			c:Advance(4, FRAME)
			local all = Phone.parts(c)
			local bodies = 0
			for _ in all.gather.bodies do
				bodies += 1
			end
			expect(bodies).toBe(4)
			h:Leave(players[3])
			local went = false
			c.kernel:_cue("Together.GreatGone"):Connect(function(riders)
				went = riders
			end)
			local Stage, shows = c.kernel.Core.Stage, {}
			local moment = Stage.Moment
			Stage.Moment = function(name, ...)
				if name == "together" then
					table.insert(shows, name)
				end
				return moment(name, ...)
			end
			c:Advance(11, FRAME)
			expect(went).toBe(3)
			expect(c:Problems()).toEqual({})
			c:Advance(90, 1 / 12)
			expect(#shows).toBe(1) -- one show for all who jump
			expect(c:Problems()).toEqual({})
			expect(all.gather:Busy()).toBe(false)
			expect(next(all.gather.bodies) == nil).toBe(true)
			local lent
			c.world:Run(function()
				lent = c.kernel:Get("Pets"):Borrow("budling", "Spec")
				c.kernel:Get("Pets"):GiveBack("budling")
			end)
			expect(lent ~= nil).toBe(true)
			expect(h:Section(players[1], "Together").great).toBe(1)
		end)
	end)
end
