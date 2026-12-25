--[[
	Dreams, server: three sleepers make a dungeon out of place, trouble and wish. It keeps the row of each dream, sees from the bodies which rooms are
	done (shared/Judge), lets the trouble act on sizes, and pays when somebody wakes. The floors themselves come from the seed on every device.

	Save      depth = deepest floor, seen = { [place] = true }, paid = { day, floors = { [f<n>] = true } }: a floor NUMBER pays once a real day
	          week = { id = Calendar.week, depth } | nil: how deep she got in the dream of the week (shared/Weekly)
	          sewed = real day on which a dream last sewed a quarter of a heart
	          woken = { day, by = { [<owner>_<monster>] = true } }: whose wish has already brought her its presents on this real day
	          lullaby = { id, wish } | nil: what this monster dreams of next, sung to it from outside (Dreams:Wish); the dream takes it
	Session   came = the real day she first came: content/Opening says when her own friends dream. In somebody else's dream she may come before
	Global    open = { [d<n>] = { id, slot, seed, place, trouble, wish, week = false | n, first, floor, door = false | 0..3, allows, began, ends, users = { user id },
	              kit = { lights, team = { { hold, stuff } } },               what the floor was made for (Make.floor)
	              sleepers = { { id, user, line, stuff, coat, size, calls, past = { { kind, land, size } } } }, power = false | { id, till },
	              done = { boolean }, gate = { boolean }, guard = 1.., grown = { 0..3: what the garden made of a toy }, found, wished,
	              bed = { x, y, z } | false: where the heap lies and the bubble stands,
	              asked = { [u<id>] = true }: who may come in although they are no friends: whoever is invited at the dreamer's home } }

	API
	  Dreams:Of(player) -> the row of open she is in, or nil
	  Dreams:Wish(player, monster id, wish id) -> boolean      what that one dreams of next (shared/Wishes: moon, choir, party ..), whichever of the
	                                                           three it is; false when it cannot: not hers, no such wish, hers do not dream yet
	  Dreams:Fresh(player) -> { place id }             where she could dream today and has never been: what those at home dream of when they fall asleep
	                                                   first (shared/Places); {} as long as hers do not dream
	Cheats    a door from afar, of another size, before the rooms are done or within 20 s: refused. Standing about: stars only for done rooms,
	          and only for whoever has come as far as the middle of a room on that floor. In and out of a dream whose wish came true: its
	          presents only after a floor one has walked, and once a real day from each sleeper. Strangers do not get in, and the last
	          door is the dreamer's own while she is there. The dream of the week counts the floors one has walked oneself.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Rules = require(ReplicatedStorage.Content.Big)
local Lands = require(ReplicatedStorage.Content.Lands)
local Opening = require(ReplicatedStorage.Content.Opening)
local Shared = ReplicatedStorage.Systems.Dreams
local Config = require(Shared.Config)
local Judge = require(Shared.Judge)
local Make = require(Shared.Make)
local Past = require(Shared.Past)
local Places = require(Shared.Places)
local Solver = require(Shared.Solver)
local Troubles = require(Shared.Troubles)
local Weekly = require(Shared.Weekly)
local Wishes = require(Shared.Wishes)

local Dreams = {
	Name = "Dreams",
	Dependencies = { "Friends", "Big", "Mount", "Bag", "Hold", "Wild" },
	OptionalDependencies = { "Story", "Home" },
	Profile = {
		Version = 1,
		Default = function()
			return { depth = 0, seen = {}, paid = { day = 0, floors = {} } }
		end,
	},
}

local LOOK = 0.25 -- seconds between two looks at the bodies
local NEAR = 34 -- studs to a door, a small thing, the end of a wish
local TURN = 1 -- seconds a body has to stand before the guard has made up his mind
local LATE = 15 -- after its time a floor costs a sleeper one call every so many seconds

local ctx, Friends, Big, Mount, Bag, Hold
local inside: { [any]: string } = {} -- [player] = dream id
local live: { [string]: any } = {} -- [dream id] = what only the server needs: { made, x, z, look, paid = { [user] = stars }, ... }
local nextId = 0
local asked: { [any]: any } = {} -- [player] = { week, till, friends, depth = { [user] = floor } }

local function open(): { [string]: any }
	return ctx:Global().open
end

local function dirty(row: any, ...: any)
	ctx:DirtyGlobal("open", row.id, ...)
end

function Dreams:Of(player: any): any
	local id = inside[player]
	return if id then open()[id] else nil
end

local function each(row: any, fn: (any) -> ())
	for _, user in table.clone(row.users) do
		local player = ctx:PlayerByUserId(user)
		if player then
			fn(player)
		end
	end
end

local function tell(row: any, act: any)
	each(row, function(player)
		ctx.Net:Fire(player, "Act", act)
	end)
end

-- ─── Bodies ─────────────────────────────────────────────────────────────────────────

local function toyKey(row: any, room: number): string
	return string.format("d_%d_%d_%d", row.slot, row.floor, room)
end

local function kitOf(player: any): any
	local team = {}
	for index, id in Friends:Team(player) do
		local one = Friends:Get(player, id)
		if one and index <= 3 then
			table.insert(team, { hold = Friends:Holds(player, id), stuff = one.stuff })
		end
	end
	if #team == 0 then
		team[1] = { hold = 1, stuff = "ink" }
	end
	return { lights = Big:Pool(player), team = team }
end

-- The floor is made for the one who has the fewest lights; what he can do, all can do.
local function weakest(row: any): any
	local best
	each(row, function(player)
		local kit = kitOf(player)
		if best == nil or kit.lights < best.lights then
			best = kit
		end
	end)
	return best or row.kit
end

-- The dream of the week is the same for everybody, whoever is in it.
local function kitFor(row: any): any
	return if row.week then Weekly.kit() else weakest(row)
end

-- Everybody in the dream and whoever they have put down, in studs of the slot.
local function bodies(row: any): { any }
	local list, at = {}, live[row.id]
	each(row, function(player)
		local where = Mount:Where(player)
		local lead = Mount:Lead(player)
		if where and lead then
			table.insert(list, {
				user = player.UserId,
				player = player,
				key = lead,
				rider = true,
				size = Big:Size(lead),
				stuff = Mount:Stuff(player),
				x = where.x - at.x,
				z = where.z - at.z,
			})
		end
		for _, one in if Friends.Out then Friends:Out(player) else {} do
			local mine = Friends:Get(player, one.id)
			table.insert(list, {
				user = player.UserId,
				player = player,
				key = one.key,
				rider = false,
				size = one.size,
				stuff = if mine then mine.stuff else "ink",
				x = one.x - at.x,
				z = one.z - at.z,
			})
		end
	end)
	return list
end

local function put(row: any, player: any, frame: any, ahead: number, why: string)
	local at = live[row.id]
	local x, z = Make.point(frame, 0, ahead)
	Mount:Put(player, at.x + x, Config.HIGH, at.z + z, why)
end

-- ─── Floors ─────────────────────────────────────────────────────────────────────────

local function last(row: any): number
	return Make.last(row.first, row.week)
end

-- The things of a floor become what they were, their lights go home, and then nobody has ever heard of them.
local function forget(row: any)
	for index in live[row.id].made.rooms do
		local key = toyKey(row, index)
		local look = Big:Look(key)
		if look then
			each(row, function(player)
				if Big:Size(key) ~= look.natural then
					Big:SetSize(player, key, look.natural)
				end
			end)
			Big:Forget(key)
		end
	end
end

local function lay(row: any, floor: number, door: number | false)
	local at = live[row.id]
	row.floor, row.door, row.allows, row.kit = floor, door, Make.allows(floor), kitFor(row)
	if row.week then
		row.allows = math.min(row.allows, Config.WEEK.lights)
	end
	local made = Make.floor(row, floor, door or nil)
	at.made, at.since, at.acts, at.turn, at.late = made, {}, 0, 0, 0
	at.stage, at.last, at.walked = 1, {}, {}
	at.past, at.recalled = Past.of(row, made), false
	row.done, row.gate, row.guard, row.grown = {}, {}, 1, {}
	for index in made.rooms do
		row.done[index], row.gate[index], row.grown[index] = false, false, 0
	end
	row.began = ctx:Exact()
	row.ends = row.began + (if row.week then Weekly.seconds(floor) else Config.FLOOR)
	dirty(row)
	each(row, function(player)
		put(row, player, made.start, 0, "dream")
		ctx.Bus:Publish("Floor", player, { dream = row.id, floor = floor })
		if floor - row.first + 1 >= 5 then
			Friends:Remember(player, "deep")
		end
	end)
end

-- Whose dream it is: the sleepers are hers.
local function host(row: any): any
	local user = row.sleepers[1].user
	return if table.find(row.users, user) then ctx:PlayerByUserId(user) else nil
end

-- Has the wish of this sleeper still something for her today? A monster and a present, once a real day, whichever dream it is and
-- however often she comes in.
local function treat(player: any, row: any, floors: number): boolean
	if not row.wished or floors == 0 then
		return false
	end
	local save, today, one = ctx:Section(player), Calendar.day(ctx:Now()), row.sleepers[1]
	local key = if row.week then one.id else one.user .. "_" .. one.id
	if not save.woken or save.woken.day ~= today then
		save.woken = { day = today, by = {} }
	end
	if save.woken.by[key] then
		return false
	end
	save.woken.by[key] = true
	ctx:Dirty(player, "woken")
	return true
end

local close: (any) -> ()

local sew: (any, any) -> ()

-- She opens her eyes. Everything found stays hers.
local function wake(player: any, gone: boolean?)
	local row = Dreams:Of(player)
	if not row then
		return
	end
	local at = live[row.id]
	inside[player] = nil
	local index = table.find(row.users, player.UserId)
	if index then
		table.remove(row.users, index)
		dirty(row, "users")
	end
	local save = ctx:Section(player)
	local floors = at.floors[player.UserId] or 0
	local deep = if floors > 0 then row.floor - (if at.over then 0 else 1) else 0
	if row.week then
		deep = math.min(deep, floors) -- it begins at 1 for everybody: whoever came later has walked fewer
	end
	local depth = save.depth or 0
	if row.week then
		depth = if save.week and save.week.id == row.week then save.week.depth else 0
	end
	-- A friend's dream may be older than her own week (it went on over Saturday): it never writes over the new one.
	local past = row.week and save.week and save.week.id > row.week
	local record = deep > depth and not past
	if record then
		depth = deep
		if row.week then
			save.week = { id = row.week, depth = deep }
			ctx:Dirty(player, "week")
			local board, user = Weekly.board(row.week), player.UserId
			ctx.Services.Spawn(function()
				ctx.Services.Leaderboards.Submit(board, user, deep)
			end)
		else
			save.depth = deep
			ctx:Dirty(player, "depth")
		end
	end
	local gift: string | false = false
	local treated = treat(player, row, floors)
	if treated then
		gift = Wishes.ById[row.wish].gift
		if Bag:Add(player, "dream", gift, 1, "dream") < 1 then
			gift = false
		end
	end
	if floors > 0 then
		sew(player, at.home[player.UserId])
	end
	ctx.Bus:Publish("Woke", player, { dream = row.id, floors = floors, wish = row.wished })
	Mount:Give(player, "dream")
	if gone and treated then
		Friends:Join(player, at.guest) -- she is off before it could lie at her feet: it goes along with her
	end
	if not gone then
		local back = at.home[player.UserId]
		if back then
			Mount:Put(player, back.x, back.y, back.z, "dream")
		end
		ctx.Net:Fire(player, "Morning", {
			floors = floors,
			wish = row.wished,
			stars = at.paid[player.UserId] or 0,
			gift = gift,
			depth = depth,
			week = row.week ~= false,
			record = record,
		})
		-- Who was woken kindly lies at her feet (content/Ways, dreamer).
		if treated then
			Hold:Offer(player, at.guest)
		end
	end
	if #row.users == 0 then
		close(row)
	elseif index then
		-- Those who are left get a floor they can do: what is too much for them falls over by itself.
		local kit = kitFor(row)
		kit.lights = math.min(kit.lights, row.allows)
		kit.calls = {}
		for _, sleeper in row.sleepers do
			local trick = Dreams.Trick(sleeper.line)
			kit.calls[trick] = (kit.calls[trick] or 0) + sleeper.calls
		end
		for number, room in at.made.rooms do
			if not row.done[number] and #Solver.ways(room, at.made.troubles, kit) == 0 then
				row.done[number], row.gate[number] = true, true
				dirty(row, "done")
				dirty(row, "gate")
			end
		end
	end
end

function close(row: any)
	forget(row)
	open()[row.id], live[row.id] = nil, nil
	ctx:DirtyGlobal("open", row.id)
end

-- through = everybody has gone through the last door. When the time is up, the floor they stand on is not walked.
local function wakeAll(row: any, through: boolean?)
	live[row.id].over = through
	each(row, function(player)
		wake(player)
	end)
end

local function enter(row: any, player: any): boolean
	if not Mount:Take(player, "dream") then
		return false
	end
	local where = Mount:Where(player)
	local at = live[row.id]
	at.home[player.UserId] = where and { x = where.x, y = where.y, z = where.z } or false
	inside[player] = row.id
	table.insert(row.users, player.UserId)
	Friends:Remember(player, "dream")
	local save = ctx:Section(player)
	if not save.seen[row.place] then
		save.seen[row.place] = true
		ctx:Dirty(player, "seen", row.place)
	end
	ctx.Bus:Publish(
		"Began",
		player,
		{ dream = row.id, place = row.place, trouble = row.trouble, wish = row.wish }
	)
	return true
end

-- ─── Watching ───────────────────────────────────────────────────────────────────────

-- One body smaller, for the trouble: never below a kitten, and only bodies that belong to somebody here.
local function pop(row: any, body: any, by: number, what: string)
	local size = math.clamp(body.size + by, 0, 3)
	if size ~= body.size and Big:SetSize(body.player, body.key, size) then
		body.size = size
		tell(row, { what = what, user = body.user, size = size })
	end
end

local function sheltered(at: any, body: any): boolean
	for _, room in at.made.rooms do
		if room.shelter then
			local right, ahead = Make.inside(room, body.x, body.z)
			if math.abs(right) <= Config.ROOM.wide / 2 and ahead >= 0 and ahead <= Config.ROOM.long then
				return true
			end
		end
	end
	return false
end

-- What a trouble does to sizes. The others move only me, and my own device does that (client/Trouble).
local ACTS: { [string]: (any, any, { any }) -> () } = {
	bolt = function(row, at, list)
		local tallest
		for _, body in list do
			if
				body.size >= 2
				and (tallest == nil or body.size > tallest.size)
				and not sheltered(at, body)
			then
				tallest = body
			end
		end
		if tallest then
			pop(row, tallest, -1, "struck")
		end
	end,
	-- The ceiling comes down to be counted: whoever is as big as a house is not, for a moment.
	slam = function(row, at, list)
		for _, body in list do
			if body.size >= 2 and not sheltered(at, body) then
				pop(row, body, -1, "pressed")
			end
		end
	end,
	-- Whoever has not moved since the last look of the garden has grown. The things grow as well, up to what is needed.
	bloom = function(row, at, list)
		for _, body in list do
			local was = at.last[body.key]
			if
				was
				and math.abs(was.x - body.x) + math.abs(was.z - body.z) < 1
				and body.size < 2
				and not sheltered(at, body)
			then
				pop(row, body, 1, "bloomed")
			end
			at.last[body.key] = { x = body.x, z = body.z }
		end
		for index, room in at.made.rooms do
			if row.done[index] then
				continue
			end
			if room.toy and not room.shelter and room.toy.natural < math.min(room.toy.needs, 2) then
				at.sun = (at.sun or 0) + 1
				local key = toyKey(row, index)
				if at.sun % 2 == 0 and Big:Size(key) == room.toy.natural then
					room.toy.natural += 1
					row.grown[index] = room.toy.natural
					dirty(row, "grown")
				end
			end
			break
		end
	end,
}

-- The last pop once more, five seconds later.
local function echo(player: any, key: string, by: number)
	local row = Dreams:Of(player)
	if not row or by == 0 or not table.find(live[row.id].made.troubles, "echo") then
		return
	end
	local at = live[row.id]
	if at.echoing then
		return
	end
	ctx:After(Troubles.ById.echo.every, function()
		if live[row.id] ~= at or Dreams:Of(player) ~= row then
			return
		end
		for _, body in bodies(row) do
			if body.key == key and not sheltered(at, body) then
				at.echoing = true
				pop(row, body, if by > 0 then 1 else -1, "echoed")
				at.echoing = false
			end
		end
	end)
end

-- Is this what the wish wanted at the end?
local function granted(row: any, at: any, near: { any }): boolean
	local ends = Wishes.ById[row.wish].last
	local lights = math.min(row.kit.lights, row.allows)
	local most = 0
	for size = 1, 3 do
		if Solver.fits({ by = size }, {}, { lights = lights, team = row.kit.team, calls = {} }) then
			most = size
		end
	end
	for _, body in near do
		if not body.rider then
			continue
		elseif ends == "home" then
			return true
		elseif ends == "tickle" then
			return body.size == 0
		elseif ends == "tall" then
			if body.size >= most then
				return true
			end
		elseif ends == "pair" then
			-- As big as the thing itself, which takes a body one can have.
			if body.size == math.min(row.found % 2, most) then
				return true
			end
		elseif ends == "chord" then
			-- Three notes: small, bigger, small; at.stage counts.
			local want = if at.stage % 2 == 1 then 0 else math.min(1, most)
			if body.size == want then
				at.stage += 1
				tell(row, { what = "note", size = want })
			end
			return at.stage > 3
		end
	end
	return false
end

local function pay(row: any, at: any)
	local spent = ctx:Exact() - row.began
	local stars = math.floor(Config.STARS * math.min(1, spent / (Config.FLOOR * 0.6)) + 0.5)
	each(row, function(player)
		if not at.walked[player.UserId] then
			return -- she stood where she was put
		end
		local save, today, got = ctx:Section(player), Calendar.day(ctx:Now()), 0
		if save.paid.day ~= today then
			save.paid = { day = today, floors = {} }
		end
		if not save.paid.floors["f" .. row.floor] then
			save.paid.floors["f" .. row.floor] = true
			got = Bag:Add(player, "star", "all", stars, "dream")
		end
		ctx:Dirty(player, "paid")
		at.paid[player.UserId] = (at.paid[player.UserId] or 0) + got
		at.floors[player.UserId] = (at.floors[player.UserId] or 0) + 1
	end)
end

-- In the dream of the week what lies in the side room is a blanket: whoever is nearest to waking sleeps for one call more.
local function deeper(row: any)
	local least
	for _, sleeper in row.sleepers do
		if sleeper.calls < Config.CALLS[sleeper.size + 1] and (not least or sleeper.calls < least.calls) then
			least = sleeper
		end
	end
	if least then
		least.calls += 1
		dirty(row, "sleepers")
	end
end

local function look(row: any)
	local at, now = live[row.id], ctx:Exact()
	local made, list = at.made, bodies(row)
	local power = row.power and row.power.id or nil
	-- Who has walked on this floor: as far as the middle of any room.
	for _, body in list do
		if body.rider and not at.walked[body.user] then
			for _, room in made.rooms do
				local right, ahead = Make.inside(room, body.x, body.z)
				if
					math.abs(right) <= Config.ROOM.wide
					and ahead >= Config.ROOM.long / 2
					and ahead <= Config.ROOM.long + 60
				then
					at.walked[body.user] = true
					break
				end
			end
		end
	end
	-- The ceiling leans on the plate for half of each turn.
	local pressed = table.find(made.troubles, "slam") ~= nil
		and (now - row.began) % Troubles.ById.slam.every > 3
	if row.power and row.power.till <= now then
		row.power, power = false, nil
		dirty(row, "power")
		local asleep = false
		for _, sleeper in row.sleepers do
			asleep = asleep or sleeper.calls > 0
		end
		if not asleep then
			wakeAll(row)
			return
		end
	end
	for index, room in made.rooms do
		if index > 1 and not row.done[index - 1] then
			break -- one after the other
		end
		if row.done[index] then
			continue
		end
		local here = {}
		for _, body in list do
			local right, ahead = Make.inside(room, body.x, body.z)
			local one = table.clone(body)
			one.right, one.ahead = right, ahead
			if
				math.abs(right) <= Config.ROOM.wide
				and ahead > -Config.ROOM.hem
				and ahead < Config.ROOM.long + 60
			then
				table.insert(here, one)
			end
		end
		if room.weight then
			local copies
			if table.find(made.troubles, "copy") then
				copies = at.copies -- where they were three seconds ago
			end
			local now2 = Judge.open(
				room,
				here,
				Big:Size(toyKey(row, index)),
				if pressed and not room.shelter then "slam" else power,
				copies
			)
			if row.gate[index] ~= now2 then
				row.gate[index] = now2
				dirty(row, "gate")
			end
		elseif room.id == "guard" and not row.gate[index] then
			local best
			for _, body in here do
				if
					body.rider
					and math.abs(body.ahead - Judge.AT.guard.ahead) < Judge.AT.guard.reach
					and (not best or Judge.guard(room, row.guard, best.size) ~= "won")
				then
					best = body -- somebody who would win stands for all
				end
			end
			if not best or at.guardSize ~= best.size then
				at.guardSize, at.guardSince = best and best.size, now
			elseif now - at.guardSince >= TURN then
				at.guardSince = now
				local word = Judge.guard(room, row.guard, best.size)
				if word == "won" then
					row.guard += 1
					if row.guard > #room.bodies then
						row.gate[index] = true
						dirty(row, "gate")
					end
					dirty(row, "guard")
					tell(row, { what = "won", room = index, user = best.user })
				elseif word == "lost" then
					tell(row, { what = "lost", room = index, user = best.user })
					put(row, best.player, room, 6, "dream")
				end
			end
		elseif room.id == "hush" then
			for _, body in here do
				if body.rider and Judge.wakes(room, body, power) then
					tell(row, { what = "woken", room = index, user = body.user })
					put(row, body.player, room, 6, "dream")
				end
			end
		end
		for _, body in here do
			if
				body.rider
				and Judge.past(room, body)
				and (row.gate[index] or room.id ~= "guard" and not room.weight or Judge.over(room, body))
			then
				row.done[index], row.gate[index] = true, true
				if room.id == "guard" then
					row.guard = 1 -- the next one starts from his first body
					dirty(row, "guard")
				end
				dirty(row, "done")
				dirty(row, "gate")
				break
			end
		end
	end
	-- Somebody stops where a sleeper dreams of a day that really was.
	if at.past and not at.recalled then
		local past = at.past
		local x, z = Make.point(made.rooms[past.room], past.side * Past.SIDE, Past.AHEAD)
		for _, body in list do
			if body.rider and (body.x - x) ^ 2 + (body.z - z) ^ 2 <= 20 * 20 then
				at.recalled = true
				Friends:Trust(body.player, row.sleepers[past.sleeper].line, 1)
				tell(row, { what = "remembered", user = body.user })
				break
			end
		end
	end
	-- The small thing of the wish, and on the last floor its end.
	if not at.hid then
		local hide = made.hide
		local x, z = Make.point(made.rooms[hide.room], hide.side * 62, 20)
		for _, body in list do
			if
				body.rider
				and body.size == hide.size
				and (body.x - x) ^ 2 + (body.z - z) ^ 2 <= NEAR * NEAR / 2
			then
				at.hid = true
				row.found += 1
				dirty(row, "found")
				if row.week then
					deeper(row)
				end
				tell(row, { what = "found", user = body.user })
				break
			end
		end
	end
	if row.floor == last(row) and not row.wished and row.found > 0 and row.done[#row.done] then
		local x, z = Make.point(made.doors, 0, 40)
		local near = {}
		for _, body in list do
			if (body.x - x) ^ 2 + (body.z - z) ^ 2 <= NEAR * NEAR then
				table.insert(near, body)
			end
		end
		if granted(row, at, near) then
			row.wished = true
			dirty(row, "wished")
			tell(row, { what = "wish" })
		end
	end
	-- The trouble.
	for _, id in made.troubles do
		local act = ACTS[id]
		local turn = act and math.floor((now - row.began) / Troubles.ById[id].every) or 0
		if act and turn > (at.since[id] or 0) then
			at.since[id] = turn
			act(row, at, list)
		end
	end
	if now - at.copied >= Troubles.ById.copy.every then
		at.copied, at.copies = now, {}
		for _, body in list do
			if body.rider then
				local room = made.rooms[1]
				for index, one in made.rooms do
					if not row.done[index] then
						room = one
						break
					end
				end
				local right, ahead = Make.inside(room, body.x, body.z)
				table.insert(at.copies, { size = body.size, right = right, ahead = ahead })
			end
		end
	end
	-- She has slept long enough on this floor: her eyelids open little by little.
	local late = math.floor((now - row.ends) / LATE)
	if late > at.late then
		at.late = late
		local sleepy
		for _, sleeper in row.sleepers do
			if sleeper.calls > 0 and (sleepy == nil or sleeper.calls > sleepy.calls) then
				sleepy = sleeper
			end
		end
		if sleepy then
			sleepy.calls -= 1
			dirty(row, "sleepers")
		else
			wakeAll(row)
		end
	end
end

-- ─── Actions ────────────────────────────────────────────────────────────────────────

local function mine(player: any, id: string): any
	local row = Dreams:Of(player)
	if not row or row.id ~= id then
		ctx:Fail("You are not in this dream.")
	end
	return row
end

-- Do her own friends dream already? content/Opening knows: by the day of the release and by her own.
local function mayDream(player: any): boolean
	local now = ctx:Now()
	return Opening.open("dreams", now, { day = Calendar.day(now) - ctx:Session(player).came })
end

function Dreams:Fresh(player: any): { string }
	local list, seen = {}, table.clone(ctx:Section(player).seen)
	for _, id in if mayDream(player) then Friends:List(player) else {} do
		local one = Friends:Get(player, id)
		local place = one and Places.of(one.line).id
		if place and not seen[place] then
			seen[place] = true
			table.insert(list, place)
		end
	end
	table.sort(list)
	return list
end

function Dreams:Wish(player: any, id: string, wish: string): boolean
	if not Wishes.ById[wish] or not Friends:Get(player, id) or not mayDream(player) then
		return false
	end
	ctx:Section(player).lullaby = { id = id, wish = wish }
	ctx:Dirty(player, "lullaby")
	return true
end

-- The first dream of a real day that came to a door sews a quarter of a heart, at the patch of the land where she had lain down.
sew = function(player: any, back: any)
	local Story, save, today = ctx:GetSystem("Story"), ctx:Section(player), Calendar.day(ctx:Now())
	local land = back and Lands.at(back.x, back.z)
	if not Story or not land or not Lands.open(land) or save.sewed == today then
		return
	end
	for n = 1, Config.SEWS do
		if not Story:Sewn(player, land, "dream" .. n) then
			save.sewed = today
			ctx:Dirty(player, "sewed")
			Story:Sew(player, land, "dream" .. n)
			return
		end
	end
end

-- On her own ranch, and with a team that can ride it.
local function weekly(player: any): number?
	local Home, where = ctx:GetSystem("Home"), Mount:Where(player)
	local site = Home and Home:Site(player)
	if
		not site
		or not where
		or (site.x - where.x) ^ 2 + (site.z - where.z) ^ 2 > Config.WEEK.near ^ 2
		or not Weekly.fits(kitOf(player))
	then
		return nil
	end
	return Calendar.week(ctx:Now())
end

-- The deepest of her friends this week: whoever is here, and whoever stands among the first of all.
local function lamps(player: any): any
	local week, now = Calendar.week(ctx:Now()), ctx:Now()
	local known = asked[player]
	if not known or known.week ~= week or known.till < now then
		known = { week = week, till = now + Config.WEEK.keep, depth = {} }
		asked[player] = known
		local friends = {}
		for _, user in ctx.Services.Players.FriendsOf(player.UserId, Config.WEEK.friends) do
			friends[user] = true
		end
		known.friends = friends
		for _, row in ctx.Services.Leaderboards.Top(Weekly.board(week), Config.WEEK.top) or {} do
			if friends[row.userId] then
				known.depth[row.userId] = row.value
			end
		end
	end
	local list = {}
	for _, other in ctx:Players() do
		local save = known.friends and known.friends[other.UserId] and ctx:Section(other)
		if save and save.week and save.week.id == week then
			known.depth[other.UserId] = save.week.depth
		end
	end
	for user, depth in known.depth do
		table.insert(list, { user = user, depth = depth })
	end
	table.sort(list, function(a, b)
		return if a.depth == b.depth then a.user < b.user else a.depth > b.depth
	end)
	return { lamps = table.move(list, 1, math.min(#list, Config.WEEK.lamps), 1, {}) }
end

local function begin(player: any, args: any): any
	if inside[player] then
		ctx:Fail("You are dreaming already.")
	elseif not mayDream(player) then
		ctx:Fail("Your friends do not dream yet. Jump into the dream of somebody else!")
	end
	local sleepers, seen = {}, {}
	for _, id in args.ids do
		local one = Friends:Get(player, id)
		if not one or seen[id] then
			ctx:Fail("Choose your friends.")
		end
		seen[id] = true
		local size = Big:Size(Friends:Key(player, id))
		table.insert(sleepers, {
			id = id,
			user = player.UserId,
			line = one.line,
			stuff = one.stuff,
			coat = one.coat or false,
			size = size,
			calls = Config.CALLS[size + 1],
			past = Past.bring(one.memories, ctx.Rng),
		})
	end
	local used = {}
	for _, row in open() do
		used[row.slot] = true
	end
	local slot
	for index = 1, Config.SLOTS do
		if not used[index] then
			slot = index
			break
		end
	end
	if not slot then
		ctx:Fail("Everybody is dreaming just now. Try again in a minute.")
	end
	local week, dream = args.week and weekly(player) or false, nil
	if week then
		dream = Weekly.of(week)
		sleepers = {}
		for index, one in dream.sleepers do
			sleepers[index] = {
				id = "w" .. index,
				user = player.UserId,
				line = one.line,
				stuff = one.stuff,
				coat = false,
				size = one.size,
				calls = Config.CALLS[one.size + 1],
				past = {},
			}
		end
	end
	local sung = ctx:Section(player).lullaby
	sung = if sung and not week and seen[sung.id] and Wishes.ById[sung.wish] then sung else nil
	-- One or two sleepers dream the rest as well.
	local first, second, third = sleepers[1], sleepers[2] or sleepers[1], sleepers[3] or sleepers[1]
	local x, z = Config.slot(slot)
	nextId += 1
	local bed = Mount:Where(player)
	local id = "d" .. nextId
	local row = {
		id = id,
		slot = slot,
		seed = ctx.Rng:Int(1, 2 ^ 31 - 1),
		place = Places.of(first.line).id,
		trouble = Troubles.ById[Dreams.Trick(second.line)].id,
		wish = if sung then sung.wish else Wishes.of(third.line).id,
		week = week,
		first = if week
			then 1
			else math.max(1, (ctx:Section(player).depth or 0) - (Config.FLOORS - Config.BEHIND)),
		users = {},
		sleepers = sleepers,
		power = false,
		found = 0,
		wished = false,
		bed = bed and { x = bed.x, y = bed.y, z = bed.z } or false,
		asked = {},
		kit = if week then Weekly.kit() else kitOf(player),
	}
	if dream then
		row.seed = dream.seed
	end
	live[id] = {
		x = x,
		z = z,
		home = {},
		paid = {},
		floors = {},
		copied = 0,
		guest = { line = first.line, stuff = first.stuff, size = 0, way = "dreamer", hearts = 1 },
	}
	local Home = ctx:GetSystem("Home")
	for _, other in if Home then ctx:Players() else {} do
		if other ~= player and Home:May(other, player) then
			row.asked["u" .. other.UserId] = true
		end
	end
	open()[id] = row
	if not enter(row, player) then
		open()[id], live[id] = nil, nil
		ctx:Fail("Not just now.")
	end
	if sung then
		ctx:Section(player).lullaby = nil
		ctx:Dirty(player, "lullaby")
	end
	lay(row, row.first, false)
	return { dream = id }
end

-- Her dream is as private as her home: friends, and whoever she has invited there. When she has woken, a friend of whoever is left.
local function welcome(player: any, row: any): boolean
	local Home, her = ctx:GetSystem("Home"), host(row)
	if Home and her then
		if not Home:Open(player, her) then
			return false -- her gate is shut, or one of the two hides from the other
		elseif Home:May(player, her) then
			return true
		end
	end
	for _, user in if her then { her.UserId } else table.clone(row.users) do
		if ctx.Services.Players.IsFriendsWith(player, user) then
			return true
		end
	end
	return false
end

local function reach(player: any, args: any): any
	local row = mine(player, args.dream)
	local at = live[row.id]
	if args.floor ~= row.floor + 1 or ctx:Exact() - row.began < Config.SHORTEST then
		ctx:Fail("Not just now.")
	end
	for _, done in row.done do
		if not done then
			ctx:Fail("There is still something in the way.")
		end
	end
	local where, lead = Mount:Where(player), Mount:Lead(player)
	local x, z = Make.point(at.made.doors, (args.door - 1.5) * 38, 70)
	if
		not where
		or not lead
		or Big:Size(lead) ~= args.door
		or (where.x - at.x - x) ^ 2 + (where.z - at.z - z) ^ 2 > NEAR * NEAR * 4
	then
		ctx:Fail("This door is for another size.")
	end
	if row.floor >= last(row) and player.UserId ~= row.sleepers[1].user and host(row) then
		ctx:Fail("The last door is for whoever dreams this.")
	end
	at.walked[player.UserId] = true
	pay(row, at)
	if row.floor >= last(row) then
		wakeAll(row, true)
		return { floor = row.floor, woke = true }
	end
	forget(row)
	at.hid = false
	lay(row, args.floor, args.door)
	return { floor = args.floor, woke = false }
end

-- The room they are at: the first one that is not done.
local function room(row: any): number
	local rooms = live[row.id].made.rooms
	for index in rooms do
		if not row.done[index] then
			return index
		end
	end
	return #rooms
end

-- What a borrowed power does at once. What it does to a body that moves is in Moves, what it does to gates and steps in Judge.
local function lend(row: any, player: any, power: string, index: number)
	local at = live[row.id]
	local here = at.made.rooms[index]
	if power == "bolt" and here.id == "guard" and not row.gate[index] then
		row.guard += 1 -- the lightning takes a body off him
		if row.guard > #here.bodies then
			row.gate[index] = true
			dirty(row, "gate")
		end
		dirty(row, "guard")
		tell(row, { what = "won", room = index, user = player.UserId })
	elseif power == "bloom" then
		if here.toy and here.toy.natural < here.toy.needs and not row.done[index] then
			here.toy.natural = here.toy.needs
			row.grown[index] = here.toy.natural
			dirty(row, "grown")
			return
		end
		for _, body in bodies(row) do
			if body.player == player and body.rider and body.size < 2 then
				pop(row, body, 1, "bloomed")
			end
		end
	end
end

local function call(player: any, args: any): any
	local row = mine(player, args.dream)
	if row.power then
		ctx:Fail("Not just now.")
	end
	for _, sleeper in row.sleepers do
		if sleeper.id == args.id and sleeper.calls > 0 then
			-- Their sleep is their owner's; only when she has woken may the others spend the rest of it.
			if sleeper.user ~= player.UserId and table.find(row.users, sleeper.user) then
				ctx:Fail("Only its friend can call it.")
			end
			local index = room(row)
			if not Judge.helps(Dreams.Trick(sleeper.line), live[row.id].made.rooms[index]) then
				ctx:Fail("No use here.")
			end
			lend(row, player, Dreams.Trick(sleeper.line), index)
			sleeper.calls -= 1
			row.power =
				{ id = Dreams.Trick(sleeper.line), till = ctx:Exact() + Config.CALL, size = sleeper.size }
			dirty(row, "sleepers")
			dirty(row, "power")
			return { calls = sleeper.calls }
		end
	end
	return ctx:Fail("It is awake already.")
end

local Lines = require(ReplicatedStorage.Content.Lines)
function Dreams.Trick(line: string): string
	return Lines.ById[line].trick
end

function Dreams.Init(context)
	ctx = context
	Friends, Big, Mount = ctx:GetSystem("Friends"), ctx:GetSystem("Big"), ctx:GetSystem("Mount")
	Bag, Hold = ctx:GetSystem("Bag"), ctx:GetSystem("Hold")
	ctx:Global().open = {}
	Big:RegisterLimit("Dreams", function(player)
		local row = Dreams:Of(player)
		return if row then row.allows else nil
	end)
	-- The things of a dream: d_<slot>_<floor>_<room>. Whoever is in the dream may change them.
	Big:RegisterKind("d", {
		Look = function(key: string, player: any?): any
			local slot, floor, number = string.match(key, "^d_(%d+)_(%d+)_(%d+)$")
			for id, row in open() do
				if row.slot == tonumber(slot) and row.floor == tonumber(floor) then
					local at = live[id]
					local room = at.made and at.made.rooms[tonumber(number)]
					if room and room.toy then
						local x, z = Make.point(room, 0, 40)
						return {
							natural = room.toy.natural,
							cap = math.max(room.toy.natural, 3),
							owner = false,
							may = player == nil or inside[player] == id,
							x = at.x + x,
							z = at.z + z,
						}
					end
				end
			end
			return nil
		end,
	})
	ctx.Bus:Subscribe("Big.Sized", function(player, sized)
		if player and Rules.SIZES[sized.size + 1] then
			echo(player, sized.key, sized.size - sized.was)
		end
	end)
	ctx.Net:Handle("Begin", begin)
	ctx.Net:Handle("Enter", function(player, args)
		local row = open()[args.dream]
		if inside[player] or not row or #row.users >= Config.USERS then
			ctx:Fail("You cannot get in there.")
		end
		if row.bed and not Mount:Near(player, row.bed.x, row.bed.z, Config.ENTER) then
			ctx:Fail("Too far away.")
		end
		if not welcome(player, row) then
			ctx:Fail("Only friends come into this dream.")
		end
		-- Asking took a moment, and she may have left the game in it.
		if
			not ctx:IsReady(player)
			or open()[args.dream] ~= row
			or #row.users >= Config.USERS
			or inside[player]
			or not enter(row, player)
		then
			ctx:Fail("Not just now.")
		end
		dirty(row, "users")
		put(row, player, live[row.id].made.start, 0, "dream")
		return { dream = row.id }
	end)
	ctx.Net:Handle("Lamps", lamps)
	ctx.Net:Handle("Reach", reach)
	ctx.Net:Handle("Call", call)
	ctx.Net:Handle("Wake", function(player)
		wake(player)
	end)
	ctx:Every(LOOK, function()
		for _, row in table.clone(open()) do
			if live[row.id] then
				look(row)
			end
		end
	end)
end

function Dreams.PlayerAdded(player)
	ctx:Session(player).came = Calendar.day(ctx:Meta(player).created)
end

function Dreams.PlayerRemoving(player)
	wake(player, true)
	asked[player] = nil
end

return Dreams
