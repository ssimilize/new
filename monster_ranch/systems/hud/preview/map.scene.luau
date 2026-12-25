-- The map: at the start of the first evening, and after some days. python labs/hud/dry.py map --size 568x320 --strip 2
-- The photographer has no pictures of Roblox players: everybody wears the oldest face there is, on a colour of her own.
local function faces(c)
	for _, one in c.playerGui:GetDescendants() do
		local user = one:IsA("GuiObject")
			and one.ClassName:find("Image")
			and string.match(one.Image, "id=(%d+)")
		if user then
			one.Image = "rbxasset://textures/face.png"
			one.BackgroundColor3 = Color3.fromHSV(tonumber(user) * 0.37 % 1, 0.35, 1)
		end
	end
end

return function(s)
	for _, days in { 0, 6 } do
		s:Play({ systems = {}, clients = { "hud" } }, function(c, _h, _player)
			local Hud = c.kernel:Get("Hud")
			Hud.Kit.Loom.Share = 5
			local Lands = s.Content.Lands
			local many = 0
			local known, found = {}, {}
			for i, row in Lands.List or Lands do
				known[row.id] = if days == 0 then row.id == "toon" else i % 4 ~= 0
				for n, id in row.homes do
					found[id] = known[row.id] and (n + i) % 3 ~= 0 and days > 0
					many += 1
				end
			end
			found.cindlet = true
			Hud.Knows = function(_, id)
				return known[id]
			end
			Hud.Found = function(_, id)
				return found[id]
			end
			Hud.Where = function()
				return Vector3.new(120, 0, 200)
			end
			Hud.Lead = function()
				return { id = "a", line = "cindlet", size = 1 }
			end
			Hud.Marks = function()
				return if days == 0
					then { { x = 300, z = -80, icon = "egg" } }
					else {
						{ x = -900, z = -700, icon = "heart" },
						{ x = 900, z = 100, icon = "star" },
						{ x = 200, z = 1000, icon = "egg" },
					}
			end
			s:Camera(CFrame.lookAt(Vector3.new(0, 14, 30), Vector3.new(0, 6, 0)), 60)
			-- her ranch lies here, and it is day 18 of the release: three more mornings for the first land with a date
			c.kernel._systems.Home = {
				state = "ready",
				module = {
					Name = "Home",
					Where = function()
						return if days == 0 then Vector3.new(330, 0, 430) else Vector3.new(-1100, 0, 300)
					end,
				},
			}
			local Opening = s.Content.Opening
			Opening.pretend(18)
			Opening.ById.painted.built, Opening.ById.fluff.built = true, true
			local sites = {} -- the ranches of the others
			for n, id in { "s3", "s4", "s9", "s15", "s16", "s22", "jelly1" } do
				if days > 0 or n < 3 then
					sites[id] = { user = 70 + n, name = "N", step = 1, rev = 1 }
				end
			end
			c.kernel.Store:ApplyPatches({
				{ "global.Home", { sites = sites } },
				{ "session.Home", { friends = { u74 = true, u71 = true } } },
				-- of her land's Hills: one met and beaten alone by two of her families, one the gong is for, one she never met
				{
					"profile.Hills",
					if days == 0
						then { helped = {}, beat = {}, paws = {} }
						else {
							helped = { g_toon_1 = 2 },
							beat = { g_toon_2 = true },
							paws = { g_toon_1 = { staticat = true, budling = true, inklet = true } },
						},
				},
				{ "global.Hills", { coming = if days == 0 then "g_toon_1" else "g_toon_2" } },
				-- one friend is up in the plush land, the other one in a dream (first evening: one, not far from me)
				{
					"session.Hud",
					{
						pals = if days == 0
							then { u71 = { x = -420, y = 0, z = -300, why = false } }
							else {
								u71 = { x = -900, y = 0, z = 250, why = false },
								u74 = { x = 420, y = 0, z = 420, why = "dream" },
							},
					},
				},
			})
			c.kernel.Router:Open("Hud.Map")
			s:Step(2.5)
			faces(c)
			s:Shot(if days == 0 then "first evening" else "some days later")
		end)
	end
end
