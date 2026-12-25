--[[
	Pals, client: friends on Roblox who are here. Where each of them is, so that a lantern can hang there, and what they say to each other from far
	away: a card with her face that says "Come", "Yes" or "I am here". One tap on the face, E or Y goes to her. (server/Pals has the rules.)

		pals.Where(user) -> Vector3 | nil, why      nil: not a friend, not here, or on no map; why: nobody can go there now ("dream", "gate" ...)
		pals.List() -> { { user, uid, why } }       in the same order every time
		pals.Face{ User, Side, Friend, ... } -> gui      a round picture; more: properties of the ImageLabel
		pals.Go(user)      pals.Call()              the same as the wave: "come!"
		pals.Open() -> boolean                      is there a card that can be tapped?      pals.Press() -> boolean
		pals.step(dt, busy)                         busy: something else has the screen; then a card waits

	A wave of mine (Hero.Felt "wave") calls all friends who are too far away to see it; when I have been called, my "cheer" says yes.
	Over her ranch hangs her face for a while when she begins to play, and over a friend who is far away a small one.
	Nobody who has "Nobody" in the settings (who may ask) is called.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Hud.Pals) :: any

local GOLD, DARK = Color3.fromRGB(255, 200, 60), Color3.fromRGB(58, 36, 60)
local CREAM = Color3.fromRGB(255, 244, 224)
local CENTRE, V2 = Vector2.new(0.5, 0.5), Vector2.new

local WORDS: { [string]: string } = {
	come = "Come",
	yes = "Yes",
	here = "I am here",
	came = "I am here",
}
local STAYS: { [string]: number } = { come = 15, came = 9, here = 3.5, yes = 3.5 } -- seconds on the glass
local OLD: { [string]: number } = { come = Config.CALL.lives, came = 240, here = 25, yes = 25 } -- so long it waits for the screen
local HIGH, FACE = 62, 54
local PAUSE = 0.35
local OVER = 34 -- seconds her face hangs over her ranch
local LEAP = 160 -- studs: she has been put somewhere else, no lantern flies so fast
local SIGN = 70 -- studs: nearer than this she herself is large enough

return function(env: any): any
	local Make, Motion, Kit, Env, ctx = env.Make, env.Motion, env.Kit, env.Env, env.ctx
	local Pals = {}
	local places: { [string]: Vector3 } = {} -- where her lantern hangs now
	local waiting: { any } = {}
	local now: any = nil
	local called: { [number]: number } = {} -- [who has called me] = when
	local signs: { [string]: any } = {} -- her face in the world: { gui, part, destroy }
	local yards: { [number]: { at: Vector3, till: number } } = {} -- [user] = her ranch, just after she has come

	local function rows(): { [string]: any }
		return ctx.Store:Get("session.Hud.pals") or {}
	end

	-- ─── Where she is ────────────────────────────────────────────────────────────────

	local function body(user: number): Vector3?
		local player = Players:GetPlayerByUserId(user)
		local character = player and player.Character
		local root = character and character.PrimaryPart
		return root and root.Position
	end

	-- The server knows it always; her body, when it is here, knows it better.
	local function where(uid: string, dt: number)
		local row = rows()[uid]
		if not row or row.why == "dream" then
			places[uid] = nil
			return
		end
		local goal = Vector3.new(row.x, row.y, row.z)
		local real = body(tonumber(string.sub(uid, 2)) :: number)
		if real and ((real - goal) * Vector3.new(1, 0, 1)).Magnitude < LEAP then
			places[uid] = real
			return
		end
		local was = places[uid]
		places[uid] = if was and (was - goal).Magnitude < LEAP
			then was:Lerp(goal, 1 - math.exp(-dt * 1.6))
			else goal
	end

	function Pals.Where(user: number): (Vector3?, any)
		local uid = "u" .. user
		local row = rows()[uid]
		if not row then
			return nil, nil
		end
		local real = places[uid] and body(user) -- in this very frame: the lantern hangs on her
		if real and ((real - places[uid]) * Vector3.new(1, 0, 1)).Magnitude < LEAP then
			return real, row.why
		end
		return places[uid] or if row.why == "dream" then nil else Vector3.new(row.x, row.y, row.z), row.why
	end

	function Pals.List(): { any }
		local list = {}
		for uid, row in rows() do
			table.insert(
				list,
				{ user = tonumber(string.sub(uid, 2)), uid = uid, why = row.why, x = row.x, z = row.z }
			)
		end
		table.sort(list, function(a, b)
			return a.user < b.user
		end)
		return list
	end

	-- ─── Her face ────────────────────────────────────────────────────────────────────

	function Pals.Face(props: any): any
		local side = props.Side
		local make = {
			Name = "Face",
			Image = "rbxthumb://type=AvatarHeadShot&id=" .. props.User .. "&w=100&h=100",
			BackgroundColor3 = CREAM,
			AnchorPoint = CENTRE,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(side, side),
			Children = {
				Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
				Make("UIStroke", {
					Thickness = if side < 30 then 1.5 else 3,
					Color = if props.Friend then GOLD else DARK,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				}),
				props.Children,
			},
		}
		for key, value in props do
			if
				key ~= "User"
				and key ~= "Side"
				and key ~= "Friend"
				and key ~= "Children"
				and key ~= "Class"
			then
				make[key] = value
			end
		end
		return Make(props.Class or "ImageLabel", make)
	end

	-- ─── To her, and to me ───────────────────────────────────────────────────────────

	function Pals.Go(user: number)
		task.spawn(function()
			local ok, why = ctx.Net:Request("Go", { user = user })
			if ok then
				called[user] = nil
				Env.sound("unlock")
			elseif type(why) == "string" and why ~= "TooFast" then
				env.toast({ Text = why, Icon = "friends" })
			end
		end)
	end

	local function yes(user: number)
		called[user] = nil
		task.spawn(function()
			ctx.Net:Request("Yes", { user = user })
		end)
	end

	local function call()
		if next(rows()) == nil then
			return
		end
		task.spawn(function()
			local ok, said = ctx.Net:Request("Call", {})
			if ok and type(said) == "table" and #said.users > 0 then
				env.toast({ Text = "Your friend hears you!", Icon = "hand" })
			end
		end)
	end

	function Pals.Call()
		local Hero = ctx:Get("Hero")
		if not (Hero and Hero.Feel and Hero:Feel("wave")) then
			call() -- no hero to wave with
		end
	end

	-- ─── The card ────────────────────────────────────────────────────────────────────

	local function close(one: any)
		if not one.goes then
			one.goes = PAUSE
			one.spring:To(-0.1)
		end
	end

	local function show(one: any)
		now = one
		one.left = STAYS[one.kind]
		local taps = one.kind == "come" or one.kind == "came"
		local function go()
			if taps and not one.done then
				one.done = true
				close(one)
				Pals.Go(one.user)
			end
		end
		one.go = if taps then go else nil
		env.free(function()
			one.destroy = Make.mount(env.layer(), function()
				local word = Kit.Letters({
					Name = "Word",
					Text = WORDS[one.kind],
					Tall = 17,
					On = "page",
					Align = "left",
					Most = 150,
					ZIndex = 3,
				})
				local wide = word.Size.X.Offset + 40
				local bubble = Kit.Patch({
					Name = "Bubble",
					Tone = "page",
					Round = 14,
					Seed = 3,
					Size = UDim2.fromOffset(wide, 40),
					AnchorPoint = V2(0, 0.5),
					Position = UDim2.new(0, FACE - 2, 0.5, 0),
					ZIndex = 1,
					Children = {
						word,
						taps and Make("TextButton", { -- the word is as good as the face
							Name = "PalWord",
							BackgroundTransparency = 1,
							Text = "",
							Selectable = false,
							Size = UDim2.fromScale(1, 1),
							ZIndex = 4,
							On = { Activated = go },
						}) or nil,
					},
				})
				word.Position = UDim2.new(0, 22, 0.5, 0)
				local star = one.kind == "come"
				local whole = FACE + wide + (if star then 54 else 0)
				local face = Pals.Face({ User = one.user, Side = FACE - 8, Friend = true, ZIndex = 3 })
				one.frame = Make("Frame", {
					Name = "Pal",
					BackgroundTransparency = 1,
					AnchorPoint = V2(0.5, 0),
					Size = UDim2.fromOffset(whole, HIGH),
					ZIndex = 11,
					Children = {
						bubble,
						if taps
							then Kit.Button({
								Name = "PalGo",
								Tone = "main",
								Size = FACE,
								Wants = true,
								AnchorPoint = CENTRE,
								Position = UDim2.new(0, FACE / 2, 0.5, 0),
								ZIndex = 4,
								Children = { face },
								Do = go,
							})
							else Make("Frame", {
								Name = "Her",
								BackgroundTransparency = 1,
								AnchorPoint = CENTRE,
								Position = UDim2.new(0, FACE / 2, 0.5, 0),
								Size = UDim2.fromOffset(FACE, FACE),
								ZIndex = 4,
								Children = { face },
							}),
						taps and function()
							if not (Env.Pad() or env.typing()) then
								return nil
							end
							return Kit.Label({
								Name = "Key",
								Text = if Env.Pad() then "Y" else env.letter(),
								Raw = true,
								Tall = 10,
								AnchorPoint = CENTRE,
								Position = UDim2.new(0, 6, 1, -6),
								ZIndex = 8,
							})
						end or nil,
						star and Kit.Button({ -- "yes, in a moment": she jumps for joy, and the other one sees it
							Name = "PalYes",
							Icon = "star",
							Tone = "soft",
							Size = 44,
							AnchorPoint = CENTRE,
							Position = UDim2.new(1, -24, 0.5, 0),
							ZIndex = 4,
							Do = function()
								if not one.done then
									one.done = true
									close(one)
									local Hero = ctx:Get("Hero")
									if Hero and Hero.Feel and Hero:Feel("cheer") then
										return -- the cheer says it (below)
									end
									yes(one.user)
								end
							end,
						}) or nil,
					},
				})
				-- In the middle; beside the flags of her team when they hang that far, and below them when there is no room.
				local from, to, low = env.room()
				local middle, y = env.wide() / 2, 8
				if from + 8 + whole > to - 8 then
					y = math.max(y, low + 6)
				else
					middle = math.clamp(middle, from + 8 + whole / 2, to - 8 - whole / 2)
				end
				one.spring = Motion.spring(0, 2.6, 0.55, function(p)
					one.frame.Position = UDim2.fromOffset(middle, -HIGH - 20 + p * (HIGH + 20 + y))
					one.frame.Rotation = (1 - p) * -7
				end)
				return one.frame
			end)
			one.spring:To(1)
			Env.sound(if one.kind == "come" then "asks" else "toast")
			Env.buzz("light")
		end)
	end

	function Pals.Open(): boolean
		return now ~= nil and now.go ~= nil and not now.done and not now.goes
	end

	function Pals.Press(): boolean
		if not Pals.Open() then
			return false
		end
		now.go()
		return true
	end

	local function heard(news: any)
		local kind = news.kind
		if not WORDS[kind] then
			return
		elseif kind == "come" then
			if ctx.Store:Get("profile.Folk.asks") == "none" then
				return
			end
			called[news.user] = os.clock()
		elseif kind == "came" and news.x then
			yards[news.user] = { at = Vector3.new(news.x, 0, news.z), till = math.huge }
		end
		for _, one in { now, table.unpack(waiting) } do
			if one and one.user == news.user and one.kind == kind and not one.goes then
				return
			end
		end
		if #waiting < 4 then
			table.insert(waiting, { user = news.user, kind = kind, t = os.clock() })
		end
	end

	-- ─── Her face in the world ───────────────────────────────────────────────────────

	local function hang(id: string, user: number, side: number, at: Vector3)
		local sign = signs[id]
		if not sign then
			sign = {}
			signs[id] = sign
			local hook = Instance.new("Attachment")
			hook.Name = "Pal"
			hook.Parent = workspace.Terrain
			sign.hook = hook
			sign.destroy = Make.mount(Env.Layer.World, function()
				return Make("BillboardGui", {
					Name = "Pal_" .. user,
					Adornee = hook,
					AlwaysOnTop = true,
					ResetOnSpawn = false,
					LightInfluence = 0,
					Size = UDim2.fromOffset(side + 8, side + 8),
					Children = { Pals.Face({ User = user, Side = side, Friend = true }) },
				})
			end)
		end
		sign.hook.WorldPosition = at
		sign.fresh = true
	end

	local function look(busy: boolean)
		local camera = workspace.CurrentCamera
		local eye = camera and camera.CFrame.Position
		local Land, Mount = ctx:Get("Land"), ctx:Get("Mount")
		if next(signs) == nil and next(rows()) == nil then
			return
		end
		if eye and not busy then
			for _, one in Pals.List() do
				local at = places[one.uid]
				local yard = yards[one.user]
				if yard then
					if yard.till == math.huge then
						yard.till = os.clock() + OVER -- from when I can see it
						if Land and Land.Height then
							yard.at += Vector3.new(0, Land:Height(yard.at.X, yard.at.Z) + 46, 0)
						end
					elseif yard.till < os.clock() then
						yards[one.user] = nil
					end
					hang("yard" .. one.user, one.user, 52, yard.at)
				end
				-- a play has veiled her (a bale in hide and seek): her face over her would give her away
				local veiled = Mount and Mount.Hidden and Mount:Hidden(one.user)
				if at and one.why ~= "dream" and not veiled then
					local far = (eye - at).Magnitude
					if far > SIGN and not yard then
						-- above the lantern, which grows with the way to it (systems/home, Beacons)
						hang(one.uid, one.user, 26, at + Vector3.new(0, 4 + far * 0.075, 0))
					end
				end
			end
		end
		for id, sign in table.clone(signs) do
			if not sign.fresh then
				sign.destroy()
				sign.hook:Destroy()
				signs[id] = nil
			end
			sign.fresh = nil
		end
	end

	-- ─── Life ────────────────────────────────────────────────────────────────────────

	-- 8 times a second.
	function Pals.step(dt: number, busy: boolean)
		if now then
			now.left -= dt
			if busy and not now.goes and not now.done and now.go then -- it had not its time: once more afterwards
				table.insert(waiting, 1, { user = now.user, kind = now.kind, t = now.t })
			end
			if now.kind == "come" and not now.goes then -- she is beside me already, however I came: nothing to tap any more
				local at, mine = places["u" .. now.user], body(ctx.Player.UserId)
				if at and mine and (at - mine).Magnitude < Config.FAR * 0.6 then
					now.done = true
					close(now)
				end
			end
			if now.left <= 0 or busy or not rows()["u" .. now.user] then -- gone, or hidden this moment
				close(now)
			end
			if now.goes then
				now.goes -= dt
				if now.goes <= 0 then
					now.destroy()
					now = nil
				end
			end
		elseif not busy then
			local one = table.remove(waiting, 1)
			-- who has left meanwhile, or whom I do not want to see any more, says nothing
			if one and os.clock() - one.t < OLD[one.kind] and rows()["u" .. one.user] then
				show(one)
			end
		end
	end

	function Pals.start()
		ctx.Net:On("Pal", heard)
		local function felt(user: number, id: string)
			if user ~= ctx.Player.UserId then
				return
			elseif id == "wave" then
				call()
			elseif id == "cheer" then
				for caller, t in table.clone(called) do
					if os.clock() - t < Config.CALL.lives then
						yes(caller)
					end
				end
			end
		end
		if ReplicatedStorage.Systems:FindFirstChild("Hero") then -- the hud also runs by itself (labs/hud)
			ctx.Cue:Subscribe("Hero.Felt", felt)
		end
		ctx:OnStep(function(dt: number)
			for uid in rows() do
				where(uid, dt)
			end
			for uid in places do
				if not rows()[uid] then
					places[uid] = nil
				end
			end
			look(env.busy())
		end, { name = "Pals" })
	end

	return Pals
end
