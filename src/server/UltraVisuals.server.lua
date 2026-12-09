local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local OWNER_USERNAME = "nnnnjsxcnkjwdc"
local OWNER_DISPLAY_NAME = "Pizza_loveer"

local REMOTE_FOLDER_NAME = "UltraVisualsRemotes"
local REMOTE_NAME = "Presence"

local allowedCosmetics = {
    PurpleAura = true,
    PurplePet = true,
    AngelWings = true,
    RainbowTrail = true,
}

local sessions = {}
local lastRequest = {}

local remoteFolder = ReplicatedStorage:FindFirstChild(REMOTE_FOLDER_NAME)
if not remoteFolder then
    remoteFolder = Instance.new("Folder")
    remoteFolder.Name = REMOTE_FOLDER_NAME
    remoteFolder.Parent = ReplicatedStorage
end

local presenceRemote = remoteFolder:FindFirstChild(REMOTE_NAME)
if not presenceRemote then
    presenceRemote = Instance.new("RemoteEvent")
    presenceRemote.Name = REMOTE_NAME
    presenceRemote.Parent = remoteFolder
end

local function isOwner(player)
    return string.lower(player.Name) == string.lower(OWNER_USERNAME)
end

local function removeGeneratedCosmetics(character)
    for _, item in ipairs(character:GetDescendants()) do
        if string.sub(item.Name, 1, 3) == "UV_" then
            item:Destroy()
        end
    end
end

local function addPurpleAura(character, intensity)
    intensity = math.clamp(intensity or 0.5, 0, 1)
    local highlight = Instance.new("Highlight")
    highlight.Name = "UV_PurpleAura"
    highlight.Adornee = character
    highlight.FillColor = Color3.fromRGB(139, 92, 246)
    highlight.OutlineColor = Color3.fromRGB(196, 181, 253)
    highlight.FillTransparency = 0.92 - 0.32 * intensity
    highlight.OutlineTransparency = 0.5 - 0.45 * intensity
    highlight.DepthMode = Enum.HighlightDepthMode.Occluded
    highlight.Parent = character
end

local function addPet(character, root, intensity)
    intensity = math.clamp(intensity or 0.5, 0, 1)
    local pet = Instance.new("Part")
    pet.Name = "UV_PurplePet"
    pet.Shape = Enum.PartType.Ball
    local petSize = 0.55 + intensity * 0.85
    pet.Size = Vector3.new(petSize, petSize, petSize)
    pet.Material = Enum.Material.Neon
    pet.Color = Color3.fromRGB(168, 85, 247)
    pet.CanCollide = false
    pet.CanTouch = false
    pet.CanQuery = false
    pet.Massless = true
    pet.Anchored = false
    pet.CFrame = root.CFrame * CFrame.new(2.2, 1.15, 0.4)
    pet.Parent = character

    local weld = Instance.new("WeldConstraint")
    weld.Name = "UV_PetWeld"
    weld.Part0 = root
    weld.Part1 = pet
    weld.Parent = pet

    local light = Instance.new("PointLight")
    light.Name = "UV_PetLight"
    light.Color = pet.Color
    light.Range = 8
    light.Brightness = 0.2 + intensity
    light.Parent = pet
end

local function addWings(character, root, intensity)
    intensity = math.clamp(intensity or 0.5, 0, 1)
    for _, side in ipairs({-1, 1}) do
        local wing = Instance.new("WedgePart")
        wing.Name = side < 0 and "UV_LeftWing" or "UV_RightWing"
        wing.Size = Vector3.new(0.28, 1.1 + intensity * 1.2, 0.8 + intensity * 0.8)
        wing.Material = Enum.Material.Neon
        wing.Color = Color3.fromRGB(139, 92, 246)
        wing.Transparency = 0.12
        wing.CanCollide = false
        wing.CanTouch = false
        wing.CanQuery = false
        wing.Massless = true
        wing.Anchored = false
        wing.CFrame = root.CFrame
            * CFrame.new(side * 0.72, 0.75, 0.78)
            * CFrame.Angles(0, 0, math.rad(side * 24))
        wing.Parent = character

        local weld = Instance.new("WeldConstraint")
        weld.Name = "UV_WingWeld"
        weld.Part0 = root
        weld.Part1 = wing
        weld.Parent = wing
    end
end

local function addRainbowTrail(root, intensity)
    intensity = math.clamp(intensity or 0.5, 0, 1)
    local a0 = Instance.new("Attachment")
    a0.Name = "UV_TrailA"
    a0.Position = Vector3.new(-0.45, -0.85, 0.2)
    a0.Parent = root

    local a1 = Instance.new("Attachment")
    a1.Name = "UV_TrailB"
    a1.Position = Vector3.new(0.45, -0.85, 0.2)
    a1.Parent = root

    local trail = Instance.new("Trail")
    trail.Name = "UV_RainbowTrail"
    trail.Attachment0 = a0
    trail.Attachment1 = a1
    trail.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(192, 132, 252)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(129, 140, 248)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(236, 72, 153)),
    })
    trail.Lifetime = 0.2 + intensity * 0.65
    trail.LightEmission = 0.8
    trail.MinLength = 0.05
    trail.Parent = root
end

local function refreshTag(player)
    local character = player.Character
    if not character then
        return
    end

    local head = character:FindFirstChild("Head")
    if not head then
        return
    end

    local oldTag = head:FindFirstChild("UV_PlayerTag")
    if oldTag then
        oldTag:Destroy()
    end

    local state = sessions[player.UserId]
    local owner = isOwner(player)
    if not owner and (not state or not state.enabled) then
        return
    end

    local tag = Instance.new("BillboardGui")
    tag.Name = "UV_PlayerTag"
    tag.Adornee = head
    tag.AlwaysOnTop = true
    tag.MaxDistance = 160
    tag.Size = UDim2.fromOffset(250, 58)
    tag.StudsOffset = Vector3.new(0, 2.8, 0)
    tag.Parent = head

    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.BackgroundTransparency = 1
    title.Size = UDim2.new(1, 0, 0, 27)
    title.Position = UDim2.fromOffset(0, 0)
    title.Font = Enum.Font.GothamBold
    title.Text = owner and "👑 OWNER ULTRA VISUALS" or "✦ ULTRA VISUALS USER"
    title.TextColor3 = owner and Color3.fromRGB(196, 181, 253) or Color3.fromRGB(168, 130, 255)
    title.TextStrokeColor3 = Color3.fromRGB(35, 16, 55)
    title.TextStrokeTransparency = 0.18
    title.TextScaled = true
    title.Parent = tag

    local displayName = Instance.new("TextLabel")
    displayName.Name = "DisplayName"
    displayName.BackgroundTransparency = 1
    displayName.Size = UDim2.new(1, 0, 0, 24)
    displayName.Position = UDim2.fromOffset(0, 27)
    displayName.Font = Enum.Font.GothamMedium
    displayName.Text = owner and OWNER_DISPLAY_NAME or player.DisplayName
    displayName.TextColor3 = Color3.fromRGB(245, 240, 255)
    displayName.TextStrokeColor3 = Color3.fromRGB(30, 15, 45)
    displayName.TextStrokeTransparency = 0.25
    displayName.TextScaled = true
    displayName.Parent = tag
end

local function applyCosmetics(player)
    local state = sessions[player.UserId]
    local character = player.Character
    if not state or not character then
        return
    end

    removeGeneratedCosmetics(character)

    if not state.enabled then
        refreshTag(player)
        return
    end

    local root = character:FindFirstChild("HumanoidRootPart")
    if root then
        if state.cosmetics.PurpleAura then
            addPurpleAura(character, state.cosmetics.PurpleAura)
        end
        if state.cosmetics.PurplePet then
            addPet(character, root, state.cosmetics.PurplePet)
        end
        if state.cosmetics.AngelWings then
            addWings(character, root, state.cosmetics.AngelWings)
        end
        if state.cosmetics.RainbowTrail then
            addRainbowTrail(root, state.cosmetics.RainbowTrail)
        end
    end

    refreshTag(player)
end

local function onCharacterAdded(player, character)
    character:WaitForChild("HumanoidRootPart", 10)
    character:WaitForChild("Head", 10)
    task.wait(0.2)
    applyCosmetics(player)
end

Players.PlayerAdded:Connect(function(player)
    sessions[player.UserId] = {
        enabled = isOwner(player),
        cosmetics = {},
    }

    player.CharacterAdded:Connect(function(character)
        onCharacterAdded(player, character)
    end)

    if player.Character then
        task.spawn(onCharacterAdded, player, player.Character)
    end
end)

Players.PlayerRemoving:Connect(function(player)
    sessions[player.UserId] = nil
    lastRequest[player.UserId] = nil
end)

presenceRemote.OnServerEvent:Connect(function(player, action, enabled, cosmetics)
    if action ~= "Presence" or typeof(enabled) ~= "boolean" then
        return
    end

    local now = os.clock()
    if lastRequest[player.UserId] and now - lastRequest[player.UserId] < 0.15 then
        return
    end
    lastRequest[player.UserId] = now

    local cleanCosmetics = {}
    if typeof(cosmetics) == "table" then
        local count = 0
        for name, value in pairs(cosmetics) do
            if count >= 12 then
                break
            end
            if typeof(name) == "string" and allowedCosmetics[name] and (value == true or typeof(value) == "number") then
                cleanCosmetics[name] = typeof(value) == "number" and math.clamp(value, 0, 1) or 0.5
                count += 1
            end
        end
    end

    local owner = isOwner(player)
    sessions[player.UserId] = {
        enabled = owner or enabled,
        cosmetics = (owner or enabled) and cleanCosmetics or {},
    }

    applyCosmetics(player)
end)

for _, player in ipairs(Players:GetPlayers()) do
    if not sessions[player.UserId] then
        sessions[player.UserId] = {
            enabled = isOwner(player),
            cosmetics = {},
        }
    end
    player.CharacterAdded:Connect(function(character)
        onCharacterAdded(player, character)
    end)
    if player.Character then
        task.spawn(onCharacterAdded, player, player.Character)
    end
end
