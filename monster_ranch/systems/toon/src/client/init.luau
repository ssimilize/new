--[[
	Toon, client: the toys of Toon Meadows as one feels them. Nothing explains itself with words: a cannon that looks about, a balloon that
	tugs at its rope, prints in the grass, one of which has exactly my size, stones that sound.

	  Shot     the hat cannon      Float    the balloons, mine and the others'      Prints   four dents and five wet stones
	  Climb    the beanstalk, its flower and the small cloud beside it
	  Bell     the gong stone, which knows a minute before who will wake
	  Lean     a house leans on the dog, and he rolls away          Screen   the film on the bed sheet at six in the evening
	  Round    (shared) before he lies down the dog turns round three times: his back is ground that moves      Under    and lies down on nobody

	Hears     Fact (server); global.Toon; the jump button
	Asks      Mount: Place Size Busy Seen Take Give Carry Fling      Land: All Height Lay      Hud: Offer      Hills: global.Hills.next, coming
	Cue       Chord: Bolster's three notes on the stones, one after the other
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage").Systems.Toon
local Config = require(Shared.Config)
local Ground = require(game:GetService("ReplicatedStorage").Systems.Land.Ground)
local Bell = require(script.Bell)
local Climb = require(script.Climb)
local Float = require(script.Float)
local Lean = require(script.Lean)
local Prints = require(script.Prints)
local Round = require(Shared.Round)
local Stalk = require(Shared.Stalk)
local Screen = require(script.Screen)
local Shot = require(script.Shot)
local Under = require(script.Under)

local Toon =
	{ Name = "Toon", Dependencies = { "Big", "Land", "Mount" }, OptionalDependencies = { "Hud", "Hills" } }

local ctx: any, Mount: any
local shot: any, float: any, prints: any, bell: any, climb: any, lean: any, crow: any
local offer: any = nil -- { what, stop }: the one prompt of this land

local function near(at: Vector3): boolean
	return at.X * at.X + at.Z * at.Z < Config.NEAR * Config.NEAR
end

local function stick(): (number, number)
	local character = Players.LocalPlayer.Character
	local human = character and character:FindFirstChildOfClass("Humanoid")
	local way = human and human.MoveDirection
	return if way then way.X else 0, if way then way.Z else 0
end

local function look()
	local Hud = ctx:Get("Hud")
	local at = Mount:Place().Position
	local want = nil
	if near(at) and Hud then
		want = shot:Offer(at) or float:Offer(at) or bell:Offer(at)
	end
	if (offer and offer.what) == (want and want.what) then
		return
	end
	if offer then
		offer.stop()
		offer = nil
	end
	if want then
		offer = { what = want.what, stop = Hud:Offer("toon", want) }
	end
end

function Toon.Init(context)
	ctx = context
	Mount = ctx:Get("Mount")
	shot, float, prints, bell = Shot.new(ctx), Float.new(ctx, stick), Prints.new(ctx), Bell.new(ctx)
	climb, lean = Climb.new(ctx), Lean.new(ctx, stick)
	crow = Screen.new(ctx)
	Toon._lean, Toon._screen = lean, crow
	Toon._shot, Toon._float, Toon._prints, Toon._bell, Toon._climb = shot, float, prints, bell, climb -- for specs and scenes
	ctx.Net:On("Fact", function(fact)
		if fact.what == "chord" then
			prints:Chord(fact.users)
		elseif fact.what == "top" then
			if fact.user ~= ctx.Player.UserId then
				climb:Rings(fact.user)
			end
		elseif fact.what == "gong" then
			bell:Rings(fact.user, fact.size)
		elseif fact.what == "under" then
			lean:Under()
		else
			shot:Fact(fact)
		end
	end)
end

function Toon.Start()
	Mount:Frames("dog", Round.where, Round.room)
	Mount:Frames(
		"lift",
		Stalk.deck(function()
			return ctx.Store:Get("global.Toon.lift")
		end)
	)
	Ground.RegisterTop("stalk", Stalk.top, Config.STALK.x, Config.STALK.z, Config.STALK.wide)
	ctx.Cue:Subscribe("Mount.Popped", function(size, was)
		climb:Popped(size, was)
	end)
	local under = Under.new(ctx)
	ctx.Bin:Add(UserInputService.JumpRequest:Connect(function()
		shot:Press()
		float:Press()
	end))
	ctx.Store:WhenReady(function()
		ctx:OnStep(function(dt)
			local at, beat = Mount:Place().Position, ctx.Stage.LandBeat()
			local here = near(at)
			shot:Step(dt, at, beat, here)
			float:Step(dt, at, here)
			bell:Step(dt, at, here)
			climb:Step(dt, at, beat, here)
			lean:Step(dt, at, here)
			under:Step(dt, at, ctx:Now())
			crow:Step(dt, at, here)
		end, { name = "Toys" })
		ctx:OnStep(function()
			local at = Mount:Place().Position
			prints:Step(at, ctx.Stage.LandBeat(), near(at))
		end, { name = "Prints", hz = 20 })
		ctx:OnStep(look, { name = "Look", hz = 5 })
	end)
end

return Toon
