--[[
	Bowl: the bowl of stone beside the gate of my home. Press it: one light in, three lights in, out again. The lights lie in it and
	breathe; who sits in it in the end is one of the herds (server/Bowl).

		Bowl.start(ctx)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Config = require(ReplicatedStorage.Systems.Wild.Config)

local Bowl = {}

local NAME = "toon/decor_bowl"
local SCALE = 1.7
local SIZE = 1.5 -- a light, across
local WAY = "puddle"
local NEXT = { [0] = 1, [1] = 3, [3] = 0 }
-- They float over its rim: from the road one sees how many are in it.
local AT = { Vector3.new(0, 6.4, 0), Vector3.new(2.1, 5.9, 1), Vector3.new(-2, 5.9, 1.2) }

function Bowl.start(ctx: any)
	local thing: any, folder: any, stop: (() -> ())?
	local place: CFrame?
	local beads: { [number]: any } = {} -- THE LIGHT, from big
	local moment: any -- { at }: it waves, and the lights go into it
	local shown, asking = -1, false
	local taken = false -- somebody sits in it: nothing to press

	local function clear()
		if stop then
			stop()
			stop = nil
		end
		if thing then
			ctx.World.Kit:Drop(thing)
			thing = nil
		end
		if folder then
			folder:Destroy()
			folder = nil
		end
		for _, bead in beads do
			bead:Stop()
		end
		table.clear(beads)
		place, shown, moment = nil, -1, nil
	end

	local function lights(): number
		local bowl = ctx.Store:Get("profile.Wild.bowl")
		return if bowl then bowl.lights else 0
	end

	local function press()
		if asking then
			return
		end
		asking = true
		local want = NEXT[lights()] or 0
		if want > (ctx.Store:Get("session.Big.pool") or 1) then
			want = 0
		end
		local ok, why = ctx.Net:Request("Bowl", { lights = want })
		asking = false
		local Hud = ctx:Get("Hud")
		if not ok and Hud and type(why) == "string" then
			Hud:Toast({ Text = why, Icon = "bowl" })
		end
	end

	local function offer()
		local Hud = ctx:Get("Hud")
		if Hud and place and not taken then
			stop = Hud:Offer("wild_bowl", {
				icon = "bowl",
				x = place.X,
				z = place.Z,
				up = 5,
				reach = Config.BOWL.reach - 2,
				fn = press,
				new = lights() == 0,
			})
		end
	end

	local function build(site: any)
		local Land = ctx:Get("Land")
		local frame = require(ReplicatedStorage.Systems.Home.Rules).frame(site)
		local at = (frame * CFrame.new(Config.BOWL.x, 0, Config.BOWL.z)).Position
		place = CFrame.new(at.X, Land:Height(at.X, at.Z), at.Z) * frame.Rotation
		folder = Instance.new("Folder")
		folder.Name = "Bowl"
		folder.Parent = Workspace
		thing = ctx.World.Kit:Put(NAME, place, { parent = folder, scale = SCALE })
		offer()
	end

	ctx:OnStep(function()
		local Home = ctx:Get("Home")
		local site = Home and ctx:Get("Land") and ctx.Store:Get("profile.Wild.gate") and Home:Mine() or nil
		if site and not place then
			build(site)
		elseif not site and place then
			clear()
		end
	end, { hz = 1, name = "bowl" })

	ctx:OnStep(function()
		if not place then
			return
		end
		local now, count = ctx:Now(), lights()
		-- Who sits in it waves as soon as she is there: that is when the lights go into it, one after the other.
		local sitter, sits = nil, false
		for _, row in ctx:Get("Wild"):Near(place.Position, 12) do
			sitter = sitter or row.way == WAY and row.act == "wave" and row
			sits = sits or row.way == WAY
		end
		if sits ~= taken then
			taken = sits
			if stop then
				stop()
				stop = nil
			end
			offer()
		end
		moment = if sitter then moment or { at = now } else nil
		for i = 1, 3 do
			local bead, share, at = beads[i], if i <= count then 1 else 0, place * AT[i]
			at += Vector3.new(0, 0.3 * math.sin(now * 2 + i * 2), 0)
			local flight = if moment then (now - moment.at - 0.7 * i) / 0.6 else 0
			if flight > 0 then
				local k = math.min(1, flight)
				local heart = Vector3.new(sitter.x, sitter.y + 0.45 * sitter.studs, sitter.z)
				at = at:Lerp(heart, k * k) + Vector3.new(0, 3 * k * (1 - k) * 4, 0)
				share = if k < 1 then share else 0
				if k == 1 and share == 0 and i <= count and not moment[i] then
					moment[i] = true
					ctx.Stage.Sound:Play("pop", { volume = 0.6 })
				end
			end
			if share > 0 and not bead then
				bead = ctx:Get("Big"):Glow(SIZE)
				beads[i] = bead
			elseif share == 0 and bead then
				bead:Stop()
				beads[i], bead = nil, nil
			end
			if bead then
				bead:Tail(flight > 0)
				bead:Put(at, SIZE)
				bead:Show(1)
			end
		end
		if shown >= 0 and count > shown then
			ctx.Stage.Sound:Play("pop", { volume = 0.5 })
		end
		shown = count
	end, { name = "bowlLights" })

	ctx.Bin:Add(clear)
end

return Bowl
