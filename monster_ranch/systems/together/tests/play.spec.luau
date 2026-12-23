-- The games on the plaza: the tower of pets and the bubble tag, their rules and their server.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Config = t.Shared("Together", "Play"), t.Shared("Together", "Config")
	local Laws = t.Content("Laws")

	local function row(kg: number, x: number)
		return { user = 1, name = "A", line = "budling", kg = kg, x = x }
	end
	local LINES = { "budling", "pebblet", "bubblin", "mochibun", "drizzlet", "inklet" }
	local function server(count: number)
		local h = t.TestKernel.new({
			systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "together" },
			startTime = 1798891200 + 60,
		})
		local kids = {}
		for index = 1, count do
			kids[index] = h:Join(nil, "Kid" .. index)
			for place, line in LINES do
				h:System("Pets"):Welcome(kids[index], line)
				h:Section(kids[index], "Pets").pets[line].eaten = Laws.eatenFor(30 * place)
			end
		end
		h:Advance(1)
		return h, kids, h.kernel.State:GlobalRoot("Together")
	end

	describe("The tower of pets", function()
		it("stands when it is straight and falls where it leans too far", function()
			local straight = {}
			for index = 1, 10 do
				straight[index] = row(50 * index, if index % 2 == 0 then 30 else -30)
			end
			expect(Rules.falls(straight)).toBe(nil)
			expect(Rules.falls({ row(50, 90) })).toBe(1)
			expect(Rules.falls({ row(50, 0), row(50, 90) })).toBe(2)
			-- Each a little to the same side: the lowest gives way.
			local lean = {}
			for index = 1, 8 do
				lean[index] = row(50, 35)
			end
			expect(Rules.falls(lean) ~= nil).toBe(true)
			-- Help finds a place that holds.
			local two = { row(50, 0), row(50, 60) }
			local new = row(50, 100)
			new.x = Rules.kind(two, new)
			expect(Rules.falls({ two[1], two[2], new })).toBe(nil)
		end)

		it("grows by many hands, falls, and nobody can knock it over again and again", function()
			local h, kids, state = server(3)
			for index = 1, 4 do
				h:Call(kids[index % 2 + 1], "Together.Stack", { line = LINES[index], x = 10 })
				h:Advance(1)
			end
			expect(#state.tower.rows).toBe(4)
			expect(state.tower.best).toBe(4)
			h:Reject(kids[2], "Together.Stack", { line = LINES[1], x = 0 }) -- she is up there
			h:Reject(kids[3], "Together.Stack", { line = "gravitoad", x = 0 }) -- not hers
			h:Advance(1)
			h:Call(kids[3], "Together.Stack", { line = "budling", x = 100 })
			expect(state.tower.state).toBe("fell")
			h:Reject(kids[3], "Together.Stack", { line = "pebblet", x = 100 })
			h:Advance(Config.TOWER_FELL + 1)
			expect(#state.tower.rows).toBe(0)
			for _, line in LINES do
				h:Call(kids[3], "Together.Stack", { line = line, x = 100 })
				h:Advance(1)
				expect(state.tower.state).toBe("up")
			end
			expect(#state.tower.rows).toBe(6)
		end)

		it("is full at ten, loses who leaves, and comes down when nobody builds", function()
			local h, kids, state = server(3)
			for index = 1, 6 do
				h:Call(
					kids[1],
					"Together.Stack",
					{ line = LINES[index], x = if index % 2 == 0 then 20 else -20 }
				)
				h:Call(kids[2], "Together.Stack", { line = LINES[index], x = 0 })
				h:Advance(1)
				if index == 3 then
					h:Leave(kids[1])
					kids[1] = kids[3]
					for _, one in state.tower.rows do
						expect(one.user).toBe(kids[2].UserId)
					end
					expect(#state.tower.rows).toBe(3)
				end
			end
			expect(#state.tower.rows).toBe(9)
			h:Call(kids[3], "Together.Stack", { line = "budling", x = 0 })
			expect(state.tower.state).toBe("full")
			h:Advance(Config.TOWER_FULL + 1)
			expect(#state.tower.rows).toBe(0)
			expect(state.tower.best).toBe(10)
			h:Call(kids[2], "Together.Stack", { line = "budling", x = 0 })
			h:Advance(Config.TOWER_IDLE + 2)
			expect(#state.tower.rows).toBe(0)
		end)
	end)

	describe("Bubble tag", function()
		it("waits for a second player, is given on by a touch, pops and begins again", function()
			local h, kids, state = server(3)
			h:Call(kids[1], "Together.Tag", { on = true })
			h:Advance(3)
			expect(state.tag.it).toBe(false)
			h:Call(kids[2], "Together.Tag", { on = true })
			local it1 = state.tag.it
			expect(it1 == kids[1].UserId or it1 == kids[2].UserId).toBe(true)
			local from, to = kids[1], kids[2]
			if it1 == to.UserId then
				from, to = to, from
			end
			h:Call(from, "Together.Pass", { user = to.UserId }) -- too early
			expect(state.tag.it).toBe(from.UserId)
			h:Advance(1)
			h:Call(to, "Together.Pass", { user = from.UserId }) -- he does not have it
			h:Call(from, "Together.Pass", { user = kids[3].UserId }) -- does not play
			h:Call(from, "Together.Pass", { user = from.UserId })
			expect(state.tag.it).toBe(from.UserId)
			h:Advance(1)
			h:Call(from, "Together.Pass", { user = to.UserId })
			expect(state.tag.it).toBe(to.UserId)
			h:Advance(1)
			h:Call(to, "Together.Pass", { user = from.UserId }) -- not straight back
			expect(state.tag.it).toBe(to.UserId)
			-- Nobody gives it on: it floats.
			h:Advance(Config.TAG_FLOATS)
			expect(state.tag.it).toBe(from.UserId)
			h:Advance(Config.TAG_LASTS)
			local popped = h:LastEvent(kids[3], "Together.Popped").payload
			expect(popped.user == from.UserId or popped.user == to.UserId).toBe(true)
			h:Advance(Config.TAG_AGAIN + 1)
			expect(state.tag.round).toBe(2)
			expect(state.tag.it ~= false).toBe(true)
		end)

		it("goes on when somebody leaves, stops when one is alone, ends when nobody is left", function()
			local h, kids, state = server(3)
			for _, kid in kids do
				h:Call(kid, "Together.Tag", { on = true })
			end
			local holder
			for _, kid in kids do
				holder = if kid.UserId == state.tag.it then kid else holder
			end
			h:Leave(holder)
			expect(state.tag.players["u" .. holder.UserId]).toBe(nil)
			expect(state.tag.players["u" .. state.tag.it] ~= nil).toBe(true)
			local left = {}
			for _, kid in kids do
				if kid ~= holder then
					table.insert(left, kid)
				end
			end
			h:Call(left[1], "Together.Tag", { on = false })
			expect(state.tag.it).toBe(false)
			h:Advance(20)
			expect(state.tag.it).toBe(false)
			h:Leave(left[2])
			expect(state.tag).toBe(false)
			h:Advance(60)
			expect(#t.warnings).toBe(0)
		end)
	end)
end
