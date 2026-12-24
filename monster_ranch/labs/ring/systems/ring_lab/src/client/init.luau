--[[
	Ring: the lab for the battles of the new game. labs/ring/README.md says what it answers.

		Ring.Open({ mine, wild = lines, lights = { mine, wild } })     the ring stands, the bodies come (Ring.Ready)
		Ring.Pair(mySize, itsSize)                                     a still pair (1 kitten .. 4 hill)
		Ring.Clash(mySize, itsSize, iWin)                              one meeting, now
		Ring.Fight({ brain = fn?, seed })                              a fight; brain(fight) -> size, seconds   plays for me
		Ring.Game() -> what is going on (Fight.luau)
]]

local RS = game:GetService("ReplicatedStorage")
local Arena = require(script.Arena)
local Fight = require(script.Fight)
local Fighter = require(script.Fighter)
local Lens = require(script.Lens)
local Places = require(RS.Systems.RingLab.Places)

local Ring = { Name = "RingLab", Places = Places, Rules = require(RS.Systems.RingLab.Rules) }
local ctx, game_

local SUN, SEA = Color3.fromRGB(255, 214, 74), Color3.fromRGB(94, 122, 255)

function Ring.Init(context)
	ctx = context
end

function Ring.Open(options)
	options = options or {}
	if game_ then
		game_:Destroy()
	end
	if options.hill then
		Places.use(options.hill)
	end
	-- No cover here, so the bodies need not come one after the other (Critters/Meshes.build waits for it).
	game:GetService("ReplicatedFirst"):SetAttribute("Ready", "awake")
	ctx.Stage.World("toon", 0)
	local arena = Arena.new(ctx)
	local me = Fighter.new(
		ctx,
		{ line = options.mine or "staticat", who = "me", colour = SUN, folder = arena.folder }
	)
	local it = Fighter.new(
		ctx,
		{ line = options.wild or "gravitoad", who = "it", colour = SEA, folder = arena.folder }
	)
	me.rival, it.rival = it, me
	local lens = Lens.new(ctx)
	game_ = Fight.new(ctx, { arena = arena, me = me, it = it, lens = lens }, options)
	ctx:OnStep(function(dt)
		if game_ then
			game_:Step(dt * ctx.Stage.Time())
		end
	end, { name = "Ring" })
	game_:Pair(2, 2)
	return game_
end

function Ring.Ready(): boolean
	local a, b = game_.me:Ready(), game_.it:Ready()
	return a and b
end

function Ring.Game()
	return game_
end

function Ring.Pair(a: number, b: number)
	game_:Pair(a, b)
end

function Ring.Clash(a: number, b: number, mine: boolean?)
	game_:Meet(a, b, mine)
end

function Ring.Fight(options)
	game_:Begin(options)
end

function Ring.Start()
	-- In a place of its own the fight begins by itself; a scene opens the ring when it wants it.
	if workspace:GetAttribute("RingPlay") then
		task.spawn(function()
			Ring.Open({
				mine = workspace:GetAttribute("RingMine"),
				wild = workspace:GetAttribute("RingWild"),
				hill = workspace:GetAttribute("RingHill"),
			})
			local waited = 0
			while not Ring.Ready() and waited < 30 do
				waited += task.wait(0.1)
			end
			Ring.Pair(2, 2)
			Ring.Fight({})
		end)
	end
end

return Ring
