--!strict
--[[
	Away: an awakening that is told in a painted room (Build/Room) happens far above the world, where no tree and no fence can
	stand in the room. Her place, and with it the game, stays where it is; only the pictures are up there.

		Away.go(s)            from the row that closes the room
		Away.home(s)          back: from the row that opens it. It cuts to a camera before her in the world; the awakening gives
		                      that one back at its end, or the picture would fall 1400 studs. So no s:Camera(nil) after it
		Away.at(hero) -> CFrame         where the room stands, and her feet, as long as she does not walk in it
		Away.walk(hero, x, up, z, turn?)   she walks: her place in the room, as the cameras count; turn 0 = looks at us, 90 = to
		                                the right of the picture
		Away.spot(ground, x, up, z) -> Vector3      a place in the room, as the cameras count
		Away.title(s, seconds, up?)     the name, down there where she stands
		Away.camera(s, name, fn)           fn(t, hero, feet) -> from, at, lens in studs before her feet: x to her left as she looks at
		                                us (right in the picture), y up, z nearer to us. Then s:Camera(name)
]]

type Any = any
local Away = {}
local UP = CFrame.new(0, 1400, 0)

function Away.at(hero: Any): CFrame
	return if hero.Shift then hero:Feet() * UP else hero:Feet()
end

function Away.walk(hero: Any, x: number, up: number, z: number, turn: number?)
	hero.Shift = UP * CFrame.new(-x, up, -z) * CFrame.Angles(0, -math.rad(turn or 0), 0)
end

function Away.spot(ground: CFrame, x: number, up: number, z: number): Vector3
	return ground * Vector3.new(-x, up, -z)
end

function Away.go(s: Any)
	if s._film then
		s.hero.Shift = UP
	end
end

local function home(t: number): (Vector3, Vector3, number)
	return Vector3.new(0.4 - 0.3 * t, 3.7, 11.4 + 0.5 * t), Vector3.new(0, 3.1, 0), 48
end

function Away.home(s: Any)
	s.hero.Shift = nil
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
	if title and typeof(title.gui) == "Instance" and title.gui:IsA("BasePart") then
		title.gui.CFrame = Away.at(s.hero) * CFrame.new(0, up or 0, 0)
	end
end

return Away
