--[[
	Opening, server: Big Mama's first throw, once in the life of a ranch, and which steps after it were shown.

	Save      thrown (the first flight is over), done (the own first jump landed), seen = { [step] = true }
	Actions   Throw, Seen            Topics   Thrown, Done
	API       README.md

	`thrown` is written when the flight ends, not when it begins: who leaves on the plank starts from the beginning, who
	leaves in the air finds the egg and the stars at home (the flight is settled on the way out).
]]

local replicated = game:GetService("ReplicatedStorage")
local shared = replicated.Systems.Opening
local Climb = require(shared.Climb)
local Config = require(shared.Config)
local Scripts = require(replicated.Systems.Flight.Scripts)

local Opening = {
	Name = "Opening",
	Dependencies = { "Pets", "Flight", "Seesaw" },
	OptionalDependencies = { "Ranch" },
	Profile = {
		Version = 1,
		Default = function()
			return { thrown = false, done = false, seen = {} }
		end,
	},
}

local ctx, Pets, Flight, Seesaw

-- The first minute lies behind this player.
function Opening:Thrown(player): boolean
	local save = ctx:Section(player)
	return save ~= nil and save.thrown
end

-- So does the first jump of the own pet: nobody needs to be shown the way any more.
function Opening:Done(player): boolean
	local save = ctx:Section(player)
	return save ~= nil and save.done
end

local function throw(player, args)
	-- The same id again is the same launch, even after it has landed; Seesaw knows it.
	local spec = {
		by = "opening",
		id = args.id,
		ruler = Config.BASE,
		jumpers = { { body = Config.BODY, fall = Config.FALL, kg = 0 } },
		flight = {
			base = Config.BASE, -- to the floor of the Moon, with any beat
			pay = Config.PAY,
			opens = false,
			script = Config.SCRIPT,
			seconds = Config.SECONDS,
			egg = { line = Config.LINE, size = Config.SIZE, counts = false },
		},
	}
	if Opening:Thrown(player) then
		return ctx:Fail("Big Mama is asleep.")
	end
	local launch, why = Seesaw:Launch(player, spec)
	return launch or ctx:Fail(why)
end

local function seen(player, args)
	local save = ctx:Section(player)
	if save.thrown and not save.seen[args.step] then
		save.seen[args.step] = true
		ctx:Dirty(player, "seen")
	end
end

local function landed(player, result)
	local save = ctx:Section(player)
	if result.by == "opening" and not save.thrown then
		save.thrown = true
		ctx:Dirty(player, "thrown")
		if ctx:HasSystem("Ranch") then
			ctx:GetSystem("Ranch"):SpendMama(player) -- that was her jump of the day
		end
		ctx.Analytics.Onboarding(player, 1, "thrown")
		ctx.Bus:Publish("Thrown", player, {})
	elseif result.by == "jump" and not save.done then
		save.done = true
		ctx:Dirty(player, "done")
		ctx.Analytics.Onboarding(player, 2, "own_jump")
		ctx.Bus:Publish("Done", player, {})
	end
end

function Opening.Init(context)
	ctx = context
	Pets = ctx:GetSystem("Pets")
	Flight = ctx:GetSystem("Flight")
	Seesaw = ctx:GetSystem("Seesaw")
	Scripts.List[Config.SCRIPT] = Climb
	ctx.Net:Handle("Throw", throw)
	ctx.Net:Handle("Seen", seen)
	ctx.Bus:Subscribe("Flight.Landed", landed)
end

-- A ranch where somebody lives needs no beginning (it is older than this system).
function Opening.PlayerAdded(player)
	local save = ctx:Section(player)
	if not save.thrown and #Pets:Lines(player) > 0 then
		save.thrown = true
		ctx:Dirty(player, "thrown")
	end
	if not save.done and Flight:Last(player) > 0 then
		save.done = true
		ctx:Dirty(player, "done")
	end
end

return Opening
