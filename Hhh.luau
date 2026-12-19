if _G.BasedCMDLoaded then
    print("[based-CMD] Already loaded. Skipping duplicate.")
    return
end
_G.BasedCMDLoaded = true

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")
local lp = Players.LocalPlayer

local VERSION = "v1.0.0"
local AUTHOR = "R_scripters"
local UPDATE = "based-CMD Multi | Home + cmds"

-- ============================================
-- ВСТАВЬ СВОЙ IMAGE ID СЮДА (после загрузки гифки в Roblox)
-- ============================================
local GIF_IMAGE_ID = "rbxassetid://0" -- ЗАМЕНИ НА СВОЙ ID
local GIF_FRAMES = 44
local GIF_FPS = 10
local GIF_ROWS = 7
local GIF_COLUMNS = 7

local currentMode = "BRING"
local selectedToolName = nil
local isProcessing = false
local originalPos = nil
local allowTeleportBack = false
local switchedToR6 = false
local OrgDestroyHeight = workspace.FallenPartsDestroyHeight or -500
local EXTREME_VOID_CFRAME = CFrame.new(9e9, 9999999, 9e9)

_G.fireworkPhase = 0
_G.fireworkTime = 0

local function FireServerCmd(...)
    return ReplicatedStorage:WaitForChild("01_server"):FireServer(...)
end
local function ForceServerReset() FireServerCmd("cmd", "-re") end
local function FastRespawn() FireServerCmd("cmd", "-rs") end
local function RemoveHats() FireServerCmd("cmd", "-ch") end
local function ChangeToR6() FireServerCmd("cmd", "-r6") end
local function ChangeToR15() FireServerCmd("cmd", "-r15") end

local function GetPlr(name)
    if not name or name == "" then return end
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
    if not target then return false end

    local targetchar = target.Character
    local targethrp = targetchar and targetchar:WaitForChild("HumanoidRootPart", 5)
    if not targethrp then return false end

    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local backpack = lp.Backpack
    if not char or not hrp then return false end

    local Tool = selectedToolName and
        (char:FindFirstChild(selectedToolName) or backpack:FindFirstChild(selectedToolName)) or
        (char:FindFirstChildOfClass("Tool") or backpack:FindFirstChildOfClass("Tool"))
    if not Tool then return "NO TOOL" end

    if char.Humanoid.RigType ~= Enum.HumanoidRigType.R6 then
        ChangeToR6()
        switchedToR6 = true
    end
    wait(.2)

    RemoveHats()
    local originalDestroyHeight = workspace.FallenPartsDestroyHeight

    char.Archivable = true
    local Clone = char:Clone()
    task.wait(0.05)
    lp.Character = Clone
    task.wait(0.1)
    lp.Character = char
    task.wait(0.1)

    if hrp then hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end
    if char:FindFirstChildOfClass("Humanoid") then
        char:FindFirstChildOfClass("Humanoid"):Destroy()
    end
    task.wait(0.05)
    local Humanoid = Instance.new("Humanoid")
    Humanoid.Parent = char
    task.wait(0.05)

    Tool.Grip = CFrame.new(0, 0, 0)
    Tool.Parent = char
    local handle = Tool:FindFirstChild("Handle")

    local noclipConn = RunService.Stepped:Connect(function()
        if char then
            for _, v in pairs(char:GetDescendants()) do
                if v:IsA("BasePart") then v.CanCollide = false end
            end
        end
    end)

    local hasInteracted = false
    local interactTime = 0
    local startTime = os.clock()

    repeat
        RunService.Stepped:Wait()
        if not Tool or not Tool:IsDescendantOf(game) then break end
        if Tool.Parent ~= char and Tool.Parent ~= targetchar and Tool.Parent ~= workspace then break end
        if not hasInteracted and (os.clock() - startTime > 2.0) then break end

        if targetchar and targethrp and hrp then
            if Tool.Parent == targetchar and not hasInteracted then
                hasInteracted = true
                interactTime = os.clock()
                if currentMode == "BRING" then
                    task.wait(0.08)
                    break
                else
                    task.wait(0.02)
                end
            end
            if hasInteracted then
                pcall(function()
                    if currentMode == "VOID" then
                        workspace.FallenPartsDestroyHeight = 0/1/0
                        local targetVoidCFrame = CFrame.new(hrp.Position.X, (OrgDestroyHeight or originalDestroyHeight or -500) - 25, hrp.Position.Z)
                        hrp.CFrame = targetVoidCFrame
                        targethrp.CFrame = targetVoidCFrame
                        targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    elseif currentMode == "EXTREME" then
                        workspace.FallenPartsDestroyHeight = 0/1/0
                        hrp.CFrame = EXTREME_VOID_CFRAME
                        targethrp.CFrame = EXTREME_VOID_CFRAME
                        targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    elseif currentMode == "BRING" then
                        if originalPos then
                            hrp.CFrame = originalPos
                            targethrp.CFrame = originalPos
                            targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                        end
                    elseif currentMode == "SPIN" then
                        workspace.FallenPartsDestroyHeight = 0/1/0
                        hrp.CFrame = targethrp.CFrame
                        targethrp.AssemblyAngularVelocity = Vector3.new(0, 300, 0)
                        targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    elseif currentMode == "FIREWORK" then
                        workspace.FallenPartsDestroyHeight = 0/1/0
                        hrp.CFrame = targethrp.CFrame
                        if _G.fireworkPhase == 0 then
                            _G.fireworkPhase = 1
                            _G.fireworkTime = os.clock()
                            targethrp.AssemblyLinearVelocity = Vector3.new(0, 500, 0)
                        elseif _G.fireworkPhase == 1 and (os.clock() - _G.fireworkTime > 0.5) then
                            _G.fireworkPhase = 2
                            targethrp.AssemblyLinearVelocity = Vector3.new(
                                math.random(-500, 500),
                                math.random(-500, 500),
                                math.random(-500, 500)
                            )
                        end
                    elseif currentMode == "EJECT" then
                        workspace.FallenPartsDestroyHeight = 0/1/0
                        hrp.CFrame = targethrp.CFrame
                        targethrp.AssemblyLinearVelocity = Vector3.new(
                            math.random(-1000, 1000),
                            0,
                            math.random(-1000, 1000)
                        )
                    elseif currentMode == "MAGNET" then
                        workspace.FallenPartsDestroyHeight = 0/1/0
                        targethrp.CFrame = hrp.CFrame * CFrame.new(0, 0, -5)
                        targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    elseif currentMode == "HELICOPTER" then
                        workspace.FallenPartsDestroyHeight = 0/1/0
                        hrp.CFrame = targethrp.CFrame
                        targethrp.AssemblyAngularVelocity = Vector3.new(0, 500, 0)
                        targethrp.AssemblyLinearVelocity = Vector3.new(0, 50, 0)
                    elseif currentMode == "EARTHQUAKE" then
                        workspace.FallenPartsDestroyHeight = 0/1/0
                        targethrp.CFrame = targethrp.CFrame * CFrame.new(
                            math.random(-1, 1),
                            math.random(-1, 1),
                            math.random(-1, 1)
                        )
                    elseif currentMode == "FLIP" then
                        workspace.FallenPartsDestroyHeight = 0/1/0
                        targethrp.CFrame = targethrp.CFrame * CFrame.Angles(math.pi, 0, 0)
                    elseif currentMode == "ORBIT" then
                        workspace.FallenPartsDestroyHeight = 0/1/0
                        local angle = (os.clock() - interactTime) * 10
                        targethrp.CFrame = hrp.CFrame * CFrame.new(math.cos(angle) * 10, 0, math.sin(angle) * 10)
                        targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    elseif currentMode == "LAUNCH" then
                        workspace.FallenPartsDestroyHeight = 0/1/0
                        targethrp.AssemblyLinearVelocity = Vector3.new(0, 2000, 0)
                    elseif currentMode == "PANIC" then
                        workspace.FallenPartsDestroyHeight = 0/1/0
                        targethrp.AssemblyLinearVelocity = Vector3.new(
                            math.random(-500, 500),
                            math.random(-500, 500),
                            math.random(-500, 500)
                        )
                    elseif currentMode == "DANCE" then
                        workspace.FallenPartsDestroyHeight = 0/1/0
                        targethrp.AssemblyAngularVelocity = Vector3.new(0, 600, 0)
                        targethrp.AssemblyLinearVelocity = Vector3.new(0, 10, 0)
                    end
                end)
                if os.clock() - interactTime > 2.0 then break end
            else
                pcall(function()
                    if currentMode == "EXTREME" then
                        hrp.CFrame = targethrp.CFrame
                        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    elseif currentMode == "VOID" then
                        workspace.FallenPartsDestroyHeight = 0/1/0
                        local preVoidCFrame = CFrame.new(originalPos.Position.X, (OrgDestroyHeight or originalDestroyHeight or -500) - 25, originalPos.Position.Z)
                        hrp.CFrame = preVoidCFrame
                        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                        targethrp.CFrame = handle.CFrame
                        targethrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    elseif currentMode == "SPIN" then
                        hrp.CFrame = targethrp.CFrame
                        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    elseif currentMode == "FIREWORK" then
                        hrp.CFrame = targethrp.CFrame
                        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    elseif currentMode == "EJECT" then
                        hrp.CFrame = targethrp.CFrame
                        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    elseif currentMode == "MAGNET" then
                        hrp.CFrame = targethrp.CFrame
                        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    elseif currentMode == "HELICOPTER" then
                        hrp.CFrame = targethrp.CFrame
                        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    elseif currentMode == "EARTHQUAKE" then
                        hrp.CFrame = targethrp.CFrame
                        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    elseif currentMode == "FLIP" then
                        hrp.CFrame = targethrp.CFrame
                        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    elseif currentMode == "ORBIT" then
                        hrp.CFrame = targethrp.CFrame
                        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    elseif currentMode == "LAUNCH" then
                        hrp.CFrame = targethrp.CFrame
                        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    elseif currentMode == "PANIC" then
                        hrp.CFrame = targethrp.CFrame
                        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    elseif currentMode == "DANCE" then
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
    if noclipConn then noclipConn:Disconnect() end

    if currentMode == "BRING" then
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

    lp.Character = nil
    return true
end

local function WaitForCharacterAdded(timeout)
    local deadline = os.clock() + (timeout or 0.2)
    local fired = false
    local conn = lp.CharacterAdded:Connect(function() fired = true end)
    while os.clock() < deadline and not fired do task.wait(0.02) end
    conn:Disconnect()
    return fired
end

local function ExecuteSequence(targetName)
    if isProcessing then return end
    local char = lp.Character
    if not char or not char:FindFirstChildOfClass("Humanoid") then return "NO CHAR" end

    isProcessing = true
    local hrp = char:FindFirstChild("HumanoidRootPart")
    originalPos = hrp and hrp.CFrame or nil
    allowTeleportBack = true

    local successStatus = mainRun(targetName)
    if not successStatus or successStatus == "NO TOOL" then
        isProcessing = false
        originalPos = nil
        allowTeleportBack = false
        _G.fireworkPhase = 0
        _G.fireworkTime = 0
        return (successStatus == "NO TOOL") and "NO TOOL" or "NOT FOUND"
    end

    lp.Character = nil

    if currentMode == "BRING" then
        FastRespawn()
    else
        ForceServerReset()
    end

    task.wait(0.05)

    local deadline = os.clock() + 0.2
    while not lp.Character and os.clock() < deadline do task.wait(0.02) end

    if allowTeleportBack and originalPos and lp.Character then
        local newChar = lp.Character
        local h = newChar:FindFirstChild("HumanoidRootPart")
        if h then
            h.CFrame = originalPos
            h.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            h.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
        end
    end

    if switchedToR6 then switchedToR6 = false; ChangeToR15() end
    originalPos = nil
    allowTeleportBack = false
    isProcessing = false
    task.wait(0.05)
    return "SUCCESS"
end

local function ResolveTargets(arg)
    local targets = {}
    if arg == "all" then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= lp and plr.Character then
                table.insert(targets, plr.Name)
            end
        end
        for i = #targets, 2, -1 do
            local j = math.random(i)
            targets[i], targets[j] = targets[j], targets[i]
        end
    elseif arg == "random" then
        local all = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= lp and plr.Character then table.insert(all, plr.Name) end
        end
        if #all > 0 then table.insert(targets, all[math.random(1, #all)]) end
    elseif arg == "nearest" then
        local nearest, minDist = nil, math.huge
        local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= lp and plr.Character then
                    local thrp = plr.Character:FindFirstChild("HumanoidRootPart")
                    if thrp then
                        local dist = (hrp.Position - thrp.Position).Magnitude
                        if dist < minDist then minDist = dist; nearest = plr end
                    end
                end
            end
        end
        if nearest then table.insert(targets, nearest.Name) end
    else
        table.insert(targets, arg)
    end
    return targets
end

local function SetMode(mode)
    currentMode = mode
    _G.fireworkPhase = 0
    _G.fireworkTime = 0
end

local function RunCommand(mode, arg)
    if not arg or arg == "" then return end
    SetMode(mode)
    local targets = ResolveTargets(arg)
    if #targets == 0 then return end
    for _, name in ipairs(targets) do
        ExecuteSequence(name)
        task.wait(0.03)
    end
end

-- ============================================
-- GUI (based-CMD Multi) — с гифкой (спрайт-лист)
-- ============================================
local function BuildGui()
    local old = CoreGui:FindFirstChild("basedCMDGui")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "basedCMDGui"
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.ResetOnSpawn = false
    gui.Parent = CoreGui

    local main = Instance.new("Frame", gui)
    main.Size = UDim2.new(0, 760, 0, 480)
    main.Position = UDim2.new(0.5, -380, 0.5, -240)
    main.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
    main.BackgroundTransparency = 0.05
    main.BorderSizePixel = 0
    main.ClipsDescendants = true
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 18)

    local sidebar = Instance.new("Frame", main)
    sidebar.Size = UDim2.new(0, 220, 1, 0)
    sidebar.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
    sidebar.BackgroundTransparency = 0.1
    sidebar.BorderSizePixel = 0
    Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 18)

    local logo = Instance.new("TextLabel", sidebar)
    logo.Size = UDim2.new(1, -20, 0, 40)
    logo.Position = UDim2.new(0, 10, 0, 10)
    logo.BackgroundTransparency = 1
    logo.Text = "based-CMD"
    logo.TextColor3 = Color3.fromRGB(255, 255, 255)
    logo.Font = Enum.Font.GothamBold
    logo.TextSize = 18
    logo.TextXAlignment = Enum.TextXAlignment.Left

    local tabs = Instance.new("Frame", sidebar)
    tabs.Size = UDim2.new(1, -20, 0, 200)
    tabs.Position = UDim2.new(0, 10, 0, 60)
    tabs.BackgroundTransparency = 1
    local tabLayout = Instance.new("UIListLayout", tabs)
    tabLayout.Padding = UDim.new(0, 6)

    local function makeTab(text, order)
        local btn = Instance.new("TextButton", tabs)
        btn.Size = UDim2.new(1, 0, 0, 36)
        btn.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
        btn.BackgroundTransparency = 0.3
        btn.BorderSizePixel = 0
        btn.Text = text
        btn.TextColor3 = Color3.fromRGB(200, 200, 210)
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 14
        btn.LayoutOrder = order
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
        return btn
    end

    local tabHome = makeTab("Home", 1)
    local tabCmds = makeTab("cmds", 2)

    local content = Instance.new("Frame", main)
    content.Size = UDim2.new(1, -240, 1, -20)
    content.Position = UDim2.new(0, 230, 0, 10)
    content.BackgroundTransparency = 1

    local homePage = Instance.new("Frame", content)
    homePage.Size = UDim2.new(1, 0, 1, 0)
    homePage.BackgroundTransparency = 1

    local card = Instance.new("Frame", homePage)
    card.Size = UDim2.new(1, -20, 0, 240)
    card.Position = UDim2.new(0, 10, 0, 10)
    card.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
    card.BackgroundTransparency = 0.1
    card.BorderSizePixel = 0
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 14)

    -- ============================================
    -- ГИФКА (спрайт-лист)
    -- ============================================
    local gifLabel = Instance.new("ImageLabel", card)
    gifLabel.Size = UDim2.new(1, 0, 1, 0)
    gifLabel.BackgroundTransparency = 1
    gifLabel.Image = GIF_IMAGE_ID
    gifLabel.ImageTransparency = 0.7
    gifLabel.ZIndex = 0
    gifLabel.ScaleType = Enum.ScaleType.Tile
    gifLabel.TileSize = UDim2.new(1 / GIF_COLUMNS, 0, 1 / GIF_ROWS, 0)

    local currentFrame = 0
    task.spawn(function()
        while gui.Parent do
            currentFrame = (currentFrame % GIF_FRAMES) + 1
            local col = (currentFrame - 1) % GIF_COLUMNS
            local row = math.floor((currentFrame - 1) / GIF_COLUMNS)
            gifLabel.ImageRectOffset = Vector2.new(col * 498, row * 306)
            gifLabel.ImageRectSize = Vector2.new(498, 306)
            task.wait(1 / GIF_FPS)
        end
    end)

    local gradient = Instance.new("UIGradient", card)
    gradient.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 40, 60)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(20, 20, 30)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 40, 60))
    }

    local title = Instance.new("TextLabel", card)
    title.Size = UDim2.new(1, -30, 0, 30)
    title.Position = UDim2.new(0, 15, 0, 15)
    title.BackgroundTransparency = 1
    title.Text = "WELCOME BACK, " .. lp.Name:upper()
    title.TextColor3 = Color3.fromRGB(180, 180, 190)
    title.Font = Enum.Font.Gotham
    title.TextSize = 12
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.ZIndex = 2

    local sub = Instance.new("TextLabel", card)
    sub.Size = UDim2.new(1, -30, 0, 80)
    sub.Position = UDim2.new(0, 15, 0, 50)
    sub.BackgroundTransparency = 1
    sub.Text = "based-CMD (Multi)\n" ..
        "Version: " .. VERSION .. "\n" ..
        "Author: " .. AUTHOR
    sub.TextColor3 = Color3.fromRGB(255, 255, 255)
    sub.Font = Enum.Font.GothamBold
    sub.TextSize = 22
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.TextYAlignment = Enum.TextYAlignment.Top
    sub.ZIndex = 2

    local desc = Instance.new("TextLabel", card)
    desc.Size = UDim2.new(1, -30, 0, 80)
    desc.Position = UDim2.new(0, 15, 0, 140)
    desc.BackgroundTransparency = 1
    desc.Text = "Multi-mode chat commands for Roblox.\n" ..
        "Bring, Extreme, Void, Spin, Firework, Eject,\n" ..
        "Magnet, Helicopter, Earthquake, Flip, Orbit, Launch,\n" ..
        "Panic, Dance, Test.\n" ..
        "All commands are chat-only. GUI for info."
    desc.TextColor3 = Color3.fromRGB(170, 170, 180)
    desc.Font = Enum.Font.Gotham
    desc.TextSize = 13
    desc.TextXAlignment = Enum.TextXAlignment.Left
    desc.TextYAlignment = Enum.TextYAlignment.Top
    desc.TextWrapped = true
    desc.ZIndex = 2

    local stats = Instance.new("Frame", homePage)
    stats.Size = UDim2.new(1, -20, 0, 70)
    stats.Position = UDim2.new(0, 10, 0, 260)
    stats.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
    stats.BackgroundTransparency = 0.1
    stats.BorderSizePixel = 0
    Instance.new("UICorner", stats).CornerRadius = UDim.new(0, 14)

    local function makeStat(text, pos)
        local label = Instance.new("TextLabel", stats)
        label.Size = UDim2.new(0, 120, 1, 0)
        label.Position = pos
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = Color3.fromRGB(230, 230, 240)
        label.Font = Enum.Font.GothamBold
        label.TextSize = 16
        label.TextXAlignment = Enum.TextXAlignment.Left
        return label
    end

    local fpsLabel = makeStat("FPS: 60", UDim2.new(0, 15, 0, 0))
    local pingLabel = makeStat("PING: --", UDim2.new(0, 160, 0, 0))
    local playersLabel = makeStat("PLAYERS: " .. #Players:GetPlayers(), UDim2.new(0, 310, 0, 0))

    local cmdsPage = Instance.new("Frame", content)
    cmdsPage.Size = UDim2.new(1, 0, 1, 0)
    cmdsPage.BackgroundTransparency = 1
    cmdsPage.Visible = false

    local cmdsBox = Instance.new("Frame", cmdsPage)
    cmdsBox.Size = UDim2.new(1, -20, 1, -20)
    cmdsBox.Position = UDim2.new(0, 10, 0, 10)
    cmdsBox.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
    cmdsBox.BackgroundTransparency = 0.1
    cmdsBox.BorderSizePixel = 0
    Instance.new("UICorner", cmdsBox).CornerRadius = UDim.new(0, 14)

    local cmdsText = Instance.new("TextLabel", cmdsBox)
    cmdsText.Size = UDim2.new(1, -20, 1, -20)
    cmdsText.Position = UDim2.new(0, 10, 0, 10)
    cmdsText.BackgroundTransparency = 1
    cmdsText.Text = "COMMANDS (use in chat):\n\n" ..
        ";bring <all|random|nearest|name>\n" ..
        ";extreme <...>\n" ..
        ";void <...>\n" ..
        ";spin <...>\n" ..
        ";firework <...>\n" ..
        ";eject <...>\n" ..
        ";magnet <...>\n" ..
        ";helicopter <...>\n" ..
        ";earthquake <...>\n" ..
        ";flip <...>\n" ..
        ";orbit <...>\n" ..
        ";launch <...>\n" ..
        ";panic <...>\n" ..
        ";dance <...>\n" ..
        ";test <...>"
    cmdsText.TextColor3 = Color3.fromRGB(230, 230, 240)
    cmdsText.Font = Enum.Font.Code
    cmdsText.TextSize = 14
    cmdsText.TextXAlignment = Enum.TextXAlignment.Left
    cmdsText.TextYAlignment = Enum.TextYAlignment.Top

    local function showPage(page)
        homePage.Visible = (page == "home")
        cmdsPage.Visible = (page == "cmds")
    end

    tabHome.MouseButton1Click:Connect(function() showPage("home") end)
    tabCmds.MouseButton1Click:Connect(function() showPage("cmds") end)

    local close = Instance.new("TextButton", main)
    close.Size = UDim2.new(0, 30, 0, 30)
    close.Position = UDim2.new(1, -40, 0, 10)
    close.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
    close.BorderSizePixel = 0
    close.Text = "X"
    close.TextColor3 = Color3.new(1, 1, 1)
    close.Font = Enum.Font.GothamBold
    close.TextSize = 16
    Instance.new("UICorner", close).CornerRadius = UDim.new(0, 8)
    close.MouseButton1Click:Connect(function() gui:Destroy() end)

    local toggle = Instance.new("TextButton", gui)
    toggle.Size = UDim2.new(0, 50, 0, 50)
    toggle.Position = UDim2.new(0, 10, 0, 10)
    toggle.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
    toggle.BorderSizePixel = 0
    toggle.Text = "CMD"
    toggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggle.Font = Enum.Font.GothamBold
    toggle.TextSize = 14
    Instance.new("UICorner", toggle).CornerRadius = UDim.new(0, 10)
    toggle.MouseButton1Click:Connect(function()
        main.Visible = not main.Visible
    end)

    main.Visible = false
end

BuildGui()

lp.Chatted:Connect(function(message)
    local command, arg = message:match("^;(%w+)%s+(.+)$")
    if not command or not arg then return end
    command = command:lower()
    arg = arg:lower()

    local modes = {
        bring = "BRING",
        extreme = "EXTREME",
        void = "VOID",
        spin = "SPIN",
        firework = "FIREWORK",
        eject = "EJECT",
        magnet = "MAGNET",
        helicopter = "HELICOPTER",
        earthquake = "EARTHQUAKE",
        flip = "FLIP",
        orbit = "ORBIT",
        launch = "LAUNCH",
        panic = "PANIC",
        dance = "DANCE",
        test = "EXTREME",
    }

    local mode = modes[command]
    if mode then
        RunCommand(mode, arg)
    end
end)

print("[based-CMD] v1.0.0 loaded. Author: R_scripters")
