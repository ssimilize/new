--[[
	Raft, client: Uncle Bob from afar, and the ground on his back. What one only sees near by is in Near and is loaded there.

	Asks      Mount: Frames Place Size      Store   global.Raft.legs
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Systems.Raft
local Body = require(Shared.Body)
local Config = require(Shared.Config)
local Swim = require(Shared.Swim)

local Raft = { Name = "Raft", Dependencies = { "Mount", "Land" } }

local FLOAT = 0.55 * 1 -- Mount.Config.FLOAT: how deep one swims, share of the height
local TALL = { 2, 8, 26, 96 }

local ctx: any
local swim: any
local pose = Body.pose()
local room = { half = 74, low = -16, high = 200 } :: any

-- For the module near by and the specs.
function Raft:Swim(): any
	return swim
end
function Raft:Pose(): any
	return pose
end

function Raft.Init(context)
	ctx = context
	swim, pose = Swim.new(), Body.pose()
	room.ground = function(x: number, z: number): number?
		return Body.floor(pose, x, z)
	end
end

-- From how low one climbs up to him: as deep as she swims there, or from the sand.
local function reaches(now: number)
	local size = ctx:Get("Mount"):Size()
	local level = Swim.level(now)
	local sand = -14 - level
	local low = math.max(-FLOAT * TALL[size + 1], sand)
	pose.low = low
	pose.apron = 2 + math.max(0, -low) * 0.8
	room.low = low - 0.5
end

function Raft.Start()
	ctx.Store:WhenReady(function()
		local Mount = ctx:Get("Mount")
		local function legs()
			local rows = ctx.Store:Get("global.Raft.legs")
			if rows and #rows > 0 then
				swim:Set(rows, ctx:Now())
			end
		end
		legs()
		ctx.Bin:Add(ctx.Store:Watch("global.Raft.legs", legs))
		Mount:Frames("raft", function(now)
			return swim:Where(now)
		end, room)
		ctx.Bin:Add(function()
			Mount:Frames("raft")
		end)
		ctx:OnStep(function()
			reaches(ctx:Now())
		end, { name = "Body" })
	end)
end

return Raft
