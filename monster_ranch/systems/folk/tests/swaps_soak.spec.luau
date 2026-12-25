--[[
	A thousand swaps, and nothing goes well. The real friends, the real blanket, the real handover (HandoverSoak in core/tests plays that one
	alone): six players on two servers put monsters down, change their minds, shake hands, take back, run away, hide each other, walk
	into a ring; servers die, ranches are full, the store is slow and fails, also after it has written. Every half second the store is read as if the world had ended
	there: each monster is somebody's, once, and Big Mama is at home.
	SOAK=100 plays so many evenings (34 without it), SEED=7 begins at another one.
]]
local World = require("./World")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local process = require("@lune/process")
	local USERS, EACH, SECONDS = 6, 6, 420
	local START = 1800000000
	local LINES = { "budling", "inklet", "mossbun" } -- few, so there is something twice to give away
	local Ranch, Look = t.Shared("Friends", "Config"), t.Shared("Folk", "Config").SWAP.LOOK

	local function soak(seed: number, count: { [string]: number })
		local rng = t.Package("Rng").new(seed)
		local now, order = 0, 0
		local queue: { any } = {}
		local store: { [string]: any } = {}
		local calm = true
		local function chance(p: number): boolean
			return rng:Float(0, 1) < p
		end
		local function add(what: string)
			count[what] = (count[what] or 0) + 1
		end

		local function resume(thread: thread, ...)
			local ok, why = coroutine.resume(thread, ...)
			if not ok then
				error(
					string.format("seed %d at %.1f s: %s", seed, now, debug.traceback(thread, tostring(why))),
					0
				)
			end
		end
		local function sync(s: any)
			local behind = START + now - s.adapters.Clock.Unix()
			if behind > 0 then
				s.adapters.advance(behind)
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
				local one = table.remove(queue, 1) :: any
				now = math.max(now, one.at)
				if not one.server.dead then
					sync(one.server)
					resume(one.thread)
				end
			end
			now = till
		end

		local function server(): any
			local adapters = t.MockAdapters.new({ startTime = START + now })
			adapters.store = store
			local s: any = { adapters = adapters, dead = false, busy = {} }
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
				adapters.Wait(if calm then 0.05 else rng:Float(0.05, 1.5))
				local luck = if calm then 1 else rng:Float(0, 1)
				if luck < 0.03 then
					add("failed")
					return false, "down"
				end
				local ok, result = plain(self, key, transform)
				adapters.Wait(if calm then 0.05 else rng:Float(0.05, 1.5))
				if luck < 0.06 then
					add("failed")
					return false, "nobody heard"
				end
				return ok, result
			end
			s.w = World.new(t, { adapters = adapters, real = { big = "Big", friends = "Friends" } })
			s.Friends = s.w.h:System("Friends")
			s.kernel = s.w.h.kernel
			return s
		end

		-- Whose each monster is, by the store alone. Each carries its number where the save has the second of its first day.
		local total = 0
		local function check()
			local owners = {}
			for user = 1, USERS do
				local data = store["player_" .. user].data
				local function has(monster)
					owners[monster.at] = (owners[monster.at] or "") .. user
				end
				local mine, mama = data.Friends, 0
				for _, monster in mine.monsters do
					has(monster)
					mama += if monster.way == "mama" then 1 else 0
				end
				for id, row in data._hand or {} do
					local box = store["hand_" .. string.match(id, "^%d+")]
					local yes = row.yes
					if yes == nil then
						yes = box ~= nil and box[id] ~= nil and box[id].yes
					end
					local what = if yes then row.gets else row.gave
					if what then
						has(what.monster)
					end
				end
				expect({ seed, now, user, mama }).toEqual({ seed, now, user, 1 })
				expect(#mine.team > 0).toBe(true)
				for _, id in mine.team do
					expect({ seed, now, id, mine.monsters[id] ~= nil }).toEqual({ seed, now, id, true })
				end
			end
			for n = 1, total do
				local who = owners[n]
				if not who or #who ~= 1 then
					error(
						string.format(
							"seed %d at %.1f s: monster %d is with %s",
							seed,
							now,
							n,
							who or "nobody"
						),
						0
					)
				end
			end
		end

		local servers = { server(), server() }
		local here: { any } = {} -- [user] = { server, player }
		local function join(user: number, s: any)
			local player = t.TestKernel.fakePlayer(user)
			here[user] = { server = s, player = player }
			s.w.at[player] = { x = user, z = 0 }
			s.adapters.Spawn(s.adapters._onAdded, player)
		end
		local function leave(user: number)
			local one = here[user]
			if one then
				here[user] = nil
				one.server.adapters.Spawn(one.server.adapters._onRemoving, one.player)
				one.server.w.at[one.player] = nil
				one.server.w.away[one.player] = nil
			end
		end
		local function die(s: any)
			if s.dead then
				return
			end
			add("deaths")
			s.dead = true
			for n, one in servers do
				if one == s then
					servers[n] = server()
				end
			end
			for user, one in table.clone(here) do
				if one.server == s then
					here[user] = nil
				end
			end
		end
		local function half()
			for _, s in servers do
				sync(s)
				s.adapters.Spawn(s.adapters._step)
			end
			run(0.5)
			for user, one in table.clone(here) do
				if one.player.kicked then
					leave(user)
				end
			end
			if total > 0 then
				check()
			end
		end

		-- Everybody gets her monsters the usual way, goes home and is saved.
		for user = 1, USERS do
			join(user, servers[1])
		end
		for _ = 1, 10 do
			half()
		end
		local numbered = 0
		for user = 1, USERS do
			local Friends, player = servers[1].Friends, here[user].player
			for n = 1, EACH - 1 do
				Friends:Join(
					player,
					{ line = LINES[(user + n) % 3 + 1], stuff = "ink", way = "giveBack", start = 1 }
				)
			end
			for _, id in Friends:List(player) do
				numbered += 1
				Friends:Get(player, id).at = numbered
			end
			servers[1].w.h:Section(player, "Folk").since -= 30 -- not her first day: strangers may ask her
		end
		for user = 1, USERS do
			leave(user)
		end
		for _ = 1, 10 do
			half()
		end
		total = numbered
		check()
		calm = false

		-- One evening of two people on a blanket.
		local function couple(s: any, a: any, b: any)
			local wait, h = s.adapters.Wait, s.w.h
			local function ask(player, action, args)
				return h.kernel.Net:Invoke(player, "Folk." .. action, args or {})
			end
			local function mine(player): string
				local list = if s.kernel:IsReady(player) then s.Friends:List(player) else {}
				if #list == 0 or chance(0.03) then
					return "m777"
				end
				return list[rng:Int(1, #list)]
			end
			-- Something happens to them at the worst moment: while the store is at work.
			local function trouble()
				s.adapters.Spawn(function()
					local who = if chance(0.5) then a else b
					local what = rng:Int(1, 9)
					wait(rng:Float(0, 7))
					local one = here[who.UserId]
					if not one or one.player ~= who then
						return
					elseif what <= 3 then
						add("leaves")
						leave(who.UserId)
						if what == 1 then -- and she is back at once, there or here
							join(who.UserId, servers[rng:Int(1, 2)])
						elseif what == 2 and here[a.UserId] and here[a.UserId].player == a then
							leave(a.UserId)
						end
					elseif what == 4 then
						die(s)
					elseif what == 5 then
						s.w.away[who] = "ring"
						wait(6)
						s.w.away[who] = nil
					elseif what == 6 then
						h.kernel.Bus:Publish("Hud.Hid", { by = a.UserId, who = b.UserId, on = true })
					elseif what == 7 then
						ask(who, "Leave")
					elseif what == 8 then
						ask(who, "Put", { id = mine(who) })
						wait(1)
						ask(who, "Shake")
					else
						for _, other in here do
							if other.server == s and other.player ~= a and other.player ~= b then
								ask(other.player, "Offer", { user = who.UserId })
								ask(who, "Offer", { user = other.player.UserId })
								break
							end
						end
					end
				end)
			end
			local function shake()
				wait(Look + 0.2)
				local first = ask(a, "Shake")
				if not first.ok then
					add("no: " .. first.err)
				end
				if chance(0.08) then
					ask(a, "Put", { id = mine(a) })
				end
				wait(rng:Float(0, 1))
				if chance(0.3) then
					trouble()
				end
				local session = h:Session(b, "Folk")
				local lay = session and session.swap
				if not lay or not lay.theirReady then
					return
				end
				local function last(player)
					local before = now
					local said = ask(player, "Shake")
					if now > before then
						add("swaps")
					end
					if said.ok and said.data.done then
						add("done")
						add(if lay.mine and lay.theirs then "both ways" else "presents")
						for _, player in { a, b } do
							local event = h:LastEvent(player, "Folk.Swapped")
							if s.kernel:IsReady(player) and event and now > before then
								local got = event.payload.got
								local row = got and s.Friends:Get(player, got.id)
								if got and got.id == "" then
									add("waits in the save")
								elseif got then
									expect({ seed, now, row and row.line }).toEqual({ seed, now, got.line })
								end
								local presents = h:Section(player, "Folk").presents
								expect(not presents or presents.n <= 3).toBe(true)
							end
						end
					end
				end
				-- Both at once, or one of them twice.
				s.adapters.Spawn(last, if chance(0.5) then a else b)
				last(b)
			end

			ask(a, "Offer", { user = b.UserId })
			wait(0.3)
			local yes = ask(b, "Offer", { user = a.UserId })
			if not (yes.ok and yes.data.swap) then
				add("no blanket")
				wait(2) -- she may not press faster
				s.busy[a.UserId], s.busy[b.UserId] = nil, nil
				return
			end
			local gift = rng:Int(1, 5)
			for n, player in { a, b } do
				if gift ~= n then
					ask(player, "Put", { id = mine(player) })
				end
			end
			shake()
			wait(1.2)
			if chance(0.3) then
				if ask(b, "Return", { n = 1 }).ok then
					add("back")
					shake()
				end
			end
			ask(a, "Leave")
			wait(1)
			s.busy[a.UserId], s.busy[b.UserId] = nil, nil
		end

		for _ = 1, SECONDS * 2 do
			for user = 1, USERS do
				if not here[user] and chance(0.2) then
					join(user, servers[if chance(0.7) then 1 else 2])
				end
			end
			-- Now and then every ranch is full, for some seconds or for minutes.
			if chance(0.04) then
				Ranch.MOST = if chance(0.4) then EACH else 400
			end
			for _, s in table.clone(servers) do
				local free = {}
				for user = 1, USERS do
					local one = here[user]
					if one and one.server == s and s.kernel:IsReady(one.player) and not s.busy[user] then
						table.insert(free, one.player)
					end
				end
				if #free > 1 then
					local a = table.remove(free, rng:Int(1, #free)) :: any
					local b = free[rng:Int(1, #free)]
					s.busy[a.UserId], s.busy[b.UserId] = true, true
					sync(s)
					s.adapters.Spawn(couple, s, a, b)
				end
			end
			half()
		end

		-- Everybody comes home, and nothing is on its way any more.
		calm, Ranch.MOST = true, 400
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
		local seen, all = {}, 0
		for user = 1, USERS do
			expect({ seed, user, store["player_" .. user].data._hand }).toEqual({ seed, user })
			local player = here[user].player
			for _, id in last.Friends:List(player) do
				local number = last.Friends:Get(player, id).at
				expect({ seed, number, seen[number] }).toEqual({ seed, number })
				seen[number] = true
				all += 1
			end
		end
		expect({ seed, all }).toEqual({ seed, total })
	end

	describe("A thousand swaps when nothing goes well", function()
		it("each monster is somebody's, once, at every moment, and at home in the end", function()
			local count: { [string]: number } = {}
			local first, evenings =
				tonumber(process.env.SEED or "1") :: number, tonumber(process.env.SOAK or "34") :: number
			local most, Asks = Ranch.MOST, t.Shared("Folk", "Config").ASKS
			local quiet = Asks.QUIET
			Asks.QUIET = 5 -- ten minutes of quiet are proven in swaps.spec; here they would keep everybody apart
			local ok, why = xpcall(function()
				for seed = first, first + evenings - 1 do
					soak(seed, count)
				end
			end, function(err)
				return tostring(err)
			end)
			Ranch.MOST, Asks.QUIET = most, quiet
			if not ok then
				error(why, 0)
			end
			local said = {}
			for name, n in count do
				table.insert(said, name .. " " .. n)
			end
			table.sort(said)
			print("  " .. table.concat(said, ", "))
			-- About 32 swaps an evening reach the store, 34 evenings are the thousand.
			expect({ evenings, (count.swaps or 0) >= 30 * evenings }).toEqual({ evenings, true })
			for _, what in { "both ways", "presents", "back", "deaths", "leaves", "failed" } do
				expect({ what, (count[what] or 0) >= evenings }).toEqual({ what, true })
			end
			expect((count["waits in the save"] or 0) > 0).toBe(true)
		end)
	end)
end
