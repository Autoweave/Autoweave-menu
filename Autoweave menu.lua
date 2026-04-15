local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "The Last Of This Reality ",
   Icon = 0,
   LoadingTitle = "Gman",
   LoadingSubtitle = "by @Gman",
   ShowText = "@Gman",
   Theme = "Default",
   ToggleUIKeybind = "K",

   ConfigurationSaving = {
      Enabled = true,
      FolderName = nil,
      FileName = "Big Hub"
   },

   Discord = {
      Enabled = true,
      Invite = "noinvitelink",
      RememberJoins = true
   },

   KeySystem = true,
   KeySettings = {
      Title = "@GmanOfficial",
      Subtitle = "Key System | @GmanOfficial",
      Note = "(Discord.gg/xenn)",
      FileName = "q2829bek-291739bkeo-29274920x",
      SaveKey = true,
      GrabKeyFromSite = false,
      Key = {"q2829bek-291739bkeo-29274920x"}
   }
})

-- ==================== SERVICES ====================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- ==================== AUTO WEAVE LOGIC ====================
local autoweaveActive = false
local autoweaveTask = nil
local HoldDuration = 0.053
local ReweaveDelay = 0

local function getRemote()
	local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
	for i = 1, 20 do
		local core = char:FindFirstChild("Core")
		if core then
			local comm = core:FindFirstChild("Communicate")
			if comm and comm:FindFirstChildOfClass("RemoteEvent") then
				return comm:FindFirstChildOfClass("RemoteEvent")
			end
		end
		task.wait()
	end
	return nil
end

local function startAutoweave()
	if autoweaveActive then return end
	autoweaveActive = true
	autoweaveTask = task.spawn(function()
		while autoweaveActive do
			local remote = getRemote()
			if remote then
				remote:FireServer("Weave", nil, true)
				task.wait(HoldDuration)
				if not autoweaveActive then break end
				remote:FireServer("Weave", nil, false)
				RunService.Heartbeat:Wait()
			else
				task.wait()
			end
		end
	end)
end

local function stopAutoweave()
	autoweaveActive = false
	if autoweaveTask then task.cancel(autoweaveTask) end
	autoweaveTask = nil
	local remote = getRemote()
	if remote then remote:FireServer("Weave", nil, false) end
end

-- ==================== HITBOX EXPANDER WITH SMART MODE ====================
local hitboxConnection = nil
local smartMode = false   -- new smart mode toggle

local function isPlayerOnGround(plr)
   if not plr.Character then return true end
   local hum = plr.Character:FindFirstChildOfClass("Humanoid")
   if not hum then return true end
   -- Smart check: skip if player is on ground, knocked, low health, or ragdolled
   if hum:GetState() == Enum.HumanoidStateType.Physics or 
      hum:GetState() == Enum.HumanoidStateType.Ragdoll or 
      hum.Health <= 30 or 
      hum.PlatformStand == true then
      return true
   end
   return hum.FloorMaterial ~= Enum.Material.Air
end

local function startHitbox()
   if hitboxConnection then hitboxConnection:Disconnect() end
   hitboxConnection = RunService.RenderStepped:Connect(function()
      for _, v in pairs(Players:GetPlayers()) do
         if v ~= LocalPlayer and v.Character then
            local root = v.Character:FindFirstChild("HumanoidRootPart")
            if root and not (smartMode and isPlayerOnGround(v)) then
               root.Size = Vector3.new(getgenv().HitboxSize or 6, getgenv().HitboxSize or 6, getgenv().HitboxSize or 6)
               root.Transparency = getgenv().HitboxTransparency or 0.5
               root.BrickColor = BrickColor.new("Really black")
               root.Material = Enum.Material.Neon
               root.CanCollide = false
            end
         end
      end
   end)
end

local function stopHitbox()
   if hitboxConnection then 
      hitboxConnection:Disconnect() 
      hitboxConnection = nil 
   end
   for _, v in pairs(Players:GetPlayers()) do
      if v ~= LocalPlayer and v.Character then
         local root = v.Character:FindFirstChild("HumanoidRootPart")
         if root then
            root.Size = Vector3.new(2, 2, 1)
            root.Transparency = 1
            root.BrickColor = BrickColor.new("Medium stone grey")
            root.Material = Enum.Material.Plastic
            root.CanCollide = false
         end
      end
   end
end

-- ==================== TABS ====================
local MainTab = Window:CreateTab("Main", 4483362458)

MainTab:CreateToggle({
   Name = "Auto Weave (Unblinkable)",
   CurrentValue = false,
   Flag = "AutoWeave",
   Callback = function(Value)
      if Value then startAutoweave() else stopAutoweave() end
   end,
})

MainTab:CreateSlider({
   Name = "Hold Duration",
   Range = {0.001, 0.500},
   Increment = 0.001,
   Suffix = "s",
   CurrentValue = HoldDuration,
   Callback = function(Value) HoldDuration = Value end,
})

MainTab:CreateSlider({
   Name = "Re-weave Delay",
   Range = {0.000, 0.200},
   Increment = 0.001,
   Suffix = "s",
   CurrentValue = ReweaveDelay,
   Callback = function(Value) ReweaveDelay = Value end,
})

-- ==================== COMBAT TAB ====================
local CombatTab = Window:CreateTab("Combat", 4483362458)

CombatTab:CreateToggle({
   Name = "Hitbox Expander",
   CurrentValue = false,
   Flag = "HitboxExpander",
   Callback = function(Value)
      if Value then
         startHitbox()
         print("Hitbox Expander ON")
      else
         stopHitbox()
         print("Hitbox Expander OFF")
      end
   end,
})

CombatTab:CreateToggle({
   Name = "Smart Mode (Skip grounded players)",
   CurrentValue = false,
   Flag = "SmartMode",
   Callback = function(Value)
      smartMode = Value
      print("Smart Mode", Value and "ENABLED" or "DISABLED")
   end,
})

CombatTab:CreateSlider({
   Name = "Hitbox Size",
   Range = {4.5, 10},
   Increment = 0.1,
   Suffix = " studs",
   CurrentValue = 6,
   Callback = function(Value)
      getgenv().HitboxSize = Value
   end,
})

CombatTab:CreateSlider({
   Name = "Hitbox Transparency",
   Range = {0, 1},
   Increment = 0.05,
   Suffix = "",
   CurrentValue = 0.5,
   Callback = function(Value)
      getgenv().HitboxTransparency = Value
   end,
})

-- Loop Speed (range 10-200 as requested)
local speedActive = false
local speedValue = 50
local speedConnection = nil

CombatTab:CreateToggle({
   Name = "LOOPSPEED",
   CurrentValue = false,
   Flag = "weave-stun",
   Callback = function(Value)
      speedActive = Value
      if Value then
         if speedConnection then speedConnection:Disconnect() end
         speedConnection = RunService.Heartbeat:Connect(function()
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
            if hum then hum.WalkSpeed = speedValue end
         end)
      else
         if speedConnection then speedConnection:Disconnect() speedConnection = nil end
         local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
         if hum then hum.WalkSpeed = 16 end
      end
   end,
})

CombatTab:CreateLabel("* Sprint to fully disable LoopSpeed *")

CombatTab:CreateSlider({
   Name = "WalkSpeed Value",
   Range = {10, 2000},
   Increment = 1,
   Suffix = " studs/s",
   CurrentValue = speedValue,
   Callback = function(Value)
      speedValue = Value
      if speedActive then
         local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
         if hum then hum.WalkSpeed = speedValue end
      end
   end,
})

-- ==================== VISUALS TAB ====================
local VisualsTab = Window:CreateTab("Visuals", 4483362458)

local headlessActive = false
VisualsTab:CreateToggle({
   Name = "Headless ",
   CurrentValue = false,
   Flag = "Headless",
   Callback = function(Value)
      headlessActive = Value
      local char = LocalPlayer.Character
      if not char then return end
      local head = char:FindFirstChild("Head")
      if head then
         head.Transparency = Value and 1 or 0
         local face = head:FindFirstChild("face")
         if face then face.Transparency = Value and 1 or 0 end
      end
   end,
})

VisualsTab:CreateButton({
   Name = "Refresh Visuals",
   Callback = function()
      local char = LocalPlayer.Character
      if char and headlessActive then
         local head = char:FindFirstChild("Head")
         if head then
            head.Transparency = 1
            local face = head:FindFirstChild("face")
            if face then face.Transparency = 1 end
         end
      end
   end,
})

-- ==================== MOVEMENT TAB ====================
local MovementTab = Window:CreateTab("Movement", 4483362458)

local noclipActive = false
local noclipConnection = nil

MovementTab:CreateToggle({
   Name = "NoClip",
   CurrentValue = false,
   Flag = "NoClip",
   Callback = function(Value)
      noclipActive = Value
      if Value then
         noclipConnection = RunService.Stepped:Connect(function()
            local char = LocalPlayer.Character
            if char then
               for _, part in pairs(char:GetChildren()) do
                  if part:IsA("BasePart") then
                     part.CanCollide = false
                  end
               end
            end
         end)
      else
         if noclipConnection then noclipConnection:Disconnect() noclipConnection = nil end
         local char = LocalPlayer.Character
         if char then
            for _, part in pairs(char:GetChildren()) do
               if part:IsA("BasePart") then
                  part.CanCollide = true
               end
            end
         end
      end
   end,
})

Rayfield:LoadConfiguration()
