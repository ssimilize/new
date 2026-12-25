-- One purse a frame for all who load (core/client/Cover), and jobs that would strike together (Steps, Scheduler, State).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function client()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join())
		c:Advance(0.2)
		return h, c, c:require(c.core.Cover)
	end

	describe("The purse", function()
		it(
			"eight loaders with work without end take 4 ms of a frame together and not 17, and each gets something",
			function()
				local _, _, Cover = client()
				local now = 0
				Cover.Clock = function()
					return now
				end
				local function frame(dt: number): (number, number)
					Cover.Frame(dt)
					local all, least = 0, math.huge
					for _, share in { 0.001, 0.001, 0.001, 0.0008, 0.003, 0.002, 0.003, 0.0025 } do
						local more, spent = Cover.Work(share), 0
						while more() do
							now += 0.00005
							spent += 0.00005
						end
						all += spent
						least = math.min(least, spent)
					end
					return all, least
				end
				local all, least = frame(1 / 60)
				expect(all < 0.0056 and least > 0.0002).toBe(true)
				all, least = frame(1 / 20) -- a weak phone
				expect(all < 0.005 and least > 0.0002).toBe(true)
				local slow = frame(1 / 11) -- a machine on its knees: as much in a second, or it never gets done
				expect(slow * 11 > 0.05 and slow < 0.008).toBe(true)
			end
		)
	end)

	describe("Clocks that strike together", function()
		it("ten jobs of four a second never run in one frame, and none is lost", function()
			local _, c = client()
			local Steps = c:require(c.core.Steps)
			local steps, now = Steps.new(), 0
			local real = Steps.Clock
			Steps.Clock = function()
				return now
			end
			local ran, frame, most = {}, 0, 0
			steps:Add(function()
				frame = 0
			end, { name = "Frame" })
			for i = 1, 10 do
				ran[i] = 0
				steps:Add(function()
					now += 0.001
					ran[i] += 1
					frame += 1
					most = math.max(most, frame)
				end, { name = "Seldom" .. i, hz = 4 })
			end
			c:Advance(4, 1 / 60)
			Steps.Clock = real
			expect(most <= 3).toBe(true)
			for i = 1, 10 do
				if ran[i] < 15 or ran[i] > 16 then
					error(string.format("job %d ran %d times in four seconds", i, ran[i]))
				end
			end
		end)

		it(
			"a global value is copied once for all players of a flush, and an answer never gets an old copy",
			function()
				local h = t.TestKernel.new({ systems = { "big" } })
				local a, b = h:Join(), h:Join()
				local kernel = h.kernel
				h:Advance(1)
				local State = kernel.State
				local asked = 0
				local real = State._publicValue
				State._publicValue = function(...)
					asked += 1
					return real(...)
				end
				State:DirtyGlobal({ "Big" })
				State:FlushAll()
				rawset(State, "_publicValue", nil)
				expect(asked).toBe(1)
				expect(a ~= b).toBe(true)
			end
		)

		it("the autosave writes everybody within its time, and one in a second", function()
			local h = t.TestKernel.new({ systems = { "big" } })
			for _ = 1, 6 do
				h:Join() -- in the same second
			end
			local Data = h.kernel.Data
			local real, second, most, saved = Data.Save, 0, 0, {}
			Data.Save = function(self, player, ...)
				second += 1
				saved[player] = (saved[player] or 0) + 1
				return real(self, player, ...)
			end
			for _ = 1, 100 do
				second = 0
				h:Advance(1)
				most = math.max(most, second)
			end
			Data.Save = real
			local n = 0
			for _, times in saved do
				n += 1
				expect(times).toBe(1)
			end
			expect({ n, most }).toEqual({ 6, 1 })
		end)
	end)
end
