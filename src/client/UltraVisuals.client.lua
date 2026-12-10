local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local purple = Color3.fromRGB(139, 92, 246)
local purpleBright = Color3.fromRGB(168, 85, 247)
local purpleSoft = Color3.fromRGB(196, 181, 253)
local background = Color3.fromRGB(11, 7, 18)
local panel = Color3.fromRGB(20, 13, 32)
local cardColor = Color3.fromRGB(28, 18, 48)
local textColor = Color3.fromRGB(245, 240, 255)
local muted = Color3.fromRGB(155, 142, 173)

local REMOTE_FOLDER_NAME = "UltraVisualsRemotes"

local function findRemote(remoteName, timeout)
    local folder = ReplicatedStorage:FindFirstChild(REMOTE_FOLDER_NAME)
    if not folder and timeout and timeout > 0 then
        folder = ReplicatedStorage:WaitForChild(REMOTE_FOLDER_NAME, timeout)
    end
    if not folder then
        return nil
    end
    local remote = folder:FindFirstChild(remoteName)
    if not remote and timeout and timeout > 0 then
        remote = folder:WaitForChild(remoteName, timeout)
    end
    return remote
end

local oldGui = playerGui:FindFirstChild("UltraVisuals")
if oldGui then
    oldGui:Destroy()
end

local function create(className, parent, properties)
    local instance = Instance.new(className)
    for key, value in pairs(properties or {}) do
        instance[key] = value
    end
    instance.Parent = parent
    return instance
end

local function corner(parent, radius)
    create("UICorner", parent, {CornerRadius = UDim.new(0, radius or 10)})
end

local function stroke(parent, color, thickness, transparency)
    create("UIStroke", parent, {
        Color = color or purple,
        Thickness = thickness or 1,
        Transparency = transparency or 0.25,
    })
end

local gui = create("ScreenGui", playerGui, {
    Name = "UltraVisuals",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

local main = create("Frame", gui, {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(820, 540),
    BackgroundColor3 = background,
    BorderSizePixel = 0,
})
corner(main, 16)
stroke(main, purple, 1.4, 0.1)

local mainScale = create("UIScale", main, {Scale = 1})
local uiScaleMultiplier = 1
local mobileMode = false
local function updateResponsiveScale()
    local camera = workspace.CurrentCamera
    if not camera then
        return
    end
    local viewport = camera.ViewportSize
    mobileMode = viewport.X <= 700 or UserInputService.TouchEnabled
    if mobileMode then
        main.Size = UDim2.fromOffset(math.max(280, viewport.X - 16), math.max(320, viewport.Y - 16))
        mainScale.Scale = uiScaleMultiplier
    else
        main.Size = UDim2.fromOffset(820, 540)
        local widthScale = math.max(0.4, (viewport.X - 28) / 820)
        local heightScale = math.max(0.4, (viewport.Y - 28) / 540)
        mainScale.Scale = math.min(1, widthScale, heightScale) * uiScaleMultiplier
    end
end
updateResponsiveScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveScale)
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    if workspace.CurrentCamera then
        workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveScale)
        updateResponsiveScale()
    end
end)

local sidebar = create("Frame", main, {
    Name = "Sidebar",
    Size = UDim2.new(0, 176, 1, 0),
    BackgroundColor3 = panel,
    BorderSizePixel = 0,
})
corner(sidebar, 16)

local sideCover = create("Frame", sidebar, {
    Position = UDim2.new(1, -12, 0, 0),
    Size = UDim2.new(0, 12, 1, 0),
    BackgroundColor3 = panel,
    BorderSizePixel = 0,
})

create("TextLabel", sidebar, {
    Position = UDim2.fromOffset(18, 18),
    Size = UDim2.new(1, -30, 0, 34),
    BackgroundTransparency = 1,
    Text = "ULTRA",
    Font = Enum.Font.GothamBlack,
    TextSize = 24,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextColor3 = purpleSoft,
})

create("TextLabel", sidebar, {
    Position = UDim2.fromOffset(19, 48),
    Size = UDim2.new(1, -30, 0, 20),
    BackgroundTransparency = 1,
    Text = "VISUALS  •  1.0.0",
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextColor3 = muted,
})

local navHolder = create("Frame", sidebar, {
    Position = UDim2.fromOffset(10, 92),
    Size = UDim2.new(1, -20, 1, -106),
    BackgroundTransparency = 1,
})
create("UIListLayout", navHolder, {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
})

local content = create("Frame", main, {
    Position = UDim2.fromOffset(192, 0),
    Size = UDim2.new(1, -204, 1, 0),
    BackgroundTransparency = 1,
})

local header = create("Frame", content, {
    Size = UDim2.new(1, 0, 0, 76),
    BackgroundTransparency = 1,
})

local pageTitle = create("TextLabel", header, {
    Position = UDim2.fromOffset(8, 13),
    Size = UDim2.new(0.48, 0, 0, 30),
    BackgroundTransparency = 1,
    Text = "Dashboard",
    Font = Enum.Font.GothamBold,
    TextSize = 22,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextColor3 = textColor,
})

local subtitleLabel = create("TextLabel", header, {
    Position = UDim2.fromOffset(9, 43),
    Size = UDim2.new(0.58, 0, 0, 19),
    BackgroundTransparency = 1,
    Text = "A personal visual experience",
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextColor3 = muted,
})

local search = create("TextBox", header, {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -8, 0, 19),
    Size = UDim2.fromOffset(205, 34),
    BackgroundColor3 = cardColor,
    BorderSizePixel = 0,
    PlaceholderText = "Search functions...",
    PlaceholderColor3 = muted,
    Text = "",
    ClearTextOnFocus = false,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextColor3 = textColor,
})
corner(search, 9)
stroke(search, purple, 1, 0.65)

local pages = create("Frame", content, {
    Position = UDim2.fromOffset(0, 82),
    Size = UDim2.new(1, 0, 1, -90),
    BackgroundTransparency = 1,
})

local scroll = create("ScrollingFrame", pages, {
    Name = "FeatureList",
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = purple,
    CanvasSize = UDim2.new(),
})
local listLayout = create("UIListLayout", scroll, {
    Padding = UDim.new(0, 9),
    SortOrder = Enum.SortOrder.LayoutOrder,
})
create("UIPadding", scroll, {
    PaddingTop = UDim.new(0, 4),
    PaddingBottom = UDim.new(0, 10),
    PaddingLeft = UDim.new(0, 4),
    PaddingRight = UDim.new(0, 9),
})
listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    scroll.CanvasSize = UDim2.fromOffset(0, listLayout.AbsoluteContentSize.Y + 20)
end)

local enabled = {}
local keybinds = {}
local bindModes = {}
local intensities = {}
local favorites = {}
local cards = {}
local renderPage
local activePage = "Dashboard"
local waitingForBind = nil
local draggingSlider = false
local activeSlider = nil
local networkEnabled = true
local presenceSequence = 0
local localEffects = {}
local savedLighting = nil
local savedFov = nil
local hideOtherTags = false
local crosshairLabel = nil
local fpsLabel = nil
local monitorLabel = nil
local cinematicTop = nil
local cinematicBottom = nil
local selectedSkin = "Default"

local skinPresets = {
    {name = "Default", label = "DEFAULT", color = Color3.fromRGB(205, 190, 220)},
    {name = "Violet", label = "VIOLET", color = Color3.fromRGB(145, 95, 220)},
    {name = "Shadow", label = "SHADOW", color = Color3.fromRGB(55, 48, 75)},
    {name = "Ice", label = "ICE", color = Color3.fromRGB(150, 215, 245)},
    {name = "Rose", label = "ROSE", color = Color3.fromRGB(235, 135, 175)},
    {name = "Emerald", label = "EMERALD", color = Color3.fromRGB(75, 185, 135)},
    {name = "Golden", label = "GOLDEN", color = Color3.fromRGB(235, 190, 85)},
}

local definitions = {
    {page = "Visuals", name = "Motion Blur", description = "Soft camera blur effect", adjustable = true},
    {page = "Visuals", name = "Bloom", description = "Soft glow on bright areas", adjustable = true},
    {page = "Visuals", name = "Fullbright", description = "Bright local lighting", adjustable = true},
    {page = "Visuals", name = "Night Mode", description = "Dark violet color grading", adjustable = true},
    {page = "Visuals", name = "Crosshair", description = "Small centered screen crosshair", adjustable = true},
    {page = "Visuals", name = "FPS Counter", description = "Show live client frame rate", adjustable = true},
    {page = "Visuals", name = "Depth of Field", description = "Local cinematic focus blur", adjustable = true},
    {page = "Visuals", name = "Sun Rays", description = "Local sunlight glow", adjustable = true},
    {page = "Visuals", name = "Color Correction", description = "Adjust local color grading", adjustable = true},
    {page = "Visuals", name = "Avatar Glow", description = "A soft local outline around your avatar", adjustable = true},
    {page = "Visuals", name = "Violet Atmosphere", description = "A violet atmospheric lighting layer", adjustable = true},
    {page = "Cosmetics", name = "Purple Aura", description = "Replicated violet character aura", cosmetic = "PurpleAura", adjustable = true},
    {page = "Cosmetics", name = "Purple Pet", description = "A small floating purple companion", cosmetic = "PurplePet", adjustable = true},
    {page = "Cosmetics", name = "Angel Wings", description = "Neon wings attached to your character", cosmetic = "AngelWings", adjustable = true},
    {page = "Cosmetics", name = "Rainbow Trail", description = "Colorful trail while moving", cosmetic = "RainbowTrail", adjustable = true},
    {page = "Cosmetics", name = "Cat Companion", description = "A tiny violet cat companion", cosmetic = "CatCompanion", adjustable = true},
    {page = "Cosmetics", name = "Ghost Companion", description = "A soft glowing ghost companion", cosmetic = "GhostCompanion", adjustable = true},
    {page = "Cosmetics", name = "Halo", description = "A floating neon halo above your head", cosmetic = "Halo", adjustable = true},
    {page = "Cosmetics", name = "Floating Crown", description = "A purple cosmetic crown", cosmetic = "FloatingCrown", adjustable = true},
    {page = "Cosmetics", name = "Dog Companion", description = "A little purple dog companion", cosmetic = "DogCompanion", adjustable = true},
    {page = "Cosmetics", name = "Butterfly Wings", description = "Translucent violet butterfly wings", cosmetic = "ButterflyWings", adjustable = true},
    {page = "Cosmetics", name = "Floating Orbs", description = "Three glowing orbs around your avatar", cosmetic = "FloatingOrbs", adjustable = true},
    {page = "Cosmetics", name = "Crystal Wings", description = "Faceted neon crystal wings", cosmetic = "CrystalWings", adjustable = true},
    {page = "Cosmetics", name = "Star Halo", description = "A glowing star ring above your head", cosmetic = "StarHalo", adjustable = true},
    {page = "Cosmetics", name = "Comet Trail", description = "A bright violet comet trail", cosmetic = "CometTrail", adjustable = true},
    {page = "Cosmetics", name = "Heart Orbit", description = "Floating hearts orbit around your avatar", cosmetic = "HeartOrbit", adjustable = true},
    {page = "Cosmetics", name = "Phoenix Wings", description = "Layered glowing phoenix feathers", cosmetic = "PhoenixWings", adjustable = true},
    {page = "Cosmetics", name = "Moon Halo", description = "A moon-inspired golden halo", cosmetic = "MoonHalo", adjustable = true},
    {page = "Cosmetics", name = "Orbiting Stars", description = "Five stars circling your avatar", cosmetic = "OrbitingStars", adjustable = true},
    {page = "Cosmetics", name = "Sparkle Aura", description = "A soft icy sparkle outline", cosmetic = "SparkleAura", adjustable = true},
    {page = "Camera", name = "FOV Controller", description = "Adjust your local camera field of view", adjustable = true},
    {page = "Camera", name = "Cinematic Bars", description = "Add black cinematic letterbox bars", adjustable = true},
    {page = "Optimizer", name = "Performance Monitor", description = "Show FPS and network ping; does not force graphics changes", adjustable = true},
    {page = "Settings", name = "Network Presence", description = "Show your UltraVisuals tag and shared cosmetics", adjustable = false},
    {page = "Settings", name = "Hide Other Tags", description = "Hide UltraVisuals tags on other players locally", adjustable = false},
}

local function cosmeticPayload()
    local result = {}
    for _, definition in ipairs(definitions) do
        if definition.cosmetic and enabled[definition.name] then
            result[definition.cosmetic] = intensities[definition.name] or 0.5
        end
    end
    return result
end

local function sendPresence()
    presenceSequence += 1
    local currentSequence = presenceSequence

    task.delay(0.2, function()
        if currentSequence ~= presenceSequence then
            return
        end

        local remote = findRemote("Presence", 0)
        if not remote or not remote:IsA("RemoteEvent") then
            warn("[UltraVisuals] Server Script is missing or not running. The menu will still open, but shared cosmetics and tags are disabled.")
            return
        end

        local active = networkEnabled
        remote:FireServer("Presence", active, active and cosmeticPayload() or {}, active and selectedSkin or "Default")
    end)
end

local function removeEffect(name)
    local item = Lighting:FindFirstChild("UV_" .. name)
    if item then
        item:Destroy()
    end
end

local function updateOtherTags()
    for _, otherPlayer in ipairs(Players:GetPlayers()) do
        if otherPlayer ~= player and otherPlayer.Character then
            for _, item in ipairs(otherPlayer.Character:GetDescendants()) do
                if item:IsA("BillboardGui") and item.Name == "UV_PlayerTag" then
                    item.Enabled = not hideOtherTags
                end
            end
        end
    end
end

local function watchOtherPlayer(otherPlayer)
    if otherPlayer == player then
        return
    end
    local function watchCharacter(character)
        character.DescendantAdded:Connect(function(item)
            if item:IsA("BillboardGui") and item.Name == "UV_PlayerTag" then
                item.Enabled = not hideOtherTags
            end
        end)
        task.defer(updateOtherTags)
    end
    otherPlayer.CharacterAdded:Connect(watchCharacter)
    if otherPlayer.Character then
        watchCharacter(otherPlayer.Character)
    end
end

for _, otherPlayer in ipairs(Players:GetPlayers()) do
    watchOtherPlayer(otherPlayer)
end
Players.PlayerAdded:Connect(watchOtherPlayer)

local function applyLocalFeature(name, state)
    if name == "Depth of Field" then
        if state then
            local depth = Lighting:FindFirstChild("UV_DepthOfField") or create("DepthOfFieldEffect", Lighting, {Name = "UV_DepthOfField"})
            local amount = intensities[name] or 0.5
            depth.FarIntensity = 0.25 + amount * 0.65
            depth.NearIntensity = 0.1 + amount * 0.35
            depth.FocusDistance = 30
            depth.InFocusRadius = 18 - amount * 12
        else
            removeEffect("DepthOfField")
        end
    elseif name == "Sun Rays" then
        if state then
            local rays = Lighting:FindFirstChild("UV_SunRays") or create("SunRaysEffect", Lighting, {Name = "UV_SunRays"})
            rays.Intensity = 0.03 + (intensities[name] or 0.5) * 0.17
            rays.Spread = 0.65
        else
            removeEffect("SunRays")
        end
    elseif name == "Color Correction" then
        if state then
            local correction = Lighting:FindFirstChild("UV_ColorCorrection") or create("ColorCorrectionEffect", Lighting, {Name = "UV_ColorCorrection"})
            local amount = intensities[name] or 0.5
            correction.Brightness = -0.05 + amount * 0.1
            correction.Contrast = amount * 0.28
            correction.Saturation = -0.25 + amount * 0.7
            correction.TintColor = Color3.fromRGB(224, 205, 255)
        else
            removeEffect("ColorCorrection")
        end
    elseif name == "FOV Controller" then
        local camera = workspace.CurrentCamera
        if camera then
            if state then
                if not savedFov then
                    savedFov = camera.FieldOfView
                end
                camera.FieldOfView = math.clamp(70 + (intensities[name] or 0.5) * 25, 40, 110)
            elseif savedFov then
                camera.FieldOfView = savedFov
                savedFov = nil
            end
        end
    elseif name == "Cinematic Bars" then
        if state then
            local height = 18 + math.floor((intensities[name] or 0.5) * 72)
            if not cinematicTop then
                cinematicTop = create("Frame", gui, {
                    Name = "UV_CinematicTop",
                    Position = UDim2.new(0, 0, 0, 0),
                    Size = UDim2.new(1, 0, 0, height),
                    BackgroundColor3 = Color3.new(0, 0, 0),
                    BorderSizePixel = 0,
                    ZIndex = 15,
                })
                cinematicBottom = create("Frame", gui, {
                    Name = "UV_CinematicBottom",
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, 0),
                    Size = UDim2.new(1, 0, 0, height),
                    BackgroundColor3 = Color3.new(0, 0, 0),
                    BorderSizePixel = 0,
                    ZIndex = 15,
                })
            else
                cinematicTop.Size = UDim2.new(1, 0, 0, height)
                cinematicBottom.Size = UDim2.new(1, 0, 0, height)
            end
        else
            if cinematicTop then cinematicTop:Destroy(); cinematicTop = nil end
            if cinematicBottom then cinematicBottom:Destroy(); cinematicBottom = nil end
        end
    elseif name == "Hide Other Tags" then
        hideOtherTags = state
        updateOtherTags()
    elseif name == "Motion Blur" then
        if state then
            local blur = Lighting:FindFirstChild("UV_MotionBlur") or create("BlurEffect", Lighting, {Name = "UV_MotionBlur"})
            blur.Size = 18 * (intensities[name] or 0.5)
        else
            removeEffect("MotionBlur")
        end
    elseif name == "Bloom" then
        if state then
            local bloom = Lighting:FindFirstChild("UV_Bloom") or create("BloomEffect", Lighting, {Name = "UV_Bloom"})
            bloom.Intensity = 0.1 + 1.5 * (intensities[name] or 0.5)
            bloom.Size = 28
            bloom.Threshold = 1
        else
            removeEffect("Bloom")
        end
    elseif name == "Fullbright" then
        if state then
            if not savedLighting then
                savedLighting = {
                    Brightness = Lighting.Brightness,
                    Ambient = Lighting.Ambient,
                    OutdoorAmbient = Lighting.OutdoorAmbient,
                    ClockTime = Lighting.ClockTime,
                }
            end
            local amount = intensities[name] or 0.5
            Lighting.Brightness = 1.5 + amount * 2
            Lighting.Ambient = Color3.fromRGB(125, 110, 155)
            Lighting.OutdoorAmbient = Color3.fromRGB(150, 140, 180)
        elseif savedLighting then
            Lighting.Brightness = savedLighting.Brightness
            Lighting.Ambient = savedLighting.Ambient
            Lighting.OutdoorAmbient = savedLighting.OutdoorAmbient
            Lighting.ClockTime = savedLighting.ClockTime
            savedLighting = nil
        end
    elseif name == "Night Mode" then
        if state then
            local correction = Lighting:FindFirstChild("UV_NightMode") or create("ColorCorrectionEffect", Lighting, {Name = "UV_NightMode"})
            local amount = intensities[name] or 0.5
            correction.Brightness = -0.08 * amount
            correction.Contrast = 0.12 * amount
            correction.Saturation = -0.2 * amount
            correction.TintColor = Color3.fromRGB(190, 165, 255)
        else
            removeEffect("NightMode")
        end
    elseif name == "Crosshair" then
        if state and not crosshairLabel then
            crosshairLabel = create("TextLabel", gui, {
                Name = "UV_Crosshair",
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(28, 28),
                BackgroundTransparency = 1,
                Text = "+",
                Font = Enum.Font.GothamBold,
                TextSize = 24,
                TextColor3 = purpleSoft,
                TextStrokeTransparency = 0.25,
            })
        elseif not state and crosshairLabel then
            crosshairLabel:Destroy()
            crosshairLabel = nil
        end
        if crosshairLabel then
            crosshairLabel.TextTransparency = 1 - (intensities[name] or 0.5)
        end
    elseif name == "FPS Counter" then
        if state and not fpsLabel then
            fpsLabel = create("TextLabel", gui, {
                Name = "UV_FPS",
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -18, 0, 18),
                Size = UDim2.fromOffset(110, 28),
                BackgroundColor3 = panel,
                BackgroundTransparency = 0.12,
                Text = "FPS: --",
                Font = Enum.Font.GothamBold,
                TextSize = 12,
                TextColor3 = purpleSoft,
            })
            corner(fpsLabel, 8)
            stroke(fpsLabel, purple, 1, 0.4)
        elseif not state and fpsLabel then
            fpsLabel:Destroy()
            fpsLabel = nil
        end
    elseif name == "Performance Monitor" then
        if state and not monitorLabel then
            monitorLabel = create("TextLabel", gui, {
                Name = "UV_Monitor",
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -18, 0, 52),
                Size = UDim2.fromOffset(165, 28),
                BackgroundColor3 = panel,
                BackgroundTransparency = 0.12,
                Text = "FPS: --  |  Ping: --",
                Font = Enum.Font.GothamBold,
                TextSize = 10,
                TextColor3 = purpleSoft,
            })
            corner(monitorLabel, 8)
            stroke(monitorLabel, purple, 1, 0.4)
        elseif not state and monitorLabel then
            monitorLabel:Destroy()
            monitorLabel = nil
        end
    elseif name == "Avatar Glow" then
        local character = player.Character
        if state and character then
            local highlight = character:FindFirstChild("UV_LocalAvatarGlow")
            if not highlight then
                highlight = create("Highlight", character, {Name = "UV_LocalAvatarGlow"})
            end
            local amount = intensities[name] or 0.5
            highlight.FillColor = Color3.fromRGB(139, 92, 246)
            highlight.OutlineColor = Color3.fromRGB(220, 190, 255)
            highlight.FillTransparency = 0.92 - amount * 0.55
            highlight.OutlineTransparency = 0.75 - amount * 0.65
            highlight.DepthMode = Enum.HighlightDepthMode.Occluded
        elseif character then
            local highlight = character:FindFirstChild("UV_LocalAvatarGlow")
            if highlight then highlight:Destroy() end
        end
    elseif name == "Violet Atmosphere" then
        if state then
            local atmosphere = Lighting:FindFirstChild("UV_VioletAtmosphere") or create("Atmosphere", Lighting, {Name = "UV_VioletAtmosphere"})
            local amount = intensities[name] or 0.5
            atmosphere.Density = 0.08 + amount * 0.2
            atmosphere.Offset = 0.1
            atmosphere.Color = Color3.fromRGB(190, 160, 255)
            atmosphere.Decay = Color3.fromRGB(78, 56, 125)
            atmosphere.Glare = amount * 0.25
            atmosphere.Haze = amount * 1.4
        else
            removeEffect("VioletAtmosphere")
        end
    end
end

local function applyFeature(name, state)
    local definition
    for _, item in ipairs(definitions) do
        if item.name == name then
            definition = item
            break
        end
    end

    if definition and definition.cosmetic then
        sendPresence()
    elseif name == "Network Presence" then
        networkEnabled = state
        sendPresence()
    else
        applyLocalFeature(name, state)
    end
end

player.CharacterAdded:Connect(function()
    task.wait(0.5)
    if enabled["Avatar Glow"] then
        applyLocalFeature("Avatar Glow", true)
    end
end)

local function setEnabled(name, state)
    enabled[name] = state
    applyFeature(name, state)
    local card = cards[name]
    if card and card.toggle then
        card.toggle.Text = state and "ON" or "OFF"
        card.toggle.BackgroundColor3 = state and purple or Color3.fromRGB(54, 42, 68)
        card.toggle.TextColor3 = textColor
    end
end

local function createSettingsPopup(definition)
    local existing = gui:FindFirstChild("SettingsPopup")
    if existing then
        existing:Destroy()
    end

    local overlay = create("Frame", gui, {
        Name = "SettingsPopup",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.4,
        ZIndex = 20,
    })

    local box = create("Frame", overlay, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(340, 220),
        BackgroundColor3 = panel,
        BorderSizePixel = 0,
        ZIndex = 21,
    })
    corner(box, 14)
    stroke(box, purple, 1.5, 0.1)

    create("TextLabel", box, {
        Position = UDim2.fromOffset(18, 12),
        Size = UDim2.new(1, -65, 0, 28),
        BackgroundTransparency = 1,
        Text = definition.name .. " settings",
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = textColor,
        ZIndex = 22,
    })

    local close = create("TextButton", box, {
        Position = UDim2.new(1, -42, 0, 10),
        Size = UDim2.fromOffset(30, 30),
        BackgroundColor3 = cardColor,
        Text = "×",
        Font = Enum.Font.GothamBold,
        TextSize = 20,
        TextColor3 = textColor,
        ZIndex = 22,
    })
    corner(close, 8)
    close.Activated:Connect(function()
        draggingSlider = false
        activeSlider = nil
        overlay:Destroy()
    end)

    create("TextLabel", box, {
        Position = UDim2.fromOffset(18, 57),
        Size = UDim2.new(1, -36, 0, 22),
        BackgroundTransparency = 1,
        Text = "Intensity",
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = muted,
        ZIndex = 22,
    })

    local track = create("TextButton", box, {
        Position = UDim2.fromOffset(18, 88),
        Size = UDim2.new(1, -36, 0, 12),
        BackgroundColor3 = Color3.fromRGB(54, 42, 68),
        Text = "",
        AutoButtonColor = false,
        ZIndex = 22,
    })
    corner(track, 8)

    local value = intensities[definition.name] or 0.5
    local fill = create("Frame", track, {
        Size = UDim2.fromScale(value, 1),
        BackgroundColor3 = purple,
        BorderSizePixel = 0,
        ZIndex = 23,
    })
    corner(fill, 8)

    local valueText = create("TextLabel", box, {
        Position = UDim2.fromOffset(18, 108),
        Size = UDim2.new(1, -36, 0, 22),
        BackgroundTransparency = 1,
        Text = tostring(math.floor(value * 100)) .. "%",
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextColor3 = purpleSoft,
        ZIndex = 22,
    })

    local modeButton = create("TextButton", box, {
        Position = UDim2.fromOffset(18, 154),
        Size = UDim2.new(1, -36, 0, 36),
        BackgroundColor3 = cardColor,
        Text = "Bind mode: " .. (bindModes[definition.name] or "Toggle"),
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = textColor,
        ZIndex = 22,
    })
    corner(modeButton, 8)
    modeButton.Activated:Connect(function()
        local nextMode = (bindModes[definition.name] or "Toggle") == "Toggle" and "Hold" or "Toggle"
        bindModes[definition.name] = nextMode
        modeButton.Text = "Bind mode: " .. nextMode
    end)

    local function setSliderFromX(x)
        local alpha = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        intensities[definition.name] = alpha
        fill.Size = UDim2.fromScale(alpha, 1)
        valueText.Text = tostring(math.floor(alpha * 100)) .. "%"
        if enabled[definition.name] then
            applyFeature(definition.name, true)
        end
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = true
            activeSlider = setSliderFromX
            setSliderFromX(input.Position.X)
        end
    end)
end

local function notify(message, isError)
    local toast = gui:FindFirstChild("UltraToast")
    if toast then
        toast:Destroy()
    end
    local label = create("TextLabel", gui, {
        Name = "UltraToast",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -18, 1, -18),
        Size = UDim2.fromOffset(280, 42),
        BackgroundColor3 = panel,
        BackgroundTransparency = 0.05,
        Text = message,
        TextWrapped = true,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = isError and Color3.fromRGB(255, 170, 190) or purpleSoft,
        ZIndex = 40,
    })
    corner(label, 10)
    stroke(label, isError and Color3.fromRGB(225, 80, 120) or purple, 1, 0.2)
    task.delay(3, function()
        if label.Parent then
            label:Destroy()
        end
    end)
end

local function makeConfigPayload()
    local payload = {
        enabled = {},
        keybinds = {},
        bindModes = {},
        intensities = {},
        favorites = {},
        skin = selectedSkin,
    }
    for _, definition in ipairs(definitions) do
        payload.enabled[definition.name] = enabled[definition.name] == true
        payload.bindModes[definition.name] = bindModes[definition.name] or "Toggle"
        payload.intensities[definition.name] = intensities[definition.name] or 0.5
        payload.favorites[definition.name] = favorites[definition.name] == true
        if keybinds[definition.name] then
            payload.keybinds[definition.name] = keybinds[definition.name].Name
        end
    end
    return payload
end

local function saveProfile()
    local remote = findRemote("Config", 3)
    if not remote or not remote:IsA("RemoteFunction") then
        notify("Server Script not found. Check ServerScriptService.", true)
        return
    end
    local ok, success, savedAt, message = pcall(function()
        return remote:InvokeServer("Save", makeConfigPayload())
    end)
    if not ok then
        notify("Profile save request failed.", true)
        return
    end
    notify(message or (success and "Profile saved." or "Could not save profile."), not success)
end

local function loadProfile()
    local remote = findRemote("Config", 3)
    if not remote or not remote:IsA("RemoteFunction") then
        notify("Server Script not found. Check ServerScriptService.", true)
        return
    end
    local ok, success, data, message = pcall(function()
        return remote:InvokeServer("Load")
    end)
    if not ok then
        notify("Profile load request failed.", true)
        return
    end
    if not success or typeof(data) ~= "table" then
        notify(message or "No saved profile.", true)
        return
    end

    selectedSkin = typeof(data.skin) == "string" and data.skin or "Default"
    local validSkin = false
    for _, skin in ipairs(skinPresets) do
        if skin.name == selectedSkin then validSkin = true break end
    end
    if not validSkin then selectedSkin = "Default" end

    for _, definition in ipairs(definitions) do
        local state = data.enabled and data.enabled[definition.name]
        enabled[definition.name] = state == true
        keybinds[definition.name] = nil
        bindModes[definition.name] = "Toggle"
        intensities[definition.name] = 0.5
    end
    for name, keyName in pairs(data.keybinds or {}) do
        if typeof(keyName) == "string" and Enum.KeyCode[keyName] then
            keybinds[name] = Enum.KeyCode[keyName]
        end
    end
    for name, mode in pairs(data.bindModes or {}) do
        if mode == "Toggle" or mode == "Hold" then
            bindModes[name] = mode
        end
    end
    for name, amount in pairs(data.intensities or {}) do
        if typeof(amount) == "number" then
            intensities[name] = math.clamp(amount, 0, 1)
        end
    end
    for name, isFavorite in pairs(data.favorites or {}) do
        if typeof(isFavorite) == "boolean" then
            favorites[name] = isFavorite
        end
    end

    networkEnabled = enabled["Network Presence"] ~= false
    for _, definition in ipairs(definitions) do
        if not definition.cosmetic and definition.name ~= "Network Presence" then
            applyLocalFeature(definition.name, enabled[definition.name] == true)
        end
    end
    sendPresence()
    renderPage(activePage)
    notify(message or "Profile loaded.")
end

local function resetProfile()
    for _, definition in ipairs(definitions) do
        enabled[definition.name] = false
        favorites[definition.name] = false
        keybinds[definition.name] = nil
        bindModes[definition.name] = "Toggle"
        intensities[definition.name] = 0.5
        if definition.cosmetic then
            sendPresence()
        else
            applyLocalFeature(definition.name, false)
        end
    end
    networkEnabled = false
    selectedSkin = "Default"
    enabled["Network Presence"] = false
    sendPresence()
    renderPage(activePage)
    notify("Local settings reset.")
end

local function createProfilePanel()
    local box = create("Frame", scroll, {
        Name = "ProfileManager",
        Size = UDim2.new(1, -5, 0, 118),
        BackgroundColor3 = cardColor,
        BorderSizePixel = 0,
        LayoutOrder = 0,
    })
    corner(box, 12)
    stroke(box, purple, 1, 0.62)
    create("TextLabel", box, {
        Position = UDim2.fromOffset(14, 10),
        Size = UDim2.new(1, -28, 0, 20),
        BackgroundTransparency = 1,
        Text = "PROFILE MANAGER",
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = purpleSoft,
    })
    local actions = {
        {text = "SAVE", callback = saveProfile},
        {text = "LOAD", callback = loadProfile},
        {text = "RESET", callback = resetProfile},
    }
    for index, action in ipairs(actions) do
        local button = create("TextButton", box, {
            Position = UDim2.fromOffset(14 + (index - 1) * 104, 48),
            Size = UDim2.fromOffset(94, 38),
            BackgroundColor3 = panel,
            Text = action.text,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextColor3 = textColor,
        })
        corner(button, 8)
        button.Activated:Connect(action.callback)
    end
    create("TextLabel", box, {
        Position = UDim2.new(0, 14, 1, -22),
        Size = UDim2.new(1, -28, 0, 14),
        BackgroundTransparency = 1,
        Text = "Saved per Roblox account when DataStore access is enabled.",
        Font = Enum.Font.Gotham,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = muted,
    })
end

local function createInterfacePanel()
    local box = create("Frame", scroll, {
        Name = "InterfaceSettings",
        Size = UDim2.new(1, -5, 0, 112),
        BackgroundColor3 = cardColor,
        BorderSizePixel = 0,
        LayoutOrder = 1,
    })
    corner(box, 12)
    stroke(box, purple, 1, 0.62)

    create("TextLabel", box, {
        Position = UDim2.fromOffset(14, 9),
        Size = UDim2.new(1, -28, 0, 20),
        BackgroundTransparency = 1,
        Text = "INTERFACE CUSTOMIZATION",
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = purpleSoft,
    })

    create("TextLabel", box, {
        Position = UDim2.fromOffset(14, 32),
        Size = UDim2.new(1, -28, 0, 16),
        BackgroundTransparency = 1,
        Text = "Interface size",
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = muted,
    })

    local scales = {
        {label = "75%", value = 0.75},
        {label = "85%", value = 0.85},
        {label = "95%", value = 0.95},
        {label = "100%", value = 1},
        {label = "110%", value = 1.1},
    }

    local scaleButtons = {}
    local function refreshScaleButtons()
        for _, item in ipairs(scaleButtons) do
            item.button.BackgroundColor3 = math.abs(uiScaleMultiplier - item.value) < 0.001 and purple or panel
            item.button.TextColor3 = textColor
        end
    end

    for index, option in ipairs(scales) do
        local button = create("TextButton", box, {
            Position = UDim2.fromOffset(14 + (index - 1) * 67, 60),
            Size = UDim2.fromOffset(60, 30),
            BackgroundColor3 = panel,
            Text = option.label,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextColor3 = textColor,
        })
        corner(button, 8)
        table.insert(scaleButtons, {button = button, value = option.value})
        button.Activated:Connect(function()
            uiScaleMultiplier = option.value
            updateResponsiveScale()
            refreshScaleButtons()
            notify("Interface size: " .. option.label)
        end)
    end

    local centerButton = create("TextButton", box, {
        Position = UDim2.new(1, -112, 0, 60),
        Size = UDim2.fromOffset(98, 30),
        BackgroundColor3 = panel,
        Text = "CENTER WINDOW",
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        TextColor3 = purpleSoft,
    })
    corner(centerButton, 8)
    centerButton.Activated:Connect(function()
        main.Position = UDim2.fromScale(0.5, 0.5)
        notify("Window position reset.")
    end)

    refreshScaleButtons()
end

local function createSkinPanel(order)
    local box = create("Frame", scroll, {
        Name = "CustomSkins",
        Size = UDim2.new(1, -5, 0, 0),
        BackgroundColor3 = cardColor,
        BorderSizePixel = 0,
        LayoutOrder = order,
    })
    corner(box, 12)
    stroke(box, purple, 1, 0.55)
    create("TextLabel", box, {
        Position = UDim2.fromOffset(14, 9),
        Size = UDim2.new(1, -28, 0, 22),
        BackgroundTransparency = 1,
        Text = "CUSTOM AVATAR SKINS",
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = purpleSoft,
    })
    create("TextLabel", box, {
        Position = UDim2.fromOffset(14, 31),
        Size = UDim2.new(1, -28, 0, 18),
        BackgroundTransparency = 1,
        Text = "Choose a replicated body-color theme",
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = muted,
    })
    local columns = math.clamp(math.floor((scroll.AbsoluteSize.X - 28) / 91), 2, 4)
    local rows = math.ceil(#skinPresets / columns)
    box.Size = UDim2.new(1, -5, 0, 57 + rows * 43 + 10)
    local cellWidth = math.max(76, (scroll.AbsoluteSize.X - 28) / columns)
    local skinButtons = {}
    local function refreshSkinButtons()
        for _, item in ipairs(skinButtons) do
            item.button.BackgroundColor3 = item.skin.name == selectedSkin and purple or panel
            item.button.TextColor3 = textColor
            item.button.Text = (item.skin.name == selectedSkin and "✓ " or "") .. item.skin.label
        end
    end
    for index, skin in ipairs(skinPresets) do
        local column = (index - 1) % columns
        local row = math.floor((index - 1) / columns)
        local button = create("TextButton", box, {
            Position = UDim2.fromOffset(14 + column * cellWidth, 57 + row * 43),
            Size = UDim2.fromOffset(cellWidth - 7, 36),
            BackgroundColor3 = panel,
            Text = skin.label,
            Font = Enum.Font.GothamBold,
            TextSize = 9,
            TextColor3 = textColor,
        })
        corner(button, 8)
        stroke(button, skin.color, 1.5, 0.1)
        table.insert(skinButtons, {button = button, skin = skin})
        button.Activated:Connect(function()
            selectedSkin = skin.name
            sendPresence()
            refreshSkinButtons()
            notify(skin.label .. " skin selected.")
        end)
    end
    refreshSkinButtons()
end

local function createFeatureCard(definition, order)
    local card = create("Frame", scroll, {
        Name = definition.name:gsub("%s+", ""),
        Size = UDim2.new(1, -5, 0, 78),
        BackgroundColor3 = cardColor,
        BorderSizePixel = 0,
        LayoutOrder = order,
    })
    corner(card, 11)
    stroke(card, purple, 1, 0.72)

    create("TextLabel", card, {
        Position = UDim2.fromOffset(14, 10),
        Size = UDim2.new(1, -260, 0, 24),
        BackgroundTransparency = 1,
        Text = definition.name,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = textColor,
    })

    create("TextLabel", card, {
        Position = UDim2.fromOffset(14, 36),
        Size = UDim2.new(1, -260, 0, 25),
        BackgroundTransparency = 1,
        Text = definition.description,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = muted,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })

    local toggle = create("TextButton", card, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.fromOffset(54, 30),
        BackgroundColor3 = Color3.fromRGB(54, 42, 68),
        Text = enabled[definition.name] and "ON" or "OFF",
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = textColor,
    })
    corner(toggle, 8)
    toggle.Activated:Connect(function()
        setEnabled(definition.name, not enabled[definition.name])
    end)

    local bind = create("TextButton", card, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -78, 0.5, 0),
        Size = UDim2.fromOffset(78, 30),
        BackgroundColor3 = panel,
        Text = keybinds[definition.name] and keybinds[definition.name].Name or "BIND",
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = purpleSoft,
    })
    corner(bind, 8)
    bind.Activated:Connect(function()
        waitingForBind = definition.name
        bind.Text = "PRESS..."
        bind.BackgroundColor3 = purple
    end)

    local settingsButton = create("TextButton", card, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -164, 0.5, 0),
        Size = UDim2.fromOffset(30, 30),
        BackgroundColor3 = panel,
        Text = "⚙",
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        TextColor3 = purpleSoft,
    })
    corner(settingsButton, 8)
    settingsButton.Activated:Connect(function()
        createSettingsPopup(definition)
    end)

    local favoriteButton = create("TextButton", card, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -202, 0.5, 0),
        Size = UDim2.fromOffset(30, 30),
        BackgroundColor3 = panel,
        Text = favorites[definition.name] and "★" or "☆",
        Font = Enum.Font.GothamBold,
        TextSize = 17,
        TextColor3 = purpleSoft,
    })
    corner(favoriteButton, 8)
    favoriteButton.Activated:Connect(function()
        favorites[definition.name] = not favorites[definition.name]
        favoriteButton.Text = favorites[definition.name] and "★" or "☆"
        if activePage == "Favorites" and not favorites[definition.name] then
            renderPage("Favorites")
        end
    end)

    cards[definition.name] = {
        frame = card,
        toggle = toggle,
        bind = bind,
        favorite = favoriteButton,
    }
end

local tabNames = {"Dashboard", "Visuals", "Camera", "Cosmetics", "Optimizer", "Favorites", "Settings"}
local tabButtons = {}

local function clearPage()
    for _, child in ipairs(scroll:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end
    cards = {}
end

local function showDashboard()
    clearPage()
    local welcome = create("Frame", scroll, {
        Size = UDim2.new(1, -5, 0, 150),
        BackgroundColor3 = cardColor,
        BorderSizePixel = 0,
        LayoutOrder = 1,
    })
    corner(welcome, 12)
    stroke(welcome, purple, 1, 0.65)

    create("TextLabel", welcome, {
        Position = UDim2.fromOffset(18, 16),
        Size = UDim2.new(1, -36, 0, 34),
        BackgroundTransparency = 1,
        Text = "Welcome to UltraVisuals",
        Font = Enum.Font.GothamBold,
        TextSize = 20,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = purpleSoft,
    })
    create("TextLabel", welcome, {
        Position = UDim2.fromOffset(18, 57),
        Size = UDim2.new(1, -36, 0, 72),
        BackgroundTransparency = 1,
        Text = "Dark Purple Aesthetic  •  1.0.0\nVisual effects, replicated cosmetics and per-feature keybinds.\nPress RightShift to hide or show this panel.",
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextColor3 = muted,
    })

    local presetCard = create("Frame", scroll, {
        Size = UDim2.new(1, -5, 0, 274),
        BackgroundColor3 = cardColor,
        BorderSizePixel = 0,
        LayoutOrder = 2,
    })
    corner(presetCard, 12)
    stroke(presetCard, purple, 1, 0.65)

    create("TextLabel", presetCard, {
        Position = UDim2.fromOffset(16, 10),
        Size = UDim2.new(1, -32, 0, 20),
        BackgroundTransparency = 1,
        Text = "QUICK PRESETS",
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = purpleSoft,
    })

    local presets = {
        {name = "VIOLET DREAM", features = {"Bloom", "Purple Aura", "Halo", "Floating Orbs"}},
        {name = "ANGELIC", features = {"Angel Wings", "Halo", "Butterfly Wings", "Sun Rays"}},
        {name = "CINEMATIC", features = {"Motion Blur", "Depth of Field", "Bloom", "Cinematic Bars"}},
        {name = "NIGHT VIOLET", features = {"Night Mode", "Color Correction", "Purple Aura", "Floating Crown"}},
        {name = "STARRY NIGHT", features = {"Star Halo", "Heart Orbit", "Comet Trail", "Bloom"}},
        {name = "CRYSTAL CORE", features = {"Crystal Wings", "Star Halo", "Avatar Glow", "Violet Atmosphere"}},
        {name = "CELESTIAL", features = {"Angel Wings", "Crystal Wings", "Halo", "Floating Orbs", "Sun Rays"}},
        {name = "PHOENIX", features = {"Phoenix Wings", "Sparkle Aura", "Comet Trail", "Bloom"}},
        {name = "MOONLIGHT", features = {"Moon Halo", "Orbiting Stars", "Violet Atmosphere", "Night Mode"}},
        {name = "STARFALL", features = {"Orbiting Stars", "Star Halo", "Sparkle Aura", "Heart Orbit"}},
    }

    local function applyPreset(preset)
        for _, definition in ipairs(definitions) do
            if definition.page == "Visuals" or definition.page == "Camera" or definition.page == "Cosmetics" then
                setEnabled(definition.name, false)
            end
        end

        for _, featureName in ipairs(preset.features) do
            setEnabled(featureName, true)
        end

        notify(preset.name .. " preset applied.")
    end

    for index, preset in ipairs(presets) do
        local column = (index - 1) % 2
        local row = math.floor((index - 1) / 2)
        local button = create("TextButton", presetCard, {
            Position = UDim2.new(column == 0 and 0 or 0.5, column == 0 and 14 or 4, 0, 38 + row * 42),
            Size = UDim2.new(0.5, -22, 0, 36),
            BackgroundColor3 = panel,
            Text = preset.name,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextColor3 = textColor,
        })
        corner(button, 8)
        stroke(button, purple, 1, 0.75)
        button.Activated:Connect(function()
            applyPreset(preset)
        end)
    end

    create("TextLabel", presetCard, {
        Position = UDim2.fromOffset(16, 250),
        Size = UDim2.new(1, -32, 0, 18),
        BackgroundTransparency = 1,
        Text = "Presets replace active Visuals, Camera and Cosmetics effects.",
        Font = Enum.Font.Gotham,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = muted,
    })

    local hint = create("Frame", scroll, {
        Size = UDim2.new(1, -5, 0, 86),
        BackgroundColor3 = cardColor,
        BorderSizePixel = 0,
        LayoutOrder = 3,
    })
    corner(hint, 12)
    create("TextLabel", hint, {
        Position = UDim2.fromOffset(18, 12),
        Size = UDim2.new(1, -36, 1, -24),
        BackgroundTransparency = 1,
        Text = "NETWORK COSMETICS\nOther players can see your pet, aura, wings and trail only in Roblox experiences that have the UltraVisuals server script installed.",
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextColor3 = textColor,
    })
end

renderPage = function(pageName)
    activePage = pageName
    pageTitle.Text = pageName
    search.Text = ""
    search.PlaceholderText = pageName == "Dashboard" and "No search on dashboard" or "Search functions..."
    search.TextEditable = pageName ~= "Dashboard"

    for name, button in pairs(tabButtons) do
        button.BackgroundColor3 = name == pageName and purple or panel
        button.TextColor3 = name == pageName and textColor or muted
    end

    if pageName == "Dashboard" then
        showDashboard()
        return
    end

    clearPage()
    if pageName == "Settings" then
        createProfilePanel()
        createInterfacePanel()
    end
    local order = pageName == "Settings" and 2 or 0
    if pageName == "Cosmetics" then
        createSkinPanel(0)
        order = 1
    end
    for _, definition in ipairs(definitions) do
        local shouldShow = definition.page == pageName
            or (pageName == "Favorites" and favorites[definition.name] == true)
        if shouldShow then
            order += 1
            createFeatureCard(definition, order)
            if enabled[definition.name] then
                local card = cards[definition.name]
                card.toggle.Text = "ON"
                card.toggle.BackgroundColor3 = purple
            end
        end
    end
end

for index, name in ipairs(tabNames) do
    local button = create("TextButton", navHolder, {
        Name = name,
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = name == "Dashboard" and purple or panel,
        Text = "  " .. name,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = name == "Dashboard" and textColor or muted,
        LayoutOrder = index,
    })
    corner(button, 9)
    button.Activated:Connect(function()
        renderPage(name)
    end)
    tabButtons[name] = button
end

local mobileNav = create("ScrollingFrame", main, {
    Name = "MobileNavigation",
    Position = UDim2.new(0, 8, 1, -62),
    Size = UDim2.new(1, -16, 0, 54),
    BackgroundColor3 = panel,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = purple,
    CanvasSize = UDim2.fromOffset(0, 0),
    Visible = false,
})
corner(mobileNav, 12)
stroke(mobileNav, purple, 1, 0.45)
local mobileNavLayout = create("UIListLayout", mobileNav, {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
    VerticalAlignment = Enum.VerticalAlignment.Center,
})
create("UIPadding", mobileNav, {
    PaddingLeft = UDim.new(0, 6),
    PaddingRight = UDim.new(0, 6),
})
mobileNavLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    mobileNav.CanvasSize = UDim2.fromOffset(mobileNavLayout.AbsoluteContentSize.X + 12, 0)
end)

local function applyDeviceLayout()
    local isMobile = mobileMode
    sidebar.Visible = not isMobile
    mobileNav.Visible = isMobile
    if isMobile then
        content.Position = UDim2.fromOffset(8, 0)
        content.Size = UDim2.new(1, -16, 1, 0)
        header.Size = UDim2.new(1, 0, 0, 90)
        pageTitle.Position = UDim2.fromOffset(8, 10)
        pageTitle.Size = UDim2.new(1, -58, 0, 30)
        pageTitle.TextSize = 19
        subtitleLabel.Visible = false
        search.AnchorPoint = Vector2.new(0, 0)
        search.Position = UDim2.fromOffset(8, 48)
        search.Size = UDim2.new(1, -58, 0, 34)
        pages.Position = UDim2.fromOffset(0, 96)
        pages.Size = UDim2.new(1, 0, 1, -164)
        closeButton.Position = UDim2.new(1, -8, 0, 9)
        closeButton.Size = UDim2.fromOffset(36, 36)
        for _, name in ipairs(tabNames) do
            local button = tabButtons[name]
            button.Parent = mobileNav
            button.Size = UDim2.fromOffset(88, 42)
            button.Text = name
            button.TextXAlignment = Enum.TextXAlignment.Center
            button.TextSize = 10
        end
    else
        content.Position = UDim2.fromOffset(192, 0)
        content.Size = UDim2.new(1, -204, 1, 0)
        header.Size = UDim2.new(1, 0, 0, 76)
        pageTitle.Position = UDim2.fromOffset(8, 13)
        pageTitle.Size = UDim2.new(0.48, 0, 0, 30)
        pageTitle.TextSize = 22
        subtitleLabel.Visible = true
        search.AnchorPoint = Vector2.new(1, 0)
        search.Position = UDim2.new(1, -8, 0, 19)
        search.Size = UDim2.fromOffset(205, 34)
        pages.Position = UDim2.fromOffset(0, 82)
        pages.Size = UDim2.new(1, 0, 1, -90)
        closeButton.Position = UDim2.new(1, -220, 0, 19)
        closeButton.Size = UDim2.fromOffset(30, 34)
        for _, name in ipairs(tabNames) do
            local button = tabButtons[name]
            button.Parent = navHolder
            button.Size = UDim2.new(1, 0, 0, 38)
            button.Text = "  " .. name
            button.TextXAlignment = Enum.TextXAlignment.Left
            button.TextSize = 12
        end
    end
end

search:GetPropertyChangedSignal("Text"):Connect(function()
    if activePage == "Dashboard" then
        return
    end
    local query = string.lower(search.Text)
    for _, definition in ipairs(definitions) do
        local card = cards[definition.name]
        if card then
            local matches = string.find(string.lower(definition.name), query, 1, true)
                or string.find(string.lower(definition.description), query, 1, true)
            card.frame.Visible = query == "" or matches ~= nil
        end
    end
end)

local closeButton = create("TextButton", header, {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -220, 0, 19),
    Size = UDim2.fromOffset(30, 34),
    BackgroundColor3 = cardColor,
    Text = "×",
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    TextColor3 = purpleSoft,
})
corner(closeButton, 8)
applyDeviceLayout()
updateResponsiveScale()
applyDeviceLayout()

if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
        updateResponsiveScale()
        applyDeviceLayout()
    end)
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    if workspace.CurrentCamera then
        workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            updateResponsiveScale()
            applyDeviceLayout()
        end)
        updateResponsiveScale()
        applyDeviceLayout()
    end
end)

local mobileToggle = create("TextButton", gui, {
    Name = "UltraVisualsOpen",
    AnchorPoint = Vector2.new(0, 1),
    Position = UDim2.new(0, 18, 1, -18),
    Size = UDim2.fromOffset(54, 42),
    BackgroundColor3 = panel,
    Text = "UV",
    Font = Enum.Font.GothamBlack,
    TextSize = 16,
    TextColor3 = purpleSoft,
    Visible = false,
    ZIndex = 30,
})
corner(mobileToggle, 12)
stroke(mobileToggle, purple, 1.4, 0.08)

local function setPanelVisible(state)
    main.Visible = state
    mobileToggle.Visible = not state
end

mobileToggle.Activated:Connect(function()
    setPanelVisible(true)
end)

closeButton.Activated:Connect(function()
    setPanelVisible(false)
end)

pageTitle.Active = true
local dragStart = nil
local dragOrigin = nil
local draggingMain = false
pageTitle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingMain = true
        dragStart = input.Position
        dragOrigin = main.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if draggingMain and dragStart and dragOrigin
        and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            dragOrigin.X.Scale,
            dragOrigin.X.Offset + delta.X,
            dragOrigin.Y.Scale,
            dragOrigin.Y.Offset + delta.Y
        )
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingMain = false
        dragStart = nil
        dragOrigin = nil
    end
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if waitingForBind then
        if input.UserInputType == Enum.UserInputType.Keyboard then
            local name = waitingForBind
            if input.KeyCode == Enum.KeyCode.Escape then
                keybinds[name] = nil
            elseif input.KeyCode == Enum.KeyCode.Backspace then
                keybinds[name] = nil
            elseif input.KeyCode ~= Enum.KeyCode.Unknown then
                for otherName, otherKey in pairs(keybinds) do
                    if otherKey == input.KeyCode then
                        keybinds[otherName] = nil
                        local otherCard = cards[otherName]
                        if otherCard then
                            otherCard.bind.Text = "BIND"
                        end
                    end
                end
                keybinds[name] = input.KeyCode
            end
            local card = cards[name]
            if card then
                card.bind.Text = keybinds[name] and keybinds[name].Name or "BIND"
                card.bind.BackgroundColor3 = panel
            end
            waitingForBind = nil
        end
        return
    end

    if processed or UserInputService:GetFocusedTextBox() then
        return
    end

    if input.KeyCode == Enum.KeyCode.RightShift then
        setPanelVisible(not main.Visible)
        return
    end

    if input.UserInputType == Enum.UserInputType.Keyboard then
        for name, keyCode in pairs(keybinds) do
            if keyCode == input.KeyCode then
                if (bindModes[name] or "Toggle") == "Hold" then
                    setEnabled(name, true)
                else
                    setEnabled(name, not enabled[name])
                end
            end
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.Keyboard then
        return
    end
    for name, keyCode in pairs(keybinds) do
        if keyCode == input.KeyCode and (bindModes[name] or "Toggle") == "Hold" then
            setEnabled(name, false)
        end
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if draggingSlider and activeSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        activeSlider(input.Position.X)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingSlider = false
        activeSlider = nil
    end
end)

local frameCounter = 0
local elapsed = 0
RunService.RenderStepped:Connect(function(deltaTime)
    frameCounter += 1
    elapsed += deltaTime
    if elapsed >= 0.5 then
        local fps = math.floor(frameCounter / elapsed + 0.5)
        if fpsLabel then
            fpsLabel.Text = "FPS: " .. tostring(fps)
        end
        if monitorLabel then
            local ping = math.floor(player:GetNetworkPing() * 1000 + 0.5)
            monitorLabel.Text = "FPS: " .. tostring(fps) .. "  |  Ping: " .. tostring(ping) .. " ms"
        end
        frameCounter = 0
        elapsed = 0
    end
end)

enabled["Network Presence"] = true
networkEnabled = true
sendPresence()
task.spawn(function()
    for attempt = 1, 10 do
        if findRemote("Presence", 0) then
            sendPresence()
            return
        end
        task.wait(0.5)
    end
    warn("[UltraVisuals] Server remotes were not found. The local menu is available; install the server Script to enable shared cosmetics.")
end)
renderPage("Dashboard")
