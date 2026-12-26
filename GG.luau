if _G.ToolVoidLoaded then
	print("[ToolVoid] Already loaded. Skipping duplicate.")
	return
end
_G.ToolVoidLoaded = true

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local lp = Players.LocalPlayer

local VERSION = "v5.1.0-BETA"
local AUTHOR = "R_scripters"
local TESTERS = {
	"@rbx_le_go89",
	"@aa_4444",
	"@flute_player"
}
local IS_OWNER = (lp.Name == "R_Scripters" or lp.DisplayName == "R_Scripters")

local currentMode = "SUMMON"
local selectedToolName = nil
local isProcessing = false
local originalPos = nil
local allowTeleportBack = false
local OrgDestroyHeight = workspace.FallenPartsDestroyHeight or - 500
local EXTREME_VOID_CFRAME = CFrame.new(9e9, 9999999, 9e9)

_G.fireworkPhase = 0
_G.fireworkTime = 0
_G.meteorPhase = 0
_G.meteorTime = 0
_G.nukePhase = 0
_G.nukeTime = 0

local PAGE = 1

local MODES_PAGE1 = {
	summon = "SUMMON",
	abyss = "ABYSS",
	purgatory = "PURGATORY",
	whirlpool = "WHIRLPOOL",
	supernova = "SUPERNOVA",
	banish = "BANISH",
	graviton = "GRAVITON",
	rotor = "ROTOR",
	cataclysm = "CATACLYSM",
	invert = "INVERT",
	satellite = "SATELLITE",
	ascension = "ASCENSION",
	chaos = "CHAOS",
	seizure = "SEIZURE",
	abyssal = "ABYSSAL",
	updraft = "UPDRAFT",
	downburst = "DOWNBURST",
	cyclone = "CYCLONE",
	annihilator = "ANNIHILATOR",
	catapult = "CATAPULT",
	rebound = "REBOUND",
	nullify = "NULLIFY",
}

local MODES_PAGE2 = {
	repel = "REPEL",
	attract = "ATTRACT",
	hurl = "HURL",
	crush = "CRUSH",
	obliterate = "OBLITERATE",
	impact = "IMPACT",
	condense = "CONDENSE",
	helix = "HELIX",
}

local MODES_PAGE3 = {
	eventhorizon = "EVENTHORIZON",
	armageddon = "ARMAGEDDON",
	stasis = "STASIS",
	extermination = "EXTERMINATION",
	maelstrom = "MAELSTROM",
	collapse = "COLLAPSE",
	fragment = "FRAGMENT",
	hyperdrive = "HYPERDRIVE",
}

local SOON_PAGE1 = {
	judgement = "JUDGEMENT",
	extinction = "EXTINCTION"
}
local SOON_PAGE2 = {
	rupture = "RUPTURE",
	implode = "IMPLODE"
}
local SOON_PAGE3 = {
	godslayer = "GODSLAYER",
	ragnarok = "RAGNAROK",
	apocalypse = "APOCALYPSE"
}

local function FireServerCmd(...)
	return ReplicatedStorage:WaitForChild("01_server"):FireServer(...)
end
local function ForceServerReset()
	FireServerCmd("cmd", "-re")
end
local function FastRespawn()
	FireServerCmd("cmd", "-rs")
end
local function RemoveHats()
	FireServerCmd("cmd", "-ch")
end

local function GetPlr(name)
	if not name or name == "" then
		return
	end
	name = name:lower():gsub("([%.%+%-%*%?%[%]%^%$%(%)%%])", "%%%1")
	for _, a in Players:GetPlayers() do
		if a ~= lp then
			local char = a.Character
			if char then
				local hrp = char:FindFirstChild("HumanoidRootPart")
				if hrp then
					local n, d = a.Name:lower(), a.DisplayName:lower()
					if n:find("^" .. name) or d:find("^" .. name) then
						return a
					end
				end
			end
		end
	end
end

local function mainRun(targetName)
	local target = GetPlr(targetName)
	if not target then
		return false
	end
	local targetchar = target.Character
	local targethrp = targetchar and targetchar:WaitForChild("HumanoidRootPart", 5) :: BasePart?
	if not targethrp then
		return false
	end
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local backpack = lp.Backpack
	if not char or not hrp then
		return false
	end
	local Tool = selectedToolName and (char:FindFirstChild(selectedToolName) or backpack:FindFirstChild(selectedToolName)) or (char:FindFirstChildOfClass("Tool") or backpack:FindFirstChildOfClass("Tool"))
	if not Tool then
		return "NO TOOL"
	end
	RemoveHats()
	local originalDestroyHeight = workspace.FallenPartsDestroyHeight
	char.Archivable = true
	local Clone = char:Clone() :: Model
	task.wait(0.05)
	lp.Character = Clone
	task.wait(0.1)
	lp.Character = char
	task.wait(0.1)
	if hrp then
		hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
	end
	local oldHumanoid = char:FindFirstChildOfClass("Humanoid")
	if oldHumanoid then
		oldHumanoid:Destroy()
	end
	task.wait(0.05)
	local Humanoid = Instance.new("Humanoid")
	Humanoid.Parent = char
	task.wait(0.05)
	Tool.Grip = CFrame.new(0, 0, 0)
	Tool.Parent = char
	local handle = Tool:FindFirstChild("Handle") :: BasePart?
	local noclipConn = RunService.Stepped:Connect(function()
		if char then
			for _, v in pairs(char:GetDescendants()) do
				if v:IsA("BasePart") then
					v.CanCollide = false
				end
			end
		end
	end)
	local hasInteracted = false
	local interactTime = 0
	local startTime = os.clock()
	repeat
		RunService.Stepped:Wait()
		if not Tool or not Tool:IsDescendantOf(game) then
			break
		end
		if Tool.Parent ~= char and Tool.Parent ~= targetchar and Tool.Parent ~= workspace then
			break
		end
		if not hasInteracted and (os.clock() - startTime > 2.0) then
			break
		end
		if targetchar and targethrp and hrp then
			if Tool.Parent == targetchar and not hasInteracted then
				hasInteracted = true
				interactTime = os.clock()
				if currentMode == "SUMMON" then
					task.wait(0.08)
					break
				else
					task.wait(0.02)
				end
			end
			if hasInteracted then
				pcall(function()
					if currentMode == "PURGATORY" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						local targetVoidCFrame = CFrame.new(hrp.Position.X, (OrgDestroyHeight or originalDestroyHeight or - 500) - 25, hrp.Position.Z)
						hrp.CFrame = targetVoidCFrame
						targethrp.CFrame = targetVoidCFrame
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					elseif currentMode == "ABYSS" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						hrp.CFrame = EXTREME_VOID_CFRAME
						targethrp.CFrame = EXTREME_VOID_CFRAME
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					elseif currentMode == "SUMMON" then
						if originalPos then
							hrp.CFrame = originalPos
							targethrp.CFrame = originalPos
							targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
						end
					elseif currentMode == "WHIRLPOOL" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						hrp.CFrame = targethrp.CFrame
						targethrp.AssemblyAngularVelocity = Vector3.new(0, 300, 0)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					elseif currentMode == "SUPERNOVA" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						hrp.CFrame = targethrp.CFrame
						if _G.fireworkPhase == 0 then
							_G.fireworkPhase = 1
							_G.fireworkTime = os.clock()
							targethrp.AssemblyLinearVelocity = Vector3.new(0, 500, 0)
						elseif _G.fireworkPhase == 1 and (os.clock() - _G.fireworkTime > 0.5) then
							_G.fireworkPhase = 2
							targethrp.AssemblyLinearVelocity = Vector3.new(
                                math.random(- 500, 500), math.random(- 500, 500), math.random(- 500, 500))
						end
					elseif currentMode == "BANISH" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						hrp.CFrame = targethrp.CFrame
						targethrp.AssemblyLinearVelocity = Vector3.new(
                            math.random(- 1000, 1000), 0, math.random(- 1000, 1000))
					elseif currentMode == "GRAVITON" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						targethrp.CFrame = hrp.CFrame * CFrame.new(0, 0, - 5)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					elseif currentMode == "ROTOR" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						hrp.CFrame = targethrp.CFrame
						targethrp.AssemblyAngularVelocity = Vector3.new(0, 500, 0)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 50, 0)
					elseif currentMode == "CATACLYSM" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						targethrp.CFrame = targethrp.CFrame * CFrame.new(
                            math.random(- 1, 1), math.random(- 1, 1), math.random(- 1, 1))
					elseif currentMode == "INVERT" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						targethrp.CFrame = targethrp.CFrame * CFrame.Angles(math.pi, 0, 0)
					elseif currentMode == "SATELLITE" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						local angle = (os.clock() - interactTime) * 10
						targethrp.CFrame = hrp.CFrame * CFrame.new(math.cos(angle) * 10, 0, math.sin(angle) * 10)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					elseif currentMode == "ASCENSION" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 2000, 0)
					elseif currentMode == "CHAOS" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						targethrp.AssemblyLinearVelocity = Vector3.new(
                            math.random(- 500, 500), math.random(- 500, 500), math.random(- 500, 500))
					elseif currentMode == "SEIZURE" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						targethrp.AssemblyAngularVelocity = Vector3.new(0, 600, 0)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 10, 0)
					elseif currentMode == "ABYSSAL" then
						workspace.FallenPartsDestroyHeight = - 10000
						targethrp.CFrame = CFrame.new(targethrp.Position.X, - 9500, targethrp.Position.Z)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, - 200, 0)
					elseif currentMode == "UPDRAFT" then
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 1000, 0)
					elseif currentMode == "DOWNBURST" then
						targethrp.AssemblyLinearVelocity = Vector3.new(0, - 1000, 0)
					elseif currentMode == "CYCLONE" then
						local angle = (os.clock() - interactTime) * 20
						targethrp.AssemblyAngularVelocity = Vector3.new(0, 1000, 0)
						targethrp.AssemblyLinearVelocity = Vector3.new(math.cos(angle) * 300, 50, math.sin(angle) * 300)
					elseif currentMode == "ANNIHILATOR" then
						local a = (os.clock() - interactTime) * 30
						targethrp.AssemblyAngularVelocity = Vector3.new(math.cos(a) * 800, math.sin(a) * 800, math.cos(a) * 800)
						targethrp.AssemblyLinearVelocity = Vector3.new(math.sin(a) * 100, 50, math.cos(a) * 100)
					elseif currentMode == "CATAPULT" then
						local dir = (hrp.Position - targethrp.Position).Unit
						targethrp.AssemblyLinearVelocity = dir * 1500 + Vector3.new(0, 500, 0)
					elseif currentMode == "REBOUND" then
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 800, 0)
					elseif currentMode == "NULLIFY" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						local nan = 0 / 0
						targethrp.CFrame = CFrame.new(nan, nan, nan)
						targethrp.AssemblyLinearVelocity = Vector3.new(nan, nan, nan)
					elseif currentMode == "REPEL" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						local dir = (targethrp.Position - hrp.Position).Unit
						targethrp.AssemblyLinearVelocity = dir * 800
					elseif currentMode == "ATTRACT" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						local dir = (hrp.Position - targethrp.Position).Unit
						targethrp.AssemblyLinearVelocity = dir * 800
					elseif currentMode == "HURL" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						local dir = (targethrp.Position - hrp.Position).Unit
						targethrp.AssemblyLinearVelocity = dir * 1200 + Vector3.new(0, 600, 0)
					elseif currentMode == "CRUSH" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 600, 0)
						targethrp.AssemblyAngularVelocity = Vector3.new(0, 400, 0)
						task.wait(0.15)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, - 2000, 0)
					elseif currentMode == "IMPACT" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						if _G.meteorPhase == 0 then
							_G.meteorPhase = 1
							_G.meteorTime = os.clock()
							targethrp.AssemblyLinearVelocity = Vector3.new(0, 3000, 0)
						elseif _G.meteorPhase == 1 and (os.clock() - _G.meteorTime > 0.5) then
							_G.meteorPhase = 2
							targethrp.AssemblyLinearVelocity = Vector3.new(0, - 2000, 0)
						end
					elseif currentMode == "HELIX" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						local angle = (os.clock() - interactTime) * 15
						local radius = 5 + ((os.clock() - interactTime) * 20) % 30
						local height = ((os.clock() - interactTime) * 100) % 40 - 20
						targethrp.CFrame = hrp.CFrame * CFrame.new(math.cos(angle) * radius, height, math.sin(angle) * radius)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					elseif currentMode == "OBLITERATE" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						targethrp.AssemblyLinearVelocity = Vector3.new(
                            math.random(- 2000, 2000), math.random(500, 2000), math.random(- 2000, 2000))
					elseif currentMode == "CONDENSE" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						targethrp.AssemblyLinearVelocity = Vector3.new(0, - 5000, 0)
						targethrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
					elseif currentMode == "MAELSTROM" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						local angle = (os.clock() - interactTime) * 20
						local radius = math.max(1, 10 - ((os.clock() - interactTime) * 5) % 10)
						local y = - ((os.clock() - interactTime) * 30)
						targethrp.CFrame = hrp.CFrame * CFrame.new(math.cos(angle) * radius, y, math.sin(angle) * radius)
						targethrp.AssemblyAngularVelocity = Vector3.new(0, 1500, 0)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					elseif currentMode == "COLLAPSE" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						targethrp.CFrame = CFrame.new(hrp.Position.X, hrp.Position.Y, hrp.Position.Z)
						targethrp.AssemblyAngularVelocity = Vector3.new(3000, 3000, 3000)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					elseif currentMode == "FRAGMENT" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						local ang = math.random() * math.pi * 2
						local r = math.random(5, 20)
						targethrp.CFrame = hrp.CFrame * CFrame.new(math.cos(ang) * r, math.random(- 5, 5), math.sin(ang) * r)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					elseif currentMode == "HYPERDRIVE" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						targethrp.AssemblyAngularVelocity = Vector3.new(5000, 5000, 5000)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 1000, 0)
					elseif currentMode == "EVENTHORIZON" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						for _, plr in ipairs(Players:GetPlayers()) do
							if plr ~= lp and plr.Character then
								local h = plr.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
								if h then
									local dir = (hrp.Position - h.Position)
									if dir.Magnitude > 0.1 then
										h.AssemblyLinearVelocity = dir.Unit * 1000
									end
								end
							end
						end
					elseif currentMode == "ARMAGEDDON" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						if _G.nukePhase == 0 then
							_G.nukePhase = 1
							_G.nukeTime = os.clock()
							for _, plr in ipairs(Players:GetPlayers()) do
								if plr ~= lp and plr.Character then
									local h = plr.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
									if h then
										h.AssemblyLinearVelocity = Vector3.new(
                                            math.random(- 1500, 1500), 2500, math.random(- 1500, 1500))
									end
								end
							end
						elseif _G.nukePhase == 1 and (os.clock() - _G.nukeTime > 0.4) then
							_G.nukePhase = 2
							for _, plr in ipairs(Players:GetPlayers()) do
								if plr ~= lp and plr.Character then
									local h = plr.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
									if h then
										h.AssemblyLinearVelocity = Vector3.new(
                                            math.random(- 1000, 1000), - 3000, math.random(- 1000, 1000))
									end
								end
							end
						end
					elseif currentMode == "STASIS" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						for _, plr in ipairs(Players:GetPlayers()) do
							if plr ~= lp and plr.Character then
								local h = plr.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
								if h then
									h.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
									h.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
								end
							end
						end
					elseif currentMode == "EXTERMINATION" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						for _, plr in ipairs(Players:GetPlayers()) do
							if plr ~= lp and plr.Character then
								local h = plr.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
								if h then
									h.CFrame = EXTREME_VOID_CFRAME
									h.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
								end
							end
						end
					elseif currentMode == "JUDGEMENT" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						for _, plr in ipairs(Players:GetPlayers()) do
							if plr ~= lp and plr.Character then
								local h = plr.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
								if h then
									h.AssemblyLinearVelocity = Vector3.new(
                                        math.random(- 1500, 1500), - 3000, math.random(- 1500, 1500))
									h.AssemblyAngularVelocity = Vector3.new(3000, 3000, 3000)
								end
							end
						end
					elseif currentMode == "EXTINCTION" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						for _, plr in ipairs(Players:GetPlayers()) do
							if plr ~= lp and plr.Character then
								local h = plr.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
								if h then
									h.CFrame = EXTREME_VOID_CFRAME
									h.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
									h.AssemblyAngularVelocity = Vector3.new(5000, 5000, 5000)
								end
							end
						end
					elseif currentMode == "RUPTURE" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						targethrp.AssemblyLinearVelocity = Vector3.new(
                            math.random(- 5000, 5000), math.random(- 5000, 5000), math.random(- 5000, 5000))
						targethrp.AssemblyAngularVelocity = Vector3.new(
                            math.random(- 5000, 5000), math.random(- 5000, 5000), math.random(- 5000, 5000))
					elseif currentMode == "IMPLODE" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						for _, plr in ipairs(Players:GetPlayers()) do
							if plr ~= lp and plr.Character then
								local h = plr.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
								if h then
									h.CFrame = CFrame.new(hrp.Position.X, hrp.Position.Y, hrp.Position.Z)
									h.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
									h.AssemblyAngularVelocity = Vector3.new(4000, 4000, 4000)
								end
							end
						end
					elseif currentMode == "GODSLAYER" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						targethrp.CFrame = CFrame.new(targethrp.Position.X, - 10000, targethrp.Position.Z)
						targethrp.AssemblyLinearVelocity = Vector3.new(0, - 5000, 0)
						targethrp.AssemblyAngularVelocity = Vector3.new(5000, 5000, 5000)
					elseif currentMode == "RAGNAROK" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						if _G.nukePhase == 0 then
							_G.nukePhase = 1
							_G.nukeTime = os.clock()
							for _, plr in ipairs(Players:GetPlayers()) do
								if plr ~= lp and plr.Character then
									local h = plr.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
									if h then
										h.AssemblyLinearVelocity = Vector3.new(
                                            math.random(- 3000, 3000), 5000, math.random(- 3000, 3000))
										h.AssemblyAngularVelocity = Vector3.new(4000, 4000, 4000)
									end
								end
							end
						elseif _G.nukePhase == 1 and (os.clock() - _G.nukeTime > 0.5) then
							_G.nukePhase = 2
							for _, plr in ipairs(Players:GetPlayers()) do
								if plr ~= lp and plr.Character then
									local h = plr.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
									if h then
										h.AssemblyLinearVelocity = Vector3.new(
                                            math.random(- 2000, 2000), - 5000, math.random(- 2000, 2000))
									end
								end
							end
						end
					elseif currentMode == "APOCALYPSE" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						for _, plr in ipairs(Players:GetPlayers()) do
							if plr ~= lp and plr.Character then
								local h = plr.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
								if h then
									h.CFrame = EXTREME_VOID_CFRAME
									h.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
									h.AssemblyAngularVelocity = Vector3.new(8000, 8000, 8000)
								end
							end
						end
					end
				end)
				if os.clock() - interactTime > 2.0 then
					break
				end
			else
				pcall(function()
					if currentMode == "ABYSS" then
						hrp.CFrame = targethrp.CFrame
						hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					elseif currentMode == "PURGATORY" then
						workspace.FallenPartsDestroyHeight = 0 / 1 / 0
						local preVoidCFrame = CFrame.new(originalPos.Position.X, (OrgDestroyHeight or originalDestroyHeight or - 500) - 25, originalPos.Position.Z)
						hrp.CFrame = preVoidCFrame
						hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
						targethrp.CFrame = handle.CFrame
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					elseif currentMode == "REPEL" or currentMode == "ATTRACT" or currentMode == "HURL" or currentMode == "CRUSH" or currentMode == "OBLITERATE" or currentMode == "IMPACT" or currentMode == "CONDENSE" or currentMode == "HELIX" or currentMode == "MAELSTROM" or currentMode == "COLLAPSE" or currentMode == "FRAGMENT" or currentMode == "HYPERDRIVE" or currentMode == "EVENTHORIZON" or currentMode == "ARMAGEDDON" or currentMode == "STASIS" or currentMode == "EXTERMINATION" or currentMode == "JUDGEMENT" or currentMode == "EXTINCTION" or currentMode == "RUPTURE" or currentMode == "IMPLODE" or currentMode == "GODSLAYER" or currentMode == "RAGNAROK" or currentMode == "APOCALYPSE" or currentMode == "WHIRLPOOL" or currentMode == "SUPERNOVA" or currentMode == "BANISH" or currentMode == "GRAVITON" or currentMode == "ROTOR" or currentMode == "CATACLYSM" or currentMode == "INVERT" or currentMode == "SATELLITE" or currentMode == "ASCENSION" or currentMode == "CHAOS" or currentMode == "SEIZURE" or currentMode == "ABYSSAL" or currentMode == "UPDRAFT" or currentMode == "DOWNBURST" or currentMode == "CYCLONE" or currentMode == "ANNIHILATOR" or currentMode == "CATAPULT" or currentMode == "REBOUND" or currentMode == "NULLIFY" then
						hrp.CFrame = targethrp.CFrame
						hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					else
						targethrp.CFrame = handle.CFrame
						targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
						hrp.CFrame = originalPos
						hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					end
				end)
			end
		else
			break
		end
	until Tool.Parent == workspace
	workspace.FallenPartsDestroyHeight = originalDestroyHeight
	if noclipConn then
		noclipConn:Disconnect()
	end
	if currentMode == "SUMMON" then
		if hrp and originalPos then
			pcall(function()
				hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
				hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
				hrp.CFrame = originalPos
				targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
				targethrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
				targethrp.CFrame = originalPos
			end)
			task.wait(0.15)
		end
	else
		if hrp and originalPos then
			hrp.CFrame = originalPos
			RunService.Heartbeat:Wait()
		end
	end
	_G.fireworkPhase = 0
	_G.fireworkTime = 0
	_G.meteorPhase = 0
	_G.meteorTime = 0
	_G.nukePhase = 0
	_G.nukeTime = 0
	lp.Character = nil
	return true
end

local function ExecuteSequence(targetName)
	if isProcessing then
		return
	end
	local char = lp.Character
	if not char or not char:FindFirstChildOfClass("Humanoid") then
		return "NO CHAR"
	end
	isProcessing = true
	local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	originalPos = hrp and hrp.CFrame or nil
	allowTeleportBack = true
	local successStatus = mainRun(targetName)
	if not successStatus or successStatus == "NO TOOL" then
		isProcessing = false
		originalPos = nil
		allowTeleportBack = false
		_G.fireworkPhase = 0
		_G.fireworkTime = 0
		_G.meteorPhase = 0
		_G.meteorTime = 0
		_G.nukePhase = 0
		_G.nukeTime = 0
		return (successStatus == "NO TOOL") and "NO TOOL" or "NOT FOUND"
	end
	lp.Character = nil
	if currentMode == "SUMMON" then
		FastRespawn()
	else
		ForceServerReset()
	end
	task.wait(0.05)
	local deadline = os.clock() + 0.2
	while not lp.Character and os.clock() < deadline do
		task.wait(0.02)
	end
	if allowTeleportBack and originalPos and lp.Character then
		local newChar = lp.Character
		local h = newChar:FindFirstChild("HumanoidRootPart") :: BasePart?
		if h then
			h.CFrame = originalPos
			h.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
			h.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
		end
	end
	originalPos = nil
	allowTeleportBack = false
	isProcessing = false
	task.wait(0.05)
	return "SUCCESS"
end

local function ResolveTargets(arg, count)
	count = count or 1
	local targets = {}
	if arg == "all" then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= lp and plr.Character then
				table.insert(targets, plr.Name)
			end
		end
		for i = # targets, 2, - 1 do
			local j = math.random(i)
			targets[i], targets[j] = targets[j], targets[i]
		end
	elseif arg == "random" then
		local all = {}
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= lp and plr.Character then
				table.insert(all, plr.Name)
			end
		end
		for _ = 1, math.min(count, # all) do
			local idx = math.random(1, # all)
			table.insert(targets, table.remove(all, idx))
		end
	elseif arg == "nearest" then
		local candidates = {}
		local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if hrp then
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= lp and plr.Character then
					local thrp = plr.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
					if thrp then
						table.insert(candidates, {
							name = plr.Name,
							dist = (hrp.Position - thrp.Position).Magnitude
						})
					end
				end
			end
			table.sort(candidates, function(a, b)
				return a.dist < b.dist
			end)
			for i = 1, math.min(count, # candidates) do
				table.insert(targets, candidates[i].name)
			end
		end
	else
		table.insert(targets, arg)
	end
	return targets
end

local function SetMode(mode)
	currentMode = mode
	_G.fireworkPhase = 0
	_G.fireworkTime = 0
	_G.meteorPhase = 0
	_G.meteorTime = 0
	_G.nukePhase = 0
	_G.nukeTime = 0
end

local function RunCommand(mode, arg, count)
	if not arg or arg == "" then
		return
	end
	SetMode(mode)
	local targets = ResolveTargets(arg, count or 1)
	if # targets == 0 then
		return
	end
	for _, name in ipairs(targets) do
		ExecuteSequence(name)
		task.wait(0.03)
	end
end

local function PrintPage(page)
	local modes = page == 1 and MODES_PAGE1 or (page == 2 and MODES_PAGE2 or MODES_PAGE3)
	local soon = page == 1 and SOON_PAGE1 or (page == 2 and SOON_PAGE2 or SOON_PAGE3)
	local list = {}
	for k in pairs(modes) do
		table.insert(list, ";" .. k .. " [PRESENT]")
	end
	for k in pairs(soon) do
		table.insert(list, ";" .. k .. " [" .. (IS_OWNER and "OWNER" or "SOON") .. "]")
	end
	table.sort(list)
	print("[ToolVoid] Page " .. page .. ": " .. table.concat(list, " "))
end

local function PrintCredits()
	print("[ToolVoid] Special thanks to testers: " .. table.concat(TESTERS, ", "))
end

local function Print2027()
	print("+----------------------------------------------------------+")
	print("|                                                          |")
	print("|                     T O O L V O I D                      |")
	print("|                  N E X T   G E N E R A T I O N           |")
	print("|                          2 0 2 7                         |")
	print("|                                                          |")
	print("+----------------------------------------------------------+")
	print("|   STATUS          IN DEVELOPMENT                         |")
	print("|   BASE            v5.1.0-BETA - PRESENT                  |")
	print("|   ERA             2027 // NEW GENERATION                 |")
	print("|   AUTHOR          R_scripters                            |")
	print("+----------------------------------------------------------+")
	print("|   UPCOMING - THE NEXT ERA                                |")
	print("|   [ SOON ]   judgement    mass verdict across players    |")
	print("|   [ SOON ]   extinction   erase all entities from server |")
	print("|   [ SOON ]   rupture      tear physics from single touch |")
	print("|   [ SOON ]   implode      collapse all into one point    |")
	print("|   [ SOON ]   godslayer    ignore all defenses, hit thru  |")
	print("|   [ SOON ]   ragnarok     full server-wide cataclysm     |")
	print("|   [ SOON ]   apocalypse   end-of-session wipe            |")
	print("+----------------------------------------------------------+")
	print("|   Special thanks to testers:                             |")
	print("|   @rbx_le_go89   @aa_4444   @flute_player                |")
	print("+----------------------------------------------------------+")
end

lp.Chatted:Connect(function(message)
	if message:sub(1, 1) == "?" then
		local cmd = message:sub(2):lower()
		if cmd == "page1" or cmd == "page2" or cmd == "page3" then
			PAGE = tonumber(cmd:sub(5))
			PrintPage(PAGE)
			return
		elseif cmd == "help" then
			print("[ToolVoid] " .. VERSION .. " | ?page1 ?page2 ?page3 ?help ?ver ?credits ?2027")
			PrintPage(PAGE)
			return
		elseif cmd == "ver" then
			print("[ToolVoid] " .. VERSION .. " by " .. AUTHOR)
			return
		elseif cmd == "credits" then
			PrintCredits()
			return
		elseif cmd == "2027" then
			Print2027()
			return
		end
	end
	local command, rest = message:match("^;(%w+)%s+(.+)$")
	if not command or not rest then
		return
	end
	command = command:lower()
	local parts = {}
	for p in rest:gmatch("%S+") do
		table.insert(parts, p)
	end
	local arg = (parts[1] or ""):lower()
	local count = tonumber(parts[2]) or 1
	local modes = PAGE == 1 and MODES_PAGE1 or (PAGE == 2 and MODES_PAGE2 or MODES_PAGE3)
	local soon = PAGE == 1 and SOON_PAGE1 or (PAGE == 2 and SOON_PAGE2 or SOON_PAGE3)
	if soon[command] then
		if IS_OWNER then
			RunCommand(soon[command], arg, count)
		else
			print("[ToolVoid] " .. soon[command] .. " — SOON, not implemented yet.")
		end
		return
	end
	local mode = modes[command]
	if mode then
		RunCommand(mode, arg, count)
	else
		print("[ToolVoid] Mode '" .. command .. "' not on page " .. PAGE)
	end
end)

print("[ToolVoid] " .. VERSION .. " loaded. Author: " .. AUTHOR)
PrintCredits()
PrintPage(1)
print("Use ?page1 / ?page2 / ?page3. ?help, ?ver, ?credits, ?2027.")

--=====================================================================
-- GUI
--=====================================================================

local CoreGui = game:GetService("CoreGui")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local old = CoreGui:FindFirstChild("RToolKit")
if old then old:Destroy() end

local COL = {
	bg      = Color3.fromRGB(19, 19, 19),
	panel   = Color3.fromRGB(27, 27, 27),
	side    = Color3.fromRGB(15, 15, 15),
	row     = Color3.fromRGB(31, 31, 31),
	hover   = Color3.fromRGB(39, 39, 39),
	active  = Color3.fromRGB(32, 46, 34),
	accent  = Color3.fromRGB(76, 217, 100),
	text    = Color3.fromRGB(228, 228, 228),
	muted   = Color3.fromRGB(118, 118, 118),
	dim     = Color3.fromRGB(88, 88, 88),
	line    = Color3.fromRGB(42, 42, 42),
}

local function New(class: string, props: { [string]: any }, parent: Instance?): any
	local o = Instance.new(class) :: any
	for k, v in pairs(props) do
		if k ~= "Parent" then
			o[k] = v
		end
	end
	if parent then
		o.Parent = parent
	end
	return o
end

local function Corner(parent: Instance, r: number?)
	New("UICorner", { CornerRadius = UDim.new(0, r or 6) }, parent)
end

local function Stroke(parent: Instance, color: Color3?, thickness: number?)
	New("UIStroke", { Color = color or COL.line, Thickness = thickness or 1 }, parent)
end

local KEYWORDS: { [string]: boolean } = { all = true, random = true, nearest = true }

local function CollectMatches(query: string): { { player: Player, score: number } }
	local out = {}
	if type(query) ~= "string" or query == "" then
		return out
	end
	local q = query:lower():gsub("^%s+", ""):gsub("%s+$", ""):gsub("^@", "")
	if q == "" then
		return out
	end
	local paren = q:match("%((@?[%w_]+)%)$")
	if paren then
		q = paren:gsub("^@", "")
	end
	for _, a in ipairs(Players:GetPlayers()) do
		if a ~= lp then
			local un, dn = a.Name:lower(), a.DisplayName:lower()
			local score = 0
			if un == q or dn == q then
				score = 4
			elseif un:sub(1, #q) == q or dn:sub(1, #q) == q then
				score = 3
			elseif un:find(q, 1, true) or dn:find(q, 1, true) then
				score = 2
			end
			if score > 0 then
				table.insert(out, { player = a, score = score })
			end
		end
	end
	table.sort(out, function(x, y)
		return x.score > y.score
	end)
	return out
end

local function FindUniquePlayer(query: string): (Player?, number)
	local matches = CollectMatches(query)
	if #matches == 0 then
		return nil, 0
	end
	local best = matches[1].score
	local tied = 0
	for _, entry in ipairs(matches) do
		if entry.score == best then
			tied += 1
		else
			break
		end
	end
	if tied == 1 then
		return matches[1].player, 1
	end
	return nil, tied
end

local gui = New("ScreenGui", {
	Name = "RToolKit",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 999,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
local okParent = pcall(function()
	gui.Parent = CoreGui
end)
if not okParent or not gui.Parent then
	gui.Parent = lp:WaitForChild("PlayerGui")
end

local toastHolder = New("Frame", {
	Name = "Toasts",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -28),
	Size = UDim2.new(0, 300, 0, 10),
	BackgroundTransparency = 1,
	ZIndex = 50,
}, gui)
New("UIListLayout", {
	SortOrder = Enum.SortOrder.LayoutOrder,
	VerticalAlignment = Enum.VerticalAlignment.Bottom,
	Padding = UDim.new(0, 6),
}, toastHolder)

local toastOrder = 0
local function Toast(title: string, text: string, color: Color3?)
	toastOrder = toastOrder + 1
	local f = New("Frame", {
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundColor3 = COL.panel,
		BorderSizePixel = 0,
		LayoutOrder = toastOrder,
		ZIndex = 51,
	}, toastHolder)
	Corner(f, 6)
	Stroke(f, color or COL.line)
	New("Frame", {
		Size = UDim2.new(0, 3, 1, -12),
		Position = UDim2.new(0, 8, 0, 6),
		BackgroundColor3 = color or COL.accent,
		BorderSizePixel = 0,
		ZIndex = 52,
	}, f)
	New("TextLabel", {
		Text = title,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = COL.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 18, 0, 6),
		Size = UDim2.new(1, -26, 0, 14),
		ZIndex = 52,
	}, f)
	New("TextLabel", {
		Text = text,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = COL.muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 18, 0, 21),
		Size = UDim2.new(1, -26, 0, 14),
		ZIndex = 52,
	}, f)

	task.delay(3.2, function()
		if not f.Parent then
			return
		end
		local out = TweenService:Create(f, TweenInfo.new(0.25), { BackgroundTransparency = 1 })
		out:Play()
		for _, c in ipairs(f:GetDescendants()) do
			if c:IsA("TextLabel") then
				TweenService:Create(c, TweenInfo.new(0.25), { TextTransparency = 1 }):Play()
			end
		end
		out.Completed:Wait()
		f:Destroy()
	end)
end

local main = New("Frame", {
	Name = "Main",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.new(0, 560, 0, 350),
	BackgroundColor3 = COL.bg,
	BorderSizePixel = 0,
}, gui)
Corner(main, 8)
Stroke(main, COL.line)

local scale = New("UIScale", {}, main)
local function Fit()
	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	scale.Scale = math.clamp(math.min(vp.X / 660, vp.Y / 450), 0.5, 1)
end
Fit()
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(Fit)
end

local topBar = New("Frame", {
	Name = "TopBar",
	Size = UDim2.new(1, 0, 0, 34),
	BackgroundTransparency = 1,
}, main)

New("TextLabel", {
	Text = "R-",
	Font = Enum.Font.GothamBlack,
	TextSize = 15,
	TextColor3 = COL.accent,
	TextXAlignment = Enum.TextXAlignment.Left,
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 14, 0, 0),
	Size = UDim2.new(0, 22, 1, 0),
}, topBar)

New("TextLabel", {
	Text = "TOOLKIT",
	Font = Enum.Font.GothamBlack,
	TextSize = 15,
	TextColor3 = COL.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 36, 0, 0),
	Size = UDim2.new(0, 90, 1, 0),
}, topBar)

New("TextLabel", {
	Text = VERSION,
	Font = Enum.Font.Gotham,
	TextSize = 10,
	TextColor3 = COL.muted,
	TextXAlignment = Enum.TextXAlignment.Left,
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 118, 0, 0),
	Size = UDim2.new(0, 96, 1, 0),
}, topBar)

if IS_OWNER then
	local badge = New("TextLabel", {
		Text = "OWNER",
		Font = Enum.Font.GothamBold,
		TextSize = 9,
		TextColor3 = COL.accent,
		BackgroundColor3 = COL.active,
		TextXAlignment = Enum.TextXAlignment.Center,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 200, 0.5, -8),
		Size = UDim2.new(0, 44, 0, 16),
	}, topBar)
	Corner(badge, 4)
end

local hideBtn = New("TextButton", {
	Text = "-",
	Font = Enum.Font.GothamBold,
	TextSize = 16,
	TextColor3 = COL.muted,
	BackgroundTransparency = 1,
	Position = UDim2.new(1, -52, 0, 0),
	Size = UDim2.new(0, 26, 1, 0),
}, topBar)

local closeBtn = New("TextButton", {
	Text = "x",
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	TextColor3 = COL.muted,
	BackgroundTransparency = 1,
	Position = UDim2.new(1, -26, 0, 0),
	Size = UDim2.new(0, 26, 1, 0),
}, topBar)

New("Frame", {
	Size = UDim2.new(1, -24, 0, 1),
	Position = UDim2.new(0, 12, 1, -1),
	BackgroundColor3 = COL.line,
	BorderSizePixel = 0,
}, topBar)

local dragging, dragStart, startPos
topBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = main.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

UIS.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		main.Position = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + delta.X,
			startPos.Y.Scale, startPos.Y.Offset + delta.Y
		)
	end
end)

local body = New("Frame", {
	Size = UDim2.new(1, 0, 1, -34),
	Position = UDim2.new(0, 0, 0, 34),
	BackgroundTransparency = 1,
}, main)

local sidebar = New("Frame", {
	Size = UDim2.new(0, 176, 1, 0),
	BackgroundColor3 = COL.side,
	BorderSizePixel = 0,
}, body)
Corner(sidebar, 8)

local navList = New("Frame", {
	Size = UDim2.new(1, 0, 1, -34),
	Position = UDim2.new(0, 0, 0, 8),
	BackgroundTransparency = 1,
}, sidebar)
New("UIListLayout", {
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 2),
}, navList)
New("UIPadding", {
	PaddingLeft = UDim.new(0, 8),
	PaddingRight = UDim.new(0, 8),
}, navList)

New("TextLabel", {
	Text = "RightShift toggles",
	Font = Enum.Font.Gotham,
	TextSize = 9,
	TextColor3 = COL.muted,
	TextXAlignment = Enum.TextXAlignment.Left,
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 16, 1, -24),
	Size = UDim2.new(1, -24, 0, 16),
}, sidebar)

local navRows: { [string]: { row: TextButton, bar: Frame, label: TextLabel } } = {}
local selectedCat = "Target"

local function NavDivider(text: string, order: number)
	local l = New("TextLabel", {
		Text = string.upper(text),
		Font = Enum.Font.GothamBold,
		TextSize = 9,
		TextColor3 = COL.dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 20),
		LayoutOrder = order,
	}, navList)
	New("UIPadding", { PaddingLeft = UDim.new(0, 6) }, l)
end

local function NavRow(name: string, order: number, onClick: () -> ())
	local row = New("TextButton", {
		Text = "",
		BackgroundColor3 = COL.side,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 30),
		LayoutOrder = order,
		AutoButtonColor = false,
	}, navList)
	Corner(row, 5)

	local bar = New("Frame", {
		Size = UDim2.new(0, 2, 0, 16),
		Position = UDim2.new(0, 0, 0.5, -8),
		BackgroundColor3 = COL.accent,
		BorderSizePixel = 0,
		Visible = false,
	}, row)

	local label = New("TextLabel", {
		Text = name,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = COL.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 14, 0, 0),
		Size = UDim2.new(1, -22, 1, 0),
	}, row)

	row.MouseEnter:Connect(function()
		local parts = navRows[selectedCat]
		if not parts or parts.row ~= row then
			row.BackgroundColor3 = COL.hover
		end
	end)
	row.MouseLeave:Connect(function()
		local parts = navRows[selectedCat]
		if not parts or parts.row ~= row then
			row.BackgroundColor3 = COL.side
		end
	end)
	row.MouseButton1Click:Connect(onClick)

	navRows[name] = { row = row, bar = bar, label = label }
	return navRows[name]
end

local content = New("Frame", {
	Size = UDim2.new(1, -184, 1, 0),
	Position = UDim2.new(0, 184, 0, 0),
	BackgroundColor3 = COL.panel,
	BorderSizePixel = 0,
}, body)
Corner(content, 8)

local header = New("Frame", {
	Size = UDim2.new(1, 0, 0, 40),
	BackgroundTransparency = 1,
}, content)
local headerTitle = New("TextLabel", {
	Text = "",
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	TextColor3 = COL.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 16, 0, 0),
	Size = UDim2.new(1, -32, 1, 0),
}, header)
local headerCount = New("TextLabel", {
	Text = "",
	Font = Enum.Font.Gotham,
	TextSize = 10,
	TextColor3 = COL.muted,
	TextXAlignment = Enum.TextXAlignment.Right,
	BackgroundTransparency = 1,
	Position = UDim2.new(1, -140, 0, 0),
	Size = UDim2.new(0, 128, 1, 0),
}, header)
New("Frame", {
	Size = UDim2.new(1, -24, 0, 1),
	Position = UDim2.new(0, 12, 1, -1),
	BackgroundColor3 = COL.line,
	BorderSizePixel = 0,
}, header)

local list = New("ScrollingFrame", {
	Size = UDim2.new(1, -24, 1, -52),
	Position = UDim2.new(0, 12, 0, 46),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = COL.line,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, content)
New("UIListLayout", {
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 3),
}, list)

local order = 0
local function NextOrder(): number
	order = order + 1
	return order
end

local function ClearList()
	for _, c in ipairs(list:GetChildren()) do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
end

local function Section(text: string)
	local l = New("TextLabel", {
		Text = string.upper(text),
		Font = Enum.Font.GothamBold,
		TextSize = 9,
		TextColor3 = COL.muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 20),
		LayoutOrder = NextOrder(),
	}, list)
	New("UIPadding", { PaddingLeft = UDim.new(0, 4) }, l)
end

local function Line(text: string, size: number?, color: Color3?, font: Enum.Font?)
	local l = New("TextLabel", {
		Text = text,
		Font = font or Enum.Font.Gotham,
		TextSize = size or 11,
		TextColor3 = color or COL.muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 16),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = NextOrder(),
	}, list)
	New("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }, l)
	return l
end

local function Row(text: string, onClick: () -> (), rightText: string?, isActive: boolean?, isLocked: boolean?)
	local row = New("TextButton", {
		Text = "",
		BackgroundColor3 = isActive and COL.active or COL.row,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 30),
		LayoutOrder = NextOrder(),
		AutoButtonColor = false,
	}, list)
	Corner(row, 5)

	New("TextLabel", {
		Text = text,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = isLocked and COL.dim or (isActive and COL.accent or COL.text),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 12, 0, 0),
		Size = UDim2.new(1, -60, 1, 0),
	}, row)

	if rightText then
		New("TextLabel", {
			Text = rightText,
			Font = Enum.Font.GothamBold,
			TextSize = 9,
			TextColor3 = isLocked and COL.dim or (isActive and COL.accent or COL.muted),
			TextXAlignment = Enum.TextXAlignment.Right,
			BackgroundTransparency = 1,
			Position = UDim2.new(1, -52, 0, 0),
			Size = UDim2.new(0, 40, 1, 0),
		}, row)
	end

	row.MouseEnter:Connect(function()
		if not isActive and not isLocked then
			row.BackgroundColor3 = COL.hover
		end
	end)
	row.MouseLeave:Connect(function()
		if not isActive and not isLocked then
			row.BackgroundColor3 = COL.row
		end
	end)
	row.MouseButton1Click:Connect(function()
		onClick()
	end)

	return row
end

local targetMode = "Custom"
local typedTarget = ""
local listTarget: string? = nil
local targetCount = 1
local sourceButtons: { [string]: TextButton } = {}
local nameBox: TextBox? = nil
local countBox: TextBox? = nil

local function SetSource(mode: string)
	targetMode = mode
	for name, btn in pairs(sourceButtons) do
		local on = (name == mode)
		btn.BackgroundColor3 = on and COL.active or COL.row
		btn.TextColor3 = on and COL.accent or COL.text
	end
	headerCount.Text = (mode == "Random" or mode == "Nearest")
		and ("x" .. targetCount .. " targets") or ""
end

local function CurrentTarget(): string?
	if targetMode == "Nearest" then return "nearest" end
	if targetMode == "Random" then return "random" end
	if targetMode == "All" then return "all" end
	if typedTarget ~= "" then return typedTarget end
	if listTarget and listTarget ~= "" then return listTarget end
	return nil
end

local runQueue: { { mode: string, arg: string, count: number } } = {}
local pumping = false

local function PumpQueue()
	if pumping then return end
	pumping = true
	task.spawn(function()
		while #runQueue > 0 do
			local job = table.remove(runQueue, 1)
			RunCommand(job.mode, job.arg, job.count)
			task.wait(0.05)
			local ch = lp.Character
			if not ch or not ch:FindFirstChildOfClass("Humanoid") then
				Toast("NO CHARACTER", "Waiting for respawn.", COL.accent)
			end
		end
		pumping = false
	end)
end

local function DoMode(mode: string)
	local arg = CurrentTarget()
	if not arg or arg == "" then
		Toast("NO TARGET", "Type a name or pick a player.", COL.accent)
		return
	end

	local resolved: Player? = nil
	if not KEYWORDS[arg] then
		local tied: number
		resolved, tied = FindUniquePlayer(arg)
		if not resolved then
			if tied and tied > 1 then
				Toast("AMBIGUOUS", tied .. " players match that name.", COL.accent)
			else
				Toast("NO MATCH", "'" .. arg .. "' is not online.", COL.accent)
			end
			return
		end
		arg = resolved.Name
	end

	local count = 1
	if targetMode == "Random" or targetMode == "Nearest" then
		count = math.clamp(targetCount, 1, 50)
	end

	table.insert(runQueue, { mode = mode, arg = arg, count = count })
	local depth = #runQueue + (pumping and 1 or 0)

	local line: string
	if resolved then
		line = resolved.DisplayName .. " (@" .. resolved.Name .. ")"
	elseif count > 1 then
		line = arg .. " x" .. count
	else
		line = arg
	end
	if depth > 1 then
		line = line .. " - queued #" .. depth
	end
	Toast(mode, line, COL.accent)

	PumpQueue()
end

local function SortedModes(modes: { [string]: string }): { string }
	local out = {}
	for _, mode in pairs(modes) do
		table.insert(out, mode)
	end
	table.sort(out)
	return out
end

local function PlayerList(): { Player }
	local out = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= lp then
			table.insert(out, p)
		end
	end
	table.sort(out, function(a, b)
		return a.DisplayName:lower() < b.DisplayName:lower()
	end)
	return out
end

local function ToolNames(): { string }
	local out = {}
	local packs = { lp.Backpack, lp.Character }
	for _, pack in ipairs(packs) do
		if pack then
			for _, item in ipairs(pack:GetChildren()) do
				if item:IsA("Tool") then
					table.insert(out, item.Name)
				end
			end
		end
	end
	table.sort(out)
	return out
end

local RenderTarget: () -> ()
local RenderUtility: () -> ()
local RenderCredits: () -> ()

local function SelectCategory(name: string)
	selectedCat = name
	for label, parts in pairs(navRows) do
		local on = (label == name)
		parts.row.BackgroundColor3 = on and COL.active or COL.side
		parts.label.TextColor3 = on and COL.accent or COL.text
		parts.bar.Visible = on
	end
	headerTitle.Text = name
	ClearList()
	order = 0
	sourceButtons = {}
	nameBox = nil
	countBox = nil
	headerCount.Text = ""

	if name == "Page 1" then
		for _, mode in ipairs(SortedModes(MODES_PAGE1)) do
			Row(mode, function() DoMode(mode) end, "RUN")
		end
		Section("Soon")
		for _, mode in ipairs(SortedModes(SOON_PAGE1)) do
			local locked = not IS_OWNER
			Row(mode, function()
				if locked then
					Toast("SOON", mode .. " is not implemented yet.", COL.accent)
				else
					DoMode(mode)
				end
			end, locked and "SOON" or "OWNER", false, locked)
		end
	elseif name == "Page 2" then
		for _, mode in ipairs(SortedModes(MODES_PAGE2)) do
			Row(mode, function() DoMode(mode) end, "RUN")
		end
		Section("Soon")
		for _, mode in ipairs(SortedModes(SOON_PAGE2)) do
			local locked = not IS_OWNER
			Row(mode, function()
				if locked then
					Toast("SOON", mode .. " is not implemented yet.", COL.accent)
				else
					DoMode(mode)
				end
			end, locked and "SOON" or "OWNER", false, locked)
		end
	elseif name == "Page 3" then
		for _, mode in ipairs(SortedModes(MODES_PAGE3)) do
			Row(mode, function() DoMode(mode) end, "RUN")
		end
		Section("Soon")
		for _, mode in ipairs(SortedModes(SOON_PAGE3)) do
			local locked = not IS_OWNER
			Row(mode, function()
				if locked then
					Toast("SOON", mode .. " is not implemented yet.", COL.accent)
				else
					DoMode(mode)
				end
			end, locked and "SOON" or "OWNER", false, locked)
		end
	elseif name == "Target" then
		RenderTarget()
	elseif name == "Credits" then
		RenderCredits()
	else
		RenderUtility()
	end
end

RenderTarget = function()
	Section("Target Source")
	local bar = New("Frame", {
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		LayoutOrder = NextOrder(),
	}, list)
	New("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 3),
	}, bar)

	for i, name in ipairs({ "Custom", "List", "Nearest", "Random", "All" }) do
		local key = (name == "List") and "Player List" or name
		local btn = New("TextButton", {
			Text = name,
			Font = Enum.Font.GothamMedium,
			TextSize = 10,
			TextColor3 = (targetMode == key) and COL.accent or COL.text,
			BackgroundColor3 = (targetMode == key) and COL.active or COL.row,
			BorderSizePixel = 0,
			Size = UDim2.new(0.2, -3, 1, 0),
			LayoutOrder = i,
			AutoButtonColor = false,
		}, bar)
		Corner(btn, 5)
		btn.MouseButton1Click:Connect(function()
			SetSource(key)
			if key == "Custom" and nameBox then
				nameBox:CaptureFocus()
			end
		end)
		sourceButtons[key] = btn
	end

	Section("Name")
	local box = New("TextBox", {
		Text = typedTarget,
		PlaceholderText = "username or display name...",
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = COL.text,
		PlaceholderColor3 = COL.muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundColor3 = COL.row,
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		Size = UDim2.new(1, 0, 0, 28),
		LayoutOrder = NextOrder(),
	}, list)
	Corner(box, 5)
	New("UIPadding", { PaddingLeft = UDim.new(0, 10) }, box)
	nameBox = box
	box.FocusLost:Connect(function()
		typedTarget = box.Text:gsub("^%s+", ""):gsub("%s+$", "")
		if typedTarget ~= "" then
			SetSource("Custom")
		end
	end)

	Section("Count (nearest / random)")
	local countField = New("TextBox", {
		Text = tostring(targetCount),
		PlaceholderText = "1",
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = COL.text,
		PlaceholderColor3 = COL.muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundColor3 = COL.row,
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		Size = UDim2.new(1, 0, 0, 26),
		LayoutOrder = NextOrder(),
	}, list)
	Corner(countField, 5)
	New("UIPadding", { PaddingLeft = UDim.new(0, 10) }, countField)
	countBox = countField
	countField.FocusLost:Connect(function()
		local n = tonumber(countField.Text) or 1
		targetCount = math.clamp(math.floor(n), 1, 50)
		countField.Text = tostring(targetCount)
		SetSource(targetMode)
	end)

	Section("Players")
	local players = PlayerList()
	for _, p in ipairs(players) do
		local active = (listTarget == p.Name)
		Row(p.DisplayName .. "  @" .. p.Name, function()
			listTarget = p.Name
			typedTarget = ""
			if nameBox then
				nameBox.Text = ""
			end
			SetSource("Player List")
			SelectCategory("Target")
		end, active and "SET" or nil, active)
	end
	if #players == 0 then
		Row("no other players", function() end)
	end

	Section("Tool")
	Row("Auto (first tool)", function()
		selectedToolName = nil
		SelectCategory("Target")
	end, selectedToolName == nil and "SET" or nil, selectedToolName == nil)
	for _, name in ipairs(ToolNames()) do
		local active = (selectedToolName == name)
		Row(name, function()
			selectedToolName = name
			SelectCategory("Target")
		end, active and "SET" or nil, active)
	end
end

RenderCredits = function()
	Section("Build")
	Line(VERSION .. "  -  " .. AUTHOR, 12, COL.text, Enum.Font.GothamBold)
	Line("STATUS  IN DEVELOPMENT", 11, COL.muted)
	Line("ERA  2027 // NEW GENERATION", 11, COL.muted)

	Section("Testers")
	for _, t in ipairs(TESTERS) do
		Line(t, 11, COL.text)
	end

	Section("Upcoming")
	for _, entry in ipairs({
		{ "JUDGEMENT", "mass verdict across players" },
		{ "EXTINCTION", "erase all entities from server" },
		{ "RUPTURE", "tear physics from single touch" },
		{ "IMPLODE", "collapse all into one point" },
		{ "GODSLAYER", "ignore all defenses, hit thru" },
		{ "RAGNAROK", "full server-wide cataclysm" },
		{ "APOCALYPSE", "end-of-session wipe" },
	}) do
		Line("[ SOON ]  " .. entry[1], 11, COL.dim, Enum.Font.GothamBold)
		Line(entry[2], 10, COL.muted)
	end

	Section("Console")
	Row("Print 2027 board", function()
		Print2027()
		Toast("PRINTED", "Board written to console.", COL.accent)
	end)
	Row("Print credits", function()
		PrintCredits()
		Toast("PRINTED", "Credits written to console.", COL.accent)
	end)
end

RenderUtility = function()
	Section("Session")
	Row("Force Respawn", function() ForceServerReset() end)
	Row("Fast Respawn", function() FastRespawn() end)
	Row("Remove Hats", function() RemoveHats() end)
	Section("Queue")
	Row("Unstick (clear busy + queue)", function()
		runQueue = {}
		pumping = false
		originalPos = nil
		allowTeleportBack = false
		isProcessing = false
		Toast("RESET", "Busy flag and queue cleared.", COL.accent)
	end)
	Section("Lists")
	Row("Refresh Players / Tools", function()
		SelectCategory("Target")
		Toast("REFRESHED", "Lists rebuilt.", COL.accent)
	end)
end

NavRow("Target", 1, function() SelectCategory("Target") end)
NavRow("Page 1", 2, function() SelectCategory("Page 1") end)
NavRow("Page 2", 3, function() SelectCategory("Page 2") end)
NavRow("Page 3", 4, function() SelectCategory("Page 3") end)
NavDivider("Misc", 5)
NavRow("Credits", 6, function() SelectCategory("Credits") end)
NavRow("Utility", 7, function() SelectCategory("Utility") end)

Players.PlayerAdded:Connect(function()
	if selectedCat == "Target" then
		SelectCategory("Target")
	end
end)
Players.PlayerRemoving:Connect(function(p)
	if p.Name == listTarget then
		listTarget = nil
	end
	if selectedCat == "Target" then
		task.defer(function() SelectCategory("Target") end)
	end
end)

local hidden = false
local function SetHidden(state: boolean)
	hidden = state
	main.Visible = not state
end

hideBtn.MouseButton1Click:Connect(function() SetHidden(true) end)
closeBtn.MouseButton1Click:Connect(function() SetHidden(true) end)

UIS.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.RightShift then
		SetHidden(not hidden)
	end
end)

local floatBtn = New("TextButton", {
	Text = "R",
	Font = Enum.Font.GothamBlack,
	TextSize = 13,
	TextColor3 = COL.accent,
	BackgroundColor3 = COL.panel,
	BorderSizePixel = 0,
	Position = UDim2.new(0, 16, 0, 90),
	Size = UDim2.new(0, 34, 0, 34),
	Visible = false,
}, gui)
Corner(floatBtn, 8)
Stroke(floatBtn, COL.line)
floatBtn.MouseButton1Click:Connect(function() SetHidden(false) end)

task.spawn(function()
	while gui.Parent do
		floatBtn.Visible = hidden
		task.wait(0.15)
	end
end)

SelectCategory("Target")
Toast("R-TOOLKIT " .. VERSION, "RightShift hides the window.", COL.accent)
