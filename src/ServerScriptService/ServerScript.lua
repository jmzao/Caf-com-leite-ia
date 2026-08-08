-- Procedural Fighting Game - Main Server Script
-- Handles game logic, procedural generation, and combat system

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

-- Configuration
local CONFIG = {
	MaxPlayers = 10,
	ArenaSize = Vector3.new(100, 1, 100),
	PlatformHeight = 5,
	FighterHealth = 100,
	FighterDamage = 10,
	AttackCooldown = 0.5,
	ProceduralSeed = math.random(1, 10000),
}

-- Fighter class
local Fighter = {}
Fighter.__index = Fighter

function Fighter.new(player, character)
	local self = setmetatable({}, Fighter)
	self.Player = player
	self.Character = character
	self.Health = CONFIG.FighterHealth
	self.MaxHealth = CONFIG.FighterHealth
	self.Damage = CONFIG.FighterDamage
	self.IsAttacking = false
	self.AttackCooldown = false
	self.MoveSet = self:GenerateMoveSet()
	return self
end

function Fighter:GenerateMoveSet()
	-- Procedural move set generation based on player ID
	local seed = self.Player.UserId % 1000
	math.randomseed(seed)
	
	local moves = {}
	local moveNames = {"Punch", "Kick", "Uppercut", "Sweep", "Slash", "Bash", "Strike", "Combo"}
	
	for i = 1, 4 do
		local moveName = moveNames[math.random(1, #moveNames)]
		local damage = math.random(8, 15)
		local speed = math.random(5, 12) / 10
		local range = math.random(5, 10)
		
		table.insert(moves, {
			Name = moveName .. "_" .. i,
			Damage = damage,
			Speed = speed,
			Range = range,
			Cooldown = math.random(3, 8) / 10,
		})
	end
	
	return moves
end

function Fighter:Attack(moveIndex, target)
	if self.AttackCooldown or not target then return false end
	
	local move = self.MoveSet[moveIndex]
	if not move then return false end
	
	self.AttackCooldown = true
	self.IsAttacking = true
	
	-- Visual feedback
	local humanoidRootPart = self.Character:FindFirstChild("HumanoidRootPart")
	if humanoidRootPart then
		local effect = Instance.new("Part")
		effect.Size = Vector3.new(move.Range, move.Range, move.Range)
		effect.Transparency = 0.7
		effect.BrickColor = BrickColor.new("Bright red")
		effect.Material = Enum.Material.Neon
		effect.Anchored = true
		effect.CanCollide = false
		effect.Parent = Workspace
		effect.CFrame = humanoidRootPart.CFrame * CFrame.new(0, 0, -move.Range/2)
		
		game.Debris:AddItem(effect, 0.3)
	end
	
	-- Apply damage
	if target.Character and target.Character:FindFirstChild("Humanoid") then
		local targetHumanoid = target.Character.Humanoid
		targetHumanoid:TakeDamage(move.Damage)
		
		-- Knockback effect
		local targetRoot = target.Character:FindFirstChild("HumanoidRootPart")
		if targetRoot then
			local direction = (targetRoot.Position - humanoidRootPart.Position).Unit
			targetRoot.Velocity = direction * move.Damage * 2
		end
	end
	
	-- Cooldown
	game:GetService("RunService").Heartbeat:Wait(move.Cooldown)
	self.AttackCooldown = false
	self.IsAttacking = false
	
	return true
end

-- Arena Generator
local ArenaGenerator = {}

function ArenaGenerator.GenerateProceduralArena(seed)
	math.randomseed(seed)
	
	local arenaFolder = Instance.new("Folder")
	arenaFolder.Name = "ProceduralArena"
	
	-- Main platform
	local mainPlatform = Instance.new("Part")
	mainPlatform.Name = "MainPlatform"
	mainPlatform.Size = CONFIG.ArenaSize
	mainPlatform.Position = Vector3.new(0, CONFIG.PlatformHeight, 0)
	mainPlatform.Anchored = true
	mainPlatform.BrickColor = BrickColor.new("Medium stone grey")
	mainPlatform.Material = Enum.Material.Concrete
	mainPlatform.Parent = arenaFolder
	
	-- Procedural obstacles
	local obstacleCount = math.random(5, 15)
	local obstacleTypes = {
		{Size = Vector3.new(10, 8, 10), Name = "Pillar"},
		{Size = Vector3.new(15, 3, 15), Name = "Platform"},
		{Size = Vector3.new(5, 12, 5), Name = "Tower"},
		{Size = Vector3.new(20, 2, 8), Name = "Wall"},
	}
	
	for i = 1, obstacleCount do
		local obsType = obstacleTypes[math.random(1, #obstacleTypes)]
		local obstacle = Instance.new("Part")
		obstacle.Name = obsType.Name .. "_" .. i
		obstacle.Size = obsType.Size
		
		-- Random position within arena bounds
		local x = math.random(-40, 40)
		local z = math.random(-40, 40)
		local y = CONFIG.PlatformHeight + obsType.Size.Y / 2
		
		obstacle.Position = Vector3.new(x, y, z)
		obstacle.Anchored = true
		obstacle.BrickColor = BrickColor.new(math.random(1, 63))
		obstacle.Material = Enum.Material[{"Plastic", "Metal", "Wood", "Slate"}[math.random(1, 4)]]
		obstacle.Parent = arenaFolder
	end
	
	-- Boundary walls
	local wallHeight = 10
	local walls = {
		{Size = Vector3.new(CONFIG.ArenaSize.X, wallHeight, 1), Position = Vector3.new(0, CONFIG.PlatformHeight + wallHeight/2, -CONFIG.ArenaSize.Z/2)},
		{Size = Vector3.new(CONFIG.ArenaSize.X, wallHeight, 1), Position = Vector3.new(0, CONFIG.PlatformHeight + wallHeight/2, CONFIG.ArenaSize.Z/2)},
		{Size = Vector3.new(1, wallHeight, CONFIG.ArenaSize.Z), Position = Vector3.new(-CONFIG.ArenaSize.X/2, CONFIG.PlatformHeight + wallHeight/2, 0)},
		{Size = Vector3.new(1, wallHeight, CONFIG.ArenaSize.Z), Position = Vector3.new(CONFIG.ArenaSize.X/2, CONFIG.PlatformHeight + wallHeight/2, 0)},
	}
	
	for _, wallData in ipairs(walls) do
		local wall = Instance.new("Part")
		wall.Name = "BoundaryWall"
		wall.Size = wallData.Size
		wall.Position = wallData.Position
		wall.Anchored = true
		wall.Transparency = 0.5
		wall.BrickColor = BrickColor.new("Dark stone grey")
		wall.Material = Enum.Material.Glass
		wall.Parent = arenaFolder
	end
	
	return arenaFolder
end

-- Game Manager
local GameManager = {}
GameManager.Fighters = {}

function GameManager:SetupGame()
	-- Generate procedural arena
	local oldArena = Workspace:FindFirstChild("ProceduralArena")
	if oldArena then
		oldArena:Destroy()
	end
	
	local arena = ArenaGenerator.GenerateProceduralArena(CONFIG.ProceduralSeed)
	arena.Parent = Workspace
	
	print("Procedural arena generated with seed: " .. CONFIG.ProceduralSeed)
end

function GameManager:AddFighter(player, character)
	local fighter = Fighter.new(player, character)
	self.Fighters[player] = fighter
	print(player.Name .. " joined the fight!")
end

function GameManager:RemoveFighter(player)
	self.Fighters[player] = nil
end

function GameManager:GetFighter(player)
	return self.Fighters[player]
end

-- Remote Events for client communication
local Remotes = Instance.new("Folder")
Remotes.Name = "Remotes"
Remotes.Parent = ReplicatedStorage

local AttackEvent = Instance.new("RemoteEvent")
AttackEvent.Name = "AttackEvent"
AttackEvent.Parent = Remotes

local RespawnEvent = Instance.new("RemoteEvent")
RespawnEvent.Name = "RespawnEvent"
RespawnEvent.Parent = Remotes

-- Player connections
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		-- Wait for humanoid
		local humanoid = character:WaitForChild("Humanoid", 10)
		if not humanoid then return end
		
		-- Setup fighter
		GameManager:AddFighter(player, character)
		
		-- Reset health on respawn
		humanoid.MaxHealth = CONFIG.FighterHealth
		humanoid.Health = CONFIG.FighterHealth
		
		-- Spawn location
		local spawnPoint = Workspace.ProceduralArena:FindFirstChild("MainPlatform")
		if spawnPoint then
			character:MoveTo(spawnPoint.Position + Vector3.new(math.random(-20, 20), 10, math.random(-20, 20)))
		end
	end)
	
	player.Chatted:Connect(function(message)
		if message == "/regen" then
			local fighter = GameManager:GetFighter(player)
			if fighter and player.Character and player.Character:FindFirstChild("Humanoid") then
				player.Character.Humanoid.Health = fighter.MaxHealth
				print(player.Name .. " regenerated health!")
			end
		elseif message == "/newarena" then
			CONFIG.ProceduralSeed = math.random(1, 10000)
			GameManager:SetupGame()
			print("New arena generated!")
		end
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	GameManager:RemoveFighter(player)
end)

-- Attack event handler
AttackEvent.OnServerEvent:Connect(function(player, moveIndex, targetPlayer)
	local fighter = GameManager:GetFighter(player)
	if not fighter then return end
	
	local target = Players:FindPlayerByName(targetPlayer)
	fighter:Attack(moveIndex, target)
end)

-- Initialize game
GameManager:SetupGame()
print("Procedural Fighting Game initialized!")
