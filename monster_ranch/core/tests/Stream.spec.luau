-- ctx.Net:Stream: buffers many times a second over the unreliable remote, and the meter that weighs all that leaves a server.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local TestKernel, ClientHarness = t.TestKernel, t.ClientHarness

	local function boot(network)
		local h = TestKernel.new({ fixtures = "core/tests/fixtures", systems = { "fixture_counter" } })
		local p = h:Join()
		local c = ClientHarness.new(h, p, { network = network })
		local heard = {}
		c.kernel.Net:On("FixtureCounter.Moved", function(data, at)
			table.insert(heard, { data = data, at = at })
		end)
		return h, p, c, heard
	end

	local function rows(count: number, size: number): buffer
		local data = buffer.create(count * size)
		for i = 0, count - 1 do
			buffer.writeu16(data, i * size, i + 1)
		end
		return data
	end

	describe("Net:Stream", function()
		it("brings a buffer and the moment it was sent", function()
			local h, p, c, heard = boot()
			local sent = h.adapters.Clock.Unix()
			h.kernel.Net:Stream(p, "FixtureCounter.Moved", rows(3, 8), 8)
			c:Advance(0.2)
			expect(#heard).toBe(1)
			expect(buffer.len(heard[1].data)).toBe(24)
			expect(buffer.readu16(heard[1].data, 16)).toBe(3)
			expect(math.abs(heard[1].at - sent) < 0.002).toBe(true)
			expect(c.transportIssues).toEqual({})
		end)

		it("cuts a long one between rows, and every piece counts", function()
			local h, p, c, heard = boot()
			h.kernel.Net:Stream(p, "FixtureCounter.Moved", rows(300, 8), 8)
			c:Advance(0.1)
			expect(#heard).toBe(3)
			local seen = 0
			for _, piece in heard do
				expect(buffer.len(piece.data) % 8).toBe(0)
				for at = 0, buffer.len(piece.data) - 1, 8 do
					seen += buffer.readu16(piece.data, at)
				end
			end
			expect(seen).toBe(300 * 301 / 2)
			expect(c.transportIssues).toEqual({})
		end)

		it("sends an empty one too: nobody is near any more", function()
			local h, p, c, heard = boot()
			h.kernel.Net:Stream(p, "FixtureCounter.Moved", buffer.create(0), 8)
			c:Advance(0.1)
			expect(#heard).toBe(1)
			expect(buffer.len(heard[1].data)).toBe(0)
		end)

		it("drops what comes later than something newer, and lives with what gets lost", function()
			local h, p, c, heard = boot({ streams = { "fine", "late", "fine", "lost", "fine" } })
			for i = 1, 5 do
				h.kernel.Net:Stream(p, "FixtureCounter.Moved", rows(i, 8), 8)
				c:Advance(0.1)
			end
			c:Advance(0.5)
			local counts = {}
			for _, piece in heard do
				table.insert(counts, buffer.len(piece.data) / 8)
			end
			expect(counts).toEqual({ 1, 3, 5 })
		end)

		it("refuses what cannot travel, and says nothing to somebody who is not ready", function()
			local h, p = boot()
			local net = h.kernel.Net
			expect(pcall(net.Stream, net, p, "FixtureCounter.Moved", buffer.create(2000))).toBe(false)
			expect(pcall(net.Stream, net, p, "FixtureCounter.Moved", buffer.create(20), 8)).toBe(false)
			local stranger = TestKernel.fakePlayer()
			net:Stream(stranger, "FixtureCounter.Moved", buffer.create(8), 8)
			expect(h.adapters.log.streams[stranger]).toBeNil()
		end)
	end)

	describe("Traffic", function()
		it("weighs by name what leaves the server, only when asked", function()
			local h, p = boot()
			local kernel = h.kernel
			kernel.Net:Fire(p, "FixtureCounter.Added", { count = 10 })
			expect(#kernel.Traffic:Report().rows).toBe(0)
			kernel.Traffic:Start()
			for _ = 1, 10 do
				kernel.Net:Stream(p, "FixtureCounter.Moved", rows(100, 8), 8)
				h:Advance(1)
			end
			h:Call(p, "FixtureCounter.Add", { amount = 1 })
			local report = kernel.Traffic:Report()
			local top = report.rows[1]
			expect(top.name).toBe("FixtureCounter.Moved")
			expect(top.kind).toBe("stream")
			expect(top.count).toBe(10)
			expect(math.abs(top.perSecond - 816) < 10).toBe(true)
			local kinds = {}
			for _, row in report.rows do
				kinds[row.kind] = true
			end
			expect(kinds.answer).toBe(true)
			expect(kinds.state).toBe(true)
		end)
	end)
end
