--[[
	Near: what together borrows from inside other client halves, all in one place, until they offer it themselves
	(design/lanes/requests/together.md): the seesaw's show and plank for the plaza, the flyer of another player, and where
	the own flight is right now. Each gives nil when that system is not there.
]]

local Near = {}

local function part(system: string, ...: string): any
	local at: any = script.Parent.Parent:FindFirstChild(system)
	for _, name in { ... } do
		at = at and at:FindFirstChild(name)
	end
	return at and (require :: any)(at)
end

function Near.show(): any
	return part("Seesaw", "Show")
end

function Near.plank(): any
	return part("Seesaw", "Plank")
end

function Near.horizon(): any
	return part("Seesaw", "Horizon")
end

-- Somebody else as a flyer: { Place, Pose, Pass, Wind, Folder, Doll, Destroy }.
function Near.flyer(options: any): any
	local Flyer = part("Flight", "World", "Flyer")
	return Flyer and Flyer.new(options)
end

function Near.hide(character: any): any
	local Hidden = character and part("Flight", "World", "Hidden")
	return Hidden and Hidden.new(character)
end

-- The running flight: { phase, leg = { Now, X, Y }, way, pace, frame, plan }, or nil.
function Near.now(ctx: any): any
	local Flight = ctx:Get("Flight")
	return Flight and Flight._now()
end

return Near
