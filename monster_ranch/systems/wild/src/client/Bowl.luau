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
local GOLD = Color3.fromRGB(255, 208, 74)
local NEXT = { [0] = 1, [1] = 3, [3] = 0 }
-- They float over its rim: from the road one sees how many are in it.
local AT = { Vector3.new(0, 6.4, 0), Vector3.new(2.1, 5.9, 1), Vector3.new(-2, 5.9, 1.2) }

function Bowl.start(ctx: any)
	local thing: any, folder: any, stop: (() -> ())?
	local place: CFrame?
	local beads: { BasePart } = {}
	local shown, asking = -1, false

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
		table.clear(beads)
		place, shown = nil, -1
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

	local function build(site: any)
		local Land, Hud = ctx:Get("Land"), ctx:Get("Hud")
		local frame = require(ReplicatedStorage.Systems.Home.Rules).frame(site)
		local at = (frame * CFrame.new(Config.BOWL.x, 0, Config.BOWL.z)).Position
		place = CFrame.new(at.X, Land:Height(at.X, at.Z), at.Z) * frame.Rotation
		folder = Instance.new("Folder")
		folder.Name = "Bowl"
		folder.Parent = Workspace
		thing = ctx.World.Kit:Put(NAME, place, { parent = folder, scale = SCALE })
		for i = 1, 3 do
			local bead = Instance.new("Part")
			bead.Shape = Enum.PartType.Ball
			bead.Material = Enum.Material.Neon
			bead.Color = GOLD
			bead.Size = Vector3.one * 1.5
			bead.Anchored, bead.CanCollide, bead.CanQuery, bead.CanTouch = true, false, false, false
			bead.CastShadow = false
			bead.Transparency = 1
			bead.Parent = folder
			beads[i] = bead
		end
		if Hud then
			stop = Hud:Offer("wild_bowl", {
				icon = "bowl",
				x = at.X,
				z = at.Z,
				up = 5,
				reach = Config.BOWL.reach - 2,
				fn = press,
				new = lights() == 0,
			})
		end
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
		for i, bead in beads do
			local on = i <= count
			bead.Transparency = if on then 0 else 1
			if on then
				bead.CFrame = place * CFrame.new(AT[i] + Vector3.new(0, 0.3 * math.sin(now * 2 + i * 2), 0))
			end
		end
		if shown >= 0 and count > shown then
			ctx.Stage.Sound:Play("pop", { volume = 0.5 })
		end
		shown = count
	end, { hz = 20, name = "bowlLights" })

	ctx.Bin:Add(clear)
end

return Bowl
