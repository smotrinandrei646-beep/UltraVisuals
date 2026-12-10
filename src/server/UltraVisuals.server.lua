local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local OWNER_USERNAME = "nnnnjsxcnkjwdc"
local OWNER_DISPLAY_NAME = "Pizza_loveer"

local REMOTE_FOLDER_NAME = "UltraVisualsRemotes"
local REMOTE_NAME = "Presence"

local allowedCosmetics = {
    PurpleAura = true,
    PurplePet = true,
    AngelWings = true,
    RainbowTrail = true,
    CatCompanion = true,
    GhostCompanion = true,
    Halo = true,
    FloatingCrown = true,
    DogCompanion = true,
    ButterflyWings = true,
    FloatingOrbs = true,
    CrystalWings = true,
    StarHalo = true,
    CometTrail = true,
    HeartOrbit = true,
    PhoenixWings = true,
    MoonHalo = true,
    OrbitingStars = true,
    SparkleAura = true,
}

local skinPalettes = {
    Default = nil,
    Violet = Color3.fromRGB(145, 95, 220),
    Shadow = Color3.fromRGB(55, 48, 75),
    Ice = Color3.fromRGB(150, 215, 245),
    Rose = Color3.fromRGB(235, 135, 175),
    Emerald = Color3.fromRGB(75, 185, 135),
    Golden = Color3.fromRGB(235, 190, 85),
}

local sessions = {}
local lastRequest = {}
local configRequestAt = {}
local configStore = DataStoreService:GetDataStore("UltraVisuals_Config_v1")

local allowedFeatureNames = {
    ["Motion Blur"] = true,
    ["Bloom"] = true,
    ["Fullbright"] = true,
    ["Night Mode"] = true,
    ["Crosshair"] = true,
    ["FPS Counter"] = true,
    ["Purple Aura"] = true,
    ["Purple Pet"] = true,
    ["Angel Wings"] = true,
    ["Rainbow Trail"] = true,
    ["Cat Companion"] = true,
    ["Ghost Companion"] = true,
    ["Halo"] = true,
    ["Floating Crown"] = true,
    ["Performance Monitor"] = true,
    ["Network Presence"] = true,
    ["Depth of Field"] = true,
    ["Sun Rays"] = true,
    ["Color Correction"] = true,
    ["FOV Controller"] = true,
    ["Cinematic Bars"] = true,
    ["Hide Other Tags"] = true,
    ["Dog Companion"] = true,
    ["Butterfly Wings"] = true,
    ["Floating Orbs"] = true,
    ["Crystal Wings"] = true,
    ["Star Halo"] = true,
    ["Comet Trail"] = true,
    ["Heart Orbit"] = true,
    ["Phoenix Wings"] = true,
    ["Moon Halo"] = true,
    ["Orbiting Stars"] = true,
    ["Sparkle Aura"] = true,
    ["Avatar Glow"] = true,
    ["Violet Atmosphere"] = true,
}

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

local configRemote = remoteFolder:FindFirstChild("Config")
if not configRemote then
    configRemote = Instance.new("RemoteFunction")
    configRemote.Name = "Config"
    configRemote.Parent = remoteFolder
end

configRemote.OnServerInvoke = function(player, action, payload)
    local now = os.clock()
    if configRequestAt[player.UserId] and now - configRequestAt[player.UserId] < 2 then
        return false, nil, "Please wait before requesting another profile action."
    end
    configRequestAt[player.UserId] = now

    local key = "user_" .. tostring(player.UserId)

    if action == "Save" then
        if typeof(payload) ~= "table" then
            return false, nil, "Invalid profile data."
        end

        local clean = {
            version = 1,
            enabled = {},
            keybinds = {},
            bindModes = {},
            intensities = {},
            favorites = {},
            skin = typeof(payload.skin) == "string" and skinPalettes[payload.skin] ~= nil and payload.skin or "Default",
            savedAt = os.time(),
        }

        for name in pairs(allowedFeatureNames) do
            if typeof(payload.enabled) == "table" and typeof(payload.enabled[name]) == "boolean" then
                clean.enabled[name] = payload.enabled[name]
            end
            if typeof(payload.keybinds) == "table" and typeof(payload.keybinds[name]) == "string" then
                local keyName = payload.keybinds[name]
                if #keyName <= 32 and Enum.KeyCode[keyName] then
                    clean.keybinds[name] = keyName
                end
            end
            if typeof(payload.bindModes) == "table" then
                local mode = payload.bindModes[name]
                if mode == "Toggle" or mode == "Hold" then
                    clean.bindModes[name] = mode
                end
            end
            if typeof(payload.intensities) == "table" and typeof(payload.intensities[name]) == "number" then
                clean.intensities[name] = math.clamp(payload.intensities[name], 0, 1)
            end
            if typeof(payload.favorites) == "table" and typeof(payload.favorites[name]) == "boolean" then
                clean.favorites[name] = payload.favorites[name]
            end
        end

        local ok, err = pcall(function()
            configStore:SetAsync(key, clean)
        end)
        if not ok then
            warn("[UltraVisuals] Profile save failed: " .. tostring(err))
            return false, nil, "Save failed. Publish the experience and enable Studio API access."
        end
        return true, clean.savedAt, "Profile saved."
    elseif action == "Load" then
        local ok, data = pcall(function()
            return configStore:GetAsync(key)
        end)
        if not ok then
            warn("[UltraVisuals] Profile load failed: " .. tostring(data))
            return false, nil, "Load failed. Check DataStore/API Services settings."
        end
        if typeof(data) ~= "table" then
            return false, nil, "No saved profile found yet."
        end
        return true, data, "Profile loaded."
    end

    return false, nil, "Unknown profile action."
end

local function isOwner(player)
    return string.lower(player.Name) == string.lower(OWNER_USERNAME)
end

local function captureOriginalBodyColors(player, character)
    local bodyColors = character:FindFirstChildOfClass("BodyColors")
    if not bodyColors then return end
    local session = sessions[player.UserId]
    if not session then return end
    session.originalBodyColors = {
        HeadColor3 = bodyColors.HeadColor3,
        LeftArmColor3 = bodyColors.LeftArmColor3,
        RightArmColor3 = bodyColors.RightArmColor3,
        LeftLegColor3 = bodyColors.LeftLegColor3,
        RightLegColor3 = bodyColors.RightLegColor3,
        TorsoColor3 = bodyColors.TorsoColor3,
    }
end

local function applySkin(player, character, skinName)
    local session = sessions[player.UserId]
    if not session then return end
    local bodyColors = character:FindFirstChildOfClass("BodyColors")
    if not bodyColors then
        bodyColors = Instance.new("BodyColors")
        bodyColors.Parent = character
        captureOriginalBodyColors(player, character)
    end
    local palette = skinPalettes[skinName] or nil
    local color = palette
    if color then
        bodyColors.HeadColor3 = color
        bodyColors.LeftArmColor3 = color
        bodyColors.RightArmColor3 = color
        bodyColors.LeftLegColor3 = color
        bodyColors.RightLegColor3 = color
        bodyColors.TorsoColor3 = color
    elseif session.originalBodyColors then
        for property, original in pairs(session.originalBodyColors) do
            bodyColors[property] = original
        end
    end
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

local function weldCosmeticPart(root, name, size, color, offset, shape, transparency)
    local part
    if shape == "Wedge" then
        part = Instance.new("WedgePart")
    else
        part = Instance.new("Part")
        part.Shape = shape or Enum.PartType.Block
    end
    part.Name = name
    part.Size = size
    part.Material = Enum.Material.Neon
    part.Color = color
    part.Transparency = transparency or 0
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.Massless = true
    part.Anchored = false
    part.CFrame = root.CFrame * offset
    part.Parent = root.Parent

    local weld = Instance.new("WeldConstraint")
    weld.Name = "UV_Weld"
    weld.Part0 = root
    weld.Part1 = part
    weld.Parent = part
    return part
end

local function addCatCompanion(character, root, intensity)
    intensity = math.clamp(intensity or 0.5, 0, 1)
    local size = 0.55 + intensity * 0.45
    local body = weldCosmeticPart(
        root,
        "UV_CatBody",
        Vector3.new(size, size, size),
        Color3.fromRGB(185, 145, 255),
        CFrame.new(2.1, 1.1, 0.5),
        Enum.PartType.Ball
    )
    body.Name = "UV_CatBody"
    weldCosmeticPart(root, "UV_CatEarL", Vector3.new(0.22, 0.38, 0.22), body.Color, CFrame.new(1.88, 1.48, 0.5), "Wedge")
    weldCosmeticPart(root, "UV_CatEarR", Vector3.new(0.22, 0.38, 0.22), body.Color, CFrame.new(2.32, 1.48, 0.5), "Wedge")
    local light = Instance.new("PointLight")
    light.Name = "UV_CatGlow"
    light.Color = body.Color
    light.Range = 7
    light.Brightness = 0.35 + intensity
    light.Parent = body
end

local function addGhostCompanion(character, root, intensity)
    intensity = math.clamp(intensity or 0.5, 0, 1)
    local size = 0.65 + intensity * 0.55
    local ghost = weldCosmeticPart(
        root,
        "UV_GhostBody",
        Vector3.new(size, size, size),
        Color3.fromRGB(205, 185, 255),
        CFrame.new(-2.1, 1.2, 0.4),
        Enum.PartType.Ball,
        0.28
    )
    local light = Instance.new("PointLight")
    light.Name = "UV_GhostGlow"
    light.Color = ghost.Color
    light.Range = 7
    light.Brightness = 0.2 + intensity * 0.7
    light.Parent = ghost
end

local function addHalo(character, head, intensity)
    intensity = math.clamp(intensity or 0.5, 0, 1)
    local halo = weldCosmeticPart(
        head,
        "UV_Halo",
        Vector3.new(0.12, 1.4 + intensity * 0.8, 1.4 + intensity * 0.8),
        Color3.fromRGB(196, 181, 253),
        CFrame.new(0, 1.05, 0) * CFrame.Angles(0, 0, math.rad(90)),
        Enum.PartType.Cylinder,
        0.08
    )
    local light = Instance.new("PointLight")
    light.Name = "UV_HaloGlow"
    light.Color = halo.Color
    light.Range = 6
    light.Brightness = 0.2 + intensity * 0.8
    light.Parent = halo
end

local function addFloatingCrown(head, intensity)
    intensity = math.clamp(intensity or 0.5, 0, 1)
    local scale = 0.75 + intensity * 0.5
    local crownColor = Color3.fromRGB(168, 130, 255)
    weldCosmeticPart(head, "UV_CrownBase", Vector3.new(1.2 * scale, 0.16, 0.8 * scale), crownColor, CFrame.new(0, 0.78, 0))
    for index = -1, 1 do
        weldCosmeticPart(
            head,
            "UV_CrownPoint" .. tostring(index + 2),
            Vector3.new(0.2 * scale, 0.45 * scale, 0.2 * scale),
            crownColor,
            CFrame.new(index * 0.42 * scale, 1.05 * scale, 0),
            "Wedge"
        )
    end
end

local function addDogCompanion(root, intensity)
    intensity = math.clamp(intensity or 0.5, 0, 1)
    local size = 0.55 + intensity * 0.35
    local body = weldCosmeticPart(root, "UV_DogBody", Vector3.new(size * 1.35, size, size),
        Color3.fromRGB(205, 165, 255), CFrame.new(-2.25, 0.9, 0.45), Enum.PartType.Ball)
    weldCosmeticPart(root, "UV_DogSnout", Vector3.new(size * 0.55, size * 0.45, size * 0.55),
        Color3.fromRGB(235, 220, 255), CFrame.new(-2.25, 0.78, 0.02), Enum.PartType.Ball)
    weldCosmeticPart(root, "UV_DogEarL", Vector3.new(0.22, 0.45, 0.2), body.Color,
        CFrame.new(-2.58, 1.32, 0.52), "Wedge")
    weldCosmeticPart(root, "UV_DogEarR", Vector3.new(0.22, 0.45, 0.2), body.Color,
        CFrame.new(-1.92, 1.32, 0.52), "Wedge")
    local light = Instance.new("PointLight")
    light.Name = "UV_DogGlow"
    light.Color = body.Color
    light.Range = 7
    light.Brightness = 0.25 + intensity
    light.Parent = body
end

local function addButterflyWings(root, intensity)
    intensity = math.clamp(intensity or 0.5, 0, 1)
    local wingLength = 0.9 + intensity * 0.9
    for _, side in ipairs({-1, 1}) do
        local upper = weldCosmeticPart(root, side < 0 and "UV_ButterflyUpperL" or "UV_ButterflyUpperR",
            Vector3.new(0.18, wingLength, wingLength * 0.8), Color3.fromRGB(190, 120, 255),
            CFrame.new(side * 0.9, 0.65, 0.9) * CFrame.Angles(math.rad(18), 0, math.rad(side * 34)), "Wedge", 0.16)
        upper.Material = Enum.Material.Glass
        local lower = weldCosmeticPart(root, side < 0 and "UV_ButterflyLowerL" or "UV_ButterflyLowerR",
            Vector3.new(0.14, wingLength * 0.72, wingLength * 0.6), Color3.fromRGB(130, 95, 255),
            CFrame.new(side * 0.78, -0.25, 0.95) * CFrame.Angles(math.rad(-12), 0, math.rad(side * 24)), "Wedge", 0.22)
        lower.Material = Enum.Material.Glass
    end
end

local function addCrystalWings(root, intensity)
    intensity = math.clamp(intensity or 0.5, 0, 1)
    local wingHeight = 1.35 + intensity * 1.25
    local colors = {Color3.fromRGB(190, 150, 255), Color3.fromRGB(130, 100, 255)}
    for _, side in ipairs({-1, 1}) do
        local outer = weldCosmeticPart(root, side < 0 and "UV_CrystalWingL" or "UV_CrystalWingR",
            Vector3.new(0.18, wingHeight, 0.9 + intensity * 0.65), colors[1],
            CFrame.new(side * 0.92, 0.55, 0.82) * CFrame.Angles(math.rad(12), 0, math.rad(side * 38)), "Wedge", 0.08)
        outer.Material = Enum.Material.Glass
        weldCosmeticPart(root, side < 0 and "UV_CrystalInnerL" or "UV_CrystalInnerR",
            Vector3.new(0.14, wingHeight * 0.62, 0.52), colors[2],
            CFrame.new(side * 0.55, 0.28, 0.88) * CFrame.Angles(math.rad(8), 0, math.rad(side * 24)), "Wedge", 0.12)
    end
end

local function addStarHalo(head, intensity)
    intensity = math.clamp(intensity or 0.5, 0, 1)
    local size = 1.5 + intensity * 0.7
    local ring = weldCosmeticPart(head, "UV_StarHaloRing", Vector3.new(0.11, size, size),
        Color3.fromRGB(255, 220, 150), CFrame.new(0, 1.05, 0) * CFrame.Angles(0, 0, math.rad(90)), Enum.PartType.Cylinder, 0.06)
    local glow = Instance.new("PointLight")
    glow.Name = "UV_StarHaloGlow"
    glow.Color = ring.Color
    glow.Range = 7
    glow.Brightness = 0.25 + intensity * 0.8
    glow.Parent = ring
    for index = 1, 4 do
        local angle = math.pi * 0.5 * (index - 1)
        weldCosmeticPart(head, "UV_StarHaloSpark" .. tostring(index), Vector3.new(0.16, 0.16, 0.16),
            Color3.fromRGB(255, 240, 190), CFrame.new(math.cos(angle) * size * 0.5, 1.05, math.sin(angle) * size * 0.5), Enum.PartType.Ball)
    end
end

local function addCometTrail(root, intensity)
    intensity = math.clamp(intensity or 0.5, 0, 1)
    local a0 = Instance.new("Attachment")
    a0.Name = "UV_CometA"
    a0.Position = Vector3.new(-0.3, -0.85, 0.35)
    a0.Parent = root
    local a1 = Instance.new("Attachment")
    a1.Name = "UV_CometB"
    a1.Position = Vector3.new(0.3, -0.85, 0.35)
    a1.Parent = root
    local trail = Instance.new("Trail")
    trail.Name = "UV_CometTrail"
    trail.Attachment0 = a0
    trail.Attachment1 = a1
    trail.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 235, 190)),
        ColorSequenceKeypoint.new(0.45, Color3.fromRGB(196, 160, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(110, 75, 255)),
    })
    trail.Lifetime = 0.35 + intensity * 0.85
    trail.LightEmission = 1
    trail.MinLength = 0.05
    trail.Parent = root
end

local function addHeartOrbit(root, intensity)
    intensity = math.clamp(intensity or 0.5, 0, 1)
    local radius = 1.35 + intensity * 0.35
    for index = 1, 3 do
        local angle = (math.pi * 2 / 3) * index
        local marker = weldCosmeticPart(root, "UV_HeartMarker" .. tostring(index), Vector3.new(0.12, 0.12, 0.12),
            Color3.fromRGB(255, 115, 190), CFrame.new(math.cos(angle) * radius, 1.35, math.sin(angle) * radius), Enum.PartType.Ball, 1)
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "UV_HeartBillboard"
        billboard.Adornee = marker
        billboard.Size = UDim2.fromOffset(34, 34)
        billboard.AlwaysOnTop = true
        billboard.MaxDistance = 100
        billboard.Parent = marker
        local label = Instance.new("TextLabel")
        label.Name = "Heart"
        label.BackgroundTransparency = 1
        label.Size = UDim2.fromScale(1, 1)
        label.Text = "♥"
        label.Font = Enum.Font.GothamBlack
        label.TextScaled = true
        label.TextColor3 = Color3.fromRGB(255, 125, 195)
        label.TextStrokeTransparency = 0.25
        label.Parent = billboard
    end
end

local function addFloatingOrbs(root, intensity)
    intensity = math.clamp(intensity or 0.5, 0, 1)
    local radius = 1.25 + intensity * 0.45
    local colors = {
        Color3.fromRGB(196, 181, 253),
        Color3.fromRGB(168, 85, 247),
        Color3.fromRGB(129, 140, 248),
    }
    for index = 1, 3 do
        local angle = (math.pi * 2 / 3) * index
        local offset = CFrame.new(math.cos(angle) * radius, 1.1, math.sin(angle) * radius)
        local orb = weldCosmeticPart(root, "UV_Orb" .. tostring(index),
            Vector3.new(0.22 + intensity * 0.18, 0.22 + intensity * 0.18, 0.22 + intensity * 0.18),
            colors[index], offset, Enum.PartType.Ball)
        local light = Instance.new("PointLight")
        light.Name = "UV_OrbGlow"
        light.Color = colors[index]
        light.Range = 4 + intensity * 3
        light.Brightness = 0.2 + intensity * 0.5
        light.Parent = orb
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


local function addPhoenixWings(root, intensity)
    intensity = math.clamp(intensity or 0.5, 0, 1)
    local height = 1.25 + intensity * 1.1
    local colors = {
        Color3.fromRGB(255, 190, 105),
        Color3.fromRGB(255, 115, 95),
        Color3.fromRGB(190, 95, 255),
    }
    for _, side in ipairs({-1, 1}) do
        for index = 1, 3 do
            local feather = weldCosmeticPart(
                root,
                (side < 0 and "UV_PhoenixL" or "UV_PhoenixR") .. tostring(index),
                Vector3.new(0.16, height * (1 - (index - 1) * 0.16), 0.48 + intensity * 0.28),
                colors[index],
                CFrame.new(side * (0.62 + index * 0.16), 0.48 - (index - 1) * 0.18, 0.82)
                    * CFrame.Angles(math.rad(8), 0, math.rad(side * (25 + index * 9))),
                "Wedge",
                0.08
            )
            feather.Material = Enum.Material.Neon
        end
    end
end

local function addMoonHalo(head, intensity)
    intensity = math.clamp(intensity or 0.5, 0, 1)
    local size = 1.35 + intensity * 0.55
    local ring = weldCosmeticPart(
        head,
        "UV_MoonHaloRing",
        Vector3.new(0.1, size, size),
        Color3.fromRGB(245, 220, 160),
        CFrame.new(0, 1.12, 0) * CFrame.Angles(0, 0, math.rad(90)),
        Enum.PartType.Cylinder,
        0.12
    )
    local moon = weldCosmeticPart(
        head,
        "UV_MoonHaloMoon",
        Vector3.new(0.34, 0.34, 0.34),
        Color3.fromRGB(255, 238, 185),
        CFrame.new(size * 0.48, 1.12, 0),
        Enum.PartType.Ball,
        0.02
    )
    local light = Instance.new("PointLight")
    light.Name = "UV_MoonHaloGlow"
    light.Color = moon.Color
    light.Range = 7
    light.Brightness = 0.25 + intensity * 0.8
    light.Parent = ring
end

local function addOrbitingStars(root, intensity)
    intensity = math.clamp(intensity or 0.5, 0, 1)
    local radius = 1.35 + intensity * 0.45
    for index = 1, 5 do
        local angle = (math.pi * 2 / 5) * index
        local star = weldCosmeticPart(
            root,
            "UV_OrbitStar" .. tostring(index),
            Vector3.new(0.2 + intensity * 0.08, 0.2 + intensity * 0.08, 0.2 + intensity * 0.08),
            Color3.fromRGB(255, 225, 145),
            CFrame.new(math.cos(angle) * radius, 1.05 + math.sin(angle * 2) * 0.28, math.sin(angle) * radius),
            Enum.PartType.Ball
        )
        local light = Instance.new("PointLight")
        light.Name = "UV_OrbitStarGlow"
        light.Color = star.Color
        light.Range = 3.5
        light.Brightness = 0.2 + intensity * 0.35
        light.Parent = star
    end
end

local function addSparkleAura(character, intensity)
    intensity = math.clamp(intensity or 0.5, 0, 1)
    local highlight = Instance.new("Highlight")
    highlight.Name = "UV_SparkleAura"
    highlight.Adornee = character
    highlight.FillColor = Color3.fromRGB(175, 220, 255)
    highlight.OutlineColor = Color3.fromRGB(235, 248, 255)
    highlight.FillTransparency = 0.96 - intensity * 0.18
    highlight.OutlineTransparency = 0.55 - intensity * 0.35
    highlight.DepthMode = Enum.HighlightDepthMode.Occluded
    highlight.Parent = character
    local root = character:FindFirstChild("HumanoidRootPart")
    if root then
        local light = Instance.new("PointLight")
        light.Name = "UV_SparkleGlow"
        light.Color = Color3.fromRGB(175, 220, 255)
        light.Range = 5 + intensity * 3
        light.Brightness = 0.15 + intensity * 0.45
        light.Parent = root
    end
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
    applySkin(player, character, state.enabled and state.skin or "Default")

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
        if state.cosmetics.CatCompanion then
            addCatCompanion(character, root, state.cosmetics.CatCompanion)
        end
        if state.cosmetics.GhostCompanion then
            addGhostCompanion(character, root, state.cosmetics.GhostCompanion)
        end
        local head = character:FindFirstChild("Head")
        if head and state.cosmetics.Halo then
            addHalo(character, head, state.cosmetics.Halo)
        end
        if head and state.cosmetics.FloatingCrown then
            addFloatingCrown(head, state.cosmetics.FloatingCrown)
        end
        if state.cosmetics.DogCompanion then
            addDogCompanion(root, state.cosmetics.DogCompanion)
        end
        if state.cosmetics.ButterflyWings then
            addButterflyWings(root, state.cosmetics.ButterflyWings)
        end
        if state.cosmetics.FloatingOrbs then
            addFloatingOrbs(root, state.cosmetics.FloatingOrbs)
        end
        if state.cosmetics.CrystalWings then
            addCrystalWings(root, state.cosmetics.CrystalWings)
        end
        if state.cosmetics.CometTrail then
            addCometTrail(root, state.cosmetics.CometTrail)
        end
        if state.cosmetics.HeartOrbit then
            addHeartOrbit(root, state.cosmetics.HeartOrbit)
        end
        local head = character:FindFirstChild("Head")
        if head and state.cosmetics.StarHalo then
            addStarHalo(head, state.cosmetics.StarHalo)
        end
        if state.cosmetics.PhoenixWings then
            addPhoenixWings(root, state.cosmetics.PhoenixWings)
        end
        if head and state.cosmetics.MoonHalo then
            addMoonHalo(head, state.cosmetics.MoonHalo)
        end
        if state.cosmetics.OrbitingStars then
            addOrbitingStars(root, state.cosmetics.OrbitingStars)
        end
        if state.cosmetics.SparkleAura then
            addSparkleAura(character, state.cosmetics.SparkleAura)
        end
    end

    refreshTag(player)
end

local function onCharacterAdded(player, character)
    character:WaitForChild("HumanoidRootPart", 10)
    character:WaitForChild("Head", 10)
    task.wait(0.2)
    captureOriginalBodyColors(player, character)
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
    configRequestAt[player.UserId] = nil
end)

presenceRemote.OnServerEvent:Connect(function(player, action, enabled, cosmetics, skinName)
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
            if count >= 16 then
                break
            end
            if typeof(name) == "string" and allowedCosmetics[name] and (value == true or typeof(value) == "number") then
                cleanCosmetics[name] = typeof(value) == "number" and math.clamp(value, 0, 1) or 0.5
                count += 1
            end
        end
    end

    local owner = isOwner(player)
    local previous = sessions[player.UserId] or {}
    local cleanSkin = typeof(skinName) == "string" and skinPalettes[skinName] ~= nil and skinName or "Default"
    sessions[player.UserId] = {
        enabled = owner or enabled,
        cosmetics = (owner or enabled) and cleanCosmetics or {},
        skin = (owner or enabled) and cleanSkin or "Default",
        originalBodyColors = previous.originalBodyColors,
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
