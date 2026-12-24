--[[
	Sky: the parcel of a flight. Both sides know before the throw whether one hangs up there (shared/Rules), so nothing is asked
	and nothing can be missed: at her third ring, or at the top when there were fewer, it tumbles out, flies into her arms and is
	put away. The server counts it when she lands.

		Sky.start(ctx)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage.Systems.HeroStudio
local Config = require(shared.Config)
local Rules = require(shared.Rules)
local Calendar = require(game:GetService("ReplicatedStorage").Content.Calendar)

local Room = require(script.Parent.Room)

local THING = "toon/studio_parcel"
local OUT, IN = 0.55, 1.15 -- seconds: out of the ring, into her arms

local Sky = {}

function Sky.start(ctx: any)
	local due, got = false, false
	local parcel: any = nil

	local function stop()
		if parcel then
			ctx.World.Kit:Drop(parcel.thing)
			parcel = nil
		end
	end
	local function show()
		local flight = ctx:Get("Flight")
		local now = flight and flight:Now()
		if not due or not now or not now.frame then
			return
		end
		due = false
		stop()
		parcel = {
			thing = ctx.World.Kit:Put(THING, now.frame, { parent = workspace, shadow = false }),
			time = 0,
			side = if now.x > 0 then -1 else 1,
		}
		ctx.Stage.Sound:Play("star")
	end

	ctx.Cue:Subscribe("Flight.Began", function(plan)
		local save = ctx.Store:Get("profile.HeroStudio")
		local highest = ctx.Store:Get("profile.Worlds.open") or 1
		due = save ~= nil
			and Config.THROWS[plan.by] == true
			and Rules.parcel(save, Calendar.day(ctx:Now()), highest) ~= nil
		if due then
			ctx.World.Kit:Expect(THING, 120)
		end
	end)
	ctx.Cue:Subscribe("Flight.Ring", function(ring)
		if ring.chain >= Config.RING then
			show()
		end
	end)
	ctx.Cue:Subscribe("Flight.Peak", show)
	ctx.Cue:Subscribe("Flight.Ended", function()
		due = false
		stop()
		if got then
			got = false
			Room.ready(ctx) -- she will want to open it
		end
	end)

	ctx:OnStep(function(dt)
		if not parcel then
			return
		end
		local now = ctx:Get("Flight"):Now()
		if not now or not now.frame then
			stop()
			return
		end
		parcel.time += dt
		local time = parcel.time
		local her = now.frame * CFrame.new(now.x, now.y, 0.5)
		if time > IN then
			got = true
			ctx.Stage.Fx:Burst("rare", her.Position, { size = 0.8 })
			ctx.Stage.Sound:Play("unlock")
			ctx.Stage.Buzz("medium")
			ctx.UI.Toast({ Text = "A parcel! Open it at home.", Icon = "gift", Kind = "good" })
			stop()
			return
		end
		-- It hangs beside her for a moment, flaps, and then drops into her arms.
		local out = math.min(1, time / OUT)
		local home = math.clamp((time - OUT) / (IN - OUT), 0, 1)
		local far = (1 - (1 - out) ^ 3) * (1 - home * home)
		local place = CFrame.new(parcel.side * 7 * far, 5 * far + math.sin(time * 9) * 0.4, 0)
		parcel.thing:PivotTo(her * place * CFrame.Angles(0.35 * math.sin(time * 7), time * 5, 0))
	end, { name = "Parcel" })
end

return Sky
