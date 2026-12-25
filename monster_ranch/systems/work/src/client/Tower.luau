--[[
	Tower, client: what one does and sees with what the call tower makes (server/Tower.luau, shared/Tower.luau).

	  shell       at the washing line, riding: a moon over her. Tapped, three pictures stand below; one of them tapped, the monster
	              holds it in a thought cloud wherever it runs or works, for everybody
	  fanfares    near a wild one: a note over it. Tapped, they are ready, and when the fight begins her song plays, for everybody
	  dinnerbell  at the great bell in her yard. Friends here hear it, and a mark shows them the way to her gate
	  horn        at the great horn in her yard. Everybody hears it

		local tower = Tower.new(ctx, ranches = fn() -> { { user, yard, crew } }, line = fn() -> my Line | nil)
		tower:Look(at)      four times a second      tower:Step(dt)      every frame      tower:Destroy()
]]
local Players = game:GetService("Players")
local replicated = game:GetService("ReplicatedStorage")
local HomeConfig = require(replicated.Systems.Home.Config)
local Config = require(replicated.Systems.Work.Config)
local Rules = require(replicated.Systems.Work.Tower)
local Cloud = require(script.Parent.Cloud)
local Press = require(script.Parent.Press)

local Tower = {}
Tower.__index = Tower

local BELL, HORN = "made_dinnerbell", "made_horn"
local SEEN = 200 -- studs: so far one sees a dream and hears a song
local BEAT = 0.42 -- seconds between two notes
local TUNE = { 1, 1.25, 1.5, 2, 1.5, 2 } -- her fanfare, as pitches of one note

function Tower.new(ctx: any, ranches: () -> { any }, line: () -> any): any
	local self = setmetatable({
		ctx = ctx,
		ranches = ranches,
		line = line,
		clouds = {}, -- [body key] = { wish, critter, cloud }
		songs = {}, -- [u<id>] = { user, next, note }
		armed = 0, -- own clock: until then her fanfares wait for a fight
		mark = nil, -- { off, till }
		clock = 0,
	}, Tower)
	ctx.Net:On("Rung", function(news)
		self:_rung(news)
	end)
	ctx.Net:On("Blown", function(news)
		self:_blown(news.user)
	end)
	return self
end

function Tower:_me(): CFrame?
	local Mount = self.ctx:Get("Mount")
	return Mount and Mount:Place()
end

local function flat(a: Vector3, b: Vector3): number
	return ((a - b) * Vector3.new(1, 0, 1)).Magnitude
end

-- ─── The lullaby shell ───────────────────────────────────────────────────────────────

function Tower:_drop(key: string)
	local one = self.clouds[key]
	self.clouds[key] = nil
	if one then
		one.cloud:Drop()
	end
end

function Tower:_dreams(me: CFrame?)
	local ctx = self.ctx
	local keys, wanted = {}, {}
	for _, row in ctx.Store:Get("global.Work.lullabies") or {} do
		if row and row.key then
			keys[row.key] = row.wish
		end
	end
	if me and next(keys) ~= nil then
		Press.bodies(ctx, self.ranches, keys, function(critter, key)
			if keys[key] and flat(critter.place.Position, me.Position) < SEEN then
				wanted[key] = critter
			end
		end)
	end
	for key, one in table.clone(self.clouds) do
		if not wanted[key] or one.wish ~= keys[key] then
			self:_drop(key)
		end
	end
	for key, critter in wanted do
		local wish = keys[key]
		local recipe = Rules.PICTURES[wish]
		if self.clouds[key] then
			self.clouds[key].critter = critter
		elseif recipe and ctx.World.Kit:Has(recipe) then
			self.clouds[key] = { wish = wish, critter = critter, cloud = Cloud.new(ctx, recipe) }
		end
	end
end

function Tower:_close()
	if self.tray then
		self.tray()
		self.tray = nil
	end
end

-- The three pictures, in the lower middle.
function Tower:_choose()
	local ctx = self.ctx
	local Make, Hud = ctx.UI.Make, ctx:Get("Hud")
	if self.tray or not Hud or not Hud.Put then
		return
	end
	local function back()
		self:_close()
	end
	self.tray = Hud:Put("tray", function()
		local children: { any } = {}
		for n, wish in Config.TOWER.shell.wishes do
			children[n] = Hud.Kit.Button({
				Name = "WorkWish_" .. wish,
				Icon = Rules.ICONS[wish],
				Tone = "main",
				Position = UDim2.fromOffset((n - 1) * 70, 0),
				Do = function()
					self:_close()
					self:_use("shell", wish)
				end,
			})
		end
		return Make("Frame", {
			Name = "WorkWishes",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(196, 58),
			Children = children,
		})
	end, { Back = back })
end

-- ─── The fanfares ────────────────────────────────────────────────────────────────────

function Tower:_songs()
	local all = self.ctx.Store:Get("global.Work.songs") or {}
	for name, row in all do
		if row and not self.songs[name] then
			self.songs[name] = { user = tonumber(string.sub(name, 2)), next = 0, note = 0 }
			if self.songs[name].user == self.ctx.Player.UserId then
				self.armed = 0
			end
		end
	end
	for name in table.clone(self.songs) do
		if not all[name] then
			self.songs[name] = nil
		end
	end
end

function Tower:_play(dt: number)
	local ctx = self.ctx
	local Mount, me = ctx:Get("Mount"), self:_me()
	for _, song in self.songs do
		song.next -= dt
		if song.next > 0 then
			continue
		end
		song.next = BEAT
		song.note += 1
		local body = Mount and Mount:Body(song.user)
		if body and not body.gone and me and flat(body.place.Position, me.Position) < SEEN then
			local at = body.place.Position
			ctx.Stage.Sound:Play(
				"bell",
				{ at = at, pitch = TUNE[(song.note - 1) % #TUNE + 1], volume = 0.45 }
			)
			if song.note % 4 == 1 then
				ctx.Stage.Fx:Burst("stars", at + Vector3.new(0, body.height + 3, 0), { size = 1.2 })
			end
		end
	end
end

-- ─── The bell and the horn ───────────────────────────────────────────────────────────

function Tower:_unmark()
	if self.mark then
		self.mark.off()
		self.mark = nil
	end
end

function Tower:_rung(news: any)
	local other = Players:GetPlayerByUserId(news.user)
	if not other then
		return
	end
	local ctx, Hud = self.ctx, self.ctx:Get("Hud")
	ctx.UI.Toast({ Text = { "%s rings the dinner bell.", other.DisplayName }, Icon = "sound" })
	ctx.Stage.Sound:Play("bell", { volume = 0.8 })
	self:_unmark()
	if Hud and Hud.Mark then
		self.mark = {
			off = Hud:Mark("work_bell", { icon = "sound", x = news.x, z = news.z, when = "now" }),
			till = self.clock + Config.TOWER.bell.seconds,
			x = news.x,
			z = news.z,
		}
	end
end

function Tower:_blown(user: number)
	local ctx = self.ctx
	ctx.Stage.Sound:Play("charge", { pitch = 0.5, volume = 0.8 })
	local other = Players:GetPlayerByUserId(user)
	if other and user ~= ctx.Player.UserId then
		ctx.UI.Toast({ Text = { "%s blows the horn.", other.DisplayName }, Icon = "sound" })
	end
end

-- ─── What could be done here ─────────────────────────────────────────────────────────

-- The great one in my yard, fresh, if she is beside it: where it stands.
function Tower:_great(what: string, recipe: string, size: number, at: Vector3): Vector3?
	if self.ctx.Store:Get("profile.Work." .. what) ~= "fresh" then
		return nil
	end
	for _, one in self.ranches() do
		if one.user == self.ctx.Player.UserId then
			local yard = one.yard
			for slot, spot in yard.want or {} do
				local drawn = spot.recipe == recipe and yard:Drawn(slot) or 0
				if drawn >= size then
					local there = yard:Frame(spot).Position
					local reach = HomeConfig.ROUND[drawn + 1] + Config.TOWER[what].beyond
					if flat(there, at) < reach then
						return there
					end
				end
			end
		end
	end
	return nil
end

-- what, where the picture floats
function Tower:_find(me: CFrame): (string?, (() -> Vector3)?)
	local ctx, at = self.ctx, me.Position
	for _, great in { { "horn", HORN, 3, "horn" }, { "bell", BELL, 2, "dinnerbell" } } do
		local there = self:_great(great[1], great[2], great[3], at)
		if there then
			return great[4], function()
				return there + Vector3.new(0, 11, 0)
			end
		end
	end
	local Mount = ctx:Get("Mount")
	local have = ctx.Store:Get("profile.Work.line") or {}
	local key = Mount:Lead()
	local line = self.line()
	if
		(have.shell or 0) > 0
		and key
		and not (Mount.Afoot and Mount:Afoot())
		and line
		and flat(line:Middle(), at) < Config.LINE.near
	then
		local row = ctx.Store:Get("global.Work.lullabies.u" .. ctx.Player.UserId)
		if not (row and row.key == key) then
			return "shell",
				function()
					local now = self:_me() or me
					return now.Position + Vector3.new(0, 11, 0)
				end
		end
	end
	local Wild, Ring = ctx:Get("Wild"), ctx:Get("Ring")
	if (have.fanfares or 0) > 0 and Wild and self.clock >= self.armed and not (Ring and Ring:Fight()) then
		local wild = Wild:Near(at, Config.TOWER.song.near)[1]
		if wild then
			return "fanfares",
				function()
					local critter = Wild:Body(wild.key)
					if critter and not critter.gone then
						return critter.place.Position + Vector3.new(0, critter.height + 2, 0)
					end
					return Vector3.new(wild.x, at.Y + 8, wild.z)
				end
		end
	end
	return nil, nil
end

local ICON = { shell = "moon", fanfares = "music", dinnerbell = "sound", horn = "sound" }

function Tower:_quiet()
	if self.offer then
		self.offer.stop()
		self.offer = nil
	end
end

function Tower:_use(what: string, key: string?)
	if self.busy then
		return
	end
	self.busy = true
	task.spawn(function()
		local ok, news = self.ctx.Net:Request("Use", { what = what, key = key })
		self.busy = false
		if not ok then
			self.ctx.UI.Toast({ Text = tostring(news), Icon = ICON[what], Kind = "bad" })
			return
		end
		self.ctx.Stage.Buzz("medium")
		if what == "fanfares" then
			self.armed = self.clock + Config.TOWER.song.armed
		end
		local me = self:_me()
		if me then
			self.ctx.Stage.Sound:Play(if what == "horn" then "charge" else "bell", { at = me.Position })
			self.ctx.Stage.Fx:Burst("stars", me.Position + Vector3.new(0, 6, 0), { size = 1.4 })
		end
	end)
end

function Tower:_offers(me: CFrame?)
	local Hud, Mount = self.ctx:Get("Hud"), self.ctx:Get("Mount")
	local what, over = nil, nil
	if me and Hud and Mount and not self.busy and not Mount:Busy() then
		what, over = self:_find(me)
	end
	if self.tray and what ~= "shell" then
		self:_close()
	end
	if self.tray then
		what, over = nil, nil -- the pictures are up: nothing to tap over her
	end
	if (self.offer and self.offer.key) == what then
		return
	end
	self:_quiet()
	if what and over then
		self.offer = {
			key = what,
			stop = self.prompts:Offer(Hud, "work.tower", {
				icon = ICON[what],
				at = over,
				reach = HomeConfig.ROUND[4] + Config.TOWER.horn.beyond,
				order = if what == "fanfares" then 1.2 elseif what == "shell" then 1.4 else 2,
				fn = function()
					if what == "shell" then
						self:_choose()
					else
						self:_use(what)
					end
				end,
			}),
		}
	end
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

function Tower:Look(at: Vector3?)
	local me = self:_me()
	self:_dreams(me)
	self:_songs()
	self:_offers(at and me)
	local mark = self.mark
	-- gone when its time is over, or when she has come to the gate
	if
		mark
		and (
			self.clock >= mark.till
			or me and flat(me.Position, Vector3.new(mark.x, 0, mark.z)) < HomeConfig.NEAR
		)
	then
		self:_unmark()
	end
end

function Tower:Step(dt: number)
	self.clock += dt
	for _, one in self.clouds do
		local critter = one.critter
		if not critter.gone then
			local scale = math.clamp(critter.height / 9, 0.45, 1.6)
			one.cloud:Show(
				critter.place.Position + Vector3.new(0, critter.height + 3.5 * scale, 0),
				scale,
				dt
			)
		end
	end
	if next(self.songs) ~= nil then
		self:_play(dt)
	end
end

function Tower:Destroy()
	self:_quiet()
	self:_close()
	self:_unmark()
	for key in table.clone(self.clouds) do
		self:_drop(key)
	end
	table.clear(self.songs)
end

return Tower
