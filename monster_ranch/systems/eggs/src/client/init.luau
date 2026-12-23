--[[
	Eggs, client: the egg in every state, the hatch, the nests on the ladder, the clouds with weather, the book and the board with
	the forecast. The signatures others use: design/CLIENTS.md section 6. How it looks: README.md.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Worlds = require(ReplicatedStorage.Content.Worlds)
local Rules = require(ReplicatedStorage.Systems.Eggs.Rules)

local Egg = require(script.World.Egg)

type Any = any

local Eggs = {
	Name = "Eggs",
}

local ctx: Any
local alive: { [Any]: boolean } = {} -- every egg there is

local function track(egg: Any): Any
	alive[egg] = true
	egg.Gone = function()
		alive[egg] = nil
	end
	return egg
end

-- One of the four sizes by hand: for the book, the show and pictures.
function Eggs:Make(nest: number, size: number): Any
	local egg = track(Egg.new(ctx, Worlds.List[math.clamp(nest, 1, #Worlds.List)].id, math.clamp(size, 1, 4)))
	return {
		Studs = egg.Studs,
		Scale = egg.Scale,
		Egg = egg,
		Place = function(_, cframe: CFrame)
			egg:Place(cframe)
		end,
		Odds = function(_, glow: number?)
			egg:Odds(Rules.odds(size, glow or 0))
		end,
		Charge = function(_, coat: string)
			egg:Charge(coat)
		end,
		Crack = function(_, level: number)
			egg:Crack(level)
		end,
		Destroy = function()
			egg:Destroy()
		end,
	}
end

-- place = how high the flight came (Laws.place): the higher, the bigger the egg.
function Eggs:New(nest: number, place: number): Any
	return self:Make(nest, Rules.size(math.max(1, place)))
end

function Eggs.Init(context)
	ctx = context
end

function Eggs.Start()
	ctx:OnStep(function(dt)
		local step = dt * ctx.Stage.Time()
		for egg in alive do
			egg:Step(step)
		end
	end, { name = "Eggs" })
end

return Eggs
