--[[
	Seesaw, server: places and seats, the launch and its taps, the ruler.

	Save      places, seats (that were bought; the first of each is free)
	Session   places, seats (usable now), guest = false | { name, line, fall, kg }
	Actions   Jump, Taps, Buy            Topics   Launched, Bought
	API       README.md. Messages, late and lost ones: design/CORE_LOOP.md section 1.

	A launch copies kilograms, falls and crew at the button: what happens on the ranch until the last landing changes
	nothing. It ends with the taps, 10 seconds after a last landing without them, or when the player leaves.
]]

local replicated = game:GetService("ReplicatedStorage")
local Laws = require(replicated.Content.Laws)
local Lines = require(replicated.Content.Lines)
local Providers = require(replicated.Packages.Providers)
local shared = replicated.Systems.Seesaw
local Config = require(shared.Config)
local Rules = require(shared.Rules)
local FlightConfig = require(replicated.Systems.Flight.Config)

local Seesaw = {
	Name = "Seesaw",
	Dependencies = { "Pets", "Worlds", "Flight" },
	Profile = {
		Version = 1,
		Default = function()
			return { places = 1, seats = 1 }
		end,
	},
}

export type Jumper = { line: string?, body: string?, fall: number, kg: number, guest: string? }
export type Launch = {
	id: number,
	seed: number,
	by: string,
	jumpers: { Jumper },
	crew: { string },
	ruler: number,
	last: number,
}
export type Spec = {
	by: string,
	id: number?, -- as the phone sent it: the same one again is answered with the same launch
	jumpers: { Jumper },
	crew: { string }?,
	ruler: number?,
	flight: any, -- more options for Flight:Fly; false = no flight follows
	done: ((any, { grades: { number }, beat: number, full: boolean }) -> ())?,
}

local ctx, Pets, Worlds, Flight
local launches: { [any]: { launch: Launch, spec: Spec, crew: { any }, at: number } } = {}
local answers: { [any]: { launch: Launch, answer: any } } = {} -- the last one that took off, for a repeat
local guests = Providers.new("Seesaw.Guest")

-- ─── Places and seats ────────────────────────────────────────────────────────────────

function Seesaw:Places(player): number
	local save = ctx:Section(player)
	return if save then math.clamp(save.places, 1, #Config.PLACES) else 1
end

function Seesaw:Seats(player): number
	local save = ctx:Section(player)
	if not save or #Pets:Lines(player) < 2 then
		return 0
	end
	return math.clamp(save.seats, 1, #Config.SEATS)
end

local function heaviest(player, lines: { string }): number
	local most = 0
	for _, line in lines do
		most = math.max(most, Pets:Kg(player, line))
	end
	return most
end

-- Who jumps along today: one guest at most, as heavy as the heaviest of the ranch's own jumpers.
local function guestOf(player): { name: string, line: string, fall: number, kg: number }?
	for _, guest in guests:List(player) do
		local line = type(guest) == "table" and Lines.ById[guest.line]
		if line then
			return {
				name = guest.name,
				line = line.id,
				fall = line.fall,
				kg = heaviest(player, Pets:Team(player).jump),
			}
		end
	end
	return nil
end

-- What the phone needs to know before the button is touched. Call it when a guest came or went.
function Seesaw:Refresh(player)
	local session = ctx:Session(player)
	if not session then
		return
	end
	local now = { places = self:Places(player), seats = self:Seats(player) }
	for key, value in now do
		if session[key] ~= value then
			session[key] = value
			ctx:DirtySession(player, key)
		end
	end
	local guest, old = guestOf(player), session.guest
	local same = if guest and old
		then guest.name == old.name and guest.line == old.line and guest.kg == old.kg
		else (guest == nil) == not old
	if not same then
		session.guest = guest or false
		ctx:DirtySession(player, "guest")
	end
end

-- fn(player) -> { line, name, userId } or nil
function Seesaw:RegisterGuest(name: string, fn)
	return guests:Register(name, fn)
end

local function buy(player, args)
	local save = ctx:Section(player)
	local key = if args.what == "place" then "places" else "seats"
	if args.n > save[key] then
		local price = Rules.price(args.what, args.n)
		if not price or args.n > save[key] + 1 then
			ctx:Fail("One after the other.")
		elseif Worlds:Highest(player) < price.place then
			ctx:Fail("Fly higher first.")
		elseif not Pets:TakeStars(player, price.stars, "seesaw_" .. args.what) then
			ctx:Fail("Not enough stars yet.")
		end
		save[key] = args.n
		ctx:Dirty(player, key)
		Seesaw:Refresh(player)
		ctx.Bus:Publish("Bought", player, { what = args.what, n = args.n })
		ctx:RequestSave(player)
	end
	return { places = Seesaw:Places(player), seats = Seesaw:Seats(player) }
end

-- ─── The launch ──────────────────────────────────────────────────────────────────────

function Seesaw:Busy(player): boolean
	return launches[player] ~= nil or Flight:Running(player) ~= nil
end

-- The team as it would jump now, a guest last.
local function team(player): ({ Jumper }, { string })
	local lines = Pets:Team(player)
	local jumpers: { Jumper } = {}
	for _, line in lines.jump do
		table.insert(jumpers, { line = line, fall = Lines.ById[line].fall, kg = Pets:Kg(player, line) })
	end
	return jumpers, lines.fly
end

local function weigh(jumpers: { Jumper }): number
	local kg = 0
	for _, jumper in jumpers do
		kg += jumper.kg
	end
	return kg
end

function Seesaw:Ruler(player): number
	local jumpers, crew = team(player)
	local guest = if #jumpers > 0 then guestOf(player) else nil
	return Laws.ruler(weigh(jumpers) + (if guest then guest.kg else 0), #crew)
end

function Seesaw:Launch(player, spec: Spec): (Launch?, string?)
	for _, row in { launches[player] or false, answers[player] or false } do
		if row and spec.id and row.launch.id == spec.id then
			return row.launch, nil
		end
	end
	if launches[player] then
		return nil, "They are already on their way."
	elseif spec.flight ~= false and not Flight:Clear(player) then
		return nil, "You are still in the air."
	elseif #spec.jumpers == 0 then
		return nil, "Put a pet on the ramp first."
	end
	local crew, falls, jumpers = {}, {}, {}
	for index, jumper in spec.jumpers do
		jumpers[index] = table.clone(jumper)
		falls[index] = jumper.fall
	end
	for _, line in spec.crew or {} do
		table.insert(
			crew,
			{ line = line, trick = Lines.ById[line].trick, strength = Pets:Form(player, line) }
		)
	end
	local dealt = Flight:Spend(player)
	local launch: Launch = {
		id = dealt.id,
		seed = dealt.seed,
		by = spec.by,
		jumpers = jumpers,
		crew = table.clone(spec.crew or {}),
		ruler = spec.ruler or Laws.ruler(weigh(jumpers), #crew),
		last = Rules.timetable(falls).last,
	}
	launches[player] = { launch = launch, spec = spec, crew = crew, at = ctx:Exact() }
	return launch, nil
end

-- The first pet that was hatched is on the ramp by herself, so an empty one means nobody lives here yet.
local function jump(player, args)
	local jumpers, crew = team(player)
	local guest, shown = guestOf(player), ctx:Session(player).guest
	if guest and shown and guest.line == shown.line and guest.name == shown.name and #jumpers > 0 then
		table.insert(jumpers, {
			line = guest.line,
			fall = guest.fall,
			kg = heaviest(player, Pets:Team(player).jump),
			guest = guest.name,
		})
	end
	local launch, why = Seesaw:Launch(player, { by = "jump", id = args.id, jumpers = jumpers, crew = crew })
	return launch or ctx:Fail(why)
end

local function taps(player, args)
	local running, last = launches[player], answers[player]
	if last and last.launch.id == args.id then
		return last.answer
	elseif not running or running.launch.id ~= args.id then
		return { gone = true }
	end
	launches[player] = nil
	local launch, spec = running.launch, running.spec
	local early = ctx:Exact() - running.at < launch.last - Config.EARLY
	local beat = Rules.judge(if early then {} else args.taps, #launch.jumpers)
	local base = Rules.base(launch.ruler, beat.beat)

	local plan
	if spec.flight ~= false then
		local own = {}
		for _, jumper in launch.jumpers do
			if jumper.line and not jumper.guest then
				table.insert(own, jumper.line)
			end
		end
		local options = {
			by = launch.by,
			base = base,
			id = launch.id,
			seed = launch.seed,
			jumpers = own,
			crew = running.crew,
			chain = if beat.full then FlightConfig.FULL_CHAIN else 0,
			full = beat.full,
		}
		for key, value in spec.flight or {} do
			options[key] = value
		end
		local why
		plan, why = Flight:Fly(player, options)
		if not plan then
			ctx:Fail(why)
		end
	end
	local answer = { grades = beat.grades, beat = beat.beat, full = beat.full, flight = plan }
	answers[player] = { launch = launch, answer = answer }
	ctx.Bus:Publish("Launched", player, {
		id = launch.id,
		by = launch.by,
		jumpers = launch.jumpers,
		crew = launch.crew,
		grades = beat.grades,
		beat = beat.beat,
		full = beat.full,
		base = base,
	})
	if spec.done then
		spec.done(player, beat)
	end
	return answer
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

function Seesaw.Init(context)
	ctx = context
	Pets = ctx:GetSystem("Pets")
	Worlds = ctx:GetSystem("Worlds")
	Flight = ctx:GetSystem("Flight")
	ctx.Net:Handle("Jump", jump)
	ctx.Net:Handle("Taps", taps)
	ctx.Net:Handle("Buy", buy)

	Pets:RegisterPlaces("Seesaw", function(player)
		return Seesaw:Places(player) - 1
	end)
	Pets:RegisterSeats("Seesaw", function(player)
		return Seesaw:Seats(player)
	end)
	ctx.Bus:Subscribe("Pets.Changed", function(player)
		Seesaw:Refresh(player)
	end)
	ctx:Every(1, function()
		local now = ctx:Exact()
		for player, row in table.clone(launches) do
			if now > row.at + row.launch.last + Config.WAIT then
				launches[player] = nil
			end
		end
	end)
end

function Seesaw.PlayerAdded(player)
	local session = ctx:Session(player)
	session.guest, session.places, session.seats = false, 0, 0
	Seesaw:Refresh(player)
end

function Seesaw.PlayerRemoving(player)
	launches[player] = nil
	answers[player] = nil
end

return Seesaw
