--!native
--[[
	Mind: what a hero does when nobody asks anything of her. She looks at what is worth it (a pet that dances, a friend who runs
	by, her companion, whoever sits before the screen), eyes first, then the head, then the chest; when she stands for a while she
	plays a small scene (packages/Wear/Acts) that fits the hour, the weather, who is near and what she holds; and what happens to
	her she answers.

		local mind = Mind.new(hero, { own?, critters?, world? = fn() -> { night, rain, cold, music, clock } })
		mind:Step(dt, place, doing, speed) -> act?      doing = "stand" "walk" "run" ... The act she would like to play now; whoever
		                                                holds her may do something else instead
		mind:Notice(where, seconds, much?)              a place, or a function that gives one, is worth a look for so long.
		                                                much: 0..1, the higher one wins
		mind:React(name)                                something happened: a row of Mind.REACT
		mind:Rides(critter?)                            the monster she sits on: she looks past it, and as far as it is high.
		                                                What happens she then answers with arms, back and head: mind:Answer()
		mind:Sleeps(on)                                 on the back of her monster: she looks at nothing
		mind:Wakes() -> boolean                         something is worth waking up for
		mind:Answer() -> act?                           the act she owes to something that happened; asked for once, it is gone
		mind:Busy()                                     she plays a scene of her own just now
]]

local Workspace = game:GetService("Workspace")

local Packages = game:GetService("ReplicatedStorage").Packages
local Wear = require(Packages.Wear)

type Any = any

local Mind = {}
Mind.__index = Mind

local Acts, seconds = Wear.Poses.Acts, Wear.Poses.seconds
local clamp = math.clamp

-- What happens: act = the scene that shows it (nil: only the face), feel = a row of Wear.Mood.FEEL.
Mind.REACT = {
	gift = { act = "amazed", feel = "gift" },
	won = { act = "victory", feel = "cheer" },
	yes = { act = "fistpump", feel = "cheer" },
	fright = { act = "startled", feel = "fright" },
	laugh = { act = "giggle", feel = "laugh" },
	oops = { act = "facepalm" },
	call = { act = "call" },
	pet = { act = "pat", feel = "love" },
	love = { act = "hug", feel = "love" },
	bravo = { act = "applaud", feel = "cheer" },
	there = { act = "point", feel = "star" },
	thanks = { act = "bow", feel = "proud" },
	phew = { act = "phew" },
	what = { act = "shrug" },
	cold = { act = "shiver" },
	dizzy = { act = "dizzy" },
	star = { feel = "star" },
	awe = { act = "amazed", feel = "star" },
	dared = { act = "bow", feel = "proud" }, -- a wild one bows to her: she bows as well
	missed = { act = "shrug", feel = "laugh" },
	tired = { act = "yawn" }, -- her friends yawn, and it is catching
	wet = { act = "shakeoff", feel = "laugh" },
	drops = { act = "roof" },
	woke = { act = "stretch" }, -- out of a dream, and it was a long one
}

local FIRST, NEXT = 6, 11 -- seconds she stands before the first scene, and between two
local LONG = 50 -- seconds: now she sits down
local GLANCE = 17 -- studs: a pet further away is not looked at
local CLOSE = 5.2
local WORTH = 0.5
local HIGH = 2.6 -- times the height of her monster: so much further she sees from up there

function Mind.new(hero: Any, options: Any?): Any
	local o = options or {}
	return setmetatable({
		hero = hero,
		own = o.own == true,
		critters = o.critters,
		world = o.world,
		chance = Random.new(o.seed),
		stood = 0, -- seconds she has stood
		next = FIRST,
		watch = nil,
		look = 0, -- seconds until she looks at something else
		at = nil,
		last = nil,
		act = nil,
		left = 0,
	}, Mind)
end

function Mind:Notice(where: any, long: number, much: number?)
	local now = self.watch
	if now and now.much > (much or 0.5) then
		return
	end
	self.watch = { where = where, left = long, much = much or 0.5 }
end

function Mind:Rides(critter: Any?)
	self.mount = critter
end

function Mind:Sleeps(on: boolean)
	self.sleeps = on
end

-- Something is going on that is worth waking up for.
function Mind:Wakes(): boolean
	local watch = self.watch
	return self.want ~= nil or watch ~= nil and watch.much >= WORTH
end

function Mind:Answer(): string?
	local act = self.want
	self.want = nil
	return act
end

function Mind:React(name: string)
	local row = Mind.REACT[name]
	if not row then
		return
	end
	if row.feel then
		self.hero:Feel(row.feel)
	end
	if row.act then
		self.want = row.act
	end
end

function Mind:Busy(): boolean
	return self.act ~= nil
end

-- Is it before her? 1 = straight ahead, -1 = behind her.
local function ahead(place: CFrame, spot: Vector3): number
	local way = (spot - place.Position) * Vector3.new(1, 0, 1)
	return if way.Magnitude < 0.1 then 0 else way.Unit:Dot(place.LookVector)
end

local function head(critter: Any): Vector3
	return critter.place.Position + Vector3.new(0, (critter.height or 2) * 0.72, 0)
end

-- The pets around her, those that do something first.
function Mind:_near(place: CFrame): (Any, number, Any)
	local critters = self.critters
	local mount = self.mount
	local reach = GLANCE + (if mount then HIGH * (mount.height or 0) else 0)
	local near = if critters and critters.Near then critters.Near(place.Position, reach) else {}
	local best, score, count, close = nil, 0, #near, nil
	for _, critter in near do
		if critter == mount then
			continue
		end
		local front = ahead(place, critter.place.Position)
		local far = (critter.place.Position - place.Position).Magnitude
		if front < -0.25 then
			continue
		end
		if far < CLOSE and front > 0.7 and (critter.height or 9) < 4.5 then
			close = close or critter
		end
		local worth = (1.4 - far / reach)
			* (0.6 + 0.4 * front)
			* (if critter:Doing() then 1.8 else 1)
			* (if critter == self.last then 0.35 else 1)
			* self.chance:NextNumber(0.6, 1)
		if worth > score then
			best, score = critter, worth
		end
	end
	return best, count, close
end

function Mind:_glance(dt: number, place: CFrame, doing: string, speed: number)
	local watch = self.watch
	if watch then
		watch.left -= dt
		local where = watch.where
		if type(where) == "function" then
			where = where()
		end
		if watch.left > 0 and where then
			self.at = where
			return
		end
		self.watch = nil
	end
	self.look -= dt
	if self.look <= 0 then
		-- Now something, now nothing: nobody stares.
		local pet = nil
		if self.looks then
			self.looks = false
			self.look = self.chance:NextNumber(1.2, if speed > 8 then 5 else 3)
		else
			self.looks = true
			self.look = self.chance:NextNumber(0.8, if speed > 8 then 1.1 else 2.6)
			pet = (self:_near(place))
			self.last = pet or self.last
			if
				self.hero.Friend
				and doing == "stand"
				and self.chance:NextNumber() < (if pet then 0.25 else 0.45)
			then
				pet = "friend"
			elseif not pet and self.own and doing == "stand" and self.stood > 4 then
				pet = "camera"
			end
		end
		self.pet = pet
	end
	local pet = self.pet
	if pet == "camera" then
		local camera = Workspace.CurrentCamera
		self.at = camera and ahead(place, camera.CFrame.Position) > 0.2 and camera.CFrame.Position or nil
	elseif pet == "friend" then
		self.at = if self.hero.Friend then self.hero:Beside() else nil
	elseif pet and pet.place and not pet.gone then
		self.at = head(pet)
	else
		self.at = nil
	end
end

-- One of the scenes that fit, never the same twice.
function Mind:_choose(place: CFrame): string?
	local world = self.world and self.world() or {}
	local _, pets, close = self:_near(place)
	local camera = Workspace.CurrentCamera
	local fits = {
		night = world.night,
		rain = world.rain,
		cold = world.cold,
		music = world.music,
		long = self.stood > LONG,
		pet = pets > 0 and not close,
		close = close ~= nil,
		holds = self.hero.Holds,
		friend = self.hero.Friend,
		own = self.own and camera ~= nil and ahead(place, camera.CFrame.Position) > 0.35,
	}
	local list, sum = {}, 0
	for _, row in Acts.IDLE do
		if (not row.when or fits[row.when]) and row.name ~= self.played then
			sum += row.weight
			table.insert(list, { row.name, sum, row.feel or "" })
		end
	end
	local at = self.chance:NextNumber() * sum
	for _, one in list do
		if at <= one[2] then
			self.close = close
			if one[3] ~= "" then
				self.hero:Feel(one[3])
			end
			return one[1]
		end
	end
	return nil
end

function Mind:Step(dt: number, place: CFrame, doing: string, speed: number): string?
	if doing ~= "stand" then
		self.stood, self.next, self.act = 0, FIRST + self.chance:NextNumber(0, 4), nil
		if not self.mount then
			self.want = nil
		end
	else
		self.stood += dt
	end
	self:_glance(dt, place, doing, speed)
	local act = self.act
	if act then
		self.left -= dt
		if self.left <= 0 then
			self.act, act = nil, nil
		end
	end
	if self.want and doing == "stand" then
		act, self.want = self.want, nil
		self.act, self.left = act, seconds(act) or 2
		self.next = self.stood + self.left + self.chance:NextNumber(5, NEXT)
	elseif not act and doing == "stand" and self.stood > self.next then
		act = self:_choose(place)
		self.next = self.stood + (act and seconds(act) or 0) + self.chance:NextNumber(NEXT * 0.6, NEXT * 1.4)
		if act then
			self.act, self.played, self.left = act, act, seconds(act) or 2
			if act == "hello" then
				self:Notice(function()
					return Workspace.CurrentCamera.CFrame.Position
				end, self.left, 0.6)
			elseif act == "pat" and self.close then
				-- She likes it.
				local pet = self.close
				self:Notice(function()
					return if pet.gone then nil else head(pet)
				end, self.left, 0.6)
				if self.own then
					pet:Do("pet", { seconds = 2 })
				end
			elseif act == "rest" then
				self.stood = 0
				self.next = clamp(self.left, 10, 40) + NEXT
			end
		end
	end
	-- In a scene her head has something else to do, unless somebody is in it.
	self.hero:LookAt(if self.sleeps or act and not self.watch then nil else self.at)
	return act
end

return Mind
