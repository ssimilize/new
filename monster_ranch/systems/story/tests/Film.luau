-- The first minute on the player's own machine, for the specs that play it: Film(t).world(cover?) -> w      cover = with the cover
-- of the start over it, as a player has it (boot/first)
--   w.story, w.h, w.p, w.c     w.push(x, z): a thumb that pushes that way
--   w.until_(phase, most, each?) -> seconds, { how long each phase before it was }
--   w.blind -> { ["pull: covered by toon/hill"] = seconds }     how long one saw nothing, and why (core/client/Stage/Guard)
local RobloxMock = require("../../../scripts/runtime/RobloxMock")

return function(t)
	local FRAME = 1 / 20
	local Things, Solids = t.Shared("Land", "Things"), t.Shared("Mount", "Solids")
	local all
	local function solids(): any
		if all then
			return all
		end
		all = Solids.new()
		for index, row in Things.of("toon") do
			local shape = Solids.Shape(row.recipe)
			if shape then
				local place, scale = Things.place(row, 1), row.scale or 1
				local _, yaw = place:ToOrientation()
				all:Set(
					"toon" .. index,
					row.recipe,
					place.X,
					place.Y + shape.foot * scale,
					place.Z,
					yaw,
					scale,
					row
				)
			end
		end
		return all
	end
	local function world(cover: boolean?)
		local w = require("./Stage")()
		w.h = t.TestKernel.new(w.options)
		w.p = w.h:Join()
		w.c = t.ClientHarness.new(w.h, w.p, { viewport = t.Roblox.Vector2.new(844, 390), cover = cover })
		w.story = w.c.kernel:Get("Story")
		w.blind = {}
		local Guard = w.c:require(w.c.core.Stage.Guard)
		local Land, camera = w.c.kernel:Get("Land"), w.c.globals.workspace.CurrentCamera
		local scene = {
			height = function(x: number, z: number): number
				return math.max(0, Land:Height(x, z))
			end,
			cast = function(from: any, way: any, far: number, fat: number, fn: any)
				solids():Cast(from, way, far, fat, fn)
			end,
		}
		local function look()
			local reel = w.story:Reel()
			local phase = w.story:Film()
			if not reel or not reel.open or not phase then
				return
			end
			local subject, size, who = reel:_about()
			local why = Guard.blind(
				scene,
				{ subject = subject, size = size, who = who },
				camera.CFrame,
				camera.FieldOfView,
				844 / 390
			)
			if why then
				local what = string.format("%s size %d: %s", phase, reel.size, why)
				w.blind[what] = (w.blind[what] or 0) + FRAME
			end
		end
		function w.push(x: number, z: number)
			local human = w.c.localPlayer.Character:FindFirstChildOfClass("Humanoid")
			RobloxMock.rawSet(human, "MoveDirection", t.Roblox.Vector3.new(x, 0, z))
		end
		-- Until this phase is there; -> seconds, and how long each phase before it was.
		function w.until_(
			phase: string?,
			most: number,
			each: ((string, number) -> ())?
		): (number, { [string]: number })
			local time, long = 0, {}
			while time < most do
				local now = w.story:Film()
				if now == phase then
					break
				end
				long[now or ""] = (long[now or ""] or 0) + FRAME
				if each then
					each(now, time)
				end
				w.c:Advance(FRAME, FRAME)
				look()
				time += FRAME
			end
			return time, long
		end
		return w
	end

	return { world = world, FRAME = FRAME }
end
