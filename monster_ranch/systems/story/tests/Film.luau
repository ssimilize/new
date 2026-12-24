-- The first minute on the player's own machine, for the specs that play it: Film(t).world(cover?) -> w      cover = with the cover
-- of the start over it, as a player has it (boot/first)
--   w.story, w.h, w.p, w.c     w.push(x, z): a thumb that pushes that way
--   w.until_(phase, most, each?) -> seconds, { how long each phase before it was }
local RobloxMock = require("../../../scripts/runtime/RobloxMock")

return function(t)
	local FRAME = 1 / 20
	local function world(cover: boolean?)
		local w = require("./Stage")()
		w.h = t.TestKernel.new(w.options)
		w.p = w.h:Join()
		w.c = t.ClientHarness.new(w.h, w.p, { viewport = t.Roblox.Vector2.new(844, 390), cover = cover })
		w.story = w.c.kernel:Get("Story")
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
				time += FRAME
			end
			return time, long
		end
		return w
	end

	return { world = world, FRAME = FRAME }
end
