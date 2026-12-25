--[[
	Raft, client: the ground on Uncle Bob's back and on the islets, and he himself from afar. All the rest stands in Near, is loaded when somebody
	comes within SEES studs and goes away a minute after the last one has left.

	Hears     Fact      Store   global.Raft
	Asks      Mount: Frames Floor Place Size Seen Deck Fling     Folk: Thing     Land: Dark      Hud, Big
]]

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Systems.Raft
local Body = require(Shared.Body)
local Config = require(Shared.Config)
local Isles = require(Shared.Isles)
local Swim = require(Shared.Swim)

local Raft = { Name = "Raft", Dependencies = { "Mount", "Land" } }

local FLOAT = 0.55 -- Mount.Config.FLOAT: how deep one swims, share of the height
local TALL = { 2, 8, 26, 96 }
local SAND = -14
local FAR = 1500 -- studs from which on one sees him at all
local FIGURE = { "jelly/raft_body", "jelly/raft_arms", "jelly/raft_head", "jelly/raft_hat" }

local ctx: any
local swim: any
local pose = Body.pose()
local room = { half = 74, low = -16, high = 200 } :: any
local near: any
local figure: { any } = {}
local lonely, wait = 0, 0
local today: { any } = {} -- the rows of today's islets

function Raft:Swim(): any
	return swim
end
function Raft:Pose(): any
	return pose
end
function Raft:Near(): any -- the module near by, while it is there
	return near
end

function Raft.Init(context)
	ctx = context
	swim, pose, near, figure = Swim.new(), Body.pose(), nil, {}
	lonely, wait = 0, 0
	room.ground = function(x: number, z: number): number?
		return Body.floor(pose, x, z)
	end
	ctx.Net:On("Fact", function(fact)
		if near then
			near:Fact(fact)
		end
	end)
end

-- From how low one climbs up to him: as deep as she swims there, or from the sand.
local function reaches(now: number)
	local size = ctx:Get("Mount"):Size()
	local low = math.max(-FLOAT * TALL[size + 1], SAND - Swim.level(now))
	pose.low = low
	pose.apron = 2 + math.max(0, -low) * 0.8
	room.low = low - 0.5
end

local function sand(x: number, z: number): number?
	for n, row in today do
		local at = Config.PLACES[n]
		local dx, dz = x - Config.X - at[1], z - Config.Z - at[2]
		if dx * dx + dz * dz < 170 then
			local a = -math.rad(at[3])
			local c, s = math.cos(a), math.sin(a)
			return Isles.high(dx * c + dz * s, dz * c - dx * s, row.id)
		end
	end
	return nil
end

local function gone()
	for _, thing in figure do
		thing:Destroy()
	end
	table.clear(figure)
end

local function step(dt: number)
	local now, Mount = ctx:Now(), ctx:Get("Mount")
	reaches(now)
	local at = swim:Where(now)
	if not at then
		return
	end
	local me = Mount:Place().Position
	local far = (me - at.Position).Magnitude
	local lagoon = (me - Vector3.new(Config.X, 0, Config.Z)).Magnitude
	if far < Config.SEES or lagoon < Config.SEES * 0.7 then
		lonely = 0
		if not near and ctx:Get("Folk") then
			near = require(script.Near).new(ctx, swim, pose)
			gone()
		end
	elseif near and lagoon > Config.FORGETS then
		lonely += dt
		if lonely > Config.KEEPS then
			near:Clear()
			near = nil
		end
	end
	if near then
		near:Step(dt, now, at)
		return
	end
	wait -= dt
	if wait > 0 then
		return
	end
	wait = 0.1
	if far > FAR then
		gone()
	elseif ctx:Get("Folk") then
		local hat = Body.HAT
		for n, name in FIGURE do
			figure[n] = figure[n] or ctx:Get("Folk"):Thing(name, Workspace, { shadow = false })
			figure[n]:At(
				if n == 4
					then at * CFrame.new(hat.x, hat.y, hat.z) * CFrame.Angles(math.rad(hat.tilt), 0, 0)
					else at
			)
		end
	end
end

function Raft.Start()
	ctx.Store:WhenReady(function()
		local Mount, Store = ctx:Get("Mount"), ctx.Store
		local function legs()
			local rows = Store:Get("global.Raft.legs")
			if rows and #rows > 0 then
				swim:Set(rows, ctx:Now())
			end
		end
		local function isles()
			local day = Store:Get("global.Raft.isles.day")
			today = if day then Isles.today(day) else {}
		end
		legs()
		isles()
		ctx.Bin:Add(Store:Watch("global.Raft.legs", legs))
		ctx.Bin:Add(Store:Watch("global.Raft.isles.day", isles))
		Mount:Frames("raft", function(now)
			return swim:Where(now)
		end, room)
		Mount:Floor("raft", sand)
		ctx.Bin:Add(function()
			Mount:Frames("raft")
			Mount:Floor("raft")
			gone()
			if near then
				near:Clear()
				near = nil
			end
		end)
		ctx:OnStep(step, { name = "Body" })
	end)
end

return Raft
