--[[
	Visit: Gulp at home, in the open world. On the first evening, when the first thing stands on the ranch (story step "place"),
	it comes hopping in through the gate, looks at whoever lives here, and stays. Beside it one has the hanger: "Who are you?" the
	first time, the wardrobe ever after. Only on the own ranch, and only while one is near enough to see it. When the ranch walks away on
	a giant it is gone, and stands there again where the ranch lies down.

		local stop = Visit(ctx, own)       own = the client module of HeroStudio
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.HeroStudio.Config)
local Live = require(ReplicatedStorage.Packages.Live)

local Gulp = require(script.Parent.Gulp)

local SEEN, GONE = 170, 210 -- studs
local HOPS, HOP = 5, 0.52 -- how it comes in, and seconds of one hop
local HIGH = 5
local TELL = 0.5

return function(ctx: any, own: any): () -> ()
	local gulp: any, folder: any, offer: any
	local home: CFrame, from: CFrame
	local coming: number? = nil -- seconds it has been hopping
	local landed, clock = 0, 0
	local plot = Vector3.zero -- where the ranch was when it came

	local function spot(): any
		local Home = ReplicatedStorage.Systems:FindFirstChild("Home")
		return Home and (require(Home.Config) :: any).GULP or Config.GULP
	end
	-- Has it been here before? Then it stands there; else it waits for the first thing on the ranch.
	local function invited(): boolean
		local Story = ctx:Get("Story")
		return not own:New() or Story == nil or Story:Did("place")
	end
	local function leave()
		if offer then
			offer()
			offer = nil
		end
		if gulp then
			gulp:Destroy()
			folder:Destroy()
			gulp, folder = nil, nil
		end
	end
	local function talk()
		local Hud = ctx:Get("Hud")
		if offer or not Hud then
			return
		end
		offer = Hud:Offer("wardrobe", {
			icon = "hanger",
			x = home.X,
			y = home.Y,
			z = home.Z,
			up = 6,
			reach = 13,
			order = if own:New() then 6 else 2,
			new = own:New(),
			fn = function()
				if own:New() then
					own:First(function()
						if offer then
							offer()
							offer = nil
							talk()
						end
					end)
				else
					own:Open()
				end
			end,
		})
	end
	local function arrive(yard: any)
		local at = spot()
		local place, middle = yard:Frame({ x = at.x, z = at.z, turn = 0 }).Position, yard.plot.Position
		plot = middle
		-- Its mouth is +z: it looks into the middle of the ranch.
		home = CFrame.lookAt(place, place * 2 - Vector3.new(middle.X, place.Y, middle.Z))
		local gate = yard:Frame({ x = 0, z = 40, turn = 0 }).Position
		from = CFrame.lookAt(gate, gate * 2 - Vector3.new(place.X, gate.Y, place.Z))
		folder = Instance.new("Folder")
		folder.Name = "GulpAtHome"
		folder.Parent = workspace
		coming = if own:New() and not own.Came then 0 else nil
		own.Came = true
		landed = 0
		gulp = Gulp.new(ctx, if coming then from else home, folder, true)
		if not coming then
			talk()
		end
	end

	local function hop(dt: number)
		if not coming or gulp.Late then
			return
		end
		coming += dt
		local n = math.min(HOPS, coming // HOP)
		local u = if n >= HOPS then 1 else (coming / HOP) % 1
		local a, b =
			from.Position:Lerp(home.Position, n / HOPS),
			from.Position:Lerp(home.Position, math.min(1, (n + 1) / HOPS))
		local at = if n >= HOPS
			then home.Position
			else a:Lerp(b, u) + Vector3.new(0, HIGH * 4 * u * (1 - u), 0)
		gulp.Home = (if n >= HOPS - 1 then from.Rotation:Lerp(home.Rotation, u) else from.Rotation) + at
		if n > landed then
			landed = n
			ctx.Stage.Sound:Play("bounce", { at = at })
			ctx.Stage.Fx:Burst("land", CFrame.new(at), { size = 1.2 })
			if
				(ctx.Player.Character and ctx.Player.Character:GetPivot().Position - at or Vector3.zero).Magnitude
				< 60
			then
				ctx.Stage.Buzz("light")
			end
		end
		if n >= HOPS then
			coming = nil
			gulp.Home = home
			gulp:Spit()
			gulp:Love()
			ctx.Stage.Sound:Play("burp", { at = home.Position })
			talk()
		end
	end

	local stopped = ctx:OnStep(function(dt: number)
		clock -= dt
		local body = ctx.Player.Character and ctx.Player.Character.PrimaryPart
		local Home = ctx:Get("Home")
		local yard = Home and Home:Yard()
		if gulp and yard and (yard.walks or (yard.plot.Position - plot).Magnitude > 1) then
			leave()
			coming = nil
		end
		if clock <= 0 then
			clock = TELL
			local far = if yard and body then (yard.plot.Position - body.Position).Magnitude else math.huge
			if gulp and (far > GONE or not yard) then
				leave()
			elseif
				not gulp
				and far < SEEN
				and not yard.walks
				and own.Room == nil
				and Live.Untrack(invited)
			then
				arrive(yard)
			end
		end
		if gulp then
			hop(dt)
			gulp:Step(dt, if body then body.Position + Vector3.new(0, 1.5, 0) else home.Position)
		end
	end, { name = "Visit" })
	return function()
		stopped.Disconnect()
		leave()
	end
end
