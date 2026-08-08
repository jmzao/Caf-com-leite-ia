-- Procedural Fighting Game - Client Script (Mobile Optimized)
-- Handles player input, UI, and local effects

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Player = Players.LocalPlayer

-- Wait for remotes
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local AttackEvent = Remotes:WaitForChild("AttackEvent")

-- Local fighter data
local LocalFighter = {
	MoveSet = {},
	CurrentMoveIndex = 1,
}

-- Setup UI with mobile support
local function CreateUI()
	-- Main ScreenGui
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "FightingGameUI"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = Player:WaitForChild("PlayerGui")
	
	-- Enable touch on mobile
	screenGui.DisplayOrder = 0
	
	-- Health Bar
	local healthFrame = Instance.new("Frame")
	healthFrame.Name = "HealthBar"
	healthFrame.Size = UDim2.new(0.4, 0, 0.06, 0)
	healthFrame.Position = UDim2.new(0.02, 0, 0.02, 0)
	healthFrame.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
	healthFrame.BorderSizePixel = 2
	healthFrame.BorderColor3 = Color3.new(0, 0, 0)
	healthFrame.Parent = screenGui
	
	local healthBar = Instance.new("Frame")
	healthBar.Name = "HealthFill"
	healthBar.Size = UDim2.new(1, 0, 1, 0)
	healthBar.BackgroundColor3 = Color3.new(0.8, 0.2, 0.2)
	healthBar.BorderSizePixel = 0
	healthBar.Parent = healthFrame
	
	local healthLabel = Instance.new("TextLabel")
	healthLabel.Name = "HealthText"
	healthLabel.Size = UDim2.new(1, 0, 1, 0)
	healthLabel.BackgroundTransparency = 1
	healthLabel.Text = "HP: 100/100"
	healthLabel.TextColor3 = Color3.new(1, 1, 1)
	healthLabel.TextScaled = true
	healthLabel.Font = Enum.Font.SourceSansBold
	healthLabel.Parent = healthFrame
	
	-- Move Set Display (larger for mobile)
	local movesFrame = Instance.new("Frame")
	movesFrame.Name = "MovesDisplay"
	movesFrame.Size = UDim2.new(0.35, 0, 0.25, 0)
	movesFrame.Position = UDim2.new(0.63, 0, 0.02, 0)
	movesFrame.BackgroundColor3 = Color3.new(0.15, 0.15, 0.15)
	movesFrame.BorderSizePixel = 2
	movesFrame.BorderColor3 = Color3.new(0, 0, 0)
	movesFrame.Parent = screenGui
	
	local movesLabel = Instance.new("TextLabel")
	movesLabel.Name = "MovesText"
	movesLabel.Size = UDim2.new(1, 0, 1, 0)
	movesLabel.BackgroundTransparency = 1
	movesLabel.Text = "Moves:\n1: Punch\n2: Kick\n3: Uppercut\n4: Sweep"
	movesLabel.TextColor3 = Color3.new(1, 1, 1)
	movesLabel.TextScaled = false
	movesLabel.Font = Enum.Font.SourceSans
	movesLabel.TextSize = 18
	movesLabel.TextXAlignment = Enum.TextXAlignment.Left
	movesLabel.TextYAlignment = Enum.TextYAlignment.Top
	movesLabel.Padding = UDim.new(0.05, 0)
	movesLabel.Parent = movesFrame
	
	-- Instructions (mobile friendly)
	local instructionsLabel = Instance.new("TextLabel")
	instructionsLabel.Name = "Instructions"
	instructionsLabel.Size = UDim2.new(0.5, 0, 0.12, 0)
	instructionsLabel.Position = UDim2.new(0.25, 0, 0.86, 0)
	instructionsLabel.BackgroundTransparency = 1
	instructionsLabel.Text = "Controls:\nWASD / Joystick - Move\n1-4 / Buttons - Attacks\nTap Attack Button - Hit nearest enemy\n/newarena - New arena\n/regen - Restore health"
	instructionsLabel.TextColor3 = Color3.new(0.9, 0.9, 0.9)
	instructionsLabel.TextScaled = false
	instructionsLabel.Font = Enum.Font.SourceSans
	instructionsLabel.TextSize = 14
	instructionsLabel.TextWrapped = true
	instructionsLabel.Parent = screenGui
	
	-- Mobile Touch Controls Frame
	local touchFrame = Instance.new("Frame")
	touchFrame.Name = "TouchControls"
	touchFrame.Size = UDim2.new(1, 0, 0.18, 0)
	touchFrame.Position = UDim2.new(0, 0, 0.82, 0)
	touchFrame.BackgroundTransparency = 1
	touchFrame.Parent = screenGui
	
	-- Attack button (large, easy to tap)
	local attackButton = Instance.new("TextButton")
	attackButton.Name = "AttackButton"
	attackButton.Size = UDim2.new(0.25, 0, 0.7, 0)
	attackButton.Position = UDim2.new(0.72, 0, 0.15, 0)
	attackButton.BackgroundColor3 = Color3.new(0.8, 0.2, 0.2)
	attackButton.Text = "⚔️ ATTACK"
	attackButton.TextColor3 = Color3.new(1, 1, 1)
	attackButton.TextScaled = true
	attackButton.Font = Enum.Font.SourceSansBold
	attackButton.BorderSizePixel = 3
	attackButton.BorderColor3 = Color3.new(0.5, 0, 0)
	attackButton.Parent = touchFrame
	
	-- Move selection buttons
	local moveBtn1 = Instance.new("TextButton")
	moveBtn1.Name = "Move1"
	moveBtn1.Size = UDim2.new(0.12, 0, 0.5, 0)
	moveBtn1.Position = UDim2.new(0.02, 0, 0.25, 0)
	moveBtn1.BackgroundColor3 = Color3.new(0.3, 0.3, 0.8)
	moveBtn1.Text = "1\nPunch"
	moveBtn1.TextColor3 = Color3.new(1, 1, 1)
	moveBtn1.TextScaled = false
	moveBtn1.TextSize = 12
	moveBtn1.Font = Enum.Font.SourceSansBold
	moveBtn1.Parent = touchFrame
	
	local moveBtn2 = Instance.new("TextButton")
	moveBtn2.Name = "Move2"
	moveBtn2.Size = UDim2.new(0.12, 0, 0.5, 0)
	moveBtn2.Position = UDim2.new(0.15, 0, 0.25, 0)
	moveBtn2.BackgroundColor3 = Color3.new(0.3, 0.3, 0.8)
	moveBtn2.Text = "2\nKick"
	moveBtn2.TextColor3 = Color3.new(1, 1, 1)
	moveBtn2.TextScaled = false
	moveBtn2.TextSize = 12
	moveBtn2.Font = Enum.Font.SourceSansBold
	moveBtn2.Parent = touchFrame
	
	local moveBtn3 = Instance.new("TextButton")
	moveBtn3.Name = "Move3"
	moveBtn3.Size = UDim2.new(0.12, 0, 0.5, 0)
	moveBtn3.Position = UDim2.new(0.28, 0, 0.25, 0)
	moveBtn3.BackgroundColor3 = Color3.new(0.3, 0.3, 0.8)
	moveBtn3.Text = "3\nUpper"
	moveBtn3.TextColor3 = Color3.new(1, 1, 1)
	moveBtn3.TextScaled = false
	moveBtn3.TextSize = 12
	moveBtn3.Font = Enum.Font.SourceSansBold
	moveBtn3.Parent = touchFrame
	
	local moveBtn4 = Instance.new("TextButton")
	moveBtn4.Name = "Move4"
	moveBtn4.Size = UDim2.new(0.12, 0, 0.5, 0)
	moveBtn4.Position = UDim2.new(0.41, 0, 0.25, 0)
	moveBtn4.BackgroundColor3 = Color3.new(0.3, 0.3, 0.8)
	moveBtn4.Text = "4\nSweep"
	moveBtn4.TextColor3 = Color3.new(1, 1, 1)
	moveBtn4.TextScaled = false
	moveBtn4.TextSize = 12
	moveBtn4.Font = Enum.Font.SourceSansBold
	moveBtn4.Parent = touchFrame
	
	return {
		ScreenGui = screenGui,
		HealthBar = healthBar,
		HealthLabel = healthLabel,
		MovesLabel = movesLabel,
		AttackButton = attackButton,
		MoveButtons = {moveBtn1, moveBtn2, moveBtn3, moveBtn4},
	}
end

local UI = CreateUI()

-- Highlight selected move button
local function UpdateMoveButtons()
	for i, btn in ipairs(UI.MoveButtons) do
		if i == LocalFighter.CurrentMoveIndex then
			btn.BackgroundColor3 = Color3.new(0.8, 0.6, 0.2)
			btn.BorderColor3 = Color3.new(1, 1, 0)
		else
			btn.BackgroundColor3 = Color3.new(0.3, 0.3, 0.8)
			btn.BorderColor3 = Color3.new(0, 0, 0.5)
		end
	end
	
	local moveNames = {"Punch", "Kick", "Uppercut", "Sweep"}
	UI.MovesLabel.Text = "Moves:\n[1]: " .. moveNames[1] .. "\n[2]: " .. moveNames[2] .. "\n[3]: " .. moveNames[3] .. "\n[4]: " .. moveNames[4]
end

UpdateMoveButtons()

-- Update health bar
local function UpdateHealthBar(character)
	if not character then return end
	
	local humanoid = character:FindFirstChild("Humanoid")
	if not humanoid then return end
	
	local healthPercent = humanoid.Health / humanoid.MaxHealth
	UI.HealthBar.Size = UDim2.new(healthPercent, 0, 1, 0)
	UI.HealthLabel.Text = string.format("HP: %d/%d", math.ceil(humanoid.Health), math.ceil(humanoid.MaxHealth))
	
	-- Color based on health
	if healthPercent > 0.6 then
		UI.HealthBar.BackgroundColor3 = Color3.new(0.2, 0.8, 0.2)
	elseif healthPercent > 0.3 then
		UI.HealthBar.BackgroundColor3 = Color3.new(0.8, 0.8, 0.2)
	else
		UI.HealthBar.BackgroundColor3 = Color3.new(0.8, 0.2, 0.2)
	end
end

-- Get nearest enemy
local function GetNearestEnemy(character)
	if not character then return nil end
	
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not rootPart then return nil end
	
	local nearest = nil
	local nearestDist = math.huge
	
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= Player and player.Character then
			local enemyRoot = player.Character:FindFirstChild("HumanoidRootPart")
			if enemyRoot then
				local dist = (rootPart.Position - enemyRoot.Position).Magnitude
				if dist < nearestDist and dist < 50 then
					nearestDist = dist
					nearest = player
				end
			end
		end
	end
	
	return nearest
end
-- Input handling (keyboard + mobile touch)
local attacked = false

UserInputService.InputBegan:Connect(function(input, gameProcessed)
if gameProcessed then return end

local character = Player.Character
if not character then return end

-- Number keys for move selection (desktop)
if input.KeyCode == Enum.KeyCode.One then
LocalFighter.CurrentMoveIndex = 1
UpdateMoveButtons()
elseif input.KeyCode == Enum.KeyCode.Two then
LocalFighter.CurrentMoveIndex = 2
UpdateMoveButtons()
elseif input.KeyCode == Enum.KeyCode.Three then
LocalFighter.CurrentMoveIndex = 3
UpdateMoveButtons()
elseif input.KeyCode == Enum.KeyCode.Four then
LocalFighter.CurrentMoveIndex = 4
UpdateMoveButtons()
end

-- Mouse click to attack (desktop)
if input.UserInputType == Enum.UserInputType.MouseButton1 then
local target = GetNearestEnemy(character)
if target then
AttackEvent:FireServer(LocalFighter.CurrentMoveIndex, target.Name)
end
end
end)

-- Mobile touch button handlers
UI.AttackButton.MouseButton1Click:Connect(function()
local character = Player.Character
if not character then return end
local target = GetNearestEnemy(character)
if target then
AttackEvent:FireServer(LocalFighter.CurrentMoveIndex, target.Name)
end
end)

UI.MoveButtons[1].MouseButton1Click:Connect(function()
LocalFighter.CurrentMoveIndex = 1
UpdateMoveButtons()
end)

UI.MoveButtons[2].MouseButton1Click:Connect(function()
LocalFighter.CurrentMoveIndex = 2
UpdateMoveButtons()
end)

UI.MoveButtons[3].MouseButton1Click:Connect(function()
LocalFighter.CurrentMoveIndex = 3
UpdateMoveButtons()
end)

UI.MoveButtons[4].MouseButton1Click:Connect(function()
LocalFighter.CurrentMoveIndex = 4
UpdateMoveButtons()
end)


-- Character events
Player.CharacterAdded:Connect(function(character)
	-- Wait for humanoid
	local humanoid = character:WaitForChild("Humanoid", 10)
	if not humanoid then return end
	
	-- Update health continuously
	while character and character.Parent do
		UpdateHealthBar(character)
		wait(0.5)
	end
end)

-- Initial setup
if Player.Character then
	UpdateHealthBar(Player.Character)
end

print("Fighting Game Client loaded!")
