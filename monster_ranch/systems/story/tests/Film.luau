-- The first minute on the player's own machine, for the specs that play it: Film(t).world(cover?) -> w      cover = with the cover
-- of the start over it, as a player has it (boot/first)
--   w.story, w.h, w.p, w.c     w.push(x, z): a thumb that pushes that way
--   w.until_(phase, most, each?) -> seconds, { how long each phase before it was }
--   w.blind -> { ["pull: covered by toon/hill"] = seconds }     how long one saw nothing, and why (core/client/Stage/Guard)
local RobloxMock = require("../../../scripts/runtime/RobloxMock")

return function(t)
	local FRAME = 1 / 20
	local function world(cover: boolean?)
		local w = require("./Stage")()
		w.h = t.TestKernel.new(w.options)
		w.p = w.h:Join()
		w.c = require("./Mine")(
			t.ClientHarness.new(w.h, w.p, { viewport = t.Roblox.Vector2.new(844, 390), cover = cover })
		)
		w.story = w.c.kernel:Get("Story")
		w.blind = {}
		local eyes = require("../../../core/tests/BlindHelp")(w.c)
		eyes.walls("toon")
		local function look()
			local reel, phase = w.story:Reel(), w.story:Film()
			local why = if reel and reel.open and phase then w.c.kernel.Core.Stage.Camera:Blind() else nil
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
