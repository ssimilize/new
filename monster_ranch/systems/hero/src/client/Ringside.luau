--[[
	Ringside: she fights along. While Ring shows a fight she stands beside it on the balls of her feet and never takes her eyes off the other
	one; every body my thumb takes she calls with her own, a tie she shoves along; a star she cheers, a hit goes through her; and how it
	ended one sees on her in the same frame, not when the picture is gone already.
	She hears it herself: Big.Tapped (the same frame as the thumb) and what Ring:Show() says of itself. Ring needs to call nothing.

		Ringside.start(ctx, system) -> step(dt)       step: every frame, before the walkers step
]]

local Ringside = {}

local STANCE = "ringside" -- a row of Wear.Poses.ROWS
local HIT, OUCH = { "fistpump", "applaud", "giggle" }, { "startled", "phew", "facepalm" }
local FUNNY = "giggle" -- nobody has won
local EYES = 0.5 -- seconds: so often her eyes are told where the other one is

function Ringside.start(ctx: any, system: any): (number) -> ()
	local seen: any = nil -- the fight she is at
	local its, mine, over = 0, 0, nil :: any
	local eyes, turn = 0, 0

	local function fight(): any
		local Ring = ctx:Get("Ring")
		return Ring and Ring.Show and Ring:Show() or nil
	end
	-- My stars as the picture has them: they go up when the hit has been seen.
	local function hurt(show: any): number
		local me = show.people and show.people[show.uid]
		return me and me.stars or 0
	end
	-- Never the same one twice.
	local function next(list: { string }): string
		turn += 1
		return list[turn % #list + 1]
	end

	ctx.Cue:Subscribe("Big.Tapped", function(size: number)
		local show = fight()
		if not show or show.over then
			return
		elseif show:Nosing() then
			system:Do("shove")
		elseif show:May(size) then
			system:Do("call", { size = size })
		end
	end)

	-- The paw goes up by itself when a fight has lasted too long (Ring does that): whoever sees the owner sees it.
	local calls: { [any]: boolean } = {}
	if ctx.Store then
		ctx.Store:Watch("global.Ring.fights", function()
			local now = ctx.Store:Get("global.Ring.fights") or {}
			for id, row in now do
				if row.help and not calls[id] then
					calls[id] = true
					local user = tonumber(string.match(tostring(row.owner), "%d+"))
					local walker = user and system:Of(user)
					if walker and walker.Hero:Deeds() ~= "help" then
						system:Do("feel", { id = "help" }, user)
					end
				end
			end
			for id in calls do
				if not now[id] then
					calls[id] = nil
				end
			end
		end)
	end

	return function(dt: number)
		local show, walker = fight(), system:Of()
		if not walker then
			return
		end
		walker.Stance = if show then STANCE else nil
		if show ~= seen then
			seen, eyes = show, 0
			if show then
				its, mine, over = show.stars or 0, hurt(show), show.over
			end
		end
		if not show then
			return
		end
		eyes -= dt
		if eyes <= 0 then
			eyes = EYES
			system:Do("notice", {
				at = function()
					return if fight() == show then show:Chest() else nil
				end,
				seconds = EYES * 2,
				much = 0.85,
			})
		end
		local nowIts, nowMine = show.stars or 0, hurt(show)
		if show.over ~= over then
			over = show.over
			if over then
				system:Do(if over == "us" then "won" elseif over == "foe" then "lost" else FUNNY)
			end
		elseif not over then
			-- Both were hit: she feels her own.
			if nowMine > mine then
				system:Do(next(OUCH))
			elseif nowIts > its then
				system:Do(next(HIT))
			end
		end
		its, mine = nowIts, nowMine
	end
end

return Ringside
