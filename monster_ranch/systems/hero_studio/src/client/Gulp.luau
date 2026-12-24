--[[
	Gulp: the wardrobe that eats what one takes off, with its round stage. It breathes with the beat, blinks and looks at people.
	In the studio (Room) and on the plaza (Show). It is on this phone only when somebody will see it: what is not here yet is
	waited for, and then all of it comes at once with a hop, never plain.

		local gulp = Gulp.new(ctx, home, parent)     home = the middle of the stage; it looks along +z
		gulp:Step(dt, point)                         every frame; point = what it looks at
		gulp:Bite()  gulp:Spit()  gulp:Love()        snaps, throws out, is charmed
		gulp.Late                                    seconds it may still take to come, nil = it is there
		gulp:Destroy()
]]

local BACK = CFrame.new(0, 0, -4.4)
local FRONT = CFrame.Angles(0, math.pi, 0)
local AWAY = CFrame.new(0, -5000, 0)
local PATIENCE = 3 -- seconds; then it is shown as it is
local exp, sin, rad = math.exp, math.sin, math.rad

local Gulp = {}
Gulp.__index = Gulp

Gulp.THINGS = {
	"toon/studio_stage",
	"toon/gulp_tongue",
	"toon/gulp_body",
	"toon/gulp_eaten",
	"toon/gulp_top",
	"toon/gulp_door",
	"toon/gulp_door2",
	"toon/gulp_eye",
	"toon/gulp_lid",
}

-- bare = without its round floor
function Gulp.new(ctx: any, home: CFrame, parent: any, bare: boolean?): any
	local self: any = setmetatable({
		ctx = ctx,
		Home = home,
		time = 0,
		jaw = 0,
		jawTo = 0,
		door = 0,
		doorWay = 0,
		hop = 0,
		hopWay = 0,
		blink = 2,
		things = {},
		names = {},
		Late = PATIENCE,
	}, Gulp)
	local function put(key: string, name: string)
		self.things[key] = ctx.World.Kit:Put(name, AWAY, { parent = parent, shadow = false })
		table.insert(self.names, name)
	end
	if not bare then
		put("stage", "toon/studio_stage")
	end
	put("tongue", "toon/gulp_tongue")
	put("body", "toon/gulp_body")
	put("eaten", "toon/gulp_eaten")
	put("top", "toon/gulp_top")
	put("left", "toon/gulp_door2")
	put("right", "toon/gulp_door")
	for _, side in { "L", "R" } do
		put("eye" .. side, "toon/gulp_eye")
		put("lid" .. side, "toon/gulp_lid")
	end
	return self
end

function Gulp:Bite()
	self.jaw, self.jawTo = 1, 0
	self.bite = self.time
	self.doorWay = 9
end

function Gulp:Spit()
	self.jawTo = 0
	self.jaw = -0.8
	self.hopWay = 9
	self.doorWay = -7
end

function Gulp:Love()
	self.hopWay = 6
	self.love = self.time + 1.6
end

function Gulp:Step(dt: number, look: Vector3)
	if self.Late then
		self.Late -= dt
		if self.Late > 0 and not self.ctx.World.Kit:Expect(self.names) then
			return
		end
		if self.Late < PATIENCE then
			self.hopWay = 9
		end
		self.Late = nil
		if self.things.stage then
			self.things.stage:PivotTo(self.Home)
		end
	end
	self.time += dt
	local things, time = self.things, self.time
	local beat = self.ctx.Stage.Beat()
	local base = self.Home * BACK
	-- It hops on its feet and breathes with the beat.
	self.hopWay += (-self.hop * 90 - self.hopWay * 7) * dt
	self.hop += self.hopWay * dt
	local sway = sin(beat * math.pi) * 1.1
	local body = base
		* CFrame.new(0, math.max(0, self.hop), 0)
		* CFrame.Angles(rad(self.hop * -3), 0, rad(sway))
	things.tongue:PivotTo(base)
	things.body:PivotTo(body)
	things.eaten:PivotTo(body * CFrame.Angles(0, 0, rad(sin(beat * math.pi - 0.6) * 0.5)))
	-- The jaw: a little open, shut when it bites, wide when it spits.
	self.jaw += (self.jawTo - self.jaw) * (1 - exp(-dt * 9))
	local open = 10 - self.jaw * 12 + 1.2 * sin(beat * math.pi * 2)
	local top = body * CFrame.new(0, 9, -2.2) * CFrame.Angles(rad(-open), 0, 0)
	things.top:PivotTo(top)
	self.doorWay += (-self.door * 80 - self.doorWay * 6) * dt
	self.door += self.doorWay * dt
	local wide = 58 + 4 * sin(beat * math.pi + 0.8) - self.door * 34
	things.left:PivotTo(body * CFrame.new(4.55, 5.4, 2.5) * CFrame.Angles(0, rad(wide), 0))
	things.right:PivotTo(body * CFrame.new(-4.55, 5.4, 2.5) * CFrame.Angles(0, rad(-wide), 0))
	if time > self.blink then
		self.shut = time + 0.14
		self.blink = time + 2.2 + (time * 7.3) % 2.4
	end
	local shut = if self.shut and time < self.shut then 1 else 0
	self.gaze = if self.gaze then self.gaze:Lerp(look, 1 - exp(-dt * 7)) else look
	for index, side in { "L", "R" } do
		local way = if index == 1 then -1 else 1
		local place = top * CFrame.new(way * 1.75, 3.2, 2.9)
		local ball = CFrame.lookAt(place.Position, self.gaze, top.UpVector) * FRONT
		things["eye" .. side]:PivotTo(ball)
		local lid = if self.love and time < self.love then 30 else -34
		things["lid" .. side]:PivotTo(place * CFrame.Angles(rad(lid + (62 - lid) * shut), 0, rad(way * -9)))
	end
end

function Gulp:Destroy()
	for _, thing in self.things do
		self.ctx.World.Kit:Drop(thing)
	end
end

return Gulp
