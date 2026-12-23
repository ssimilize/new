--[[
	Ranch, server: plots, the pile, Big Mama's day, morning wind, wishes, and what others see of a ranch.

	Save      pile, grazed, at (the pile up to that second); mama (day of her last jump), jumps (own ones, till she woke again); wind = { day, used };
	          wishes = { { line, kind, place? } }; granted = { day, paid }
	Session   plot, mama, windLeft, rate (stars a second)
	Global    plots.p<n> = { user, name, best, pages, pile, pets, <more views> }
	Actions   Collect, Mama, Pat         Event   WishGranted
	Topics    Collected, WishGranted, MamaJumped

	The pile grows in a straight line, so it is only counted when its rate changes, and then with the old rate.
]]

local replicated = game:GetService("ReplicatedStorage")
local TableUtil = require(replicated.Packages.TableUtil)
local Sky = require(replicated.Content.Sky)
local Laws = require(replicated.Content.Laws)
local shared = replicated.Systems.Ranch
local Config = require(shared.Config)
local Rules = require(shared.Rules)
local EggConfig = require(replicated.Systems.Eggs.Config)

local Ranch = {
	Name = "Ranch",
	Dependencies = { "Pets", "Worlds", "Eggs", "Flight", "Seesaw" },
	Profile = {
		Version = 1,
		Default = function()
			return {
				pile = 0,
				grazed = 0,
				at = 0,
				mama = 0,
				jumps = 0,
				wind = { day = 0, used = 0 },
				wishes = {},
				granted = { day = 0, paid = 0 },
			}
		end,
	},
}

local ctx, Pets, Worlds, Eggs, Flight, Seesaw
local plots: { [number]: any } = {}
local pats: { [any]: { [string]: { count: number, since: number } } } = {}
local views: { { name: string, fn: (any) -> any } } = {}

-- ─── Plots ───────────────────────────────────────────────────────────────────────────

function Ranch:PlotOf(player): number?
	local session = ctx:Session(player)
	return if session and session.plot then session.plot else nil
end

function Ranch:PlayerOn(plot: number): any?
	return plots[plot]
end

-- ─── The pile ────────────────────────────────────────────────────────────────────────

local function weights(player): { [string]: number }
	local kg = {}
	for _, line in Pets:Lines(player) do
		kg[line] = Pets:Kg(player, line)
	end
	return kg
end

local function rateNow(player): number
	local team = Pets:Team(player).jump
	local value = Worlds:StarValue(player, Worlds:Highest(player))
	local points = Rules.points(team, weights(player))
	return if points > 0
		then Rules.rate(points, value, Pets:Shine(player, team) + Eggs:CoatShare(player))
		else 0
end

-- Counts the pile up to now, at the rate that was right until now.
local function settle(player)
	local save, session = ctx:Section(player), ctx:Session(player)
	local now = ctx:Now()
	save.pile, save.grazed = Rules.graze(save.pile, save.grazed, now - save.at, session.rate)
	save.at = now
end

local function tellPile(player)
	ctx:Dirty(player, "pile")
	ctx:Dirty(player, "grazed")
	ctx:Dirty(player, "at")
end

-- Something changed that the rate may hang on.
local function reckon(player)
	local session = ctx:Session(player)
	local rate = rateNow(player)
	if session and rate ~= session.rate then
		settle(player)
		session.rate = rate
		tellPile(player)
		ctx:DirtySession(player, "rate")
	end
end

function Ranch:Pile(player): number
	local save, session = ctx:Section(player), ctx:Session(player)
	if not save or not session then
		return 0
	end
	return math.floor((Rules.graze(save.pile, save.grazed, ctx:Now() - save.at, session.rate)))
end

local function collect(player)
	local save = ctx:Section(player)
	settle(player)
	local stars = math.floor(save.pile)
	save.pile -= stars
	tellPile(player)
	if stars > 0 then
		Pets:AddStars(player, stars, "pile")
		ctx.Bus:Publish("Collected", player, { stars = stars })
	end
	return { stars = stars, jar = Pets:Stars(player) }
end

-- ─── The day: Big Mama and the wind ──────────────────────────────────────────────────

function Ranch:MamaAwake(player): boolean
	local save = ctx:Section(player)
	return save ~= nil and save.mama < ctx:Day()
end

function Ranch:WindLeft(player): number
	local save = ctx:Section(player)
	if not save then
		return 0
	end
	return if save.wind.day == ctx:Day() then math.max(0, Config.WIND - save.wind.used) else Config.WIND
end

local function tellDay(player)
	local session = ctx:Session(player)
	for key, value in { mama = Ranch:MamaAwake(player), windLeft = Ranch:WindLeft(player) } do
		if session[key] ~= value then
			session[key] = value
			ctx:DirtySession(player, key)
		end
	end
end

function Ranch:SpendMama(player)
	local save = ctx:Section(player)
	save.mama = ctx:Day()
	ctx:Dirty(player, "mama")
	tellDay(player)
	ctx.Bus:Publish("MamaJumped", player, { day = save.mama })
end

local function mama(player, args)
	if not Ranch:MamaAwake(player) then
		ctx:Fail("Big Mama is asleep. She jumps once a day.")
	end
	local team = Pets:Team(player)
	local shine = table.clone(team.jump)
	table.move(team.fly, 1, #team.fly, #shine + 1, shine)
	local best = Worlds:Best(player)
	local size = math.min(#EggConfig.ODDS, Eggs:Size(Laws.place(best)) + Config.MAMA.eggs)
	local launch, why = Seesaw:Launch(player, {
		by = "mama",
		id = args.id,
		ruler = Rules.mamaHeight(best),
		jumpers = { { body = Config.MAMA.body, fall = Config.MAMA.fall, kg = 0 } },
		crew = team.fly,
		flight = { opens = false, shine = shine, egg = { size = size } },
	})
	return launch or ctx:Fail(why)
end

-- ─── Wishes ──────────────────────────────────────────────────────────────────────────

local function paidToday(save): number
	return if save.granted.day == ctx:Day() then save.granted.paid else 0
end

local function grant(player, wish: Rules.Wish)
	local save = ctx:Section(player)
	table.remove(save.wishes, table.find(save.wishes, wish))
	save.granted = { day = ctx:Day(), paid = paidToday(save) + 1 }
	ctx:Dirty(player, "wishes")
	ctx:Dirty(player, "granted")
	local stars = Pets:AddStars(player, Flight:Last(player), "wish")
	local hearts = Pets:AddHearts(player, wish.line, Config.WISH_HEARTS)
	ctx.Net:Fire(
		player,
		"WishGranted",
		{ line = wish.line, kind = wish.kind, stars = stars, hearts = hearts }
	)
	ctx.Bus:Publish("WishGranted", player, { line = wish.line, kind = wish.kind, stars = stars })
end

-- One new wish with every landing, as long as there is room for it today.
local function newWish(player)
	local save = ctx:Section(player)
	if
		Eggs:Hatched(player) < Config.WISHES_FROM
		or #save.wishes >= Config.WISHES_OPEN
		or #save.wishes + paidToday(save) >= Config.WISHES_PAID
	then
		return
	end
	local wish = Rules.wish(ctx.Rng, save.wishes, {
		open = Worlds:Highest(player),
		best = Worlds:Best(player),
		seats = Seesaw:Seats(player),
		places = Seesaw:Places(player),
		kg = weights(player),
	})
	if wish then
		table.insert(save.wishes, wish)
		ctx:Dirty(player, "wishes")
	end
end

local function pat(player, args)
	if not Pets:Has(player, args.line) then
		return
	end
	local now, mine = ctx:Exact(), pats[player]
	local row = mine[args.line]
	if not row or now - row.since > Config.PAT_SECONDS then
		row = { count = 0, since = now }
		mine[args.line] = row
	end
	row.count += 1
	if row.count >= Config.PATS then
		for _, wish in ctx:Section(player).wishes do
			if wish.kind == "pat" and wish.line == args.line then
				mine[args.line] = nil
				grant(player, wish)
				break
			end
		end
	end
end

-- Earned, not waited for: when enough own jumps have landed she wakes once more. If she is awake anyhow, it stays owed.
local function again(player, by: string)
	local save = ctx:Section(player)
	local count = save.jumps or 0
	if count < 0 or by ~= "jump" then
		return
	end
	count += 1
	if count >= Config.MAMA_AGAIN and not Ranch:MamaAwake(player) then
		count = -1 -- that was the once
		save.mama = 0
		ctx:Dirty(player, "mama")
		tellDay(player)
	end
	save.jumps = count
	ctx:Dirty(player, "jumps")
end

local function landed(player, result)
	local save = ctx:Section(player)
	again(player, result.by)
	settle(player)
	save.grazed = 0
	tellPile(player)
	if Config.WIND_FOR[result.by] then
		local day = ctx:Day()
		local used = if save.wind.day == day then save.wind.used else 0
		save.wind = { day = day, used = math.min(Config.WIND, used + 1) }
		ctx:Dirty(player, "wind")
		tellDay(player)
	end
	local best = Worlds:Best(player)
	for _, wish in table.clone(save.wishes) do
		if Rules.granted(wish, result, best) then
			grant(player, wish)
		end
	end
	newWish(player)
end

-- ─── What the neighbours see ─────────────────────────────────────────────────────────

-- fn(player) -> table or nil: more for others to see, under its name.
function Ranch:RegisterVisitorView(name: string, fn: (any) -> any)
	table.insert(views, { name = name, fn = fn })
end

local function petsOf(player): { [string]: any }
	local team, shell = Pets:Team(player), Eggs:Shell(player)
	local out = {}
	for _, line in Pets:Lines(player) do
		if not (shell and shell.new and shell.line == line) then -- nobody spoils a surprise
			local jumps, flies = table.find(team.jump, line), table.find(team.fly, line)
			local job = if jumps then jumps elseif flies then 6 + flies else 0
			out[line] = Rules.petView(Pets:Get(player, line), Pets:Kg(player, line), job)
		end
	end
	return out
end

-- Tells only what is different from what they saw last.
local function show(player, plot: number)
	local key, all = "p" .. plot, ctx:Global().plots
	local seen, save, session = all[key], ctx:Section(player), ctx:Session(player)
	local pile = Rules.graze(save.pile, save.grazed, ctx:Now() - save.at, session.rate)
	local now: { [string]: any } = {
		user = player.UserId,
		name = player.DisplayName,
		best = Worlds:Best(player),
		pages = Worlds:Pages(player),
		pile = Rules.pileHours(pile, session.rate),
	}
	for _, view in views do
		now[view.name] = view.fn(player)
	end
	local pets = petsOf(player)
	if not seen or seen.user ~= player.UserId then
		now.pets = pets
		all[key] = now
		ctx:DirtyGlobal("plots", key)
		return
	end
	for name, value in now do
		if not TableUtil.equal(seen[name], value) then
			seen[name] = value
			ctx:DirtyGlobal("plots", key, name)
		end
	end
	for _, view in views do
		if now[view.name] == nil and seen[view.name] ~= nil then
			seen[view.name] = nil
			ctx:DirtyGlobal("plots", key, view.name)
		end
	end
	for line, pet in pets do
		if not TableUtil.equal(seen.pets[line], pet) then
			seen.pets[line] = pet
			ctx:DirtyGlobal("plots", key, "pets", line)
		end
	end
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

function Ranch.Init(context)
	ctx = context
	Pets = ctx:GetSystem("Pets")
	Worlds = ctx:GetSystem("Worlds")
	Eggs = ctx:GetSystem("Eggs")
	Flight = ctx:GetSystem("Flight")
	Seesaw = ctx:GetSystem("Seesaw")
	ctx:Global().plots = {}

	ctx.Net:Handle("Collect", collect)
	ctx.Net:Handle("Mama", mama)
	ctx.Net:Handle("Pat", pat)

	Flight:RegisterStarFactor("Wind", function(player, by: string)
		return if Config.WIND_FOR[by] and Ranch:WindLeft(player) > 0 then Config.WIND_STARS else 1
	end)
	ctx.Bus:Subscribe("Flight.Landed", landed)
	ctx.Bus:Subscribe("Seesaw.Launched", function(player, launch)
		if launch.by == "mama" then
			Ranch:SpendMama(player)
		end
	end)
	for _, topic in { "Pets.Changed", "Pets.Arrived", "Worlds.Opened", "Worlds.PageDone" } do
		ctx.Bus:Subscribe(topic, reckon)
	end

	ctx:Every(Config.VIEW_EVERY, function()
		for plot, player in plots do
			if ctx:IsReady(player) then
				show(player, plot)
				tellDay(player) -- midnight comes to a ranch that stays open
			end
		end
	end)
end

function Ranch.PlayerAdded(player)
	local save, session = ctx:Section(player), ctx:Session(player)
	session.plot, session.rate = false, rateNow(player)
	session.mama, session.windLeft = Ranch:MamaAwake(player), Ranch:WindLeft(player)
	pats[player] = {}
	if save.at == 0 then
		save.at = ctx:Now()
	end
	-- A wish of a pet that is gone from the content goes with her.
	for index = #save.wishes, 1, -1 do
		if not Pets:Has(player, save.wishes[index].line) then
			table.remove(save.wishes, index)
		end
	end
	settle(player)
	for plot = 1, Sky.PLOTS do
		if not plots[plot] then
			plots[plot] = player
			session.plot = plot
			show(player, plot)
			break
		end
	end
end

function Ranch.BeforeSave(player)
	settle(player)
	tellPile(player)
end

function Ranch.PlayerRemoving(player)
	local plot = ctx:Session(player).plot
	if plot then
		plots[plot] = nil
		ctx:Global().plots["p" .. plot] = nil
		ctx:DirtyGlobal("plots", "p" .. plot)
	end
	pats[player] = nil
end

return Ranch
