--!strict
--[[
	Away: an awakening that is told in a painted room (Build/Room) happens far outside the world, where no tree and no fence can
	stand in the room. Her place, and with it the game, stays where it is; only the pictures are out there.

		Away.here(s)          in the row at 0, before anything closes the picture: the awakening has the camera from now on, and
		                      it stays where the game has it, only a little nearer. It needs 0.35 s to take it: whoever takes
		                      it up in the room flies there through 3600 studs
		Away.go(s)            from the row that closes the room
		Away.home(s)          back: from the row that opens it. It cuts to a camera before her in the world; the awakening gives
		                      that one back at its end, or the picture would fly 3600 studs. So no s:Camera(nil) after it
		Away.soft(kit) -> soft; soft:Step(camera, t, { a, { b, c } })      with less motion (Prefs.Motion off) the picture closes
		                                softly before the moment a and opens softly after it, and stays closed from b to c: for
		                                every cut from dark to bright and for whatever fills the picture at the beginning and
		                                at the end. Nothing otherwise. Away.calm(kit) -> boolean
		Away.at(hero) -> CFrame         where the room stands, and her feet, as long as she does not walk in it
		Away.walk(hero, x, up, z, turn?)   she walks: her place in the room, as the cameras count; turn 0 = looks at us, 90 = to
		                                the left of the picture
		Away.spot(ground, x, up, z) -> Vector3      a place in the room, as the cameras count
		Away.gaze(hero, eye, share, up?)   in an awakening she looks at the camera, always. share 1: she looks where her body goes
		                                (0.75: at somebody beside her, and we still see her face); up: degrees higher.
		                                Every step; share nil lets go
		Away.title(s, seconds, up?)     the name, down there where she stands
		Away.camera(s, name, fn)           fn(t, hero, feet) -> from, at, lens in studs before her feet: x to her left as she looks at
		                                us (right in the picture), y up, z nearer to us. Then s:Camera(name)
]]

local Toon = require(script.Parent.Toon)

type Any = any
local Away = {}
-- To the side, not up: over the ranch stands the tower of worlds, a floor every 600 studs (Laws.floorStuds), and whatever can be
-- seen of the world ends 2650 studs from its middle. Low, because what a height means (light, places) is asked of the camera.
local UP = CFrame.new(0, 300, 3600)
Away.UP = UP -- whoever carries her through the room himself: hero.Shift = Away.UP * where she is in it

function Away.at(hero: Any): CFrame
	return if hero.Shift then hero:Feet() * UP else hero:Feet()
end

function Away.walk(hero: Any, x: number, up: number, z: number, turn: number?)
	hero.Shift = UP * CFrame.new(-x, up, -z) * CFrame.Angles(0, -math.rad(turn or 0), 0)
end

-- The neck goes after the camera as far as it can (Hero:LookAt), and what is added to it counts for a third: so this much more.
function Away.gaze(hero: Any, eye: Any, share: number?, up: number?)
	if not share or not eye or not hero.Shift then
		hero.More = nil
		return
	end
	local seen = (hero:Feet() * hero.Shift * CFrame.new(0, 3.4, 0)):PointToObjectSpace(eye.CFrame.Position)
	local side = 0
	if seen.Z < 0.4 * math.sqrt(seen.X * seen.X + seen.Z * seen.Z) then
		side = math.clamp(math.deg(math.atan2(-seen.X, -seen.Z)), -62, 62)
	end
	hero.More = { neck = Vector3.new((up or 0) / 0.35, -side * share / 0.35, 0) }
end

function Away.spot(ground: CFrame, x: number, up: number, z: number): Vector3
	return ground * Vector3.new(-x, up, -z)
end

function Away.here(s: Any)
	local camera = workspace and workspace.CurrentCamera
	if not s._film or not camera then
		return
	end
	local feet = s.hero:Feet()
	local from = feet:PointToObjectSpace(camera.CFrame.Position)
	local lens = camera.FieldOfView or 60
	-- Where the game looks, at the depth where she stands.
	local ahead = camera.CFrame.LookVector
	local far = math.max((feet.Position - camera.CFrame.Position):Dot(ahead), 4)
	local at = feet:PointToObjectSpace(camera.CFrame.Position + ahead * far)
	s.CAMERAS["away.here"] = function(t: number, hero: Any): (Vector3, Vector3, number)
		local now = hero:Feet()
		return now * from:Lerp(at, 0.12 * math.min(t / 0.4, 1)), now * at, lens
	end
	s:Camera("away.here")
end

function Away.go(s: Any)
	if s._film then
		s.hero.Shift = UP
	end
end

-- Who has asked for less motion gets no jump from dark to bright: the picture closes softly before it and opens softly after.
function Away.calm(kit: Any): boolean
	local camera = kit.stage and kit.stage.Camera
	local prefs = camera and camera._prefs
	return prefs ~= nil and not prefs.Motion()
end

local Soft = {}
Soft.__index = Soft

function Away.soft(kit: Any): Any
	if not Away.calm(kit) then
		return setmetatable({}, Soft)
	end
	local thing = Toon.thing(kit, "away.soft", function(w, c)
		local card = Toon.card(w)
		card:Fill({ -9, -6, 9, -6, 9, 6, -9, 6 }, w.Colour.mix(c.ink or 0x1A0E24, 0x120A1C, 0.6))
		return card.shape
	end, { line = 0, tones = false })
	thing.part.Name = "Soft"
	return setmetatable({ thing = thing }, Soft)
end

function Soft:Step(eye: Any, t: number, cuts: { any })
	local thing = self.thing
	if not thing or not eye then
		return
	end
	local much = 0
	for _, cut in cuts do
		local from, to = cut, cut
		if type(cut) == "table" then
			from, to = cut[1], cut[2]
		end
		local own = if t < from
			then math.clamp((t - from + 0.4) / 0.35, 0, 1)
			else 1 - math.clamp((t - to - 0.05) / 0.7, 0, 1)
		much = math.max(much, own)
	end
	if much > 0.01 then
		thing.part.Transparency = 1 - much
		thing:Put(eye.CFrame * CFrame.new(0, 0, -1.2) * CFrame.Angles(0, math.pi, 0))
	else
		thing:Hide()
	end
end

local function home(t: number): (Vector3, Vector3, number)
	return Vector3.new(0.4 - 0.3 * t, 3.7, 11.4 + 0.5 * t), Vector3.new(0, 3.1, 0), 48
end

function Away.home(s: Any)
	s.hero.Shift = nil
	s.hero.More = nil
	Away.camera(s, "away.home", home)
end

function Away.camera(s: Any, name: string, fn: (number, Any) -> (Vector3, Vector3, number))
	if not s.CAMERAS[name] then
		s.CAMERAS[name] = function(t: number, hero: Any): (Vector3, Vector3, number)
			local from, at, lens = fn(t, hero)
			local feet = Away.at(hero)
			-- She looks along -Z.
			return feet * Vector3.new(-from.X, from.Y, -from.Z), feet * Vector3.new(-at.X, at.Y, -at.Z), lens
		end
	end
	s:Camera(name)
end

-- The name stands where the pictures are; up = studs over the floor.
function Away.title(s: Any, seconds: number, up: number?)
	s:Title(seconds)
	local title = s._title
	if title then
		title.up = up or 0 -- tools/measure looks whether it is in the picture
	end
	if title and typeof(title.gui) == "Instance" and title.gui:IsA("BasePart") then
		title.gui.CFrame = Away.at(s.hero) * CFrame.new(0, up or 0, 0)
	end
end

return Away
