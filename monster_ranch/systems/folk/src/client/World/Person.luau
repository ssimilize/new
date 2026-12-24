--[[
	Person: one of the folk in the land. Walks where the server says he is, sees me coming, waves, and shows with the whole body
	how a ring goes. A champion shows his habit before it happens: that is what one learns him by.

		local person = Person.new(ctx, who, row)       row of shared/Cast
		person:Goal(x, z, dx, dz)                      where he should be, and where he looks when he does not look at me
		person:Load(on)                                a sack on his back: only when there is one for me today
		person:Say(text)                               a bubble for three seconds
		person:Fight(row | nil, stand)                 my ring with him (Ring:Fight) and its stand: he goes behind his monsters
		person:Won(on, draw?)                          how it ended for me: he laughs, or hops and wants once more; draw: he laughs with me
		person:Greeted()                               I have asked him
		person:Knows(fn)                               fn() -> text | nil: what he has to say to me as he sees me come
		person:Turn(n | nil)                           the rule of the week for the cups: a champion wears its picture (Looks: pin)
		person:At() -> Vector3                         person:Step(dt, me)   person:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Folk.Config)
local Looks = require(ReplicatedStorage.Systems.Folk.Looks)
local Turns = require(ReplicatedStorage.Systems.Folk.Turns)

local Body = require(script.Parent.Body)
local Me = require(script.Parent.Me)

type Any = any

local Person = {}
Person.__index = Person

local FLAT = Vector3.new(1, 0, 1)
local RUN = 24 -- studs a second, when he is late
local LEAP = 140 -- farther than that he is simply there
local WARN = 0.5 -- of a beat: so long before the change a champion gives himself away
local exp, atan2 = math.exp, math.atan2

function Person.new(ctx: Any, who: string, row: Any): Any
	local folder = Instance.new("Folder")
	folder.Name = "Folk_" .. who
	folder.Parent = workspace
	local self = setmetatable({
		Who = who,
		Row = row,
		Look = Looks[who],
		_ctx = ctx,
		_folder = folder,
		_body = Body.new(ctx, folder, Looks[who]),
		_at = nil,
		_goal = Vector3.zero,
		_way = Vector3.new(0, 0, -1),
		_yaw = 0,
		_seen = false,
		_mood = nil, -- { name, seconds }
		_told = {},
	}, Person) :: Any
	-- Something for sounds and bubbles to hang on.
	local host = Instance.new("Part")
	host.Name = "Host"
	host.Size = Vector3.one
	host.Transparency = 1
	host.Anchored, host.CanCollide, host.CanQuery, host.CanTouch = true, false, false, false
	host.Parent = folder
	self.Host = host
	return self
end

function Person:At(): Vector3
	return self._at or self._goal
end

function Person:Goal(x: number, z: number, dx: number, dz: number)
	self._goal = Vector3.new(x, 0, z)
	if dx * dx + dz * dz > 0.01 then
		self._way = Vector3.new(dx, 0, dz).Unit
	end
end

function Person:Knows(fn: () -> string?)
	self._word = fn
end

function Person:Turn(n: number?)
	self._body:Pin(if n then Turns.patch(n) else nil)
end

function Person:Load(on: boolean)
	if on ~= self._load then
		self._load = on
		self._body:Carry(if on then 1 else nil)
		if on then
			self._body:Knot(1)
		end
	end
end

function Person:_feel(mood: string, seconds: number)
	self._mood = { name = mood, left = seconds }
end

function Person:Say(text: string)
	local ctx = self._ctx
	if self._bubble then
		self._bubble()
	end
	local UI = ctx.UI
	local mine
	mine = UI.Mount(nil, function()
		return UI.Bubble({
			At = self.Host,
			Up = 1.4,
			Size = Vector2.new(math.clamp(28 + #text * 8.4, 90, 236), 40),
			Children = {
				UI.Text({ Text = text, Style = "body", On = "dark", Size = UDim2.fromScale(1, 1) }),
			},
		})
	end)
	self._bubble, self._until = mine, 3
end

function Person:Greeted()
	self:_feel("bow", 0.9)
	self._ctx.Stage.Sound:Play("giggle", { at = self.Host, pitch = 1.2 })
	self:Say(self.Row.say.hello)
end

function Person:Fight(row: Any, stand: Any)
	if not row and self._fight then
		self._told, self._beat, self._stars = {}, nil, 0
	end
	self._fight, self._stand = row, stand
end

-- again = a champion who has already paid this week.
function Person:Won(won: boolean, draw: boolean?, again: boolean?)
	local ctx, body = self._ctx, self._body
	if won or draw then
		-- He is so ticklish that he has to sit down.
		self:_feel("laugh", 4.5)
		self:Say(if again then "Come again on Saturday!" else self.Row.say.lost)
		ctx.Stage.Sound:Play("giggle", { at = self.Host })
		ctx.Stage.Fx:Burst("feathers", self.Host, { size = 1 })
	else
		self:_feel("cheer", 2.6)
		self:Say(self.Row.say.won)
		body:Hop(2.2)
	end
end

-- What comes next, told by the body. `row.beat` runs; the foe's next change is at row.at.
function Person:_tell(now: number): string?
	local row, tell = self._fight, self.Row.tell
	if not row or not tell or row.over then
		return nil
	end
	local beat = row.beat or 0
	local left = (row.at or now) - now
	local long = math.max(0.8, (row.ends or now) - (row.at or now))
	if left < -0.25 or left > long * WARN + 0.6 then
		return nil
	end
	if tell == "duck" and beat % 2 == 0 then
		return "duck"
	elseif tell == "whistle" and beat % 3 == 0 then
		if not self._told[beat] then
			self._told[beat] = true
			self._ctx.Stage.Sound:Play("squeak", { at = self.Host, pitch = 1.9 })
			self._ctx.Stage.Fx:Burst("steam", self._body:Head().Position, { size = 0.6 })
		end
		return "puff"
	elseif tell == "chairs" then
		return "point"
	elseif tell == "pairs" then
		return if beat % 3 == 0 then "point" else nil -- now comes the other sock
	end
	-- All stars he has got so far, whoever of his wears them.
	local foe, stars = row.foe, 0
	for _, one in foe and foe.team or {} do
		stars += one.stars or 0
	end
	if beat ~= self._beat then
		self._beat, self._hurt, self._stars = beat, stars > (self._stars or 0), stars
	end
	if tell == "brave" then
		return ({ "duck", "calm", "puff" })[math.min(stars, 2) + 1]
	elseif tell == "ring" then
		return if stars < 2 then "puff" else "duck"
	elseif tell == "wobble" then
		return if self._hurt then "duck" else nil
	elseif tell == "arms" then
		return if self._hurt then "sulk" else "hug"
	elseif tell == "juggle" then
		return if stars % 2 == 0 then "juggle" else "elggug"
	end
	return nil
end

function Person:Step(dt: number, me: Vector3?)
	local ctx, body = self._ctx, self._body
	local now = ctx:Now()
	local goal, way, mood = self._goal, self._way, "calm"
	local fight = self._fight
	if fight and self._stand then
		-- Behind his monsters, a little to the side, so that both are to be seen.
		local seat = self._stand:World(Vector3.new(17, 0, -46))
		local lens = self._stand:World(Vector3.new(0, 0, 0))
		goal = seat * FLAT
		way = (lens - seat) * FLAT
		way = if way.Magnitude > 0.1 then way.Unit else self._way
	end
	local was = self._at or goal
	local gap = (goal - was) * FLAT
	local far = gap.Magnitude
	local speed = 0
	if far > LEAP or not self._at then
		self._at = goal
		if self._shown then
			ctx.Stage.Fx:Burst("poof", self.Host, { size = 1 })
		end
	elseif far > 0.05 then
		speed =
			math.min(far / math.max(dt, 1e-3), if far > 3 then RUN else math.max(Config.PACE * 1.15, far * 4))
		self._at = was + gap.Unit * math.min(far, speed * dt)
		if far > 1.5 then
			way = gap.Unit
		end
	end
	self._shown = true

	-- He has seen me: first the eyes, then the whole little man.
	local at = self._at
	local near = me and ((me - at) * FLAT).Magnitude or math.huge
	local still = far < 0.2
	if me and near < Config.SEES then
		body:Look(me + Vector3.new(0, 3, 0))
		if not self._seen then
			self._seen = true
			self:_feel(if self._load then "point" else "wave", 1.8)
			body:Hop(1)
			local word = not fight and self._word and self._word()
			if word then
				self:Say(word)
			end
			ctx.Stage.Sound:Play("asks", { at = self.Host, pitch = 1.35, volume = 0.7 })
		end
		if still and not fight then
			way = ((me - at) * FLAT).Unit
		end
	else
		body:Look(nil)
		self._seen = near < Config.SEES * 1.6 and self._seen
	end

	if self._mood then
		self._mood.left -= dt
		mood = self._mood.name
		if self._mood.left <= 0 then
			self._mood = nil
		end
	end
	local tell = self:_tell(now)
	if tell then
		mood = tell
	elseif fight and not self._mood then
		-- How it stands is to be read from him.
		local foe = fight.foe
		local lost = foe and foe.team and foe.max and foe.stars and foe.stars >= foe.max - 1
		mood = if lost then "sulk" else "calm"
	end
	body:Mood(mood)

	local want = atan2(-way.X, -way.Z)
	local turn = (want - self._yaw + math.pi) % (2 * math.pi) - math.pi
	self._yaw += turn * (1 - exp(-dt * 9))
	local floor = Me.floor(ctx, at.X, at.Z)
	self._floor = if self._floor then self._floor + (floor - self._floor) * (1 - exp(-dt * 12)) else floor
	-- Bean walks in circles around the chair he wants.
	local place = CFrame.new(at.X, self._floor, at.Z) * CFrame.Angles(0, self._yaw, 0)
	if tell == "point" and self.Row.tell == "chairs" then
		local a = now * 3
		place = place * CFrame.new(math.cos(a) * 1.4, 0, math.sin(a) * 1.4)
		speed = 5
	end
	body:Go(speed)
	body:Place(place)
	body:Wriggle(if self._load then 0.35 + 0.4 * math.max(0, math.sin(now * 1.1)) else 0)
	body:Step(dt)
	self.Host.CFrame = CFrame.new(at.X, self._floor + self.Look.tall, at.Z)

	if self._bubble then
		self._until -= dt
		if self._until <= 0 then
			self._bubble()
			self._bubble = nil
		end
	end
end

function Person:Sack(): CFrame
	return self._body:Sack()
end

function Person:Destroy()
	if self._bubble then
		self._bubble()
	end
	self._body:Destroy()
	self._folder:Destroy()
end

return Person
