--[[
	Slide, server (rules and state: shared/Slide). Only a kitten, only from a hole she stands at, only to one of the same land. Where she
	comes out she may have come by foot as well, so it is worth nothing and there is nothing to win by cheating.

	Action Slide { from, to? }     without `to`: behind whoever has just gone in
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Fit = require(Shared.Fit)
local Plan = require(Shared.Slide)

local Slide = {}

local WHY = "slide"

function Slide.Init(ctx: any, shelf: any, places: { [string]: any })
	local Mount = shelf.Mount
	ctx:Global().slides = {}

	local function out(player: any, place: any)
		local session = ctx:Session(player)
		if not session or not session.slide then
			return -- she has left the game
		end
		session.slide = false
		ctx:DirtySession(player, "slide")
		local x, z = Fit.out(place, 0, 9)
		if place.out then
			x, z = place.out[1], place.out[2]
		end
		Mount:Give(player, WHY)
		Mount:Put(player, x, shelf.Height(x, z), z, "hole", place.turn or 0) -- looks at it, so that the eye is outside
	end

	ctx.Net:Handle("Slide", function(player, args)
		local slides, now = ctx:Global().slides, shelf.Now()
		local place, ahead = places[args.from], slides[args.from]
		local to = args.to
		if not to then
			to = ahead and ahead.till > now and ahead.to
		elseif place and not ctx:GetSystem("Story"):Sewn(player, place.land, "run") then
			to = nil
		end
		if not to or not Plan.may(args.from, to) or shelf.Mine(player) or Mount:Busy(player) then
			ctx:Fail("Not just now.")
		elseif not Mount:Near(player, place.x, place.z, Plan.NEAR) then
			ctx:Fail("Go a little closer.")
		elseif shelf.Size(player) > 0 then
			shelf.Oops(player, args.from, "stuck")
			return { fit = "big" }
		end
		Mount:Take(player, WHY)
		if args.to then
			slides[args.from] = { to = to, till = now + Plan.BEHIND }
			ctx:DirtyGlobal("slides", args.from)
		end
		ctx:Session(player).slide = { from = args.from, to = to, at = now }
		ctx:DirtySession(player, "slide")
		Mount:Put(player, place.x, Plan.UNDER, place.z, "hole", place.turn or 0)
		ctx:After(Plan.SECONDS, function()
			out(player, places[to])
		end)
		return { fit = "fits" }
	end)
end

return Slide
