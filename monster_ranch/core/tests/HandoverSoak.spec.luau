--[[
	Many handovers at once, and nothing goes well: the store takes up to three seconds and fails now and then (also after it has
	written), servers die, people leave in the middle and are on another server at once. Four people, eight things. Every half
	second the store is read as if the world had ended there: each thing is somebody's, once.
	SOAK=200 runs so many seeds (12 without it).
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local process = require("@lune/process")
	local MockAdapters = t.MockAdapters
	local USERS, THINGS, SECONDS = 4, 8, 240
	local START = 1790000000

	local function soak(seed: number): { [string]: number }
		local rng = t.Package("Rng").new(seed)
		local now, order = 0, 0
		local queue: { any } = {}
		local store: { [string]: any } = {}
		local count = { asked = 0, moved = 0, refused = 0, later = 0, deaths = 0, leaves = 0, failed = 0 }
		local calm = false -- at the end everything goes well

		local function resume(thread: thread, ...)
			local ok, why = coroutine.resume(thread, ...)
			if not ok then
				error(debug.traceback(thread, tostring(why)), 0)
			end
		end
		local function run(seconds: number)
			local till = now + seconds
			while true do
				table.sort(queue, function(a, b)
					return if a.at == b.at then a.order < b.order else a.at < b.at
				end)
				if not queue[1] or queue[1].at > till then
					break
				end
				local one = table.remove(queue, 1)
				now = math.max(now, one.at)
				if not one.server.dead then
					one.server.adapters.setTime(START + now)
					resume(one.thread)
				end
			end
			now = till
		end

		local function server(): any
			local adapters = MockAdapters.new({ startTime = START + now })
			adapters.store = store
			local s: any = { adapters = adapters, dead = false, room = true }
			adapters.Wait = function(seconds)
				order += 1
				table.insert(
					queue,
					{ at = now + seconds, order = order, thread = coroutine.running(), server = s }
				)
				coroutine.yield()
			end
			adapters.Spawn = function(fn, ...)
				resume(coroutine.create(fn), ...)
			end
			local plain = adapters.DataStore.Update
			adapters.DataStore.Update = function(self, key, transform)
				adapters.Wait(rng:Float(0.05, 1.5))
				local luck = if calm then 1 else rng:Float(0, 1)
				if luck < 0.04 then
					count.failed += 1
					return false, "down"
				end
				local ok, result = plain(self, key, transform)
				adapters.Wait(rng:Float(0.05, 1.5))
				if luck < 0.08 then
					count.failed += 1
					return false, "nobody heard"
				end
				return ok, result
			end
			local kernel = t.Core("server", "Kernel").new({
				adapters = adapters,
				contracts = t.Package("Contracts").new(),
			})
			s.kernel = kernel
			local function things(player)
				return s.ctx:Section(player).things
			end
			local function put(player, what)
				if not s.room then
					return false
				end
				assert(not things(player)[what.name], "she has it already")
				things(player)[what.name] = true
				return true
			end
			kernel:AddSystem({
				Name = "Shop",
				Profile = {
					Version = 1,
					Default = function()
						return { things = {} }
					end,
				},
				Init = function(ctx)
					s.ctx = ctx
					ctx.Handover:Kind("thing", {
						leave = function(player, name)
							if not things(player)[name] then
								return nil, "gone"
							end
							things(player)[name] = nil
							return { name = name }
						end,
						take = put,
						back = put,
					})
				end,
			})
			kernel:Start()
			return s
		end

		-- Whose each thing is, by the store alone.
		local function check(where: string)
			local owners = {}
			for user = 1, USERS do
				local data = store["player_" .. user].data
				local function has(what)
					if what then
						owners[what.name] = (owners[what.name] or "") .. user
					end
				end
				for name in data.Shop.things do
					has({ name = name })
				end
				for id, row in data._hand or {} do
					local box = store["hand_" .. string.match(id, "^%d+")]
					local yes = row.yes
					if yes == nil then
						yes = box ~= nil and box[id] ~= nil and box[id].yes
					end
					has(if yes then row.gets else row.gave)
				end
			end
			for n = 1, THINGS do
				local who = owners["t" .. n]
				if not who or #who ~= 1 then
					error(
						string.format(
							"seed %d, %s at %.1f s: t%d is with %s",
							seed,
							where,
							now,
							n,
							who or "nobody"
						),
						0
					)
				end
			end
		end

		for user = 1, USERS do
			store["player_" .. user] = {
				v = 1,
				data = { Shop = { things = { ["t" .. user] = true, ["t" .. user + USERS] = true } } },
			}
		end
		local servers = { server(), server() }
		local here: { any } = {} -- [user] = { server, player }

		local function join(user: number, s: any)
			local player = t.TestKernel.fakePlayer(user)
			here[user] = { server = s, player = player }
			s.adapters.Spawn(s.adapters._onAdded, player)
		end
		local function leave(user: number)
			local one = here[user]
			here[user] = nil
			one.server.adapters.Spawn(one.server.adapters._onRemoving, one.player)
		end

		local function pass()
			local s = servers[rng:Int(1, 2)]
			local list = s.ctx:Players()
			if #list < 2 then
				return
			end
			table.sort(list, function(a, b)
				return a.UserId < b.UserId
			end)
			local a = table.remove(list, rng:Int(1, #list))
			local b = list[rng:Int(1, #list)]
			local swap = rng:Float(0, 1) < 0.5
			local refA, refB = "t" .. rng:Int(1, THINGS), "t" .. rng:Int(1, THINGS)
			for name in s.ctx:Section(a).things do
				refA = name
			end
			for name in s.ctx:Section(b).things do
				refB = if rng:Float(0, 1) < 0.8 then name else refB
			end
			count.asked += 1
			s.adapters.Spawn(function()
				local got, why, _
				if swap then
					got, _, why = s.ctx.Handover:Swap("thing", a, refA, b, refB)
				else
					got, why = s.ctx.Handover:Give("thing", a, refA, b)
				end
				local what = if got then "moved" elseif why == "later" then "later" else "refused"
				count[what] += 1
			end)
		end

		local function half()
			for _, s in servers do
				s.adapters.setTime(START + now)
				s.adapters.Spawn(s.adapters._step)
			end
			run(0.5)
			for user, one in table.clone(here) do
				if one.player.kicked then
					leave(user)
				end
			end
			check("in the store")
		end

		for _ = 1, SECONDS * 2 do
			for user = 1, USERS do
				if not here[user] and rng:Float(0, 1) < 0.2 then
					join(user, servers[if rng:Float(0, 1) < 0.7 then 1 else 2])
				elseif here[user] and rng:Float(0, 1) < 0.015 then
					count.leaves += 1
					leave(user)
				end
			end
			if rng:Float(0, 1) < 0.5 then
				pass()
			end
			for n, s in servers do
				s.room = rng:Float(0, 1) < 0.9
				if rng:Float(0, 1) < 0.01 then
					count.deaths += 1
					s.dead = true
					servers[n] = server()
					for user, one in table.clone(here) do
						if one.server == s then
							here[user] = nil
						end
					end
				end
			end
			half()
		end

		-- Everybody comes home, and nothing is on its way any more.
		calm = true
		for user in table.clone(here) do
			leave(user)
		end
		for _ = 1, 120 do
			half()
		end
		local last = server()
		servers = { last }
		for user = 1, USERS do
			join(user, last)
		end
		for _ = 1, 500 do
			half()
		end
		local all = 0
		for user = 1, USERS do
			local data = store["player_" .. user].data
			expect({ seed, user, data._hand }).toEqual({ seed, user })
			for _ in last.ctx:Section(here[user].player).things do
				all += 1
			end
		end
		expect({ seed, all }).toEqual({ seed, THINGS })
		return count
	end

	describe("Handovers when nothing goes well", function()
		it("each thing is somebody's, once, in the store at every moment and at home in the end", function()
			local sum: { [string]: number } = {}
			for seed = 1, tonumber(process.env.SOAK or "12") :: number do
				for name, n in soak(seed) do
					sum[name] = (sum[name] or 0) + n
				end
			end
			local said = {}
			for name, n in sum do
				table.insert(said, name .. " " .. n)
			end
			table.sort(said)
			print("  " .. table.concat(said, ", "))
			expect(sum.moved > 100 and sum.deaths > 10 and sum.later > 0 and sum.failed > 50).toBe(true)
		end)
	end)
end
