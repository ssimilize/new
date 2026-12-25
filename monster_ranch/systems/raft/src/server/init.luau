--[[
	Raft, server: Uncle Bob swims. His way is counted from rows on both sides (shared/Course); a new row is written when somebody's weight,
	the leaf or the whale pulls him another way, always LEAD seconds ahead.

	Save      none yet
	Global    legs = { row, row, row }: the last three, the oldest first

	API
	  Raft:Where(now?) -> CFrame                 him in the world
	  Raft:Aboard() -> { player }                who is on him
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Systems.Raft
local Config = require(Shared.Config)
local Course = require(Shared.Course)
local Swim = require(Shared.Swim)

local Raft = {
	Name = "Raft",
	Dependencies = { "Big", "Bag", "Jelly", "Land", "Mount" },
}

local LOOKS = 0.5 -- seconds
local STIR = 0.08 -- so much another weight writes a new row

local ctx, Big, Mount
local swim: any
local aboard: { any } = {}

function Raft:Where(now: number?): CFrame
	return swim:Where(now or ctx:Exact())
end

function Raft:Aboard(): { any }
	return aboard
end

local function size(player: any): number
	local lead = Mount:Lead(player)
	return if lead then Big:Size(lead) else 0
end

local function steer(side: number, sail: number)
	local legs, now = ctx:Global().legs, ctx:Exact()
	local last = legs[#legs]
	if last.t > now then -- the last word has not begun yet
		return
	elseif math.abs(side - last.side) < STIR and sail == last.sail and now - last.t < Config.AGAIN then
		return
	end
	local row = table.clone(swim:State(now + Config.LEAD))
	row.side, row.sail = math.round(side * 50) / 50, sail
	legs = if #legs > 1 then { legs[#legs - 1], last, row } else { last, row }
	ctx:Global().legs = legs
	swim:Set(legs)
	ctx:DirtyGlobal("legs")
end

local function look()
	local now = ctx:Exact()
	local at = swim:Where(now)
	local bodies = {}
	for _, player in Mount:Within(at.X, at.Z, 90) do
		local here = Mount:Where(player)
		if here and not Mount:Behind(player) then
			table.insert(bodies, { x = here.x, y = here.y, z = here.z, size = size(player), player = player })
		end
	end
	local side, _, _, on = swim:Weighs(now, bodies)
	aboard = {}
	for _, n in on do
		table.insert(aboard, bodies[n].player)
	end
	steer(side, 1)
end

function Raft.Init(context)
	ctx = context
	Big, Mount = ctx:GetSystem("Big"), ctx:GetSystem("Mount")
	aboard = {}
	swim = Swim.new()
	local legs = { Course.start(0.3, 1, ctx:Exact()) }
	ctx:Global().legs = legs
	swim:Set(legs)
	Mount:Frames("raft", function(now)
		return swim:Where(now)
	end, { half = 74, low = -16, high = 200 })
	ctx:Every(LOOKS, look)
end

return Raft
