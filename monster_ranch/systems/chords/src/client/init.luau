--[[
	Chords, client: what one sees of the six ways. Each is a module beside this file with Step(dt) and Clear().

	Hears     Met       Store   global.Chords, session.Chords.open
	Asks      Mount, Wild, Friends (Body), Land (Height), Hud (Mark, Finger), Folk (Thing)
]]

local MODULES = {
	require(script.Yawn),
	require(script.Braggart),
	require(script.Eared),
	require(script.Twin),
	require(script.Note),
	require(script.Exchange),
}

local Chords = { Name = "Chords", Dependencies = { "Mount", "Folk", "Wild", "Friends", "Land" } }

local ctx: any
local ways: { any } = {}

function Chords.Init(context)
	ctx = context
	table.clear(ways)
	for _, module in MODULES do
		table.insert(ways, module.new(ctx))
	end
	ctx.Net:On("Met", function(told)
		local critter = ctx:Get("Mount"):Body()
		if critter then
			local at = critter.place.Position + Vector3.new(0, critter.height, 0)
			ctx.Stage.Fx:Burst("hearts", at, { size = 1.6 })
			ctx.Stage.Sound:Play(if told.egg then "unwrap" else "duet", { at = at })
		end
	end)
	ctx.Bin:Add(function()
		for _, way in ways do
			way:Clear()
		end
	end)
end

function Chords.Start()
	ctx.Store:WhenReady(function()
		ctx:OnStep(function(dt)
			for _, way in ways do
				way:Step(dt)
			end
		end, { name = "Chords" })
	end)
end

return Chords
