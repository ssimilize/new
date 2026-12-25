-- Thirty different heroes around the player, as one meets them (own = false; the nearest with their own pictures, the others as crowd, as
-- systems/hero/src/client/Crowd deals them out): what they weigh and what a frame of them costs.
-- Budget (design/wild/HERO.md): 8 MB for all of them. Lane hero.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local MANY = 30
local NEAR = 5 -- Crowd.MOST
local POSES = {
	"stand",
	"run",
	"walk",
	"paws",
	"ride",
	"ridefast",
	"tower",
	"prow",
	"cling",
	"callhouse",
	"wonstar",
	"hello",
}

return {
	seconds = 75,
	client = function(stage)
		if stage.index ~= 1 then
			return
		end
		local Play = require(ReplicatedStorage.PlayLab.Play)
		local Hero = require(Players.LocalPlayer.PlayerScripts.Core.Hero) :: any
		local Look = require(ReplicatedStorage.Systems.HeroStudio.Look) :: any
		local Turns = require(Players.LocalPlayer.PlayerScripts.Systems.Hero.Turns) :: any
		local function weigh(name: string)
			task.wait(3)
			local now = Play.Memory()
			local text = {}
			for tag, mb in now.tags do
				table.insert(text, tag .. " " .. mb)
			end
			table.sort(text)
			stage.note("memory " .. name, string.format("%.0f MB: %s", now.total, table.concat(text, ", ")))
			return now.total
		end
		-- so many seconds: the frame, and what of it the steps of the heroes are
		local heroes = {}
		-- game = as systems/hero deals them out (client/Turns): the two nearest in every frame, the others in turn as long as there is time,
		-- hair of all of them thirty times a second. Otherwise all of them in every frame, with all they have.
		local function run(name: string, seconds: number, game: boolean?)
			local stop, spent, frames, worst = Play.Frames(), 0, 0, 0
			for _, hero in heroes do
				hero.Half = game == true
			end
			local turns, walkers = Turns.new(), {}
			for i, hero in heroes do
				walkers[i] = {
					Hero = hero,
					_far = i,
					late = 0,
					Due = function()
						return true
					end,
				}
			end
			local function turn(walker: any, may: boolean)
				if may then
					walker.Hero:Step(walker.late)
					walker.late = 0
				end
			end
			local link = RunService.PreRender:Connect(function(dt)
				local began = os.clock()
				for _, walker in walkers do
					walker.late += dt
				end
				if game then
					turns:Step(dt, walkers, 2, turn)
				else
					for _, walker in walkers do
						turn(walker, true)
					end
				end
				local took = (os.clock() - began) * 1000
				spent, frames, worst = spent + took, frames + 1, math.max(worst, took)
			end)
			task.wait(seconds)
			link:Disconnect()
			local seen = stop()
			stage.note(
				"frame " .. name,
				string.format(
					"%s fps, middle %.1f ms, p95 %.1f ms; steps of %d heroes %.2f ms, worst %.2f ms",
					tostring(seen.fps),
					seen.ms or 0,
					seen.p95 or 0,
					#heroes,
					spent / math.max(frames, 1),
					worst
				)
			)
		end
		local before = weigh("before")
		run("before", 5)
		local root = Players.LocalPlayer.Character and Players.LocalPlayer.Character.PrimaryPart
		local middle = if root then root.CFrame else CFrame.new(0, 10, 0)
		local folder = Instance.new("Folder")
		folder.Name = "ThirtyHeroes"
		folder.Parent = Workspace
		local began = os.clock()
		for i = 1, MANY do
			local ring = math.ceil(i / 10)
			local place = middle
				* CFrame.Angles(0, (i % 10 - 4.5) * 0.14, 0)
				* CFrame.new(0, -3, -9 - ring * 7)
			local hero = Hero.New({
				look = Look.dress(Look.born(1000 + i * 37)),
				detail = if i > NEAR then "crowd" else "far",
				parent = folder,
				skip = { Players.LocalPlayer.Character },
			})
			hero:Place(place * CFrame.Angles(0, math.pi, 0))
			hero:Pose(POSES[i % #POSES + 1])
			table.insert(heroes, hero)
		end
		while os.clock() - began < 25 do
			local ready = 0
			for _, hero in heroes do
				ready += if hero:Ready() then 1 else 0
			end
			if ready == MANY then
				break
			end
			task.wait(0.1)
		end
		stage.note("made", string.format("%d heroes in %.1f s", MANY, os.clock() - began))
		Workspace:SetAttribute("PlayStep", 1)
		run("thirty, everything in every frame", 5)
		run("thirty, as in the game", 6, true)
		local all = heroes
		heroes = { all[1] }
		run("one, everything in every frame", 4)
		run("one, as in the game", 4, true)
		heroes = all
		local with = weigh("thirty")
		stage.note("thirty heroes weigh", string.format("%.0f MB", with - before))
		stage.note("parts", #folder:GetDescendants())
		for _, hero in heroes do
			hero:Destroy()
		end
		table.clear(heroes)
		folder:Destroy()
		local after = weigh("after")
		stage.note("left when they are gone", string.format("%.0f MB", after - before))
	end,
}
