--[[
	Caps, client: the cap that hangs for me, and what calls me (Invite, loaded when the first one does). The caps of others are not shown; they are not even known here.

	  Caps:Cap(id, parent?) -> cap        the cap of a row of content/Firsts, to be put on somebody or on a line (Cap.luau)
	  Caps:Up() -> { id, land, x, z, cap?, key?, near? } | nil       id = a row of content/Firsts, or "news <kind> <what>" (shared/News)
	Store     profile.Caps.up, profile.Caps.call
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Firsts = require(ReplicatedStorage.Content.Firsts)
local News = require(ReplicatedStorage.Systems.Caps.News)
local Signs = require(ReplicatedStorage.Systems.Caps.Signs)
local Cap = require(script.Cap)
local Kite = require(script.Kite)

local Caps = { Name = "Caps", Dependencies = { "Land", "Folk" } }

local ctx: any
local up: any = nil
local kite: any = nil
local falling: { any } = {} -- the one before it, on its way down
local invite: any = nil
local waiting: any, waits = nil, 0
local heard: { [string]: boolean } = {}
local AFTER = 5 -- seconds: first the cap of the morning flies, then something calls

function Caps:Cap(id: string, parent: Instance?): any
	return Cap.new(Firsts.ById[id], parent)
end

function Caps:Up(): any
	return up
end

-- The ground there, and how high the trees and houses reach that stand on it.
local function measure(x: number, z: number): (Vector3, number)
	local Land = ctx:Get("Land")
	local y = Land:Height(x, z)
	local top = y
	for _, row in Land:Rows(Land:At(x, z)) do
		local wide = (row.wide or 0) / 2 + 8
		if (row.x - x) ^ 2 + (row.z - z) ^ 2 < wide * wide then
			top = math.max(top, (row.y or Land:Height(row.x, row.z)) + (row.foot or 0) + (row.tall or 0))
		end
	end
	return Vector3.new(x, y, z), math.min(top, y + 260)
end

local function lower()
	if kite then
		kite:Down()
		table.insert(falling, kite)
		kite = nil
	end
end

local started = false
local function changed(now: any)
	local before = up
	up = now or nil
	local row = up and News.cap(up)
	if not row then
		lower()
	elseif kite and before and before.id == up.id then
		kite:Foot(measure(up.x, up.z))
	else
		lower()
		local foot, top = measure(up.x, up.z)
		-- One that hung there before she came in hangs there; only a new one flies.
		kite = Kite.new(ctx, row, foot, top, { flies = started, near = up.near, signs = Signs.of(up) })
	end
	started = true
end

-- Each one calls once while I am here; one that I have not gone to calls again when I come back.
local function called(now: any)
	if now and not heard[now.id] then
		heard[now.id] = true
		waiting, waits = now, 0
	elseif not now then
		waiting = nil
	end
end

local function step(real: number)
	local dt = real * ctx.Stage.Time()
	if waiting then
		waits += dt
		if waits >= AFTER and not invite then
			invite, waits =
				require(script.Invite).new(ctx, waiting, function(x, z)
					return ctx:Get("Land"):Height(x, z)
				end), 0
			waiting = nil
		end
	end
	if invite and not invite:Step(dt) then
		invite:Destroy()
		invite = nil
	end
	if kite then
		kite:Step(dt)
	end
	for n = #falling, 1, -1 do
		if not falling[n]:Step(dt) then
			falling[n]:Destroy()
			table.remove(falling, n)
		end
	end
end

function Caps.Init(context)
	ctx = context
	Cap.Use(function(name, parent, options)
		return ctx:Get("Folk"):Thing(name, parent, options)
	end)
	ctx.Bin:Add(function()
		if kite then
			kite:Destroy()
			kite = nil
		end
		if invite then
			invite:Destroy()
			invite = nil
		end
		for _, one in falling do
			one:Destroy()
		end
		table.clear(falling)
	end)
end

function Caps.Start()
	ctx.Store:WhenReady(function()
		ctx.Store:Watch("profile.Caps.up", changed)
		ctx.Store:Watch("profile.Caps.call", called)
		ctx:OnStep(step, { name = "Caps" })
	end)
end

return Caps
