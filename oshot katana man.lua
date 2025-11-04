local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")

local plr = Players.LocalPlayer
local ItemEvent = ReplicatedStorage:WaitForChild("Item")
local IsAttacking = false
local dupeID = 2 -- Katana ID
local dupeAmount = 20 -- One-shot dupe
local isDuping = false

-- Delete unwanted tools with double check, but keep Katana
local function CleanBackpack()
	local backpack = plr:WaitForChild("Backpack")
	for _,v in pairs(backpack:GetChildren()) do
		if v:IsA("Tool") then
			if v.Name == "C4" or v.Name == "Fire bomb" or v.Name == "Grenade" or v.Name == "Bear trap" then
				v:Destroy()
			end
		end
	end
	for _,v in pairs(backpack:GetChildren()) do
		if v:IsA("Tool") then
			if v.Name == "C4" or v.Name == "Fire bomb" or v.Name == "Grenade" or v.Name == "Bear trap" then
				v:Destroy()
			end
		end
	end
end

-- Equip & activate Katana
local function EquipAndAttack()
	if IsAttacking then return end
	IsAttacking = true
	local backpack = plr:WaitForChild("Backpack")
	local character = plr.Character or plr.CharacterAdded:Wait()
	for _,v in pairs(backpack:GetChildren()) do
		if v:IsA("Tool") and v.Name == "Katana" then
			v.Parent = character
		end
	end
	task.wait(0.1)
	for _,v in pairs(character:GetChildren()) do
		if v:IsA("Tool") and v.Name == "Katana" then
			v:Activate()
		end
	end
	IsAttacking = false
end

-- Duplicate Katana safely with console messages
local function DuplicateKatana()
	isDuping = true
	-- Print duping continuously
	task.spawn(function()
		while isDuping do
			print("duping...")
			task.wait(0.25)
		end
	end)
	settings().Network.IncomingReplicationLag = math.huge
	wait()
	for i = 1, dupeAmount do
		local args = {[1] = dupeID, [2] = "0:0:0:0"}
		ItemEvent:FireServer(unpack(args))
	end
	wait(0.5)
	settings().Network.IncomingReplicationLag = 0
	wait(dupeAmount/19)
	CleanBackpack()
	isDuping = false
	print('click Q for activate and click Q to fucking smack the shit out of people')
end

-- Check if player has Katana; rejoin if missing
local function CheckKatana()
	local backpack = plr:WaitForChild("Backpack")
	local character = plr.Character or plr.CharacterAdded:Wait()
	local hasKatana = false
	for _,v in pairs(backpack:GetChildren()) do
		if v:IsA("Tool") and v.Name == "Katana" then
			hasKatana = true
		end
	end
	for _,v in pairs(character:GetChildren()) do
		if v:IsA("Tool") and v.Name == "Katana" then
			hasKatana = true
		end
	end
	if not hasKatana then
		TeleportService:Teleport(game.PlaceId, plr)
	end
end

-- Continuous cleanup
task.spawn(function()
	while true do
		CleanBackpack()
		task.wait(0.5)
	end
end)

-- Cleanup on character spawn
plr.CharacterAdded:Connect(function(char)
	char:WaitForChild("Humanoid")
	CleanBackpack()
end)

if plr.Character then
	plr.Character:WaitForChild("Humanoid")
	CleanBackpack()
end

-- Q key: equip & activate Katana (u can change this to any keybind u want instead of Q)
UserInputService.InputBegan:Connect(function(input,gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.Q then
		EquipAndAttack()
	end
end)

-- Run duplication first, then check tools
task.spawn(function()
	DuplicateKatana()
	wait(0.5)
	CheckKatana()
end)

print("Katana One-Shot Script loaded")
print("Press Q to equip and activate Katana")
print("Katana real")
