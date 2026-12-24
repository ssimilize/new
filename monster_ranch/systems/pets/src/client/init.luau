--[[
	Pets, client: the bodies on the ranch, the jar, feeding, growing up, the card of a pet and the team.

	What others call: design/CLIENTS.md section 3. Everything here is shown before the server has answered; what it
	says afterwards wins, quietly. Three layers, each on its own:
		what is true     the store, plus what is under way: Pour (stars), _swap (two bowls), _team
		what stands      Herd (bodies), Jar (glass), Feeding (the show)
		what is pressed  the Feed button, a finger on a pet, Screens/PetCard, Screens/Team
]]

local replicated = game:GetService("ReplicatedStorage")
local Laws = require(replicated.Content.Laws)
local Lines = require(replicated.Content.Lines)
local Live = require(replicated.Packages.Live)
local Rules = require(replicated.Systems.Pets.Rules)
local Sky = require(replicated.Content.Sky)

local Feeding = require(script.Feeding)
local Herd = require(script.Herd)
local Jar = require(script.Jar)
local Look = require(script.Look)
local Pour = require(script.Pour)
local Shot = require(script.Shot)

local LOST = "Connection problem"
local WHIMS = { decor = true, ranch = true } -- they only play with her: not while she is kept near somebody (Near)

local Pets = { Name = "Pets", Screens = { "PetCard", "Team" } } :: any

local ctx: any
local herd: any, jar: any, pour: any, feeding: any
local tick = Live.Value(0) -- something of what is shown has changed
local swap: any = nil -- { [line] = eaten } while two bowls are on their way
local team: any = nil -- the order the server has not confirmed
local card = Live.Value(nil :: string?) -- whose card is open
local shot: any = nil -- the camera beside it: { entry, side, shift, camera }
local usual: any, usable: any, bought: any -- Live: stars of the last flight, places and seats now, and those bought
local dirty = false

local function store(path: string): any
	return ctx.Store:Get("profile.Pets." .. path)
end

local function pets(): { [string]: any }
	return store("pets") or {}
end

local function pet(line: string): any
	local row = pets()[line]
	if row and swap and swap[line] then
		row = table.clone(row)
		row.eaten = swap[line]
	end
	return row
end

local ticks = 0
local function changed()
	ticks += 1
	tick(ticks)
end

-- Reads a Live value without following it.
local function peek(value: any): any
	return Live.Untrack(function()
		return value()
	end)
end

-- ─── For everybody ───────────────────────────────────────────────────────────────────

function Pets:Team(): any
	tick()
	local now = team or (ctx and store("team"))
	return now or { jump = {}, fly = {} }
end

function Pets:Kg(line: string): number
	tick()
	return if pour then pour:Kg(line) else 0
end

function Pets:Body(line: string): any
	local entry = herd and herd.Entries[line]
	return entry and entry.body
end

function Pets:Borrow(line: string, who: string): any
	if feeding and feeding.Line == line then
		return nil
	end
	if WHIMS[who] and herd and herd:Kept(line) then
		return nil -- somebody looks for her where she is
	end
	local entry = herd and herd:Hold(line, who)
	if entry then
		entry.borrowed = who
		return entry.body
	end
	return nil
end

function Pets:GiveBack(line: string)
	local entry = herd and herd.Entries[line]
	if entry and entry.borrowed then
		local who = entry.borrowed
		entry.borrowed = nil
		entry.body:Resize(nil, 0.5)
		herd:Free(line, who)
	end
end

function Pets:Visit(line: string)
	if herd then
		herd:Visit(line)
	end
end

-- She lives at `at` for now, strolls and rests around it; nil: at her own spot again. She can be fed and borrowed meanwhile.
function Pets:Near(line: string, at: Vector3?)
	if herd then
		herd:Near(line, at)
	end
end

function Pets:Lives(line: string): string
	return if herd and herd:Kept(line) then "near" else "home"
end

function Pets:Expect(): (any, number?) -> ()
	return if jar then jar:Expect() else function() end
end

function Pets:JarTop(): Vector3
	return if jar then jar:Top() else Vector3.zero
end

function Pets:FeedFirst(): boolean
	if not jar then
		return false
	end
	local seesaw = ctx:Get("Seesaw")
	if seesaw and seesaw.CanBuy and seesaw:CanBuy() then
		return false
	end
	return jar.Shown() >= math.max(1, (usual() or 0) / 4)
end

-- ─── For the screens of this system ──────────────────────────────────────────────────

-- The row of a pet as the player should see it; tracked.
function Pets:Row(line: string): any
	tick()
	return pet(line)
end

function Pets:Lines(): { string }
	tick()
	local list = {}
	for line in pets() do
		if Lines.ById[line] then
			table.insert(list, line)
		end
	end
	return list
end

function Pets:Jar(): number
	return if jar then jar.Shown() else 0
end

function Pets:Feed(line: string, on: boolean)
	if on then
		feeding:Begin(line)
	else
		feeding:End()
	end
end

-- Whom the Feed button means: who is on the card, else the lightest of the team.
function Pets:Meant(): string?
	return card() or Rules.suggest(pets(), self:Team())
end

-- Her card hangs beside her: she turns to the camera and stands model for it. nil: it is closed. False: she is away.
function Pets:Pose(line: string?): boolean
	local before = peek(card)
	if before and before ~= line then
		card(nil)
		herd:Free(before, "card")
		shot.camera:Release(0.6)
		shot = nil
	end
	if not line then
		return true
	end
	local entry = herd.Entries[line]
	if feeding.Line ~= line then
		entry = herd:Hold(line, "card")
	end
	if not entry then
		return false
	end
	if not shot then
		local body = entry.body
		local side = Shot.side(body)
		shot = { entry = entry, side = side, shift = 0.34, next = 0 }
		shot.camera = ctx.Stage.Camera:Take({
			name = "Pets.Card",
			priority = 10,
			blend = 0.5,
			step = function()
				return Shot.frame(body, side, 1.12, shot and shot.shift or 0.34), Shot.FOV
			end,
		})
		body:Face(body.place.Position + side * 50)
		herd:Watch(entry, body.place.Position + side * Shot.reach(body.height) * 1.2, 6)
	end
	card(line)
	return true
end

-- The camera of the card, for a meal from there.
function Pets:_shot(line: string): any
	return if shot and shot.entry.line == line then shot else nil
end

-- Every few seconds something else, always towards the camera.
local function model()
	if not shot then
		return
	end
	local entry = shot.entry
	local body = entry.body
	if entry.held ~= "card" and entry.held ~= "feed" or ctx.UI.Hud.Now() ~= "ranch" then
		ctx.Router:Close("PetCard") -- she is needed elsewhere
	elseif entry.held == "card" and herd:Time() >= shot.next and not body.show then
		shot.next = herd:Time() + 5
		local row = pet(entry.line)
		local poses = { Look.pose(row and row.gift or 0), "wave", "hop", "stretch", "cheer" }
		shot.turn = (shot.turn or 0) % #poses + 1
		if body:Doing() ~= "pet" then
			body:Stop()
			body:LookAt(function()
				return workspace.CurrentCamera.CFrame.Position
			end)
			body:Do(poses[shot.turn], { seconds = if poses[shot.turn] == "dance" then 4 else nil })
		end
	end
end

function Pets:React(line: string, what: string)
	ctx.Cue:Publish("Reacted", line, what)
end

-- Asks for something that may be asked twice, and again when the answer got lost.
local function insist(action: string, payload: any): (boolean, any)
	local ok, data
	for try = 1, 3 do
		ok, data = ctx.Net:Request(action, payload)
		if ok or string.sub(tostring(data), 1, #LOST) ~= LOST then
			break
		end
		task.wait(0.4 * try)
	end
	return ok, data
end

local function refuse(why: any)
	ctx.UI.Toast({ Text = tostring(why), Icon = "paw", Kind = "bad" })
end

function Pets:Rename(line: string, name: string): boolean
	local ok, data = insist("Name", { line = line, name = name })
	if ok then
		self:React(line, "name")
	else
		refuse(data)
	end
	return ok
end

function Pets:Dress(line: string, coat: string?, gift: number?): boolean
	local ok, data = insist("Dress", { line = line, coat = coat, gift = gift })
	if ok then
		self:React(line, "dress")
	else
		refuse(data)
	end
	return ok
end

-- Everything that was poured has arrived: only then may two bowls change places.
function Pets:CanSwap(): boolean
	tick()
	return pour:Settled() and swap == nil
end

function Pets:Swap(a: string, b: string): boolean
	if not self:CanSwap() then
		return false
	end
	local first, second = pet(a), pet(b)
	if not first or not second then
		return false
	end
	swap = { [a] = second.eaten, [b] = first.eaten }
	changed()
	herd:Sync()
	ctx.Cue:Publish("Swapped", a, b)
	local ok, data = ctx.Net:Request("Swap", { a = a, b = b })
	if not ok and string.sub(tostring(data), 1, #LOST) == LOST then
		-- Nobody knows whether they did: asking twice would swap them back, so ask how full they are.
		insist("Dress", { line = a })
		insist("Dress", { line = b })
		ok = pets()[a].eaten == swap[a]
		data = LOST .. ". Try again."
	end
	swap = nil
	changed()
	herd:Sync()
	if not ok then
		refuse(data)
	end
	return ok
end

local ordered = 0
function Pets:Order(now: any)
	ordered += 1
	local mine = ordered
	team = now
	changed()
	herd:Sync()
	-- Quick fingers: only the last order counts, and never more often than the server takes it.
	task.delay(0.35, function()
		if ordered ~= mine then
			return
		end
		local ok, data = insist("Team", { jump = now.jump, fly = now.fly })
		if ordered == mine then
			team = nil
			changed()
			herd:Sync()
			if not ok then
				refuse(data)
			end
		end
	end)
end

-- Places on the plank and seats beside the player.
function Pets:Places(): (number, number)
	local seesaw = usable() or bought()
	if not seesaw then
		return 1, 0
	end
	return seesaw.places or 1, seesaw.seats or 0
end

-- The height a team would jump: metres.
function Pets:Height(order: any, weights: { [string]: number }?): number
	tick()
	local seesaw = ctx:Get("Seesaw")
	if seesaw and seesaw.Preview then
		return seesaw:Preview(order, weights)
	end
	local kg = 0
	for _, line in order.jump do
		kg += weights and weights[line] or self:Kg(line)
	end
	return Laws.ruler(kg, #order.fly)
end

-- ─── A finger on a pet ───────────────────────────────────────────────────────────────

local function touch(entry: any): any
	local line, body = entry.line, entry.body
	local rubs = 0
	local side = 1
	local heartAt = 0
	local function free(): boolean
		return not entry.held or entry.held == "card"
	end
	return {
		Name = "Pet_" .. line,
		At = body.hit,
		Size = function()
			return body.height * 1.05
		end,
		Far = 400,
		Near = 10,
		Icon = "paw",
		On = function()
			-- Beside an open panel there is nobody to touch.
			return ctx.Router:Current() == nil and (feeding.Line == nil or feeding.Line == line)
		end,
		Press = function(on: boolean)
			if on and free() then
				body:Squash(0.06)
			end
		end,
		Do = function()
			if free() then
				ctx.Router:Open("PetCard", { line = line })
			end
		end,
		Hold = function(on: boolean)
			Pets:Feed(line, on)
		end,
		Stroke = function()
			if not free() then
				return
			end
			rubs += 1
			local mine = rubs
			if body:Doing() ~= "pet" then
				side = -side
				herd:Still(entry, 3)
				body:Do("pet", { side = side })
				Pets:React(line, "pet")
				if ctx:Get("Ranch") then
					task.spawn(function()
						ctx.Net:Request("Ranch.Pat", { line = line })
					end)
				end
			end
			if herd:Time() >= heartAt then
				heartAt = herd:Time() + 0.45
				ctx.Stage.Fx:Burst(
					"hearts",
					body:Anchor("head"),
					{ size = math.max(0.4, body.height / 9), count = 2 }
				)
				ctx.Stage.Buzz("light")
			end
			task.delay(0.9, function()
				if rubs == mine and not body.gone and body:Doing() == "pet" then
					body:Stop()
					body:Do(if body.height < 7 then "shake" else "proud")
				end
			end)
		end,
	}
end

-- ─── The controls ────────────────────────────────────────────────────────────────────

local function hud()
	local UI = ctx.UI
	ctx.Bin:Add(UI.Hud:Add({
		id = "Pets.Stars",
		slot = "top",
		order = 1,
		modes = { "ranch", "show" },
		build = function()
			return UI.Stars({ Value = jar.Shown })
		end,
	}))
	ctx.Bin:Add(UI.Hud:Add({
		id = "Pets.Feed",
		slot = "bottomRight",
		order = 2,
		build = function()
			return UI.Thumb({
				Icon = "feed",
				Text = "Feed",
				Name = "Feed",
				Size = 76,
				Kind = "good",
				Wants = function()
					return Pets:FeedFirst()
				end,
				Down = function()
					local line = Pets:Meant()
					if line then
						Pets:Feed(line, true)
					end
				end,
				Up = function()
					Pets:Feed("", false)
				end,
			})
		end,
	}))
	ctx.Bin:Add(UI.Hud:Add({
		id = "Pets.Team",
		slot = "left",
		order = 1,
		build = function()
			return UI.Round({
				Icon = "friends",
				Name = "Team",
				Text = "Team",
				Named = true,
				Visible = function()
					return card() == nil -- the card hangs there
				end,
				Do = function()
					ctx.Router:Open("Team")
				end,
			})
		end,
	}))
end

local function start()
	local plot = Sky.plot(ctx.Store:Get("session.Ranch.plot") or 1)
	usual = ctx:Use("profile.Flight.last")
	usable, bought = ctx:Use("session.Seesaw"), ctx:Use("profile.Seesaw")
	jar = Jar.new(ctx, plot, {
		jar = function()
			return pour:Jar()
		end,
		wants = function()
			return Live.Untrack(function()
				return Pets:FeedFirst()
			end)
		end,
		usual = function()
			return peek(usual) or 0
		end,
	})
	pour = Pour.new({
		jar = function()
			return store("jar") or 0
		end,
		pet = pet,
		ask = function(action, payload)
			return ctx.Net:Request(action, payload)
		end,
		refused = function(_, why)
			refuse(why)
			dirty = true
		end,
	})
	local world
	world = {
		pets = pets,
		kg = function(line)
			return pour:Kg(line)
		end,
		team = function()
			return team or store("team") or { jump = {}, fly = {} }
		end,
		poses = function(line)
			return peek(card) == line
		end,
		weigh = function(entry, form)
			feeding:Weigh(entry, form)
		end,
		touch = touch,
		jar = jar,
		pour = pour,
		changed = changed,
		shot = function(line)
			return Pets:_shot(line)
		end,
		read = function(line)
			return Pets:Kg(line)
		end,
	}
	herd = Herd.new(ctx, plot, world)
	world.herd = herd
	feeding = Feeding.new(ctx, world)
	herd:Sync()
	ctx.Store:Watch("profile.Pets", function()
		changed()
		dirty = true
	end)
	ctx.Store:Watch("profile.Eggs.shell", function()
		dirty = true
	end)
	ctx.Cue:Subscribe("Eggs.Hatched", function(shell)
		herd:Hatch(shell)
	end)
	ctx.Cue:Subscribe("Flight.Ended", function()
		herd:Welcome()
	end)
	ctx.Net:On("Gift", function(payload)
		Pets:Gift(payload.line, payload.gift)
	end)
	ctx:OnStep(function(dt)
		local time = dt * ctx.Stage.Time()
		pour:Step(dt)
		feeding:Step(dt)
		-- Bodies follow the save when nobody eats: she would run off with her mouth full.
		if dirty and not feeding.Line and not swap then
			dirty = false
			herd:Sync()
		end
		herd:Step(time)
		model()
		jar:Step(dt)
	end, { name = "Herd" })
	hud()
end

-- Hearts have opened something: it falls onto her out of the air.
function Pets:Gift(line: string, gift: number)
	local entry = herd.Entries[line]
	if not entry then
		return
	end
	ctx.UI.Toast({
		Text = {
			if gift <= 2 then "%s has something new to wear!" else "%s has learned a pose!",
			Lines.ById[line].name,
		},
		Icon = "gift",
		Kind = "gift",
	})
	ctx.Stage.Sound:Play("unwrap", { at = entry.body:Anchor("head") })
	ctx.Stage.Fx:Burst("birth", entry.body:Anchor("head"), { size = math.max(0.8, entry.body.height / 5) })
	if not entry.held then
		herd:Still(entry, 3)
		entry.body:Do("cheer")
	end
end

function Pets.Init(context: any)
	ctx = context
end

function Pets.Start()
	ctx.Store:WhenReady(start)
end

return Pets
