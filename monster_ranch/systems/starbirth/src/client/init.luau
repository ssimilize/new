--[[
	Star Birth, client: the constellations over all ranches, the card with the dip and the way back, the farewell.

	Hears     Starbirth.Begun Born Off, global.Ranch.plots (everybody's constellations), profile.Starbirth (the own ones),
	          Seesaw.Landing, Seesaw.Tapped (she waves back)
	Asks      Pets: Team Kg Row Borrow GiveBack Body    Seesaw: Launch Expect    Flight: Busy    all of them may be missing
	Cues      Left (line) she leaves the ground, Home (line, rank) the newborn stands on the grass
	API       Starbirth:Near(line) -> boolean      big enough for the button on her card
	          Starbirth:Ready(line) -> boolean     she may leave now
	          Starbirth:Preview(line) -> Preview?  Rules.preview for the team of now, with `reason = "not_jumping"` as well
	          Starbirth:Go(line) -> boolean        the show starts; false: not now
	          Starbirth:Running() -> line?

	The show never waits for the server but in one place: she does not burst before `Born` is here (Farewell.luau).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Laws = require(ReplicatedStorage.Content.Laws)
local Lines = require(ReplicatedStorage.Content.Lines)
local Night = require(ReplicatedStorage.Systems.Starbirth.Night)
local Rules = require(ReplicatedStorage.Systems.Starbirth.Rules)
local SeesawRules = require(ReplicatedStorage.Systems.Seesaw.Rules)
local Sky = require(ReplicatedStorage.Content.Sky)
local Live = require(ReplicatedStorage.Packages.Live)

local Farewell = require(script.Farewell)
local Halo = require(script.Halo)
local Skies = require(script.Skies)
local Theirs = require(script.Theirs)

type Any = any

local Starbirth = { Name = "Starbirth", Screens = { "Birth" } }

local NEAR = 0.2 -- share of the weight from which on her card shows the star
local LOOK = 0.7 -- seconds between looks at who is ready
local AGAIN = 0.8 -- seconds between two questions to the server
local TRIES = 8
local LOST = { ["Connection problem. Try again."] = true, TooFast = true, NotReady = true, Busy = true }

local ctx: Any
local plot: CFrame?
local key = "p1"
local skies: Any, halo: Any, theirs: Any
local show: Any -- { line, id, farewell, known, slot, handle, refused }
local running = Live.Value(false)
local words: Any = Live.Value(nil :: Any)
local ready: { string } = {}
local told: { [string]: boolean } = {}
local begun: { [number]: number } = {} -- [user] = when their last landing is, by our clock
local look = 0

local function peek(fn: () -> Any): Any
	return Live.Untrack(fn)
end

-- Her picture, and what brings the newborn down: asked for when she stands up, they are here long before the burst.
local SOON = 90
local function expect(line: string, seconds: number)
	ctx.World.Kit:Expect(
		{ "birth/" .. line, "birth/spark", "birth/egg", "birth/egg_cup", "birth/egg_top" },
		seconds
	)
end

local function sky(): Any
	local own = ctx.Store:Get("profile.Starbirth")
	return type(own) == "table" and own.sky or {}
end

function Starbirth:NameOf(line: string): string
	local Pets = ctx:Get("Pets")
	local row = Pets and Pets:Row(line)
	if row and row.name then
		return row.name
	end
	local kg = Pets and Pets:Kg(line) or 0
	return Lines.ById[line].names[math.min(3, Laws.form(kg))]
end

-- ─── What the card shows ─────────────────────────────────────────────────────────────

local function team(): { Any }
	local Pets = ctx:Get("Pets")
	local list = {}
	if Pets then
		for _, line in Pets:Team().jump do
			local row = Pets:Row(line)
			table.insert(list, { line = line, kg = Pets:Kg(line), rank = row and row.rank or 0 })
		end
	end
	return list
end

function Starbirth:Preview(line: string): Any
	local Pets = ctx:Get("Pets")
	local row = Pets and Pets:Row(line)
	if not row then
		return nil
	end
	local list = team()
	local flight = ctx.Store:Get("profile.Flight.last")
	local purse = {
		flight = if type(flight) == "number" then flight else nil,
		jar = ctx.Store:Get("profile.Pets.jar") or 0,
		crew = #Pets:Team().fly,
	}
	local jumps = false
	for _, pet in list do
		jumps = jumps or pet.line == line
	end
	if not jumps then
		table.insert(list, { line = line, kg = Pets:Kg(line), rank = row.rank or 0 })
	end
	local preview: Any = Rules.preview(list, line, purse)
	if preview and not jumps then
		preview.ready = false
		preview.reason = preview.reason == "too_light" and "too_light" or "not_jumping"
	end
	return preview
end

function Starbirth:Near(line: string): boolean
	local Pets = ctx:Get("Pets")
	local row = Pets and Pets:Row(line)
	return row ~= nil and Pets:Kg(line) >= Laws.starReadyKg(row.rank or 0) * NEAR
end

function Starbirth:Ready(line: string): boolean
	local preview = self:Preview(line)
	return preview ~= nil and preview.ready
end

function Starbirth:Running(): string?
	running()
	return if show then show.line else nil
end

-- For specs and pictures: which act runs, and since when.
function Starbirth.Debug(): any
	return {
		act = show and show.farewell.act,
		clock = show and show.farewell.clock,
		known = show and show.known,
		skies = skies,
	}
end

-- ─── The farewell ────────────────────────────────────────────────────────────────────

local function settle(one: Any, answer: Any)
	if type(answer) ~= "table" then
		return
	elseif answer.refused then
		one.refused = one.refused or answer.refused
	elseif answer.off then
		one.known = one.known or "off"
	elseif answer.born then
		one.known, one.slot = "born", answer.born.slot
	end
end

local SENTENCES = {
	flying = "You are still in the air.",
	busy = "They are already on their way.",
	not_jumping = "She has to stand on the ramp first.",
	too_light = "She is not heavy enough yet.",
	others_light = "Her friends cannot lift her yet.",
}

local function refuse(one: Any)
	if one.turned then
		return
	end
	one.turned = true
	local sentence = SENTENCES[one.refused]
	if sentence then
		ctx.UI.Toast({ Text = sentence, Icon = "paw" })
	end
	if one.handle then
		one.handle:Answer(false, nil)
	end
	one.farewell:Cancel()
end

-- The same question until somebody answers; the id makes the same birth of all of them.
local function ask(one: Any, enough: () -> boolean)
	task.spawn(function()
		for _ = 1, TRIES do
			local ok, answer = ctx.Net:Request("Begin", { id = one.id, line = one.line })
			if one.over then
				return
			end
			if ok then
				settle(one, answer)
				if one.refused then
					return refuse(one)
				end
				one.answer = answer
				if one.handle then
					one.handle:Answer(true, answer)
				end
			elseif not LOST[answer] then
				one.refused = "unknown"
				return refuse(one)
			end
			if enough() then
				return
			end
			task.wait(AGAIN)
			if one.over or enough() then
				return
			end
		end
	end)
end

function Starbirth:Go(line: string): boolean
	local Pets, Seesaw, Flight = ctx:Get("Pets"), ctx:Get("Seesaw"), ctx:Get("Flight")
	if show or not plot or not Pets or not Seesaw or Flight and Flight:Busy() then
		return false
	end
	local next = ctx.Store:Get("session.Flight.next")
	local list = peek(team)
	if type(next) ~= "table" or not peek(function()
		return self:Ready(line)
	end) then
		return false
	end
	local body = Pets:Borrow(line, "Starbirth")
	if not body then
		return false
	end
	local rank = peek(function()
		return Pets:Row(line).rank or 0
	end)
	local jumpers, falls, others, big = {}, {}, 0, body.height
	for index, pet in Rules.jumpers(list, line) do
		local fall = Lines.ById[pet.line].fall
		jumpers[index] = { line = pet.line, fall = fall, kg = pet.kg }
		falls[index] = fall
		others += pet.kg
		big = math.max(big, Laws.bodyStuds(pet.kg))
	end
	local launch = {
		id = next.id,
		seed = next.seed,
		by = "birth",
		jumpers = jumpers,
		crew = {},
		ruler = Laws.METRES * others / math.max(1, body.kg),
		last = SeesawRules.timetable(falls).last,
	}
	local first, count = sky()[line], 0
	for _ in sky() do
		count += 1
	end
	local one: Any = { line = line, id = next.id, slot = if first then first.slot else count + 1 }
	show = one
	expect(line, SOON)
	running(true)
	Seesaw:Expect(big)
	skies:Hold(key, line)
	one.farewell = Farewell.new(ctx, {
		plot = plot,
		line = line,
		name = peek(function()
			return self:NameOf(line)
		end),
		critter = body,
		studs = body.height,
		plank = big,
		rank = rank + 1,
		at = function()
			return plot * Night.at(one.slot)
		end,
		launch = function(rider)
			ctx.Cue:Publish("Left", line)
			one.handle = Seesaw:Launch(launch, { rider = rider })
			if not one.handle then
				return one.farewell:Cancel()
			end
			if one.answer then
				one.handle:Answer(true, one.answer)
			end
		end,
		known = function()
			-- The word got lost on the way: ask again.
			if not one.known and not one.asking then
				one.asking = true
				ask(one, function()
					return one.known ~= nil
				end)
			end
			return one.known
		end,
		draw = function()
			skies:Show(key, line)
		end,
		say = function(title, below)
			words(if title then { title = title, below = below } else nil)
		end,
		ended = function(born)
			one.over = true
			show = nil
			running(false)
			skies:Show(key, line)
			Seesaw:Expect(nil)
			Pets:GiveBack(line)
			if born then
				ctx.Cue:Publish("Home", line, rank + 1)
			elseif not one.turned then
				ctx.UI.Toast({ Text = "She is still with you. Nothing is lost.", Icon = "heart" })
			end
		end,
	})
	ask(one, function()
		return one.answer ~= nil
	end)
	return true
end

-- ─── Everybody's sky ─────────────────────────────────────────────────────────────────

local function slotOf(name: string): number?
	return tonumber(string.sub(name, 2))
end

local function spread()
	if not skies then
		return
	end
	skies:Set(key, plot, sky(), true)
	local plots = ctx.Store:Get("global.Ranch.plots") or {}
	for index = 1, Sky.PLOTS do
		local name = "p" .. index
		if name ~= key then
			local row = plots[name]
			skies:Set(name, Sky.plot(index), type(row) == "table" and row.constellations or nil, false)
		end
	end
end

local function theirKey(user: number): string?
	for name, row in ctx.Store:Get("global.Ranch.plots") or {} do
		if type(row) == "table" and row.user == user then
			return name
		end
	end
	return nil
end

local function hear()
	ctx.Net:On("Begun", function(payload)
		if type(payload) == "table" and payload.user ~= ctx.Player.UserId then
			begun[payload.user] = os.clock() + (payload.last or 0)
			if Lines.ById[payload.line] then
				ctx.World.Kit:Expect({ "birth/" .. payload.line, "birth/spark" }, (payload.last or 0) + SOON)
			end
			local name = theirKey(payload.user)
			if name and skies then
				skies:Hold(name, payload.line)
			end
		end
	end)
	ctx.Net:On("Off", function(payload)
		if type(payload) ~= "table" then
			return
		elseif payload.user == ctx.Player.UserId then
			if show and show.id == payload.id then
				show.known = show.known or "off"
			end
			return
		end
		begun[payload.user] = nil
		local name = theirKey(payload.user)
		if name and skies then
			skies:Show(name, payload.line)
		end
	end)
	ctx.Net:On("Born", function(payload)
		if type(payload) ~= "table" then
			return
		elseif payload.user == ctx.Player.UserId then
			if show and show.id == payload.id then
				show.known, show.slot = "born", payload.slot
			elseif not show then
				-- The word came after she had floated home again.
				local name = payload.name or Lines.ById[payload.line].names[1]
				ctx.UI.Toast({ Text = { "%s is in the stars now", name }, Icon = "star", Kind = "good" })
			end
			return
		end
		-- Early taps make the word come early: their friends still have to land.
		local at = begun[payload.user] or 0
		begun[payload.user] = nil
		task.delay(math.max(0, at - os.clock()), function()
			local name = theirKey(payload.user)
			local index = name and slotOf(name)
			if not theirs or not index then
				return
			end
			skies:Hold(name, payload.line)
			theirs:Fly(name, Sky.plot(index), payload)
			if ctx.UI.Hud.Current() == "ranch" and not show then
				local pet = Lines.ById[payload.line]
				ctx.UI.Toast({
					Text = { "%s became a constellation!", payload.name or pet.names[3] },
					Icon = "star",
				})
			end
		end)
	end)
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

local function watch()
	table.clear(ready)
	local Pets = ctx:Get("Pets")
	if not Pets or show then
		return
	end
	for _, line in Pets:Team().jump do
		if Starbirth:Ready(line) and Pets:Body(line) then
			table.insert(ready, line)
			local row = Pets:Row(line)
			local note = line .. row.rank
			if not told[note] and ctx.UI.Hud.Current() == "ranch" and not ctx.Router:Current() then
				told[note] = true
				ctx.UI.Toast({
					Text = { "%s is big enough for the stars!", Starbirth:NameOf(line) },
					Icon = "star",
					Kind = "good",
				})
			end
		end
	end
end

local function step(dt: number)
	local still = dt * ctx.Stage.Time()
	if show then
		show.farewell:Step(still)
	end
	theirs:Step(still)
	skies:Step(still)
	look -= dt
	if look <= 0 then
		look = LOOK
		peek(watch)
	end
	halo:Step(still, ready)
end

local function open()
	local slot = ctx.Store:Get("session.Ranch.plot") or 1
	plot, key = Sky.plot(slot), "p" .. slot
	skies = ctx.Bin:Add(Skies.new(ctx))
	halo = ctx.Bin:Add(Halo.new(ctx))
	theirs = ctx.Bin:Add(Theirs.new(ctx, skies))
	ctx.Bin:Add(function()
		if show then
			show.farewell:Destroy()
		end
		theirs = nil
	end)
	spread()
	ctx.Store:Watch("global.Ranch.plots", spread)
	ctx.Store:Watch("profile.Starbirth", spread)
	ctx:OnStep(step, { name = "Starbirth" })
end

function Starbirth.Init(context)
	ctx = context
	local UI = ctx.UI
	hear()
	ctx.Cue:Subscribe("Seesaw.Landing", function()
		if show then
			show.farewell:Cheer(false)
		end
	end)
	ctx.Cue:Subscribe("Seesaw.Tapped", function()
		if show then
			show.farewell:Cheer(true)
		end
	end)
	ctx.Bin:Add(UI.Hud:Add({
		id = "starbirth.words",
		slot = "bottom",
		order = 0,
		modes = { "ranch", "show" },
		build = function()
			return UI.Make("Frame", {
				Name = "StarWords",
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(500, 74),
				Children = {
					function()
						local now = words()
						if not now then
							return nil
						end
						return {
							UI.Text({
								Name = "Title",
								Text = now.title,
								Style = "title",
								On = "sky",
								Size = UDim2.new(1, 0, 0, 40),
							}),
							UI.Text({
								Name = "Below",
								Text = now.below,
								Style = "body",
								On = "sky",
								Position = UDim2.fromOffset(0, 42),
								Size = UDim2.new(1, 0, 0, 26),
							}),
						}
					end,
				},
			})
		end,
	}))
	ctx.Store:WhenReady(open)
end

return Starbirth
