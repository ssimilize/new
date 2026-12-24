--[[
	Shop: the tailors in the street. One walks in under the striped roof and sees oneself three times: on three reels of thread stand dolls with
	the own face and the own hair, each in one of his outfits, whole. They wave when one comes near. He is asked, and the fitting begins
	(Screens/Tailor). What one buys one has on when one comes out, and everybody sees it.
	The dolls are only on this screen: everybody sees themselves.
	Chester's shop (Tailors.ById.shop) has a window instead: on six hooks hang pictures of her in what he sells today, and the hand he holds
	up has as many fingers as she may still buy.

		local stop = Shop(ctx, own)       own = the client module of HeroStudio
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage.Systems.HeroStudio
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Wardrobe = require(ReplicatedStorage.Content.Wardrobe)
local Look = require(shared.Look)
local Rows = require(shared.Rows)
local Rules = require(shared.Rules)
local Slots = require(shared.Slots)
local Tailors = require(shared.Tailors)

local Booth = require(script.Parent.Booth)
local Portrait = require(script.Parent.Portrait)

local SEEN, GONE = 260, 300 -- studs: the shop
local NEAR, LEFT = 60, 76 -- the dolls
local HELLO, BYE = 17, 24 -- they wave, and may do so again
local TELL = 0.4
local SINK = -0.25 -- its floor lies in the ground
local HE = CFrame.new(-5.6, 0.3, 4) * CFrame.Angles(0, math.rad(28), 0)
local REEL = 1.7 + 0.3 -- where a doll stands
local STANDS = { Vector3.new(-5.2, 0, -2.4), Vector3.new(0, 0, -5.2), Vector3.new(5.2, 0, -2.4) }
local KEEP = { hair = true } -- hers, whatever the outfit has
local POSES = { "star", "wave", "cheer" }
local FRONT = CFrame.Angles(0, math.pi, 0)
local CARD, POINTS = Vector3.new(3.4, 3.9, 0.12), 46 -- what hangs in the window; points of its picture for a stud

-- She, in all the clothes of a set.
local function dressed(save: any, set: string): any
	local look = Look.copy(Rules.look(save))
	for slot in look.wear do
		if Slots.ById[slot].kind == "wear" and not KEEP[slot] then
			local must = slot == "top" or slot == "bottom" or slot == "shoes"
			if not must then
				look.wear[slot] = nil
			end
		end
	end
	look.wear.aura, look.wear.fabric = nil, nil
	for _, row in Rows.Set[set] or {} do
		if Slots.ById[row.slot].kind == "wear" and not KEEP[row.slot] then
			look.wear[row.slot] = row.id
		end
	end
	return Look.dress(look)
end

return function(ctx: any, own: any): () -> ()
	local Hero = require(ctx.Player.PlayerScripts.Core.Hero)
	local shops: { [string]: any } = {}
	local clock = 0

	local function undress(shop: any)
		for _, doll in shop.dolls or {} do
			doll.hero:Destroy()
			ctx.World.Kit:Drop(doll.reel)
		end
		shop.dolls = nil
		for _, card in shop.window or {} do
			card:Destroy()
		end
		shop.window = nil
	end
	local function close(land: string)
		local shop = shops[land]
		shops[land] = nil
		shop.offer()
		undress(shop)
		shop.booth:Destroy()
		shop.folder:Destroy()
	end
	local function open(land: string, row: any)
		local Land = ctx:Get("Land")
		local at = Vector3.new(row.x, (if Land then Land:Height(row.x, row.z) else 0) + SINK, row.z)
		local place = CFrame.new(at) * CFrame.Angles(0, math.rad(row.turn), 0)
		local folder = Instance.new("Folder")
		folder.Name = "Tailor_" .. land
		folder.Parent = workspace
		local shop: any = {
			place = place,
			folder = folder,
			booth = Booth.new(ctx, place, folder, row, { roof = true, stand = HE }),
			sets = if row.hooks then {} else Wardrobe.ById[row.from or "tailor/" .. land].sets or {},
			row = row,
		}
		local door = place * (row.door or Vector3.new(-2, 0, 5))
		local Hud = ctx:Get("Hud")
		shop.offer = if Hud
			then Hud:Offer("tailor_" .. land, {
				icon = "hanger",
				x = door.X,
				y = door.Y,
				z = door.Z,
				up = 7,
				reach = 12,
				order = 4,
				fn = function()
					own:Tailor(land)
				end,
			})
			else function() end
		shops[land] = shop
	end
	-- What he sells today, on her.
	local function window(shop: any, save: any, offered: { string })
		for _, card in shop.window or {} do
			card:Destroy()
		end
		shop.window = {}
		for i, path in offered do
			local card = Instance.new("Part")
			card.Name = "Card"
			card.Anchored, card.CanCollide, card.CanQuery, card.CanTouch, card.CastShadow =
				true, false, false, false, false
			card.Size, card.Color = CARD, Color3.fromRGB(255, 246, 224)
			card.Material = Enum.Material.SmoothPlastic
			card.CFrame = shop.place * shop.row.hooks[i]
			local glass = Instance.new("SurfaceGui")
			glass.Face = Enum.NormalId.Back
			glass.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			glass.PixelsPerStud = POINTS
			glass.LightInfluence = 0
			glass.Parent = card
			local picture = Instance.new("ViewportFrame")
			picture.Name = path
			picture.BackgroundColor3 = Color3.fromRGB(158, 222, 206)
			picture.Position, picture.Size = UDim2.fromScale(0.06, 0.05), UDim2.fromScale(0.88, 0.9)
			picture.Ambient = Color3.fromRGB(255, 253, 255)
			picture.LightColor = Color3.fromRGB(40, 37, 32)
			picture.Parent = glass
			card.Parent = shop.folder
			shop.window[i] = card
			Portrait.into(picture, Rules.look(save), path)
		end
	end
	local function dress(shop: any)
		local save = ctx.Store:Get("profile.HeroStudio")
		if not save then
			return
		end
		local code = Look.code(Rules.look(save))
		if shop.row.hooks then
			local offered = Rules.offer(save, shop.row.from, Calendar.day(ctx:Now()))
			local all = code .. table.concat(offered, " ")
			if not shop.window or shop.code ~= all then
				shop.code = all
				window(shop, save, offered)
			end
			shop.booth:Count(Rules.hands(save, shop.row.from, ctx:Now()))
			return
		end
		if shop.dolls and shop.code == code then
			return
		end
		shop.code = code
		if shop.dolls then
			for i, doll in shop.dolls do
				doll.hero:Look(dressed(save, shop.sets[i]))
			end
			return
		end
		shop.dolls = {}
		for i, at in STANDS do
			local set = shop.sets[i]
			if set then
				local place = shop.place * CFrame.new(at) * CFrame.Angles(0, math.atan2(-at.X, 14), 0)
				local hero = Hero.New({
					look = dressed(save, set),
					detail = "far",
					parent = shop.folder,
					stage = ctx.Stage,
				})
				hero.Floor = place.Position.Y + REEL
				hero:Place(place * CFrame.new(0, REEL, 0) * FRONT)
				shop.dolls[i] = {
					hero = hero,
					reel = ctx.World.Kit:Put(
						shop.row.things.spool,
						place * CFrame.new(0, 0.3, 0),
						{ parent = shop.folder }
					),
				}
			end
		end
	end

	local stopped = ctx:OnStep(function(dt: number)
		local body = ctx.Player.Character and ctx.Player.Character.PrimaryPart
		local me = body and body.Position
		clock -= dt
		if clock <= 0 then
			clock = TELL
			for land, row in Tailors.ById do
				local shop = shops[land]
				-- While she tries something on, the shop is around her, not in the street.
				local far = if me and own.Room == nil
					then (Vector3.new(me.X - row.x, 0, me.Z - row.z)).Magnitude
					else math.huge
				if shop and far > GONE and own.Room == nil then
					close(land)
				elseif not shop and far < SEEN and Booth.ready(ctx, row) then
					open(land, row)
				elseif shop and far < NEAR then
					dress(shop)
				elseif shop and (shop.dolls or shop.window) and far > LEFT and own.Room == nil then
					undress(shop)
				end
			end
		end
		if own.Room then
			return
		end
		for _, shop in shops do
			local far = if me then (me - shop.place.Position).Magnitude else math.huge
			local eye = if me and far < NEAR then me + Vector3.new(0, 2, 0) else nil
			if far < NEAR then
				shop.booth:Step(dt, eye)
			end
			if far < HELLO and not shop.met then
				shop.met = true
				shop.booth:Mood("wave", 1.8)
				shop.booth:Snip()
				for i, doll in shop.dolls or {} do
					doll.hero:Pose(POSES[i], nil)
					doll.calm = 1.6 + i * 0.3
				end
			elseif far > BYE then
				shop.met = false
			end
			for _, doll in shop.dolls or {} do
				if doll.calm then
					doll.calm -= dt
					if doll.calm <= 0 then
						doll.calm = nil
						doll.hero:Pose("stand")
					end
				end
				doll.hero:LookAt(eye)
				doll.hero:Step(dt)
			end
		end
	end, { name = "Shop" })
	return function()
		stopped.Disconnect()
		for land in shops do
			close(land)
		end
	end
end
