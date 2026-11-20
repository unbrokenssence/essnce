--[[
icant wear clothes cause of dis wounds
Выдыхаю серый дым
Вокруг всего земного шара мы с тобой летим
Мои порезы исчезают, как будто пыль
И ты так далеко от меня на сотни миль
Он хочет со мной биф, но я ему не дам
Я не могу носить одежду из-за этих ран
Когда становится хуёво, я кидаю зан
В моей голове мусор и прочий хлам (Ха)
Выдыхаю этот дым
Я видел столько ужасов, я становлюсь седым
И я уже боюсь представить, с кем будет мой сын
И мы взлетим так высоко, если захотим
И я вдыхаю этот яд, да, я суицидник
Смотрю на своих знакомых, они тебя кинут
Она роллит за меня, и это очень мило
Все те, кто со мной до конца, они незаменимы
Выдыхаю серый дым
Вокруг всего земного шара мы с тобой летим
Мои порезы исчезают, как будто пыль
И ты так далеко от меня на сотни миль
Он хочет со мной биф, но я ему не дам
Я не могу носить одежду из-за этих ран
Когда становится хуёво, я кидаю зан
В моей голове мусор и прочий хлам 
]]
local S = {
    Players             = game:GetService("Players"),
    Workspace           = game:GetService("Workspace"),
    RunService          = game:GetService("RunService"),
    UserInputService    = game:GetService("UserInputService"),
    ReplicatedStorage   = game:GetService("ReplicatedStorage"),
    TweenService        = game:GetService("TweenService"),
    Debris              = game:GetService("Debris"),
    HttpService         = game:GetService("HttpService"),
    SoundService        = game:GetService("SoundService"),
    TextChatService     = game:GetService("TextChatService"),
    VirtualInputManager = game:GetService("VirtualInputManager"),
    Lighting            = game:GetService("Lighting"),
    ContentProvider     = game:GetService("ContentProvider"),
}

local LocalPlayer = S.Players.LocalPlayer
while not LocalPlayer do
    task.wait()
    LocalPlayer = S.Players.LocalPlayer
end
local CurrentCamera = S.Workspace.CurrentCamera
local IsMobile = S.UserInputService.TouchEnabled and not S.UserInputService.KeyboardEnabled

;(function()
    pcall(function()
        if writefile and isfile and getcustomasset then
            local assetFolder = "EssncePw_Assets"
            if not isfolder(assetFolder) then
                pcall(function() makefolder(assetFolder) end)
            end
            local ttfPath = assetFolder .. "/windows-xp-tahoma.ttf"
            local jsonPath = assetFolder .. "/windows-xp-tahoma.json"

            if not isfile(ttfPath) then
                pcall(function()
                    writefile(ttfPath, game:HttpGet("https://github.com/sametexe001/luas/raw/refs/heads/main/fonts/windows-xp-tahoma.ttf"))
                end)
            end
            if not isfile(jsonPath) and isfile(ttfPath) then
                local fontData = {
                    name = "Windows-XP-Tahoma",
                    faces = { {
                        name = "Regular",
                        weight = 200,
                        style = "Regular",
                        assetId = getcustomasset(ttfPath)
                    } }
                }
                pcall(function()
                    writefile(jsonPath, S.HttpService:JSONEncode(fontData))
                end)
            end
            if isfile(jsonPath) then
                _G._EssnceTahomaFont = Font.new(getcustomasset(jsonPath))
            end
        end
    end)
end)()

local BlasterFolder = S.ReplicatedStorage:WaitForChild("Blaster", 5)
if not BlasterFolder then return end
local RemotesFolder = BlasterFolder:WaitForChild("Remotes", 5)

local GameRefs = {
    ShootRemote       = RemotesFolder and RemotesFolder:WaitForChild("Shoot", 3),
    ReloadRemote      = RemotesFolder and RemotesFolder:WaitForChild("Reload", 3),
    KnifeAttack       = RemotesFolder and RemotesFolder:WaitForChild("KnifeAttack", 3),
    DamageConfirmed   = RemotesFolder and RemotesFolder:WaitForChild("DamageConfirmed", 3),
    Constants         = require(BlasterFolder:WaitForChild("Constants")),
    castRaysModule    = require(BlasterFolder:WaitForChild("Utility"):WaitForChild("castRays")),
    BlasterController = require(BlasterFolder:WaitForChild("Scripts"):WaitForChild("BlasterController")),
    laserModule       = require(BlasterFolder:WaitForChild("Effects"):WaitForChild("laserBeamEffect")),
    VMController      = require(BlasterFolder:WaitForChild("Scripts"):WaitForChild("ViewModelController")),
    GuiController     = require(BlasterFolder:WaitForChild("Scripts"):WaitForChild("GuiController")),
    KnifeController   = nil,
    CameraRecoiler    = nil,
}

pcall(function()
    local ScriptsFolder = BlasterFolder:WaitForChild("Scripts", 5)
    if ScriptsFolder then
        local knifeMod = ScriptsFolder:WaitForChild("KnifeController", 3)
        if knifeMod then GameRefs.KnifeController = require(knifeMod) end
        local crMod = ScriptsFolder:WaitForChild("CameraRecoiler", 2)
        if crMod then GameRefs.CameraRecoiler = require(crMod) end
    end
end)

local playCustomSound = (function()
    local AssetSounds = {
        ["Bameware"]      = "rbxassetid://3124331820",
        ["Bell"]          = "rbxassetid://6534947240",
        ["Bubble"]        = "rbxassetid://6534947588",
        ["Pick"]          = "rbxassetid://1347140027",
        ["Pop"]           = "rbxassetid://198598793",
        ["Rust"]          = "rbxassetid://1255040462",
        ["Skeet"]         = "rbxassetid://5447626464",
        ["Mario Coin"]    = "rbxassetid://5709456554",
        ["COD Hitmarker"] = "rbxassetid://160432334",
        ["Minecraft XP"]  = "rbxassetid://1053296915",
        ["Neverlose"]     = "rbxassetid://6607204501",
        ["Fatality"]      = "rbxassetid://6534947869",
    }

    return function(name, volume)
        if not name or name == "None" or name == "Default" then return end
        local assetId = AssetSounds[name]
        if not assetId then return end

        local snd = Instance.new("Sound")
        snd.SoundId = assetId
        snd.Volume = volume or 1
        snd.Looped = false
        snd.Parent = S.SoundService
        snd:Play()
        S.Debris:AddItem(snd, 4)
    end
end)()

local function getGuiParent()
    local ok, parent = pcall(function()
        return (gethui and gethui()) or game:GetService("CoreGui")
    end)
    if ok and parent then return parent end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local HitOverlay = {}
;(function()
    local EDGE_SIZE = 130
    local EXP_FLOOR = math.exp(-4)
    local crcTable = {}
    for i = 0, 255 do
        local c = i
        for _ = 1, 8 do
            if bit32.band(c, 1) == 1 then
                c = bit32.bxor(0xEDB88320, bit32.rshift(c, 1))
            else
                c = bit32.rshift(c, 1)
            end
        end
        crcTable[i] = c
    end

    local function crc32(buf, offset, length)
        local crc = 0xFFFFFFFF
        for i = offset, offset + length - 1 do
            crc = bit32.bxor(crcTable[bit32.band(bit32.bxor(crc, buffer.readu8(buf, i)), 255)], bit32.rshift(crc, 8))
        end
        return bit32.bxor(crc, 0xFFFFFFFF)
    end

    local function writeU32BE(buf, offset, value)
        buffer.writeu8(buf, offset, bit32.band(bit32.rshift(value, 24), 255))
        buffer.writeu8(buf, offset + 1, bit32.band(bit32.rshift(value, 16), 255))
        buffer.writeu8(buf, offset + 2, bit32.band(bit32.rshift(value, 8), 255))
        buffer.writeu8(buf, offset + 3, bit32.band(value, 255))
    end

    local function edgeAlpha(nx, ny)
        local gx = math.max(nx * EDGE_SIZE * 0.5 - 1, 0)
        local gy = math.max(math.abs(ny * 2 - 1) * EDGE_SIZE * 0.5 - 1, 0)
        local dist = math.sqrt(gx * gx + gy * gy)
        local t = math.clamp(dist / 62, 0, 1)
        return (math.exp(-4 * (1 - t) ^ 2) - EXP_FLOOR) / (1 - EXP_FLOOR)
    end

    local function buildPng(width, height, alphaFn)
        local rowBytes = 1 + width * 4
        local rawSize = height * rowBytes
        local raw = buffer.create(rawSize)
        local s1, s2 = 1, 0
        local function adler(byte)
            s1 = (s1 + byte) % 65521
            s2 = (s2 + s1) % 65521
        end

        local pos = 0
        for y = 0, height - 1 do
            local ny = (y + 0.5) / height
            buffer.writeu8(raw, pos, 0)
            adler(0)
            pos = pos + 1
            for x = 0, width - 1 do
                local a = math.floor(math.clamp(alphaFn(math.abs((x + 0.5) / width * 2 - 1), ny), 0, 1) * 255 + 0.5)
                buffer.writeu8(raw, pos, 255)
                buffer.writeu8(raw, pos + 1, 255)
                buffer.writeu8(raw, pos + 2, 255)
                buffer.writeu8(raw, pos + 3, a)
                adler(255)
                adler(255)
                adler(255)
                adler(a)
                pos = pos + 4
            end
        end

        local blocks = math.max(1, math.ceil(rawSize / 65535))
        local idatLen = 2 + blocks * 5 + rawSize + 4
        local out = buffer.create(8 + 25 + (12 + idatLen) + 12)
        local o = 0

        for _, byte in ipairs({ 137, 80, 78, 71, 13, 10, 26, 10 }) do
            buffer.writeu8(out, o, byte)
            o = o + 1
        end

        writeU32BE(out, o, 13)
        buffer.writestring(out, o + 4, "IHDR")
        writeU32BE(out, o + 8, width)
        writeU32BE(out, o + 12, height)
        buffer.writeu8(out, o + 16, 8)
        buffer.writeu8(out, o + 17, 6)
        buffer.writeu8(out, o + 18, 0)
        buffer.writeu8(out, o + 19, 0)
        buffer.writeu8(out, o + 20, 0)
        writeU32BE(out, o + 21, crc32(out, o + 4, 17))
        o = o + 25

        local idatStart = o
        writeU32BE(out, o, idatLen)
        buffer.writestring(out, o + 4, "IDAT")
        o = o + 8
        buffer.writeu8(out, o, 120)
        buffer.writeu8(out, o + 1, 1)
        o = o + 2

        local remaining, src = rawSize, 0
        while remaining > 0 do
            local n = math.min(65535, remaining)
            buffer.writeu8(out, o, (remaining - n == 0) and 1 or 0)
            buffer.writeu8(out, o + 1, bit32.band(n, 255))
            buffer.writeu8(out, o + 2, bit32.band(bit32.rshift(n, 8), 255))
            local nlen = bit32.band(bit32.bnot(n), 65535)
            buffer.writeu8(out, o + 3, bit32.band(nlen, 255))
            buffer.writeu8(out, o + 4, bit32.band(bit32.rshift(nlen, 8), 255))
            o = o + 5
            buffer.copy(out, o, raw, src, n)
            o = o + n
            src = src + n
            remaining = remaining - n
        end

        writeU32BE(out, o, s2 * 65536 + s1)
        o = o + 4
        writeU32BE(out, o, crc32(out, idatStart + 4, 4 + idatLen))
        o = o + 4

        writeU32BE(out, o, 0)
        buffer.writestring(out, o + 4, "IEND")
        writeU32BE(out, o + 8, crc32(out, o + 4, 4))

        return buffer.tostring(out)
    end

    local cachedOverlayImage = nil
    local function ensureOverlayImage()
        if cachedOverlayImage then return cachedOverlayImage end
        if buffer and type(writefile) == "function" and type(isfile) == "function" and type(getcustomasset) == "function" then
            local fileName = "hit_overlay_edge_v3.png"
            if not isfile(fileName) then
                local okBuild, png = pcall(buildPng, EDGE_SIZE, EDGE_SIZE, edgeAlpha)
                if okBuild and type(png) == "string" then
                    pcall(writefile, fileName, png)
                end
            end
            if isfile(fileName) then
                local okAsset, asset = pcall(getcustomasset, fileName)
                if okAsset and type(asset) == "string" and asset ~= "" then
                    cachedOverlayImage = asset
                    return asset
                end
            end
        end
        cachedOverlayImage = "rbxassetid://1316045217"
        return cachedOverlayImage
    end

    local overlayGui, overlayLabel
    local overlayActive = false
    local overlayStartTime = 0
    local overlayLevel = 0
    local overlayPeak = 1
    local overlayStartFraction = 0

    local function ensureOverlayGui()
        if overlayGui and overlayGui.Parent then return true end
        local img = ensureOverlayImage()

        local newGui = Instance.new("ScreenGui")
        newGui.Name = "EssnceHitOverlayGui"
        newGui.IgnoreGuiInset = true
        newGui.ResetOnSpawn = false
        newGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        newGui.DisplayOrder = 1000
        newGui.Parent = getGuiParent()

        local lbl = Instance.new("ImageLabel")
        lbl.Name = "Edge"
        lbl.BackgroundTransparency = 1
        lbl.Size = UDim2.fromScale(1, 1)
        lbl.Image = img or "rbxassetid://1316045217"
        lbl.ImageColor3 = Color3.fromRGB(255, 60, 60)
        lbl.ImageTransparency = 1
        lbl.ScaleType = Enum.ScaleType.Slice
        lbl.SliceCenter = Rect.new(64, 64, 66, 66)
        lbl.SliceScale = 4.2
        lbl.Parent = newGui

        overlayGui = newGui
        overlayLabel = lbl
        return true
    end

    local function smoothStep(t)
        return t * t * (3 - 2 * t)
    end

    local function overlayEnvelope(t)
        if t < 0.18 then
            return overlayStartFraction + (1 - overlayStartFraction) * smoothStep(t / 0.18)
        end
        return 1 - smoothStep((t - 0.18) / 0.95)
    end

    function HitOverlay.Emit(customColor)
        if not ensureOverlayGui() then return end
        overlayLabel.ImageColor3 = customColor or Color3.fromRGB(255, 60, 60)

        local current = overlayActive and overlayLevel or 0
        overlayPeak = math.max(1, current)
        overlayStartFraction = overlayPeak > 0 and math.min(current / overlayPeak, 1) or 0
        overlayStartTime = os.clock()
        overlayActive = true
    end

    function HitOverlay.Update(dur)
        if overlayActive and overlayLabel then
            dur = dur or 1.13
            local t = os.clock() - overlayStartTime
            if t >= dur then
                overlayActive = false
                overlayLevel = 0
                overlayLabel.ImageTransparency = 1
            else
                overlayLevel = overlayEnvelope(t / dur) * overlayPeak
                overlayLabel.ImageTransparency = math.clamp(1 - overlayLevel * 0.85, 0.08, 1)
            end
        end
    end
end)()

local Config = {
    SilentAim           = false,
    AutoShoot           = false,
    InstantReload       = false,
    RapidFire           = false,
    RapidFireROF        = 2400,
    WallCheck           = true,
    TeamCheck           = true,
    TargetNPCs          = false,
    Hitscan             = { "Head", "Torso", "Arms", "Legs" },
    PreferPart          = "Head",
    TargetSelection     = "Closest Distance",
    FOVEnabled          = false,
    FOVRadius           = 180,
    ShowFOV             = false,
    FOVColor            = Color3.fromRGB(160, 90, 220),
    FOVGlow             = false,
    HitChance           = 100,

    TracersEnabled      = false,
    OtherTracers        = false,
    TracerTexture       = "Default",
    TracerColor         = Color3.fromRGB(160, 90, 220),
    TracerWidth         = 0.3,
    TracerTransparency  = 0,
    TracerLifetime      = 2,

    KillEffectEnabled   = false,
    KillEffectType      = "Lightning",
    KillEffectColor     = Color3.fromRGB(190, 215, 255),

    ThirdPerson              = false,
    ThirdPersonSmartDisabler = false,
    ThirdPersonDistance      = 10,
    SmoothThirdPerson        = false,
    ThirdPersonSmoothSpeed   = 10,
    CameraLag                = 5,

    AspectRatioEnabled   = false,
    AspectRatioValue     = 1.00,
    AspectRatioWorldOnly = true,

    AntiAimEnabled      = false,
    Pitch               = "None",
    PitchRandomRange    = 25,
    PitchRandomTicks    = 2,
    Yaw                 = "None",
    YawJitterRange      = 45,
    YawJitterTicks      = 4,
    YawRandomTicks      = 6,
    YawSpinSpeed        = 10,

    HysteriaDefensive         = false,
    HysteriaDefensiveOnlyJump = false,
    HysteriaFreestanding      = false,
    HysteriaManualLeft        = false,
    HysteriaManualRight       = false,

    WidgetWatermark    = false,
    WidgetButterfly    = false,
    WidgetHitlogs      = false,
    WidgetSlowed       = false,
    WidgetManualArrows = false,

    CrouchSlideToggle   = false,
    FastStrafe          = false,
    FastStrafeSpeed     = 35,
    NoShiftSlowdown     = false,
    EdgeJump            = false,
    PixelSurf           = false,
    AutoJump            = false,
    Noclip              = false,
    Fly                 = false,
    FlySpeed            = 50,

    EmoteGriddy         = false,

    MobileFreezeButtons = false,
    MobileBtnAntiAim    = false,
    MobileBtnManualL    = false,
    MobileBtnManualR    = false,
    MobileBtnCrouch     = false,
    MobileBtnEdgeJump   = false,
    MobileBtnPixelSurf  = false,
    MobileBtnAutoJump   = false,
    MobileBtnNoclip     = false,
    MobileBtnFly        = false,
    MobileBtnTP         = false,
    MobileBtnGriddy     = false,

    NoCameraShake       = false,
    NoShootAnim         = false,
    NoSpread            = false,
    NoRecoil            = false,

    DefensiveDT         = false,
    DefensiveDistance   = 4,

    FastKnife           = false,

    HitSound            = "Default",
    HitSoundVolume      = 1,
    HitOverlayEnabled   = false,
    HitOverlayColor     = Color3.fromRGB(255, 60, 60),
    HitOverlayDuration  = 1.13,
    TrashTalk           = false,

    ESPBoxEnabled         = false,
    ESPBoxColor           = Color3.fromRGB(255, 255, 255),
    ESPOutlineEnabled     = false,
    ESPOutlineColor       = Color3.fromRGB(0, 0, 0),
    ESPSkeletonEnabled    = false,
    ESPSkeletonColor      = Color3.fromRGB(255, 255, 255),
    ESPNameEnabled        = false,
    ESPNameColor          = Color3.fromRGB(255, 255, 255),
    ESPHealthEnabled      = false,
    ESPHealthColor        = Color3.fromRGB(0, 255, 100),
    ESPAmmoEnabled        = false,
    ESPAmmoColor          = Color3.fromRGB(0, 150, 255),
    ESPWeaponEnabled      = false,
    ESPWeaponColor        = Color3.fromRGB(255, 255, 255),
    ESPDistanceEnabled    = false,
    ESPDistanceColor      = Color3.fromRGB(200, 200, 200),
    ESPTeamCheck          = true,
    ESPTextSize           = 13,

    ESPGlowChamsEnabled   = false,
    ESPGlowChamsColor     = Color3.fromRGB(255, 70, 170),

    ESPGlowHealth         = false,
    ESPGlowAmmo           = false,
    ESPGlowIntensity      = 75,

    VMChamsWeaponEnabled          = false,
    VMChamsWeaponColor            = Color3.fromRGB(255, 255, 255),
    VMChamsWeaponMaterial         = "ForceField",
    VMChamsWeaponTrans            = 0,
    VMChamsWeaponHighlightFill    = Color3.fromRGB(255, 255, 255),
    VMChamsWeaponHighlightOutline = Color3.fromRGB(160, 90, 220),
    VMChamsWeaponFillTrans        = 0.5,
    VMChamsWeaponOutlineTrans     = 0,

    VMChamsArmsEnabled          = false,
    VMChamsArmsColor            = Color3.fromRGB(160, 90, 220),
    VMChamsArmsMaterial         = "ForceField",
    VMChamsArmsTrans            = 0.2,
    VMChamsArmsHighlightFill    = Color3.fromRGB(160, 90, 220),
    VMChamsArmsHighlightOutline = Color3.fromRGB(255, 255, 255),
    VMChamsArmsFillTrans        = 0.5,
    VMChamsArmsOutlineTrans     = 0,

    SelfChamsEnabled          = false,
    SelfChamsColor            = Color3.fromRGB(160, 90, 220),
    SelfChamsMaterial         = "ForceField",
    SelfChamsTrans            = 0,
    SelfChamsHighlightFill    = Color3.fromRGB(160, 90, 220),
    SelfChamsHighlightOutline = Color3.fromRGB(255, 255, 255),
    SelfChamsFillTrans        = 0.5,
    SelfChamsOutlineTrans     = 0,

    VMOffsetEnabled       = false,
    VMOffsetX             = 0,
    VMOffsetY             = 0,
    VMOffsetZ             = 0,
    VMOffsetRoll          = 0,

    CXEnabled             = false,
    CXColor               = Color3.fromRGB(255, 184, 243),
    CXOutline             = true,
    CXOutlineColor        = Color3.fromRGB(15, 15, 15),
    CXThick               = 2,
    CXLen                 = 6,
    CXGap                 = 10,
    CXRot                 = 0,
    CXAnim                = "none",
    CXSpeed               = 1,
    CXFollow              = false,
    CXFade                = true,
    CXGlow                = true,
    CXGlowColor           = Color3.fromRGB(255, 120, 220),
    CXGlowSize            = 40,
    CXGlowAlpha           = 0.6,
    CXPulse               = false,
    CXSpinGame            = false,
    CXSpinSpeed           = 15,
    CXSpinType            = "ease",

    RainEnabled           = false,
    RainColor             = Color3.fromRGB(255, 255, 255),
    RainType              = "rain",
    RainRate              = 100,
    RainSound             = true,
    RainVol               = 50,

    LightningEnabled      = false,
    LightningColor        = Color3.fromRGB(190, 215, 255),
    LightningMin          = 4,
    LightningMax          = 9,
    LightningDist         = 380,
    LightningThick        = 9,
    LightningBranches     = true,
    LightningFlash        = true,
    LightningSound        = true,
    LightningVol          = 100,

    AmbienceEnabled       = true,
    AmbienceMuffle        = 80,

    SkyboxEnabled         = false,
    SkyboxCurrent         = "HD",
    FullBrightEnabled     = false,

    GlossyWorldEnabled    = false,
    GlossyIntensity       = 60,

    WorldGroup1Enabled    = false,
    WorldGroup1Color      = Color3.fromRGB(120, 180, 255),
    WorldGroup2Enabled    = false,
    WorldGroup2Color      = Color3.fromRGB(255, 120, 180),

    WorldColorEnabled     = false,
    WorldTintColor        = Color3.fromRGB(180, 220, 255),
    WorldBrightness       = 0.05,
    WorldContrast         = 0.1,
    WorldSaturation       = 0.2,

    ParticlesEnabled      = false,
    ParticlesColor        = Color3.fromRGB(255, 255, 255),
    ParticlesSize         = 1.2,
    ParticlesSpeed        = 2.5,
    ParticlesRate         = 25,
    ParticlesTransparency = 0.1,
    ParticlesRadius       = 65,

    BloomEnabled          = false,
    BloomIntensity        = 1.5,
    BloomSize             = 24,
    BloomThreshold        = 0.95,

    AtmosphereEnabled     = false,
    AtmosphereColor       = Color3.fromRGB(199, 212, 255),
    AtmosphereDecay       = Color3.fromRGB(106, 112, 125),
    AtmosphereHaze        = 1,
    AtmosphereGlare       = 10,
    AtmosphereOffset      = 0,
    AtmosphereDensity     = 0.35,

    NebulaEnabled         = false,
    NebulaColor           = Color3.fromRGB(173, 216, 230),
}

local HysteriaHUD = {}
local MobileButtons = {}
local CustomCrosshair = {}
local WeatherSystem = {}
local WorldVisuals = {}
local GriddyEmote = {}
local GlowChamsSystem = {}

local State = {
    LastShotTarget        = nil,
    LastShotTimestamp     = 0,
    LastShotPartName      = "head",
    LastShotConfirmed     = false,
    LastAutoShootTime     = 0,
    LastLocalShootTick    = 0,
    LastKnifeAttackTime   = 0,
    ActiveController      = nil,
    ActiveKnifeController = nil,
    OriginalWeaponStats   = setmetatable({}, {__mode = "k"}),

    OriginalCameraMode    = LocalPlayer.CameraMode,
    OriginalMinZoom       = LocalPlayer.CameraMinZoomDistance,
    OriginalMaxZoom       = LocalPlayer.CameraMaxZoomDistance,
    ActiveVMModels        = setmetatable({}, {__mode = "k"}),
    LastEffectiveTPState  = false,
    IsCrouchSlideToggled  = false,
    LastCrouchToggleTime  = 0,
    -- мост со встроенным Model Changer (свои модели рук/оружия)
    CustomVMModel         = nil,   -- игровой вьюмодел, заменённый своим (его чамсы не трогаем)
    ChamsAPI              = nil,   -- applyPart/forget: чамсы + глянец для своих деталей
    Skins                 = nil,   -- API вкладки Skins
}

local AA = {
    DownCameraCFrame       = CFrame.lookAt(Vector3.zero, Vector3.new(0, -1, 0)),
    UpCameraCFrame         = CFrame.lookAt(Vector3.zero, Vector3.new(0, 1, 0)),
    CurrentRandomPitch     = -0.436332,
    CurrentRandomCFrame    = CFrame.lookAt(Vector3.zero, Vector3.new(0, -1, 0)),
    PitchRandomTick        = 0,
    PitchOscDirection      = 1,

    YawJitterTick          = 0,
    YawRandomTick          = 0,
    JitterSide             = false,
    CurrentJitterAngle     = 0,
    CurrentRandomYaw       = 0,
    CurrentSpinYaw         = 0,
    CurrentActiveYawDeg    = 0,
    CurrentActivePitchDeg  = 0,
    CurrentActiveAAMode    = "NONE",

    DefensiveTickCounter   = 0,
    CurrentDefensivePitch  = 0,
    CurrentDefensiveCFrame = CFrame.lookAt(Vector3.zero, Vector3.new(0, -1, 0)),
    CurrentDefensiveYaw    = 0,
}

local UI = {
    Window                  = nil,
    antiAimToggleUI         = nil,
    crouchSlideToggleUI     = nil,
    edgeJumpToggleUI        = nil,
    pixelSurfToggleUI       = nil,
    autoJumpToggleUI        = nil,
    noclipToggleUI          = nil,
    flyToggleUI             = nil,
    thirdPersonToggleUI     = nil,
    aspectRatioToggleUI     = nil,
    manualLeftToggleUI      = nil,
    manualRightToggleUI     = nil,
    skyboxToggleUI          = nil,
    griddyToggleUI          = nil,
    wepHlFillTransSlider    = nil,
    wepHlOutlineTransSlider = nil,
    armHlFillTransSlider    = nil,
    armHlOutlineTransSlider = nil,
    selfHlFillTransSlider   = nil,
    selfHlOutlineTransSlider= nil,
}

local triggerTrashTalk = (function()
    local TrashTalkPhrases = {
        "{name} owned by essencePw",
        "Аууу а где противники то?",
        "Ты из будки выйди а потом вырыгивай",
        "missed due to velocity spoof",
        "норм ты улетел",
        "ged god ged essnce",
        "missed due to unpredicted occasion",
        "1",
        "однерка тебе",
        "{name} leave-poor dog",
        
    }
    local AvailableTrashTalk = {}
    local lastTrashTalkTime = 0

    return function(targetName)
        if not Config.TrashTalk then return end
        local now = os.clock()
        if (now - lastTrashTalkTime) < 0.65 then return end
        lastTrashTalkTime = now

        if #AvailableTrashTalk == 0 then
            for i = 1, #TrashTalkPhrases do
                AvailableTrashTalk[i] = TrashTalkPhrases[i]
            end
        end

        local idx = math.random(1, #AvailableTrashTalk)
        local raw = table.remove(AvailableTrashTalk, idx)
        local msg = raw:gsub("{name}", targetName or "enemy")

        pcall(function()
            if S.TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
                local ch = S.TextChatService.TextChannels:FindFirstChild("RBXGeneral")
                if ch then ch:SendAsync(msg) end
            else
                local events = S.ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
                local say = events and events:FindFirstChild("SayMessageRequest")
                if say then say:FireServer(msg, "All") end
            end
        end)
    end
end)()

local function isKnifeToolName(name)
    local n = tostring(name or ""):lower()
    return n:find("knife", 1, true) ~= nil
        or n:find("karambit", 1, true) ~= nil
        or n:find("butterfly", 1, true) ~= nil
        or n == "m9"
end

local function isDeagleEquipped()
    local char = LocalPlayer.Character
    if not char then return false end
    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then return false end
    if isKnifeToolName(tool.Name) then return false end
    local n = tool.Name:lower()
    if n:find("deagle", 1, true) or n:find("desert eagle", 1, true) then
        return true
    end
    if State.ActiveController and State.ActiveController.equipped and State.ActiveController.blaster == tool then
        return true
    end
    return false
end

local function isThirdPersonEffective()
    if not Config.ThirdPerson then return false end
    if Config.ThirdPersonSmartDisabler then
        return isDeagleEquipped()
    end
    return true
end

local function setHeldItemsTransparency(char, trans)
    if not char then return end
    for _, child in ipairs(char:GetChildren()) do
        if child:IsA("Tool") or (child:IsA("Model") and (child.Name == "Item" or child.Name:lower():find("blaster") or child.Name:lower():find("knife") or child.Name:lower():find("weapon") or child.Name:lower():find("gun"))) then
            for _, desc in ipairs(child:GetDescendants()) do
                if desc:IsA("BasePart") then
                    desc.LocalTransparencyModifier = trans
                end
            end
        end
    end
end

local function applyEffectiveThirdPerson(effectiveEnabled, saveOriginal)
    local char = LocalPlayer.Character
    if effectiveEnabled then
        if saveOriginal then
            State.OriginalCameraMode = LocalPlayer.CameraMode
            State.OriginalMinZoom    = LocalPlayer.CameraMinZoomDistance
            State.OriginalMaxZoom    = LocalPlayer.CameraMaxZoomDistance
        end

        LocalPlayer.CameraMode = Enum.CameraMode.Classic
        LocalPlayer.CameraMinZoomDistance = Config.ThirdPersonDistance
        LocalPlayer.CameraMaxZoomDistance = Config.ThirdPersonDistance

        setHeldItemsTransparency(char, 0)
    else
        LocalPlayer.CameraMode = State.OriginalCameraMode or Enum.CameraMode.Classic
        LocalPlayer.CameraMinZoomDistance = 0.5
        LocalPlayer.CameraMaxZoomDistance = 0.5

        setHeldItemsTransparency(char, 1)

        for model in pairs(State.ActiveVMModels) do
            if model and model.Parent then
                for _, desc in ipairs(model:GetDescendants()) do
                    if desc:IsA("BasePart") then
                        desc.LocalTransparencyModifier = 0
                    end
                end
            end
        end
    end
    State.LastEffectiveTPState = effectiveEnabled
end

local function updateThirdPersonState(enabled)
    Config.ThirdPerson = enabled
    local eff = isThirdPersonEffective()
    applyEffectiveThirdPerson(eff, enabled)
    if MobileButtons.Sync then MobileButtons.Sync("ThirdPerson", enabled) end
end

;(function()
    local savedCamCF = nil
    local savedParts = {}

    local function restoreAspectState()
        local camera = S.Workspace.CurrentCamera
        if camera and savedCamCF then
            camera.CFrame = savedCamCF
            savedCamCF = nil
        end

        for part, origCF in pairs(savedParts) do
            if part and part.Parent then
                part.CFrame = origCF
            end
        end
        table.clear(savedParts)
    end

    local function collectViewmodels(camera)
        local models = {}
        local looseParts = {}
        local seenModels = {}

        for _, child in ipairs(camera:GetChildren()) do
            if child:IsA("Model") and not seenModels[child] then
                seenModels[child] = true
                table.insert(models, child)
            elseif child:IsA("BasePart") then
                table.insert(looseParts, child)
            end
        end

        for model in pairs(State.ActiveVMModels) do
            if model and model.Parent and not seenModels[model] then
                seenModels[model] = true
                table.insert(models, model)
            end
        end

        local wsViewModels = S.Workspace:FindFirstChild("ViewModels") or S.Workspace:FindFirstChild("Viewmodel")
        if wsViewModels then
            if wsViewModels:IsA("Model") and not seenModels[wsViewModels] then
                seenModels[wsViewModels] = true
                table.insert(models, wsViewModels)
            else
                for _, child in ipairs(wsViewModels:GetChildren()) do
                    if child:IsA("Model") and not seenModels[child] then
                        seenModels[child] = true
                        table.insert(models, child)
                    end
                end
            end
        end

        return models, looseParts
    end

    S.RunService.Stepped:Connect(restoreAspectState)
    S.RunService.Heartbeat:Connect(restoreAspectState)
    S.UserInputService.InputBegan:Connect(function()
        restoreAspectState()
    end)

    S.RunService:BindToRenderStep("EssnceAspectRestore", Enum.RenderPriority.First.Value, restoreAspectState)

    S.RunService:BindToRenderStep("EssnceAspectApply", Enum.RenderPriority.Last.Value + 5000, function()
        if not Config.AspectRatioEnabled then return end
        local camera = S.Workspace.CurrentCamera
        if not camera then return end

        local ratio = Config.AspectRatioValue or 1.0
        if math.abs(ratio - 1.0) > 0.001 then
            local cleanCamCF = camera.CFrame
            savedCamCF = cleanCamCF

            local yScale = 1 / ratio
            local scaleMatrix = CFrame.new(
                0, 0, 0,
                1, 0, 0,
                0, yScale, 0,
                0, 0, 1
            )

            if Config.AspectRatioWorldOnly and not isThirdPersonEffective() then
                local models, looseParts = collectViewmodels(camera)
                local compensateTransform = cleanCamCF * scaleMatrix * cleanCamCF:Inverse()

                for _, model in ipairs(models) do
                    local jointedParts = {}
                    for _, desc in ipairs(model:GetDescendants()) do
                        if (desc:IsA("Motor6D") or desc:IsA("Weld")) and desc.Part1 then
                            jointedParts[desc.Part1] = true
                        end
                    end

                    local root = model.PrimaryPart
                        or model:FindFirstChild("HumanoidRootPart")
                        or model:FindFirstChild("CameraBone")
                        or model:FindFirstChildWhichIsA("BasePart")

                    if root then
                        savedParts[root] = root.CFrame
                        root.CFrame = compensateTransform * root.CFrame
                    end

                    for _, desc in ipairs(model:GetDescendants()) do
                        if desc:IsA("BasePart") and desc ~= root and not jointedParts[desc] then
                            savedParts[desc] = desc.CFrame
                            desc.CFrame = compensateTransform * desc.CFrame
                        end
                    end
                end

                for _, part in ipairs(looseParts) do
                    savedParts[part] = part.CFrame
                    part.CFrame = compensateTransform * part.CFrame
                end
            end

            camera.CFrame = cleanCamCF * scaleMatrix
        end
    end)
end)()

;(function()
    local lastHitTriggerTime = 0
    local function onHit(dmgAmount)
        local now = os.clock()
        if (now - lastHitTriggerTime) < 0.05 then return end
        lastHitTriggerTime = now
        State.LastShotConfirmed = true

        if Config.HitSound and Config.HitSound ~= "Default" and Config.HitSound ~= "None" then
            playCustomSound(Config.HitSound, Config.HitSoundVolume)
        end
        if Config.HitOverlayEnabled then
            HitOverlay.Emit(Config.HitOverlayColor)
        end

        local targetRef = State.LastShotTarget
        local targetName = (targetRef and targetRef.Player and (targetRef.Player.DisplayName or targetRef.Player.Name))
            or (targetRef and targetRef.Character and targetRef.Character.Name)
            or "enemy"

        local isKill = false
        local killPos = nil
        if targetRef and targetRef.Character then
            local tHum = targetRef.Humanoid or targetRef.Character:FindFirstChildOfClass("Humanoid")
            local tRoot = targetRef.Character:FindFirstChild("HumanoidRootPart") or targetRef.Part
            if tHum and tHum.Health <= 0 then
                isKill = true
            end
            if tRoot then
                killPos = tRoot.Position
            elseif targetRef.Position then
                killPos = targetRef.Position
            end
        end

        if isKill and Config.KillEffectEnabled and Config.KillEffectType == "Lightning" and killPos and WeatherSystem.Strike then
            if targetRef and not targetRef._KillEffectTriggered then
                targetRef._KillEffectTriggered = true
                task.spawn(function()
                    WeatherSystem.Strike(killPos, true, Config.KillEffectColor, true)
                end)
            end
        end

        if HysteriaHUD.PushLog then
            local partStr = tostring(State.LastShotPartName or "head"):lower()
            if isKill then
                HysteriaHUD.PushLog("hit", string.format('<font transparency="0.5">Killed </font>%s<font transparency="0.5"> in </font>%s', targetName, partStr))
            else
                local dmg = typeof(dmgAmount) == "number" and math.floor(dmgAmount) or 50
                HysteriaHUD.PushLog("hit", string.format('<font transparency="0.5">Hit </font>%s<font transparency="0.5"> for </font>%d', targetName, dmg))
            end
        end

        if Config.TrashTalk then
            triggerTrashTalk(targetName)
        end
    end

    if not _G._EssnceGuiHitmarkerHooked and GameRefs.GuiController and GameRefs.GuiController.showHitmarker then
        _G._EssnceGuiHitmarkerHooked = true
        local oldShowHitmarker = GameRefs.GuiController.showHitmarker
        GameRefs.GuiController.showHitmarker = function(self, ...)
            local args = {...}
            task.spawn(function() onHit(args[1]) end)
            return oldShowHitmarker(self, ...)
        end
    end

    if GameRefs.DamageConfirmed and not _G._EssnceDamageConfirmedHooked then
        _G._EssnceDamageConfirmedHooked = true
        GameRefs.DamageConfirmed.OnClientEvent:Connect(function(...)
            local args = {...}
            onHit(args[1])
        end)
    end
end)()

local performDefensiveWarp = (function()
    local lastWarpTime = 0
    local warpRayParams = RaycastParams.new()
    warpRayParams.FilterType = Enum.RaycastFilterType.Exclude
    warpRayParams.IgnoreWater = true

    return function()
        if not Config.DefensiveDT then return end
        local now = os.clock()
        if (now - lastWarpTime) < 0.04 then return end
        lastWarpTime = now

        local char = LocalPlayer.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not root or not hum or hum.Health <= 0 then return end

        local dir = hum.MoveDirection
        if dir.Magnitude < 0.1 then
            if CurrentCamera then
                local look = CurrentCamera.CFrame.LookVector
                local flatLook = Vector3.new(look.X, 0, look.Z)
                dir = flatLook.Magnitude > 0.01 and flatLook.Unit or root.CFrame.LookVector
            else
                dir = root.CFrame.LookVector
            end
        end

        local dist = Config.DefensiveDistance or 4
        warpRayParams.FilterDescendantsInstances = {char, CurrentCamera}

        local rayHit = S.Workspace:Raycast(root.Position, dir * (dist + 0.5), warpRayParams)
        local finalDist = dist
        if rayHit then
            finalDist = math.max(0, (rayHit.Position - root.Position).Magnitude - 1.2)
        end

        if finalDist > 0.15 then
            root.CFrame = root.CFrame + (dir * finalDist)
            root.AssemblyLinearVelocity = dir * (finalDist * 12)
        end
    end
end)()

local function setElementVisible(elem, visible)
    if not elem then return end
    pcall(function()
        if typeof(elem.SetVisible) == "function" then
            elem:SetVisible(visible)
            return
        end
        local list = {elem.Instance, elem.Holder, elem.Frame, elem.Object, elem.Root, elem.Container, elem.Gui, elem}
        for _, c in ipairs(list) do
            if typeof(c) == "Instance" and c:IsA("GuiObject") then
                c.Visible = visible
                return
            end
        end
    end)
end

local function syncToggleVisual(toggleObj, state)
    if not toggleObj then return end
    pcall(function()
        if typeof(toggleObj.Set) == "function" then
            toggleObj:Set(state, true)
        elseif typeof(toggleObj.SetValue) == "function" then
            toggleObj:SetValue(state)
        end
    end)
end

local function updateWeaponChamsVisibility()
    local isHl = (Config.VMChamsWeaponMaterial == "Highlight")
    setElementVisible(UI.wepHlFillTransSlider, isHl)
    setElementVisible(UI.wepHlOutlineTransSlider, isHl)
end

local function updateArmChamsVisibility()
    local isHl = (Config.VMChamsArmsMaterial == "Highlight")
    setElementVisible(UI.armHlFillTransSlider, isHl)
    setElementVisible(UI.armHlOutlineTransSlider, isHl)
end

local function updateSelfChamsVisibility()
    local isHl = (Config.SelfChamsMaterial == "Highlight")
    setElementVisible(UI.selfHlFillTransSlider, isHl)
    setElementVisible(UI.selfHlOutlineTransSlider, isHl)
end

local function setCrouchSlideState(state)
    local now = os.clock()
    if (now - State.LastCrouchToggleTime) < 0.08 then return end
    State.LastCrouchToggleTime = now

    State.IsCrouchSlideToggled = state
    Config.CrouchSlideToggle = state
    if not IsMobile then
        pcall(function()
            S.VirtualInputManager:SendKeyEvent(state, Enum.KeyCode.C, false, game)
        end)
    end
    if UI.crouchSlideToggleUI then
        UI.crouchSlideToggleUI:Set(state, true)
    end
    if MobileButtons.Sync then
        MobileButtons.Sync("Crouch", state)
    end
end

local function isHysteriaDefensiveActive()
    if not Config.HysteriaDefensive then return false end
    if Config.HysteriaDefensiveOnlyJump then
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum then return false end
        local st = hum:GetState()
        return (st == Enum.HumanoidStateType.Freefall or st == Enum.HumanoidStateType.Jumping)
    end
    return true
end

local function getPitchTarget()
    if isHysteriaDefensiveActive() then
        return AA.CurrentDefensivePitch
    end
    if not Config.AntiAimEnabled then return nil end
    local mode = string.lower(tostring(Config.Pitch or "none"))
    if mode == "down" then
        return -0.436332
    elseif mode == "up" then
        return 0.436332
    elseif mode == "random" then
        return AA.CurrentRandomPitch
    end
    return nil
end

local function getPitchCFrame()
    if isHysteriaDefensiveActive() then
        return AA.CurrentDefensiveCFrame
    end
    if not Config.AntiAimEnabled then return nil end
    local mode = string.lower(tostring(Config.Pitch or "none"))
    if mode == "down" then
        return AA.DownCameraCFrame
    elseif mode == "up" then
        return AA.UpCameraCFrame
    elseif mode == "random" then
        return AA.CurrentRandomCFrame
    end
    return nil
end

local function extractDropdownString(v)
    if typeof(v) == "string" then return v end
    if typeof(v) == "table" then
        if typeof(v.Value) == "string" then return v.Value end
        if typeof(v.CurrentOption) == "string" then return v.CurrentOption end
        if typeof(v.Selected) == "string" then return v.Selected end
        if typeof(v[1]) == "string" then return v[1] end
        for _, item in pairs(v) do
            if typeof(item) == "string" then return item end
        end
    end
    return nil
end

local function extractMultiDropdown(v, fallback)
    if typeof(v) == "table" then
        local res = {}
        local isDict = false
        for k, val in pairs(v) do
            if typeof(k) == "string" and typeof(val) == "boolean" then
                isDict = true
                if val then table.insert(res, k) end
            end
        end
        if isDict then return res end
        for _, val in ipairs(v) do
            if typeof(val) == "string" then table.insert(res, val) end
        end
        return res
    elseif typeof(v) == "string" then
        return { v }
    end
    return fallback
end

local updateAllVMChams, updateSelfChams
;(function()
    local SavedPBR                = setmetatable({}, {__mode = "k"})
    local SavedMeshPartTex        = setmetatable({}, {__mode = "k"})
    local SavedSpecialMesh        = setmetatable({}, {__mode = "k"})
    local SavedPartProps          = setmetatable({}, {__mode = "k"})
    local SavedDecals             = setmetatable({}, {__mode = "k"})
    local SavedShirts             = setmetatable({}, {__mode = "k"})
    local SavedPants              = setmetatable({}, {__mode = "k"})
    local SavedGraphic            = setmetatable({}, {__mode = "k"})
    local SavedBodyColors         = setmetatable({}, {__mode = "k"})

    local EXACT_ARM_NAMES = {
        ["leftarm"] = true, ["left arm"] = true, ["rightarm"] = true, ["right arm"] = true,
        ["lefthand"] = true, ["left hand"] = true, ["righthand"] = true, ["right hand"] = true,
        ["leftupperarm"] = true, ["leftlowerarm"] = true, ["rightupperarm"] = true, ["rightlowerarm"] = true,
        ["sleevel"] = true, ["sleever"] = true,
    }

    local function isArmPart(part)
        if not part:IsA("BasePart") then return false end
        local cleanName = part.Name:lower():gsub("_", ""):gsub("%s+", "")
        return EXACT_ARM_NAMES[cleanName] == true
    end

    local function getMaterialEnum(matName)
        local s = tostring(matName or ""):lower()
        if s:find("forcefield") then return Enum.Material.ForceField end
        if s:find("neon") then return Enum.Material.Neon end
        if s:find("glass") then return Enum.Material.Glass end
        if s:find("plastic") then return Enum.Material.SmoothPlastic end
        return Enum.Material.SmoothPlastic
    end

    local function isValidVisualPart(part)
        if not part:IsA("BasePart") then return false end
        local name = part.Name:lower()
        if name == "humanoidrootpart" or name == "rootpart" or name == "root" then return false end
        if not SavedPartProps[part] and part.Transparency >= 0.95 then return false end
        return true
    end

    local function applyChamsToPart(part, isArm)
        if not isValidVisualPart(part) then return end

        if not SavedPartProps[part] then
            SavedPartProps[part] = {
                Material     = part.Material,
                Color        = part.Color,
                Transparency = part.Transparency,
                Reflectance  = part.Reflectance,
            }
        end

        local enabled, color, matName, trans, hlFill, hlOutline, hlFillTrans, hlOutlineTrans
        if isArm then
            enabled        = Config.VMChamsArmsEnabled
            color          = Config.VMChamsArmsColor
            matName        = Config.VMChamsArmsMaterial
            trans          = Config.VMChamsArmsTrans
            hlFill         = Config.VMChamsArmsHighlightFill
            hlOutline      = Config.VMChamsArmsHighlightOutline
            hlFillTrans    = Config.VMChamsArmsFillTrans
            hlOutlineTrans = Config.VMChamsArmsOutlineTrans
        else
            enabled        = Config.VMChamsWeaponEnabled
            color          = Config.VMChamsWeaponColor
            matName        = Config.VMChamsWeaponMaterial
            trans          = Config.VMChamsWeaponTrans
            hlFill         = Config.VMChamsWeaponHighlightFill
            hlOutline      = Config.VMChamsWeaponHighlightOutline
            hlFillTrans    = Config.VMChamsWeaponFillTrans
            hlOutlineTrans = Config.VMChamsWeaponOutlineTrans
        end

        local isHighlight = (matName == "Highlight")
        local matEnum = isHighlight and Enum.Material.SmoothPlastic or getMaterialEnum(matName)

        local sa = part:FindFirstChildOfClass("SurfaceAppearance") or SavedPBR[part]
        if sa then
            if not SavedPBR[part] then SavedPBR[part] = sa end
            pcall(function()
                if enabled then
                    if sa.Parent == part then sa.Parent = nil end
                else
                    if sa.Parent == nil then sa.Parent = part end
                end
            end)
        end

        if part:IsA("MeshPart") then
            pcall(function()
                if SavedMeshPartTex[part] == nil then SavedMeshPartTex[part] = part.TextureID end
                if enabled then
                    if part.TextureID ~= "" then part.TextureID = "" end
                else
                    if SavedMeshPartTex[part] and part.TextureID ~= SavedMeshPartTex[part] then
                        part.TextureID = SavedMeshPartTex[part]
                    end
                end
            end)
        end

        local sm = part:FindFirstChildOfClass("SpecialMesh")
        if sm then
            pcall(function()
                if not SavedSpecialMesh[sm] then
                    SavedSpecialMesh[sm] = { TextureId = sm.TextureId, VertexColor = sm.VertexColor }
                end
                if enabled then
                    if sm.TextureId ~= "" then sm.TextureId = "" end
                    sm.VertexColor = Vector3.new(1, 1, 1)
                else
                    local origSM = SavedSpecialMesh[sm]
                    if origSM then
                        if sm.TextureId ~= origSM.TextureId then sm.TextureId = origSM.TextureId end
                        sm.VertexColor = origSM.VertexColor
                    end
                end
            end)
        end

        for _, d in ipairs(part:GetDescendants()) do
            if d:IsA("Decal") or d:IsA("Texture") then
                if SavedDecals[d] == nil then SavedDecals[d] = d.Transparency end
                if enabled then
                    if d.Transparency ~= 1 then d.Transparency = 1 end
                else
                    local origD = SavedDecals[d] or 0
                    if d.Transparency ~= origD then d.Transparency = origD end
                end
            end
        end

        local effTP = isThirdPersonEffective()

        pcall(function()
            if not effTP and part.LocalTransparencyModifier ~= 0 then
                part.LocalTransparencyModifier = 0
            end

            if enabled then
                if part.Material ~= matEnum then part.Material = matEnum end
                if part.Color ~= color then part.Color = color end
                if math.abs(part.Transparency - trans) > 0.001 then part.Transparency = trans end
            else
                local orig = SavedPartProps[part]
                if orig then
                    if part.Material ~= orig.Material then part.Material = orig.Material end
                    if part.Color ~= orig.Color then part.Color = orig.Color end
                    if math.abs(part.Transparency - orig.Transparency) > 0.001 then part.Transparency = orig.Transparency end
                end
            end

            if Config.GlossyWorldEnabled then
                local targetRefl = math.clamp((Config.GlossyIntensity or 60) / 100 * 0.65, 0.1, 0.75)
                if math.abs(part.Reflectance - targetRefl) > 0.01 then
                    part.Reflectance = targetRefl
                end
            elseif SavedPartProps[part] and SavedPartProps[part].Reflectance ~= nil then
                if math.abs(part.Reflectance - SavedPartProps[part].Reflectance) > 0.01 then
                    part.Reflectance = SavedPartProps[part].Reflectance
                end
            end
        end)

        local hl = part:FindFirstChild("EssncePartHighlight")
        if enabled and isHighlight and not effTP then
            if not hl then
                hl = Instance.new("Highlight")
                hl.Name = "EssncePartHighlight"
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Parent = part
            end
            if hl.FillColor ~= hlFill then hl.FillColor = hlFill end
            if math.abs(hl.FillTransparency - hlFillTrans) > 0.001 then hl.FillTransparency = hlFillTrans end
            if hl.OutlineColor ~= hlOutline then hl.OutlineColor = hlOutline end
            if math.abs(hl.OutlineTransparency - hlOutlineTrans) > 0.001 then hl.OutlineTransparency = hlOutlineTrans end
            if not hl.Enabled then hl.Enabled = true end
        else
            if hl then hl:Destroy() end
        end
    end

    local function applyVMChamsToModel(model)
        if not model or not model.Parent then return end

        -- этот вьюмодел заменён своим (Model Changer): чамсы идут на свои детали, игровой прячем
        if State.CustomVMModel == model then
            for _, desc in ipairs(model:GetDescendants()) do
                if desc:IsA("Highlight") and desc.Name == "EssncePartHighlight" then desc:Destroy() end
            end
            return
        end

        if isThirdPersonEffective() then
            for _, desc in ipairs(model:GetDescendants()) do
                if desc:IsA("BasePart") then
                    desc.LocalTransparencyModifier = 1
                    local hl = desc:FindFirstChild("EssncePartHighlight")
                    if hl then hl:Destroy() end
                end
            end
            return
        end

        local shirt = model:FindFirstChildOfClass("Shirt") or SavedShirts[model]
        if shirt then
            if not SavedShirts[model] then SavedShirts[model] = shirt end
            if Config.VMChamsArmsEnabled then
                if shirt.Parent == model then shirt.Parent = nil end
            else
                if shirt.Parent == nil then shirt.Parent = model end
            end
        end

        for _, desc in ipairs(model:GetDescendants()) do
            if desc:IsA("BasePart") and isValidVisualPart(desc) then
                applyChamsToPart(desc, isArmPart(desc))
            end
        end
    end

    updateAllVMChams = function()
        for model in pairs(State.ActiveVMModels) do
            if model and model.Parent then
                applyVMChamsToModel(model)
            end
        end
    end

    -- API для Model Changer: те же чамсы (материал/цвет/прозрачность/хайлайт) и глянец на своих деталях
    State.ChamsAPI = {
        applyPart = applyChamsToPart,
        forget = function(part)
            SavedPartProps[part] = nil
            SavedPBR[part] = nil
            SavedMeshPartTex[part] = nil
        end,
    }

    updateSelfChams = function()
        local char = LocalPlayer.Character
        if not char or not char.Parent then return end

        local enabled = Config.SelfChamsEnabled and isThirdPersonEffective()
        local color = Config.SelfChamsColor
        local matName = Config.SelfChamsMaterial
        local trans = Config.SelfChamsTrans
        local isHighlight = (matName == "Highlight")
        local matEnum = isHighlight and Enum.Material.SmoothPlastic or getMaterialEnum(matName)

        local bodyColors = char:FindFirstChildOfClass("BodyColors") or SavedBodyColors[char]
        if bodyColors then
            if not SavedBodyColors[char] then SavedBodyColors[char] = bodyColors end
            if enabled then
                if bodyColors.Parent == char then bodyColors.Parent = nil end
            else
                if bodyColors.Parent == nil then bodyColors.Parent = char end
            end
        end

        local shirt = char:FindFirstChildOfClass("Shirt") or SavedShirts[char]
        if shirt then
            if not SavedShirts[char] then SavedShirts[char] = shirt end
            if enabled then
                if shirt.Parent == char then shirt.Parent = nil end
            else
                if shirt.Parent == nil then shirt.Parent = char end
            end
        end

        local pants = char:FindFirstChildOfClass("Pants") or SavedPants[char]
        if pants then
            if not SavedPants[char] then SavedPants[char] = pants end
            if enabled then
                if pants.Parent == char then pants.Parent = nil end
            else
                if pants.Parent == nil then pants.Parent = char end
            end
        end

        local graphic = char:FindFirstChildOfClass("ShirtGraphic") or SavedGraphic[char]
        if graphic then
            if not SavedGraphic[char] then SavedGraphic[char] = graphic end
            if enabled then
                if graphic.Parent == char then graphic.Parent = nil end
            else
                if graphic.Parent == nil then graphic.Parent = char end
            end
        end

        for _, desc in ipairs(char:GetDescendants()) do
            if desc:IsA("BasePart") and not desc:FindFirstAncestorOfClass("Tool") and isValidVisualPart(desc) then
                if not SavedPartProps[desc] then
                    SavedPartProps[desc] = {
                        Material     = desc.Material,
                        Color        = desc.Color,
                        Transparency = desc.Transparency,
                        Reflectance  = desc.Reflectance,
                    }
                end

                local sa = desc:FindFirstChildOfClass("SurfaceAppearance") or SavedPBR[desc]
                if sa then
                    if not SavedPBR[desc] then SavedPBR[desc] = sa end
                    pcall(function()
                        if enabled then
                            if sa.Parent == desc then sa.Parent = nil end
                        else
                            if sa.Parent == nil then sa.Parent = desc end
                        end
                    end)
                end

                if desc:IsA("MeshPart") then
                    pcall(function()
                        if SavedMeshPartTex[desc] == nil then SavedMeshPartTex[desc] = desc.TextureID end
                        if enabled then
                            if desc.TextureID ~= "" then desc.TextureID = "" end
                        else
                            if SavedMeshPartTex[desc] and desc.TextureID ~= SavedMeshPartTex[desc] then
                                desc.TextureID = SavedMeshPartTex[desc]
                            end
                        end
                    end)
                end

                local sm = desc:FindFirstChildOfClass("SpecialMesh")
                if sm then
                    pcall(function()
                        if not SavedSpecialMesh[sm] then
                            SavedSpecialMesh[sm] = { TextureId = sm.TextureId, VertexColor = sm.VertexColor }
                        end
                        if enabled then
                            if sm.TextureId ~= "" then sm.TextureId = "" end
                            sm.VertexColor = Vector3.new(1, 1, 1)
                        else
                            local origSM = SavedSpecialMesh[sm]
                            if origSM then
                                if sm.TextureId ~= origSM.TextureId then sm.TextureId = origSM.TextureId end
                                sm.VertexColor = origSM.VertexColor
                            end
                        end
                    end)
                end

                for _, d in ipairs(desc:GetChildren()) do
                    if d:IsA("Decal") or d:IsA("Texture") then
                        if SavedDecals[d] == nil then SavedDecals[d] = d.Transparency end
                        if enabled then
                            if d.Transparency ~= 1 then d.Transparency = 1 end
                        else
                            local origD = SavedDecals[d] or 0
                            if d.Transparency ~= origD then d.Transparency = origD end
                        end
                    end
                end

                pcall(function()
                    if enabled then
                        if desc.Material ~= matEnum then desc.Material = matEnum end
                        if desc.Color ~= color then desc.Color = color end
                        if math.abs(desc.Transparency - trans) > 0.001 then desc.Transparency = trans end
                    else
                        local orig = SavedPartProps[desc]
                        if orig then
                            if desc.Material ~= orig.Material then desc.Material = orig.Material end
                            if desc.Color ~= orig.Color then desc.Color = orig.Color end
                            if math.abs(desc.Transparency - orig.Transparency) > 0.001 then desc.Transparency = orig.Transparency end
                        end
                    end
                end)
            end
        end

        local hl = char:FindFirstChild("EssnceSelfHighlight")
        if enabled and isHighlight then
            if not hl then
                hl = Instance.new("Highlight")
                hl.Name = "EssnceSelfHighlight"
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Parent = char
            end
            if hl.FillColor ~= Config.SelfChamsHighlightFill then hl.FillColor = Config.SelfChamsHighlightFill end
            if math.abs(hl.FillTransparency - Config.SelfChamsFillTrans) > 0.001 then hl.FillTransparency = Config.SelfChamsFillTrans end
            if hl.OutlineColor ~= Config.SelfChamsHighlightOutline then hl.OutlineColor = Config.SelfChamsHighlightOutline end
            if math.abs(hl.OutlineTransparency - Config.SelfChamsOutlineTrans) > 0.001 then hl.OutlineTransparency = Config.SelfChamsOutlineTrans end
            if not hl.Enabled then hl.Enabled = true end
        else
            if hl then hl:Destroy() end
        end
    end

    local VMC = GameRefs.VMController
    if VMC and not _G._EssnceVMCHooked_Test then
        _G._EssnceVMCHooked_Test = true
        local origVMNew = VMC.new
        VMC.new = function(...)
            local vmObj = origVMNew(...)
            if vmObj and vmObj.model then
                State.ActiveVMModels[vmObj.model] = true
                task.defer(function()
                    if vmObj.model then
                        applyVMChamsToModel(vmObj.model)
                    end
                end)
            end
            return vmObj
        end

        local origVMUpdate = VMC.update
        VMC.update = function(self, dt)
            if isThirdPersonEffective() then
                if self.model and self.model.Parent then
                    self.model:PivotTo(CFrame.new(0, -10000, 0))
                    for _, desc in ipairs(self.model:GetDescendants()) do
                        if desc:IsA("BasePart") then
                            desc.LocalTransparencyModifier = 1
                        end
                    end
                end
                return
            end

            origVMUpdate(self, dt)

            if not self.destroyed and self.enabled and self.model and self.model.Parent and CurrentCamera then
                if not self.spectatorMode then
                    for _, desc in ipairs(self.model:GetDescendants()) do
                        if desc:IsA("BasePart") and desc.LocalTransparencyModifier ~= 0 then
                            desc.LocalTransparencyModifier = 0
                        end
                    end

                    if Config.VMOffsetEnabled then
                        local offX = (Config.VMOffsetX or 0) / 10
                        local offY = (Config.VMOffsetY or 0) / 10
                        local offZ = (Config.VMOffsetZ or 0) / 10
                        local offRoll = math.rad(Config.VMOffsetRoll or 0)

                        local offsetCF = CFrame.new(offX, offY, offZ) * CFrame.Angles(0, 0, offRoll)
                        local camCF = CurrentCamera.CFrame
                        local currentPivot = self.model:GetPivot()
                        local localCF = camCF:ToObjectSpace(currentPivot)

                        self.model:PivotTo(camCF * offsetCF * localCF)
                    end

                    applyVMChamsToModel(self.model)
                end
            end
        end
    end
end)()

if not _G._EssnceVMShootAnimHooked then
    _G._EssnceVMShootAnimHooked = true
    local oldPlayShootAnimation = GameRefs.VMController.playShootAnimation

    GameRefs.VMController.playShootAnimation = function(self, a2, a3)
        if Config.NoShootAnim then
            self.lastShootTime = os.clock()
            if a2 then task.spawn(a2) end
            self:publishSpectateAction("Shoot", nil, nil, a3)
            return
        end
        return oldPlayShootAnimation(self, a2, a3)
    end
end

if GameRefs.CameraRecoiler and typeof(GameRefs.CameraRecoiler) == "table" and not _G._EssnceCameraRecoilerHooked then
    _G._EssnceCameraRecoilerHooked = true
    for k, fn in pairs(GameRefs.CameraRecoiler) do
        if typeof(fn) == "function" then
            local oldFn = fn
            GameRefs.CameraRecoiler[k] = function(...)
                if Config.NoCameraShake or Config.NoRecoil then
                    return
                end
                return oldFn(...)
            end
        end
    end
end

local NativeNPCCache = nil
if typeof(debug) == "table" and typeof(debug.getupvalues) == "function" then
    pcall(function()
        for _, val in pairs(debug.getupvalues(GameRefs.BlasterController.getBestAimAssistTarget)) do
            if typeof(val) == "table" and rawget(val, "Enabled") == nil and val ~= S.Players then
                NativeNPCCache = val
                break
            end
        end
    end)
end

local FallbackNPCCache = {}
if not NativeNPCCache then
    local function checkInst(inst)
        if inst:IsA("Humanoid") and inst.Parent and inst.Parent:IsA("Model") then
            local m = inst.Parent
            if m ~= LocalPlayer.Character and not S.Players:GetPlayerFromCharacter(m) then
                FallbackNPCCache[m] = true
            end
        end
    end
    for _, v in ipairs(S.Workspace:GetDescendants()) do checkInst(v) end
    S.Workspace.DescendantAdded:Connect(checkInst)
    S.Workspace.DescendantRemoving:Connect(function(inst)
        if FallbackNPCCache[inst] then FallbackNPCCache[inst] = nil end
    end)
end

local function applyWeaponMods(ctrl)
    if not ctrl or not ctrl.blaster then return end
    local blaster = ctrl.blaster
    local C = GameRefs.Constants
    if not State.OriginalWeaponStats[blaster] then
        State.OriginalWeaponStats[blaster] = {
            ROF        = blaster:GetAttribute(C.RATE_OF_FIRE_ATTRIBUTE)  or 600,
            FireMode   = blaster:GetAttribute(C.FIRE_MODE_ATTRIBUTE)     or C.FIRE_MODE.SEMI,
            ReloadTime = blaster:GetAttribute(C.RELOAD_TIME_ATTRIBUTE)   or 1,
            MagSize    = blaster:GetAttribute(C.MAGAZINE_SIZE_ATTRIBUTE) or 12,
            Spread     = blaster:GetAttribute(C.SPREAD_ATTRIBUTE)        or 0,
            RecoilMin  = blaster:GetAttribute(C.RECOIL_MIN_ATTRIBUTE)   or 0,
            RecoilMax  = blaster:GetAttribute(C.RECOIL_MAX_ATTRIBUTE)   or 0,
        }
    end
    local orig = State.OriginalWeaponStats[blaster]
    if Config.RapidFire then
        blaster:SetAttribute(C.RATE_OF_FIRE_ATTRIBUTE, Config.RapidFireROF)
        blaster:SetAttribute(C.FIRE_MODE_ATTRIBUTE, C.FIRE_MODE.AUTO)
    else
        blaster:SetAttribute(C.RATE_OF_FIRE_ATTRIBUTE, orig.ROF)
        blaster:SetAttribute(C.FIRE_MODE_ATTRIBUTE, orig.FireMode)
    end
    if Config.InstantReload then
        blaster:SetAttribute(C.RELOAD_TIME_ATTRIBUTE, 0.001)
    else
        blaster:SetAttribute(C.RELOAD_TIME_ATTRIBUTE, orig.ReloadTime)
    end

    if Config.NoSpread then
        blaster:SetAttribute(C.SPREAD_ATTRIBUTE, 0)
    else
        blaster:SetAttribute(C.SPREAD_ATTRIBUTE, orig.Spread)
    end

    if Config.NoRecoil then
        blaster:SetAttribute(C.RECOIL_MIN_ATTRIBUTE, 0)
        blaster:SetAttribute(C.RECOIL_MAX_ATTRIBUTE, 0)
    else
        blaster:SetAttribute(C.RECOIL_MIN_ATTRIBUTE, orig.RecoilMin)
        blaster:SetAttribute(C.RECOIL_MAX_ATTRIBUTE, orig.RecoilMax)
    end
end

if typeof(getgc) == "function" then
    pcall(function()
        for _, v in ipairs(getgc(true)) do
            if typeof(v) == "table" then
                if rawget(v, "blaster") and rawget(v, "viewModelController") and rawget(v, "ammo") ~= nil then
                    State.ActiveController = v
                    applyWeaponMods(v)
                    if v.viewModelController and v.viewModelController.model then
                        State.ActiveVMModels[v.viewModelController.model] = true
                    end
                elseif rawget(v, "tool") and rawget(v, "viewModelController") and rawget(v, "attacking") ~= nil then
                    State.ActiveKnifeController = v
                    if v.viewModelController and v.viewModelController.model then
                        State.ActiveVMModels[v.viewModelController.model] = true
                    end
                end
            end
        end
    end)
end

local BC = GameRefs.BlasterController
if not _G._EssnceOrigBlasterMethods then
    _G._EssnceOrigBlasterMethods = {
        new      = BC.new,
        equip    = BC.equip,
        shoot    = BC.shoot,
        canShoot = BC.canShoot,
        reload   = BC.reload,
    }
end
local OrigMethods = _G._EssnceOrigBlasterMethods

BC.new = function(...)
    local ctrl = OrigMethods.new(...)
    State.ActiveController = ctrl
    applyWeaponMods(ctrl)
    return ctrl
end

BC.equip = function(self, ...)
    State.ActiveController = self
    applyWeaponMods(self)
    return OrigMethods.equip(self, ...)
end

BC.canShoot = function(self, ...)
    return OrigMethods.canShoot(self, ...)
end

BC.reload = function(self, ...)
    if Config.InstantReload then
        if not self.equipped then return end
        local blaster = self.blaster
        if not blaster then return end
        local mag = blaster:GetAttribute(GameRefs.Constants.MAGAZINE_SIZE_ATTRIBUTE)
                 or (State.OriginalWeaponStats[blaster] and State.OriginalWeaponStats[blaster].MagSize) or 30
        mag = mag > 0 and mag or 30
        if self.reloadTask then pcall(task.cancel, self.reloadTask); self.reloadTask = nil end
        self.ammo = mag
        self.reloading = false
        if self.guiController then
            pcall(function()
                self.guiController:setAmmo(mag)
                self.guiController:setReloading(false)
            end)
        end
        if GameRefs.ReloadRemote then GameRefs.ReloadRemote:FireServer(blaster) end
        return
    end
    return OrigMethods.reload(self, ...)
end

BC.shoot = function(self, ...)
    State.LastLocalShootTick = os.clock()
    State.ActiveController = self
    applyWeaponMods(self)
    if Config.DefensiveDT then
        task.defer(performDefensiveWarp)
    end
    local ret = OrigMethods.shoot(self, ...)
    if Config.RapidFire then self.shooting = false end
    return ret
end

local KC = GameRefs.KnifeController
if KC and not _G._EssnceOrigKnifeMethods then
    _G._EssnceOrigKnifeMethods = {
        new       = KC.new,
        equip     = KC.equip,
        canAttack = KC.canAttack,
        attack    = KC.attack,
    }
end

if KC and _G._EssnceOrigKnifeMethods then
    local OrigKnifeMethods = _G._EssnceOrigKnifeMethods

    KC.new = function(...)
        local ctrl = OrigKnifeMethods.new(...)
        State.ActiveKnifeController = ctrl
        return ctrl
    end

    KC.equip = function(self, ...)
        State.ActiveKnifeController = self
        return OrigKnifeMethods.equip(self, ...)
    end

    KC.canAttack = function(self, ...)
        if Config.FastKnife then
            if self.destroyed
                or not self.equipped
                or self:isWeaponInputBlocked()
                or self:isRoundCountdownActive()
                or not self:isHumanoidAlive() then
                return false
            end
            return true
        end
        return OrigKnifeMethods.canAttack(self, ...)
    end

    KC.attack = function(self, ...)
        if Config.FastKnife then
            self.attacking = false
            self.lastAttackTime = 0
        end
        local ok, err = pcall(OrigKnifeMethods.attack, self, ...)
        if not ok then
            -- ошибка внутри игрового attack() после attacking = true: освобождаем нож, иначе он залипает
            task.delay(0.55, function() if not self.destroyed then self.attacking = false end end)
            warn("[Essnce] KnifeController.attack: " .. tostring(err))
        end
    end
end

local updateFovVisuals = (function()
    local fovGui = Instance.new("ScreenGui")
    fovGui.Name = "EssnceFovGui"
    fovGui.ResetOnSpawn = false
    fovGui.IgnoreGuiInset = true
    fovGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    fovGui.Parent = getGuiParent()

    local fovCircle = Drawing.new("Circle")
    fovCircle.Thickness = 1.5
    fovCircle.NumSides = 64
    fovCircle.ZIndex = 3
    fovCircle.Filled = false
    fovCircle.Visible = false

    local glowRings = 10
    local fovGlow = {}
    local fovGlowAlpha = {}
    for i = 1, glowRings do
        local ring = Drawing.new("Circle")
        ring.Thickness = 1
        ring.NumSides = 64
        ring.ZIndex = 2
        ring.Filled = false
        ring.Visible = false
        fovGlow[i] = ring
        fovGlowAlpha[i] = (1 - (i / (glowRings + 1))) ^ 2
    end

    return function()
        if CurrentCamera then
            local centerPos = Vector2.new(math.floor(CurrentCamera.ViewportSize.X / 2), math.floor(CurrentCamera.ViewportSize.Y / 2))
            local active = Config.ShowFOV and Config.FOVEnabled
            local r = Config.FOVRadius

            fovCircle.Position = centerPos
            fovCircle.Radius = r
            fovCircle.Color = Config.FOVColor
            fovCircle.Transparency = 1
            fovCircle.Visible = active

            if active and Config.FOVGlow then
                for i = 1, glowRings do
                    local ring = fovGlow[i]
                    ring.Position = centerPos
                    ring.Radius = r + i * 1.5
                    ring.Color = Config.FOVColor
                    ring.Transparency = fovGlowAlpha[i]
                    ring.Thickness = 1.2
                    ring.Visible = true
                end
            else
                for i = 1, glowRings do
                    if fovGlow[i].Visible then
                        fovGlow[i].Visible = false
                    end
                end
            end
        end
    end
end)()

local function isEnemyCharacter(char, player)
    if not Config.TeamCheck then return true end
    local myTeam = LocalPlayer:GetAttribute("CurrentTeam")
    if player then
        if LocalPlayer.Team and player.Team and LocalPlayer.Team == player.Team then return false end
        local pTeam = player:GetAttribute("CurrentTeam")
        if myTeam ~= nil and pTeam ~= nil and myTeam == pTeam then return false end
    else
        local npcTeam = char:GetAttribute("CurrentTeam") or char:GetAttribute("Team")
        if myTeam ~= nil and npcTeam ~= nil and myTeam == npcTeam then return false end
    end
    return true
end

;(function()
    local CHAMS_MATERIAL = Enum.Material.ForceField
    local originalPartState = setmetatable({}, {__mode = "k"})

    if _G.__ChamsConnections then
        for _, conn in ipairs(_G.__ChamsConnections) do
            pcall(function()
                conn:Disconnect()
            end)
        end
    end
    _G.__ChamsConnections = {}

    local function track(connection)
        table.insert(_G.__ChamsConnections, connection)
        return connection
    end

    for _, plr in ipairs(S.Players:GetPlayers()) do
        local char = plr.Character
        local oldHeadClone = char and char:FindFirstChild("__ChamsHead")
        if oldHeadClone then
            oldHeadClone:Destroy()
        end
        local oldHighlight = char and char:FindFirstChild("__WallVisibility")
        if oldHighlight then
            oldHighlight:Destroy()
        end
    end

    local function isChamsTarget(character, player)
        if not Config.ESPGlowChamsEnabled then return false end
        if not character or not character.Parent then return false end
        local plr = player or S.Players:GetPlayerFromCharacter(character)
        if not plr or plr == LocalPlayer then return false end
        if Config.ESPTeamCheck and not isEnemyCharacter(character, plr) then return false end
        return true
    end

    local function ApplyFlatChamsToObject(obj, color)
        if obj:IsA("BasePart") then
            if obj.Name == "Head" then
                if not originalPartState[obj] then
                    originalPartState[obj] = {
                        Color = obj.Color,
                        Material = obj.Material,
                        Transparency = obj.Transparency,
                        Reflectance = obj.Reflectance,
                        CastShadow = obj.CastShadow,
                        TextureID = obj:IsA("MeshPart") and obj.TextureID or nil,
                    }
                end
                obj.Transparency = 1
                obj.LocalTransparencyModifier = 0
                return
            end

            if obj.Name == "HumanoidRootPart" or obj.Transparency >= 1 then
                obj.Transparency = 1
                obj.LocalTransparencyModifier = 0
                return
            end

            if not originalPartState[obj] then
                originalPartState[obj] = {
                    Color = obj.Color,
                    Material = obj.Material,
                    Transparency = obj.Transparency,
                    Reflectance = obj.Reflectance,
                    CastShadow = obj.CastShadow,
                    TextureID = obj:IsA("MeshPart") and obj.TextureID or nil,
                }
            end

            obj.Color = color
            obj.Material = Enum.Material.Neon
            obj.Transparency = 0
            obj.Reflectance = 0
            obj.CastShadow = false
            obj.LocalTransparencyModifier = 0

            if obj:IsA("MeshPart") then
                pcall(function()
                    obj.TextureID = ""
                end)
            end

        elseif obj:IsA("Decal") or obj:IsA("Texture") then
            if not originalPartState[obj] then
                originalPartState[obj] = {Transparency = obj.Transparency}
            end
            obj.Transparency = 1

        elseif obj:IsA("SpecialMesh") then
            if not originalPartState[obj] then
                originalPartState[obj] = {TextureId = obj.TextureId}
            end
            pcall(function()
                obj.TextureId = ""
            end)

        elseif obj:IsA("SurfaceAppearance") then
            if not originalPartState[obj] then
                originalPartState[obj] = {Parent = obj.Parent}
            end
            if obj.Parent then
                obj.Parent = nil
            end

        elseif obj:IsA("Shirt") then
            if not originalPartState[obj] then
                originalPartState[obj] = {Template = obj.ShirtTemplate}
            end
            obj.ShirtTemplate = ""

        elseif obj:IsA("Pants") then
            if not originalPartState[obj] then
                originalPartState[obj] = {Template = obj.PantsTemplate}
            end
            obj.PantsTemplate = ""

        elseif obj:IsA("ShirtGraphic") then
            if not originalPartState[obj] then
                originalPartState[obj] = {Graphic = obj.Graphic}
            end
            obj.Graphic = ""
        end
    end

    local function ApplyFlatChams(character)
        local color = Config.ESPGlowChamsColor
        for _, obj in ipairs(character:GetDescendants()) do
            ApplyFlatChamsToObject(obj, color)
        end
    end

    S.RunService:UnbindFromRenderStep("__ChamsViewportSync")
    local playerGui = LocalPlayer:WaitForChild("PlayerGui")
    local oldViewportGui = playerGui:FindFirstChild("__ChamsViewport")
    if oldViewportGui then oldViewportGui:Destroy() end

    local ViewportGui = Instance.new("ScreenGui")
    ViewportGui.Name = "__ChamsViewport"
    ViewportGui.IgnoreGuiInset = true
    ViewportGui.ResetOnSpawn = false
    ViewportGui.DisplayOrder = 999997
    ViewportGui.Parent = playerGui

    local Viewport = Instance.new("ViewportFrame")
    Viewport.Name = "__ChamsViewportFrame"
    Viewport.BackgroundTransparency = 1
    Viewport.BorderSizePixel = 0
    Viewport.Ambient = Color3.new(1, 1, 1)
    Viewport.LightColor = Color3.new(1, 1, 1)
    Viewport.LightDirection = Vector3.new(-1, -1, -1)
    Viewport.Visible = false
    Viewport.Size = UDim2.fromScale(1, 1)
    Viewport.Position = UDim2.fromScale(0, 0)
    Viewport.CurrentCamera = nil
    Viewport.Parent = ViewportGui

    local World = Instance.new("WorldModel")
    World.Name = "__ChamsWorld"
    World.Parent = Viewport

    local ViewCamera = Instance.new("Camera")
    ViewCamera.Name = "__ChamsCamera"
    ViewCamera.Parent = Viewport
    Viewport.CurrentCamera = ViewCamera

    local viewportEntries = {}
    local RemoveViewportClone
    local IsPetModel

    local function IsLiveTrackedOtherCharacter(character)
        for _, plr in ipairs(S.Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character == character and isChamsTarget(character, plr) then
                return true
            end
        end
        return false
    end

    local function JanitorSweep()
        for _, obj in ipairs(S.Workspace:GetDescendants()) do
            if obj:IsA("Highlight") and obj.Name == "__WallVisibility" then
                local character = obj.Parent
                if not character or not IsLiveTrackedOtherCharacter(character) then
                    obj:Destroy()
                end
            elseif obj:IsA("Model") and obj.Name:sub(1, 8) == "__Chams_" and not obj:IsDescendantOf(World) then
                obj:Destroy()
            end
        end
    end

    JanitorSweep()

    _G.__ChamsJanitorGen = (_G.__ChamsJanitorGen or 0) + 1
    local myJanitorGen = _G.__ChamsJanitorGen
    task.spawn(function()
        while _G.__ChamsJanitorGen == myJanitorGen do
            task.wait(3)
            pcall(JanitorSweep)
        end
    end)

    local headClones = setmetatable({}, {__mode = "k"})

    local function RemoveHeadClone(character)
        local clone = headClones[character]
        if clone then
            pcall(function() clone:Destroy() end)
        end
        headClones[character] = nil

        if character and character.Parent then
            local stale = character:FindFirstChild("__ChamsHead")
            if stale then
                stale:Destroy()
            end
        end
    end

    local function CreateHeadClone(character)
        if not isChamsTarget(character) then
            return nil
        end

        local head = character:FindFirstChild("Head")
        if not head or not head:IsA("BasePart") then
            return nil
        end

        local color = Config.ESPGlowChamsColor
        local existing = headClones[character]
        if existing and existing.Parent then
            local weld = existing:FindFirstChild("__ChamsHeadWeld")
            if weld and weld:IsA("WeldConstraint") and weld.Part0 == head then
                existing.Size = head.Size
                existing.Color = color
                existing.Material = Enum.Material.Neon
                existing.Transparency = 0
                existing.LocalTransparencyModifier = 0
                return existing
            end
            pcall(function() existing:Destroy() end)
            headClones[character] = nil
        end

        local old = character:FindFirstChild("__ChamsHead")
        if old then
            old:Destroy()
        end

        local oldArchivable = head.Archivable
        head.Archivable = true
        local clone = head:Clone()
        head.Archivable = oldArchivable
        if not clone then
            return nil
        end
        clone.Name = "__ChamsHead"
        clone.Size = head.Size
        clone.CFrame = head.CFrame
        clone.Anchored = false
        clone.Massless = true
        clone.CanCollide = false
        clone.CanTouch = false
        clone.CanQuery = false
        clone.CastShadow = false
        clone.Color = color
        clone.Material = Enum.Material.Neon
        clone.Transparency = 0
        clone.LocalTransparencyModifier = 0
        clone.Reflectance = 0

        if clone:IsA("MeshPart") then
            pcall(function()
                clone.TextureID = ""
            end)
        end

        for _, child in ipairs(clone:GetDescendants()) do
            if child:IsA("SurfaceAppearance") then
                child:Destroy()
            elseif child:IsA("Decal") or child:IsA("Texture") then
                child:Destroy()
            elseif child:IsA("SpecialMesh") then
                pcall(function()
                    child.TextureId = ""
                end)
            end
        end

        clone.Parent = character

        local weld = Instance.new("WeldConstraint")
        weld.Name = "__ChamsHeadWeld"
        weld.Part0 = head
        weld.Part1 = clone
        weld.Parent = clone

        headClones[character] = clone

        head.Transparency = 1
        head.LocalTransparencyModifier = 1

        return clone
    end

    local function SyncCloneAnimations(entry)
        if not entry.SourceHumanoid or not entry.CloneAnimator then
            return
        end

        local active = {}
        for _, sourceTrack in ipairs(entry.SourceHumanoid:GetPlayingAnimationTracks()) do
            local animation = sourceTrack.Animation
            local animationId = animation and animation.AnimationId
            if animationId and animationId ~= "" then
                active[animationId] = sourceTrack
                local cloneTrack = entry.AnimationTracks[animationId]

                if not cloneTrack then
                    local animationClone = Instance.new("Animation")
                    animationClone.AnimationId = animationId
                    cloneTrack = entry.CloneAnimator:LoadAnimation(animationClone)
                    animationClone:Destroy()
                    entry.AnimationTracks[animationId] = cloneTrack
                end

                if not cloneTrack.IsPlaying then
                    cloneTrack:Play(0, sourceTrack.WeightCurrent, sourceTrack.Speed)
                end

                cloneTrack:AdjustSpeed(sourceTrack.Speed)
                cloneTrack:AdjustWeight(sourceTrack.WeightCurrent, 0)
                pcall(function()
                    cloneTrack.TimePosition = sourceTrack.TimePosition
                end)
            end
        end

        for animationId, cloneTrack in pairs(entry.AnimationTracks) do
            if not active[animationId] then
                pcall(function()
                    cloneTrack:Stop(0)
                end)
                entry.AnimationTracks[animationId] = nil
            end
        end
    end

    local function AddWallVisibility(character)
        if not character then return end
        for _, obj in ipairs(character:GetDescendants()) do
            if obj:IsA("Highlight") and (obj.Name == "__WallVisibilityPart" or obj.Name == "__WallVisibility") then
                obj:Destroy()
            end
        end
    end

    IsPetModel = function(model)
        if not model or not model:IsA("Model") then
            return false
        end

        local name = string.lower(model.Name)
        if string.find(name, "pet", 1, true) or string.find(name, "familiar", 1, true) or string.find(name, "companion", 1, true) then
            return true
        end

        if model:GetAttribute("Pet") == true or model:GetAttribute("IsPet") == true then
            return true
        end

        local ancestor = model.Parent
        while ancestor do
            local ancestorName = string.lower(ancestor.Name)
            if string.find(ancestorName, "pet", 1, true) then
                return true
            end
            ancestor = ancestor.Parent
        end

        return false
    end

    local function PrepareViewportClone(character)
        if viewportEntries[character] then
            return
        end

        local archivableStates = {}
        archivableStates[character] = character.Archivable
        character.Archivable = true
        for _, descendant in ipairs(character:GetDescendants()) do
            archivableStates[descendant] = descendant.Archivable
            descendant.Archivable = true
        end

        local clone = character:Clone()

        for object, state in pairs(archivableStates) do
            if object and object.Parent then
                object.Archivable = state
            end
        end

        if not clone then
            return
        end

        clone.Name = "__Chams_" .. character.Name
        local chamsColor = Config.ESPGlowChamsColor

        for _, obj in ipairs(clone:GetDescendants()) do
            if obj:IsA("Script") or obj:IsA("LocalScript") or obj:IsA("ModuleScript")
                or obj:IsA("ParticleEmitter") or obj:IsA("Trail")
                or obj:IsA("Beam") or obj:IsA("Sound") then
                obj:Destroy()
            elseif obj:IsA("Model") and IsPetModel(obj) then
                obj:Destroy()
            elseif obj:IsA("BasePart") then
                obj.Anchored = true
                obj.CanCollide = false
                obj.CanTouch = false
                obj.CanQuery = false

                if obj.Name == "HumanoidRootPart" then
                    obj.Transparency = 1
                else
                    obj.Color = chamsColor
                    obj.Material = Enum.Material.Neon
                    obj.Transparency = 0
                    obj.Reflectance = 0
                    obj.CastShadow = false
                    if obj:IsA("MeshPart") then
                        pcall(function() obj.TextureID = "" end)
                    end
                end
                obj.LocalTransparencyModifier = 0
            elseif obj:IsA("Humanoid") then
                obj.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                pcall(function()
                    obj.AutomaticScalingEnabled = false
                end)
            elseif obj:IsA("Decal") or obj:IsA("Texture") then
                obj:Destroy()
            elseif obj:IsA("SpecialMesh") then
                pcall(function()
                    obj.TextureId = ""
                end)
            elseif obj:IsA("SurfaceAppearance") then
                obj:Destroy()
            end
        end

        clone.Parent = World

        local entry = {
            Character = character,
            Clone = clone,
            Parts = {},
            Joints = {},
            Bones = {},
            LastRootCFrame = nil,
            LastCameraCFrame = nil,
            RebuildQueued = false,
            AppearanceConnections = {},
            AnimationTracks = {}
        }

        for _, original in ipairs(character:GetDescendants()) do
            if original:IsA("BasePart") then
                local relativePath = original:GetFullName():sub(#character:GetFullName() + 2)
                local copy = clone
                for segment in string.gmatch(relativePath, "[^%.]+") do
                    copy = copy:FindFirstChild(segment)
                    if not copy then
                        break
                    end
                end
                if copy and copy:IsA("BasePart") and not IsPetModel(original:FindFirstAncestorOfClass("Model")) then
                    entry.Parts[#entry.Parts + 1] = {original, copy}
                end
            end
        end

        for _, original in ipairs(character:GetDescendants()) do
            if original:IsA("Motor6D") then
                local relativePath = original:GetFullName():sub(#character:GetFullName() + 2)
                local copy = clone
                for segment in string.gmatch(relativePath, "[^%.]+") do
                    copy = copy:FindFirstChild(segment)
                    if not copy then break end
                end
                if copy and copy:IsA("Motor6D") then
                    entry.Joints[#entry.Joints + 1] = {original, copy}
                end
            elseif original:IsA("Bone") then
                local relativePath = original:GetFullName():sub(#character:GetFullName() + 2)
                local copy = clone
                for segment in string.gmatch(relativePath, "[^%.]+") do
                    copy = copy:FindFirstChild(segment)
                    if not copy then break end
                end
                if copy and copy:IsA("Bone") then
                    entry.Bones[#entry.Bones + 1] = {original, copy}
                end
            end
        end

        local sourceHumanoid = character:FindFirstChildOfClass("Humanoid")
        local cloneHumanoid = clone:FindFirstChildOfClass("Humanoid")
        if sourceHumanoid and cloneHumanoid then
            local cloneAnimator = cloneHumanoid:FindFirstChildOfClass("Animator")
            if not cloneAnimator then
                cloneAnimator = Instance.new("Animator")
                cloneAnimator.Parent = cloneHumanoid
            end
            entry.SourceHumanoid = sourceHumanoid
            entry.CloneHumanoid = cloneHumanoid
            entry.CloneAnimator = cloneAnimator
        end

        viewportEntries[character] = entry

        local function QueueAppearanceRebuild()
            if entry.RebuildQueued or not viewportEntries[character] then
                return
            end
            entry.RebuildQueued = true
            task.delay(0.15, function()
                local current = viewportEntries[character]
                if current ~= entry or not character.Parent then
                    return
                end
                entry.RebuildQueued = false
                RemoveViewportClone(character)
                if character.Parent and isChamsTarget(character) then
                    ApplyFlatChams(character)
                    AddWallVisibility(character)
                    PrepareViewportClone(character)
                    CreateHeadClone(character)
                end
            end)
        end

        entry.AppearanceConnections[#entry.AppearanceConnections + 1] = track(character.DescendantAdded:Connect(function(obj)
            if obj.Name == "__ChamsHead" then
                return
            end
            QueueAppearanceRebuild()
        end))
    end

    RemoveViewportClone = function(character)
        local entry = viewportEntries[character]
        if not entry then
            return
        end

        for _, connection in ipairs(entry.AppearanceConnections or {}) do
            if connection then
                connection:Disconnect()
            end
        end

        if entry.Clone then
            entry.Clone:Destroy()
        end

        viewportEntries[character] = nil
    end

    local function RevertChamsOnCharacter(character)
        for obj, original in pairs(originalPartState) do
            if obj and original then
                if obj:IsA("SurfaceAppearance") then
                    if not obj.Parent and original.Parent and original.Parent.Parent then
                        obj.Parent = original.Parent
                    end
                elseif obj.Parent and obj:IsDescendantOf(character) then
                    if obj:IsA("BasePart") then
                        obj.Color = original.Color
                        obj.Material = original.Material
                        obj.Transparency = original.Transparency
                        obj.Reflectance = original.Reflectance
                        obj.CastShadow = original.CastShadow
                        if obj:IsA("MeshPart") and original.TextureID ~= nil then
                            pcall(function() obj.TextureID = original.TextureID end)
                        end
                    elseif obj:IsA("Decal") or obj:IsA("Texture") then
                        obj.Transparency = original.Transparency
                    elseif obj:IsA("SpecialMesh") and original.TextureId ~= nil then
                        pcall(function() obj.TextureId = original.TextureId end)
                    elseif obj:IsA("Shirt") then
                        obj.ShirtTemplate = original.Template
                    elseif obj:IsA("Pants") then
                        obj.PantsTemplate = original.Template
                    elseif obj:IsA("ShirtGraphic") then
                        obj.Graphic = original.Graphic
                    end
                end
                originalPartState[obj] = nil
            end
        end
    end

    local function CleanupCharacterChams(character)
        if not character then return end
        RemoveHeadClone(character)
        RemoveViewportClone(character)
        RevertChamsOnCharacter(character)
        local highlight = character:FindFirstChild("__WallVisibility")
        if highlight then
            highlight:Destroy()
        end
        for _, obj in ipairs(character:GetDescendants()) do
            if obj:IsA("Highlight") and obj.Name == "__WallVisibilityPart" then
                obj:Destroy()
            end
        end
    end

    function GlowChamsSystem.SetEnabled(enabled)
        Config.ESPGlowChamsEnabled = enabled == true
        for _, player in ipairs(S.Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local character = player.Character
                if isChamsTarget(character, player) then
                    ApplyFlatChams(character)
                    AddWallVisibility(character)
                    PrepareViewportClone(character)
                    CreateHeadClone(character)
                else
                    CleanupCharacterChams(character)
                end
            end
        end
        Viewport.Visible = Config.ESPGlowChamsEnabled
    end

    function GlowChamsSystem.UpdateColor(color)
        if color then
            Config.ESPGlowChamsColor = color
        end
        if not Config.ESPGlowChamsEnabled then return end
        local col = Config.ESPGlowChamsColor
        for _, player in ipairs(S.Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and isChamsTarget(player.Character, player) then
                local character = player.Character
                ApplyFlatChams(character)
                local entry = viewportEntries[character]
                if entry then
                    for _, pair in ipairs(entry.Parts) do
                        local copy = pair[2]
                        if copy and copy.Parent and copy:IsA("BasePart") then
                            copy.Color = col
                            copy.Material = Enum.Material.Neon
                        end
                    end
                end
                local cloneHead = CreateHeadClone(character)
                if cloneHead then
                    cloneHead.Color = col
                    cloneHead.Material = Enum.Material.Neon
                end
            end
        end
    end

    S.RunService:BindToRenderStep("__ChamsViewportSync", Enum.RenderPriority.Camera.Value + 1, function()
        local camera = S.Workspace.CurrentCamera
        if not camera then
            return
        end

        local renderCamera = camera:GetRenderCFrame()
        ViewCamera.CFrame = CFrame.new()
        ViewCamera.FieldOfView = camera.FieldOfView

        local chamsCol = Config.ESPGlowChamsColor

        for _, player in ipairs(S.Players:GetPlayers()) do
            if player == LocalPlayer then
                continue
            end

            local character = player.Character
            if character and character.Parent then
                local humanoid = character:FindFirstChildOfClass("Humanoid")
                local validTarget = isChamsTarget(character, player) and humanoid and humanoid.Health > 0

                if validTarget then
                    ApplyFlatChams(character)
                    local entryNow = viewportEntries[character]
                    if entryNow then
                        for _, pair in ipairs(entryNow.Parts) do
                            local copy = pair[2]
                            if copy and copy.Parent and copy:IsA("BasePart") then
                                copy.Color = chamsCol
                                copy.Material = Enum.Material.Neon
                            end
                        end
                    end

                    local head = character:FindFirstChild("Head")
                    if head and head:IsA("BasePart") then
                        head.Transparency = 1
                        head.LocalTransparencyModifier = 0
                        CreateHeadClone(character)
                    end

                    if not viewportEntries[character] then
                        PrepareViewportClone(character)
                    end

                    local entry = viewportEntries[character]
                    if entry and entry.Clone and entry.Clone.Parent then
                        local rootCFrame = character:GetPivot()

                        if head and head:IsA("BasePart") then
                            head.Transparency = 1
                            head.LocalTransparencyModifier = 0
                            local cloneHead = CreateHeadClone(character)
                            if cloneHead then
                                cloneHead.Size = head.Size
                                cloneHead.Transparency = 0
                                cloneHead.LocalTransparencyModifier = 0
                                cloneHead.Color = chamsCol
                                cloneHead.Material = Enum.Material.Neon
                                cloneHead.Reflectance = 0
                                cloneHead.CastShadow = false
                                if cloneHead:IsA("MeshPart") then pcall(function() cloneHead.TextureID = "" end) end
                                for _, child in ipairs(cloneHead:GetDescendants()) do
                                    if child:IsA("SurfaceAppearance") then
                                        child:Destroy()
                                    elseif child:IsA("Decal") or child:IsA("Texture") then
                                        child:Destroy()
                                    elseif child:IsA("SpecialMesh") then
                                        pcall(function() child.TextureId = "" end)
                                    end
                                end
                            end
                        end

                        for _, pair in ipairs(entry.Parts) do
                            local copy = pair[2]
                            if copy and copy.Parent then
                                if copy.Name == "HumanoidRootPart" then
                                    copy.Transparency = 1
                                else
                                    copy.Transparency = 0
                                    copy.LocalTransparencyModifier = 0
                                end
                            end
                        end

                        for _, pair in ipairs(entry.Parts) do
                            local originalPart = pair[1]
                            local copyPart = pair[2]
                            if originalPart and originalPart.Parent and copyPart and copyPart.Parent then
                                copyPart.CFrame = renderCamera:ToObjectSpace(originalPart.CFrame)
                            end
                        end

                        SyncCloneAnimations(entry)

                        entry.LastRootCFrame = rootCFrame
                        entry.LastCameraCFrame = renderCamera
                    end
                else
                    if viewportEntries[character] or headClones[character] then
                        CleanupCharacterChams(character)
                    end
                end
            end
        end

        for character in pairs(viewportEntries) do
            if not character.Parent then
                RemoveViewportClone(character)
            end
        end

        Viewport.Visible = Config.ESPGlowChamsEnabled
    end)

    local function Setup(player)
        track(player.CharacterRemoving:Connect(function(character)
            RemoveHeadClone(character)
            RemoveViewportClone(character)
        end))

        if player.Character and isChamsTarget(player.Character, player) then
            ApplyFlatChams(player.Character)
            AddWallVisibility(player.Character)
            PrepareViewportClone(player.Character)
        end
        if player.Character then
            track(player.Character.DescendantAdded:Connect(function(obj)
                local character = player.Character
                task.defer(function()
                    if obj.Name ~= "__ChamsHead" and obj.Parent and character and character.Parent and isChamsTarget(character, player) then
                        ApplyFlatChamsToObject(obj, Config.ESPGlowChamsColor)
                    end
                end)
            end))
        end

        track(player.CharacterAdded:Connect(function(character)
            RemoveViewportClone(character)

            character:WaitForChild("Humanoid", 5)
            character:WaitForChild("HumanoidRootPart", 5)

            if character.Parent and isChamsTarget(character, player) then
                ApplyFlatChams(character)
                AddWallVisibility(character)
                PrepareViewportClone(character)
                CreateHeadClone(character)

                task.spawn(function()
                    for _ = 1, 12 do
                        task.wait(0.25)
                        if not character.Parent or player.Character ~= character or not isChamsTarget(character, player) then
                            break
                        end
                        ApplyFlatChams(character)
                        AddWallVisibility(character)
                        if not viewportEntries[character] then
                            PrepareViewportClone(character)
                        end
                        CreateHeadClone(character)
                    end
                end)
            end

            track(character.DescendantAdded:Connect(function(obj)
                task.defer(function()
                    if obj.Name ~= "__ChamsHead" and obj.Parent and character.Parent and isChamsTarget(character, player) then
                        ApplyFlatChamsToObject(obj, Config.ESPGlowChamsColor)
                    end
                end)
            end))
        end))

        track(player.CharacterAppearanceLoaded:Connect(function(character)
            if not character or not character.Parent then
                return
            end

            task.defer(function()
                if character.Parent and player.Character == character and isChamsTarget(character, player) then
                    ApplyFlatChams(character)
                    AddWallVisibility(character)
                    RemoveViewportClone(character)
                    PrepareViewportClone(character)
                    CreateHeadClone(character)
                end
            end)
        end))
    end

    for _, player in ipairs(S.Players:GetPlayers()) do
        if player ~= LocalPlayer then
            Setup(player)
        end
    end

    task.defer(function()
        for _, player in ipairs(S.Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and isChamsTarget(player.Character, player) then
                ApplyFlatChams(player.Character)
                AddWallVisibility(player.Character)
                PrepareViewportClone(player.Character)
                CreateHeadClone(player.Character)
            end
        end
    end)

    track(S.Players.PlayerAdded:Connect(function(player)
        if player ~= LocalPlayer then
            Setup(player)
        end
    end))
end)()

local updateESPRender = (function()
    local espGui = Instance.new("ScreenGui")
    espGui.Name = "EssnceEspLabelsGui"
    espGui.ResetOnSpawn = false
    espGui.IgnoreGuiInset = true
    espGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    espGui.Parent = getGuiParent()

    local function createGlowImage(parent, zIndex)
        local glow = Instance.new("ImageLabel")
        glow.Name = "Glow"
        glow.Image = "http://www.roblox.com/asset/?id=18245826428"
        glow.ScaleType = Enum.ScaleType.Slice
        glow.SliceCenter = Rect.new(Vector2.new(21, 21), Vector2.new(79, 79))
        glow.BackgroundTransparency = 1
        glow.BorderSizePixel = 0
        glow.ZIndex = zIndex or 1
        glow.Visible = false
        glow.Parent = parent
        return glow
    end

    local function createESPLabel(size)
        local lbl = Instance.new("TextLabel")
        lbl.BackgroundTransparency = 1
        lbl.TextSize = size
        lbl.TextColor3 = Color3.new(1, 1, 1)
        lbl.TextXAlignment = Enum.TextXAlignment.Center
        lbl.TextYAlignment = Enum.TextYAlignment.Center
        lbl.Size = UDim2.new(0, 0, 0, 0)
        lbl.Visible = false

        if _G._EssnceTahomaFont then
            lbl.FontFace = _G._EssnceTahomaFont
        else
            lbl.Font = Enum.Font.SourceSansBold
        end

        local stroke = Instance.new("UIStroke")
        stroke.Thickness = 1
        stroke.Color = Color3.new(0, 0, 0)
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
        stroke.Parent = lbl

        lbl.Parent = espGui
        return lbl
    end

    local R15_BONES = {
        {"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
        {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"},
        {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"},
        {"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"},
        {"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"},
    }

    local R6_BONES = {
        {"Head", "Torso"}, {"Torso", "Left Arm"}, {"Torso", "Right Arm"},
        {"Torso", "Left Leg"}, {"Torso", "Right Leg"},
    }

    local ESPObjects = {}

    local function removeESP(player)
        local data = ESPObjects[player]
        if data then
            pcall(function() data.Outer:Remove() end)
            pcall(function() data.Box:Remove() end)
            pcall(function() data.Inner:Remove() end)
            pcall(function() data.HealthOutline:Remove() end)
            pcall(function() data.HealthBar:Remove() end)
            pcall(function() data.AmmoOutline:Remove() end)
            pcall(function() data.AmmoBar:Remove() end)
            pcall(function() data.HealthGlow:Destroy() end)
            pcall(function() data.AmmoGlow:Destroy() end)
            pcall(function() data.Name:Destroy() end)
            pcall(function() data.Weapon:Destroy() end)
            pcall(function() data.Distance:Destroy() end)
            if data.SkeletonLines then
                for _, l in ipairs(data.SkeletonLines) do
                    pcall(function() l:Remove() end)
                end
            end
            ESPObjects[player] = nil
        end
    end

    S.Players.PlayerRemoving:Connect(removeESP)

    local function hideData(data)
        data.Box.Visible = false
        data.Outer.Visible = false
        data.Inner.Visible = false
        data.HealthOutline.Visible = false
        data.HealthBar.Visible = false
        data.AmmoOutline.Visible = false
        data.AmmoBar.Visible = false
        data.HealthGlow.Visible = false
        data.AmmoGlow.Visible = false
        data.Name.Visible = false
        data.Weapon.Visible = false
        data.Distance.Visible = false
        for _, l in ipairs(data.SkeletonLines) do l.Visible = false end
    end

    return function()
        local C = GameRefs.Constants
        for _, p in ipairs(S.Players:GetPlayers()) do
            if p ~= LocalPlayer then
                local data = ESPObjects[p]
                if not data then
                    data = {
                        Outer = Drawing.new("Square"),
                        Box   = Drawing.new("Square"),
                        Inner = Drawing.new("Square"),
                        HealthOutline = Drawing.new("Square"),
                        HealthBar     = Drawing.new("Square"),
                        AmmoOutline   = Drawing.new("Square"),
                        AmmoBar       = Drawing.new("Square"),
                        HealthGlow    = createGlowImage(espGui, 1),
                        AmmoGlow      = createGlowImage(espGui, 1),
                        SkeletonLines = {},
                        Name     = createESPLabel(Config.ESPTextSize),
                        Weapon   = createESPLabel(math.max(8, Config.ESPTextSize - 1)),
                        Distance = createESPLabel(math.max(8, Config.ESPTextSize - 2)),
                    }
                    data.Outer.Thickness = 1; data.Outer.Filled = false; data.Outer.ZIndex = 1
                    data.Box.Thickness = 1; data.Box.Filled = false; data.Box.ZIndex = 2
                    data.Inner.Thickness = 1; data.Inner.Filled = false; data.Inner.ZIndex = 1
                    data.HealthOutline.Thickness = 1; data.HealthOutline.Filled = true; data.HealthOutline.Color = Color3.new(0, 0, 0); data.HealthOutline.ZIndex = 1
                    data.HealthBar.Thickness = 1; data.HealthBar.Filled = true; data.HealthBar.ZIndex = 2
                    data.AmmoOutline.Thickness = 1; data.AmmoOutline.Filled = true; data.AmmoOutline.Color = Color3.new(0, 0, 0); data.AmmoOutline.ZIndex = 1
                    data.AmmoBar.Thickness = 1; data.AmmoBar.Filled = true; data.AmmoBar.ZIndex = 2
                    for i = 1, 14 do
                        local l = Drawing.new("Line")
                        l.Thickness = 1; l.ZIndex = 2; l.Visible = false
                        data.SkeletonLines[i] = l
                    end
                    ESPObjects[p] = data
                end

                local pChar = p.Character
                local hum = pChar and pChar:FindFirstChildOfClass("Humanoid")
                local pRoot = pChar and pChar:FindFirstChild("HumanoidRootPart")
                local isEnemy = not Config.ESPTeamCheck or isEnemyCharacter(pChar, p)
                local canRender = pChar and hum and hum.Health > 0 and pRoot and isEnemy and CurrentCamera

                if canRender then
                    local rootPos, onScreen = CurrentCamera:WorldToViewportPoint(pRoot.Position)
                    if onScreen and rootPos.Z > 0 then
                        local topPos = CurrentCamera:WorldToViewportPoint(pRoot.Position + Vector3.new(0, 2.8, 0))
                        local botPos = CurrentCamera:WorldToViewportPoint(pRoot.Position - Vector3.new(0, 3.2, 0))
                        local height = math.abs(botPos.Y - topPos.Y)
                        local width = height * 0.62
                        local pos = Vector2.new(rootPos.X - width / 2, topPos.Y)
                        local size = Vector2.new(width, height)

                        if Config.ESPBoxEnabled then
                            data.Box.Position = pos; data.Box.Size = size; data.Box.Color = Config.ESPBoxColor; data.Box.Visible = true
                            if Config.ESPOutlineEnabled then
                                data.Outer.Position = pos - Vector2.new(1, 1); data.Outer.Size = size + Vector2.new(2, 2); data.Outer.Color = Config.ESPOutlineColor; data.Outer.Visible = true
                                data.Inner.Position = pos + Vector2.new(1, 1); data.Inner.Size = size - Vector2.new(2, 2); data.Inner.Color = Config.ESPOutlineColor; data.Inner.Visible = true
                            else
                                data.Outer.Visible = false; data.Inner.Visible = false
                            end
                        else
                            data.Box.Visible = false; data.Outer.Visible = false; data.Inner.Visible = false
                        end

                        if Config.ESPSkeletonEnabled then
                            local isR15 = pChar:FindFirstChild("UpperTorso") ~= nil
                            local bones = isR15 and R15_BONES or R6_BONES
                            for i, pair in ipairs(bones) do
                                local l = data.SkeletonLines[i]
                                if l then
                                    local pA = pChar:FindFirstChild(pair[1])
                                    local pB = pChar:FindFirstChild(pair[2])
                                    if pA and pB and pA:IsA("BasePart") and pB:IsA("BasePart") then
                                        local posA, onA = CurrentCamera:WorldToViewportPoint(pA.Position)
                                        local posB, onB = CurrentCamera:WorldToViewportPoint(pB.Position)
                                        if (onA or onB) and posA.Z > 0 and posB.Z > 0 then
                                            l.From = Vector2.new(posA.X, posA.Y); l.To = Vector2.new(posB.X, posB.Y); l.Color = Config.ESPSkeletonColor; l.Visible = true
                                        else
                                            l.Visible = false
                                        end
                                    else
                                        l.Visible = false
                                    end
                                end
                            end
                            for i = #bones + 1, #data.SkeletonLines do data.SkeletonLines[i].Visible = false end
                        else
                            for _, l in ipairs(data.SkeletonLines) do l.Visible = false end
                        end

                        if Config.ESPHealthEnabled then
                            local hpRatio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                            local barH = math.floor(height * hpRatio)
                            data.HealthOutline.Position = Vector2.new(pos.X - 6, pos.Y - 1); data.HealthOutline.Size = Vector2.new(4, height + 2); data.HealthOutline.Visible = true
                            data.HealthBar.Position = Vector2.new(pos.X - 5, pos.Y + (height - barH)); data.HealthBar.Size = Vector2.new(2, barH); data.HealthBar.Color = Config.ESPHealthColor; data.HealthBar.Visible = true
                            if Config.ESPGlowHealth then
                                local glowPad = 10
                                data.HealthGlow.Position = UDim2.fromOffset((pos.X - 5) - glowPad, (pos.Y + (height - barH)) - glowPad)
                                data.HealthGlow.Size = UDim2.fromOffset(2 + glowPad * 2, barH + glowPad * 2)
                                data.HealthGlow.ImageColor3 = Config.ESPHealthColor
                                data.HealthGlow.ImageTransparency = math.clamp(1 - (Config.ESPGlowIntensity / 100), 0, 1)
                                data.HealthGlow.Visible = true
                            else
                                data.HealthGlow.Visible = false
                            end
                        else
                            data.HealthOutline.Visible = false; data.HealthBar.Visible = false; data.HealthGlow.Visible = false
                        end

                        if Config.ESPAmmoEnabled then
                            local tool = pChar:FindFirstChildOfClass("Tool")
                            local ammo = tool and (tool:GetAttribute(C.AMMO_ATTRIBUTE) or tool:GetAttribute("Ammo")) or 1
                            local maxAmmo = tool and (tool:GetAttribute(C.MAGAZINE_SIZE_ATTRIBUTE) or tool:GetAttribute("MaxAmmo")) or 1
                            local ammoRatio = math.clamp(ammo / math.max(maxAmmo, 1), 0, 1)
                            local barW = math.floor(width * ammoRatio)
                            data.AmmoOutline.Position = Vector2.new(pos.X - 1, pos.Y + height + 2); data.AmmoOutline.Size = Vector2.new(width + 2, 4); data.AmmoOutline.Visible = true
                            data.AmmoBar.Position = Vector2.new(pos.X, pos.Y + height + 3); data.AmmoBar.Size = Vector2.new(barW, 2); data.AmmoBar.Color = Config.ESPAmmoColor; data.AmmoBar.Visible = true
                            if Config.ESPGlowAmmo then
                                local glowPad = 10
                                data.AmmoGlow.Position = UDim2.fromOffset(pos.X - glowPad, (pos.Y + height + 3) - glowPad)
                                data.AmmoGlow.Size = UDim2.fromOffset(barW + glowPad * 2, 2 + glowPad * 2)
                                data.AmmoGlow.ImageColor3 = Config.ESPAmmoColor
                                data.AmmoGlow.ImageTransparency = math.clamp(1 - (Config.ESPGlowIntensity / 100), 0, 1)
                                data.AmmoGlow.Visible = true
                            else
                                data.AmmoGlow.Visible = false
                            end
                        else
                            data.AmmoOutline.Visible = false; data.AmmoBar.Visible = false; data.AmmoGlow.Visible = false
                        end

                        if Config.ESPNameEnabled then
                            data.Name.TextSize = Config.ESPTextSize; data.Name.Text = p.DisplayName or p.Name; data.Name.Position = UDim2.fromOffset(rootPos.X, pos.Y - (Config.ESPTextSize + 1)); data.Name.TextColor3 = Config.ESPNameColor; data.Name.Visible = true
                        else
                            data.Name.Visible = false
                        end

                        local bottomY = pos.Y + height + (Config.ESPAmmoEnabled and 10 or 6)
                        if Config.ESPWeaponEnabled then
                            data.Weapon.TextSize = math.max(8, Config.ESPTextSize - 1)
                            local tool = pChar:FindFirstChildOfClass("Tool")
                            data.Weapon.Text = tool and tool.Name or "Hands"; data.Weapon.Position = UDim2.fromOffset(rootPos.X, bottomY); data.Weapon.TextColor3 = Config.ESPWeaponColor; data.Weapon.Visible = true
                            bottomY = bottomY + Config.ESPTextSize + 1
                        else
                            data.Weapon.Visible = false
                        end

                        if Config.ESPDistanceEnabled then
                            data.Distance.TextSize = math.max(8, Config.ESPTextSize - 2)
                            local distStuds = (pRoot.Position - CurrentCamera.CFrame.Position).Magnitude
                            data.Distance.Text = string.format("[%d m]", math.floor(distStuds)); data.Distance.Position = UDim2.fromOffset(rootPos.X, bottomY); data.Distance.TextColor3 = Config.ESPDistanceColor; data.Distance.Visible = true
                        else
                            data.Distance.Visible = false
                        end
                    else
                        hideData(data)
                    end
                else
                    hideData(data)
                end
            end
        end
    end
end)()

;(function()
    local TracerTextures = {
        ["Default"]         = "",
        ["Beam"]            = "rbxassetid://12781852245",
        ["Lightning"]       = "rbxassetid://446111271",
        ["Heartrate"]       = "rbxassetid://5830549480",
        ["Chain"]           = "rbxassetid://9632168658",
        ["Glitch"]          = "rbxassetid://8089467613",
        ["Swirl"]           = "rbxassetid://5638168605",
        ["Dark Beam Lines"] = "rbxassetid://12781848822",
        ["Pulse"]           = "rbxassetid://446111271",
        ["Line"]            = "rbxassetid://9150663556",
        ["Neyrone"]         = "rbxassetid://1825953680",
    }

    local function makeTracerAnchor(pos)
        local part = Instance.new("Part")
        part.Transparency = 1
        part.Size = Vector3.new(0.05, 0.05, 0.05)
        part.Position = pos
        part.Anchored = true
        part.CanCollide = false
        part.CanTouch = false
        part.CanQuery = false
        part.CastShadow = false
        part.Parent = S.Workspace
        return part
    end

    local function spawnCustomTracer(from, to)
        local distance = (from - to).Magnitude
        if distance <= 0.05 then return end

        local textureId = TracerTextures[Config.TracerTexture] or ""

        if textureId == "" then
            local part = Instance.new("Part")
            part.Anchored = true; part.CanCollide = false; part.CanQuery = false; part.CanTouch = false; part.CastShadow = false
            part.Material = Enum.Material.Neon; part.Color = Config.TracerColor; part.Transparency = Config.TracerTransparency
            part.Size = Vector3.new(Config.TracerWidth, Config.TracerWidth, distance)
            part.CFrame = CFrame.lookAt(from, to) * CFrame.new(0, 0, -distance / 2)
            part.Parent = S.Workspace

            local tween = S.TweenService:Create(part,
                TweenInfo.new(Config.TracerLifetime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { Transparency = 1, Size = Vector3.new(0, 0, distance) })
            tween:Play()
            tween.Completed:Once(function()
                if part and part.Parent then part:Destroy() end
            end)
        else
            local p1 = makeTracerAnchor(from)
            local p2 = makeTracerAnchor(from)
            local a1 = Instance.new("Attachment", p1)
            local a2 = Instance.new("Attachment", p2)

            local beam = Instance.new("Beam")
            beam.Color = ColorSequence.new(Config.TracerColor); beam.FaceCamera = true
            beam.Attachment0 = a1; beam.Attachment1 = a2
            beam.Width0 = math.max(Config.TracerWidth, 0.1); beam.Width1 = beam.Width0
            beam.LightEmission = 1; beam.LightInfluence = 0
            beam.Texture = textureId; beam.TextureLength = 4; beam.TextureSpeed = 3; beam.TextureMode = Enum.TextureMode.Wrap
            beam.Transparency = NumberSequence.new(Config.TracerTransparency); beam.Segments = 1
            beam.Parent = S.Workspace

            local travelTime = math.clamp(distance / 1500, 0.04, 0.2)
            S.TweenService:Create(p2, TweenInfo.new(travelTime, Enum.EasingStyle.Linear), { Position = to }):Play()

            local lifetime = math.max(tonumber(Config.TracerLifetime) or 2, 0.1)
            task.delay(travelTime, function()
                local fadeTime = math.max(lifetime - travelTime, 0.1)
                S.TweenService:Create(beam, TweenInfo.new(fadeTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Width0 = 0, Width1 = 0
                }):Play()
                task.delay(fadeTime, function()
                    pcall(function()
                        if beam and beam.Parent then beam:Destroy() end
                        if p1 and p1.Parent then p1:Destroy() end
                        if p2 and p2.Parent then p2:Destroy() end
                    end)
                end)
            end)

            S.Debris:AddItem(p1, lifetime + 1)
            S.Debris:AddItem(p2, lifetime + 1)
            S.Debris:AddItem(beam, lifetime + 1)
        end
    end

    local function getThirdPersonMuzzle(char)
        if not char then return nil end
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then
            local muzzle = tool:FindFirstChild("MuzzleAttachment", true)
            if muzzle and muzzle:IsA("Attachment") then return muzzle.WorldPosition end
            local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
            if handle then return handle.Position end
        end
        local rHand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm") or char:FindFirstChild("RightLowerArm")
        if rHand then return rHand.Position end
        local root = char:FindFirstChild("HumanoidRootPart")
        if root then return root.Position + Vector3.new(0, 1.2, 0) end
        return nil
    end

    if typeof(hookfunction) == "function" and not _G._EssnceLaserHooked then
        _G._EssnceLaserHooked = true
        pcall(function()
            local oldLaser
            oldLaser = hookfunction(GameRefs.laserModule, newcclosure(function(a1, a2)
                local now = os.clock()
                local isLocalShot = (now - State.LastLocalShootTick) < 0.08
                if not isLocalShot and LocalPlayer.Character then
                    local charPos = LocalPlayer.Character:GetPivot().Position
                    if typeof(a1) == "Vector3" and (a1 - charPos).Magnitude < 10 then
                        isLocalShot = true
                    end
                end

                local fromPos = a1
                if isLocalShot then
                    if isThirdPersonEffective() and LocalPlayer.Character then
                        local tpMuzzle = getThirdPersonMuzzle(LocalPlayer.Character)
                        if tpMuzzle then fromPos = tpMuzzle end
                    end
                    if Config.TracersEnabled and typeof(fromPos) == "Vector3" and typeof(a2) == "Vector3" then
                        task.spawn(spawnCustomTracer, fromPos, a2)
                    end
                else
                    if Config.OtherTracers and typeof(a1) == "Vector3" and typeof(a2) == "Vector3" then
                        task.spawn(spawnCustomTracer, a1, a2)
                    end
                end

                return oldLaser(fromPos, a2)
            end))
        end)
    end
end)()

local getBestTarget = (function()
    local losParams = RaycastParams.new()
    losParams.FilterType = Enum.RaycastFilterType.Exclude
    losParams.IgnoreWater = true

    local function hasLineOfSight(targetPart, character)
        CurrentCamera = S.Workspace.CurrentCamera
        if not CurrentCamera then return false end
        local origin = CurrentCamera.CFrame.Position
        local dir = targetPart.Position - origin
        if dir.Magnitude <= 0.001 then return true end
        losParams.FilterDescendantsInstances = {CurrentCamera, LocalPlayer.Character}
        local hit = S.Workspace:Raycast(origin, dir, losParams)
        if hit then return hit.Instance:IsDescendantOf(character) end
        return true
    end

    local HITSCAN_GROUP_PARTS = {
        ["Head"]  = { "Head" },
        ["Torso"] = { "UpperTorso", "LowerTorso", "Torso", "HumanoidRootPart" },
        ["Arms"]  = { "LeftUpperArm", "LeftLowerArm", "LeftHand", "Left Arm", "RightUpperArm", "RightLowerArm", "RightHand", "Right Arm" },
        ["Legs"]  = { "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "Left Leg", "RightUpperLeg", "RightLowerLeg", "RightFoot", "Right Leg" },
    }
    local HITSCAN_GROUP_ORDER = { "Head", "Torso", "Arms", "Legs" }

    local function resolveTargetPartForChar(char)
        if not char then return nil end
        local enabledGroups = {}
        if typeof(Config.Hitscan) == "table" then
            for _, grp in ipairs(Config.Hitscan) do enabledGroups[grp] = true end
        end

        local orderedGroups = {}
        local prefer = Config.PreferPart
        if prefer and enabledGroups[prefer] then table.insert(orderedGroups, prefer) end
        for _, grp in ipairs(HITSCAN_GROUP_ORDER) do
            if enabledGroups[grp] and grp ~= prefer then table.insert(orderedGroups, grp) end
        end
        if #orderedGroups == 0 then return nil end

        if not Config.WallCheck then
            for _, grp in ipairs(orderedGroups) do
                local candidates = HITSCAN_GROUP_PARTS[grp]
                if candidates then
                    for _, partName in ipairs(candidates) do
                        local p = char:FindFirstChild(partName)
                        if p and p:IsA("BasePart") then return p end
                    end
                end
            end
            return nil
        end

        for _, grp in ipairs(orderedGroups) do
            local candidates = HITSCAN_GROUP_PARTS[grp]
            if candidates then
                for _, partName in ipairs(candidates) do
                    local p = char:FindFirstChild(partName)
                    if p and p:IsA("BasePart") and hasLineOfSight(p, char) then return p end
                end
            end
        end
        return nil
    end

    local function isSpawnProtected(char) return char:FindFirstChildOfClass("ForceField") ~= nil end

    local function getEquippedBlasterRange()
        local char = LocalPlayer.Character
        if char then
            local tool = char:FindFirstChildOfClass("Tool")
            if tool then return tool:GetAttribute(GameRefs.Constants.RANGE_ATTRIBUTE) or 250 end
        end
        if State.ActiveController and State.ActiveController.blaster then
            return State.ActiveController.blaster:GetAttribute(GameRefs.Constants.RANGE_ATTRIBUTE) or 250
        end
        return 250
    end

    local function findBestTarget()
        CurrentCamera = S.Workspace.CurrentCamera
        if not CurrentCamera then return nil end
        local screenCenter = Vector2.new(CurrentCamera.ViewportSize.X / 2, CurrentCamera.ViewportSize.Y / 2)
        local camPos       = CurrentCamera.CFrame.Position
        local maxRange     = getEquippedBlasterRange()
        local mode         = Config.TargetSelection or "Closest Distance"
        local bestTarget, bestScore = nil, math.huge

        local function evaluateModel(char, player)
            if not char or char == LocalPlayer.Character then return end
            if char:GetAttribute("VisualDeathCorpse") == true or isSpawnProtected(char) then return end
            local hum = char:FindFirstChildOfClass("Humanoid")
            if not hum or hum.Health <= 0 then return end
            if not isEnemyCharacter(char, player) then return end

            local part = resolveTargetPartForChar(char)
            if part and part:IsA("BasePart") then
                local dist3d = (part.Position - camPos).Magnitude
                if dist3d <= maxRange then
                    local screenDist = math.huge
                    if Config.FOVEnabled or mode == "Closest to Crosshair" then
                        local sp, onScreen = CurrentCamera:WorldToViewportPoint(part.Position)
                        if not onScreen or sp.Z <= 0 then
                            if Config.FOVEnabled then return end
                        else
                            screenDist = (Vector2.new(sp.X, sp.Y) - screenCenter).Magnitude
                        end
                        if Config.FOVEnabled and screenDist > Config.FOVRadius then return end
                    end

                    local score
                    if mode == "Closest to Crosshair" then score = screenDist
                    elseif mode == "Lowest Health" then score = hum.Health
                    elseif mode == "Highest Health" then score = -hum.Health
                    else score = dist3d end

                    if score < bestScore then
                        bestScore = score
                        bestTarget = { Part=part, Position=part.Position, Character=char, Humanoid=hum, Player=player }
                    end
                end
            end
        end

        for _, p in ipairs(S.Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then evaluateModel(p.Character, p) end
        end
        if Config.TargetNPCs then
            local src = NativeNPCCache or FallbackNPCCache
            for m in pairs(src) do
                if typeof(m) == "Instance" and m.Parent then
                    if not S.Players:GetPlayerFromCharacter(m) then evaluateModel(m, nil) end
                else src[m] = nil end
            end
        end
        return bestTarget
    end

    return findBestTarget
end)()

;(function()
    if not _G._EssnceOriginalCastRays then _G._EssnceOriginalCastRays = GameRefs.castRaysModule end
    local oldCastRays = _G._EssnceOriginalCastRays

    local function customCastRays(a1, a2, a3, a4, a5)
        State.LastShotTarget = nil
        State.LastShotConfirmed = false

        if Config.NoSpread and a1 == LocalPlayer and typeof(a3) == "table" and a3[1] then
            local baseDir = a3[1].Unit
            for i = 1, #a3 do a3[i] = baseDir * a3[i].Magnitude end
        end

        if Config.SilentAim and a1 == LocalPlayer and typeof(a3) == "table" and a3[1] then
            if math.random(1, 100) <= Config.HitChance then
                local target = getBestTarget()
                if target and target.Part and target.Humanoid then
                    local targetDir = target.Part.Position - a2
                    if targetDir.Magnitude > 0.001 then
                        State.LastShotTarget    = target
                        State.LastShotTimestamp = os.clock()
                        State.LastShotPartName  = target.Part.Name
                        for i = 1, #a3 do a3[i] = targetDir.Unit * a3[i].Magnitude end

                        local shotTgt = target
                        local shotPart = target.Part.Name
                        task.delay(0.18, function()
                            if not State.LastShotConfirmed and State.LastShotTarget == shotTgt and HysteriaHUD.PushLog then
                                local tName = (shotTgt.Player and (shotTgt.Player.DisplayName or shotTgt.Player.Name))
                                    or (shotTgt.Character and shotTgt.Character.Name) or "enemy"
                                local pStr = tostring(shotPart or "head"):lower()
                                HysteriaHUD.PushLog("miss", string.format('<font transparency="0.5">Missed </font>%s<font transparency="0.5">\'s </font>%s<font transparency="0.5"> due to </font>unpredicted occasion', tName, pStr))
                            end
                        end)
                    end
                end
            end
        end

        return oldCastRays(a1, a2, a3, a4, a5)
    end

    if typeof(debug) == "table" and typeof(debug.getupvalues) == "function" and typeof(debug.setupvalue) == "function" then
        pcall(function()
            for idx, val in pairs(debug.getupvalues(OrigMethods.shoot)) do
                if typeof(val) == "function" and (val == GameRefs.castRaysModule or val == oldCastRays) then
                    debug.setupvalue(OrigMethods.shoot, idx, customCastRays)
                    break
                end
            end
        end)
    end

    if not _G._EssnceIndexHooked_v2 then
        _G._EssnceIndexHooked_v2 = true
        pcall(function()
            local oldIndex
            oldIndex = hookmetamethod(game, "__index", newcclosure(function(self, prop)
                if (typeof(checkcaller) ~= "function" or not checkcaller()) and prop == "CFrame" and typeof(self) == "Instance" and self:IsA("Camera") then
                    local fakeCF = getPitchCFrame()
                    if fakeCF then
                        local callingScript = getcallingscript and getcallingscript()
                        if callingScript and callingScript.Name == "Bodymov" then
                            return fakeCF
                        end
                    end
                end
                return oldIndex(self, prop)
            end))
        end)
    end

    if not _G._EssnceNewIndexHooked then
        _G._EssnceNewIndexHooked = true
        pcall(function()
            local oldNewIndex
            oldNewIndex = hookmetamethod(game, "__newindex", newcclosure(function(self, prop, val)
                if (typeof(checkcaller) ~= "function" or not checkcaller()) and prop == "WalkSpeed" and typeof(self) == "Instance" and self:IsA("Humanoid") then
                    local char = LocalPlayer.Character
                    if char and (self == char:FindFirstChildOfClass("Humanoid") or self:IsDescendantOf(char)) then
                        if Config.NoShiftSlowdown and typeof(val) == "number" and val > 0 and val < 20 then
                            val = 20
                        end
                    end
                end
                return oldNewIndex(self, prop, val)
            end))
        end)
    end

    -- вложенные namecall (Raycast/FindFirst*/GetPlayerFromCharacter...) внутри хука затирают имя метода:
    -- перед оригинальным вызовом возвращаем его на место
    local function fixNamecall(m)
        if typeof(setnamecallmethod) == "function" then pcall(setnamecallmethod, m) end
    end

    if not _G._EssnceNamecallHooked_v2 then
        _G._EssnceNamecallHooked_v2 = true
        pcall(function()
            local oldNamecall
            oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
                local method = getnamecallmethod()

                if (typeof(checkcaller) ~= "function" or not checkcaller()) and string.lower(method) == "fireserver" and self.Name == "BodyPitchRemote" then
                    local targetPitch = getPitchTarget()
                    if targetPitch then
                        local args = {...}
                        if typeof(args[1]) == "number" then
                            args[1] = targetPitch
                            fixNamecall(method)
                            return oldNamecall(self, unpack(args))
                        end
                    end
                end

                -- ВАЖНО: до оригинального вызова здесь нельзя делать другие namecall -> разбор цели отложен (task.defer)
                if (typeof(checkcaller) ~= "function" or not checkcaller()) and GameRefs.KnifeAttack and self == GameRefs.KnifeAttack and (method == "FireServer" or method == "fireServer") then
                    local kArgs = {...}
                    if typeof(kArgs[2]) == "CFrame" and CurrentCamera then
                        local camCF = kArgs[2]
                        task.defer(function()
                        local rayParams = RaycastParams.new()
                        rayParams.FilterType = Enum.RaycastFilterType.Exclude
                        rayParams.FilterDescendantsInstances = {LocalPlayer.Character, CurrentCamera}
                        local ray = S.Workspace:Raycast(camCF.Position, camCF.LookVector * 15, rayParams)
                        if ray and ray.Instance then
                            local model = ray.Instance:FindFirstAncestorOfClass("Model")
                            local hum = model and model:FindFirstChildOfClass("Humanoid")
                            if hum and hum.Health > 0 and model ~= LocalPlayer.Character then
                                local plr = S.Players:GetPlayerFromCharacter(model)
                                if isEnemyCharacter(model, plr) then
                                    State.LastShotTarget = {
                                        Part = ray.Instance,
                                        Position = ray.Position,
                                        Character = model,
                                        Humanoid = hum,
                                        Player = plr
                                    }
                                    State.LastShotTimestamp = os.clock()
                                    State.LastShotPartName = ray.Instance.Name
                                end
                            end
                        end
                    end)
                    end
                end

                if Config.SilentAim and GameRefs.ShootRemote and self == GameRefs.ShootRemote and (method == "FireServer" or method == "fireServer") then
                    local args = {...}
                    if typeof(args[3]) == "CFrame" then
                        local target = State.LastShotTarget
                        if not target or (os.clock() - State.LastShotTimestamp) > 0.15 then
                            target = getBestTarget()
                        end

                        if target and target.Part and target.Humanoid and target.Humanoid.Health > 0 then
                            local hitPos = target.Part.Position
                            args[3] = CFrame.lookAt(args[3].Position, hitPos)

                            if typeof(args[4]) ~= "table" then args[4] = {} end
                            if typeof(args[5]) ~= "table" then args[5] = {} end
                            args[4]["1"] = target.Humanoid
                            args[5]["1"] = {
                                instance = target.Part,
                                position = hitPos,
                                normal   = (args[3].Position - hitPos).Unit,
                            }

                            if Config.DefensiveDT then
                                task.defer(performDefensiveWarp)
                                if target.Humanoid then
                                    target.Humanoid.Died:Once(function()
                                        if Config.DefensiveDT then performDefensiveWarp() end
                                    end)
                                end
                            end

                            fixNamecall(method)
                            return oldNamecall(self, unpack(args))
                        end
                    end
                    fixNamecall(method)
                end

                return oldNamecall(self, ...)
            end))
        end)
    end
end)()

;(function()
    local movRayParams = RaycastParams.new()
    movRayParams.FilterType = Enum.RaycastFilterType.Exclude
    movRayParams.IgnoreWater = true
    local wasGrounded = false
    local lastEdgeJumpTime = 0
    local lastAutoJumpSpamTime = 0
    local noclipModifiedParts = setmetatable({}, {__mode = "k"})
    local flyBV, flyBG = nil, nil

    local function clearFly()
        if flyBV then pcall(function() flyBV:Destroy() end); flyBV = nil end
        if flyBG then pcall(function() flyBG:Destroy() end); flyBG = nil end
    end

    S.RunService.Stepped:Connect(function()
        local char = LocalPlayer.Character
        if Config.Noclip and char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then
                    noclipModifiedParts[p] = true
                    p.CanCollide = false
                end
            end
        elseif next(noclipModifiedParts) then
            for p in pairs(noclipModifiedParts) do
                if p and p.Parent then
                    pcall(function() p.CanCollide = true end)
                end
            end
            table.clear(noclipModifiedParts)
        end

        if Config.AutoJump and not Config.Fly and char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                hum.Jump = true
            end
        end
    end)

    S.RunService.Heartbeat:Connect(function()
        if WeatherSystem.Heartbeat then WeatherSystem.Heartbeat() end
        if WorldVisuals.Heartbeat then WorldVisuals.Heartbeat() end

        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum  = char and char:FindFirstChildOfClass("Humanoid")

        if root and hum and hum.Health > 0 then
            local vel = root.AssemblyLinearVelocity
            local state = hum:GetState()
            local isAir = (state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Jumping)
            local grounded = (hum.FloorMaterial ~= Enum.Material.Air and not isAir)

            if Config.Fly then
                if not flyBV or flyBV.Parent ~= root then
                    clearFly()
                    flyBV = Instance.new("BodyVelocity")
                    flyBV.Name = "EssnceFlyVel"
                    flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
                    flyBV.Velocity = Vector3.zero
                    flyBV.Parent = root

                    flyBG = Instance.new("BodyGyro")
                    flyBG.Name = "EssnceFlyGyro"
                    flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
                    flyBG.P = 9e4
                    flyBG.D = 500
                    flyBG.CFrame = root.CFrame
                    flyBG.Parent = root
                end

                local cam = S.Workspace.CurrentCamera
                local moveVec = Vector3.zero
                if cam and not S.UserInputService:GetFocusedTextBox() then
                    local cf = cam.CFrame
                    if IsMobile then
                        local md = hum.MoveDirection
                        if md.Magnitude > 0.05 then
                            local flatLook = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
                            local flatRight = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z)
                            local fwdAmt = flatLook.Magnitude > 0.01 and md:Dot(flatLook.Unit) or 0
                            local rightAmt = flatRight.Magnitude > 0.01 and md:Dot(flatRight.Unit) or 0
                            moveVec = (cf.LookVector * fwdAmt) + (cf.RightVector * rightAmt)
                        end
                        if hum.Jump then
                            moveVec = moveVec + Vector3.new(0, 1, 0)
                        end
                    else
                        if S.UserInputService:IsKeyDown(Enum.KeyCode.W) then moveVec = moveVec + cf.LookVector end
                        if S.UserInputService:IsKeyDown(Enum.KeyCode.S) then moveVec = moveVec - cf.LookVector end
                        if S.UserInputService:IsKeyDown(Enum.KeyCode.A) then moveVec = moveVec - cf.RightVector end
                        if S.UserInputService:IsKeyDown(Enum.KeyCode.D) then moveVec = moveVec + cf.RightVector end
                        if S.UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveVec = moveVec + Vector3.new(0, 1, 0) end
                        if S.UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveVec = moveVec - Vector3.new(0, 1, 0) end
                    end
                end
                local spd = Config.FlySpeed or 50
                flyBV.Velocity = moveVec.Magnitude > 0 and (moveVec.Unit * spd) or Vector3.zero
                if cam then
                    local _, camYaw, _ = cam.CFrame:ToOrientation()
                    flyBG.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, camYaw, 0)
                end
            else
                if flyBV or flyBG then clearFly() end
            end

            if Config.AutoJump and not Config.Fly and not S.UserInputService:GetFocusedTextBox() then
                hum.Jump = true
                movRayParams.FilterDescendantsInstances = {char, CurrentCamera}
                local groundRay = S.Workspace:Raycast(root.Position, Vector3.new(0, -3.6, 0), movRayParams)
                local canJumpNow = grounded or (groundRay ~= nil and math.abs(vel.Y) < 2.0)
                local now = os.clock()
                if canJumpNow and (now - lastAutoJumpSpamTime) >= 0.12 then
                    lastAutoJumpSpamTime = now
                    hum:ChangeState(Enum.HumanoidStateType.Jumping)
                    if not IsMobile then
                        pcall(function()
                            S.VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
                            task.delay(0.02, function()
                                S.VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
                            end)
                        end)
                    end
                end
            end

            if Config.EdgeJump then
                if wasGrounded and not grounded and vel.Y <= 1.0 and hum.MoveDirection.Magnitude > 0.05 then
                    if (os.clock() - lastEdgeJumpTime) > 0.25 then
                        lastEdgeJumpTime = os.clock()
                        hum:ChangeState(Enum.HumanoidStateType.Jumping)
                    end
                end
            end
            wasGrounded = grounded

            if Config.PixelSurf and isAir and vel.Y < 2 then
                movRayParams.FilterDescendantsInstances = {char, CurrentCamera}
                local wallNormal = nil
                for _, d in ipairs({
                    Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, 0, -1),
                    Vector3.new(0.707, 0, 0.707), Vector3.new(-0.707, 0, 0.707),
                    Vector3.new(0.707, 0, -0.707), Vector3.new(-0.707, 0, -0.707),
                }) do
                    local hit = S.Workspace:Raycast(root.Position - Vector3.new(0, 0.5, 0), d * 2.1, movRayParams)
                    if hit and hit.Instance and hit.Instance.CanCollide then
                        wallNormal = hit.Normal
                        break
                    end
                end
                if wallNormal then
                    local flatVel = Vector3.new(vel.X, 0, vel.Z)
                    local alongWall = flatVel - wallNormal * flatVel:Dot(wallNormal)
                    root.AssemblyLinearVelocity = Vector3.new(alongWall.X, 0, alongWall.Z)
                end
            end
        else
            wasGrounded = false
            if flyBV or flyBG then clearFly() end
        end

        if LocalPlayer:GetAttribute("RoundCountdownActive") == true then return end

        local ctrl = State.ActiveController
        if not ctrl or not ctrl.equipped then return end

        if Config.InstantReload and ctrl.ammo == 0 and not ctrl.reloading and ctrl:canReload() then
            ctrl:reload()
            return
        end

        if not Config.AutoShoot or not Config.SilentAim then return end
        if ctrl.activated then return end
        if not ctrl:canShoot() or (ctrl.shooting and not Config.RapidFire) then return end

        local rof = Config.RapidFire and Config.RapidFireROF
                 or ((ctrl.blaster and ctrl.blaster:GetAttribute(GameRefs.Constants.RATE_OF_FIRE_ATTRIBUTE)) or 600)
        local now = os.clock()
        if (now - State.LastAutoShootTime) < 60 / rof then return end

        local target = getBestTarget()
        if target and target.Part then
            State.LastAutoShootTime = now
            task.spawn(function() pcall(function() ctrl:shoot() end) end)
        end
    end)
end)()

;(function()
    local SmoothedCameraFocus = nil
    local camRayParams = RaycastParams.new()
    camRayParams.FilterType = Enum.RaycastFilterType.Exclude
    camRayParams.IgnoreWater = true

    local freeRayParams = RaycastParams.new()
    freeRayParams.FilterType = Enum.RaycastFilterType.Exclude
    freeRayParams.IgnoreWater = true

    local function getFreestandingYaw(char, root, camYaw)
        local bestEnemy = nil
        local bestDist = math.huge
        for _, p in ipairs(S.Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and isEnemyCharacter(p.Character, p) then
                local eHum = p.Character:FindFirstChildOfClass("Humanoid")
                local eRoot = p.Character:FindFirstChild("HumanoidRootPart")
                if eHum and eHum.Health > 0 and eRoot then
                    local d = (eRoot.Position - root.Position).Magnitude
                    if d < bestDist then
                        bestDist = d
                        bestEnemy = eRoot
                    end
                end
            end
        end

        local baseYaw = camYaw + math.pi
        if bestEnemy then
            local toEnemy = (bestEnemy.Position - root.Position)
            local enemyYaw = math.atan2(-toEnemy.X, -toEnemy.Z)
            freeRayParams.FilterDescendantsInstances = {char, CurrentCamera}
            local leftDir = CFrame.Angles(0, enemyYaw + math.pi / 2, 0).LookVector
            local rightDir = CFrame.Angles(0, enemyYaw - math.pi / 2, 0).LookVector
            local leftHit = S.Workspace:Raycast(root.Position + Vector3.new(0, 1.5, 0), leftDir * 6, freeRayParams)
            local rightHit = S.Workspace:Raycast(root.Position + Vector3.new(0, 1.5, 0), rightDir * 6, freeRayParams)
            if leftHit and not rightHit then
                return enemyYaw + math.pi / 2
            elseif rightHit and not leftHit then
                return enemyYaw - math.pi / 2
            end
            return enemyYaw + math.pi
        end
        return baseYaw
    end

    S.RunService.RenderStepped:Connect(function(dt)
        CurrentCamera = S.Workspace.CurrentCamera
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")

        local effTP = isThirdPersonEffective()
        if effTP ~= State.LastEffectiveTPState then
            applyEffectiveThirdPerson(effTP, false)
        end

        if effTP and root and CurrentCamera then
            if LocalPlayer.CameraMode ~= Enum.CameraMode.Classic then
                LocalPlayer.CameraMode = Enum.CameraMode.Classic
            end
            if LocalPlayer.CameraMinZoomDistance ~= Config.ThirdPersonDistance then
                LocalPlayer.CameraMinZoomDistance = Config.ThirdPersonDistance
            end
            if LocalPlayer.CameraMaxZoomDistance ~= Config.ThirdPersonDistance then
                LocalPlayer.CameraMaxZoomDistance = Config.ThirdPersonDistance
            end

            local camRot = CurrentCamera.CFrame.Rotation
            local targetFocus = root.Position + Vector3.new(0, 1.5, 0)

            if Config.SmoothThirdPerson then
                local lagOffset = Vector3.zero
                if Config.CameraLag > 0 then
                    local vel = root.AssemblyLinearVelocity
                    lagOffset = -vel * (Config.CameraLag / 100) * 0.2
                end

                local desiredFocus = targetFocus + lagOffset
                if not SmoothedCameraFocus then
                    SmoothedCameraFocus = desiredFocus
                else
                    local speed = math.clamp(Config.ThirdPersonSmoothSpeed, 1, 30)
                    local factor = 1 - math.exp(-speed * (dt or 0.016))
                    SmoothedCameraFocus = SmoothedCameraFocus:Lerp(desiredFocus, factor)
                end
            else
                SmoothedCameraFocus = targetFocus
            end

            local desiredDist = Config.ThirdPersonDistance or 10
            camRayParams.FilterDescendantsInstances = {char, CurrentCamera}
            local rayHit = S.Workspace:Raycast(SmoothedCameraFocus, -camRot.LookVector * desiredDist, camRayParams)
            local actualDist = rayHit and math.max(0.5, (rayHit.Position - SmoothedCameraFocus).Magnitude - 0.5) or desiredDist

            CurrentCamera.CFrame = CFrame.new(SmoothedCameraFocus - (camRot.LookVector * actualDist)) * camRot

            setHeldItemsTransparency(char, 0)
        else
            SmoothedCameraFocus = nil
            if char then
                setHeldItemsTransparency(char, 1)
            end
        end

        if Config.SelfChamsEnabled then
            updateSelfChams()
        end

        if CustomCrosshair.Update then CustomCrosshair.Update(dt) end
        if WeatherSystem.Update then WeatherSystem.Update(dt) end
        if HysteriaHUD.Update then HysteriaHUD.Update(dt, AA) end

        HitOverlay.Update(Config.HitOverlayDuration)
        updateFovVisuals()
        updateESPRender()

        if Config.NoCameraShake or Config.NoRecoil then
            pcall(function()
                S.RunService:UnbindFromRenderStep(GameRefs.Constants.RECOIL_BIND_NAME)
            end)
        end

        local hysteriaDefActive = isHysteriaDefensiveActive()

        if hysteriaDefActive then
            AA.DefensiveTickCounter = AA.DefensiveTickCounter + 1
            if AA.DefensiveTickCounter >= 3 then
                AA.DefensiveTickCounter = 0
                AA.CurrentDefensivePitch = math.random(-436332, 436332) / 1000000
                local visualPitch = (AA.CurrentDefensivePitch / 0.436332) * (math.pi / 2)
                AA.CurrentDefensiveCFrame = CFrame.Angles(visualPitch, 0, 0)
                AA.CurrentDefensiveYaw = math.rad(math.random(-180, 180))
            end
            AA.CurrentActivePitchDeg = math.round((AA.CurrentDefensivePitch / 0.436332) * 89)
        elseif Config.AntiAimEnabled and Config.Pitch and string.lower(tostring(Config.Pitch)) == "random" then
            AA.PitchRandomTick = AA.PitchRandomTick + 1
            local tickLimit = math.max(1, Config.PitchRandomTicks or 2)
            if AA.PitchRandomTick >= tickLimit then
                AA.PitchRandomTick = 0
                local rangeScale = math.clamp((Config.PitchRandomRange or 25) / 25, 0.04, 1)
                local maxPitch = 0.436332 * rangeScale
                AA.CurrentRandomPitch = AA.PitchOscDirection * maxPitch
                AA.PitchOscDirection = -AA.PitchOscDirection
                local visualPitch = (AA.CurrentRandomPitch / 0.436332) * (math.pi / 2)
                AA.CurrentRandomCFrame = CFrame.Angles(visualPitch, 0, 0)
                AA.CurrentActivePitchDeg = math.round((AA.CurrentRandomPitch / 0.436332) * 89)
            end
        elseif Config.AntiAimEnabled and Config.Pitch == "Down" then
            AA.CurrentActivePitchDeg = -89
        elseif Config.AntiAimEnabled and Config.Pitch == "Up" then
            AA.CurrentActivePitchDeg = 89
        else
            AA.CurrentActivePitchDeg = 0
        end

        local anyYawActive = hysteriaDefActive
            or Config.HysteriaFreestanding
            or Config.HysteriaManualLeft
            or Config.HysteriaManualRight
            or (Config.AntiAimEnabled and Config.Yaw and Config.Yaw ~= "None")

        if anyYawActive then
            if char then
                local hum = char:FindFirstChild("Humanoid")
                if root and hum and hum.Health > 0 and CurrentCamera then
                    hum.AutoRotate = false

                    local _, camYaw, _ = CurrentCamera.CFrame:ToOrientation()
                    local targetYaw = camYaw

                    if hysteriaDefActive then
                        targetYaw = AA.CurrentDefensiveYaw
                        AA.CurrentActiveAAMode = "DEFENSIVE"
                    elseif Config.HysteriaFreestanding then
                        targetYaw = getFreestandingYaw(char, root, camYaw)
                        AA.CurrentActiveAAMode = "FREESTANDING"
                    elseif Config.HysteriaManualLeft then
                        targetYaw = camYaw + math.pi / 2
                        AA.CurrentActiveAAMode = "MANUAL LEFT"
                    elseif Config.HysteriaManualRight then
                        targetYaw = camYaw - math.pi / 2
                        AA.CurrentActiveAAMode = "MANUAL RIGHT"
                    else
                        local rawYaw = tostring(Config.Yaw or "None")
                        local yawMode = string.lower(rawYaw)
                        AA.CurrentActiveAAMode = string.upper(rawYaw)

                        AA.YawJitterTick = AA.YawJitterTick + 1
                        if AA.YawJitterTick >= math.max(1, Config.YawJitterTicks) then
                            AA.YawJitterTick = 0
                            AA.JitterSide = not AA.JitterSide
                            AA.CurrentJitterAngle = AA.JitterSide and math.rad(Config.YawJitterRange) or -math.rad(Config.YawJitterRange)
                        end

                        AA.YawRandomTick = AA.YawRandomTick + 1
                        if AA.YawRandomTick >= math.max(1, Config.YawRandomTicks) then
                            AA.YawRandomTick = 0
                            AA.CurrentRandomYaw = math.rad(math.random(-180, 180))
                        end

                        AA.CurrentSpinYaw = (AA.CurrentSpinYaw + math.rad(Config.YawSpinSpeed)) % (math.pi * 2)

                        if yawMode == "backwards" then
                            targetYaw = camYaw + math.pi
                        elseif yawMode == "backwards jitter" then
                            targetYaw = camYaw + math.pi + AA.CurrentJitterAngle
                        elseif yawMode == "random" then
                            targetYaw = AA.CurrentRandomYaw
                        elseif yawMode == "spin" then
                            targetYaw = AA.CurrentSpinYaw
                        elseif yawMode == "spin + jitter" or yawMode == "spin+jitter" then
                            targetYaw = AA.CurrentSpinYaw + AA.CurrentJitterAngle
                        end
                    end

                    root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, targetYaw, 0)
                    local _, bodyYaw, _ = root.CFrame:ToOrientation()
                    local relDeg = math.round(math.deg((bodyYaw - camYaw + math.pi) % (math.pi * 2) - math.pi))
                    AA.CurrentActiveYawDeg = relDeg
                end
            end
        else
            AA.CurrentActiveAAMode = Config.AntiAimEnabled and string.upper(tostring(Config.Pitch or "NONE")) or "NONE"
            if root and CurrentCamera then
                local _, camYaw, _ = CurrentCamera.CFrame:ToOrientation()
                local _, bodyYaw, _ = root.CFrame:ToOrientation()
                AA.CurrentActiveYawDeg = math.round(math.deg((bodyYaw - camYaw + math.pi) % (math.pi * 2) - math.pi))
            else
                AA.CurrentActiveYawDeg = 0
            end
            if char then
                local hum = char:FindFirstChild("Humanoid")
                if hum and not hum.AutoRotate then
                    hum.AutoRotate = true
                end
            end
        end

        if Config.FastStrafe and char then
            local hum  = char:FindFirstChildOfClass("Humanoid")
            if root and hum and hum.Health > 0 and hum.MoveDirection.Magnitude > 0 then
                local state = hum:GetState()
                if state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Jumping then
                    local dir = hum.MoveDirection.Unit
                    local currentY = root.AssemblyLinearVelocity.Y
                    local clampedSpeed = math.min(Config.FastStrafeSpeed, 45)
                    root.AssemblyLinearVelocity = Vector3.new(dir.X * clampedSpeed, currentY, dir.Z * clampedSpeed)
                end
            end
        end

        if Config.NoShiftSlowdown and char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 and hum.WalkSpeed < 20 and hum.WalkSpeed > 0 then
                hum.WalkSpeed = 20
            end
        end
    end)
end)()

;(function()
    local ASSET_ID = 77017926307035
    local REAL_ANIM_ID = "rbxassetid://" .. tostring(ASSET_ID)
    task.spawn(function()
        local success, objects = pcall(function()
            return game:GetObjects("rbxassetid://" .. tostring(ASSET_ID))
        end)
        if success and objects and #objects > 0 then
            local obj = objects[1]
            if obj:IsA("Animation") then
                REAL_ANIM_ID = obj.AnimationId
            else
                local anim = obj:FindFirstChildWhichIsA("Animation", true)
                if anim then
                    REAL_ANIM_ID = anim.AnimationId
                end
            end
        end
    end)

    local currentTrack = nil
    local priorityConnection = nil

    local function stopAnimation()
        if priorityConnection then
            priorityConnection:Disconnect()
            priorityConnection = nil
        end
        if currentTrack then
            pcall(function() currentTrack:Stop(0.1) end)
            pcall(function() currentTrack:Destroy() end)
            currentTrack = nil
        end
    end

    local function playAnimation(character)
        stopAnimation()
        if not character then return end

        local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
        if not humanoid then return end

        local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)

        local anim = Instance.new("Animation")
        anim.AnimationId = REAL_ANIM_ID

        local success, track = pcall(function()
            return animator:LoadAnimation(anim)
        end)

        if success and track then
            currentTrack = track
            currentTrack.Priority = Enum.AnimationPriority.Action4
            currentTrack.Looped = true
            currentTrack:Play(0.1, 1, 1)

            priorityConnection = S.RunService.Heartbeat:Connect(function()
                if Config.EmoteGriddy and currentTrack then
                    if currentTrack.Priority ~= Enum.AnimationPriority.Action4 then
                        currentTrack.Priority = Enum.AnimationPriority.Action4
                    end
                    if not currentTrack.IsPlaying then
                        currentTrack:Play(0.1, 1, 1)
                    end
                end
            end)
        end
    end

    function GriddyEmote.SetPlaying(state)
        Config.EmoteGriddy = state == true
        if Config.EmoteGriddy then
            playAnimation(LocalPlayer.Character)
        else
            stopAnimation()
        end
        if UI.griddyToggleUI then
            UI.griddyToggleUI:Set(Config.EmoteGriddy, true)
        end
        if MobileButtons.Sync then
            MobileButtons.Sync("Griddy", Config.EmoteGriddy)
        end
    end

    function GriddyEmote.OnCharacterAdded(newCharacter)
        if Config.EmoteGriddy then
            task.wait(0.5)
            if Config.EmoteGriddy then
                playAnimation(newCharacter)
            end
        end
    end
end)()

local function setupCharListeners(char)
    if not char then return end
    char.ChildAdded:Connect(function(child)
        if child:IsA("Tool") then
            task.defer(function()
                local eff = isThirdPersonEffective()
                if eff ~= State.LastEffectiveTPState then
                    applyEffectiveThirdPerson(eff, false)
                else
                    setHeldItemsTransparency(char, eff and 0 or 1)
                end
            end)
        end
    end)
    char.ChildRemoved:Connect(function(child)
        if child:IsA("Tool") then
            task.defer(function()
                local eff = isThirdPersonEffective()
                if eff ~= State.LastEffectiveTPState then
                    applyEffectiveThirdPerson(eff, false)
                end
            end)
        end
    end)

    local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
    if hum then
        local lastHp = hum.Health
        hum.HealthChanged:Connect(function(newHp)
            local diff = lastHp - newHp
            lastHp = newHp
            if diff > 0.5 and HysteriaHUD.PushLog then
                local attackerName = "enemy"
                local myRoot = char:FindFirstChild("HumanoidRootPart")
                if myRoot then
                    local bestD = math.huge
                    for _, p in ipairs(S.Players:GetPlayers()) do
                        if p ~= LocalPlayer and p.Character and isEnemyCharacter(p.Character, p) then
                            local r = p.Character:FindFirstChild("HumanoidRootPart")
                            if r then
                                local d = (r.Position - myRoot.Position).Magnitude
                                if d < bestD then
                                    bestD = d
                                    attackerName = p.DisplayName or p.Name
                                end
                            end
                        end
                    end
                end
                HysteriaHUD.PushLog("harm", string.format('<font transparency="0.5">Harmed by </font>%s<font transparency="0.5"> in </font>body<font transparency="0.5"> for </font>%d', attackerName, math.floor(diff + 0.5)))
            end
        end)
    end
end

if LocalPlayer.Character then
    setupCharListeners(LocalPlayer.Character)
end

LocalPlayer.CharacterAdded:Connect(function(char)
    setupCharListeners(char)
    if GriddyEmote.OnCharacterAdded then
        task.spawn(GriddyEmote.OnCharacterAdded, char)
    end
    task.wait(0.1)
    local eff = isThirdPersonEffective()
    applyEffectiveThirdPerson(eff, false)

    if State.IsCrouchSlideToggled then
        setCrouchSlideState(false)
    end

    if Config.SelfChamsEnabled then
        task.defer(updateSelfChams)
    end

    if WorldVisuals.ReapplyAll then
        task.defer(WorldVisuals.ReapplyAll)
    end
end)

LocalPlayer:GetAttributeChangedSignal("RoundCountdownActive"):Connect(function()
    if WorldVisuals.ReapplyAll then
        task.defer(WorldVisuals.ReapplyAll)
        task.delay(0.25, WorldVisuals.ReapplyAll)
    end
end)

;(function()
    local dec = (crypt and crypt.base64decode) or base64decode or base64_decode
    local IMG_GLOW = dec and dec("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")

    local lines, glows = {}, {}
    local rot, pos, alpha = 0, nil, 0
    local pi, cos, sin = math.pi, math.cos, math.sin
    local rad = pi / 180

    local function mk(kind, props)
        local ok, o = pcall(Drawing.new, kind)
        if not ok or not o then return nil end
        for k, v in pairs(props) do
            pcall(function() o[k] = v end)
        end
        return o
    end

    local function wipe()
        for _, t in ipairs({lines, glows}) do
            for k, o in pairs(t) do
                pcall(function() o:Destroy() end)
                pcall(function() o:Remove() end)
                t[k] = nil
            end
        end
        pos = nil
    end

    local function build()
        if #lines > 0 then return true end
        if not Drawing or not Drawing.new then return false end
        for i = 1, 4 do
            lines[i * 2 - 1] = mk("Line", {Color = Config.CXColor, Thickness = Config.CXThick, Visible = false, ZIndex = 16, Transparency = 1})
            lines[i * 2]     = mk("Line", {Color = Config.CXOutlineColor, Thickness = Config.CXThick + 2, Visible = false, ZIndex = 15, Transparency = 1})
            if IMG_GLOW then
                glows[i] = mk("Image", {Data = IMG_GLOW, Color = Config.CXGlowColor, Visible = false, ZIndex = 14, Transparency = 0, Size = Vector2.new(40, 40)})
            end
        end
        return true
    end

    local function aimFrame()
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        local m = pg and pg:FindFirstChild("MainGui")
        local g = m and m:FindFirstChild("Gameplay")
        local mid = g and g:FindFirstChild("Middle")
        return mid and mid:FindFirstChild("Crosshair")
    end

    function CustomCrosshair.Update(dt)
        local f = aimFrame()
        if f then
            if Config.CXSpinGame then
                local sp = 1 * ((101 - Config.CXSpinSpeed) / 100)
                local t = (os.clock() % sp) / sp
                f.Rotation = Config.CXSpinType == "ease" and (t * t * (3 - 2 * t)) * 360 or t * 360
            elseif f.Rotation ~= 0 then
                f.Rotation = 0
            end
        end

        if not Config.CXEnabled then
            if #lines > 0 then wipe() end
            return
        end

        if not build() then return end

        local hasDeagle = isDeagleEquipped()
        local want = hasDeagle and 1 or 0
        alpha = alpha + (want - alpha) * math.clamp((dt or 0.016) * (Config.CXFade and 10 or 40), 0, 1)

        if alpha < 0.02 then
            for _, t in ipairs({lines, glows}) do
                for _, o in pairs(t) do o.Visible = false end
            end
            return
        end

        local np = S.UserInputService:GetMouseLocation()
        if Config.CXFollow and CurrentCamera then
            local tgt = (State.LastShotTarget and (os.clock() - State.LastShotTimestamp) < 0.3) and State.LastShotTarget or getBestTarget()
            if tgt and tgt.Character and tgt.Character.Parent then
                local tp = tgt.Character:FindFirstChild("UpperTorso") or tgt.Part
                if tp then
                    local sp2, on2 = CurrentCamera:WorldToViewportPoint(tp.Position)
                    if on2 and sp2.Z > 0 then
                        np = Vector2.new(sp2.X, sp2.Y)
                    end
                end
            end
        end

        if not pos then pos = np end
        pos = pos + (np - pos) * math.clamp((dt or 0.016) * 16, 0, 1)
        local px, py = pos.X, pos.Y
        local t = os.clock()
        local sp = Config.CXSpeed
        local gap, len = Config.CXGap, Config.CXLen
        local eff, osc = 0, 0
        if Config.CXRot > 0 then eff = Config.CXRot end

        local a = Config.CXAnim
        if a == "ripple" then
            gap = gap + sin(t * (10 * sp)) * 2
            len = len + sin(t * (10 * sp) + pi / 2) * 2
            if Config.CXRot > 0 then osc = sin(t * (15 * sp)) * 5 end
        elseif a == "expand" then
            local f2 = (sin(t * (8 * sp)) + 1) / 2
            len = len + 20 * f2
            gap = gap + 10 * f2
            if Config.CXRot > 0 then eff = eff + 300 * f2 * sp end
        elseif a == "glitch" then
            gap = gap + sin(t * (50 * sp)) * 5
            len = len + cos(t * (50 * sp)) * 5
            if Config.CXRot > 0 then osc = sin(t * (70 * sp)) * 30 end
        elseif a == "spiral" then
            if Config.CXRot > 0 then eff = eff + 15 * sp end
            gap = gap + sin(t * (3 * sp)) * 5
            len = len + 10 * ((sin((rot + (dt or 0.016) * eff) * rad * 4) + 1) / 2)
        end

        if Config.CXRot == 0 then rot = 0 end
        rot = (rot + (dt or 0.016) * eff) % 360
        local r = (rot + osc) * rad
        local pulse = Config.CXPulse and (0.7 + 0.3 * sin(t * 3)) or 1

        for i = 1, 4 do
            local ang = (i - 1) * pi / 2 + r
            local c, s = cos(ang), sin(ang)
            local l, o, g = lines[i * 2 - 1], lines[i * 2], glows[i]
            if l then
                l.Color = Config.CXColor
                l.Thickness = Config.CXThick
                l.Transparency = alpha
                l.From = Vector2.new(px + gap * c, py + gap * s)
                l.To = Vector2.new(px + (gap + len) * c, py + (gap + len) * s)
                l.Visible = true
            end
            if o then
                o.Color = Config.CXOutlineColor
                o.Thickness = Config.CXThick + 2
                o.Transparency = alpha
                o.From = Vector2.new(px + (gap - 1) * c, py + (gap - 1) * s)
                o.To = Vector2.new(px + (gap + len + 1) * c, py + (gap + len + 1) * s)
                o.Visible = Config.CXOutline
            end
            if g then
                local sz = Config.CXGlowSize * (0.6 + len / 20)
                local mid = gap + len / 2
                g.Color = Config.CXGlowColor
                g.Size = Vector2.new(sz, sz)
                g.Position = Vector2.new(px + mid * c - sz / 2, py + mid * s - sz / 2)
                g.Transparency = Config.CXGlowAlpha * alpha * pulse
                g.Visible = Config.CXGlow
            end
        end
    end
end)()

;(function()
    local ambienceCover = 0
    local ambienceReach = 150
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.RespectCanCollide = true
    local lastF = 0

    local function refilter()
        local l = {}
        local cam = S.Workspace.CurrentCamera
        if cam then l[#l + 1] = cam end
        for _, n in ipairs({"Characters", "Debris"}) do
            local o = S.Workspace:FindFirstChild(n)
            if o then l[#l + 1] = o end
        end
        local map = S.Workspace:FindFirstChild("Map")
        if map then
            for _, n in ipairs({"Barriers", "DeathBarriers", "Zones", "Cameras", "ReplicationFocus", "Ambience", "Reference", "EndScreen"}) do
                local o = map:FindFirstChild(n)
                if o then l[#l + 1] = o end
            end
        end
        rp.FilterDescendantsInstances = l
    end

    local function isRoofOpen(pos)
        if not Config.AmbienceEnabled then return true end
        local from = pos
        for _ = 1, 3 do
            local r = S.Workspace:Raycast(from, Vector3.new(0, ambienceReach, 0), rp)
            if not r then return true end
            if r.Instance.Transparency < 0.95 then return false end
            from = r.Position + Vector3.new(0, 0.1, 0)
        end
        return true
    end

    local function getAmbienceFactor()
        return Config.AmbienceEnabled and (ambienceCover * Config.AmbienceMuffle / 100) or 0
    end

    local function muffleSound(snd, eq, vol)
        local f = getAmbienceFactor()
        snd.Volume = vol * (1 - 0.65 * f)
        eq.LowGain = 0
        eq.MidGain = -12 * f
        eq.HighGain = -50 * f
    end

    local offs = {Vector3.zero}
    for i = 0, 7 do
        offs[#offs + 1] = Vector3.new(math.cos(i * math.pi / 4), 0, math.sin(i * math.pi / 4)) * 8
    end
    local ambAcc = 0

    local SID = "rbxassetid://134610290663725"
    local URL = "https://github.com/whoisthisxor/assets/raw/refs/heads/main/"
    local FILES = {"bs_thunder1.mp3", "bs_thunder2.mp3"}
    local rnd = Random.new()
    local activeBolts = {}
    local boltFolder = Instance.new("Folder")
    boltFolder.Name = "EssnceLightningFolder"
    boltFolder.Parent = S.Workspace

    task.spawn(function()
        for i, f in ipairs(FILES) do
            pcall(function()
                if isfile and writefile and not isfile(f) then
                    local d = game:HttpGet(URL .. i .. ".mp3")
                    if type(d) == "string" and #d > 2000 then
                        writefile(f, d)
                    end
                end
            end)
        end
    end)

    local function jag(a, b, iters, rough)
        local pts = {a, b}
        local off = (b - a).Magnitude * rough
        for _ = 1, iters do
            local n = {}
            for i = 1, #pts - 1 do
                local m = (pts[i] + pts[i + 1]) / 2 + Vector3.new(rnd:NextNumber(-1, 1), rnd:NextNumber(-0.25, 0.25), rnd:NextNumber(-1, 1)) * off
                n[#n + 1] = pts[i]
                n[#n + 1] = m
            end
            n[#n + 1] = pts[#pts]
            pts = n
            off = off * 0.52
        end
        return pts
    end

    local function seg(p, q, w, col)
        local len = (q - p).Magnitude
        if len < 0.01 then return nil end
        local s = Instance.new("Part")
        s.Anchored = true
        s.CanCollide = false
        s.CanQuery = false
        s.CanTouch = false
        s.CastShadow = false
        s.Material = Enum.Material.Neon
        s.Color = col
        s.Size = Vector3.new(w, w, len)
        s.CFrame = CFrame.lookAt(p, q) * CFrame.new(0, 0, -len / 2)
        s.Parent = boltFolder
        return s
    end

    local function buildBolt(pts, w, list, fade, core, glow, coreBase, glowBase)
        for i = 1, #pts - 1 do
            local k = fade and (1 - (i - 1) / (#pts - 1) * 0.7) or 1
            local c = seg(pts[i], pts[i + 1], w * k, core)
            local g = seg(pts[i], pts[i + 1], w * k * (glowBase and 3.5 or 5), glow)
            if c then list[#list + 1] = {p = c, base = coreBase or 0} end
            if g then list[#list + 1] = {p = g, base = glowBase or 0.72} end
        end
    end

    local function playThunder(forceSound)
        if not Config.LightningSound and not forceSound then return end
        local pool = {SID}
        for _, f in ipairs(FILES) do
            local ok, a = pcall(function() return isfile and getcustomasset and isfile(f) and getcustomasset(f) or nil end)
            if ok and a then pool[#pool + 1] = a end
        end
        local sd = Instance.new("Sound")
        sd.SoundId = pool[rnd:NextInteger(1, #pool)]
        local eq = Instance.new("EqualizerSoundEffect")
        eq.Parent = sd
        pcall(function() muffleSound(sd, eq, Config.LightningVol / 100) end)
        sd.Parent = boltFolder
        sd:Play()
        task.delay(12, function() pcall(function() sd:Destroy() end) end)
    end

    function WeatherSystem.Strike(pos, exact, col, isKillEffect)
        local c = S.Workspace.CurrentCamera
        if not c then return end
        col = col or Config.LightningColor
        local glow = col
        local core = isKillEffect and col:Lerp(Color3.new(1, 1, 1), 0.25) or col:Lerp(Color3.new(1, 1, 1), 0.75)
        local ground
        if exact and pos then
            ground = pos - Vector3.new(0, 2.5, 0)
        else
            if not pos then
                local look = c.CFrame.LookVector
                local fwd = Vector3.new(look.X, 0, look.Z)
                fwd = fwd.Magnitude > 0.01 and fwd.Unit or Vector3.new(0, 0, -1)
                pos = c.CFrame.Position + (CFrame.Angles(0, rnd:NextNumber(-0.6, 0.6), 0) * fwd) * rnd:NextNumber(math.min(120, Config.LightningDist), Config.LightningDist)
            end
            local hitRP = RaycastParams.new()
            hitRP.FilterType = Enum.RaycastFilterType.Exclude
            hitRP.FilterDescendantsInstances = {boltFolder}
            local hit = S.Workspace:Raycast(pos + Vector3.new(0, 600, 0), Vector3.new(0, -1500, 0), hitRP)
            ground = hit and hit.Position or pos - Vector3.new(0, 30, 0)
        end

        local top
        local w
        local coreBase
        local glowBase
        if isKillEffect then
            top = ground + Vector3.new(rnd:NextNumber(-14, 14), 85 + rnd:NextNumber(0, 25), rnd:NextNumber(-14, 14))
            w = math.clamp((Config.LightningThick / 10) * 0.35, 0.14, 0.35)
            coreBase = 0.28
            glowBase = 0.86
        else
            top = ground + Vector3.new(rnd:NextNumber(-60, 60), 320 + rnd:NextNumber(0, 120), rnd:NextNumber(-60, 60))
            w = Config.LightningThick / 10
            coreBase = 0
            glowBase = 0.72
        end

        local list = {}
        local main = jag(top, ground, isKillEffect and 5 or 6, 0.14)
        buildBolt(main, w, list, false, core, glow, coreBase, glowBase)
        if Config.LightningBranches then
            for i = 8, #main - 4 do
                if rnd:NextNumber() < 0.05 then
                    local s = main[i]
                    local d = Vector3.new(rnd:NextNumber(-1, 1), -rnd:NextNumber(0.4, 1), rnd:NextNumber(-1, 1)).Unit
                    local branchLen = isKillEffect and rnd:NextNumber(8, 24) or rnd:NextNumber(25, 90)
                    buildBolt(jag(s, s + d * branchLen, 4, 0.18), w * 0.45, list, true, core, glow, coreBase, glowBase)
                end
            end
        end

        local lt = Instance.new("Part")
        lt.Anchored = true
        lt.CanCollide = false
        lt.CanQuery = false
        lt.CanTouch = false
        lt.Transparency = 1
        lt.Size = Vector3.one
        lt.Position = ground + Vector3.new(0, isKillEffect and 8 or 25, 0)
        lt.Parent = boltFolder

        local pl = Instance.new("PointLight")
        pl.Color = glow
        pl.Range = isKillEffect and 22 or 60
        pl.Brightness = 0
        pl.Shadows = false
        pl.Parent = lt

        local cc
        if Config.LightningFlash and not isKillEffect then
            cc = Instance.new("ColorCorrectionEffect")
            cc.Brightness = 0
            cc.Parent = S.Lighting
        end

        playThunder(isKillEffect)
        local fk = 1 - 0.8 * getAmbienceFactor()
        activeBolts[{list = list, lt = lt, pl = pl, cc = cc, t0 = os.clock(), fk = fk, lightMult = isKillEffect and 4 or 18}] = true
    end

    local function boltIntensity(t)
        if t < 0.07 then return 1 end
        if t < 0.12 then return 0.2 end
        if t < 0.2 then return 1 end
        if t < 0.26 then return 0.35 end
        if t < 0.34 then return 0.85 end
        return math.max(0, 0.8 * math.exp(-(t - 0.34) * 7))
    end

    local function cleanBolt(rec)
        for _, e in ipairs(rec.list) do pcall(function() e.p:Destroy() end) end
        pcall(function() rec.lt:Destroy() end)
        if rec.cc then pcall(function() rec.cc:Destroy() end) end
        activeBolts[rec] = nil
    end

    local RAIN_TYPES = {
        rain = {
            Speed = NumberRange.new(60, 60),
            LockedToPart = true,
            Rate = 600,
            Texture = "rbxassetid://1822883048",
            EmissionDirection = Enum.NormalId.Bottom,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.25, 0.784),
                NumberSequenceKeypoint.new(0.75, 0.784),
                NumberSequenceKeypoint.new(1, 1)
            }),
            Lifetime = NumberRange.new(0.8, 0.8),
            LightEmission = 0.05,
            LightInfluence = 0.9,
            Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
            Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 10), NumberSequenceKeypoint.new(1, 10)}),
        },
        ["light rain"] = {
            LockedToPart = true,
            Rate = 500,
            Squash = NumberSequence.new({NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(1, 3)}),
            LightInfluence = 0.3,
            Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0)}),
            Texture = "rbxasset://textures/particles/sparkles_main.dds",
            Speed = NumberRange.new(30, 50),
            Lifetime = NumberRange.new(9, 9),
            LightEmission = 0.5,
            Brightness = 2,
            EmissionDirection = Enum.NormalId.Bottom,
            Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
            Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 0.2)}),
        },
    }

    local CELL, N = 20, 4
    local AREA = 40 * 85
    local cells, rainSnd, rainEq
    local curType, curCol, curRate
    local rainAcc = 0

    local function killRain()
        if cells then
            for _, c in ipairs(cells) do pcall(function() c.part:Destroy() end) end
        end
        if rainSnd then pcall(function() rainSnd:Destroy() end) end
        cells, rainSnd, rainEq, curType, curCol, curRate = nil, nil, nil, nil, nil, nil
    end

    local function makeRain()
        cells = {}
        for ix = 1, N do
            for iz = 1, N do
                local part = Instance.new("Part")
                part.Name = ""
                part.Size = Vector3.new(CELL, 2, CELL)
                part.Anchored = true
                part.CanCollide = false
                part.CanQuery = false
                part.CanTouch = false
                part.Massless = true
                part.CastShadow = false
                part.Transparency = 1
                part.Parent = S.Workspace
                cells[#cells + 1] = {part = part, off = Vector3.new((ix - (N + 1) / 2) * CELL, 20, (iz - (N + 1) / 2) * CELL), open = true}
            end
        end
        curType = nil
    end

    local function setupEmitters()
        local tp = RAIN_TYPES[Config.RainType] or RAIN_TYPES.rain
        for _, c in ipairs(cells) do
            if c.em then pcall(function() c.em:Destroy() end) end
            local em = Instance.new("ParticleEmitter")
            for k, v in pairs(tp) do pcall(function() em[k] = v end) end
            em.Color = ColorSequence.new(Config.RainColor)
            em.Rate = tp.Rate * Config.RainRate / 100 * (CELL * CELL) / AREA
            em.Enabled = c.open
            em.Parent = c.part
            c.em = em
        end
        curType, curCol, curRate = Config.RainType, Config.RainColor, Config.RainRate
    end

    local nextStrikeAt = os.clock() + 2
    function WeatherSystem.Heartbeat()
        if Config.LightningEnabled and os.clock() >= nextStrikeAt then
            local lo = math.min(Config.LightningMin, Config.LightningMax)
            local hi = math.max(Config.LightningMin, Config.LightningMax)
            nextStrikeAt = os.clock() + rnd:NextNumber(lo, hi)
            pcall(WeatherSystem.Strike)
        end
    end

    function WeatherSystem.Update(dt)
        local cam = S.Workspace.CurrentCamera
        if not cam then return end

        ambAcc = ambAcc + (dt or 0.016)
        if ambAcc >= 0.1 then
            local step = ambAcc
            ambAcc = 0
            local now = os.clock()
            if now - lastF > 1 then
                lastF = now
                refilter()
            end
            local target = 0
            if Config.AmbienceEnabled then
                local blocked = 0
                local cp = cam.CFrame.Position
                for _, o in ipairs(offs) do
                    if not isRoofOpen(cp + o) then blocked = blocked + 1 end
                end
                target = blocked / #offs
            end
            ambienceCover = ambienceCover + (target - ambienceCover) * math.clamp(step * 2.5, 0, 1)
        end

        for rec in pairs(activeBolts) do
            local t = os.clock() - rec.t0
            local a = boltIntensity(t)
            if t > 1.2 or (a <= 0.01 and t > 0.5) then
                cleanBolt(rec)
            else
                for _, e in ipairs(rec.list) do
                    e.p.Transparency = 1 - a * (1 - e.base)
                end
                rec.pl.Brightness = a * (rec.lightMult or 18)
                if rec.cc then
                    rec.cc.Brightness = a * 0.22 * rec.fk
                end
            end
        end

        if not Config.RainEnabled then
            if cells or rainSnd then killRain() end
            return
        end

        if not cells or not cells[1].part.Parent then
            if cells then killRain() end
            makeRain()
        end

        local cp = cam.CFrame.Position
        for _, c in ipairs(cells) do
            c.part.CFrame = CFrame.new(cp + c.off)
        end

        if curType ~= Config.RainType then setupEmitters() end
        if curCol ~= Config.RainColor then
            for _, c in ipairs(cells) do c.em.Color = ColorSequence.new(Config.RainColor) end
            curCol = Config.RainColor
        end
        if curRate ~= Config.RainRate then
            local tp = RAIN_TYPES[Config.RainType] or RAIN_TYPES.rain
            for _, c in ipairs(cells) do c.em.Rate = tp.Rate * Config.RainRate / 100 * (CELL * CELL) / AREA end
            curRate = Config.RainRate
        end

        rainAcc = rainAcc + (dt or 0.016)
        if rainAcc >= 0.1 then
            rainAcc = 0
            for _, c in ipairs(cells) do
                local o = isRoofOpen(Vector3.new(cp.X + c.off.X, cp.Y, cp.Z + c.off.Z))
                if o ~= c.open then
                    c.open = o
                    c.em.Enabled = o
                end
            end
        end

        if Config.RainSound then
            if not rainSnd or not rainSnd.Parent then
                rainSnd = Instance.new("Sound")
                rainSnd.SoundId = "rbxassetid://9064263922"
                rainSnd.Looped = true
                rainEq = Instance.new("EqualizerSoundEffect")
                rainEq.Parent = rainSnd
                rainSnd.Parent = S.SoundService
                rainSnd:Play()
            end
            muffleSound(rainSnd, rainEq, Config.RainVol / 100)
        elseif rainSnd then
            pcall(function() rainSnd:Destroy() end)
            rainSnd, rainEq = nil, nil
        end
    end
end)()

;(function()
    local Lighting = S.Lighting
    local defaultLighting = {
        Brightness = Lighting.Brightness,
        ClockTime = Lighting.ClockTime,
        GlobalShadows = Lighting.GlobalShadows,
        OutdoorAmbient = Lighting.OutdoorAmbient,
        Ambient = Lighting.Ambient,
        FogStart = Lighting.FogStart,
        FogEnd = Lighting.FogEnd,
        FogColor = Lighting.FogColor,
        ExposureCompensation = Lighting.ExposureCompensation
    }

    local DefaultSky = Lighting:FindFirstChildOfClass("Sky")
    local DefaultSkySettings = {}
    if DefaultSky then
        DefaultSkySettings.SkyboxBk = DefaultSky.SkyboxBk
        DefaultSkySettings.SkyboxDn = DefaultSky.SkyboxDn
        DefaultSkySettings.SkyboxFt = DefaultSky.SkyboxFt
        DefaultSkySettings.SkyboxLf = DefaultSky.SkyboxLf
        DefaultSkySettings.SkyboxRt = DefaultSky.SkyboxRt
        DefaultSkySettings.SkyboxUp = DefaultSky.SkyboxUp
        DefaultSkySettings.SunTextureId = DefaultSky.SunTextureId
        DefaultSkySettings.MoonTextureId = DefaultSky.MoonTextureId
        DefaultSkySettings.CelestialBodiesShown = DefaultSky.CelestialBodiesShown
    end

    local SkyboxAssets = {
        ["Black Storm"] = {
            Bk = "rbxassetid://15502511288", Dn = "rbxassetid://15502508460",
            Ft = "rbxassetid://15502510289", Lf = "rbxassetid://15502507918",
            Rt = "rbxassetid://15502509398", Up = "rbxassetid://15502511911"
        },
        ["HD"] = {
            Bk = "http://www.roblox.com/asset/?id=16553658937", Dn = "http://www.roblox.com/asset/?id=16553660713",
            Ft = "http://www.roblox.com/asset/?id=16553662144", Lf = "http://www.roblox.com/asset/?id=16553664042",
            Rt = "http://www.roblox.com/asset/?id=16553665766", Up = "http://www.roblox.com/asset/?id=16553667750"
        },
        ["Snow"] = {
            Bk = "http://www.roblox.com/asset/?id=155657655", Dn = "http://www.roblox.com/asset/?id=155674246",
            Ft = "http://www.roblox.com/asset/?id=155657609", Lf = "http://www.roblox.com/asset/?id=155657671",
            Rt = "http://www.roblox.com/asset/?id=155657619", Up = "http://www.roblox.com/asset/?id=155674931"
        },
        ["Blue Space"] = {
            Bk = "rbxassetid://15536110634", Dn = "rbxassetid://15536112543",
            Ft = "rbxassetid://15536116141", Lf = "rbxassetid://15536114370",
            Rt = "rbxassetid://15536118762", Up = "rbxassetid://15536117282"
        },
        ["Realistic"] = {
            Bk = "rbxassetid://653719502", Dn = "rbxassetid://653718790",
            Ft = "rbxassetid://653719067", Lf = "rbxassetid://653719190",
            Rt = "rbxassetid://653718931", Up = "rbxassetid://653719321"
        },
        ["Stormy"] = {
            Bk = "http://www.roblox.com/asset/?id=18703245834", Dn = "http://www.roblox.com/asset/?id=18703243349",
            Ft = "http://www.roblox.com/asset/?id=18703240532", Lf = "http://www.roblox.com/asset/?id=18703237556",
            Rt = "http://www.roblox.com/asset/?id=18703235430", Up = "http://www.roblox.com/asset/?id=18703232671"
        },
        ["Pink"] = {
            Bk = "rbxassetid://12216109205", Dn = "rbxassetid://12216109875",
            Ft = "rbxassetid://12216109489", Lf = "rbxassetid://12216110170",
            Rt = "rbxassetid://12216110471", Up = "rbxassetid://12216108877"
        },
        ["Sunset"] = {
            Bk = "rbxassetid://600830446", Dn = "rbxassetid://600831635",
            Ft = "rbxassetid://600832720", Lf = "rbxassetid://600886090",
            Rt = "rbxassetid://600833862", Up = "rbxassetid://600835177"
        },
        ["Arctic"] = {
            Bk = "http://www.roblox.com/asset/?id=225469390", Dn = "http://www.roblox.com/asset/?id=225469395",
            Ft = "http://www.roblox.com/asset/?id=225469403", Lf = "http://www.roblox.com/asset/?id=225469450",
            Rt = "http://www.roblox.com/asset/?id=225469471", Up = "http://www.roblox.com/asset/?id=225469481"
        },
        ["Space"] = {
            Bk = "http://www.roblox.com/asset/?id=166509999", Dn = "http://www.roblox.com/asset/?id=166510057",
            Ft = "http://www.roblox.com/asset/?id=166510116", Lf = "http://www.roblox.com/asset/?id=166510092",
            Rt = "http://www.roblox.com/asset/?id=166510131", Up = "http://www.roblox.com/asset/?id=166510114"
        },
        ["Roblox Default"] = {
            Bk = "rbxasset://textures/sky/sky512_bk.tex", Dn = "rbxasset://textures/sky/sky512_dn.tex",
            Ft = "rbxasset://textures/sky/sky512_ft.tex", Lf = "rbxasset://textures/sky/sky512_lf.tex",
            Rt = "rbxasset://textures/sky/sky512_rt.tex", Up = "rbxasset://textures/sky/sky512_up.tex"
        },
        ["Red Night"] = {
            Bk = "http://www.roblox.com/asset/?id=401664839", Dn = "http://www.roblox.com/asset/?id=401664862",
            Ft = "http://www.roblox.com/asset/?id=401664960", Lf = "http://www.roblox.com/asset/?id=401664881",
            Rt = "http://www.roblox.com/asset/?id=401664901", Up = "http://www.roblox.com/asset/?id=401664936"
        },
        ["Deep Space 1"] = {
            Bk = "http://www.roblox.com/asset/?id=149397692", Dn = "http://www.roblox.com/asset/?id=149397686",
            Ft = "http://www.roblox.com/asset/?id=149397697", Lf = "http://www.roblox.com/asset/?id=149397684",
            Rt = "http://www.roblox.com/asset/?id=149397688", Up = "http://www.roblox.com/asset/?id=149397702"
        },
        ["Pink Skies"] = {
            Bk = "http://www.roblox.com/asset/?id=151165214", Dn = "http://www.roblox.com/asset/?id=151165197",
            Ft = "http://www.roblox.com/asset/?id=151165224", Lf = "http://www.roblox.com/asset/?id=151165191",
            Rt = "http://www.roblox.com/asset/?id=151165206", Up = "http://www.roblox.com/asset/?id=151165227"
        },
        ["Purple Sunset"] = {
            Bk = "rbxassetid://264908339", Dn = "rbxassetid://264907909",
            Ft = "rbxassetid://264909420", Lf = "rbxassetid://264909758",
            Rt = "rbxassetid://264908886", Up = "rbxassetid://264907379"
        },
        ["Blue Night"] = {
            Bk = "http://www.roblox.com/asset/?id=12064107", Dn = "http://www.roblox.com/asset/?id=12064152",
            Ft = "http://www.roblox.com/asset/?id=12064121", Lf = "http://www.roblox.com/asset/?id=12063984",
            Rt = "http://www.roblox.com/asset/?id=12064115", Up = "http://www.roblox.com/asset/?id=12064131"
        },
        ["Blossom Daylight"] = {
            Bk = "http://www.roblox.com/asset/?id=271042516", Dn = "http://www.roblox.com/asset/?id=271077243",
            Ft = "http://www.roblox.com/asset/?id=271042556", Lf = "http://www.roblox.com/asset/?id=271042310",
            Rt = "http://www.roblox.com/asset/?id=271042467", Up = "http://www.roblox.com/asset/?id=271077958"
        },
        ["Blue Nebula"] = {
            Bk = "http://www.roblox.com/asset?id=135207744", Dn = "http://www.roblox.com/asset?id=135207662",
            Ft = "http://www.roblox.com/asset?id=135207770", Lf = "http://www.roblox.com/asset?id=135207615",
            Rt = "http://www.roblox.com/asset?id=135207695", Up = "http://www.roblox.com/asset?id=135207794"
        },
        ["Blue Planet"] = {
            Bk = "rbxassetid://218955819", Dn = "rbxassetid://218953419",
            Ft = "rbxassetid://218954524", Lf = "rbxassetid://218958493",
            Rt = "rbxassetid://218957134", Up = "rbxassetid://218950090"
        },
        ["Deep Space 2"] = {
            Bk = "http://www.roblox.com/asset/?id=159248188", Dn = "http://www.roblox.com/asset/?id=159248183",
            Ft = "http://www.roblox.com/asset/?id=159248187", Lf = "http://www.roblox.com/asset/?id=159248173",
            Rt = "http://www.roblox.com/asset/?id=159248192", Up = "http://www.roblox.com/asset/?id=159248176"
        },
        ["Summer"] = {
            Bk = "rbxassetid://16648590964", Dn = "rbxassetid://16648617436",
            Ft = "rbxassetid://16648595424", Lf = "rbxassetid://16648566370",
            Rt = "rbxassetid://16648577071", Up = "rbxassetid://16648598180"
        },
        ["Galaxy"] = {
            Bk = "rbxassetid://15983968922", Dn = "rbxassetid://15983966825",
            Ft = "rbxassetid://15983965025", Lf = "rbxassetid://15983967420",
            Rt = "rbxassetid://15983966246", Up = "rbxassetid://15983964246"
        },
        ["Stylized"] = {
            Bk = "rbxassetid://18351376859", Dn = "rbxassetid://18351374919",
            Ft = "rbxassetid://18351376800", Lf = "rbxassetid://18351376469",
            Rt = "rbxassetid://18351376457", Up = "rbxassetid://18351377189"
        },
        ["Minecraft"] = {
            Bk = "rbxassetid://8735166756", Dn = "http://www.roblox.com/asset/?id=8735166707",
            Ft = "http://www.roblox.com/asset/?id=8735231668", Lf = "http://www.roblox.com/asset/?id=8735166755",
            Rt = "http://www.roblox.com/asset/?id=8735166751", Up = "http://www.roblox.com/asset/?id=8735166729"
        },
        ["Cloudy Rain"] = {
            Bk = "http://www.roblox.com/asset/?id=4498828382", Dn = "http://www.roblox.com/asset/?id=4498828812",
            Ft = "http://www.roblox.com/asset/?id=4498829917", Lf = "http://www.roblox.com/asset/?id=4498830911",
            Rt = "http://www.roblox.com/asset/?id=4498830417", Up = "http://www.roblox.com/asset/?id=4498831746"
        },
        ["Black Cloudy Rain"] = {
            Bk = "http://www.roblox.com/asset/?id=149679669", Dn = "http://www.roblox.com/asset/?id=149681979",
            Ft = "http://www.roblox.com/asset/?id=149679690", Lf = "http://www.roblox.com/asset/?id=149679709",
            Rt = "http://www.roblox.com/asset/?id=149679722", Up = "http://www.roblox.com/asset/?id=149680199"
        }
    }

    WorldVisuals.SkyboxList = {}
    for k in pairs(SkyboxAssets) do
        table.insert(WorldVisuals.SkyboxList, k)
    end
    table.sort(WorldVisuals.SkyboxList)

    local function syncSkyCelestialBodies(sky)
        if not sky then return end
        if Config.SkyboxEnabled or Config.GlossyWorldEnabled then
            sky.CelestialBodiesShown = false
            sky.SunTextureId = ""
            sky.MoonTextureId = ""
        else
            sky.CelestialBodiesShown = DefaultSkySettings.CelestialBodiesShown ~= nil and DefaultSkySettings.CelestialBodiesShown or true
            if DefaultSkySettings.SunTextureId then sky.SunTextureId = DefaultSkySettings.SunTextureId end
            if DefaultSkySettings.MoonTextureId then sky.MoonTextureId = DefaultSkySettings.MoonTextureId end
        end
    end

    function WorldVisuals.ApplySkybox(name)
        local sb = SkyboxAssets[name]
        if not sb then return end
        local assets = {sb.Bk, sb.Dn, sb.Ft, sb.Lf, sb.Rt, sb.Up}
        task.spawn(function() pcall(function() S.ContentProvider:PreloadAsync(assets) end) end)

        local sky = Lighting:FindFirstChildOfClass("Sky")
        if not sky then
            sky = Instance.new("Sky")
            sky.Name = "Sky"
            sky.Parent = Lighting
        end
        sky.SkyboxBk = sb.Bk
        sky.SkyboxDn = sb.Dn
        sky.SkyboxFt = sb.Ft
        sky.SkyboxLf = sb.Lf
        sky.SkyboxRt = sb.Rt
        sky.SkyboxUp = sb.Up
        syncSkyCelestialBodies(sky)
    end

    function WorldVisuals.RestoreSkybox()
        local sky = Lighting:FindFirstChildOfClass("Sky")
        if sky and DefaultSkySettings.SkyboxBk then
            sky.SkyboxBk = DefaultSkySettings.SkyboxBk
            sky.SkyboxDn = DefaultSkySettings.SkyboxDn
            sky.SkyboxFt = DefaultSkySettings.SkyboxFt
            sky.SkyboxLf = DefaultSkySettings.SkyboxLf
            sky.SkyboxRt = DefaultSkySettings.SkyboxRt
            sky.SkyboxUp = DefaultSkySettings.SkyboxUp
            syncSkyCelestialBodies(sky)
        elseif sky then
            sky:Destroy()
        end
    end

    function WorldVisuals.RestoreLighting()
        Lighting.ClockTime = defaultLighting.ClockTime
        Lighting.Brightness = defaultLighting.Brightness
        Lighting.GlobalShadows = defaultLighting.GlobalShadows
        Lighting.OutdoorAmbient = defaultLighting.OutdoorAmbient
        Lighting.Ambient = defaultLighting.Ambient
        Lighting.ExposureCompensation = defaultLighting.ExposureCompensation or 0
    end

    local customBloom = nil
    function WorldVisuals.UpdateBloom()
        if not Config.BloomEnabled then
            if customBloom then customBloom:Destroy(); customBloom = nil end
            return
        end
        if not customBloom or not customBloom.Parent then
            customBloom = Lighting:FindFirstChild("CustomWorldBloom") or Instance.new("BloomEffect")
            customBloom.Name = "CustomWorldBloom"
            customBloom.Parent = Lighting
        end
        customBloom.Intensity = Config.BloomIntensity
        customBloom.Size = Config.BloomSize
        customBloom.Threshold = Config.BloomThreshold
    end

    local colorCorrection = nil
    function WorldVisuals.UpdateColorCorrection()
        if not Config.WorldColorEnabled then
            if colorCorrection then colorCorrection:Destroy(); colorCorrection = nil end
            return
        end
        if not colorCorrection or not colorCorrection.Parent then
            colorCorrection = Lighting:FindFirstChild("AncientWorldColorCorrection") or Instance.new("ColorCorrectionEffect")
            colorCorrection.Name = "AncientWorldColorCorrection"
            colorCorrection.Parent = Lighting
        end
        colorCorrection.TintColor = Config.WorldTintColor
        colorCorrection.Brightness = Config.WorldBrightness
        colorCorrection.Contrast = Config.WorldContrast
        colorCorrection.Saturation = Config.WorldSaturation
    end

    local originalGlossState = setmetatable({}, {__mode = "k"})
    local glossyBloom, glossyCC, glossySunRays = nil, nil, nil

    local function applyGlossToPart(part)
        if not part:IsA("BasePart") or part.Name == "HumanoidRootPart" or part.Name == "CustomWorldParticlesPart" then
            return
        end
        if not originalGlossState[part] then
            originalGlossState[part] = {
                Reflectance = part.Reflectance,
                Material = part.Material,
            }
        end
        local intensity = math.clamp((Config.GlossyIntensity or 60) / 100, 0.05, 1)
        local targetRefl = math.clamp(0.15 + intensity * 0.65, 0.15, 0.85)
        if math.abs(part.Reflectance - targetRefl) > 0.01 then
            part.Reflectance = targetRefl
        end
        if part.Material == Enum.Material.Plastic or part.Material == Enum.Material.Concrete or part.Material == Enum.Material.Slate then
            part.Material = Enum.Material.SmoothPlastic
        end
    end

    function WorldVisuals.UpdateGlossyWorld()
        local sky = Lighting:FindFirstChildOfClass("Sky")
        if not Config.GlossyWorldEnabled then
            if glossyBloom then glossyBloom:Destroy(); glossyBloom = nil end
            if glossyCC then glossyCC:Destroy(); glossyCC = nil end
            if glossySunRays then glossySunRays:Destroy(); glossySunRays = nil end
            syncSkyCelestialBodies(sky)

            for part, orig in pairs(originalGlossState) do
                if part and part.Parent and orig then
                    pcall(function()
                        part.Reflectance = orig.Reflectance
                        part.Material = orig.Material
                    end)
                end
            end
            table.clear(originalGlossState)
            updateAllVMChams()
            return
        end

        local intensity = math.clamp((Config.GlossyIntensity or 60) / 100, 0.05, 1)

        if not glossyBloom or not glossyBloom.Parent then
            glossyBloom = Lighting:FindFirstChild("EssnceGlossyBloom") or Instance.new("BloomEffect")
            glossyBloom.Name = "EssnceGlossyBloom"
            glossyBloom.Parent = Lighting
        end
        glossyBloom.Intensity = 0.35 + intensity * 0.65
        glossyBloom.Size = 20
        glossyBloom.Threshold = 1.15

        if not glossyCC or not glossyCC.Parent then
            glossyCC = Lighting:FindFirstChild("EssnceGlossyCC") or Instance.new("ColorCorrectionEffect")
            glossyCC.Name = "EssnceGlossyCC"
            glossyCC.Parent = Lighting
        end
        glossyCC.Contrast = 0.08 + intensity * 0.14
        glossyCC.Saturation = 0.1 + intensity * 0.18
        glossyCC.Brightness = 0.02 * intensity

        if glossySunRays then
            glossySunRays:Destroy()
            glossySunRays = nil
        end

        syncSkyCelestialBodies(sky)
        Lighting.EnvironmentSpecularScale = 1
        Lighting.EnvironmentDiffuseScale = 1

        for _, obj in ipairs(S.Workspace:GetDescendants()) do
            if obj:IsA("BasePart") then applyGlossToPart(obj) end
        end
        updateAllVMChams()
    end

    local originalWorldPartColors = setmetatable({}, {__mode = "k"})
    local group1Mats = {
        [Enum.Material.Grass] = true, [Enum.Material.Ground] = true, [Enum.Material.Sand] = true, [Enum.Material.Slate] = true,
        [Enum.Material.Concrete] = true, [Enum.Material.Brick] = true, [Enum.Material.Cobblestone] = true, [Enum.Material.Rock] = true,
        [Enum.Material.Mud] = true, [Enum.Material.Snow] = true, [Enum.Material.Basalt] = true, [Enum.Material.Limestone] = true,
        [Enum.Material.Pebble] = true, [Enum.Material.Asphalt] = true,
    }
    local group2Mats = {
        [Enum.Material.Wood] = true, [Enum.Material.WoodPlanks] = true, [Enum.Material.Metal] = true, [Enum.Material.CorrodedMetal] = true,
        [Enum.Material.DiamondPlate] = true, [Enum.Material.Foil] = true, [Enum.Material.Fabric] = true, [Enum.Material.Glass] = true,
        [Enum.Material.Ice] = true,
    }

    local function isValidWorldPart(part)
        if not part:IsA("BasePart") or not part:IsDescendantOf(S.Workspace) then return false end
        if part.Name == "HumanoidRootPart" or part.Name == "CustomWorldParticlesPart" then return false end
        local parent = part.Parent
        if parent and (parent:IsA("Tool") or parent:IsA("Accessory")) then return false end
        local model = part:FindFirstAncestorOfClass("Model")
        if model and S.Players:GetPlayerFromCharacter(model) then return false end
        return true
    end

    local function getWorldPartGroup(part)
        local mat = part.Material
        if group1Mats[mat] then return 1 end
        if group2Mats[mat] then return 2 end
        local name = string.lower(part.Name)
        if string.find(name, "wall") or string.find(name, "floor") or string.find(name, "ground")
            or string.find(name, "base") or string.find(name, "ceiling") or string.find(name, "road") then
            return 1
        end
        local area = part.Size.X * part.Size.Z
        local maxDim = math.max(part.Size.X, part.Size.Y, part.Size.Z)
        if area >= 36 or maxDim >= 20 then return 1 end
        return 2
    end

    local function applyWorldColorToPart(part)
        if not isValidWorldPart(part) then return end
        local group = getWorldPartGroup(part)
        if group == 1 and Config.WorldGroup1Enabled then
            if not originalWorldPartColors[part] then originalWorldPartColors[part] = part.Color end
            part.Color = Config.WorldGroup1Color
        elseif group == 2 and Config.WorldGroup2Enabled then
            if not originalWorldPartColors[part] then originalWorldPartColors[part] = part.Color end
            part.Color = Config.WorldGroup2Color
        end
    end

    function WorldVisuals.RefreshWorldColors()
        for _, obj in ipairs(S.Workspace:GetDescendants()) do
            if obj:IsA("BasePart") and isValidWorldPart(obj) then
                local group = getWorldPartGroup(obj)
                if group == 1 then
                    if Config.WorldGroup1Enabled then
                        if not originalWorldPartColors[obj] then originalWorldPartColors[obj] = obj.Color end
                        obj.Color = Config.WorldGroup1Color
                    elseif originalWorldPartColors[obj] then
                        obj.Color = originalWorldPartColors[obj]
                        if not Config.WorldGroup2Enabled then originalWorldPartColors[obj] = nil end
                    end
                elseif group == 2 then
                    if Config.WorldGroup2Enabled then
                        if not originalWorldPartColors[obj] then originalWorldPartColors[obj] = obj.Color end
                        obj.Color = Config.WorldGroup2Color
                    elseif originalWorldPartColors[obj] then
                        obj.Color = originalWorldPartColors[obj]
                        if not Config.WorldGroup1Enabled then originalWorldPartColors[obj] = nil end
                    end
                end
            end
        end
    end

    S.Workspace.DescendantAdded:Connect(function(obj)
        if obj:IsA("BasePart") then
            if Config.WorldGroup1Enabled or Config.WorldGroup2Enabled then
                task.defer(function() applyWorldColorToPart(obj) end)
            end
            if Config.GlossyWorldEnabled then
                task.defer(function() applyGlossToPart(obj) end)
            end
        end
    end)

    local particlePart, particleEmitter = nil, nil
    function WorldVisuals.UpdateParticles()
        if not Config.ParticlesEnabled then
            if particlePart then particlePart:Destroy(); particlePart = nil; particleEmitter = nil end
            return
        end
        if not particlePart or not particlePart.Parent then
            particlePart = S.Workspace:FindFirstChild("CustomWorldParticlesPart")
            if not particlePart then
                particlePart = Instance.new("Part")
                particlePart.Name = "CustomWorldParticlesPart"
                particlePart.Transparency = 1; particlePart.CanCollide = false; particlePart.CanTouch = false
                particlePart.CanQuery = false; particlePart.CastShadow = false; particlePart.Anchored = true
                particlePart.Parent = S.Workspace
            end
            particleEmitter = particlePart:FindFirstChild("CustomWorldEmitter")
            if not particleEmitter then
                particleEmitter = Instance.new("ParticleEmitter")
                particleEmitter.Name = "CustomWorldEmitter"
                particleEmitter.Texture = "rbxassetid://72311320912561"
                particleEmitter.SpreadAngle = Vector2.new(180, 180)
                particleEmitter.Acceleration = Vector3.new(0, 0.4, 0)
                particleEmitter.RotSpeed = NumberRange.new(-25, 25)
                particleEmitter.Rotation = NumberRange.new(0, 360)
                particleEmitter.LightEmission = 0.8; particleEmitter.LightInfluence = 0
                particleEmitter.Parent = particlePart
            end
        end
        particlePart.Size = Vector3.new(Config.ParticlesRadius, Config.ParticlesRadius, Config.ParticlesRadius)
        particleEmitter.Rate = Config.ParticlesRate
        particleEmitter.Lifetime = NumberRange.new(5, 8)
        particleEmitter.Speed = NumberRange.new(Config.ParticlesSpeed * 0.4, Config.ParticlesSpeed)
        particleEmitter.Color = ColorSequence.new(Config.ParticlesColor)
        particleEmitter.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.2, Config.ParticlesSize),
            NumberSequenceKeypoint.new(0.8, Config.ParticlesSize), NumberSequenceKeypoint.new(1, 0)
        })
        particleEmitter.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, Config.ParticlesTransparency),
            NumberSequenceKeypoint.new(0.8, Config.ParticlesTransparency), NumberSequenceKeypoint.new(1, 1)
        })
    end

    local customAtmosphere = nil
    function WorldVisuals.UpdateAtmosphere()
        if not Config.AtmosphereEnabled then
            if customAtmosphere then pcall(function() customAtmosphere:Destroy() end); customAtmosphere = nil end
            return
        end
        if not (customAtmosphere and customAtmosphere.Parent) then
            customAtmosphere = Lighting:FindFirstChild("EssnceWorldAtmosphere") or Instance.new("Atmosphere")
            customAtmosphere.Name = "EssnceWorldAtmosphere"
            customAtmosphere.Parent = Lighting
        end
        pcall(function()
            customAtmosphere.Density = Config.AtmosphereDensity
            customAtmosphere.Offset = Config.AtmosphereOffset
            customAtmosphere.Haze = Config.AtmosphereHaze
            customAtmosphere.Glare = Config.AtmosphereGlare
            customAtmosphere.Color = Config.AtmosphereColor
            customAtmosphere.Decay = Config.AtmosphereDecay
        end)
    end

    function WorldVisuals.EnableNebula()
        WorldVisuals.DisableNebula()
        local b = Instance.new("BloomEffect", Lighting); b.Intensity = 0.7; b.Size = 24; b.Threshold = 1; b.Name = "NebulaBloom"
        local c = Instance.new("ColorCorrectionEffect", Lighting); c.Saturation = 0.5; c.Contrast = 0.2; c.TintColor = Config.NebulaColor; c.Name = "NebulaColorCorrection"
        local a = Instance.new("Atmosphere", Lighting); a.Density = 0.4; a.Offset = 0.25; a.Glare = 1; a.Haze = 2; a.Color = Config.NebulaColor; a.Decay = Color3.fromRGB(173, 216, 230); a.Name = "NebulaAtmosphere"

        Lighting.Ambient = Config.NebulaColor
        Lighting.OutdoorAmbient = Config.NebulaColor
        Lighting.FogStart = 100
        Lighting.FogEnd = 500
        Lighting.FogColor = Config.NebulaColor
    end

    function WorldVisuals.DisableNebula()
        for _, name in ipairs({"NebulaBloom", "NebulaColorCorrection", "NebulaAtmosphere"}) do
            local obj = Lighting:FindFirstChild(name)
            if obj then obj:Destroy() end
        end
        Lighting.Ambient = defaultLighting.Ambient
        Lighting.OutdoorAmbient = defaultLighting.OutdoorAmbient
        Lighting.FogStart = 0
        Lighting.FogEnd = 100000
    end

    function WorldVisuals.UpdateNebulaColor()
        if Config.NebulaEnabled then
            local nc = Lighting:FindFirstChild("NebulaColorCorrection")
            if nc then nc.TintColor = Config.NebulaColor end
            local na = Lighting:FindFirstChild("NebulaAtmosphere")
            if na then na.Color = Config.NebulaColor end
            Lighting.Ambient = Config.NebulaColor
            Lighting.OutdoorAmbient = Config.NebulaColor
            Lighting.FogColor = Config.NebulaColor
        end
    end

    local isReapplying = false
    function WorldVisuals.ReapplyAll()
        if isReapplying then return end
        isReapplying = true
        pcall(function()
            if Config.SkyboxEnabled then WorldVisuals.ApplySkybox(Config.SkyboxCurrent) end
            if Config.BloomEnabled then WorldVisuals.UpdateBloom() end
            if Config.WorldColorEnabled then WorldVisuals.UpdateColorCorrection() end
            if Config.AtmosphereEnabled then WorldVisuals.UpdateAtmosphere() end
            if Config.GlossyWorldEnabled then WorldVisuals.UpdateGlossyWorld() end
            if Config.NebulaEnabled then
                if not Lighting:FindFirstChild("NebulaAtmosphere") then WorldVisuals.EnableNebula() end
                WorldVisuals.UpdateNebulaColor()
            elseif Lighting.FogEnd < 10000 then
                Lighting.FogEnd = 100000
                Lighting.FogStart = 0
            end
            if Config.WorldGroup1Enabled or Config.WorldGroup2Enabled then WorldVisuals.RefreshWorldColors() end
            if Config.ParticlesEnabled then WorldVisuals.UpdateParticles() end
            if Config.FullBrightEnabled then
                Lighting.Brightness = 2; Lighting.GlobalShadows = false
                Lighting.OutdoorAmbient = Color3.new(1, 1, 1); Lighting.ExposureCompensation = 0
            end
        end)
        isReapplying = false
    end

    Lighting.ChildRemoved:Connect(function()
        if isReapplying then return end
        if Config.SkyboxEnabled or Config.BloomEnabled or Config.WorldColorEnabled or Config.AtmosphereEnabled or Config.NebulaEnabled or Config.GlossyWorldEnabled then
            task.defer(WorldVisuals.ReapplyAll)
        end
    end)

    Lighting.ChildAdded:Connect(function(child)
        if isReapplying then return end
        if child:IsA("Sky") then
            task.defer(function()
                if Config.SkyboxEnabled then
                    WorldVisuals.ApplySkybox(Config.SkyboxCurrent)
                else
                    syncSkyCelestialBodies(child)
                end
            end)
        elseif child:IsA("BlurEffect") or child:IsA("DepthOfFieldEffect") or child:IsA("SunRaysEffect") then
            if child:IsA("SunRaysEffect") and not (Config.SkyboxEnabled or Config.GlossyWorldEnabled) then
                return
            end
            task.defer(function() pcall(function() child:Destroy() end) end)
        end
    end)

    S.Workspace.ChildAdded:Connect(function(child)
        if child.Name == "Map" or child:IsA("Model") then
            task.defer(WorldVisuals.ReapplyAll)
            task.delay(0.35, WorldVisuals.ReapplyAll)
        end
    end)

    local lastPeriodicCheck = 0
    function WorldVisuals.Heartbeat()
        if Config.FullBrightEnabled then
            if Lighting.Brightness ~= 2 then Lighting.Brightness = 2 end
            if Lighting.GlobalShadows ~= false then Lighting.GlobalShadows = false end
            if Lighting.OutdoorAmbient ~= Color3.new(1, 1, 1) then Lighting.OutdoorAmbient = Color3.new(1, 1, 1) end
            if Lighting.ExposureCompensation ~= 0 then Lighting.ExposureCompensation = 0 end
        end

        if Config.NebulaEnabled then
            if Lighting.Ambient ~= Config.NebulaColor then Lighting.Ambient = Config.NebulaColor end
            if Lighting.OutdoorAmbient ~= Config.NebulaColor then Lighting.OutdoorAmbient = Config.NebulaColor end
            if Lighting.FogColor ~= Config.NebulaColor then Lighting.FogColor = Config.NebulaColor end
            if Lighting.FogStart ~= 100 then Lighting.FogStart = 100 end
            if Lighting.FogEnd ~= 500 then Lighting.FogEnd = 500 end
        elseif Lighting.FogEnd < 10000 then
            Lighting.FogEnd = 100000
            Lighting.FogStart = 0
        end

        if Config.SkyboxEnabled or Config.GlossyWorldEnabled then
            local sky = Lighting:FindFirstChildOfClass("Sky")
            if sky and (sky.CelestialBodiesShown or sky.SunTextureId ~= "") then
                syncSkyCelestialBodies(sky)
            end
        end

        if Config.ParticlesEnabled and particlePart and particlePart.Parent and S.Workspace.CurrentCamera then
            particlePart.CFrame = S.Workspace.CurrentCamera.CFrame
        end

        local now = os.clock()
        if (now - lastPeriodicCheck) >= 1.0 then
            lastPeriodicCheck = now
            if Config.SkyboxEnabled then
                local sb = SkyboxAssets[Config.SkyboxCurrent]
                local sky = Lighting:FindFirstChildOfClass("Sky")
                if sb and (not sky or sky.SkyboxBk ~= sb.Bk) then WorldVisuals.ApplySkybox(Config.SkyboxCurrent) end
            end
            if Config.BloomEnabled and not Lighting:FindFirstChild("CustomWorldBloom") then WorldVisuals.UpdateBloom() end
            if Config.WorldColorEnabled and not Lighting:FindFirstChild("AncientWorldColorCorrection") then WorldVisuals.UpdateColorCorrection() end
            if Config.AtmosphereEnabled and not Lighting:FindFirstChild("EssnceWorldAtmosphere") then WorldVisuals.UpdateAtmosphere() end
            if Config.GlossyWorldEnabled and not Lighting:FindFirstChild("EssnceGlossyBloom") then WorldVisuals.UpdateGlossyWorld() end
            if Config.NebulaEnabled and not Lighting:FindFirstChild("NebulaAtmosphere") then WorldVisuals.EnableNebula() end
            if Config.ParticlesEnabled and (not particlePart or not particlePart.Parent) then WorldVisuals.UpdateParticles() end
        end
    end
end)()

-- ============================================================================
-- MODEL CHANGER (встроен): свои модели ножей / рук / револьвера.
-- Настройки: вкладка Skins в основном меню. Работает в 1-м лице (в 3-м лице показываются обычные руки/оружие игры),
-- использует чамсы рук/оружия, Viewmodel Offset и глянцевый мир основного скрипта.
-- Запускается отдельным потоком: ожидание модулей игры не задерживает основной скрипт.
-- ============================================================================
task.spawn(function()
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local ContentProvider = game:GetService("ContentProvider")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")
local AssetService = game:GetService("AssetService")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local LP = Players.LocalPlayer
while not LP do task.wait(); LP = Players.LocalPlayer end

local ENV_KEY = "__ModelChangerVM"
local env = (typeof(shared) == "table") and shared or _G
if env[ENV_KEY] then pcall(env[ENV_KEY]) end

local conns = {}
local function connect(sig, fn) local c = sig:Connect(fn); conns[#conns + 1] = c; return c end
local function log(...) print("[KnifeVM]", ...) end
local function wrn(...) warn("[KnifeVM]", ...) end

local CFG = {
	VOLUME = 1,
	KNIFE_VOLUME = 1.6,
	SHOT_SOUND_SKIP = 0.471,
	START_KNIFE = "Karambit",
	START_SKIN = "doppler",
	START_GLOVE = "cobalt",
	SLEEVE_SIDE = "CT",
	ENABLED = true, -- функция чейнджера включена при запуске
	START_GUN_SKIN = "vanilla",
	PISTOL_MODEL = "Revolver", -- Deagle заменяется на R8 Revolver
	DEBUG_SOUNDS = false, -- true: печатать в Output имена новых звуков в окне после выстрела (для диагностики)
	RMB_MODE = "real", -- ПКМ у ножа: "real" (настоящий удар как ЛКМ, с анимацией сильного удара), "visual" (только анимация), "off"
	SHOT_SOUND_MODE = "custom", -- звук выстрела R8: "custom" (r8Shoot.mp3) или "game" (оригинальный звук игры)
	MUTE_GAME_SOUNDS = true, -- глушить собственные звуки игры у заменяемых Deagle/ножа (кроме подтверждения попаданий)
	KNIFE_NAME_PATTERNS = { "knife", "karambit", "bayonet", "butterfly", "dagger" }, -- имена игровых ножей (строчными)
	START_RESERVE = 24,
	INFINITE_RESERVE = false,
}

local PARTS = {
  M9 = {
    {name='blade', mesh='82896708322999', size={0.18944,0.03069,0.89183}, color={255,255,255}, mat='Metal', refl=0, tex='rbxassetid://88411013650478', off={0,0,-0.0375,1,0,0,0,1,0,0,0,1}},
    {name='handle', mesh='122660827765690', size={0.4873,0.15164,0.67537}, color={30,32,31}, mat='SmoothPlastic', refl=0, tex='', off={0,0,-0.0375,1,0,0,0,1,0,0,0,1}},
    {name='M9', mesh='113008137792406', size={0.09902,0.00582,0.75559}, color={100,190,255}, mat='SmoothPlastic', refl=0, tex='', off={0,0,-0.0375,1,0,0,0,1,0,0,0,1}, skinOnly='xescripts'}
  },
  Karambit = {
    {name='body', mesh='92899861426472', size={0.81009,0.09815,0.53132}, color={255,255,255}, mat='Metal', refl=0, tex='rbxassetid://82728340358802', off={0,0,0,1,0,0,0,1,0,0,0,1}},
    {name='handle', mesh='94021264224599', size={0.48365,0.09815,1.03918}, color={28,29,31}, mat='SmoothPlastic', refl=0, tex='', off={0,0,0,1,0,0,0,1,0,0,0,1}},
    {name='Karambit', mesh='93420132180649', size={0.55854,0.03594,0.45503}, color={100,190,255}, mat='SmoothPlastic', refl=0, tex='', off={0,0,0,1,0,0,0,1,0,0,0,1}, skinOnly='xescripts'}
  },
  Butterfly = {
    {name='front', mesh='140153837328493', size={0.213,0.09806,0.86709}, color={40,43,47}, mat='SmoothPlastic', refl=0, tex='', off={0,0,-0.028,1,0,0,0,1,0,0,0,1}, motion='weapon_hand_r', scale=0.92, pivot={0,0,-0.35}},
    {name='blade', mesh='88195481037053', size={0.05146,0.23626,0.89556}, color={255,255,255}, mat='SmoothPlastic', refl=0, tex='', off={-0.01663,0,0.10123,-0.00024,-1,0,1,-0.00024,0,0,0,1}, motion='v_weapon_blade1', scale=0.92, pivot={0,0,-0.35}},
    {name='rear', mesh='126743658448632', size={0.09806,0.86953,0.20536}, color={40,43,47}, mat='SmoothPlastic', refl=0, tex='', off={0.06665,0.00002,0.15257,-0.00024,-0.00049,1,1,0,0.00024,0,1,0.00049}, motion='v_weapon_rear', scale=0.92, pivot={0,0,-0.35}},
    {name='latch', mesh='131667436200842', size={0.04668,0.01453,0.11978}, color={40,43,47}, mat='SmoothPlastic', refl=0, tex='', off={0.18194,0.00004,-0.62142,-0.00024,-0.72846,0.68509,1,-0.00018,0.00017,0,0.68509,0.72846}, motion='v_weapon_lock', scale=0.92, pivot={0,0,-0.35}},
    {name='Butterfly', mesh='92667878189151', size={0.01138,0.12448,0.59825}, color={100,190,255}, mat='SmoothPlastic', refl=0, tex='', off={-0.01663,0,0.10123,-0.00024,-1,0,1,-0.00024,0,0,0,1}, motion='v_weapon_blade1', scale=0.92, pivot={0,0,-0.35}, skinOnly='xescripts'}
  }
}
local ARMS = {
  {key='skin', mesh='102900766842557', size={6.24047,2.17135,0.7981}, sa={color='107188779359785', metal='92658770710779', rough='108654702555227'},
   bones={{'arm_lower_l',false,{-2.04015,1.30657,0.22944,-0.73112,-0.00139,-0.68225,-0.68223,0.00953,0.73108,0.00548,0.99995,-0.00792}},{'hand_l','arm_lower_l',{1.39004,-0.00008,-0.00081,0.99881,0.04376,0.02133,-0.02163,0.00637,0.99975,0.04362,-0.99902,0.00731}},{'finger_thumb_0_l','hand_l',{0.15379,0.05767,-0.19099,0.92277,0.26459,0.28016,0.22145,0.23088,-0.94745,-0.31537,0.93631,0.15446}},{'finger_thumb_1_l','finger_thumb_0_l',{0.17048,-0.00001,-0.00003,1,0,0,0,1,0,0,0,1}},{'finger_thumb_2_l','finger_thumb_1_l',{0.16029,0,-0.00004,0.99996,0.00855,0,-0.00855,0.99996,0,0,0,1}},{'finger_index_0_l','hand_l',{0.5079,0.01941,-0.13114,0.98986,-0.00463,0.14201,0.00587,0.99995,-0.00832,-0.14196,0.00907,0.98983}},{'finger_index_1_l','finger_index_0_l',{0.19339,0.00002,-0.00001,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_index_2_l','finger_index_1_l',{0.1374,0.00003,-0.00001,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_middle_0_l','hand_l',{0.51137,0.00346,-0.00558,0.99914,-0.02238,-0.03487,0.02267,0.99971,0.00789,0.03469,-0.00868,0.99936}},{'finger_middle_1_l','finger_middle_0_l',{0.23944,0.00002,0,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_middle_2_l','finger_middle_1_l',{0.13602,0.00004,0,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_ring_0_l','hand_l',{0.48888,0.00941,0.10201,0.98582,-0.04024,-0.16292,0.04234,0.99906,0.00943,0.16239,-0.0162,0.98659}},{'finger_ring_1_l','finger_ring_0_l',{0.20239,0.00001,0,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_ring_2_l','finger_ring_1_l',{0.12211,0.00003,0,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_pinky_0_l','hand_l',{0.44713,0.03298,0.19937,0.94744,-0.02111,-0.31923,0.02982,0.9993,0.0224,0.31854,-0.03074,0.94741}},{'finger_pinky_1_l','finger_pinky_0_l',{0.12994,0.00002,0.00001,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_pinky_2_l','finger_pinky_1_l',{0.09205,0.00004,0.00001,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'arm_lower_l_twist','arm_lower_l',{-0.00027,-0.00004,-0.00044,1,0,0,0,0.99998,-0.00682,0,0.00682,0.99998}},{'arm_lower_r',false,{2.04015,1.30657,0.22944,0.73112,0.00139,-0.68225,-0.68223,0.00953,-0.73108,0.00548,0.99995,0.00792}},{'hand_r','arm_lower_r',{1.39005,-0.00008,0.00079,0.99881,0.04376,-0.02133,-0.02163,0.00637,-0.99975,-0.04362,0.99902,0.00731}},{'finger_thumb_0_r','hand_r',{0.15383,0.05764,0.19099,0.92277,0.26459,-0.28016,0.22145,0.23088,0.94745,0.31537,-0.93631,0.15446}},{'finger_thumb_1_r','finger_thumb_0_r',{0.17049,-0.00001,0.00002,0.99996,0.00855,0,-0.00855,0.99996,0,0,0,1}},{'finger_thumb_2_r','finger_thumb_1_r',{0.1603,0,0.00003,0.99996,0.00855,0,-0.00855,0.99996,0,0,0,1}},{'finger_index_0_r','hand_r',{0.50795,0.01938,0.13114,0.98986,-0.00463,-0.14201,0.00587,0.99995,0.00832,0.14196,-0.00907,0.98983}},{'finger_index_1_r','finger_index_0_r',{0.19339,0.00002,0.00001,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_index_2_r','finger_index_1_r',{0.13741,0.00003,0.00001,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_middle_0_r','hand_r',{0.51142,0.00342,0.00558,0.99914,-0.02238,0.03479,0.02267,0.99971,-0.00789,-0.0346,0.00868,0.99936}},{'finger_middle_1_r','finger_middle_0_r',{0.23945,0.00002,0,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_middle_2_r','finger_middle_1_r',{0.13603,0.00002,0,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_ring_0_r','hand_r',{0.48893,0.00937,-0.10202,0.98582,-0.04024,0.16292,0.04234,0.99906,-0.00943,-0.16239,0.0162,0.98659}},{'finger_ring_1_r','finger_ring_0_r',{0.20239,0.00001,0,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_ring_2_r','finger_ring_1_r',{0.12212,0.00002,0,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_pinky_0_r','hand_r',{0.44717,0.03295,-0.19938,0.94744,-0.02111,0.31923,0.02982,0.9993,-0.0224,-0.31854,0.03074,0.94741}},{'finger_pinky_1_r','finger_pinky_0_r',{0.12995,0.00002,-0.00001,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_pinky_2_r','finger_pinky_1_r',{0.09207,0.00002,0,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'arm_lower_r_twist','arm_lower_r',{-0.00027,-0.00004,0.00043,1,0,0,0,0.99998,0.00682,0,-0.00682,0.99998}},{'arm_upper_l',false,{-0.8966,2.37372,0.21975,-0.73107,-0.00085,-0.6823,-0.68227,0.00998,0.73103,0.00619,0.99995,-0.00787}},{'arm_upper_r',false,{0.8966,2.37372,0.21975,0.73107,0.00085,-0.6823,-0.68227,0.00998,-0.73103,0.00619,0.99995,0.00787}}}},
  {key='glove', mesh='99734776321471', size={7.73764,1.01558,0.8015}, sa={color='102774656134102', metal='92658770710779', rough='108654702555227'},
   bones={{'arm_lower_l',false,{-2.04015,1.30657,0.22944,-0.73112,-0.00139,-0.68225,-0.68223,0.00953,0.73108,0.00548,0.99995,-0.00792}},{'hand_l','arm_lower_l',{1.39004,-0.00008,-0.00081,0.99881,0.04376,0.02133,-0.02163,0.00637,0.99975,0.04362,-0.99902,0.00731}},{'finger_thumb_0_l','hand_l',{0.15379,0.05767,-0.19099,0.92277,0.26459,0.28016,0.22145,0.23088,-0.94745,-0.31537,0.93631,0.15446}},{'finger_thumb_1_l','finger_thumb_0_l',{0.17048,-0.00001,-0.00003,1,0,0,0,1,0,0,0,1}},{'finger_thumb_2_l','finger_thumb_1_l',{0.16029,0,-0.00004,0.99996,0.00855,0,-0.00855,0.99996,0,0,0,1}},{'finger_index_0_l','hand_l',{0.5079,0.01941,-0.13114,0.98986,-0.00463,0.14201,0.00587,0.99995,-0.00832,-0.14196,0.00907,0.98983}},{'finger_index_1_l','finger_index_0_l',{0.19339,0.00002,-0.00001,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_index_2_l','finger_index_1_l',{0.1374,0.00003,-0.00001,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_middle_0_l','hand_l',{0.51137,0.00346,-0.00558,0.99914,-0.02238,-0.03487,0.02267,0.99971,0.00789,0.03469,-0.00868,0.99936}},{'finger_middle_1_l','finger_middle_0_l',{0.23944,0.00002,0,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_middle_2_l','finger_middle_1_l',{0.13602,0.00004,0,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_ring_0_l','hand_l',{0.48888,0.00941,0.10201,0.98582,-0.04024,-0.16292,0.04234,0.99906,0.00943,0.16239,-0.0162,0.98659}},{'finger_ring_1_l','finger_ring_0_l',{0.20239,0.00001,0,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_ring_2_l','finger_ring_1_l',{0.12211,0.00003,0,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_pinky_0_l','hand_l',{0.44713,0.03298,0.19937,0.94744,-0.02111,-0.31923,0.02982,0.9993,0.0224,0.31854,-0.03074,0.94741}},{'finger_pinky_1_l','finger_pinky_0_l',{0.12994,0.00002,0.00001,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_pinky_2_l','finger_pinky_1_l',{0.09205,0.00004,0.00001,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'arm_lower_l_twist','arm_lower_l',{-0.00027,-0.00004,-0.00044,1,0,0,0,0.99998,-0.00682,0,0.00682,0.99998}},{'arm_lower_r',false,{2.04015,1.30657,0.22944,0.73112,0.00139,-0.68225,-0.68223,0.00953,-0.73108,0.00548,0.99995,0.00792}},{'hand_r','arm_lower_r',{1.39005,-0.00008,0.00079,0.99881,0.04376,-0.02133,-0.02163,0.00637,-0.99975,-0.04362,0.99902,0.00731}},{'finger_thumb_0_r','hand_r',{0.15383,0.05764,0.19099,0.92277,0.26459,-0.28016,0.22145,0.23088,0.94745,0.31537,-0.93631,0.15446}},{'finger_thumb_1_r','finger_thumb_0_r',{0.17049,-0.00001,0.00002,0.99996,0.00855,0,-0.00855,0.99996,0,0,0,1}},{'finger_thumb_2_r','finger_thumb_1_r',{0.1603,0,0.00003,0.99996,0.00855,0,-0.00855,0.99996,0,0,0,1}},{'finger_index_0_r','hand_r',{0.50795,0.01938,0.13114,0.98986,-0.00463,-0.14201,0.00587,0.99995,0.00832,0.14196,-0.00907,0.98983}},{'finger_index_1_r','finger_index_0_r',{0.19339,0.00002,0.00001,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_index_2_r','finger_index_1_r',{0.13741,0.00003,0.00001,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_middle_0_r','hand_r',{0.51142,0.00342,0.00558,0.99914,-0.02238,0.03479,0.02267,0.99971,-0.00789,-0.0346,0.00868,0.99936}},{'finger_middle_1_r','finger_middle_0_r',{0.23945,0.00002,0,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_middle_2_r','finger_middle_1_r',{0.13603,0.00002,0,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_ring_0_r','hand_r',{0.48893,0.00937,-0.10202,0.98582,-0.04024,0.16292,0.04234,0.99906,-0.00943,-0.16239,0.0162,0.98659}},{'finger_ring_1_r','finger_ring_0_r',{0.20239,0.00001,0,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_ring_2_r','finger_ring_1_r',{0.12212,0.00002,0,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_pinky_0_r','hand_r',{0.44717,0.03295,-0.19938,0.94744,-0.02111,0.31923,0.02982,0.9993,-0.0224,-0.31854,0.03074,0.94741}},{'finger_pinky_1_r','finger_pinky_0_r',{0.12995,0.00002,-0.00001,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'finger_pinky_2_r','finger_pinky_1_r',{0.09207,0.00002,0,0.99968,-0.02529,0,0.02529,0.99968,0,0,0,1}},{'arm_lower_r_twist','arm_lower_r',{-0.00027,-0.00004,0.00043,1,0,0,0,0.99998,0.00682,0,-0.00682,0.99998}},{'arm_upper_l',false,{-0.8966,2.37372,0.21975,-0.73107,-0.00085,-0.6823,-0.68227,0.00998,0.73103,0.00619,0.99995,-0.00787}},{'arm_upper_r',false,{0.8966,2.37372,0.21975,0.73107,0.00085,-0.6823,-0.68227,0.00998,-0.73103,0.00619,0.99995,0.00787}}}},
  {key='sleeve', mesh='89714754195431', size={6.33966,2.48567,0.97571}, sa={color='114072879417137', metal='92658770710779', rough='108654702555227'},
   bones={{'hand_l',false,{-3.0574,0.35731,0.23704,-0.75991,0.64966,-0.02196,-0.64982,-0.76009,0.00017,-0.01658,0.0144,0.99976}},{'arm_lower_l_twist',false,{-2.04031,1.30647,0.22944,-0.73108,-0.00603,-0.68227,-0.68228,0.01446,0.73095,0.00546,0.99988,-0.01468}},{'hand_r',false,{3.05739,0.35732,0.23704,0.75991,-0.64966,-0.02196,-0.64982,-0.76009,-0.00017,-0.01658,0.0144,-0.99976}},{'arm_lower_r_twist',false,{2.04031,1.30647,0.22944,0.73108,0.00603,-0.68227,-0.68228,0.01446,-0.73095,0.00546,0.99988,0.01468}}}}
}
local CLIPS = {
  Karambit = {
    names={'arm_lower_r','hand_r','weapon_hand_r','finger_pinky_0_r','finger_pinky_1_r','finger_pinky_2_r','finger_thumb_0_r','finger_thumb_1_r','finger_thumb_2_r','finger_index_0_r','finger_index_1_r','finger_index_2_r','finger_middle_0_r','finger_middle_1_r','finger_middle_2_r','finger_ring_0_r','finger_ring_1_r','finger_ring_2_r','arm_lower_r_twist','arm_lower_l','hand_l','finger_thumb_0_l','finger_thumb_1_l','finger_thumb_2_l','finger_index_0_l','finger_index_1_l','finger_index_2_l','finger_middle_0_l','finger_middle_1_l','finger_middle_2_l','finger_ring_0_l','finger_ring_1_l','finger_ring_2_l','finger_pinky_0_l','finger_pinky_1_l','finger_pinky_2_l','arm_lower_l_twist'},
    draw={dur=1, n=16, d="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"},
    inspect={dur=4.9, n=75, d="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"},
    cut1={dur=1.16667, n=19, d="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"},
    cut2={dur=1.16667, n=19, d="AADr+070UPUFD6cZgYNZ8cb00vLeB8h14Ary7ff1LfKB92nkD3vH7Xf1kfF0aoBFGwou7mb2nPE1fiURhwzd7pf2vvE5kQ8+WPSQ8ZX1CfHH8ygv9WXY8H32X/DF85QvLWUv8Fj3ve9mDWovk3VC77v1ae/EMSlvyRVn7uL28O6Sdj8h6CIs72j3eu/PiU8ZpNuK7oH1DvAjVhtZABd67mD3DvDXg8EQU+Zr7xf3dfA3lWA74OIT7m31xvC0W/ZUnBIy7gH3xfAogiUJ6eoW79z2E/Erlc1A5O3r+070UPUD8cDwMn5h8SX2L/B7pmg2I0KE8oHyAebNmG8ZgETs8z7xbuWgtxVBzAGQ9IHwiOT7twVCIAMm9dDvqeP8vlxJTwyo9EvxtOIFlj8fszpa9frwZuE9naUxIj+U9XHwfuClpHQ9NkHw89rxUOI5nnYwzUFJ9PPwteCfn5Qyw0Jw9GXw0N9jVlu+Nrwu8zvyJ+K5Wk3Zla4x83jxw+CiVdLPaK8f89nwC+BHUbfJgbBe8nnyKeJtViHipaZI8hXyOeEmUODUuagr8pzxseCLS3DOvaph8SX2L/CatotJ4ytDAP72uPA1+PnMKwvFadvy7/ZP8OYM0WX49ojwavjo7TfVEvLYdH/wzfdl7bZUBFfL95Dwrfji7Fx6XvowFT7xrPgg7dhnQcOuKwT0G/e57rPg2S9/U9fz7few7fXiSC6nWJDzu/jE7HsARDUfcr7yI/cz7MY/0VJcA/3yKPgd645qbg4CNK7zrPjB61GoUjnHtsvxP/d07KlaiEieFljyAPkd7LBw5uAJM/Lynvjn7CSltkHuxBLxeffd7OVaRUfcFpLx8viT7Lh02esKLzjyvPg+7baiSUYzz/72uPA1+DrcNSffYljyr/UT8Cesc0PcQWzxEfDR5m2e0SVbSJXyke5F5rGzpUyY9/Pyhu2H5Z6sZEXV8W/zfuwA5cWwlEpt9ubyI+5+49ia3isDPljzi+0t4r2kYz1BQV7z2uxa4ZZRVreWvTHyue4e46SluzsIRDHykO2l4cKnAj7rRCPy3ezY4CNMYLRAu3bxKu8B401RPs4pqy3xOO7E4bNKpMWLrOzwgu0u4UdFQsAYrrDwge8V47lMl9bGomrwAO8+4mtE78p2pSrwee7S4bY+fcXjp1jyr/UT8Fy4uVU3J4UA8/ot92T28bSo/5pI0/5X/jLvkBagNtH2p//j//7rdaMw7DlS8/88/6DrJ1WANDsbiAALAG3rGWLn4zVIuQD5/x3sfrzwPWOpywA4/jfvCsEiCjA1pgH1/oPunsBvCh87WgK0/8rtVdAcJg5jGgIv/rbsmDz4IlkZRQMP/1Psbkc58OhaOgOK/0nt6degNfOVXgFv/hnsK0tQI7g4OAIRAG7sL0pz1xlg3wGu/1ztL896OBugqADJ/sPrJkuWIfI4ZQEnABLsa1A54CleMwHs//rssshjPPqn8/ot92T2ftVsGqBDzvIq9aHwjLBUS31AoPCK7krojKeSK+9Qj/H07JTnsrPqVRD6r/HV69/mDKmCS3DzCvK56mjmaKycT3b2QvFr7NLkQ6PNMsxGX/G663vj6FDbvA23J/H96rri1kTwsTq3h/AJ7ZPkgVCOvzG0I/DT6zPjM02hvIaz2u8X63zitj+zsB+10e+G7ZjkMUV4ypujMu+P7IDjZT2hwsylw+7W6wzjDTfovS2oGe/r7dDkeT9U0mebme5o7RfkBDaLyOWeOO7g7Mjjki8oxCSizvIq9aHwaLqtXEIjyAD1Ao73A/PJl133sRf8DPL6ifAuIbUE3AHjD7z8Ne/aiwngKiRbEBv8F+8kSSoO4TzjEN/8fu/zPTzUuWaDELb8FvDi5yM3kJlODqP6+PEEuAbg6hVlD137OfIBtWrhQxtkEB38W/I7scIHzkgJEb76PfELNS/zfy8ZEov79PETIMXUa21cEez7ovLFCNcuJZL8ECH7U/AcNAz7klJLEaH8Z/GU42wtRo1hEC78t/HK/Rgry5e+EJT7ou8DNDb5olL/ENT8kvB/3LwnFIw0EIb8AfEH9ccsk5z1Ao73A/Oisin/Mxn/8d702fGqrbdIRz+J8GjuO+ntpyMqWVKB8drsf+gHsktVJPyn8bzryOd5p6tKpvUJ8qPqUOfPqtVOnvgm8U3sv+WkowoyYEg78ZfrauT5T/i8L7YA8dLqs+NHQuuwZbdj8OTsheU8UKPAGLP976jrK+T6S6e8rbKw7+XqfePuPYywHrWp71rtj+XeQ/jKwaIF71zsgeRRO4jCqKWV7p3rGeRDNHq9x6jv7rntzeVNPUzSa5pp7jDtHeVBM2DIu54H7qTs2OQ2LN/DwKL/8d702fF1uM9ZACMLAegNU/fO9v6KMxd3EagXuPTF8hkpONrhEnIayfb185iK4dH+9vUaL/YY9LM1H+0cV/0a3fbZ9MrnfTInjlgalvYE9X8PySoKn8QXKPSo9Gi/vbpU/FEY1fSq9WG6jrxAAN8YjvWH9gCjHOW1K0QacPTw9bIq7swOQn4aGfVH97b8nMHgbnIZU/VY99sw8SXYosQa/vRJ9R8bItkhYhgaQvZ99p8N0CwEkEQZv/UO9ismFxyJpPgakfWt9BMbd9f/YWEanfa29fAGSSqTi4wZOPZ29cYc6xpNpugNU/fO9tKJthYeElDx9fQF8y+qq0P8PtfwEu/l6QtgheEgsT/y0+1K6V6moUe0/7/yx+yi6KadnDve+HPz0us76ESgPUDZ+0PyJe2M5tlkvdkXu6DybexE5fdZy8UuvKfyluuZ5AxMJbb3v2Pxf+0/5opao8pGuG7xKuzu5OpVrcTUuGHxUOtL5I5IA7ZzvY/wvu045r1M3NEGqUXwlewv5T1EHccqrhHwuuvQ5Nw8acAFs7/v5+1l5gxFptcIoGvvOu235S87d8tIpzTvlex55cczeMU6rVDx9fQF85G291RwJE0BZQza84P5i3ZA9SHSUhSF8XPyxRA51tMKiRcc8y7zxHvqH5oG4xd68onzQCTf8t9PFxhV8wv0WhES3jB6ZRdK8zv0owvMFp+RRhSU8Wz0OKoGwvn6+hRi8jf116Uexbj+sxUv89v1JZUH980jwxai8cL1zhMl0Y4+Jhec8tn2F/DN1KJ0MRYY88D20CyPDt+XZBfQ8QP1ngiu5DVeEBeF87b1Fw9IF1mGIhYd82L12h5FBhiZvBcY8kf0eggJ43FebxeG8+P0zgksFW6DhxZK87P0dxR0BvuZZQza84P5SXUK+WfRBvE79efznKclPmQ/cPEm8E3qo2ja8cO4OvNv7+Pp0pyLNJQDHPSf7k7pl5ZyJwL8H/Xz7QHpO5hrLB//zPPm7izn220w6rDCh/Rb7vflw2XE0vbF5fSQ7VblzliPvvXL5/L57sLmSGYm2QfBhvPC7Xnl/GG50KHCz/Pv7N3kMlbPvufIDfLy7qDmQFiY3DSzQfLH7ZPllFDHzny6XfLm7DflVUnAxfDANvHW7rHm7U+j4KSpLvEa7v3lCUc70bGzM/Fs7cDlpD8IyWy7BvE79efzqrXmT7EmkAH8C0f1P/pHZsYCXr9NERXyU/GI4Tj/Av9kFPbxXu8Yc+IJS9bTFInx4e/uFAglYzBhFUzyf+/qLOgJhnH1FLTy6u8o2TH9EoqCEiXzdvIpkGLrDh6gE8XzFvLbjlvv+yGpFEz0nfGelgQoljdHFaHyOvJX+VkGgjBZFq7zCPIABL0MaHWXFXL0AvJL9wLyBolPFRHyavEtAiAfs0umFcjzwfC14xjwOYSxFMvzN/EE5vPwFo8kFbjxpfAiAo0dpUxrFS/zHvB1Hv8URXqVFGDziPB925r0/5H8C0f1P/rtYdAI6b9V7yP1F/RFn5kw8jp18pnxTeqAbt/7VsBe9CnxE+pjnXAp9gNr9YrwiumcmNcccfuL9gnwTum/md0h//5Z9QjxbudJc1/zK8pM9rTwTObYbFzZ28zV9gPwrOUVYIXBcNKD9Azx5+Z/bZjhicdy9RLwm+Vqae7WGMnm9Vbv++RcXrbCs86y8/DwpebhYBrjyrkr9Ozvh+WgWYHSHsFr9BfvIOU8UnHHscfh8rnwlOa0WHnmy68E8xDw0eVpUCrU+rkj82nvieXdSP7J9cFV7yP1F/SXsKRBFifTARgLafUp+gFfnw6xtowOKvMb8G61LSNsE/APaPGM7b5G5gdRuNwQafGU7T4L6FHCTkYQF/IZ7ZEum0e7XcYPh/Jg7divPt9VraIPmfRM7xiVQvxARikQsPQT7jCVuvtRRqcQzPTu7LlfBtSJvOkR0PPS7YfJSz6FLk4S7PNe7EYLM1UqW1YRXfQ17B3JRrxjqcUR1vK97Wv1K1k/QOEQkvND7CO64sJ1qHYQA/Qj7byoNeiRvmcRD/Kp7Yr+01SQS34Q5fKs7Bm++sGiphEQOfN37Z6oUegrvxgLafUp+i1aFhaVuNDuLPVb8yqawiHBNjH0wfMF6qiNJgApORf2PPPn6cyo/iZ4Ai33t/JU6cyk4R38+Ur4OfIG6TemMCMT/2X3sfNw50aKUwr4L3f4kPNg5tdvStqYzgj5/fKr5b5iesA00KP26PPY5j+P8Ru+Nav3M/N05ZJsjNcIyiT4lPK65GJhC8IyzNv17vN65hZnCuYUu2T2LPMy5dpfDNOzv6H2bfKl5BBYUMaGxAv1zfNE5q1fQuq7sDn1VPNj5cdXbNW6t1P1vvL75ARQj8kIvtDuLPVb88KuQzIlKBUC2Ap09bL5nFjmGNGuJgx39PPun6O+Jxc3HA138gjt9xs7FrvGAw638hTsd/tRbOBCBQ3C8t/re9VnmlfBfAwJ80TsFKJ6xrDczAuP9VntaU4rESmktQsz9RHsak5NEa+jnQvg9Nzq1Uvt6oy7ag0T9RXrB7eGSO9BKA2Q9K/pGvwVlhC7Igxw9P/p48M/qjzX3w089FbroeCba5w7SQyv84LqTrnFpRrSBAxQ9FPr5Jmm1OvwDA5286zrI+4Za+BCjAw88zfrybu0ps/QUAy68//rzZn31Jvx2Ap09bL5n1NxImOy+u569b/yz5m0GV81MfV89dTpZ43r+jw1Fvfy9LbpebNgJDMEM/iP9BfpGrCsHS38Ufkj9LTorbHbIpECjfjl9X3n64oHBNIssPkF9oDmf47KHZYxU/qo9bflSGjByk/M1fdC9urm746fFys17vjT9XXl/ZLDJRo3avlV9abkIGLzw2HIFPdi9oTmoGkQ6/y6qPfk9SDl5GIx1k294/dA9XXkDVsWyLnAR/ZU9jzmnWLk74qwevYK9kjlpVs/2fi0kvaJ9cfkBlQJzP+5+u569b/ycrA1Ko4pWAKbCtv1v/hqUWQjsaizCT727O36pCQTKFHsCu307Ou1D6sn3OdhC5f1huqLGSWZh7uAChT1leq/63GWk84HCg71H+uDsrC2L/pqCOH2kex8OUUsHqkzCHL2U+thOUAsVKj6Bwz2KOo3Rd0LWMliCTL37+mLrxg1y1MUCYn2m+jREICd28NoCOf1J+nj2UimBPJDCr/2/OnMM8ugur0PCWL1iukt0Fmby+a5CNL1c+qSqbHCphDnCjb2MurgJUKeJ7qyCTD1Heok0qqdwuZzCYf1+Op9qf3CYxGbCtv1v/jZS3MwNK8P79n1PPKYmuUTeDTA9fT2vunbjTb2ijGn92/2pen3ukEh+QTN+CX2CenNtzUbXfzx+cn1p+goueUfLgM7+bb3rudjjD78Hilu+hH41OZTja4SeC8q+/H3DeaekdAkSjOL+Cn4IecHj0MT1DO4+fH3r+WwklMiFjc8+pD31uT0nCQ5gjnQ91n4t+bIlDYQ5kN0+A/4TOU3ZbbZsby1+IT3juSkXavKAr8H91b4Y+abZAf1pLFE9zH4aeWtXirdO7Rg98L32eR1V/3OSLgP79n1PPLism8kqiqbAg4K6PUS+MJLDitLpE4H3fe97dirFQPgXIAIL/dr61APwzO5+oIIFfgX6kgkXaRXt9QHVvcw6rz665tW0XoHHvfH6lrCPrLABbAFOfir7Fwv5T2VsWUF4fdq6yEv0z2msBoFjfc+6hJEFyAT0xMGFPkB6hZQCdznosAFgPim6KQdM6kBxWEFpPcu6ZTrKqld+wsH6Pjg6dI8Iq8jtzUGTfdm6Ubh4ZvY7OsFhvdm6nS5SbstHdUHkfjs6aMvXauMtfUGP/fZ6S7j3Z6Y7cYGaffG6mC5ibv0HQ4K6PUS+DxFBj+tsA/vPvbZ8fCbmA/fMwn2NfjA6cqOz/IHMPP3uvem6bG/qB6FBx75ifcK6Q296Bn6/0X6Rfef6Ga+eh5qB4z5M/nX53uOaPadJ8D6tvkW58eN9glTLoj7w/lZ5kCPRhcbMt34r/lR52ePXg9iMxT6ofnk5QOS4Bz7NqT6XfkH5byafDOQOiP45vno5rCTPgyqQtX4vfl+5S5nWt0dvSD5Q/m45DVg9c3Uvlz36PmP5q6Z2AaRTKX31/mW5WhhtuA0tcn3dPn/5MZaDNKxuA/vPvbZ8Zm1MSCPK90Cmgn79Y/3oEYGMcOhfwVC+QvuHLK99wJiiAYU+ZPr7hP9ObQFTQYn+mPqySlOrgSyvAVP+W3qMwRoou3OeQX2+ADrI86qsTwIwAOI+SvtJCxKSdm4YgNU+ejr0Cs8Sd+3BQMh+bnqUUbnKwHZwwPM+qXqJU6X6H6dYgNf+j7pnSX9skDCLgNn+avpDvixrCj8ugTI+mrq1UBQuvawEAQo+cTplOzsntbr2QMy+c/qY8UouEkgjgWN+lnqjDQrtkSw2wQm+SXqpu4togztvgQn+RjrTMVYuA8hmgn79Y/3FD+kTX+38u6T9qjxYJ35DLMzC/Yd+dTpf4+N8KIv9/es+LnpWcItHL8KJvmU+B/pb8AcGZIFTfpt+Kfo78HmHfgNjPlA+v/n049V9NYnvvrU+kTnpY6gB98uhfvv+onmv4+tFO4y2/i/+nznjo8pDCozGfrN+hXmCpG6FlE2tvql+jrl5ZegLII6Ifj3+hTnsJK7CVZB3/jd+q/ltWiT30O+M/lr+ujkFmLmz9S/W/f5+rrmDph/BINKrvfw+sTllWOT4ia33PeS+izlP12D04O68u6T9qjxBbipHUosIAM4CQ72LfcxQzg0hKBgBBf6U+7JtijwW2RHBUP6y+tXGFg9YQzmBHD7wurYLKG19q1kBI76uuo0CpinMcwwBCL6Res31hiyRwiQAlT6lO0GK3ZQMr4jAj36UeyfKm5QMr24ASX6JOuQSPwyzNxXAt37N+tNTCLxa5roAZH7zOmdKgq6j7/MAYz6H+pmAIuvG/tKA/L78OrEQjDCkKyyAlv6JOrv89ehtumLAkP6MeugzcG2riAgBMn7zeo0N++9VayDA136euoy9jilNut0A0H6bOuPzeG2dSE4CQ72LffZOqRXer/Q7rD2r/EVnhcMvTPw9XL58+nHj+juey/e9wz52umJw8EZoQ0P+Qn5QulJwjEY8Ao1+v34wejuw04dPxRt+a/6KOhxkO7yLSic+kz7cef4jkAGTS9j+277tubrj2oTezO7+Cz7p+dbj5sJwjL++Uz7RuYIkDERMDWn+jz7cOVKlUsmnDkA+GL7PudokfMGij/M+FX74OUwaz/kA8Av+fL6F+URZtfVJME792L74+ZklsoCP0iZ91z78eW2ZR7kjrnQ9wH7WuW8X/DU4LzQ7rD2r/EdudocnixjAxAJFPYF95FBoTUSoOgDdPqD7vW5p+uoZbIE2Pr56+Uaaj9lEDwEEPwI63ouUrqzq8QDKvv16sMNEau6ypoDsfp660XbrbJuCA8CqfrZ7RAqsFSHwZcBo/qa7JwpqVSFwCEBm/pv65dJTDcW368BV/yb69NKW/a0mDUBHvww6nAtnL4YvicBE/tx6nMFprGQ+p0Ce/xN66pDKccQqg8C7fps6mz48qOa6PMBwvp369DSMLYAIXMDX/wg64843sIiquIC8vq56sb6aKdC6t8Cxvqq673STLbFIRAJFPYF9zc5sFtpw7furPbM8SSe/Qu4M9j1c/kU6tyPau1iL8j3GPn+6RTEUBdNEPv4KPlr6V/DGRcBEB76Nvni6CXFjhwjGlL5xvpS6JKQRPEwKH76a/ue582OcwQzL0b7lPvl5oCPehFIM574QPvP5wKPPAdJMub5b/t15iKP8wvqM5j6c/un5fmSOSBZOOP3cvtl5zmQjwO/Pbv4dvsO5tdtMOu/wS/5LPtE5bZqVt9Rwh73bfsJ59KUyv/2RYf3cPsb5lxoNOi+u8r3H/uD5YdjyNmdvrfurPbM8TW5wBykLKUDDgkU9gf3bkHDNQug3wN8+o3u/7qe6QBmowT0+gLskhv4P2ESIQQw/Bzrjy8uvDGrrwNI+wTrkA9FrIbKiQPL+ofrc92MsroIBAKq+untiSk7VijDiQGp+qrsFCk3ViXCEQGm+oHr2knyOHrglAFk/LfrjEqb+FWYGQEy/Evq6S5WwPq9EQEl+4bqqwc3sr76gQKQ/Gjra0Q8yXqp+gEE+33qh/qIpHro4gHR+ojr+tSbtUohVwN6/DjrgzncxKqpzgIN+8nq7PwDqDfqzQLa+rjr7NSwtQ8iDgkU9gf3NTnPW3HDpu6d9uzx8p1ADLgzxfVU+Szqw49e7Dsvt/cC+RvqscMoFjgR6/gZ+YvpF8M1FmQRDfou+QLp58T3G/4bPPm2+nDocZAw8CMoaPpf+7/nfo5xAwQvMPuL+wfnGI+UEAYziPgs++znqI7JBfQx0/li+5bmno6CCUQzifpv+8vl2pFbHZY3zfda+4Dnn4+1ALw8rPhu+y7mZG8E8cXCKfk6+2PlhW1a5//CCfdS+yLn7JP0+3JEePdi+zfmkWoH7u+8xPci+5zlNGce4Sa/pu6d9uzx6LgAHY0s6AMSCRD2D/e7QWI1DaDyA2T6g+5uumHprWW9BNv6+es1G20/whI8BBf8EusuMO+7pavLAy77+eoCEMmr48qkA7H6e+t83eix0ggYAo/62e2iKe9VfMOhAY36mewwKepVdsItAYn6buvVSZ04FOGtAUf8pessS6v4y5g2ART8OOpiL/C/fL4vAQf7c+rMB6KxF/uaAnX8WOsGRSLJAaoZAuj6berR+gGkuej9AbX6d+vk1AS1UCFxA1/8K+sgOqnEKqrrAvL6u+ov/XWnfOroAr/6q+vT1BW1EyISCRD2D/c6OXlbR8Od7pH2AfLKnYwMwjO49Tj5OOqbj7XrIC+s9+z4K+rhwsUVZhHg+AT5nOlHwtAVmBED+hr5FOkpxNkbhhwv+aH6gOgokNHvKyhZ+kz7zucvjnkDBS8i+3X7FufejgER/zJ5+BT7+udajuoEtTHH+U77puZAjlAI5DJ/+l773eUukeYbDTe/9z/7jOc8jxj/Dzyh+Fv7PuYjcNPzgMMk+TH7c+W1bvbqrcP89jT7Lecwk2H49EJw91H7RuZfbM7zJL7D9yH7qeU+ap7ox7+d7pH2AfKluEodfCwrBBUJDvYP9/hBEzUPoP8DUfpz7p+5cek9ZdIExvrw678auD7SElYE//sB67EwX7s3rOYDFvvo6jYQFKtDy70Dmvpq6zTdOrHVCCgCe/rC7dwpV1WQw7YBd/qB7GspU1WMwkYBcPpU68lJ9jd/4cUBMPyK6+tLYvhfmVMB+vsc6rEvO78Pv0wB7vpY6pkH5LBu+7MCXfxB65VFqcixqjUCzvpW6sn6TaP96BYCnfpg623UcbRAIYsDR/wX66U6HMTHqgcD2fqn6h/9wKa/6gADqPqX61zUirQCIhUJDvYP9zs5M1sjw5nujPYK8sKdqAzLM7L1L/k96oyPQOsgL6b36Pgy6lDCqRWGEdr4//ij6bnBuBW/Ef35Fvkb6a7D/hv5HCf5nvqG6PGP1+9RKFH6SPvT5wKOCwQ4Lxj7bvsZ59+OGBI3M3H4D/v/5y6ORASbMb/5TPut5gyOZAe0Mnj6X/vm5b2QthrCNrb3OPuR5w2PGP65O5v4WftE5nhwFvXhwyD5M/t65SxvUuwSxPP2K/sx58OSivXeQWr3U/tN5nltNvgKv8L3L/uv5RhsVO5QwJnujPYK8pW4Zh17LG0EFQkO9g/3E0L4NBSgBQRK+m3uV7mT6R5l2wS++ujrfxqBPsQSYAT1+/rqzDAau3Ws7wMM++HqMhDMqnbLxgOQ+mPrAd0EseUILgJ0+rrt4ykVVX/DvQFu+njsdCkRVXvCTwFn+krrskm2N4/hzQEm/IDrJUwr+JCZXgHw+xHqsi/tvkq/VgHj+k7qaQelsJX7vAJT/DfrtkVsyPOqPwLE+k3qrfoRoyfpHwKU+ljrMtRQtEshlAM+/A7rvjrXwwWrEQPP+qDq/fyBpunqCQOf+o/rHdRptA0iFQkO9g/3PjkXWxvDle6M9g7yv52vDM0zrfUu+UDqko8R6ywvoffo+DXqD8LPFYIR1vj/+KbpesHfFbsR+PkU+R3pisNWHDkdIfmg+oro148Z8HkoSvpI+9Tn/I3CBHovEftr+xnnCY9AE4gzavgQ+wLoLI7rA6ExuflP+7DmAY7JBqYycvpl++rlhZDWGao2sPc4+5Tn/I5d/Y07lfhd+0jmpnAM9gzEG/k7+37lcm9j7TTE7fYq+zTnsJKv9JpBZfdV+1Hmt21S+Ua/vvc1+7Llf2yv73/Ale6M9g7ykbhuHX0sjwQVCQ72EfcUQvk0FaAFBEr6b+5VuZzpIGXcBL366et3GoE+vhJgBPT7++rHMBO7e6zvAwv74+opEMeqf8vGA5D6Zev53Aix7wguAnP6u+3gKQ9VecO+AW76eexvKQtVc8JPAWb6TOusSbE3iuHNASb8gesmTCL4kpleAe/7E+qsL+a+Ub9WAeL6UOpgB6Gwnfu8AlL8OeuxRWPI+Ko/AsP6T+qi+g+jLukfApP6Wusm1FW0UiGUAz38EOu9OtDDDKsRA876oer6/H+m8eoJA576kesX1Gi0EiIVCQ72Efc+ORhbHcOV7oz2DvK/nbAMyzOt9S75QeqRjw/rKC+i9+j4NeoFwuEVdRHW+P74pulwwfEVsRH4+RP5HemGw3EcQx0h+aD6iujPjzfwfChL+kf71Of7jQEFgi8S+2n7GOcYj50TlzNr+BD7A+gqjuEDmTG5+VD7seb+jbAGmjJz+mX76+V5kKkZnjaw9zj7lOf1jjb9fTuW+F77SeazcEP2HMQc+T37f+WHb5/tRcTu9ir7NOeqkoz0iUFl91X7UebDbX/5Ur++9zb7s+WSbObvicCV7oz2DvKTuG8deiw="},
    heavy={dur=1.16667, n=19, d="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"},
    idle={dur=2, n=16, d="AAAVCQ72EfcXQvs0GaAFBEr6b+5RuZ3pHWXdBL366et7Gn4+uRJhBPX7++rHMBC7eazwAwv74uolEMWqesvHA5D6Zev03Aix5wgvAnT6u+3lKQxVeMO+AW76eex0KQhVcsJPAWf6TOuvSa43iOHOASb8gesoTB74k5lfAe/7E+qpL+K+Tb9XAeT6UOpeB6Gwmfu9AlP8Oeu0RWDI+qpAAsP6T+qg+gyjKukgApT6Wesk1FK0SyGVAz38EOu+OsvDC6sSA8/6oer3/Hqm7OoKA5/6kesU1Ga0DSIVCQ72Efc/ORhbH8OV7oz2DvK/nbIMzTOt9S35QOqSjxHrLS+h9+j4NeoAwuQVeBHW+P74pelrwfQVthH3+RP5HemCw3gcRh0h+Z/6iejPjzfwfyhK+kb71Of8jf8EhS8Q+2j7GOcXj5sTmjNq+BD7AugqjuEDnTG4+U/7seb/ja0GnjJy+mX76+V5kKgZoDav9zj7lOf4jjj9gjuV+F77SOaxcEH2GMQc+Tz7f+WEb53tQcTt9ir7NOesko70jEFk91X7UebBbX35T7++9zb7suWPbOXvhsCV7oz2DvKRuG4dfCyFABcJDvYR9xRC9zQToAcESvpv7ku5j+kVZd4EvPrp64MacD7FEmME9fv86tUwFbt5rPIDDPvj6jYQwap2y8kDkPpl6//c+7DeCDECc/q77e4pD1WIw8ABbvp57H4pC1WBwlIBZ/pM67pJqzeZ4dABJvyB6zJMLPiZmWEB8PsT6rwv5L5Qv1kB5PpQ6mwHl7CY+78CU/w568FFaMj6qkMCxPpP6rL6B6Mh6SIClPpZ6zDURLRDIZcDPfwQ68k608MLqxQDz/qh6gP9eKbl6gwDn/qR6xrUXrQEIhcJDvYR9z85Flscw5nuivYO8rydrQzIM7L1LPlB6o+PF+siL6b35fg26gjC4xVqEdv4+/im6XXB9RWmEf35EPke6YzDdxw5HSb5nfqL6NiPAfBgKFD6RfvW5/qN0QRtLxb7aPsc5w2PZhOBM3D4DvsD6DGOcQOIMb/5Ufuz5vuN4AVuMnn6avvv5VCQ3xiCNrX3NvuV5/SOP/15O5v4XPtK5rNwOfYdxCL5OvuA5YZvlO1GxPP2KPs156iSk/SGQWr3U/tS5sNtdflSv8T3NPu05ZBs2++HwJnuivYO8oy4aB15LAsBFQkM9hT3C0L0NAygAwRI+nLuN7lj6QJl3AS7+u3rghpWPvMSYAT1+wDrBzEju4as8AML++bqaBC6qn/LxwOQ+mnrIt3WsN4ILQJx+r3t9CkVVbPDvQFs+nvshikQVazCTwFl+k3rxUmqN83hzQEl/ITrUUxR+K6ZXwHu+xXq6i/pvmK/VwHi+lLqkQd/sKL7vAJS/Dzr7EV+yA2rQQLD+lHq3PrxoifpIAKS+lvrRdQYtD8hlAM9/BTr/Trjwx+rEgPO+qTqMf1cpurqCgOe+pTrM9QttP4hFQkM9hT3OTkYWxHDme6K9g7yt52rDMMzs/Ur+ULqiY8t6xMvp/fk+DfqE8LpFU8R2/j6+KfpfMH7FY0R/fkO+R/plcN8HB8dKPmb+ozo6I+j7y8oUvpF+9nn+I1/BEsvGftp+x/n+47+EmEzcvgM+wToOo7AAl8xwvlV+7fm9Y2KBBgyfvp0+/XlDZCOF0s2t/c1+5bn8I5X/XE7nfha+0vmtHAh9iTEJPk5+4Hlhm997UvE9fYn+zbnoZKr9H5BbfdS+1Pmx21f+Vi/xvcz+7Xlk2zG74vAme6K9g7yiLhlHXQskAESCQr2FPf6Qe80/J/+A0f6dO4muS3p82TXBLz68ut5Gjo+LxNcBPX7A+tHMTe7naztAwv76eqrEK+ql8vDA4/6a+tR3aWw6ggoAm76vu3zKRtV6cO5AWn6fOyDKRpV4sJMAWL6TuvGSbk3DuLIASL8het0TID4xplbAez7FuolMO6+gr9UAeD6UurEB2Owu/u3AlD8PuskRqDIJ6s+AsH6UuoZ+9miNekdApD6XOtr1OizRiGPAzz8F+s2O/vDOqsPA836pupo/UWmAusGA5z6lutV1P+zCyISCQr2FPc0ORtbA8OZ7or2DvKxnacMvTO09Sv5QuqCj0frAy+o9+L4OOoawvQVMBHc+Pf4qOmFwQcWbBH++Qv5IOmew4YcAB0q+Zn6jegRkL7u0CdT+kj73+f2jbEDBy8c+2/7J+fUjhESHzN0+Ar7Beg9jscCUTHE+VP7uOb0jUcE+DGB+nT79+UAkE4XNTa69zP7l+ftjnH9aTug+Fn7TOa1cAT2KsQn+Tf7g+WDb2DtTMT39ib7N+eaksX0d0Fv91H7VObKbUT5XL/I9zL7tuWTbKzvjMCZ7or2DvJ/uF4dbywVAg4JB/YU9+ZB8DTvn/YDRvp37hC59OjgZNIEvvrz62gaGT5zE1UE9vsH64cxSru0rOcDDPvs6u0QqKqry70Dj/pt63/debD1CCECbfrA7fApIFUfxLMBaPp97IMpG1UXw0cBYfpP68tJtjdU4sEBIfyH659MsPjkmVUB6/sY6mcw9L6pv08B3/pU6vsHQ7Db+7ACUPxB62FGwshEqzkCwfpU6lv7vaJF6RcCj/pe65PUrrNLIYgDPfwa63M7EsRUqwkDzfqp6qX9KaYR6wADnPqY63nUx7MOIg4JB/YU9y05I1v5wpnuiPYO8qmdnQyzM7b1KflE6nmPWuvqLqn34Pg66iTC8RUNEd749Pir6Y/BAhZLEQD6CPkj6abDgRzhHCz5lvqQ6ACQB+/HJ1f6Q/vh5/GN9gP5Lh/7afsp59uOYBIUM3f4CPsI6C+OhwNOMcf5S/u55vKNkgUbMoP6Zfv25TqQlRhINr33Mfua5+SOhf1XO6T4VvtP5rtw8PU5xCr5NPuF5YlvSu1cxPv2Jfs554+S2PRnQXP3T/tW5tJtLflnv8z3MPu45ZhslO+UwJnuiPYO8nm4Vh1qLJsCDAkH9hH31kHwNOOf8QNI+nju+7jD6M5kzgS/+vjrWxr+PawTUQT5+wjrxDFZu82s4wMO++zqKxGZqsPLugOS+m7rq91KsAQJHAJt+r/t6yklVU/ErwFo+nzsfSkkVUnDQwFh+k7ry0m+N5XivQEi/Ifrw0zW+P6ZUQHs+xfqmzDzvsi/TAHg+lLqIwglsPX7rAJS/EHrlkbZyGKrNgLC+lTqjPugoljpEwKR+l3rqtR+s1YhhAM//BvrrjslxHGrBgPP+qnq3P0MpiTr/AKe+pjrl9SVsxMiDAkH9hH3KDkpW+7Cme6I9g7ypZ2bDK0ztvUo+UXqdY9x6+Auqvfe+DrqL8L9FfYQ3/jz+KvpmsEOFjQRAfoG+STps8OLHMocLvmU+pHo0o8Q8P4nWfo8+97n9o3qBB8vIfte+yXnCY90E0AzefgG+wnoKI41BFgxyflE+7nm/I3lBlUyg/pZ+/TlfpDgGWs2v/cw+5vn5I6d/VQ7pvhV+1DmRo8nCsY7LPkz+4blhW817VnE/fYk+zrnipLw9GJBdfdP+1fm0m0U+Wi/zvcv+7nllmx675PAme6I9g7yc7hQHWUsIAMKCQX2EffKQfQ03J/tA0f6eu7puKLow2TKBMD6+OtJGu091xNNBPj7CuvzMV+756zgAw377upVEY6q28u3A5H6cOvD3SewFgkYAmv6wO3kKSNVccSsAWb6fex3KR9VacNBAV/6TuvFSbw3xOK5ASD8iOviTPT4FZpPAer7F+rJMPO+7r9KAd36U+pHCA2wFfyoAlD8Q+u+Ru3Ieqs0AsH6Veq0+4yiaekRAo/6Xuu+1FmzXyGAAz78HevXOzDEi6sEA876quoB/vmlO+v5Apz6meus1HGzIiIKCQX2EfckOS1b6MKZ7oj2DvKinZYMqzO39Sn5Repzj33r2S6q9974O+o0wgEW6BDf+PL4rOmewRUWJhEC+gX5Jem4w5IcvBwv+ZT6kui6j6fwISha+jj73ef6jXQFOC8h+1j7IucljxEUXTN6+Ab7CugojkgEUzHK+UP7uub+jRUHWDKE+lj79OWJkA4abzbA9zD7m+fijqr9UTun+FT7UOZGjzMKxDsu+TL7h+WEbyjtW8T+9iT7O+eJkv30YUF290/7WObTbQj5aL/P9y/7uuWXbGzvk8CZ7oj2DvJwuEsdZCylAwgJB/YP98ZB8zTZn+oDSfp47uS4oejDZMkEwfr46zoa6D3dE0oE+vsI6/kxWrvyrN4DD/vt6lsRhqrqy7UDk/pu68LdHrAfCRUCbfq+7dspIFV0xKkBaPp77GwpH1Vswz4BYPpM67pJwDfK4rYBIfyG6+VM8/gYmkwB6/sV6sww8L78v0cB3/pR6kUICrAm/KUCUvxB68VG6MiIqzECwvpT6rb7hKJ76Q4CkPpc67zUU7NuIX0DQPwb6947LsSXqwED0Pqo6gb+8KVL6/cCnvqY66zUaLMtIggJB/YP9yQ5LlvmwpnuiPYM8qOdkQyqM7f1KflE6nSPf+vaLqv33/g56jbCBRbmEOD48/iq6aDBFRYjEQL6Bfkj6brDkhy5HC/5lPqQ6LuPqfAiKFv6Ofvb5/yNdwU5LyL7Wfsg5yaPEhRbM3r4B/sI6CuOSgRWMcr5RPu45v+NFQdYMoT6Wfvz5YmQDBpuNsD3Mfua5+SOqP1TO6f4VftP5kaPMArFOy75M/uG5YRvK+1YxP72Jfs554qS+vRiQXb3T/tX5tJtD/lmv9D3MPu55ZZsdO+QwJnuiPYM8nG4Rh1kLCsECAkH9g33y0H4NOCf6wNJ+nXu47i36MVkygTC+vTrOBrqPcUTSwT5+wXr5jFMu/Os3wMP++rqRRGCqujLtQOS+mvrr90osB4JFgJt+rzt3ikZVWHEqgFo+nnsbikYVVvDPwFh+krruEm7N7fitwEh/IPr4Uzc+BaaTQHr+xPqtjDkvvW/SAHf+k/qLggNsB38pgJS/D7rtUbayIKrMgLC+lDqoPuLonfpDwKQ+lrrrNRjs2khfgM//BjrzTsfxJSrAgPP+qbq7v30pUvr+AKe+pXrmdR6sy0iCAkH9g33JDkwW+zCme6I9gzyqJ2ODKozt/Ur+UTqdo90694uq/fg+DrqM8IBFvMQ4Pj0+KvpnsERFi4RAvoH+SPpt8ONHMMcL/mW+pDou4+g8CUoWvo7+9zn+o1tBTovIftb+yHnJI8KFFwzevgI+wnoKo5ABFkxyflG+7jmAI4OB14yhPpa+/PlipAHGnQ2wPcy+5rn446h/VM7p/hX+0/mSI8rCsg7Lfk1+4blhG8v7VjE/vYm+znni5Ly9GRBdvdR+1fm0m0U+We/z/cx+7nllWx575DAme6I9gzye7hEHWYssAQKCQr2DffXQfY055/vA0v6dO7nuOTozmTMBML67+s3Gvs9lxNQBPn7A+u9MTa76qziAw/76OoUEYCq4Mu5A5L6auuH3UWwGQkaAm/6u+3gKQlVNsStAWr6d+xyKQVVL8NCAWL6SeuzSaU3h+K7ASP8gevNTLP4CZpRAez7EeqIMNe+5L9LAeD6TeoDCB2wE/yrAlL8POuRRrbIe6s1AsL6T+pv+5GidekSApH6WeuH1IOzaSGDAz/8FeulOwTEiqsFA9D6pOq+/f6lQOv7Ap/6k+t01JqzJiIKCQr2DfcpOStb88KZ7or2DPKxnYwMrTO39S75ROp6j2jr6y6r9+X4Ouoswv4VBRHf+Pn4q+mVwRAWQxEC+gz5I+mww48c2Rwu+Zr6kOi/j5PwNChZ+j/72+f8jV8FSC8g+2D7IOckj/sTajN5+Az7COgrjjMEZTHI+Ur7uOYAjgAHajKC+l/78uWIkPoZfDa/9zb7mufojpL9XTul+Fv7T+a2cOf1McQs+Tn7heWCb0PtUMT89ir7OeeSkuT0bUF191X7V+bObSL5Yb/O9zX7ueWTbInvjMCZ7or2DPKDuEAdaiw1BQoJDPYL9+JB+jTxn/EDTPpw7v+4EOnjZM0Ewvrr6zkaGD5nE1AE+fv/6oQxK7vWrOIDD/vk6t4QjqrRy7kDk/pm62PdcbAXCRwCcvq57dgpC1ULxK4BbPp17GcpCVUFw0IBZPpH66hJsTdR4rwBJfx+66dMjvjumVAB7vsP6lMw1r7Iv0oB4vpM6tkHN7D6+6sCU/w4615Go8hhqzQCxPpN6kH7rKJv6RICk/pW63HUsbNsIYMDQPwR63E79cNzqwUD0Pqh6pD9G6Y36/sCoPqR61/UyLMsIgoJDPYL9y45KFv8wpnujPYK8ridjQy1M7b1MflC6oKPVev9Lqr36fg36iXC+xUhEd74/fin6Y/BDBZhEQD6Efkf6afDjBz0HCz5n/qM6MSPgfBIKFf6RPvX5/6NTAVbLx37Zfsc5yOP6BN5M3b4EPsF6C6OHwR3McX5T/u05gSO7gZ7Mn/6ZPvu5YeQ5BmKNrz3OvuX5+6Off1qO6L4X/tL5rJw+fUmxCn5PfuC5X9vVe1HxPr2Lfs255mSz/R2QXL3WPtT5sptOPlbv8v3Ofu15ZJsoe+JwJnujPYK8pC4RB1xLLsFDAkO9gv38UH5NPuf9gNN+m7uG7k66fxk0ATC+urrPxpAPj0TUwT5+/zqTzEju8as5QMP++LqqxCbqsnLvAOT+mTrRN2YsBsJIAJz+rjtyCkNVd/DsQFt+nXsWSkKVdjCRQFl+kfrm0m4NxniwAEm/H3rfkxu+NKZUwHu+w7qIjDfvrO/TQHi+kvqtwddsPL7rwJU/DfrL0aRyEurNgLE+kzqFvvHom/pFQKU+lXrXdTfs3QhhwNA/A/rPDvtw12rBwPR+p/qZv06pjTr/gKg+o/rTtT5szciDAkO9gv3MzkmWwnDme6M9gryvp2ODLoztfUy+UHqiY9A6w4vqffq+DbqHML5FT0R3fj/+KbpiMEMFnkR//kT+R7pocOLHA4dKvmh+ovoyY9u8F0oVfpH+9bn/407BWovG/to+xvnIo/WE4UzdfgS+wToL44KBIYxw/lR+7PmBI7WBogyffpm++3lhJDOGZM2uvc7+5bn845o/XU7oPhh+0rmsHAQ9h7EJ/k/+4Hlf29s7UDE+PYu+zXnoZK49IBBb/dZ+1Lmxm1S+VS/yfc6+7TlkGy574XAme6M9grylrhHHXYsQAYOCRD2C/f7Qfw0BKD6A0/6be4+uVrpF2XTBMH66utGGmY+GxNVBPr7+eoeMSe7sqzmAxD74OqCELaqvsu9A5T6Y+s23cawJAkkAnX6uO23KRpVu8O0AW/6dexIKRVVtsJGAWf6SOuQScs36uHCASf8fetVTFz4tJlUAfD7Dur4L+2+m79OAeT6TOqgB4Cw5/uxAlX8Nuv/RYzILas3AsX6S+r2+umia+kWApX6VetX1A20gCGJA0H8DesNO+3DRasIA9H6nupJ/VqmM+sAA6H6jutK1CS0RSIOCRD2C/c3OSJbEMOZ7oz2DPLBnZYMwjO09TH5QuqQjyrrIC+o9+r4NuoTwvMVWxHc+AD5pul/wQUWmBH++RX5HumYw4YcKR0o+aL6i+jNj1bwbihS+kj71ucAjiAFei8Y+2r7Gucfj7sTkjNy+BP7BOgvjvQDlDHA+VL7s+YEjsEGlTJ6+mj77eWCkLsZnja39zv7luf3jlH9fjud+GH7SuaucCb2GMQk+T/7geWAb4TtPcT19i77NeeokqP0iUFs91n7U+bBbWf5Tb/G9zr7tOWMbNDvf8CZ7oz2DPKYuFMdeCzFBhAJEPYN9wpC/TQQoP8DTvpt7ku5eukgZdcEwPrp61QafD7uElkE+Pv56vYwHbufrOoDDvvg6lcQvqqsy8EDk/pj6xnd57AaCSgCdfq57cApFFWbw7gBb/p27FApEVWWwkoBZ/pJ65VJwje94ccBJ/x+6ztMPviimVgB8PsP6tEv6b6Bv1EB5PpN6n8HkbDT+7UCVfw2691FesgbqzsCxfpM6tH6+qJd6RoClfpW60HUL7R6IY0DQPwN6+c638MwqwwD0fqf6iP9aqYg6wQDofqP6y/URbQ5IhAJEPYN9zs5H1saw5XujPYM8sKdpQzKM671MPlA6pKPG+sqL6L36fg06gjC6hVtEdb4//ik6XTB+hWpEfj5FPkc6YzDfRw6HSL5ofqJ6M2PSPB7KEv6SPvT5/yNEQWCLxH7afsY5xuPrBOYM2v4EfsB6C6O5QOcMbr5Ufuw5gKOsQacMnP6Z/vq5X6QrBmjNrH3OvuT5/iOQf2BO5b4YPtI5q9wNvYWxB35Pvt+5YFvlO09xO72LPsz56ySmPSOQWb3V/tQ5sBtcvlNv7/3OPuy5Yxs2u+BwJXujPYM8pa4Yx18LEsHFQkQ9g/3EUL7NBSgBARN+m7uU7mW6SNl2gS++unraxqBPskSXwT3+/rq0jATu4is7wMO++HqMxDCqpHLxgOS+mTr/dz+sP8ILgJ2+rrt0CkRVX/DvQFw+njsYSkNVXrCTgFo+kvroEm3N5XhzAEo/IDrKkwo+JWZXQHw+xHqtS/ovmK/VgHl+k/qawegsLP7uwJV/DfrvkVpyASrPwLF+k7qr/oIo0HpHwKV+ljrLdRKtGIhkwM//A/rxDrSwxirEAPQ+qDqAf17pgXrCQOh+pDrHNRhtCQiFQkQ9g/3PTkbWx3Dle6M9g7yw52wDM8zrfUu+UDqlY8V6zIvoffo+DXqBMLsFXgR1fj/+KXpccH7FbUR9/kU+RzpicN+HEYdIPmg+onoz49D8IQoSvpH+9Pn/40MBY0vEPto+xjnG4+nE54zavgQ+wLoL47eA6UxuPlQ+7DmAo6pBqMycfpm++rle5ChGaY2r/c5+5Tn+446/Yg7lPhe+0jmrXA99hHEG/k9+37lf2+c7TjE7fYr+zTnsZKO9JRBZPdW+1HmvW18+Um/vfc3+7Lli2zi74DAle6M9g7yk7huHX0s0AcVCQ72EfcXQvs0GaAFBEr6b+5RuZ3pHWXdBL366et7Gn4+uRJhBPX7++rHMBC7eazwAwv74uolEMWqesvHA5D6Zev03Aix5wgvAnT6u+3lKQxVeMO+AW76eex1KQpVc8JPAWf6TOuwSaw3huHOASb8gesoTB74k5lfAe/7E+qqL+O+TL9XAeT6UOpdB6Cwmfu9AlP8Oeu0RWDI+qpAAsP6T+qi+gyjLOkgApT6Wesm1FK0TSGVAz38EOu+OsvDC6sSA8/6oer3/Hqm7OoKA5/6kesU1Ga0DSIVCQ72Efc/ORhbH8OV7oz2DvK+nbAMzjOt9S75QOqSjw/rLC+h9+j4NeoCwuAVdxHW+P74peluwfAVsxH3+RP5HemFw3EcQx0h+aD6iujNjz7wgChK+kf71Of6jQgFgy8Q+2j7GOcXj6MTlzNq+BD7AugrjtcDnjG4+VD7seb/jaMGnzJy+mb76+V4kJ4ZoTav9zj7lOf3jjb9gTuV+F77SOaxcEH2GcQc+T37f+WFb57tQsTt9ir7NOeskor0jEFk91X7UebBbX75T7++9zb7s+WObOXvhMCV7oz2DvKRuG8dfCw="}
  },
  M9 = {
    names={'weapon_hand_r','arm_lower_r','hand_r','finger_pinky_0_r','finger_pinky_1_r','finger_pinky_2_r','finger_thumb_0_r','finger_thumb_1_r','finger_thumb_2_r','finger_index_0_r','finger_index_1_r','finger_index_2_r','finger_middle_0_r','finger_middle_1_r','finger_middle_2_r','finger_ring_0_r','finger_ring_1_r','finger_ring_2_r','arm_lower_r_twist','arm_lower_l','hand_l','finger_thumb_0_l','finger_thumb_1_l','finger_thumb_2_l','finger_index_0_l','finger_index_1_l','finger_index_2_l','finger_middle_0_l','finger_middle_1_l','finger_middle_2_l','finger_ring_0_l','finger_ring_1_l','finger_ring_2_l','finger_pinky_0_l','finger_pinky_1_l','finger_pinky_2_l','arm_lower_l_twist'},
    draw={dur=1, n=16, d="AADcBMHp4fMr8bYphWRXBfnx6vyrTnPyB6I/BEbsufNZapjCCOV7BkHpkfTaCdiD6AeTBSLpBPXIAZ+Epg3xBCbpW/VCsLmj7yOwA9fqffLxEcfbCZ03A5rpnfJPDRzZNqcHA2fo7fKK+9DWJdNmBZvoQvK7KNiMiwB3BL/nE/Nm1n2OUh67A3voWPNan7q6oS0GBsDoBPPQGXqIMQSgBBToEfT6wkCWkyAZBAHpFvRIr22nNCpbBvnox/OeDRyFQQIFBarokfRW2z+LRxdTBD7p3vRZqEGupClXBfnx6vxjLuAoTqpb7Oj1jvmHl6xEehoJ8KTsO/WLUOjquK6/8fTrhfSBiSwoaRLD8j3rCfQuluxCgxZA8zTqh/Penb5NPRiY8fHpivKtV7PsyLcT8uTokvE8UAPb/MWH8vPnT/GvRDjLKdek8LDplfJgS+Dg3LUI8Q3oxPHCQazRNcZi8Qznw/G/NODEjdnX74bp3PIcOYDd17D87//nffL1LwnTRcJC8Bfnn/KnJJ3KfdYk72rpVPMnKarTVKoB72noTPMFGyXLFcEh78PnlvPcCpnGj9xb7Oj1jvk0qnxIRfNDAF0E2+on8uz9rAh+ZWsF/fHl/AdQsPb/oDIESu0s87WW4D+CIMoF0em28tgERIOq5ssEtOnk8kf9/YJL6xoEs+kY832rCaSJAcoDw+xQ8VspWexRlCwDuevB8G0mQOZunM8Ckept8CIXidfowzwFlOpB8HQmA4oy5AgEq+lf8FzSRYxv+VgDVerb8MqbV7kOD6oFNeoR8ToXSYYb5fwDdOlp8fy9w5VW/JUDWurQ8WmqBaZOCNQF+eng8U0KG4WK4VAEoukw8pvXe4pe8qMDJeqh8sekLK2oCGsF/fHl/NlAOhiro7Tsa/Uc+bOYDkVwHRjwTOxG9GxRTOmNsNTxm+uj896IrSfwD93y4+o183OVmELyE2Hz2Om98hmdgE2uFcPxjemz8UVYzur3uUnyeejI8DJQpNilyMHyh+eU8NpDl8hC2s7wS+m28d5LxN4NuD7xouf38IlBLs/kyJrxouYE8awzOcKv3ADwIen48ZM5Ldvbsivwl+em8bEvatDQxHTwsubU8Y8j5MeR2UnvBulq8rYpUdEyrCnvBOho8pwakch7w0nvYue68nAJJ8R837Tsa/Uc+QOsV0qb9YUAmQNt7ozvbBB542dUgAUW8lj8UlKdALifEgTQ79DxcatORQEnjATO7Hbv6A20bp0+jgMG7YTvNOy9kA3E3wIy7arvnqcAuJraAASN8PzvVDmh/8eOPwM+8O7ulDie9leSpQKd7wfulS3g3Fau5QTi7uPtgexMbsk8ewOf7m3tVcifnJjO8QIl7zHuvZ1yykbr+QQC7ljuoPpVb78+HAPw7SbuN7a4qBLT7AKR7v3uEqfjtwvh1wRX7d/uLQfCbAdDRQOI7eXu08wunD/IswL17YjvP6RJv2PigAUW8lj8bVIOALifFe0A9Xb4FZqFRCgiLPBC7MvyAVRo6Z2z9vGg60Dy4ocfJSkNC/Py6t/x5ZNfQHoRnfPs6W3xUJt7S2MTEfKV6U3wU1ri6e69rvKC6HDveVFE1p7NMvOT507v1kMYxUHgH/FL6UPwCE543fu7qfGj55TvrEKKzPPNDvKo5rLvVDOtvufiT/Aa6Xnw3zt82ae2kPCR5zPw3DCPzQHK4vCy5m/wQiNVxD7gk+/56OHwJyyYz5Ovf+/15+TwmhvJxXjIpu9Z5z/xqQgFwSzmFe0A9Xb4qK5STOr5yADfAl7ypO08F5naGUV7BXny0/p9U34M95/oAx7zF/DRvJNO+CZqA5bwO+3zH2xlt0aJAhHxZ+332t6a1rrvAWXxoe1soaHKd9ACBCz0be5EyYf+l3MrA0f0Zu0nNr344IxiAgH0dewxLKffMqBSBL3yA+y0/09qj0ThAvryoOsRvJyrT8OKAnzzg+wYnCXdyeAmBM/xT+wlDeNoREdYAk/yP+ySrOm5j8hfAsvyMu1XoSTKUNbXAx7xueweGRNkIktmAr7x5uzVv/Sql73+ATDype03oNvRhtd7BXny0/pOrLj6smD37Cb1MvjEmnZCqib97/zsr/FTV7vtEbbV8YPsKfEnh1ogOQ338u3rxvAKkuk7WBKe8/nqS/D5mD1HlxQg8pnqGu9AXW3sm8HZ8pbpPu4wVHnWoNJt87DoJe5zRVLDsOY08T/qBe9lUaPfq7/k8aboU+5+RXfMTNNa8rTneu7HNNm8Bupn8P3pMu+gP03bqrrL8Hzo5+7jM1vNNdAv8ajnK+/iJJzCx+ir78npku8GMFvRHLOu78XokO+BHqHFvc7j7zDo7+/wCb2/SO/37Cb1Mvj6sOFM1/4LAUMCTvYM7JAcv9ZcOGQFXfO++MOsGOlkXr4DdPZ07v/LH1ZGJ3UCe/Ro6/AuD12mSboBHfW561kz4FvXSD0BiPUM7PGc6NrMzPMDq/fp7NDNEvuvciMDMvj/6+jNOgI4dUkCYvgY6y8sPOglkboDhvZW6hEQKmYkSFsCHvcj6jayIbmOvjUCkfca64abou133F8DoPWM6uEcsmIAS7sBgva86h6lDcmUxPIB2fa4616dRNoK0vMC+PTq6kUoRVwsTrUB3fVQ6zm1H7hYuXoBSPYk7IWdQeIV02QFXfO++FOtNvDXX9rsVPXo9xScZECfK7Hv3+2H8LZaTfPpuJTxl+0F8J+GdhrWDcTyIe2h7x2QUTbUE4LzRewa73CW4kFtFhTy2uvZ7VlgrO/txevy7+r/7BtXztac2JHzFOry7PdGM8Fq7jHxb+u47Q9VfuIdxAvy7OkE7YxIe8zV2ZPyBuk37RU2s7qu8mnwGevb7cNDvt2ev/fwpumL7Tc3Ps3p127x4Oja7XUmn8BB87Dvz+oy7k00tNOjt9Dvzekr7rAhkcWy1hXwQ+mQ7iALSr6c+trsVPXp9wq0qk0nBE0B9wFM+f3qciQW0is2TwV29A/3fK0w4pFcoQMO+VrtONK+VG8tNgKL9xzqBySnXf5NYgEc+EjqcSZiXg9NzQB7+Hvq/Ks0xCW/zwN4+v3rvcxW6q5lYgOM+1XrNswt7S9o6wJ+/Kbqpsll+DpwfAOx+Urp6gdZYvNKLQJI+tHoUsMbr2+znwHB+pzpo6iu0EvFHgPH+GPpRBOmYMVOcAGY+UHpZbUMuvm3MQEE+jPqZ6wTw3HBsgIW+Kzp/B21WxxSWgHo+NPpZcROr9Gx1QBW+YHqDqtHyVDCTwV29A/3hq4w6Ylezex09Yb3PZ2sPRQwju/R7l7vkV78+IW8evG87uvukYY4FMANtvJo7orukY5GMNMUivOo7frtOZQHPOEXMvI67aTs+mN/8hnLKPNo7M/rWVoi1lff3POZ69TrQEiyvab2WvG/7HHsTVnd5FLJX/JW68Dr6Ut3ywfh9PJ86gPsGjczt8X7mfBW7IXsmUir30zFUPH26jTs8ToMzFXg1vFA6pHs0ic8vUz+5e/268/sYjmm1c28IPD56sPsUyV9xEzfcfB86jDtGwyTu1MGzex09Yb3FLehTWAJkAEPAiv8CevhRD2zcyJOBQr1YvYUrqXedVuZA1z6D+2/6Ks5qEauAlT7dOn18q9IJ1QpAtz7wugS7vVLnU7UAS78NOim7MxPfkvKA1L8+ex45TzFvT7sA4H9k+3B6QLENjkfBIr+QO7W72PCFjDUA379aOry60gxH0noA4n+UOnD78c31U7BA0T/iugg7DU9JEqKA7381enm7SU861AWA+n9cugh9StBtFK2Apf+uOe28ypFtkknAwb8i+n08ZpColR/AvT8cejZ80pJylELAnf9xue676pOt0lOBQr1YvZar4/lsV3m7HT1+PZOnbU58TLo77TvQO5GY9f9/MDa8crv6+1Vh3sOGAwg85Tvl+3tjYkqnhQJ9PLuA+3xkmY2TxjO8pHujutpaObzAtHh89ntx+riXYPTIuab9BDt3ur+SAu4Hf4C8g7uQutZXt7l784t88DsmeqHT5LI8OfD8+3r7OqEN6qxvANI8ZjtP+tuTkXgE8sh8kzs8OobP/bINuiq8qHrXevLKL+3+geX8CbtdOuMP4DW1MHp8DDsY+uBKbDBAOc88b3r2evBDPC2OBDm7HT1+PZEubZL3Q3TAXoCi/5S64NGHZff62IFXPUQ9vStM92tWrwD7frf7HD7PSytSwMDNv3d6Sr6lDrBUcYC+f076RX1gD4dSqsCdP606GDrrUCgOxwEwvyA7S7v37g1NSgEvf1n7u7xpLjGMj0EnP5N76nyvrhsMlQExf6H6/f4Yh5BQOgE/f/Z6q33eSOYPFYFzABJ6uL0qyn+NP0DTf656sf4MCsWSyUE2P+s6bf58i7mQlcEqQAF6XH4ZDKbM4wDyP0y6s/6SDRtUFoDC/9D6fD40zqCSEsDvP+b6JrwtD+4NmIFXPUQ9kmvEeQGXS7tYfUp9mScNDRjNMrwq/AO7TZqswIpxsDy2PDs7MiKCgqDCA70ufCu7C6QcyXREwn1OPAU7JKUGzHFGPLzGPB66vZuOPS41h31fu+86Qhj4M5Q6tD1r+7Y6WRK26+xADLzou8F6shlBOZf03X0cO5T6QlVxsNO6//0le2n6dY4pqkMBn3yLO/c6UdXTeD7zmnz8u176d1FCsQU7OfzQe3s6Vwrka/EC8zxr+7q6e5Ig9djxCvywO3D6akwc73v6XXySO066mYPtK+QEy7tYfUp9um6v0fzERUC7QKW/2PsEdWhW5U/jAWL9ez1Fa0T3flZDgQL+6vsJABrKdFMWAOX/d/pQAeBM2Nh2wJs/ozpXgM+OEVdiAL9/j7p7QOkPKZddwTP/HLtuOjmsx1CJQTp/SHuveVXtfBFzAP8/q3uMNeHvI1TswT7/qfrEv4nHLpASgU+ABPr1PxoIUk9ugUYAZTqoPeBJwYvWASW/tDqgv1pKDBMhAQ2AObpof6GLCJEuAQUAVDpnf2qMPU05AMf/kDqEwL+L6dXiwN//4vp7gEcN2JTVgNJAAzpCPzlPRJHjAWL9ez1Wq7m41VcmO1c9Rn1fpvhLSM17PHW8cbrOXFgCAzL4/P/8djrsZKVB98ENfXp8a3rNpc+IR4UOvaS8QnrA5suLNMaRfXs8WHprXWI9FjafvZ08aHoYWgLylDpHveV8KTox0t3p5j7j/Sf8cLox23G5ujU3PWR8O3nVls3v83oT/ag7yLo4DqXoUAA3fM98WzojmGL4YLP0PQb8N3nbE6Fv8PpOvVS7zjopS8Rp1IHK/PF8EroBVSp2k7DjvPk7/bndDooulnmyvNW71zo0hQQqK8OmO1c9Rn14Ly2QtkVWAIjBAP/C+xw6vRG2E7SBZz17PWWq7fdHFmYBNv6fOzV9cUqZkz7A/n8VOkZEoAvAHIbA3v9a+ntDx8zknF2As39d+lQ3xfSEI/ZBLv8DO1O3Pm3+FQpBN79Ke3d1NC8r1p3A+b+/+y3vo3SLGQeBaj+/+os+e0hUU1QBfz/Tepv+54nDlRBBe4Ay+n598ot5k/aBCT+MupNAEItmWP9A6j/hOnPDW0wmW0wA1oAcelZD4k2sWp4BJT9q+mFCpwsJG9IA53+hOlREh4x3XJrAgD/pOkX5wDMvY3SBZz17PW3rHnkbFsj7nT17fPmmownKzUu8x7zluqzdCQNts0m9SXzvOrtnY0I/gJ39g3zk+pGopUfCRZ+99zy4em/pVUpbh6a9rvzY+j5eGr0FdrT92Hzkud5akDG7eJZ+HbyY+eOSoihhvDm9arzsedbct7njNIr98XypebAXl689OCD98PxpeYAO2acpvQ09W/zP+ewaOPjNswd9mzycOa2VDu9FOJx9ozxoObQMomh3Px99A/z+OYLXJHf5b7a9EfybuaoQru5t90I9aLxtOZiGpajLgQj7nT17fMXv0s9JxmbAp8EEf4m677T2C/TVTwGk/UU9oupnd7LV2YFe/pr7GHWuxgtVKQF+Pvg6OL/AMtzjKcEwvv66HkAWsgqj/sDhfsW6STfNdCLuccEWfyV7K3QBrQjW9EDDf3760g5JkQmpBIDlv0h68pRsCLYr1IFFP5r6jffXicga20Eyf5s6aXtKjXGcmcDwv4Z6YsJnMPdkZ4Fcf246SvwzzHRdM4DU/1F6dLqbcpupGgDqfz/6d3k3ck9tbUFvfw76YoFXdC6iSYEd/wx6ef0AMuSmY4D4vup6Wji688rwDwGk/UU9tCp2OCfWLfur/XS8qSawCGfNGb0a/Sl6a+LavGrMl32RPS16RCphA12Aqr3HPR46TauzyE0GKf4BPS06MqxQyrIIc33SvWB58qHpA27KfX4APWS5jBoysKZ2Vn5FPQw5qNFHJ7D4xT3cvXY5llymecXzTn4rvST5btdobqK1nD4qfNd5eo3ZJqa51r2YvVj5sVqh+UCxib3f/RZ5YFWurye12P3kvNa5RAzup9P8Jv1JfUQ5r1e9+M0uOL1efRa5YJGrbue0gP2xvN75dgdTaOY97fur/XS8lrBDziuG90CMgSj/I7qV7IYECNVYAYy9YT22ajG365XqgXV+bbsTbgj+KhWEQd9+4jp+in9w3mcaAbE+kPpjSlzvwqi/AUx+ifpFfa0sBbYSgQf+yPsZjNcTzS0qQNH+/jqsT5nRqK6awNn+7/pl1gnIBXbDQUK/TXqyT6w0zyaSgRS/B/pfBXYsTK89gN1+6vpJ+zSscLz7QWw/OjpJzjzzLeb5wR9++bocwTzr2fHuATW+rjpVfdbrYvekwYq/LLpPy6/ylWanAUL+yDp2xastu+0SAU9+oXpS/TVsLLlYAYy9YT2SFZwNWGzPu/39e7xtZpyHfkzYPV+9fjobo2X8OkyVPc39e3oMbJxEWUCnfgJ9Z3o97d8I90ZkvkG9c7noLvfKjMkxPiJ9uLm1InbDvYs3flS9t7lVGVWwR7SJfpv9VXlfUFHnczZCfjZ9kvm/XAM6NbIFPk69t7kNlzKulzOM/k99YDk1DXAml/dS/fo9tzlD2ue5z/B//cq9qjkZFcWvirPK/g99YHkDDRioNzlhfbG9ofl91+26dmyvfZA9q/kUktEwbzH1faJ9aTkIiaYpvnoPu/39e7xScMMNFMdIANTBF/7QeoSn2L1S0pjBsL0B/fZqLngE1iqBTf5JO1YqQzeJE+NB3z7q+poSXzGbrFkB5T6O+qXSILAKrhNB+b5BOrgDbWdvupKBOr56etWMUdM78kzBOT5lOpQPM1Do9R3BP75W+lGVUsfpv4GBRn8RursWnveO68fBTb7DukEMveoINPwBEL6gukK/qCbXQQBBiH8Z+pzVfDT0bEJBrL6M+mHH7mhG9zHBfn58OlTDuaaLvHTBuj7ieqdTOfNGbCwBov6vun3M0+u7suNBqb5DuoZCZycSPhjBsL0B/d9Tg9IfMSu7zb2TvHUmo0aWTMd9kH2i+ivj7/wTTMM+OP1Yui4uUUVQwJO+a/1/+cpwHAl4xo7+rv1KOf1w/IruSV8+WX3euZijMUPyC+H+kD3ZeWIYirB2su6+mz2vuScPhueddHB+NP39+W0kKgVojq8+Wb3beTCXPO+58bT+X324uOoOSyfpdIA+Pv3k+VTa0jvsbyn+In3NOQRXhbKHsTa+Lj2wOP7Qz+ss9M39+/3Q+XLYJ71pq1g97H3SeQXViLT7bd29xb36OP9Phu3mcyu7zb2TvGjxDoxTR5jA2oEGft16mybc+/3RGUGg/RX9wOpzOBCWKMF+Ph17ainPtglTI8Hb/s262VPfMimtYEHiPq+6pBOMMJ1vH0H2vmC6mATJJsx7VQEmPkf7GowrUwBz1AEmPnJ6g07u0St2Z8EvPmU6QNUOCLFAgkF3/ua6uRf4+His08FB/th6fA3jqji1ikFDPrL6X4CHpgPBv8F+PvS6tNardZ4tj4Gk/qY6W4lPqAw3/oF0flL6psTYpiE89EGzfsG62ZS+M+ZtNsGdPox6gU6Eq7Yz8IGjPl46g8OppmK+mUGg/RX92tM70rnxwbwZPbc8OiatBjbMqf2wfZA6LCSt/LWNIr4SPbt51/AuRoTAsL5C/Zw5+fHLClwG6P6IPaM5gfM0i6eJvj55fcZ5hWPcwusMQD79Pf/5NCaQTS3OUf7VPcr5KVKmKq2xj75bfiv5XSSgwwDPTr6bfgY5M9j4NAxv3X60PdB4wBPfrOUwnv4rPhd5RKWhAU8RxP5qfjm4+FkQt9zuVP5Lfge455YXMYuv633tfgZ5VuhKAAPVsb3wfgW5NhaleV5rNH3Y/h4421Pic0EtgbwZPbc8HzFZi/RHqUDYARO+7/qaZsF8hJEcAZo9H33Uamn3w1YoQUZ+bjtx6hG2i9NiweE+2rr6Ew9yPiycAef+vHqIkwGwq25Ygfy+bPqehGInOPqSgTK+XPswi8PTyDMKwTM+R7rNDqWR7HVXQTu+ePpyVPPJrD7AwUN/OzqwV364EexNAU3+63ptTUdqRvUCQU8+hfqDwGzmR8E/AUd/BnrllgP1r2zIAa5+trpRCM8oaPc3QX4+Y3qwhGsmUHxzwbq+0PrCVCxz96xwwaT+mzqvDefrgfNpAar+bLqZQwVm1H4cAZo9H33v0zFS7PIRPCA9prw8ZrbF5oy+/YB9xLoB5Zv88021PiB9pbnAMYHH1MDAPpF9gDnX84ILCkd1Ppo9hLmwtL2MIYoNPo7+NTl0ZHTANUwRvua+NTkdJWtHoU6x/tf+OjjhaEXOpI/efnS+ILlGJWeAp49evo8+fzjXpiiG81D2PoC+QPjP179zAa6tfgf+UPlzZil/p1JPvlm+c3jlprQE4hLfPks+ejiDV/p1/a14/c1+Q3laaSU/JJY7vdg+Q3kXVlN68in7fcc+WLjbVC71MGuRPCA9prw3cWLLgkf6ANSBJP7Fet6nGT1x0R9BlX0n/esqVbeyVegBUz5/u05qifdkU6FB6T7mOuBScPHzK9YB8H6IOvHSKvBZLY/BxX64uq/Dl2eTuhABA/6zey6L7dQCMkIBBX6fOseOmpJy9EiBDb6PuocVEkpoPX/BEz8P+vTWp/fHa4UBXb7/umZMtCp2tDjBH36aeoC/96b7AH6BVD8X+uBVRvVc7D8Be36HOo+IIiit9m5BS760uomD2ibs+7MBhP8fevJTC/Pmq6kBr/6pOqRNE2vwcl+Btj56+oNCgyd1vV9BlX0n/ceTbhMp8lZ8Ij2hfDwmpAXgDIY9xX3BejzlyXxxDbx+KL2fef7yfseDgUd+nT24eY20gkrTR/v+qr29eV31osvzypM+n/42uXck7r4ny5l+xH5/eT4k2wQKTgF/Br5HuSfmUYn0D6P+Rr5leWallv+fz2R+q/5HuRgmH8VZkT2+pj5IuOEn4grx0fK+Gr5XeW9mZP730lQ+c357OPSmpwQgEyN+aX5A+OIXxrbU7T494P5KuUrpf74r1gB+MH5LuSkWfXu4aYA+In5fuO3UTDYIq1Z8Ij2hfD4xT0uGx8="},
    inspect={dur=6.2, n=94, d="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"},
    cut1={dur=1.16667, n=19, d="AAAgFP0Bvu5f+zg1giGkCrX5fvWUkMTf1zHVEN7/B++f834d9RUJE60A+ut1GSkbYm9sEncBKOxrGfYdiHLpEfMBTuwa2Mj1J5BKEgIBt+8CrKrPLDe/EjwCdO/bpjnbRT8uE0YD5+7tnwYFI1GGFGQBB+5RBB8q6VCAFMQCZe3hIOAhD3aZEyMD1u1n1Brwr5YxFAcBK+3PDUshFGlKE6gCBO3z2cLulIl+El0CqO2518Dw75KwE8wAguzIEn0Z6G7FEhQCo+zhHZEWXHrrETMCD+1Q26vzi5WkCrX5fvX8poD6GTt97EP2CPx9sTk6bk996pny//E0sewGqGOI6/jxcvBHsg5C5yD764LxR++dw3xSrDDU6zHxE+5vzDZYPDeO6qby4u0JqWILcVx36qzyX+yhUhfjO6NN6jryaOsOSg/TqKem6fzyGO58TPfvo5od6a7yVOwQR1rgcZ3J6BLyhev4PV7SV6Xh6Bvzdu7uP8r1vJIi6KXyJe1VPIfpi5jI5wTyhOwDNkneB6Mv6A/z8+4NLkv1p4p657fyTu5zKWfqT5Qj5yjyAu68ISDhDKZ97EP2CPzXvspSVzVDAEgFN/3y4djo52+WIX0Fjfjz726klOg9VsMFzvuV5b/djV9hJZUDivqt4ppAhFOjRxkDTfsl41xEF1GmR8oCy/uR43KXU+73zBAGFP0b5MXXBf+JcUwF4v1f42PY1AREdmgEXv6i4oohX+r0iC8FS/yK4VURi2n+PugD/vwi4ROuHLjUv8QDmv0B4siWeu/71qIEf/u/4cEvrFsfSlUDvfxC4hqcHNvuxMQD6vw242aY0u1s0RwE7/ok4ls6kFNXTDgDEfzK4lOoocfKuTsDcvyr4+mZGfYL0n0Fjfjz73mwJhNJVyjsHvmqAuzDAER/WIDmy/UB+lDIhBBPcLfmC/Ux+BPAXVUrKpPmjPT29qHV62G1NuflSfTv9RbgmGW7O+fk7/U29jy/GhUbazfkAfbe9PI63963k5zjnvUS9BgyitQVmDrkaPbC9rvLGxascvviPPZe9S0uCuBTj0TitPXK9LQl19cll7PjpPZl980mnvP+hm3iVvaD9mUjzuyRi8HhyfUc9mEe3uZllUTjsvYg+KMTSPWIglDifPbV9xwQnfFiis3h/vW692ALCO8QmyjsHvmqAtfNfV5jO4UA2faN+cHhEu/9eAgjNP4a9hLuG77l7RpsIvlu+L7ky+S7bm0q3PXu9mTjsrBOqUrOo/W49/3jsqz8rUnPjvU++HvkW4yh+O/qmviX+T3j0/SwDZt4ivdV+u/iFvegD5p8YfbA+rXiLQG37YiFm/ab+IDh9B43cCk1RfVG+cDhZqC7vOvZkPXw+YviE46a/Of0RPbT9wHilcCBoMvHVfUX+QXjcY8J44LiLfZY+Z7jO47N+RTvCPZK96Tin7V2qBrIiPV2+JPjMZkZzBrV9fXn+E/kjY8jAxLvNP4a9hLufseAIK1o8u7B+8kIKdnGS9BeReZb+bICM+NVGWF3leWl+PwARtLdZI8x3OQ5+PP/CuugbDU6yuMe+E7/nPbsbW09S+Pn+ef/qdnbHY10IuIk+vf+VR9u3EmJMeHl+YL+thaL2DWN/uJ3+qkAief3GmV6R+GP+uz/ExKp4YOGTuAv+rf/wAra37KN1OLD+nQB2gpa8jOBReG3+jAB5QeF8R2EaeBO+h8BlQRW8aCMweLd+ksCZvc/9rKAv+HV+m4CTPU0+huGKOFx+pEC//OY/qyU8u7B+8kIat8xZ+U/yAAa6S/2A+xZ8qR9CxS79Y31UfPi5FAMbXzc6771x+595cV2Gx1i6CP0a+6Uqiam1uBG6BD10u65payraeFK6LL1Ku9ThUX8N/UX64L2Ie1y+sogm3X/6TX30uwj/9MhYnnS6J73sOwd8rngxojP6Dr1EOxf2UKLi9yS5wz2XeyTlwG/k+oI6Nv25uw3h+8DNP6O6J/0zey5uTqcONrT5yf2l+34h1blh+/D6IH29O3Ohm/+5vht6Ef0le01rzikddoc6K31QO45kf3LmeSp6ET2w+7lh94Hffe79Y31UfNm6NU6U26b8mP9KAwj6z5QOWFk6CP8qgij+bMfA3gU55b7TAdn47Bt5DT/5U/7kQbU/R1xUDrG5GT7UAbZCV5wETzK5Df9/QYo8B0kM3dw46j9egYWCGvbpYVg4pL9XAbr/9Tcw4jZ5M39yQeO/iQem3sG4y/+pgf++sLjF4T94fj9yAfO9CDnMYoB5Rr+lAieC14OdH5140/+1wja8Yr1v4KS4gr+Egn07+v5mok55TL+ZAmCHqMI3ntU5FL+2wmX4CwBCYfD4wb+MAoM4uIKA5Ob8mP9KAzC7qtrkUELAR3uOujq8v88YpBx8uX3wPFk9vAQGeKqjTvwFOqn9Y64mGRQH+3uduaG9YnT3YpY6S3uEefX9ZjME45T7Lntjecf9rCOysyNAjvv7+n182QUkN6Nhvvtoemc874PhNsKid3sE+l385P+6dd9n5PuVucS8+IGv4Mg5RrtHedW86S1PJwv+d7sD+jJ83qMCNdgDcnuyube80jlL4dn5CbtaueG9ByaZ7g6/YztWujV9OyOfM8aCObuhuau9K7YkYrq4qftVuc59bisF6Qp8prtL+ip9TmMhtg4B+X3wPFk9o8c2MSwmZnzBv7EDH3yQVLUYAzpif0yCkICUyMMdofnGf0ECf3rIHGzM1jm6/xuCAIHbnIhOBzlH/1TCCQTtHB5OWXl8/7vCBH52ScOdgrkhP+TCF0BQSYievfiiv+XCGb2Td0NiJzliv+zCYQHiyAyetTjGwDGCcjxbeNthM7iAQAJCs/r3uhwieTl1/91Cv0TyQ/HfGvkNQDmCmjp5vUpg4vjCQA+C9bnCvy8iDfm7f88C2Em/wgteWflJgDMC/fY7QLwh9vk6/81DD/boA4PkpnzBv7EDMv1sm0aQE0BMfHr5gbyhEPqnMjTpvpM8Dr2vxFb7s2NzfP858L0a7keVu496vKC5F/z396xkUnYOvLE5BL0ndlglEjd0/H95KD0wJ1ZyPwIYPJL6G7zzQh1/O+BH/Hh50LzMgih+p2FFPAy5yPzGQU899ygyPEq5qzxEQ75jwrMevCU5SvyMcQeoP3wUfA35gTzX5x/0toWRvJp5RfynvBJkc/Q1fBd5UnzoKmvtvn9M/Er5uDzUJ9WyjoPpPLj5KryPuNWk3DRhvEi5cHzp7vgpnzsgvG25YT0Y5xe09cQpvpM8Dr2aRfG4XeQZ/FJ/rwL8OrHUjVeZ+fL/YEHxvegJCJ0FeZL/SEGMOjocI0tAeUW/V8FOwMpczw0z+NN/Q4FaQ/dca82CuQp/5IF4u62KUtzxuK5//UEyvdrKl14t+HD/8wE4f4O176IJeTO/1EGOv1FI/V4Y+JmAA8GOfts3rWEVeFVACkG7vPa4b6ITuQoABYHewn7EjR9yuKUAEIHC/OO8A6C3uFxAHgHJfDJ9ACHgeRLAOcHDBz4C1t7nuOSAE8IJeJE/e+EAeNgAKIIleK4BneOZ/FJ/rwLavGnbgQ7kAHa8iLo+e/FP5Ou+bRv/c3vBPUvEwX/EIso9kboGvLdxJVDRVrq9Kflk++O57KjuMZ39HvlePC15O6lLc0/9GLlJvHHsoXNhgxm9OzoffGk+v0cfoUn83PoffFp/r4cUIkg8r/nWvHZCkQaCKVQ87PnL+//DlilrrM78s3mvu/P0wSviude8gDnyvA0s27WsB3p8+zmEe/g9+6l4Lzm8ijmcvA5vYS/GPxr86zmN/HUtX3O2RJv9EHmOO/M6hqn5r+z89jljvBEzNm07+Tp8wfmePFls/3WARdv/c3vBPU6EbkDHovI7ob9ngnU3VBPMVwG5nP8RAOk5/MgD3Mf5dL7oQEf3tpryilG5IT7pQAz+KpwRjMv46H7CQAcBJJw/zYl44P9hgDT3mUm1XAJ4vb9mv9n59Yq7nUM4er9MP/BDu7SBYsF4y3+PwG/7N4h7ndY4aH+jQCZCw7c2YVN4Hv+ZQBWA9fb8In34o7+BQIQ+QYTpH1u4dz+zQEQAw/tJIJ+4Kn+yQEN///tm4fz4rn+2gL4C9EMLH744fD+BQNc8SH4B4NQ4bT+MgPN76z9m43I7ob9ngnU57RreTjTAc31+uh17VtESr9pqT4A3O8G9PEatAbtiy35+uh374HEhjH/ZCb4CedO7JH2zKzyvsj3juYf7cT0/60zxp73POa/7XvElciuDE/3g+kZ75b5kC4UjST24ej77rX/VC7dkTb1G+iq7pQToCnzr0T22+iO7JYYc7MBq131sufn7K7kSLNO5JD1oOf17SnErdBzIPT2POg17PwFjrEVtSP2+OZR7YDP6L1A+qH2UOcz7trH28gqE5P3pOcm7FL5X7GeuPr2w+ZS7Uveyrdi4Tf3tOY+7hrFfNChGD4A3O8G9D4UzBb9jVjtdfs8B8fP+kZ1XDDmlPlG/4zYghdkc87l5fh2/UbQoGHmK0XlgfhN/EjoAGo0N1fkc/h4+4TzoGuuO9TjQvr4+3PPtRzIb+LijfrU+qIpKNu1jAniWfoz+pQg6dQdj2vj1/qp/J7cpxo6d+LhBPuc+9gcdN9diPPgsPo3+88UP9sijh/jJ/to/Wnp+g0ofaThLvvZ/FYTs+7LhMvgz/qe/DUPKOxOjOTiQ/s3/qD8zAmSf+HhR/sp/tgA6PbBhEHh6/ot/kL+S/hVkljtdfs8B0bbOGSCOxUCMvvm6S3qAKzyNMNQgQNG8Pjz4ytQCP2Q7v0Q6gHtbrVMI4tgDf6F6HvpowqPqJm+l/3e5xzqVAg0qCrGVv1w56Dq784vt+UIJfxi6jnsyQZqMZSTK/uf6bvrQQ10Lz+afvrI6BfrWiDcJI294Pv/6XDpCSsntaOuIfuu6HXprfO2qL/kG/uB6ITqfspmv08eufyL6Tbpcxqwr9m25vsE6OrpB93Rrmb3GfxI6O3qftEnt9IPb/0O6UDpww3Orfu4vfzt5x3qE+8KrB7gwPzC5w3ris3pvX8VgQNG8PjzHCPrGz2U9+zS+FEEc8AIO9JbBuhe9vT6lsiiCiVxR+jI9Rb5rMARUqwuKehh9dL3aNWNXog7gecu9cb2ft8/YppAcObC9i33S79ADwtswOXq9tf1Njya5MmSKeWS9gL1njTb2TWXveUo98H3Mcs3EGlzguQN91r2CDCq5bSO0OOL9rn1xSjp3KyWM+VQ92n4sCdz+eOG8eMI9373fCVU8rGLTON+9gv3lSHR676Vw+RK9yP5pBTn+oOC0uMR99P4mBLD9uOKVOOQ9qv4JQ9O8w6c9+zS+FEEkMy8WJQ/WAJn/zbsIugloAImkEuUBdfwcPTaOzsLWJZ4AUnseOucqpAS91uMAnLr3+d/HkCpJr8cAqDqSOgEHGGn8cbaARLqqujR3HOp8gXW/3TsX+pSEZo14J0i/6brk+lXGEcyL6bE/tjqr+ifK7Aiec0tAIrskufoO9K6lrKz/yLrSecQBDyiteWH/8zqS+hI1M+wpBwgAUfseef3LbSyZ7l+AInqv+c67fKjX/VxAKTqzuin3gepEA3lAenrl+e3ISKvZLpHAYzqHOh7AQSlzN8mATfq/+i52bau/hKUBdfwcPSKL5cmAJ2T7Yr2JQF+su4tvFgz6yb00PaXuWD9dmoP7NLzEfV2s4s/FC9g7IfzzvMqxK9PVj0V7EnznPK6zE1V+EKY6oj0wvJ9sFkB/GND6qj0SvGPTbLu+pwC6kX0UvCfR6DfBqOy6bP0I/NfRaf6xpTv6HT0cvF9QnHsG5mS6N3zo/ArPD7fwaL86Kv0n/OCOPgATY8d6DP0Y/JkNxH2mJbD55LzwvHGM5zrpaJk6Hn0M/RVJrz/64im5xP0ovPJJJP2zZRa533zVvN4IB/uvKiT7Yr2JQEQvyZL2UGbAqD/WPBr5mGbjwobTlcFR/H4829GexFvmJIBM/DV6Qqq/faOXdcCwPA95uQ1B7gawLUCwe9k5nQ0orRvyKgCEe+Z5vH3GqN9CPj/G/Cv6JARPUPisZP/XO+n53Ua2T/Fu33/v+6Q5mYzGi7H5TwAC/EI5l1M3M6OtEAAqu9r5cUdEaeR6TgAEu9Q5ljs0qbxIDcBJPHz5QhDuMR0uzYBSe+45Q0Jv6K39yMBFe/D5pb5DqJXDxACCPEJ5kg48L5+vPMBde8j5sQcK6rK4vIB4O7l5gj07qUuFlcFR/H481MzmkLKrmvuPfUL/s6nByMrU3vugvNR88CsTPNZYM7vdPPb8W+rpC5aK3rwUvO28Fq4LUEsO4zwJPN572O/KEiDQeTuJfRF70mk7fbFWO/uWfTG7apb6vU6qQLvA/TB7OlWR+Osr+ntJ/Rm73VTpgK0n6nt8vOO7e9R7/AGpZ/tYvOn7CtM/t8Lrx3t+vOs74RHCAb4ma3sf/M77g1Hwvd4opvs4fKB7WBD2+kxr27sp/MQ8Kw2+wKUke/rM/NN7041MPU4n9LrnPLo7u0vN+ghtGvuPfUL/p211T7HQN0C2v909WvlxpeT7apHWAQd8g3ztbLZ5xNjagEB9f7oPKnC2i9WswLt9urlKU6Ix6LH7QLx9c/la02Lwg3QHAM/9dbllhMZnQkLDwC39JbnLhS/STTLDgAz9FvmAx4TRq3WSwDt8yjlVjlHMq8CMQBk9lHl3l3N4ri+wwBK9XTk4Ddtq9fw3gCE9DHl+QMvnE4jEwHT9nDlb1ge1+zExAE29crkZSUJosT7rgG29LnlqhScm1YR5QH79qXltE8Iz3vFWgJ+9VvlhDiWr4TpfwLC9PPlVw5XnXcYWAQd8g3zmTdmWCvNle4u9d765qAUHTBL1PBn9EPwx6DF7rBTf/J39DXv+KhIIsYhdPNs9EfuBrPRNdQz2vNY9Bjt0Lh5PUg7SvJb9YnsZZmc8jBLufKt9R/rPmdt9ym2E/Nt9SPql2Ln4Uy7T/Fb9WXsDmBLBRWskPFL9Yvqz16G8JWwx/HN9J/pqViK3C25ePAp9W/sqFWDBgilcvDL9OXq+lQm9fWslfA89CHqdlBH5KC4uO/O9JnsWkbvAlyac+9p9LPrYETQ8E+ndu/a8z/rRD3T3+q6le4u9d76tLEwNrE7IAN7AZn47uWTlTnkZ0CUBN3yHPPKruHiml2yAqn3ium/punQRU4lBCD6+OadV33Lksl0BDD5u+bXVqnFmtGvBIL4rOZUHCeZiQaEAYn39+eoG4VJTtWsATr3reZtJe1EKOEOAiv3fOWSPxouFw3CAZD5BOZ3ZbnnjcN9AqH4E+WGQGSqLPCRAsT3tOU8CkeWTB6XAgX6TeYlYcTbjMh2A5P4feW5LtefuvhRA+33UebSHF+XpAxgAy/6n+Y4WQ/TMcj3A8r4KOZYQmGvtegZBPr3o+ZCFjyYmhOUBN3yHPPVPdlaMNt87gH2pfdInY0ax0Gt8gb2nu2eltzu4UWO9AH2BO35qjAaaxS19fD1WuwIs48t+Chj9ur1Tevft1U1ujEa9SD3fOqYkEnzrTzo9YT3Q+nCb4P02MJ59k/3X+hhauXcgsUx9Dz3HOpPaqUD1Ljn9E33Yeh/aG3sPrtO9d72fudHYTnWM8Fc8yD37OnKYW8Dyq+y8+T2Zeg+YHbv2LX682P2oudZWj7cQL+Q8tb23OkcVFEA26KB8oz24+j5UHTqWK2V8gf2ZOjARzfWB7587gH2pfc8smMw3zNjA+gC8vlr58iXR+uDQqcFRPM/9IusAODBWjwEU/i76nunbNV+TugFzfpO6HxSr8kAvf8F3Pnv57tRnMNhxBYGKvnF5+8Wc5rj9+sCoPhM6f0lpE0A0OUCePj55yUwqEeE2iYDgPi/5mVK+iv3AmED0fqT5+9hMeQxudID5vl15kc7XqkZ4ckD9fj45qMFjJe4EE4EEvvQ5zNdxtjkvMwEnPm/5hopK6Cw6ZoE5fiC51sXE5gq/iEFC/sP6OZUP9HDu2QFpPlg50I9s66+2WcFwvi+52cROZlBBacFRPM/9I5FWFWK09TuvfbN9LKbxhiqOXn0LfeF6+uQR/DuOmr2/fY96wywARZmCaj32vbF6vi2YSj5H4H42fbY6TC70C/OKYP3R/j66AuMYfVvMY34r/j15yeMxw4PND75f/gn581tlNj9y7P2iPh56AeQp/5+PbT3rfjn5pdtx+iLwjX4SfgN5opladHBxef1ivgj6DlpkQDJt3r2avis5vpmBeuhu9b29Pfp5RVgadaPwhv1W/jq599ccf5HqTD1LPjr5vpYMubasE31svdj5mdO489evtTuvfbN9Da1hiw5LKUD3APL+ifpmZvr8gxFcQay8771Qat83kxZPQWs+Cfs9qk820tPCwcQ+7zpekuJyHWy7gYo+kjpzkp3wkW54QZ6+Q/p3hC9nRXs2QNS+erq/CyqUIPKqANM+ZnpaDe9SarTxwNm+VvozlG9Kov4fgSP+1HpU1wQ4RywpgSy+hboxzQXqnLUggS6+Ybo8AAam5sFeAWi+3XpKFdR1taylQU4+j3ocyJPomzdWgV6+fboTxHpmnPyTAZz+5nph04J0DmxPQYY+sropjaLr03NIwYx+RXpDAxynJ35cQay8771n0qGT1nLYu/K9sHyDZvGF4I1tPVW9+7pRJEi8UM3oPcA96fptrj3F0cF3fjP9jDp0r9HKIEdvPnc9kro78PHLh4o6vh/+KLn44wq9xEuBfrx+LTmLo1rEEsztvrQ+OXlXZPVKOI1JPjn+CnnSJBr/2Q7Nfku+abls5L1FwM+s/ng+MHkPGXB0JLCXfcK+dHmlJVC/xdH+PcU+VvlSmjo6kq6Tvi1+IvkcmEF1tC+j/b5+I7mnl5BAOOpqPbv+IvlRFty516uvfaJ+PPkEFF50Pm4Yu/K9sHy4bo6LF4m6AMsBG37aOqynHL0IEWOBhv04/Z/quXdXViGBSf5Ue2lqk3c2U5gB4n77ur/SZDI7K83B6f6dOpVSXXCirYgB/v5NuqzD5aesegiBOb5Iew4L0RRv8npA+z50eqxOQlKitIDBA/6k+n/UwUqYPbXBCj8luoUW47gJa7vBFP7U+lqM2GqHtHCBFr6vekCAOmbUALSBS/8tergVQDWi7DZBc76cekkIe2iDNqZBQ36JuoiEJybEe+lBvX70+o4TQPQwK6CBqL6+elVNeSvCcpgBrr5PuoECzGdOPaOBhv04/ZaTOJNGcrW75v2b/EUmwgY+TNb9h33wehdlf7xuTc5+K72TOhAw34dCQVp+Xr2uudWyy0rih48+p32y+aoz2wwuymJ+Wb4e+YekQf5Ky+g+ur4kuV+kU0RHDdD+9/4tOSJl68oOjzI+PH4I+ZElJj/hD3J+WX5oOR6ljgX10Iz+jb5qePfYVzSTbsA+DP54OVZmK/9u0mI+HL5aOQHZgrtILXL+DL5hePMX53YW7cu9z75qOURpC/8nVg592D5puTEWZjrwKg89xX5/uPbUOjUqLDW75v2b/H5wTwuxyErBDYEmvvw6rec6/QCRX8GSvRw9yGq/90SWIoFUPnZ7Y2qsty0TmkHrvt267FJR8iqrz0HzPr86gJJLcJCtiUHIPq+6kIPlp5E6CcEEvqq7JcvHVFtye4DGfpa6wg610ku0ggEPPoc6jZUsynu9eEEU/wf6+JaLuD5rfcEfvvc6QEzM6q+0MgEhfpG6pL/+JvpAd0FWPw+66FVqNVQsOAF9/r56bQg2aKi2Z8FNvqu6q4PnJul7q8GHPxb6/RMuM9+rogGyfqB6vM0tq+pyWQG4fnG6pYKNZ3O9X8GSvRw98VMU03XyTHwk/a68Aib7hfDMuH2Ffct6MKXBvIZN7j4nfak50vJkh+xBOP5avYG57HRxivXHrT6nPYY5gfWVzBPKhP6cvj45aaTkPnoLiz7//gX5fWTRRFOOMr7A/k25M+ZFyjSPlf5Dfmy5YqWQf/FPVf6m/k35ImYYxaNRLr6gPk64+CfXCzMR5H4Xfl65diZf/w1ShX5u/kH5CCbfRG8TFH5jvke4wtfTdo1tL/3d/lI5V2l9fkDWcf3sflL5DBZFe6mpsT3dvmc4wlRd9cErTHwk/a68NzFqS4uH20EQASU+xDrcZwm9dREdwZV9Jv33alJ3vFXkQVP+fztP6r13KZOcweo+5brrEnhx/ivRwfF+h7r9kjNwZS2LwcZ+uHq+g5ZnpXoMAQP+srsgC/IUDHJ+AMU+nrr5jmGSfvREgQ1+jzq9lN4KeD17ARN/Dzr8FrK3zyuAgV2+/vp0TLjqRbR0gR++mbqOv/TmysC5wVS/FzroVVD1Zew6wXv+hrqdCCQovnZqQUv+tDqXQ9nm/ruuQYW/Hrr7UxSz8OukwbC+qLqxDRhr/nJbgba+enqRQoGnRj2dwZV9Jv34UwGTc3JUvCG9onw+JqwF5UyDfcP9wXo4pdw8d025fia9n3nwsksH+0EEfpr9uDmDNJIKyYf4vqf9vPlU9bRL6UqQPp1+NflyJMB+bIuWvsG+fnk9ZOzEDI4+fsN+RnkrJmKJ80+hPkQ+ZLllJao/pY9hfqj+RnkbZjLFXJE6vqK+R3joJ/PK8VHvvhg+VnlxZni+/pJRPnC+ejj7JrpEJRMgfmY+f/iX1/T2kq07Pd5+SflO6VR+ctY9fe2+Srkf1mq7s6m8/d9+XvjgVHy1xmtUvCG9onw7cVhLiAfjwRSBJP7Fet5nGb1x0R9BlX0n/etqVbeylegBUz5/u04qindkU6FB6T7mOt/ScDHy69YB8L6IOvGSKrBY7Y/Bxb64uq9Dl6eTehABA/6zey7L7ZQBskIBBX6fOsfOmlJydEiBDb6P+odVEcpnPX/BEz8P+vSWp3fHa4TBXb7/umVMs+p1tDiBH76aOr//t+b6wH6BVD8X+t/VRjVcbD8Be36HOo6IIqittm5BS760uojD2ubtu7MBhP8fevITCzPma6kBr/6peqONEuvv8l+Btj56+oICgmd1/V9BlX0n/cdTbhMp8lZ8Ij2hfDwmpAXgDIY9xX3BejzlyXxxDbx+KL2fef7yfseDgUd+nP24eY20gkrTR/v+qn29eV31osvzypM+n/42uXck7r4ny5l+xL5/eT4k2wQKTgG/Br5HuSfmUYn0D6P+Rr5leWallv+fz2R+q/5HuRgmH8VZkT2+pj5IuOEn4grx0fK+Gr5XeW9mZP730lQ+c357OPSmpwQgEyN+aX5A+OIXxrbU7T494P5KuUrpf74r1gB+MH5LuSkWfXu4aYA+In5fuO3UTDYIq1Z8Ij2hfD4xT0uGx8="},
    cut2={dur=1.16667, n=19, d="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"},
    heavy={dur=1.16667, n=19, d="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"},
    idle={dur=2, n=16, d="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"}
  },
  Butterfly = {
    names={'arm_lower_r','hand_r','weapon_hand_r','v_weapon_front','v_weapon_blade1','v_weapon_rear','v_weapon_lock','finger_ring_0_r','finger_ring_1_r','finger_ring_2_r','finger_middle_0_r','finger_middle_1_r','finger_middle_2_r','finger_pinky_0_r','finger_pinky_1_r','finger_pinky_2_r','finger_thumb_0_r','finger_thumb_1_r','finger_thumb_2_r','finger_index_0_r','finger_index_1_r','finger_index_2_r','arm_lower_r_twist','arm_lower_l','hand_l','finger_thumb_0_l','finger_thumb_1_l','finger_thumb_2_l','finger_index_0_l','finger_index_1_l','finger_index_2_l','finger_middle_0_l','finger_middle_1_l','finger_middle_2_l','finger_ring_0_l','finger_ring_1_l','finger_ring_2_l','finger_pinky_0_l','finger_pinky_1_l','finger_pinky_2_l','arm_lower_l_twist'},
    draw={dur=1, n=16, d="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"},
    inspect1={dur=4.1, n=63, d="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"},
    inspect2={dur=4.5, n=69, d="AAB8BlT0n/epqVnex1egBUz5/u05qijdkk5OBI77G+uRnfr0nUZHA+v7BetlTS/C6rFDA+j7AOtlTS/C6rEiA2n8Wuriue5iewtuCVr64eoIsERWxDHMBhP8fevJTDHPmq6kBr76pOqRNE+vwcl+Btf56+oMCgyd1/X6BU/8Xut/VRrVcrD8Be36HOo6IImiuNm5BS360uokD2qbue6FB6P7mOuBScLHzq9YB8H6IOvJSKzBZ7Y/BxX64urBDl6eUOhABA/6zey5L7dQBskIBBX6fesdOmpJydEiBDb6PuocVEgpnvX/BEz8P+vSWpzfHq4TBXb7/umXMtCp2dDiBH36aeoB/96b7wF8BlT0n/dlSg5Qus5Y8In2hfDwmpMXfTIY9xX3BOj0lynxxjbx+KL2fOf8yf8eCwUd+nP24eY50gwrTB/v+qr29OV61o4vzipL+n/42uXdk7z4oy5l+xH5/eT6k20QLDgF/Br5HeSgmUYn0z6P+Rr5leWalmD+gT2R+q/5HeRlmIcVa0T2+pj5IeOKn5AryUfJ+Gr5XOW/mZb74klP+c356+PVmqEQg0yN+aX5AuODXxTbT7T394P5KuUtpQL5slgA+MH5LeSgWfDu3qb/94n5feOyUSvYHq1Y8In2hfCEzWswlBtDALsGs/Q89yWokd6CVjAGgfmA7VGvHfnhX24DAfpD6ZxZ/9U7r3ACdPop6ach7qKbzGsCcPoq6aYh76KazAICM/p86G9C45eHFdoHEfcR6DUmY5+g03QGtPrH6RdDxdQjovkFg/na6DowGLleuscFl/j/6EsMsqf85aEF8/rN6YBEQdCzqD0FW/nl6AkWJavK1ygFrfi16UYEkqVw8jAHSvre6W9FgNHMo+IGi/k/6S9G9ssZqbMG9fje6CQhVKupzH0EyvmI7CIeqkfar/EDVPlp60ooo0JXuLsD8/g86vg58DPpz6gE/fr76fJLZ+GJnj4EUvqx6KIuircQufgDS/na6PYCPqg77bsGs/Q89/dPVkj1xSzwY/bC8BGa2hUhMTT3EPeA6PuShvhnNQj5bfYc6MPAhB+M/jT6FPaU52rJwS3LFw37Evan5gjOPDP/IoT64/cz5hePaP+FLKn7PPhH5fyQBBg0NE38Evhu5JWYZC82OdL5ePjO5dCSbwYjO+L6uPhJ5J+WPx5XQEr7bvhY4yBggsvGvRL5xviD5VSX6wQ6SKT53vgJ5H5lvOWftuP5iPgt47tdk9HJuEP44fhG5Q2jeQN/V1P47vhD5MVYTOSRqVL4l/ih4+9NJs4fsSzwY/bC8OLHzyy5HYUAMwc09dj2cKn11URThgaN+wzu6sKfNx5dEgL3+z/rPA4ZrjiubQHY/FfrJdAHvH/rbAHb/F3rossXvULoqwDH/LPrWeoKucD9X/7f9rTtzKNq0pLJMwWL+oHqHtGwRNNgDwQa+n/p0BYSqkumNwOn+XfpkvFWpTS8vgRG+3fqeh2FskagJgNY+ifqFe54qiq8qgL5+QbrS9nkrgbWlAXS+b7qasaZQiJbAwWN+fHp1cePSFBYlQRL+W3pZh6rpTKs7gSC/GTtWhTgI26JxAMl/Nrs0RtBH6SN3gKX+y3scxx2HjCOLQQN/LXqGtKXQSRhKAPp+5rpSwfaq7KiKAKL+8XpzdnVsvHEMwc09dj2eKpD271V7+/79UvxIJj0E9AuXfej9mTpTovu/+4uMfnj9WvpbLLHGZj0Zfpi9SfpMrqXK/YLVvsY9WDotr7HMogW8vq09lzn94dxBeckM/y/9oXmu4uZHy8p6/xW9tbldJUhOFkrU/oo97zmb4wRD68yjvvv9ljljZIqKMo0DPxg9pXksGHTwNjLoPlf90fmbm2f76m/W/oF9+vklmd62TjBrvpy9jrkEF0RxZzF2vhq9+7lBGKx7pqvCPkr9/XkwlmO1ZezFPmo9nTkxEqbv1G97+/79UvxF71KJ1cgyAApB5n1ZvYbqnTU81JiBjr80u2h/d9K31KbAx0Bl+zMBnBT0GDbAywCtuw0wM3JarraAy4CveynvYXMYbg8A7gC2uxYtyfUd7N//fsFo+2SWkjgTlLmA/X9VetoCFBMxFyyAtz+2OqEGlBO+V/cAU7/+er2zqm5bqJNBLX+deumFrpG3WS0Aq//juvdzMrDiZwCAuH/V+yawLfLjqaJAzL9bOv9+ktSN1HkArL90Op3Aj5WolNYAgr+f+oqFHNXVlhHBjL+5e1i9n3bv3FKBRX/++2w7h/iCXc9BL7/0O3U8nng0XHFBHn/4OtlEPlJQlfeA5UAZOsmNy47KGMxAwwBFuwKs+TrC7ApB5n1ZvajvNsCpF2j73v1DfKzldkSXCxs9+r1e+osh7UHQyk3+TX15+oqpDMUeOxs+qP06+odq44p4wBp+xz0W+qOr2wyVQom+0712OhGhIALWB53/BH1JOgidpzZeOE5/XT0sed8aq7A3OKY+oj1DuhWdmroZtXs+9307OYAbtvOFdd1/Bb0beb7X9W34trx+Zf1f+dBbkvkxcfE+tD0ZObXZS/Ok8wf+wv09OXTWFC6tNMz+YX1F+cqY7vgmbdx+fj0RebsVsDHIL+E+VP09+UmRACzgsuj73v1DfLZsV8iyiELAUEHsPVZ9rypTNSKUo0GT/zC7XEO4klcQJMGAAIv7KElgVVYUm0HrwIV7O6oKd7asG8HsgIb7MxWdd3YTj4I2wIH7IQhd69mHtgLR/2t63fd3q+P4C8F7v4w66YY3Un+T3kEQACt6pMl1kpgVe0DCQGn6tM1jkWfWuMFav9O660gcEPRVv8ECwEU6z41WjuzX2oE0gGD6/BA2DXQX4AEb/5K67cKK1TxPSoEHP+b6tQWqlU1RdEDp/9J6jgicFXgSmEHGv7K7cvluuR3ZPMGW/+r7f3ev/QTaIYGdgBB7YXgpPF0YKgG4f+361YZ1UnkQV0GKQH56sYoREjMSgUGKQLI6n8/XDqMWkEHsPVZ9vPEIhD+W0bvCfX48nSTiBOFKjz3/vSS6wp4bfH31gT5V/Qf7CebGRSW6TP6vvNA7GaikStN+yn7EPPQ6y2nYzWgA+j64/MS6vN64u494jP8cvNt6dxzVNQV5e78uPIf6dFmAbxO6Vf68vNC6WZ0neFg16D7/fJK6Gtqqsjn2x/8GfL75/Fak7JN4q755vO26IZqM9wjynT62/LO52BgDsdW0cf6/vGN595ReLSj2u34w/NX6DVf+9aUuiP5CPOr51tQb7+0xC75VPKE53k7vaxK00bvCfX48h2qnyCMIU0BXAef9Xn2dKn80x1StgZE/OXtSw6WSBs3fgepAevryCthU0ZQaAg/AsvrFaYD5BuwawhCAtHrtkdnxgo+KAnkAbfrlgNcq2MBighG+6frncNSv2LJ7QXQ/gbrhhiySbVHdwUpAFbqOiJcTLVLEgUAARnqWy8lS3lRsAYx/yfrKhywRD5MJwbgAIfqSixbQQ5VuQXZAY/qcDiMPjZYLAVv/h3rkgg0VRgx/QQF/07qwBc6VnE7vgSQ/+fpax7YV7c+zgfo/dbtMtcs5xNcqQcy/4ftmNHU989geAdHAO3sZNIu9SdcfweT/5TrzhiZSQw6YwfOALXq8SwtRWFIJQfXAYrqKkzZOMZOXAef9Xn2GMcWEzFbSO6s9BD1gpFBHfYprvWU8mHtcXRt5urSYPe08eHt/ph3HZbmdvjw8P7tj6IuNaP2RfkU8JDtZajzPlP+AvnG8MTrbXfb4yLeKvoS8Bfrd2ylx2Titfot79jqrFxgsbPnZvjZ8P7q8m501sDTbvmZ7w7qimGNvYfZuvmZ7tfpu0/KqfHgsvfc8H7qaWNr0VjGOPid76vpIlcNvg/OYPiv7oDp6kaorQbY6PbQ8DDqdlfpzH238vb/75bpA0a5t/XB3vZI74Tpai8nqAXRSO6s9BD1lKlHK0QbkAFDB531bPa7qUzUiVKPBjz81e28ALRF8EH7BbMB/et0H0ZLcWKTBpwCIOyJtAHhG7aVBp0CJuz5XBTN4D1kB6MC+OsZJhiwBwZuCcj8lOnF4fi+LdF2BXb+zeoaCo9JElDCBKP/AurzD95OjFA7BFUAnulNGXNSolIVBgb//uqXCr1FFlJNBXoAGurwFdNHQla6BFMBz+l6ITRJY1jSBOb91Oo499xSYDebBFz+8+n6B8ZWdUJGBM7+fenWCU1a6kEyBxr+0u3zzH/uB1c/B1X/Ue2cyTD+PGIGB0UAhOzWySX9p2C3Bpz/e+t9EnVEX0dsBuIAuurrK08+AFnyBdgB0epqSF4lkmJDB531bPYfv2gHGV0N7qf0lfVwkcYgzSkt9eDx3O2Dc27jUNLW9u3wW+4WmfUfUOXj9x3wee4+o5Y3DvWm+DbvDe5YqUdBofxn+OTvP+z2df7eu91/+RXvl+uwYJ+1s+XB+QruiOsQTWeimuvK9/zveuvYa4nP6NOu+JPuoOqsVk2wxtzC+IPtmeoYQk2f8uQW9wXw/OrwXoTJWcd596TuTuoRUUW3jM+K97HtPuqIP02o79lK9gHwr+o1VPDHIrhG9iTvJ+qsQB6zm8Mo9m7uKOr/KCilLtMN7qf0lfUQqgAvvhjTAcAGhPVP9gyrPdbDVMYF9fuc7W3v9zhcXTsCQgCO7KTxE8S1nBQCOgEL7XfLyd+53hgCOgER7fyIiwxq03oC8QHg7A9m/9sjHfYGiAM86Icor9EJAMADs/2+6jX1VT8NZosCav4B6lv3WEYvZMABxf6b6a78H03UYu0DeP4W63f1ZTt3Z4sCZf866sv8/0AzaKYB2//h6dkFeEbKZ4wD4/yd6qnh60NOUSsDSv3C6Y3vu0x8WasCjP1P6WHukVAZVzoF1P3q7VTcJdSgamYE0v6a7azTBN5zb5MDjP//7MfUCd2bbhYENf+762rtBz2+WHUDFgCt6owRbELVanUCdgDJ6urHNMwjpsAGhPVP9jeyTu7RXA3up/SV9XCRxSDMKS714PHc7YJzbeNO0tb27fBb7hiZ9h9T5eP3HfB57kGjlzcS9ab4Nu8N7lypSUGm/Gf45O8/7Jt1w93e3Xz5Du+Z6/JYiKyK6JL5/e2q621DPJu77sr3/O9666Bq7cxt1KL4hO6t6kRQ5KmH35n4de3E6l86eJoh6Bb3BfD76vBcK8adyG73l+5l6mNOa7Qs0Xb3o+1l6kk8EKbY20r2AvCv6jRTW8YDuUX2H+8w6rE+b7FQxSX2ae486p8mDqRO1Q3up/SV9RGq/y6+GBUCrwaR9T72OKto1v9UrAX/+4rt4tfJJCBpCQFn/nTrrgYYusyzTQAl/8nrTNPXyTr/TwAo/8/r/pPq2oXY9v/p/9Hrip9S02Hh7vp2AlXvr3OWEJEz4wMZ/TvqE96yM3VvjgID/WLpvBgZwF6UrgGz/CbpPAoHtuyelgPN/aHqZN4GL0ZxBQLR/Zrp3BeKxjeQCAGU/Unp2QsQvTqWIgRQ/AfqIs94NEpkjwNs/DLpex0Tuu2Y6gI9/O7osxa7s+ScQQRb/bTtrOknukBnDwPs/Yrtqumdu19m/gGU/nntLPApupxjNQNr/k7rctXSJ75kjgIY/x/qE++zO99vhQEG/9fpvO5wu9airwaR9T72yqra07JTDe6n9JX1cJHGIM0pLfXg8dztg3Nu41DS1vbt8FvuFZn1H1Hl4/cd8HnuPaOWNw71pvg27w3uV6lHQaL8Z/jk7z/sGnaC36rdgPkY75XrUF1rsQDnr/kJ7pXrzkgMnwrtyvf873rrLGsVzjDUp/iK7qfqKVOrrEneq/h67bHq1j2JnLPmFvcF8Pzqg10fx1PIcfea7mDqJ085tdDQffem7VvqNT2xpm7bSvYB8K/qqVMOx5+4RfYh7yzqlz8wsozEJvZr7jPqsSeMpFrUDe6n9JX1EKoAL74YWAIGB731NPZbqu/UcVMxBlD8lu1c3PEiQWGhAiv/Fewv9TrKIsD+Adr/qOxT0qLhCBcBAt3/rewYolna5wWOAU0AOO0VxOve7BIGAZX9QvN8kCfah/sVBS7+VOrp4SIxVm3jA5n+YOma6pw84W0BA57+AukYCKS5LZb0BOb+yOow4pssym6RA3z/q+k87DM2BnGXApf/Q+noByrB0JAdBWH9Deqp1A0zPF26BML9MekD5iZCMGcgBNj9zeiN62NIt2Y0BQH+0+2/4c+0z1w3BOb+yu375SK14VhnA9X/+e1I7hKzilO1BIn/gOtJ2uglbVtqBHwAXeoM7s41HG2LA94A2+me+32+N5IGB731NPZ/q1baBFYN7qf0lfVwkcYgzSkt9eDx3O2Dc27jUNLW9u3wW+4VmfUfUeXj9x3wee49o5Y3DvWm+DbvDe5WqUdBovxn+OTvP+wYd1zjON2K+S7vjevxZe282uPs+S/uaOvcU1+ogenK9/zveutVbKbQrtOz+Jnum+o1WSazqdvT+IvtiOo5RYShpuMW9wXw/OrZXmDJpcd696PuUuryUCW388+L96/tROpiPzSobNpK9gHwr+qfVJ/IxrdH9ibvI+qCQd6z6cIp9nDuIOoDKqilT9IN7qf0lfUQqgAvvhibAkkH3/Uv9rep1tM/UpgGjvyl7UEH5zyQSq4FdQCJ7m7yFhyf0xUGlACM70UKdB2eMhoGmACN7xryGhKyN7wGTwAC8BsKYR2pMpAL6/vB7tTGwvpUOn4FVf8b68wRCz+8XKUEmwC16oEav0J7YP4DTgGq6vUlPEOKYxUG3f9v698RGTsIXiMFawH+6p4d/DtfY3MEOwIG620psju4ZeAEwv7+6tAARkt9RpMEbf9L6p4T90wXVCcE9/8R6pwXdU/MVScHZ/4M7rXkbs/+ThYHsv9c7mLnxtGjRkAH4ADB7r7sqM9bPK0GWgAP7DQE2UE/Q44GegEP6xsZdkIpVB4GawLF6q4qSkO2WkkH3/Uv9nm8bgJTXQ3up/SV9XCRxiDNKS314PHc7YNzbuNQ0tb27fBb7hWZ9R9R5eP3HfB57j2jljcO9ab4Nu8N7lapR0Gi/Gf45O8/7Pd3PufT3JP5RO+G6yxtZckV4SH6ZO4/68Zd8rJF5sr3/O96629tQNMy07/4qe6P6sFeFLo42fv4pO1f6jlMCae54Bb3BfD86mNgGczaxoT3ru5B6ghTfLnnzpz3vO0o6u1BD6or2Ur2AfCv6otVOMrytkn2LO8a6lxDmbVPwSz2d+4N6kks1aZL0A3up/SV9RCqAC++GN0CBwfM9Sf2iKp+1FJTLAZ0/Jrtmw+1Ts1DAgcxALnuQxXFW8sRGQgXAMHu7k/YMY9IHQgcAMLuP0kzKFFOrAhXADHurlGTNJtGswgiAyno9yogBO9XQwT3/kjrMRr4TpdQYgM3ANzqqx/bUnZQyQLyALjqoyhIVFJR7gSD/1PrCRtWS05S9AMLAdzqWSZtS9ZUWAPqAdfqfzHHSklVpgNo/nTrbgSBW4s7MAPz/rrqCBaWXCVEvgJw/3DqlBdbX4dD1AZQ/pPtgu2a44pU3gaj/7ztpu1H59RNGgfcAOLtrfC+5QhDsgULAKbrUwuZU/E8PAUOAaHqph3VU5RFwATvATzqoTA2UxVJBwfM9Sf22MbZEUlcDe6n9JX1cJHGIM0pLfXg8dztgnNt40/S1vbt8FvuFpn2H1Pl4/cd8HnuQKOXNw/1pvg27w3uWqlIQaX8Z/jk7z/sUXgE6aXclvlO74Pr829Oz/jfN/qB7i3r12EauO7kyvf873rr6W1t1P3SxPiw7orqGGFXvTTYDPmx7U3qQk+zqXrfFfcF8PzqnWFozifGjPe57jTqvFR/u/rNqffI7RHqB0Ssqw/YSvYB8K/q8FXzypK2SfYv7xbqMkRqtpjALfZ67gTqUi1lp2DPDe6n9JX1D6oAL74YIAPXBoz1UfauqifWalTvBfj7mO2T/LVKOktDBvT/bO6TE6FlEw1VB93/Ne6zVQg6rj1YB+P/Ne4nXFVECDJDBy4Ab+3xX9BOAB+iAQYCbOpcT4cxskT3A9L9wuqG/shOt1AXA77+0Ok6+pVURUmVAjf/J+kl+itaV0R0BIX+3+qe+w1LOU+bA6f/pukdABtPLE0VA00A/OiGBVpTgkp8AyD93Opm79lWl0AMA3v9A+r1/xhcYUiQAs/9mOkLAYdfBEcbBu/9h+1k5pfb713KBTr/lO2n4VHi1GNiBWcAbO0s5ZPfBVz9BD7/Sesj+shO40V0BBgAKOryBkhTukrjA8YAjelcGl9XKk7XBoz1UfYLvfkEFl4N7qf0lfVwkcYgzSkt9eDx3O2Dc27jUNLW9u3wW+4VmfUfUeXj9x3wee49o5Y3DvWm+DbvDe5WqUdBovxn+OTvP+wUeMrnxdyU+Ufvhetwby7OJOAx+nbuMusVYRu3JuXK9/zveuvobWzU/NLE+LDuiuoYYVa9NdgM+bHtTepBT7GpfN8W9wXw/OoUYlXPx8WO973uLepjVUy8e82t987tBurXRFKsdNdK9gHwr+rzVfTKk7ZK9i/vFuoyRGe2mMAu9nruBOpTLWKnYM8N7qf0lfUQqgAvvhhjA5MGK/Wd9veqndgFVpEFO/um7cXnh0VYVaADKP9H7bDSIlOILTEEGABR7cEa0lrmUy0EHgBQ7WEdaWZHRTMEQAB/7DUgMHRIKroBgPyZ53UX7EzNYHcDJfx56oLaB0huTtwCivwQ6RrV1kqURJwCr/wn6PnTQE+QPaQD+/yZ6k/kI0WEVrYCsP0i6Qzl8UjfUTYCE/5G6JDpJ07PTkUDU/uQ6krY5k50R+ECdvuj6VLnZVhaTWMCkvsf6c3nO1wMSwIFHv137RLcBtnhajwEJv4i7RLTd+R1cWcDz/537FDWK+D0bc8D3P0E6wHpREpxUwQDcf7e6RT2t1EiVzgC2f5G6WYKX1nDV5MGK/Wd9vWzK/YYXg3up/SV9XCRxiDNKS314PHc7YNzbuNQ0tb27fBb7hWZ9R9R5eP3HfB57j2jljcO9ab4Nu8N7lapR0Gi/Gf45O8/7JF2PeF23YX5Iu+S63VsHcgd4Q/6Pu5N68lc3bFb5sr3/O966+ltb9T70sT4sO6K6hlhWb002Az5se1N6kRPtKl73xb3BfD86k1i2880xY33we4n6rpVxry3zKz30+376UdFuKyI1kr2AfCv6vNV9MqTtkr2L+8W6jJEZ7aYwC72eu4E6lMtYqdgzw3up/SV9RCqAC++GKUDYAZ49GL3d6pC3fZXYAWz+ejtpdi1QgBcygFv/HLs4LK5Of4j9gGE/XDsSvJbX1dP8gGH/Wzs9/FwXm5QVgLT/cDrmwP/ehkQ2gKx9z/pQfP3YRdMLwOU+arqltl2SC9dEwKa+YnpXNm/TodYZAGM+d7o3N4JVyhVDANt+rnqM9rARChfxQGU+l3pRN1QSo5cAQGj+qDo8eaiUhRbSQPA+NLqRMqiSPpO4AK0+OTpX9U9UytRaAKf+FrpKtwlWi9QMQQ++5Pt6ezo2FN39gKs+07t6enj2tl22AEp/ATtv+7H2IBz4QJW+xPrmd/LSrlcxgF3+w7qVPa8VTJeuAB1+9jpb+0qpLirYAZ49GL3pK3r7KFcDe6n9JX1cJHFIMwpLvXg8dztgnNt407S1vbt8FvuGJn2H1Pl4/cd8HnuQaOXNxL1pvg27w3uXKlJQab8Z/jk7z/skHY/4XLdhfki75HrdGwdyBnhD/o+7k3ryFzcsVfmyvf873rr6W1w1PrSxPix7orqF2FZvS/YDPmx7U3qQk+0qXffFvcF8PvqTmLdzzTFjffC7ifqu1XHvLbMrPfT7frpSEW5rInWSvYC8K/q8VX0ypG2SvYv7xbqMkRotpXALfZ67gTqUy1lp1vPDe6n9JX1Ear/Lr4Y6AM0Bjb0qfcDq47eBVkSBUP5G+4ezJ4/z1vhAH/6YetRqYIwUjOoAJD7TOsE5ZlfWVCiAJL7SOsE5ZlfWVDWAOf7jeqp8a98DfmBAnn1n+qu5yJw9zZEA3L4ueoOGDWw3J7MAQ74S+qvAzun/qfuALz3iepw5W+nv73zAj/5tOqb1QFKR16KAdr4iulUAOumiaiUAIf43OmJ8Ymj/7OHA6z39erU2cJOGl2zAmP3curH2BlS6lkdAiP3Gur/+dyhqrOgA3z6je0YJDAa7oiKAlr6yuxcJskbKomEAXD6E+z5JQEcComPAh/69uon1O5J6VuBAev55uldE5WnjaV7AKn5tOl29A+f47M0Bjb0qfcjrLblZFsN7qf0lfVwkcYgzSkt9eDx3O2Dc27jUNLW9u3wW+4WmfUfUOXj9x3wee4+o5Y3DvWm+DbvDu5YqUZBovxn+OTvP+yRdjzhd92F+SLvkut1bB3IH+EP+j7uTevIXNyxW+bK9/zveuvpbW3U/NLE+LDuiuoXYVa9NNgM+bDtTepAT7Gpe98W9wXw/OpMYtrPM8WN98LuJ+q6VcS8t8ys99Pt++lHRbasi9ZK9gHwr+rwVfXKj7ZK9i/vFuoxRGu2l8Au9nruBOpULWinXs8N7qf0lfUQqgAvvhgrBMcFKvSW9yytVt6iWj4EdPk47kHJ2UEBVy8As/oU60ishDyrO+b/vvvj6mMQApoDteD/vvvh6mMQApoDtdf/8vsT6srtC31A7LUBq/U062wSjogR1qsCjPi/6joUNKtLoisBMfhn6p3zeKRlr2MA+vfp6jzOpa+EzmYCXfmo6oXXfU+5WvMA6/iQ6QvvnqQPsR4AuPgz6nnaMqczwt4Cx/cK61jg0VRcWvsBf/ei6toaJKYEqVMBQPd36ibheaS1wOoCt/p97SYlRhQwiNgBifq27K0nZBZyiNYAm/r561QnthZXiAoCRPrX6nzThE3pVwQBDPq/6djqWlsTVwEA1Pl56b/105v8tMcFKvSW98eu++ZkXQ3up/SV9XCRxiDNKS314PHc7YJzbONQ0tb27fBb7haZ9x9R5eP3HfB57j2jlzcN9ab4Nu8O7lipSEGi/Gf45O8/7JB2O+F03YX5Ie+S63VsHsgd4Q/6Pu5N68lc3bFa5sr3/O966+dtbNT60sT4sO6K6hdhV70z2Az5sO1N6kFPs6l53xX3BfD86kxi288yxY33wu4n6rhVxby3zKz30+376UZFuKyL1kr2AfCv6u9V8sqRtkn2L+8W6i9EaLaZwC32eu4E6k8tZKdhzw3up/SV9RCqAC++GG0EsAUy9IP3T66G3Jda/wPs+W7uOtLfSIlRNQAa/Fnrr7otTMs/FwAt/SjrI/sfmbC1EAAv/SjrI/sfmbC12v9e/WDqDQgNgzkWuQDl9p7rbwDghh/aMwJn+f3qNubNVRtZ0wBT+TXquPk5oRKr5f9G+WfqKdudpEW6IwJB+uTqkeGOUqdZngAv+s7pkfeapJinlf8m+gvqutvXpny0NQKc+Errd9l0WNtOewF5+JfqtPiTYxhQxABp+Inq8N8Xn1m6AwN3+7PtO9zi7q154wGc+wDt4Ngd71144QDg+03sPNmn7i54BAI5+xHrv90GU9JT9QBB+/3p/fbBXbFV6/9K+7rpl+ivnRuzsAUy9IP3J7OP7+RfDe6n9JX1cJHGIM0pLfXg8dztg3Nu41DS1vbt8FvuFpn2H1Ll4/cd8HnuPqOWNw/1pvg27w7uWalIQaT8Z/jk7z/skXY+4Xfdhfki75LrdmwfyB/hD/o+7k3ryVzdsVvmyvf873rr6G1t1PvSxPiw7onqF2FXvTPYDPmw7UzqQE+yqXrfFvcF8PzqTGLbzzLFjffC7ifqulXGvLbMrPfT7fvpR0W3rIrWSvYB8K/q8FX1yo+2SvYv7xbqMURrtpfALvZ67gTqVC1op17PDe6n9JX1EKoAL74YsATdBTL0kPfRro3ZZFkrBHj62u7f4V5RrEkIAdP9DexVz5ZZ3kA0AeT+3+sW4zyeSrQvAej+4esW4zyeSrTeAC//Kusy9gaF9AzA/6v42usN6VWMR9QQApn6jOsw7vhZ/1DRAOD6nupOCJ9ggFLj/xj7jepH4jSfPbJIAm37cusP8YpWIVXJAN37aOojDOJaQFjE/yr8Yurv11iotazUAdj53OtN3sxdFEA+Adb5COu8CitmmUqPAAr69OrJ3dGc4razA0L8Ku6r3onx03epAtv8lO3y2qT0CXe6AWf98+x/23nz1nV/AmD8nOtC4XRUGEbJAaf8TupgBmZdnlLSAAn9COpv0/ml+LDdBTL0kPeKuub7OWEN7qf0lfVwkcYgzSkt9eDx3O2Dc27jUNLW9u3wW+4WmfUfUOXj9x3wee4+o5Y3DvWm+DbvDu5ZqUdBo/xn+OTvP+yRdj3hd92F+SLvkut1bB7IHuEP+j7uTevIXNyxWubK9/zveuvpbW3U/NLE+LDuiuoXYVe9NNgM+bDtTepBT7Oped8W9wXw/OpNYtvPM8WN98LuJ+q6VcW8t8ys99Pt++lHRbasi9ZK9gHwr+rwVfbKj7ZK9i/vFuoxRGy2l8Au9nruBOpTLWinX88N7qf0lfUQqgAvvhjzBCMGO/Sd9wuvTNa1V30EB/tL71Pzs1iDQSgCPf/f7GPkW2IhQJgCOACr7P/N66ZetJUCPgCt7JnNDantsUICrQAM7EbhUYug+Zr+I/u869DRD5rfxh8C1/tI7Lb8LF6JSfIAbvxm6x0LtWIHSiAA1vwg6z4VrGXlR5ACkPwh7OMAUFqmTTEBaf0u62wU71vPUFAA/P0E66Mrj1iwULYBL/uj7LjgzWDtMEUBLfu56wUTQmZuQ6sAifuM6wgpMWL7RX8E4/yh7hTk7/T4cqkD0/0y7rXgZfmdc90Cpf6w7WXhZPfbbxMDZ/0/7CPjKldrM7ICof3N6i0iz1cOUuABUv7Z6qyzp776siMGO/Sd91PEiAi+YA3up/SV9XCRxiDNKS314PHc7YNzbuNQ0tb27fBb7haZ9R9Q5eP3HfB57j6jljcO9ab4Nu8O7lmpR0Gj/Gf45O8/7JF2POF33YX5Iu+S63VsHcgf4Q/6Pu5N68hc3LFb5sr3/O966+htbdT70sT4sO6J6hdhV70z2Az5sO1M6kBPsql63xb3BfD86kxi2s8zxY33wu4n6rlVw7y4zKz30+376UZFtayM1kr2AfCv6vBV9cqPtkr2L+8W6jFEa7aXwC72eu4E6lQtaKdezw3up/SV9RCqAC++GDUFXwZJ9KH3Fq/l00tWxwRv+5nvcf8MXeQ7/wIJAG/tSvKCZsI+kgPuAC3tM8HUrQ+2kAP0ADDtOcDys8ivTwODAaDsNtBQlAzn5f3W/XTrIMLSqcW6RQK0/N7sPAijYKJEIwF9/RbsDQtJZQ5BaADw/a3rXw9FabY90QJV/ansTgv5XE5HjQFk/sfrCRklXohIyAAU/4TrRCqDXMtIygEi/Ebt/wa/Zyc7CgGO/L7sfEUxUWZGvgAS/Sft8apGvwe8DgVE/evu7ehn9yhuZgRh/pfu8eV6/EdwuQNZ/yzul+YO+pZpfAMQ/rXsXvtNXlU5wAKr/ojrcT9HSvZROAJn/xvsiab60Ri4XwZJ9KH3RswDEWhfDe6n9JX1cJHGIM0pLfXg8dztg3Nu41DS1vbt8FvuFpn2H1Ll4/cd8HnuPqOWNw/1pvg27w7uWalIQaT8Z/jk7z/skXY94Xfdhfki75LrdWweyB/hD/o+7k3ryVzcsVzmyvf873rr6G1t1PvSxPiw7onqF2FXvTPYDPmw7UzqQE+yqXrfFvcF8PzqTGLazzPFjffC7ifquVXDvLjMrPfT7fvpRkW1rIzWSvYB8K/q8FX1yo+2SvYv7xbqMURrtpfALvZ67gTqVC1op17PDe6n9JX1EKoAL74YeAVzBlT0mfcMrzbT2VXhBJH7pe8BArld5To1Az4Aj+0W9RBnmz7PAx8BS+3VvmqvY7bMAyUBTe2cvcC3Ma6XA7wBw+wly++XFt/L/fH+GuuqvkWwdrVaAu/8/OwkDF1gh0NCAcz9O+yBCZBlrD2RAD/+v+vJEQhp0TvqAoz9w+xPDiddaUasAar+7OvhGMteQUbtAFz/nuu8JQFfX0XcAWL8Z+3NEzBmIT8WAfH8Du2+rSi7mrr4AGT9m+3fo77Kr700BWT99+7U6SX3u2yZBIr+qu7o5mj8Y2/0A4n/Re6m5735eWecA0H+zOxfDz5d1kOrAi//EuzcR9dDUlFFAtj/0uzVofXa/LtzBlT0mfcLzpISCF8N7qf0lfVwkcYgzSkt9eDx3O2Dc27jUNLW9u3wW+4WmfYfUuXj9x3wee4+o5Y3D/Wm+DbvDu5ZqUhBpPxn+OTvP+yRdj3hd92F+SLvkut1bB7IH+EP+j7uTevJXNyxXObK9/zveuvobW3U+9LE+LDuieoXYVe9MtgM+bDtTOpAT7Kpet8W9wXw/OpMYtrPM8WN98LuJ+q5VcO8uMys99Pt++lGRbWsjNZK9gHwr+rwVfXKj7ZK9i/vFuoxRGu2l8Au9nruBOpULWinXs8N7qf0lfUQqgAvvhi7BXQGVvSX9wqvJ9POVeIElful70UCuV2oOj8DRQCO7WP1GmdyPtoDJAFJ7Zy+la9XttgDKgFM7Wy967cqrqMDwgHC7NTKEZj53tT9//4Y63S+Z7B1tV4C9/z77NYMJGA7Q0oB2f067KwJbWUePZwATf6760YTqGjRO+8Ck/3C7FEP8Fx2RrMBtv7v67cZh15BRvYAa/+k6wwm2V43ReABavxm7RoUJGb4PhoB+/wN7YmtZbuWuvwAbv2Z7bWjAsuavTkFZ/327sHpPveIbKAEjv6p7tvmhvwyb/wDjv9D7pTn2Pk+Z6IDRv7L7KARzlzARK8CPf8f7B5JhkJPUVAC4v/l7DGip9lZu3QGVvSX9zXOuxL9Xg3up/SV9XCRxiDNKS314PHc7YJzbeNP0tb27fBb7haZ9h9T5eP3HfB57kCjlzcP9ab4Nu8O7lqpSEGl/Gf45O8/7JB2OuF13YX5Ie+S63RsHMge4Q/6Pu5N68hc27Fb5sr3/O966+dtbdT60sT4sO6K6hZhWL002Az5sO1N6kBPtKl63xX3BfD86kxi288zxY33wu4n6rlVxry3zKz30+376UZFuKyL1kr2AfCv6vBV9MqRtkn2L+8W6jFEaraYwC72eu4E6lMtZ6dizw3up/SV9Q+qAC++GP0FdAZW9Jf3Ca8n081V4wSV+6TvWwK1XXc6RQNFAIvtgPUiZ0k+4QMkAUftfb6pr1K23wMqAUrtU70AuCauqwPCAb/snsohmOve2f0E/xTrVr52sHW1YQL4/Pns7gwfYBNDTgHb/TfsxwloZfc8oQBP/rjrZhOhaK478wKT/cHsaA/qXE1GuAG3/uzr0Rl9Xh5G/ABt/6HrKSbLXhpF4QFs/GTtNxQdZtY+HQH9/AvtdK1/u466/wBx/ZftpaMdy4O9OwVm/fbumelP92RspASO/qfutuaX/BBvAQSP/0HucOfi+RZnpgNG/snstRHHXJpEtAI+/x3sLUlxQlJRVQLj/+LsJqLA2Tm7dAZW9Jf3Qs7PEvleDe6n9JX1cJHGIM0pLfXg8dztg3Nu41DS1vbt8FvuFpn2H1Ll4/cd8HnuPqOWNw/1pvg27w7uWKlIQaP8Z/jk7z/skXY94Xfdhfki75LrdWweyB/hD/o+7k3ryVzcsV3myvf873rr6G1t1PvSxPiw7onqF2FXvTPYDPmw7UzqQE+yqXrfFvcF8PzqTGLazzPFjffC7ifquVXDvLjMrPfT7fvpRkW1rIzWSvYB8K/q8FX1yo+2SvYv7xbqMURrtpfALvZ67gTqVC1op17PDe6n9JX1EKoAL74YQAZ0Blb0l/cIryrTz1XjBJT7pO9xArJdSTpKA0YAie2e9SpnIT7nAyQBRO1ivrivTbblAykBR+0+vQ+4JK6yA8IBvOxsyi2Y4N7e/Qn/EOs9vnywerVjAvn89+wHDRxg7kJSAdz9NezhCWZl0jylAFH+teuEE5xojjv2ApT9v+x+D+VcKUa8Abn+6uvnGXZe/UUBAW//netCJsBe/0TjAW78Yu1VFBdmtT4gAQD9CO1frZm7h7oCAXT9lO2ToznLcL09BWX99e546WT3RGynBI3+pu6X5rL88W4FBI7/P+5L5/r58maqA0b+x+zLEcFcdES5Aj7/Guw+SVxCU1FaAuT/3+wbotrZHbt0Blb0l/dOzucS9F4N7qf0lfVwkcYgzSkt9eDx3O2Dc27jUNLW9u3wW+4WmfYfUuXj9x3wee4+o5Y3D/Wm+DbvDu5YqUhBo/xn+OTvP+yRdj3hd92F+SLvkut1bB7IH+EP+j7uTevJXNyxXebK9/zveuvobW3U+9LE+LDuieoXYVe9M9gM+bDtTOpAT7Kpet8W9wXw/OpMYtrPM8WN98LuJ+q5VcO8uMys99Pt++lGRbWsjNZK9gHwr+rwVfXKj7ZK9i/vFuoxRGu2l8Au9nruBOpULWinXs8N7qf0lfUQqgAvvhiDBnUGVvSY9wivLdPRVeQEk/uk74kCsF0lOk8DRgCI7bz1MGcEPu0DIwFD7Um+ya9ItusDKQFG7Sq9ILghrrgDwQG77EHKOpjV3uP9Df8O6yi+frCFtWYC+vz27CANGGDQQlUB3v007P8JY2W0PKkAU/6066MTlWh3O/kClP2+7JMP31wNRsEBuv7p6/wZbF7qRQYBcf+c61cms17wROUBb/xi7XIUEWacPiIBAf0H7UutsruCugUBdv2T7YOjVMthvT8FZP317mDpcPcpbKoEjP6m7oLmvvzWbgoEjv8+7jbnBvrRZq4DRf7H7OMRu1xWRL4CPv8Z7E9JR0JUUWAC5f/e7A+i9NkHu3UGVvSY91nO/hLwXg3up/SV9XCRxiDNKS314PHc7YJzbuNP0tb27fBb7haZ9B9T5eP3HfB57j+jlzcP9ab4N+8N7lmpSEGl/Gf45O8/7JB2OuF13YX5Iu+S63RsHMgc4Q/6Pu5N68hc2rFa5sr3/O966+dtbNT40sT4sO6J6hZhV70x2Az5sO1M6kFPtKl33xX3BfD76kxi3s8wxY33wu4n6rpVyby0zKz30+376UdFuqyG1kr2AfCv6vBV9sqPtkn2L+8W6jJEbLaXwC72eu4E6lMtaKdgzw3up/SV9RCqAC++GMUGdQZW9Jj3Ba8v089V5AST+6TvnQKrXQw6UwNGAIbt1PUyZ/A98QMjAULtPb7Ur0C27wMpAUXtI70tuBmuvQPBAbnsJcpBmMje5/0Q/wvrH755sI61aAL7/PXsNQ0RYL1CWAHg/TLsFwpcZaE8rABV/rPruxONaGc7+wKU/b3sqA/aXPpFxAG7/ufrERplXthFCgFy/5vrbSapXuJE5wFw/GDtihQJZow+JAED/QbtPa3Iu3q6BwF4/ZLteaNry1K9QQVk/fTuTulz9xJsrQSM/qXucebE/MBuDQSO/z7uJecJ+rdmsQNG/sbs9hGzXENEwgI//xjsW0k0QlhRYwLm/93sCaIL2vS6dQZW9Jj3YM4OE+peDe6n9JX1cJHGIM0pLfXg8dztg3Nu41DS1vbt8FvuFpn2H1Ll4/cd8HnuPqOWNw/1pvg27w7uWalIQaT8Z/jk7z/skXY94Xfdhfki75LrdWweyB/hD/o+7k3ryVzcsVzmyvf873rr6G1t1PvSxPiw7onqF2FXvTLYDPmw7UzqQE+yqXrfFvcF8PzqTGLazzPFjffC7ifquVXDvLjMrPfT7fvpRkW1rIzWSvYB8K/q8FX1yo+2SvYv7xbqMURrtpfALvZ67gTqVC1op17PDe6n9JX1EKoAL74YCAd1Blb0mfcDrzHTz1XkBJP7pe+vAqldATpVA0YAh+3o9TJn6T30AyMBQ+0ovuavPLbyAykBRu0PvUC4F67AA8EBuuwOylCYvd7o/RP/DOsNvniwn7VoAvz89uxHDQ1gtUJZAeH9M+wqClllmTyuAFf+s+vSE4doYTv8ApX9vuy6D9Rc8kXFAbz+6OsmGl5e0UUMAXT/m+uAJp9e3kTnAXH8Ye2eFARmhj4lAQT9B+0xrdm7d7oIAXn9k+1wo37LS71CBWP99e5O6Xn3BWyuBIz+pu5w5sv8tW4PBI7/Pu4j5w76qmayA0b+x+wIEq5cOkTDAkD/GexnSSVCWlFlAuf/3ewDoh3a67p1Blb0mfdmzhsT514N7qf0lfVwkcYgzSkt9eDx3O2Dc27jUNLW9u3wW+4WmfYfUuXj9x3wee4+o5Y3D/Wm+DbvDu5YqUhBo/xn+OTvP+yRdj3hd92F+SLvkut1bB7IH+EP+j7uTevJXNyxXebK9/zveuvobW3U+9LE+LDuieoXYVe9M9gM+bDtTOpAT7Kpet8W9wXw/OpMYtrPM8WN98LuJ+q5VcO8uMys99Pt++lGRbWsjNZK9gHwr+rwVfXKj7ZK9i/vFuoxRGu2l8Au9nruBOpULWinXs8N7qf0lfUQqgAvvhhLB3UGVvSZ9wKvMtPPVeQEkvuk78ECq10GOlYDRwCI7fj1MmfyPfQDJAFE7R2+8q87tvIDKQFG7QO9S7gYrsADwgG77AnKW5i33uf9FP8O6wa+cbCztWgC/Pz37FkNDGC6QlkB4f007DoKWWWePK0AV/606+AThmhnO/wClf2+7M4P1FzzRcUBvf7p6zkaW17TRQsBdP+c65Imml7fROcBcfxi7a4UAmaLPiUBBf0H7Sat5Lt6uggBef2U7WijjMtPvUIFY/317l/pdvcEbK8EjP6m7oTmxfy0bg8Ejv8/7jnnDPqoZrIDRv7H7BkSrFw+RMMCQP8Z7HRJGkJXUWUC5//e7PyhLdrwunUGVvSZ92rOJhPkXg3up/SV9W6RwyDLKS714PHc7YNzb+NR0tb27fBc7haZ9B9T5eP3HvB57j6jlTcQ9ab4N+8O7lmpSEGm/Gj45O9A7JF2P+F13YX5Iu+S63ZsIMge4RD6Pu5N68lc3rFa5sv3/O966+ltb9T70sT4se6K6hhhWb012Az5se1N6kJPtKl73xb3BfD86k1i3c80xY33wu4n6rtVyLy4zK331O376UtFuqyL1kr2AvCw6vBV9MqRtkr2L+8X6jJEabaZwC72eu4F6lQtZqdizw3up/SV9Q6q/S6+GI0HdQZW9Jn3Aa8x089V5QST+6TvwwKjXTI6UwNHAIvt8vUjZxw+8QMlAUftLL75rzC27wMqAUrtDb1TuA2uvAPDAb/sK8pcmKre5f0T/xLrGL5isL+1ZwL8/PjsVw0DYOFCVwHi/TbsOApPZco8qwBY/rfr2hN9aJA7+gKW/cDszQ/KXBtGwwG9/uzrMxpUXvZFCAF1/6DriSaVXv9E5gFx/GPtpxT6ZbE+IwEE/QntMK3ku3K6BwF4/ZbtdKOLy1K9QQVj/fbugula9xRsrQSM/qjuouao/MZuDQSP/0HuW+f0+b1msANH/snsGhKkXGVEwAJB/xzsbkkVQmFRYgLo/+LsCKIu2vu6dQZW9Jn3Yc4ZE+ZeDe6n9JX1cJHGIM0pLfXg8dztg3Nu41DS1vbt8FvuFpn2H1Ll4/cd8HnuPqOWNw/1pvg27w7uWKlIQaP8Z/jk7z/skXY94Xfdhfki75LrdWweyB/hD/o+7k3ryVzcsV3myvf873rr6G1t1PvSxPiw7onqF2FXvTPYDPmw7UzqQE+yqXrfFvcF8PzqTGLazzPFjffC7ifquVXDvLjMrPfT7fvpRkW1rIzWSvYB8K/q8FX1yo+2SvYv7xbqMURrtpfALvZ67gTqVC1op17PDe6n9JX1EKoAL74Y0Ad2Blb0mfcBry7TzVXmBJP7pO+gAopdjjpNA0cAkO299f1mbj7pAyYBTe1yvuivFLbnAysBUO1JvUW48K20A8QBxeyNykGYmN7h/Q7/Fetivjqwu7VmAvv8+uwsDe1fNENUAeD9OewFCjplHj2nAFb+uuuhE3Fo3Dv4Apb9wuyhD7Ncb0a/Ab3+7+sFGkReRUYDAXT/pOtWJo9eSUXmAW/8ZO1yFOtl/z4iAQL9C+1krcq7WLoFAXX9mO2lo2nLTb1ABWX9+O6p6RP3P2ypBI3+q+7E5l38724IBI//Re6D56357matA0j+zOzyEZFcuES8AkH/IOxASSJCgVFdAuf/5uw0ogzaBbt2Blb0mfc8zuIS8V4N7qf0lfVwkcYgzSkt9eDx3O2Dc27jUNLW9u3wW+4WmfYfUuXj9x3wee4+o5Y3D/Wm+DbvDe5YqUhBo/xn+OTvP+yRdj3hd92F+SLvkut1bB7IH+EP+j7uTevJXNyxXebK9/zveuvobW3U+9LE+LDuiuoXYVe9M9gM+bHtTepAT7Kpet8W9wXw/OpMYtrPM8WN98LuJ+q5VcO8uMys99Pt++lGRbWsjNZK9gHwr+rwVfXKj7ZK9i/vFuoxRGu2l8Au9nruBOpULWinXs8N7qf0lfUQqgAvvhgTCHYGVvSY9wKvKtPLVeYElPuk72kCYV0OO0QDRwCW7W31xmbbPt8DKAFU7dG+16/ptd0DLQFX7Zu9OLjEragDxwHN7BTLHph73tr9Bv8Z68W+EbCqtWMC+/z77OcMyV+nQ1AB3v077LsJGWWOPaMAU/6960sTWWhKPPUCl/3E7GMPklzfRrkBvP7y678ZLV6xRvwAcv+o6wsmhl6qReUBbfxk7SEU0mVtPyAB/vwM7bOtpbssugEBcf2Z7fCjNss9vTwFZ/367tLpsfZ4bKQEj/6u7uTm9fsnbwAEkP9K7rHnSfkxZ6gDS/7P7LIRcVwrRbUCQ/8l7PhINkKzUVUC5v/r7Hii2NkLu3YGVvSY9wjOjhICXw3up/SV9XCRxiDNKS314PHc7YNzbuNQ0tb27fBb7haZ9h9S5eP3HfB57j6jljcP9ab4Nu8N7lmpSEGk/Gf45O8/7JF2PeF33YX5Iu+S63VsHsgf4Q/6Pu5N68lc3LFc5sr3/O966+htbdT70sT4sO6K6hdhV70z2Az5se1N6kBPsql63xb3BfD86kxi2s8zxY33wu4n6rlVw7y4zKz30+376UZFtayM1kr2AfCv6vBV9cqPtkr2L+8W6jFEa7aXwC72eu4E6lQtaKdezw3up/SV9RCqAC++GFUIdgZW9Jf3BK8i08dV5gSV+6TvHQIuXaQ7OANIAJ3tBPWEZls/0QMqAVztRb/Ar7e1zwMvAV/tAL4ouI+tmQPJAdbstMv2l1Te0v39/hzrPb/nr421YAL6/PzsjAyfXy5ESwHc/T3sWAnvZBo+nQBQ/sDr3xI+aMw88QKY/cfsCQ9oXGVHsgG7/vbrYBkRXi9H8wBw/63rpCV8Xh5G4wFq/GXtuBO2Ze0/HQH6/A3tGK5yu/e5/QBr/ZvtTqTyyim9OAVq/f3uAuo+9r1snASR/rPuC+d++2hv9gOR/1Du5efX+IFnogNN/tPsXRFLXLRFrQJE/ynsZretvRGuSwLl//HszqKT2RC7dgZW9Jf3xs0iEhdfDe6n9JX1cJHGIM0pLfXg8dztg3Nu41DS1vbt8FvuFpn2H1Ll4/cd8HnuPqOWNw/1pvg27w3uWKlIQaP8Z/jk7z/skXY94Xfdhfki75LrdWweyB/hD/o+7k3ryVzcsV3myvf873rr6G1t1PvSxPiw7orqF2FXvTPYDPmx7U3qQE+yqXrfFvcF8PzqTGLazzPFjffC7ifquVXDvLjMrPfT7fvpRkW1rIzWSvYB8K/q8FX1yo+2SvYv7xbqMURrtpfALvZ67gTqVC1op17PDe6n9JX1EKoAL74YmAh2Blj0lvcIrxrTxVXlBJj7pO/FAfVcQDwsA0kAo+2O9Dtm3T/DAy0BZO3Lv6CvgLXBAzMBZ+14vg64Va2KA80B3+xlzMGXMd7L/fX+HuvHv7KvbbVdAvr8/ewkDHFfukRGAdr9P+zqCMJkpD6XAE3+wutlEiBoTz3sApr9yeymDjlc8EerAbv++uvyGPJdtUfqAG7/seswJW5enkbhAWn8Ze1CE5ZlckAaAff8Du2Irjq7vLn5AGf9nO23pKfKD70zBW/9AO8l6r/1A22UBJX+t+4h5/j6qm/sA5T/Vu4M6Fb402ebA1H+1+z7ECFcQkakAkb/LuzQt4y9z61AAuX/9+wuo0TZEbt2Blj0lvd+zawRL18N7qf0lfVwkcYgzSkt9eDx3O2Dc27jUNLW9u3wW+4WmfYfUuXj9x3wee4+o5Y3D/Wm+DbvDe5YqUhBo/xn+OTvP+yRdj3hd92F+SLvkut1bB7IH+EP+j7uTevJXNyxXebK9/zveuvobW3U+9LE+LDuiuoXYVe9M9gM+bHtTepAT7Kpet8W9wXw/OpMYtrPM8WN98LuJ+q5VcO8uMys99Pt++lGRbWsjNZK9gHwr+rwVfXKj7ZK9i/vFuoxRGu2l8Au9nruBOpULWinXs8N7qf0lfUQqgAvvhjbCHYGWPSV9wuvE9PCVeUEmful72wBuVzPPCIDSQCp7Rn09GVSQLcDLwFr7VHAgK9JtbQDNQFu7fG+87cbrXwDzwHn7A3NjJcN3sb96/4f61HAf69JtVwC+fz+7LoLQF87RUMB1/1A7HkIkmQmP5IASv7D6+wRAGjLPekCm/3L7EAOC1xwSKUBuv7864UY1F0vSOMAa/+0670kY14OR+EBZvxk7csSdWXuQBgB8/wN7fquA7t/ufUAYv2c7SGlXMrvvC4Fcv0D7znqRvVBbY0El/677innfvrlb+MDlf9b7iHo4PcdaJYDU/7a7JcQ9VvGRp0CR/8y7D24bL2MrTcC5P/77I6j9dgJu3YGWPSV9zfNNRFGXw3up/SV9XCRxiDNKS314PHc7YNzbuNQ0tb27fBb7haZ9h9S5eP3HfB57j6jljcP9ab4Nu8N7lipSEGj/Gf45O8/7JF2PeF33YX5Iu+S63VsHsgf4Q/6Pu5N68lc3LFd5sr3/O966+htbdT70sT4sO6K6hdhV70z2Az5se1N6kBPsql63xb3BfD86kxi2s8zxY33wu4n6rlVw7y4zKz30+376UZFtayM1kr2AfCv6vBV9cqPtkr2L+8W6jFEa7aXwC72eu4E6lQtaKdezw3up/SV9RCqAC++GB0JdgZY9JX3Dq8M08BV5QSb+6bvGwGAXEk9GQNJAK7tr/OzZbVArAMxAXLt0MBerxO1qgM2AXXtZ7/Xt+KscAPQAe7so81Xl+rdwv3i/h7r08BPryS1WgL4/P/sWgsSX6tFQAHV/ULsFghlZJU/jwBG/sXrgRHiZzQ+5gKb/c3s4w3dW+FIoQG5/v/rIRiyXZ9I3gBp/7frVCRSXnpH4AFk/GXtYBJUZVpBFwHv/A7tYa/UukS58wBd/Z3tgqUaysy8KgV1/QfvROrY9HVthwSY/sDuKucR+hVw2wOV/2DuL+h091lokgNV/t3sPBDLWzhHlwJH/zbsobhRvUytMALj/wDt56Ou2Pu6dgZY9JX3+MzJEFpfDe6n9JX1cJHGIM0pLfXg8dztg3Nu41DS1vbt8FvuFpn2H1Ll4/cd8HnuPqOWNw/1pvg27w3uWKlIQaP8Z/jk7z/skXY94Xfdhfki75LrdWweyB/hD/o+7k3ryVzcsV3myvf873rr6G1t1PvSxPiw7orqF2FXvTPYDPmx7U3qQE+yqXrfFvcF8PzqTGLazzPFjffC7ifquVXDvLjMrPfT7fvpRkW1rIzWSvYB8K/q8FX1yo+2SvYv7xbqMURrtpfALvZ67gTqVC1op17PDe6n9JX1EKoAL74YYAl2Blr0lPcRrwjTwFXkBJ77pu/UAFRcmT0TA0sAsO1Z84Rl8kClAzMBde0swUOv7bSiAzkBeO2+v7+3u6xpA9MB8ewLzi+X0t3A/d3+G+sywSivC7VaAvn8/uwKC/Je9EU/AdX9QOzFB0Rk3j+NAEX+w+snEc1nej7lAp39zeyVDb1bKUmeAbn+/uvPF51d5kjaAGj/tuv/I0lev0fgAWT8Y+0JEj5loEEWAe78DO2yr6y6FrnxAFz9m+3MpePJrrwoBXn9CO846on0l22DBJv+wu4Z57/5M3DVA5j/Yu4q6B33gGiPA1j+3uzuD6xbhEeUAkn/N+zyuDa9Ha0rAuP/AO0spHLY67p2Blr0lPfHzHcQal8N7qf0lfVwkcYgzSkt9eDx3O2Dc27jUNLW9u3wW+4WmfUfUOXj9x3wee4+o5Y3DvWm+DbvDu5YqUdBofxn+OTvP+yRdj7hd92F+SLvkut2bB/IH+EP+j7uTevKXN2xXObK9/zveuvpbW3U/NLE+LDuiuoXYVe9NNgM+bHtTepBT7Gpe98W9wXw/OpMYtrPM8WN98LuJ+q5VcO8uMys99Pt++lGRbWsjNZK9gHwr+rwVfXKj7ZK9i/vFuoxRGu2l8Au9nruBOpULWinXs8N7qf0lfUQqgAvvhijCXUGWvSU9xSvBtPAVeMEnvum76oASFy0PQ8DSgCw7Srzd2UDQaADMwF17VLBMK/otJ4DOAF47eG/rLezrGMD0gHy7DfOGpfY3b392f4a61rBC68QtVgC+Pz+7N0K7F4KRj0B0/1A7JYHP2TzP4sAQ/7C6/oQzGeOPuMCnP3N7GkNt1tBSZwBt/7+66QXnF37SNgAZv+269QjT17SR98BYvxi7doRPGW0QRUB7PwL7divj7oLue8AWf2b7eylv8mpvCUFef0I7y/qd/SqbYAEnP7C7grnrflEcNEDl/9i7h7oC/eXaI0DV/7e7MIPqFucR5ECSP837Bi5Hr0QrScC4v8A7UekTNjqunUGWvSU97HMURByXw3up/SV9XCRxiDNKS314PHc7YNzbuNQ0tb27fBb7haZ9h9S5eP3HfB57j6jljcP9ab4Nu8N7lipSEGj/Gf45O8/7JF2PeF33YX5Iu+S63VsHsgf4Q/6Pu5N68lc3LFd5sr3/O966+ltbdT80sT4sO6K6hdhV7002Az5se1N6kFPsal73xb3BfD86kxi2s8zxY33wu4n6rlVw7y4zKz30+376UZFtayM1kr2AfCv6vBV9cqPtkr2L+8W6jFEa7aXwC72eu4E6lQtaKdezw3up/SV9RCqAC++GOUJdQZY9JT3Fa8H08JV4wSc+6bvoQBXXKQ9DgNHAK/tJfOFZfJAnwMwAXTtUcEer/m0nQM1AXft4L+bt8GsYwPPAfDsMM4Tl+vdvf3V/hnrWcH5riK1WAL1/P7s1wr7XvpFPAHP/UDskAdLZOQ/iwA//sLr8xDXZ34+4gKZ/czsYg3IWzBJmwG0/v3roResXelI1wBj/7XrzyNdXsBH3wFf/GLt1hFKZaJBFAHp/Avt06+Cuhy57wBW/Zrt5KW0ybi8JQV3/QjvKuqM9K5tfwSZ/sHuCOe/+Udw0QOV/2HuF+gZ95pojANU/t3svA+3W4xHkAJF/zbsFLkPvSCtJgLf///sPKRB2Pe6dQZY9JT3t8xYEHJfDe6n9JX1cJHGIM0pLfXg8dztg3Nu41DS1vbt8FvuFpn1H1Dl4/cd8HnuPqOWNw71pvg27w7uWKlHQaP8Z/jk7z/skXY84Xfdhfki75LrdWwdyB/hD/o+7k3ryFzcsVvmyvf873rr6W1t1PzSxPiw7orqF2FXvTTYDPmx7U3qQU+xqXvfFvcF8PzqTGLazzPFjffC7ifquVXDvLjMrPfT7fvpRkW1rIzWSvYB8K/q8FX1yo+2SvYv7xbqMURrtpfALvZ67gTqUy1np1/PDe6n9JX1EKoAL74YKAp1Blj0lPcUrwnTwlXjBJz7pu+zAHdccz0QA0cArO1C86ZlyECiAy8BcO0lwRuvG7WfAzQBc+24v5W34qxlA84B7Oz+zR6XDd69/db+GusuwfauRLVXAvT8/ezwChhfykU8Ac/9P+yrB2ZktD+LAD/+wusSEexnTz7iApj9zOx7DeVbAUmcAbP+/Ou7F8VdukjYAGL/tOvtI3FekUfeAV/8Y+3zEWJlckEUAen8C+2ur4S6P7nvAFf9m+2+pb3J07wmBXb9Bu8n6sH0pW2BBJn+v+4K5/X5P3DTA5T/X+4R6FX3j2iNA1P+3OzUD9RbXEeRAkT/NOzwuAm9Q60oAt7//ewWpEzYCrt1Blj0lPfQzH8Qa18N7qf0lfVwkcYgzSkt9eDx3O2Dc27jUNLW9u3wW+4WmfUfUOXj9x3wee4+o5Y3DvWm+DbvDu5YqUdBofxn+OTvP+yRdj7hd92F+SLvkut2bB/IH+EP+j7uTevKXN2xXObK9/zveuvpbW3U/NLE+LDuiuoXYVe9NNgM+bHtTepBT7Gpe98W9wXw/OpMYtrPM8WN98LuJ+q5VcO8uMys99Pt++lGRbWsjNZK9gHwr+rwVfXKj7ZK9i/vFuoxRGu2l8Au9nruBOpULWinXs8N7qf0lfUQqgAvvhhrCnUGWPSU9xSvDtPFVeMEm/ul79kAp1wlPRQDRgCo7Xjz12WFQKcDLQFr7dbAI69MtaQDMwFu7W6/lrcVrWoDzAHm7KXNOZc23r392f4b693ABa9stVcC9Pz97CELQl+ART0Bz/0/7N0Hj2RnP4sAP/7B60wRDmgBPuMCl/3K7KwND1y3SJ0Bsv776/EX6F1uSNkAYv+y6ygkil5FR94BX/xj7SsSg2UoQRQB6vwM7W6vkbpzufAAWf2b7X+l1sn5vCcFdf0E7yPqFvWPbYQEl/687gnnS/oqcNYDk/9b7gfoqPd0aI4DUf7Z7AIQ/VsQR5MCQv8x7LK4CL14rSsC3v/67Nmjadgju3UGWPSU9/jMwhBfXw3up/SV9XCRxiDNKS314PHc7YNzbuNQ0tb27fBb7haZ9h9S5eP3HfB57j6jljcP9ab4Nu8N7lmpSEGk/Gf45O8/7JF2PeF33YX5Iu+S63VsHsgf4Q/6Pu5N68lc3LFc5sr3/O966+htbdT70sT4sO6K6hdhV70y2Az5se1N6kBPsql63xb3BfD86kxi2s8zxY33wu4n6rlVw7y4zKz30+376UZFtayM1kr2AfCv6vBV9cqPtkr2L+8W6jFEa7aXwC72eu4E6lQtaKdezw3up/SV9RCqAC++GK0KdQZY9JX3EK8T08VV4wSa+6XvCgHeXMk8GQNFAKTtvfMRZjhArQMsAWbtfcArr4O1qgMxAWntG7+Yt0ytcQPKAeHsPc1Yl2Xev/3c/h3rgMAbr5S1WALz/P7sXwtxXylFPgHP/T/sHwi9ZBA/jABA/sHrkREwaKw95AKV/crs6Q09XGJInwGy/vrrNBgNXhpI3ABi/7HrbSSkXvNG3gFg/GXtcRKnZdFAFAHr/A3tIq+kuq+58QBb/ZztNaX5ySS9KgVz/QLvJOp19XNthwSW/rnuE+er+hFw2wOS/1fuB+gJ+FNokANP/tjsPRAqXLdGlgJA/y/sZ7gMvbStLwLe//fskaOQ2D+7dQZY9JX3KM0UEU5fDe6n9JX1cJHGIM0pLfXg8dztg3Nu41DS1vbt8FvuFpn2H1Ll4/cd8HnuPqOWNw/1pvg27w3uWKlIQaP8Z/jk7z/skXY94Xfdhfki75LrdWweyB/hD/o+7k3ryVzcsV3myvf873rr6W1t1PzSxPiw7orqF2FXvTTYDPmx7U3qQU+xqXvfFvcF8PzqTGLazzPFjffC7ifquVXDvLjMrPfT7fvpRkW1rIzWSvYB8K/q8FX1yo+2SvYv7xbqMURrtpfALvZ67gTqUy1np1/PDe6n9JX1EKoAL74Y8Ap1Blj0lfcPrxjTyFXjBJn7pe9JARddYjwfA0UAoO0R9E5m4z+0AyoBYO0XwDuvvLWyAzABY+28vqO3ha15A8kB2+zGzH6Xkt7A/eL+HusVwEKvtLVYAvT8/eysC6FfyEQ/AdH9P+xtCOxkrz6OAEL+wevmEVNoTz3lApX9yOwzDm1cAUihAbL++OuDGDFeu0ffAGT/r+vCJLpel0bdAWL8Ze3GEstlckAUAe78Du3KrsG67rnyAF79nO3hpCfKT70sBXH9/+4j6tv1UG2MBJX+te4d5xb772/hA5L/U+4B6HL4J2iSA03+1eyGEFhcVEaZAkD/LOwRuBi99K00At7/9OxBo8PYWbt1Blj0lfdizW8RPl8N7qf0lfVwkcYgzSkt9eDx3O2Dc27jUNLW9u3wW+4VmfUfUuXj9x3wee49o5Y3EPWm+DbvDe5WqUdBpPxn+OTvP+yRdj3hd92F+SLvkut1bB7IH+EP+j7uTevJXNyxXObK9/zveuvpbW3U/NLE+LDuiuoXYVe9NNgM+bHtTepAT7Gpet8W9wXw/OpNYtvPM8WN98LuJ+q6VcW8t8ys99Pt++lHRbasi9ZK9gHwr+rwVfXKj7ZK9i/vFuoxRGu2l8Au9nruBOpULWinXs8N7qf0lfUQqgAvvhgzC3UGWPSW9w6vHdPKVeMEmful74wBUF31OyYDRQCc7Wr0jGaJP7wDKQFb7ay/Tq/0tboDLwFe7Vq+rbfBrYIDxwHV7EjMp5e+3sP96P4g66S/ca/NtVgC9fz+7P0Lz19jREAB0/0/7MEIGGVNPpAARP7C60USdGjsPOYClP3I7H4OnlybR6MBs/7469IYVl5XR+MAZf+u6xcl0F43Rt0BZPxn7SAT7mUQQBUB8fwQ7W+u5LoruvQAYv2e7YqkWsp5vS8Fb/397iDqRPYpbZAElP6z7iLnf/vLb+cDkv9Q7vrn2vj4Z5UDTP7T7NMQhVztRZ0CP/8q7Li3Kb00rjkC3//y7PCi+9hwu3UGWPSW957NzBEsXw3up/SV9XCRxiDNKS314PHc7YNzbuNQ0tb27fBb7haZ9h9S5eP3HfB57j6jljcP9ab4Nu8N7lmpSEGk/Gf45O8/7JF2PeF33YX5Iu+S63VsHsgf4Q/6Pu5N68lc3LFc5sr3/O966+htbdT70sT4sO6K6hdhV70y2Az5se1N6kBPsql53xb3BfD86kxi2s8zxY33wu4n6rlVw7y4zKz30+376UZFtayM1kr2AfCv6vBV9cqPtkr2L+8W6jFEa7aXwC72eu4E6lQtaKdezw3up/SV9RCqAC++GHULdAZW9Jb3Da8h08xV4gSW+6TvzAGDXYk7LANDAJjtv/TFZjA/wwMmAVXtR79irya2wQMrAVjt/r2+t/StigPEAc7szMvOl+Hexf3t/iDrOL+tr9W1WALz/P3sSQz5XwBEQQHS/T7sEQlAZeg9kQBF/sHrmhKQaIw85wKS/cbsyw7GXDlHpgGy/vXrJRlyXvlG5gBl/6zrcCXfXttF3AFk/GftdhMMZrA/FQHy/BDtGq4Hu2K69QBk/Z3tOaSNypq9MQVr/fruFeqm9v5slASQ/q/uHufk+6Jv7AOP/0vu6uc/+cZnlwNI/tDsHBGsXIhFoAI8/yfsZrc7vW+uPgLe/+7spKIy2YC7dAZW9Jb31s0mEhtfDe6n9JX1cJHGIM0pLfXg8dztg3Nu41DS1vbt8FvuFpn1H1Dl4/cd8HnuPqOWNw71pvg27w7uWKlIQaL8Z/jk7z/skXY84Xfdhfki75LrdWwdyB/hD/o+7k3ryFzcsVvmyvf873rr6W1t1PzSxPiw7orqF2FXvTTYDPmx7U3qQU+xqXvfFvcF8PzqTGLazzPFjffC7ifquVXDvLjMrPfT7fvpRkW1rIzWSvYB8K/q8FX1yo+2SvYv7xbqMURrtpfALvZ67gTqUy1np1/PDe6n9JX1EKoAL74YuAt0Blb0l/cLryPTzFXiBJX7pe//AaRdLjszA0MAlO0F9e9m5D7LAyUBUe3/vnGvRbbJAyoBU+2+vcm3FK6TA8IByuxoy+mX997K/fP+H+vmvuqvwbVaAvT8/eyHDBRgrkNEAdT9PuxRCVxlkz2UAEf+wOvkEqJoOjzqApL9xuwFD+Fc5UaqAbP+9OtiGYReqUbsAGb/quuyJeZekEXdAWb8aO28Ex5mYT8WAfX8EO3YrSm7hbr3AGf9ne38o7rKqb00BWn9+e4B6u/21GyYBI/+re4R5yz8em/yA47/SO7U54f5lWebA0f+z+xWEcRcNEWlAjz/JOzZSLFCalFEAt//6+xsomHZgLt0Blb0l/cBzmwSDV8N7qf0lfVwkcYgzSkt9eDx3O2Dc27jUNLW9u3wW+4WmfUfUOXj9x3wee4+o5Y3DvWm+DbvDu5YqUdBofxn+OTvP+yRdj7hd92F+SLvkut2bB/IH+EP+j7uTevKXN2xXObK9/zveuvpbW3U/NLE+LDuiuoXYVe9NNgM+bHtTepBT7Gpe98W9wXw/OpMYtrPM8WN98LuJ+q5VcO8uMys99Pt++lGRbWsjNZK9gHwr+rwVfXKj7ZK9i/vFuoxRGu2l8Au9nruBOpULWinXs8N7qf0lfUQqgAvvhj7C3QGVvSX9wqvJ9POVeIElful7y0Cul3cOjoDRACQ7UL1D2egPtMDJAFM7be+iq9bttEDKgFP7X694LcsrpwDwgHF7AnLCZj/3s79+v4d65O+PbCYtVwC9fz87LsMJWBmQ0cB1v087IwJbWVMPZgASv6+6yITrGj6O+wCkv3E7DsP8FygRq8BtP7y650Zi15nRvEAaf+n6+4l415WRd4BaPxn7fkTKGYePxgB+PwP7aGtSrubuvoAa/2b7cqj5cqtvTYFaP337ujpKveqbJ0Ejv6q7v7mbvxTb/gDjv9F7rnnxPllZ58DRv7M7IcR0lzsRKoCPP8h7AtJm0JQUUoC4P/o7EGijNl1u3QGVvSX9yTOoxICXw3up/SV9XCRxiDNKS314PHc7YNzbuNQ0tb27fBb7haZ9h9S5eP3HfB57j6jljcP9ab4Nu8O7lipSEGj/Gf45O8/7JF2PeF33YX5Iu+S63VsHsgf4Q/6Pu5N68lc3LFd5sr3/O966+htbdT70sT4sO6J6hdhV70z2Az5se1N6kBPsql63xb3BfD86kxi2s8zxY33wu4n6rlVw7y4zKz30+376UZFtayM1kr2AfCv6vBV9cqPtkr2L+8W6jFEa7aXwC72eu4E6lQtaKdezw3up/SV9RCqAC++GD0MTwZB9Kb3b6/m04VWqgRv+6jvq/niWiU/kgLe/2Htlu55ZVpBEQPQACLtjcTxq0y2DgPVACXt8sLusxSuyAJmAZrsJNKXlADhaf3q/dbqBsNvs4quNAJ9/MzsqgOXXhtHFAE5/fbrYQC7Y8VAYwCW/WnrxAn6Zz4/swIs/aDsOgaGW3pKZAEj/rPrfBAeXi5KlwC+/lnrxBylXwVJwgHf+y3tpQp4ZX5C8gBV/MXsQrXWteG3ugDC/E7tUKoCxL27zgRK/QHvNuYA85pvFQRb/qfu2OJI+MpxWQNE/zTuGeQi9cpqSgP1/bbsmwh7W/5IRwLL/vfr5b7nuNarwgFf/7Xs7KcI0ka6TwZB9Kb3O8nWC2NgDe6n9JX1cJHGIM0pLfXg8dztg3Nu41DS1vbt8FvuFpn2H1Ll4/cd8HnuPqOWNw/1pvg27w7uWalIQaT8Z/jk7z/skXY94Xfdhfki75LrdWweyB/hD/o+7k3ryVzcsVzmyvf873rr6G1t1PvSxPiw7onqF2FXvTPYDPmx7U3qQE+yqXrfFvcF8PzqTGLazzPFjffC7ifquVXDvLjMrPfT7fvpRkW1rIzWSvYB8K/q8FX1yo+2SvYv7xbqMURrtpfALvZ67gTqVC1op17PDe6n9JX1EKoAL74YgAysBe3z5vcmsZDXwVmuA8D6ru8s2K5LVFHA/zz9oeyv1BdfQ0mU/0b+Uuxp2yGeMsWP/0n+Vuw72LGiMr7u/oH+1utj8yaOVfei/FL4COs/yBzSc5eiAW76Wuyo4cVUw1VoAHD6Wute3eBYR0+2/1/6tOq95JRg1UujAUr7RexR4oRRllgzAGH7FOsE6/lXEVdG/2z7juoG9kVeXlSYAaL5peyd6F9eZlC0AJP5KOzD0S+md7hEALz5tOy/w8qvGcLIAmH8B+8t2C7lg3XAAd78Vu6B0oXrn3XTACb9i+1O1Xnm1HObAUL8duyz47dRlFd4AGb8eet/5CSpc6iN/3v8Bux3wWi3ZsKsBe3z5veAuT7wLGEN7qf0lfVwkcYgzSkt9eDx3O2Dc27jUNLW9u3wW+4WmfUfUOXj9x3wee4+o5Y3DvWm+DbvDu5ZqUdBo/xn+OTvP+yRdjzhdt2F+SLvkut1bB3IHuEP+j7uTevIXNyxWubK9/zveuvobW3U+9LE+LDuieoXYVe9M9gM+bHtTepAT7Kpet8W9wXw/OpNYtvPM8WN98LuJ+q6VcW8t8ys99Pt++lHRbasi9ZK9gHwr+rxVfXKkbZK9i/vFuoyRGu2mMAu9nruBOpVLWenX88N7qf0lfUQqgAvvhjDDI4F5vPm9zOxt9hyWoUDjfqM737VTkNKVMH/PP0x7HEmyZ/gtHn/QP7h6yPXyaBHzHX/Q/7l61LVlqIYybn+Xf6G6/D0qpMb/sv8AfiF65HR1KZxwtkBkfoC7PTdiU2hWbcAp/rn6vrZ4lE6UxUApPox6uPgRFpuUNIBbvsG7BHe00kTXIMAnvu06knm4lBEW6X/sfsX6szw9VdgWc8Bvvkz7DzlMFgvVfYAt/mk64PWTKnDsn8AzPkv7M7GgLOPvqACOPz/7irQBN9pcbABs/wu7pLL6OKccN8AHP1S7eTM/OAecLoBXvxS7Jff50kmW7MAl/w96zXs6qyIorn/lPyv67DH8bhpvo4F5vPm91u2yekTYA3up/SV9XCRxiDNKS314PHc7YNzbuNQ0tb27fBb7haZ9R9Q5eP3HfB57j6jljcO9ab4Nu8O7lmpR0Gj/Gf45O8/7JF2POF33YX5Iu+S63VsHcgf4Q/6Pu5N68hc3LFb5sr3/O966+htbdT70sT4sO6J6hdhV70z2Az5se1N6kBPsql63xb3BfD86kxi2s8zxY33wu4n6rlVw7y4zKz30+376UZFtayM1kr2AfCv6vBV9cqPtkr2L+8W6jFEa7aXwC72eu4E6lQtaKdezw3up/SV9RCqAC++GAUN8AUo9Kb3kq9c16tYLwTZ+kTva/M1OKZJOwMwAGTtmvpDVQFclgM2AYnthcfnv1itlAM5AY/tTsdGwA+tBQPQAWLt6tiIqSXF+/wkACrrxMqZur+xjwMK/RTsJvoWP/xW6QIi/iPrjPiERUpRiAK8/oDqBwAqTAVTAASv/XDsY/kBOwNYTgMI/1frzAGYPxtbxALM/9fqHQzPQ85dCwNi/O3rZ/0fSLNTiwIH/VPrEypXP75m/AFT/arrz8iSymaceATK/HTvjcRm2hRcMQT4/eXu7MBR4Odc+QMG/0HuucBQ4Y9dXwRV/hftHPvDOmZV5gN2/zPsuCJGNuhtAQPj/5zsl8V62BKf8AUo9Kb3C7up9y5hDe6n9JX1cJHGIM0pLfXg8dztg3Nu41DS1vbt8FvuFZn1H1Hl4/cd8HnuPaOWNw71pvg27w7uV6lHQaL8Z/jk7z/skXY84Xfdhfki75LrdWwdyB/hD/o+7k3ryFzcsVvmyvf873rr6W1t1PzSxPiw7orqF2FXvTTYDPmx7U3qQU+xqXvfFvcF8PzqTWLbzzPFjffC7ifqulXFvLfMrPfT7fvpR0W2rIvWSvYB8K/q8FX1yo+2SvYv7xbqMURrtpfALvZ67gTqUy1np1/PDe6n9JX1EKoAL74YSA1xBmP0hfdTrXXWnlYRBf/6Ae/SFRFE6jc2Bn8A+e2gJ5JLtlsPBy8BCu6LrpjmkawRBzEBEe6LrpjmkazbBvgBQe6Qq1/sBauEA4UHv+8aXYnjcVKGBOn9cewSH5BE9kcyBFv/5OtEHnhLcEP1AzEAfuuQJiFON0ZPBTf+n+zBHThBS0gDBfD/9evTJtlBwUvFBPMAv+tqMUBBAk+9A5X9e+y4EYtSYzWPA0v+yOtGJodPp0RPA/D+k+tOPb5DZ1JIBoz8Ju8400rwkVJ3Bs/9xO4f0T73mFaPBvP+QO5V0an32VYjBnv+GO04HiVCJUMCBtv/e+xQQ5cnsGGgBY0AM+00r+32uKFxBmP0hfeNySYU7l0N7qf0lfVwkcYgzSkt9eDx3O2Dc27jUNLW9u3wW+4WmfYfUuXj9x3wee4+o5Y3D/Wm+DbvDu5YqUhBpfxn+OTvP+yRdj3hd92F+SLvkut1bB7IH+EP+j7uTevJXNyxXObK9/zveuvobW3U+9LE+LDuieoXYVe9M9gM+bHtTepAT7Kpet8W9wXw/OpNYtvPM8WN98LuJ+q7Vca8t8ys99Pt++lIRbesi9ZK9gHwr+rwVfXKj7ZK9i/vFuoxRGu2l8Au9nruBOpULWinXs8N7qf0lfUQqgAvvhiLDZUGY/SU9/Or4tdmVmkFp/rG7s4bq0wBL+EG6/887bA2YEpeVc8HfAAe7bykF/K4stIHfQAk7Yee3/96sQwIRQFL7QFkh+DwRzkMbgaZ7XdAebhmIKsEe/0r7PEmtEvPPmEE7f6X644mEFKqOiYEw/8y62cvZ1MMPYAFtf0u7Gslu0g0P0AFa/936/0uP0gmQhEFcAA86xg6OkbwROEDPf1g7OkZvVkfLqID9P2y6xIyzlK1PWoDoP6O67tKgUHPSsUGEfyW7rfYkPxqUQYHSv0e7n7XPAPMVSYHZf6L7bbXBAOvVGwG6f157BMkzkr2N1MGOv+/61ZMsCvSVikGCwBs7Aql2PmgqJUGY/SU9+7O2R/HWQ3up/SV9XCRxiDNKS314PHc7YNzbuNQ0tb27fBb7haZ9R9Q5eP3HfB57j6jljcO9ab4Nu8O7lipR0Gh/Gf45O8/7JF2PuF33YX5Iu+S63ZsH8gf4Q/6Pu5N68lc3bFb5sr3/O966+htbdT70sT4sO6J6hdhV70z2Az5se1N6kBPsql63xb3BfD86k1i288zxY33wu4n6rpVxby3zKz30+376UdFtqyL1kr2AfCv6vBV9cqPtkr2L+8W6jFEa7aXwC72eu4E6lMtZ6dfzw3up/SV9RCqAC++GM0NagZJ9KT3nKuT2pNXPwUV+oXuqfu9QsRBywRn/53sFxKqU+1cYQVTALXsC7ik0cuvYQVVALvsS1Qh3GpVKgaWAMvsaD6QuPw6nAz3/vLsJgtoo/oCYwQy/FXrdQTkR3JPwANU/W/qFgQ5TsRKVwP2/djpRgxvUzJM+gTH/JDrcQMbRINQTwQq/oDqiwxtRzlTzwP7/gnqqRcCSqhVwwOf+1LrqffvUAI9gQMg/Hrqgw7tU3dMFwOe/CfqaSLAUZFV2AX3+4Pu9cod5YdbsgUx/QPulMck7FZehwVE/mTt9Mfi679djAVk/RfsgAH8RDxIOAV6/hfr5iuhO7tkfwQu/3XrGLmh2+mgagZJ9KT3p7t3B/FeDe6n9JX1cJHGIM0pLfXg8dztg3Nu41DS1vbt8FvuFZn1H1Hl4/cd8HnuPaOWNw71pvg27w7uV6lHQaL8Z/jk7z/skXY94Xfdhfki75LrdmwfyB/hD/o+7k3rylzdsVzmyvf873rr6W1t1PzSxPiw7orqF2FXvTTYDPmx7U3qQU+xqXvfFvcF8PzqTWLbzzPFjffC7ifqulXFvLfMrPfT7fvpR0W2rIvWSvYB8K/q8VX1ypG2SvYv7xbqMkRrtpjALvZ67gTqVC1np2DPDe6n9JX1EKoAL74YEA40BjL0sPd9q2jd4VgBBX75Ru72z70jHlvfAR/9ROss1PJK3F2CAST+ausD6gOsYbl9ASX+b+tgviwdN5b6AaH+5esXMzuhUzeTB7v7/e3oC/yTpux9BOb6p+pc0kcwamK/A2L7V+kn0Xs26F1UA5/7hOj81a9AVF1MBKz7++qt0uErKGRwA1X8dOm+2Gg0tWXNAp78p+j74K49pWaNBBH6fuo91yk9V2DzA0D6sulC9B+0m51QAxX6/OnH7IG07KQEBDL7HO7dy27ERmQjA9T7Vu0+xMrK4WNuAln8cexzxNnKBWTyA2b8juv00Vgp/12DAxv9S+qE89w/Lm52Agv9FupY6J26+6U0BjL0sPdZq1XcdFgN7qf0lfVwkcYgzSkt9eDx3O2Dc27jUNLW9u3wW+4WmfUfUOXj9x3wee4+o5Y3DvWm+DbvDu5YqUdBofxn+OTvP+yRdjzhd92F+SLvkut1bB3IH+EP+j7uTevIXNyxW+bK9/zveuvobW3U+9LE+LDuieoXYVe9M9gM+bHtTepAT7Kpet8W9wXw/OpNYtvPM8WN98LuJ+q6VcW8t8ys99Pt++lHRbasi9ZK9gHwr+rwVfXKj7ZK9i/vFuoxRGu2l8Au9nruBOpULWinXs8N7qf0lfUQqgAvvhhTDgoGIfS392Wr0d/mWc8E+/gR7rm4o/4SZRsB6fne6ThUMc4nrx4AYPrG6VIYOqGI0hkAXPrJ6TLYWOokmaH/8/oh6ue7lyrmn9YAPP8Q7+sgMpwC34sEUfpk6hW0Gg4AZR4EZvrf6J2x9BOWYeoDa/rw596xXiA2X8YDqPqT6sy1/wnWZjUD0vrM6HW3PRXtZtYCvPrO59C6YiIJZjoF0PlV6mWxjhVmYAgF2/lW6aA0tr8OpKUETfkY6eMyFbpaqgQDgvlw7VEpS1ICricCm/lt7OcyXU4tsYQBwvlc64YwtU/Ir90Czfru6oS3oARJZXoCSfuN6Yk4mtCWmukBmPr26O4X/7HMuwoGIfS3905QAkUBvg3up/SV9XCRxiDNKS314PHc7YNzbuNQ0tb27fBb7haZ9R9Q5eP3HfB57j6jljcO9ab4Nu8O7lmpR0Gj/Gf45O8/7JF2POF33YX5Iu+S63VsHcgf4Q/6Pu5N68hc3LFb5sr3/O966+htbdT70sT4sO6J6hdhV70z2Az5se1N6kBPsql63xb3BfD86k1i288zxY33wu4n6rpVxby3zKz30+376UdFtqyL1kr2AfCv6vBV9cqPtkr2L+8W6jFEa7aXwC72eu4E6lMtZ6dfzw3up/SV9RCqAC++GJUO+gUb9Lv3KKtU4VdaxASm+O/tjLTf7a5kXALN+NvplVM70MuySwEL+cjpUBkeo3HhRwEH+czpUBkeo3Hh2ACB+FLpoRD8porXeP6881rlxbEmHauieAQB+kXqH1OVArieOQQD+rXosKmbA3FeIwT8+cHnO1jN776knQMK+lrq1lBSBgGdPQMW+oXoXVGb+qadCgPu+XznhlCh7GSfSgXI+UvqV6mx+C1cPwUR+lHp/FKu4lSkJwW7+bDogU9g0oWr/QKK+BXtIx6kWhC5KwJw+ArsWSj8V/y8jAF3+PPqqSi2V8q8rQLU+ZfqJbJD8/5jUAI/+i/pX0e03FSjGQJ0+X/oWSvUtKLJ+gUb9Lv3eUjFT6rLFu6p9Ib1hZGQIO0pN/Xx8cntqnPX4zbS3/b88EXunpkMIIDl7Pcs8GDuyKONN3H1sPhH7/Ht4KkwQRv9cvj87ybsuXaQ4VndkPk973brs2xlyMvgG/pb7i7rGl0Vstfl1fcX8GDrIW7S1MDS0PjQ7mvqZ2GsvcjXGPnR7SrqpU/0qeLeIfci8OLqoWJa0O7Emffj7gnqKVYvvUrMuff17dnpy0UHrfjVVvYg8JXqRVaQyz62VvZQ7/nprUTpthjAOvab7uTp7S2/p77OFu6p9Ib1kKr1LsMY2A7+BRn0wvfNqiriYFrYBHL43e2Bs6vrE2RoAov4m+oxV37n4qhSAaT4t+pRLASxmdNPAZ/4uepRLASxmdPgAEH4H+oPV8KoeRhyB7z3TOmi8uPceKyRBLf5KurxTFnos6aABJv4CukJSrbT7bWWBLf3tOgcPn+8vM61A6/5OOokUl4IgJ5kA6v5YOgOU4X8d58+A3r5V+enUm3ulqFmBY75OOpASDLW4a9nBaP4yen4RDPLu7t4Be73rOkOHMmqd/EbAzD49uxuECtcd7QhAuX3GuwmG0ZaJLhZAb33I+uWIepXcbvIAmj5b+qUUdsGpZ2AAnf58+jLRzfUma50AoD4e+joJ+Kutdv+BRn0wvdBRjNRW8437rb0HfUokhgfyypf9WTyRO2JdPnmhtEI92fxqu2WnaIg9uYX+JfwsO28pzE3U/je+MLvK+27rWNAlQCl+KvwduuhdwrkiNzH+QPwtepFbpzKfN5V+izvVupCX+mzK+IL+Nvws+qFb93XMNEM+bTvnemHY1TA1dRX+b/uQellUhass9pY9/PwNOrRZBLUGcPW99DvOekkWV/AS8n49+ru7uhvSYmv9dGO9vjw5el2WBzQELSS9jvwMekUSLW6qrx49orvB+lKMoGqUMo37rb0HfUprqYu8RgbDw0GF/TJ92eqh+IsWvoEVvjW7WGyFPDOY4cCgvjP6uuiGgOfV3EBovjj6p4/+7sTvm4Bnfji6p4/+7sTvgoBrPgn6gOqt16C/qEHD/iS6SVRuKep3c4EevkY6sc4oclgudoE5fcU6gYiirOt4QUFRPfH6pr9b6vKF/IDgvkl6htPPOjppdYDS/i56P4+gcVlveEDPPew6Bc4ZbgUzKAFRPkp6vU2YMLMvJwFQfg/6n029b5LxagFjfdm6pkAVqm8CTwDKPju7MUVnFjDsUsC6fcF7Gog4FUVtpUBxff/6hYtzE8lvgADTflc6jVNPd83q/0CG/hv6ZYqJ7Oa3SIDSvcc6m7+zaj7Fw0GF/TJ99FHB0+Ey3fu2PRh9GGT4BwwLKP1K/Ni7P+KKBO2L1D3J/Kc7M+kSCE66mP4X/GA7NquHzbR/TH5rPDX66O0iT77Bvj45PFX6s+HIBf9JCH6a/F/6R9wMM+E2rX6rfD66E1iAbjx22D4NvKe6fZwu92Izmz5UPFZ6GJmvMXjz775c/DQ54VWwLC706/3Y/Ij6aVnHtswwDf4ePH253pdrMZ8xGD4pvCB5xdPz7R5y+X2c/LS6FRbhNi2sPD23fH+5zJNCMJGt9v2NvGx50c5NbBLw3fu2PRh9C+0TC5dGV0PIAYZ9M73DqqD4t1ZIAVR+NftKbEp9fliuAKq+M7qaKIBB05WpwHn+N/qNz3buA27owHi+N3qNz3buA27RQH/+CHqKq8QY2/+xge096fpCU2qoxjcFwVg+RHqWzW2xbu2+wTM9xfqIB02sSveFAUt987qIPiaqxwUPQR++Rzq1j8ayyC1MQSn98bp+gpOqSz0QwRj98zqJ/3Qp8UM4wUW+SbqLjOevki6xQUV+EHqdjJRu5PCvgVi923qFfsvqRYGYANK+Ozswx1IVMuvggIf+O3rKChPUL606AEF+NXq0jmORHzCRwNj+VLqy0Y106+uMwME+LHpnhzRrbHmTgNp95Lqj+8XrYghIAYZ9M73OEoVTNLH2O4Z9W7zE5WvGskt/fUg9EzrF4wrC1Yxs/cm803rOq6GIYTvz/h18gbr/rcgNHkFpPn28Tvqdr2IO44PYPl88wzpv4hMEB0njvpD8yLoAo/xKWoqKfuv8nbn72SRvnjUxfjw82ro144UGrA02vlm8/zmlWiwzRTKNfqy8kTmmloNuKDLEvgy9PrnimnE5Py8pPiY86HmeWG4zx2/1fjo8v/lAFXYvCvESPdM9K3nX12940WtWvfs87zmUFJNzI6xS/db80vmE0G+uLm72O4Z9W7zQrszLvUZoA8zBhv00PfYqRrihFlABWP43+2Arwz2T2H1AuD4wuoWoU8HQFTmASj5yurwPba33rniASP5yOrwPba33rmNAUv5CeqMsbVkdv4BCLv3xekcTCeicNthBXz5HOqgNezD07U0Ber3Hep8HGWvUNxABUj30+qM9jiqjhGIBKP5IeozQDHJjbRqBM73xenPCbWn8fFxBIf3y+qT+2WmVwooBin5Nuo9M9+8Vbn/BSr4TupYMnW5fMHvBXf3d+qp+dKnlQOIA3L45uwSIERRgbDDAjv41etIKq1MdbZKAhT4r+r4P6o7fcuPA5L5T+piR1vReq5yAzb4qenCG/irzOR/A5f3ierM7eKr7B4zBhv00Pc6SzRL+sZI73v1avIElxEZZC9W9h/1KOoCjxYCGTMa+EX08OlquBIhTPY++brzg+m5wUMxRg4Y+nrzoOjIxpk3Fhm7+Tb11Odyi0MIiinp+kf14+aZj34hci+L++f0GuaEmQI57TIX+cT1UOdOkJAQ5zcw+qL1zeWPlrIoizuT+iP18eS9XUXB5sNg+BP28+Yylj4Q1UX3+Nb1gOUmZGvaSLow+VP1ueT4WcbGir2V9zP2reYhosUPflWp9w72reVFVjLYu6yh95r1HeUzSCbDNLVI73v1avIvwpYuiBrjD0wGI/TQ98+pwODyWGAFrPj77RStPfRkXkoDYvnD6iifvwVCUT0Csvm/6m5Aebf0uDkCrfm86m5Aebf0uPIB4/n76WyzhmX4/lsIJPgC6mdMlqGq2sEF9PlM6oY4KMP2tIgFZPg16oweZ63c2YYFuPfj6ib3T6fGDekEIfpG6gtDfsg6tMQEUvjQ6T0LXaW07rkE/vfT6kf8p6OlBoQGmvlt6uk1Frw7uFIGm/h16tw0VrgxwDsG5/eU6p76OqXX/7gD1fjr7JcfJE4PsxgDgvjJ65kpRElsuskCRPiZ6utBYzTP1+4DFfpl6j9K+dC3rtADw/is6YYdxqk84swDGPiE6u/t26j3GkwGI/TQ9wZMoUu4x8Dv7fWA8d+YMxjhMKz2B/Yf6f6SbfnDNH34W/W76I7BDCBs/af5/PQz6FLKGC7EFoD6+PRH5/bOezMIIgL6zfbX5jGPaADlKyr7Iffs5U2R+hjVM8779vYU5RSZRDAcOVT5Z/dy5u6SVAeqOmb6pPfv5OyWFx8lQM76Wvf+46lfwcqwvZb4uvcn5lWXvAXtRyn50fev5FNl8OSktmf5fPfS42hd1NCEuMf32ffr5QGjGQRGV9n36ffo5KhYreNpqdf3k/dE5KpNks2ZsMDv7fWA8QfIay/zGiUQZgYw9Mn30alK31VYfwX/+BXu56r78OtapQME+srqkJ1nAyBOmwJc+rzqMUP7t8S3lwJX+rnqMUP7t8S3XQKd+vjpb7UBZioAuAiw+EHqxkyYoWDZJAaM+orqbzx7w6Wz5AUA+VDq7iHyq4fW0gVI+PDqHvkppNEITgW/+nrqxEbpyImzJgX8+N/pBQ5Ao2LqCQWU+NnqUP7KoMAB4gYq+rDqkzlbvJG2qgYs+aHqbzgmuEW+jQZ3+LDq9PybovH66wNJ+e/sbR9VS1G2cQPi+MHrMCk7Rui+SwOW+IzqpEK8LhPjUQS5+onq203R0buuOAR2+bXpmiD/p7feIQS8+H7qae9kpc0VZgYw9Mn3mkxyTPfIJfBS9tXwRZrsFwYy8Pa09lrohpYA8/w1yPgy9t3n98fzHgQD9Pn49UfnQdB9Kxsdyvog9lvmk9Q6MJUoMPr39yzmh5Jy+qYtT/t7+EzlF5NoEtM28vt3+G/kPplsKTI9ePmT+N7ldpVrAIg8gPoT+WTkw5fHFyFD6Prw+GvjcZ/oLUBGtPjk+KDl3Zj1/SVJQfk2+S3ke5ojE4JLgPkC+UbjUl+M2Ii14/f/+GrlT6Sc+yNY8Pcy+WvkvVkz7Kqn8Pfz+L7jDlF+1RmuJfBS9tXwA8xTMDAbaBB3BkH0t/e9qYne7leXBTL5E+6/qcnsrVfvA436yurenHEAtEvnAur6t+rHRZW5K7bjAub6s+rHRZW5K7azAj379+kotwBmbwIBCS75Yeo0TXSiRddxBg77u+p9QCvFCLIuBov5WeoEJqar5NIRBsX45upH/KahoAOdBUf7peqHSrLKgbJ2BZT53um+ERmiw+VLBRb5zOp/AaWekPwrB6X64ep0Pfq9kLTwBqv5uOpUPEu5+7vQBvb4tOprAL2gzvUUBJ754ew2IgNLArqyA0H5qOv1K3FFEMOlAwH5buqaRbMrlOmfBEP7pupUUQfUYa6MBBb6tOl1JFen2dppBEr5aeop8mmiaRB3BkH0t/erTCRNJMpc8IL2h/DemtoXhDIX9wD3AegEmH/wdzbx+JH2fOdlynUeQgUe+mX24uZ90m0qlR/y+p729+Ws1ukuHitM+nP44OXxkxj4Vi5n+wn5BuXmk8kP8jcI/BT5KORnmawmrz6Q+Q75m+WSlrX9PD2T+qf5J+Q1mOMUNUT6+pP5K+M1n/sqqkfK+F35YuWamfD6kUlS+cX58+OOmggQQUyR+Z/5CuPqX5nbgbT493b5LuX1pFn4Y1gC+Lb5MuQEWoPvIKcD+ID5guM8Up3YUa1c8IL2h/CGzbcwVhurEIAGVPSg96+pGt6vV6QFWPkF7omp/+fQVCAEBvvO6uWc/Pz4SRkDZvu66jhIELxztBUDYvu26jhIELxztOwCyPsA6mK4dmVpBTUJrPl06iqy7VtGK6EGhfvq6nZE9sd9sGIGDfpg6oYqZqx2z0AGO/nX6loA2J/B/s4FwPvR6h5Ols1ysbAFJPrf6R8W3KFr4XoFj/m96ocFRp2v91oHGPsN601BsMCXsiAHJPrJ6khAh7u+uQAHcPmy6rAEpp8D8S4E4/nQ7A8n7UxqvtkDpvmL6wQxvEZdx9gDhflM6rxKuioM7dEEvvvI6oFUTtfvrccEqvq46c8osacp15wEzvlX6uj1B6BbC4AGVPSg915M9016y2PwifZ88Oeaohd4MiL3Eff753OXjfCNNv74ovZ65x7JCR47BSz6dvbj5ifRUipuHwH7rPb45VXV8i7pKlj6f/jW5VqTD/hXLnL7Evn75FWT4Q+lNxX8Gvkd5OaY5CYaPpr5F/mN5QmW2P0kPZ76qvkX5LuXIxXSQwf7kvkd49CeVSv+RtT4Y/lS5TqZQ/txSV35xfnh40OabBDYS575mvn54htgJ9sstQP4efkc5Z+k4fhLWA74tPkf5C5a6u6Ppw/4evlw4zhS/dcNrmPwifZ88GHMKjAIHO0QggZa9Jb3qan+3Z1XqAVj+f7tsamY42VSPART++DqG53B+bFINQOy+8vqW0p/vk2zMQOu+8fqW0p/vk2zDAMg/Bfq+LiNZO4HVgkI+pDqWbEiWkYtugbS+x3r6UfNyo+vgwZn+nLqoS50rQTNXwaL+dbqQQSUnhf76AUO/ALrM1GN0N+w1QWH+u3pOhoBojDemgXg+bzqaQlinPrzcwdk+z3rsUR0w0yxPgd1+uPqykPpvTu4IAfE+bzqvQgAn2ftOwQF+snsrSqVTpnC8gPj+X7r0jTtR3rL/APd+T3qrk4wKnPw6wQL/PDqKlea2tmt7QQP+8rpzixuqHzUvwQm+lXqjvk5noMHggZa9Jb3w0vTTtLMYfCL9n7w5Zp0F2UyJvca9wLo5JaY8KA2A/ms9obn1ceZHTgFMvp/9vHmzs8zKksfB/uy9gbm/NP4LrgqW/qD+NrlxZL891QudfsU+f3kyJLvD1k3GfwY+SDkZpgUJ4c9nfkY+Y3lgpX7/Qk9ofqm+RXkQ5djFWpDDPuI+RzjbZ6vK09G1vhh+U/l25iU+01JYfm8+d3j/ZnPEG9Lo/mN+fbiSGC32ti1Bfh1+RjlS6Rl+TBYEfiq+RnkWVpS7gSoFPht+WzjMlJe19GuYfCL9n7wOcukL6McMBGABlr0mPenqRjeqFemBV75/u3WqS7gZVBLBHn79Oo4nUr3mkdEA9f73ur/S03As7JAA9T72ur/S03As7IdA038L+pPubNjoQlpCTz6suqosLRYhi7HBvv7TeuUSgLNJa+YBpz6iurRMU6ubMtzBrn53+pNB6WddPj0BTj8MOuSU93SvbDtBcP6A+prHSei99utBQ/6xepuDL+bVvF/B437a+tVR57FmrBPB6T6AeuDRsq/Xbc0B/X5zurpC4ie2OpABBD6yexQLapP9sUABAP6euuWN6xIzs4TBBH6O+qAUbApQfP4BDT8Fus2WSvdEq4FBUv74ennLwmps9LVBFn6XOpm/N6cswSABlr0mPcSS4hP7M1c8Iv2gfDrmoIXcTIf9xn3AuhDl8/wrzb6+Kn2gueYyBweJgUp+nz26uaq0IQqSR/9+q/2/+Xg1DMvvCpT+oL42eUmk0b4cS5u+xP5/OQzkyIQozcQ/Bn5HuTWmCwn/D2W+Rn5j+XllSP+Nj2a+qn5F+Sql3QVyEMC+475HePTnqcr2EbQ+GX5U+UsmZj7hElZ+cP54eNJmsMQ0UuZ+Zb5+uICYNTaTLX+93r5HeWbpEb5YFgJ+LP5IOQXWobumqcK+Hf5ceMEUqPXNa5c8Iv2gfAJzO8vRhxzEX0GVvSd96mpR96+V6IFUfn97RCq6d0BT08EivsO62qdnPXaRkcD6Pv46hBNpcEvskQD5Pvz6hBNpcEvsiMDY/xL6q25HWP0Cm8JVfrS6kuwqleFL8sGDfxw60VMls7LrqEGtvqd6uMz/q45ynwG0Pnn6lgJI52I9vkFSvxS6w9VfdSVsPkF4/oV6oYfYaJW2rcFJvrO6nEOcZtt74QHnvuM6wBJLMcPsFcHu/oX60BIJsGytj0HDvrd6ggOWJ7+6EAEEPrL7B4vaVBCyAcEEPp763o5MUkL0R8ELPo86m9TWikO9f4ERvwz63da+d4orhEFa/v16fIxkqle0eAEdPpk6lb+EZypAn0GVvSd941K8k+OzljwifaD8O6akhd4Mhn3FfcD6NaXHPG/NvL4ovZ858PJ2R4KBR76dPbh5vfR9ipGH/H6qfb15TfWgC/EKkz6f/jZ5b2TrfiULmb7Efn85NeTZBAOOAf8GPkc5H6ZRCerPpD5GfmT5XyWWf5zPZL6rfkb5EWYhxVNRPj6lfkg42uflCuhR8r4aPla5aeZmfvSSVH5y/np476aqRBlTI/5ovkA45lfB9t7tPj3gfkn5RSlD/mjWAH4vvkq5LRZ3u79pgH4hfl648BRE9hKrVjwifaD8EjNVzCsG5QRfAZU9J/3qalZ3sdXoAVM+f7tOaoo3ZJOTgSO+xvrkZ369J1GRwPr+wXrZE0twuqxQwPo+wDrZE0twuqxIgNp/Frq3bntYoYLbwlb+uDqOLBGV/wvzAYT/H3ryEwtz5qupAa++qTqjzRLr7/JfgbX+evqCgoJndb1+gVP/F7rgFUZ1XOw/AXt+hzqOyCKorjZuQUt+tLqJA9rm7buhQej+5jrgEnAx82vWAfB+iDryEirwWW2PwcV+uLqwA5dnk3oQAQP+s3suC+3UAXJCAQV+nzrHDpqScjRIgQ2+j7qGlRJKZ31/wRM/D/r0lqc3x6uFAV2+/7pljLPqdjQ4gR9+mnqAP/gm+4BfAZU9J/3ZUoOULrOWPCJ9oXw8JqTF30yGPcV9wTo9Jco8cU28Pii9nzn/sn/HgsFHfp09uHmO9INK0sf7vqq9vTletaPL84qS/p/+Nrl3JO9+J4uZfsS+f3k+JNuECg4Bfwa+R3kn5lHJ9A+j/ka+ZXlm5Zf/oI9kfqv+R3kY5iDFWlE9vqY+SLjhp+MK8dHyfhq+V3lv5mW++JJT/nN+ezj1pqhEIRMjfml+QPjg18U21C09/eD+SrlLaUB+bJYAPjB+S3koFnz7t6m//eJ+X7js1Es2B2tWPCJ9oXwhs1sMJMb"},
    inspect3={dur=4.86667, n=74, d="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"},
    cut1={dur=1.16667, n=19, d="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"},
    cut2={dur=1.16667, n=19, d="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"},
    heavy={dur=1.16667, n=19, d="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"},
    idle={dur=2, n=16, d="AAB9BlX0n/etqVbeylegBUz5/u04qindkU5OBI77G+uQnfv0nEZHA+z7BetkTS7C6bFDA+n7AOtkTS7C6bEjA2n8Wurfue5ihwtvCVv64OoIsD9W0THMBhP8fevITCzPma6kBr/6pOqONEuvv8l+Btf56+oICgmd1/X6BVD8X+t/VRjVcbD8Be36HOo6IIqittm5BS760uojD2ubtu6FB6T7mOt/ScDHy69YB8L6IOvGSKrBY7Y/BxX64uq9Dl6eTehABA/6zey7L7ZQBskIBBX6fOsfOmlJydEiBDb6PuodVEcpnPX/BEz8P+vRWpzfHa4TBXb7/umVMtCp2dDiBH36aer//t+b8AF9BlX0n/cdTbhMp8lZ8Ij2hfDxmpEXgjIY9xX3BOj1lybxxTbx+KL2fOcAyv0eDQUd+nT24eY80gsrTh/u+qr29eV91o4v0CpL+n/42uXek7v4ny5l+xL5/eT6k2wQKTgF/Br5HuSgmUQn0z6P+Rr5leWbll3+gT2R+q/5HuRjmIEVaUT2+pj5IuOFn4kryEfJ+Gr5XeW/mZT74UlQ+c757OPVmpwQhEyN+aX5AuOGXxnbULT494P5KuUtpf74sVgA+MH5LuSiWfXu36b/94n5fuO1US3YH61Z8Ij2hfD6xT4uHB+FAH8GWfSa96mpOd66V6QFVfn77TGqPd2eTlEElfsX64udC/WlRkoD8/sB62BNI8L0sUYD8Pv86mBNI8L0sSUDcPxW6tO57mJ3C3IJY/rc6gSwRlbBMc8GGvx467xMGs+lrqcGxvqh6n00QK/UyYEG3/nn6vUJCp3v9f0FV/xa63VVB9V7sP8F9PoY6ikggaLT2bwFNfrO6hEPZ5vV7ogHq/uU63VJr8far1sHyfoc67tImsFztkIHHfrf6qsOWZ5n6EMEF/rK7KUvrFDxyAsEHPp56wg6Y0m30SUEPfo76gVUSimT9QIFVPw768pait8irhYFffv66Ycyyans0OUEhPpl6u/+5ZsJAn8GWfSa9yZNyEzEyV3wivZ/8PKagxd7Mh73Gff/5+2XGPG2Nvf4pvZ45/7J5x4JBSP6ePbd5jfS9ipKH/X6rvbx5XXWeS/KKlL6hPjW5deTrfiQLmz7F/n55PCTXxAZOAz8H/ka5JSZOyfCPpX5H/mR5ZGWUf5yPZj6tPka5FeYeRVZRP36nfke43ifgyu6R9D4bvlY5bSZi/vSSVf50vnn48ialhBzTJT5qvn+4pNfG9tftP73h/kl5R+l9/ijWAf4xfkp5LBZ+e7tpgb4jfl548VRMNgsrV3wivZ/8P/FMC4fHwsBgwZb9Jj3nqkf3qNXqwVb+fvtHqpl3bhOVwSZ+xLrdZ0u9bJGUAP2+/zqU033wRuyTAPz+/fqU033wRuyLANz/FDqs7nyYjsLeAln+tjq+q9gVo0x1gYe/HXrp0zyzsOurQbI+p/qXDQorwbKiAbh+ebq0QkJnTL2BAZa/FbrZVXg1JSwBQb2+hbqBSBvograwwU3+s3q7A5gmw/vjgev+5HrYkmGx/yvYgfM+hrro0h1wZm2SQcf+t7qhA5QnqjoSgQc+snsdS+RUMbIEgQf+njr1TlNSY3RLAQ++jnqzVNMKXz1CAVX/DfrwFpj3zWuHQV++/fpaDKyqSXR7ASG+mPqy/7mm0kCgwZb9Jj3NE3STOjJX/CM9n3w8ZpvF3UyIvce9//n3ZcA8aM2+/is9nnn68nBHgoFKPp+9t/mG9LXKk0f+vq09vPlVdZdL88qV/qK+Nflx5OR+Houcfsd+fvk2pNIEP83Evwl+RzkeJknJ6U+mvkk+ZLlfZY6/lo9nfq5+RvkPphmFT1EA/ui+SDjW592K5pH1fh0+Vnln5l6+7lJXPnY+ejjr5qKEFZMm/mv+f/ir18j24C0A/iM+SXlB6Xt+I1YDfjK+Snky1n67gmnDPiS+Xnj3VEo2EutX/CM9n3wB8YZLiMfkAGHBl30lveRqQrejleyBWD5++0Fqond0U5eBJn7EutanUr1ukZWA/X7++pSTc/BS7JSA/L79upSTc/BS7IyA3H8TuqJuexi/Qp/CWj62urlr3NWUTHcBiD8ceuZTMjO7K60Bsn6nepBNAqvScqPBuL55uqqCf+cf/YKBlz8UutcVbfUu7AMBvX6FOrmH1miV9rKBTj6zOrLDlabYe+VB7H7jutXSVzHLbBpB836GOuYSFDBz7ZQByD63epkDj2e+ehRBB/6x+w+L3BQn8gZBCD6d+uaOTNJbdEzBD76OOqNU04pdfUPBVf8M+u8WjzfUq4kBX379OlOMpmpadHzBIb6Yuqm/uKblgKHBl30lvc/TddMA8ph8I/2e/DxmlsXazIn9yT3/+fEl+jwhDYB+bL2e+fbyZIeAQUu+oT24eb+0awqRB8B+7r29uU21jcvxypd+o/42uWxk3j4Wy54+yL5/uTAkzYQ3DcZ/Cr5IORdmR4nfz6g+Sr5k+Vjlib+OT2k+r/5HeQimFsVGkQL+6f5IuM+n3QrdUfb+Hn5WuWBmXD7l0lj+dz56eORmogQL0yi+bT5AOPMXxzbqrQJ+JH5JeXmpOf4b1gT+M/5KeTsWfbuLacU+Jf5euP8URvYdK1h8I/2e/AOxgcuIx8VAooGXfSY94WpA96CV7cFYPn87eqpi93VTmQElvsN6zqdSPWxRlwD8vv16mpNusF/slkD7/vw6mpNusF/sjgDbfxI6l6512LICoYJZ/rY6sGvdVYZMeEGHvxw66pMr84gr7sGxvqd6kk0766NypYG4Pnn6qQJ6pzF9g8GWvxR621VptTosBMG8voU6uofQaKZ2tAFNfrM6skOP5uj75oHsPuO62lJRMdgsG8HzPoZ66hIOsEGt1cHH/re6mMOJZ486VcEHfrH7BovVFCayB8EHfp263I5Hklx0ToEOvo46mFTTSmR9RQFVfwx689aKd98rioFevvz6VEygamt0foEgvph6pj+0pvZAooGXfSY90RN1UwSymPwj/Z48O+aSxdkMiv3Jvf/56OX2PBjNgX5tPZ857jJYh7tBDP6hvbj5tTRhSoxHwf7vPb55QbWFC+1KmL6kfjb5ZKTZ/g3Ln77I/kA5Z+TLBCvNyD8K/ki5DmZGydNPqb5K/mU5UCWG/4TPav6v/ke5P2XVxXsQxL7qPkk4xqfeytCR+H4evlZ5V+Zb/tySWr53fnp43GajxAFTKr5tPkB4+lfD9vYtA/4kvkk5b+k7vhNWBr4z/ko5A9a5u5Xpxv4lvl54xlSAtiirWPwj/Z48BDG8i0oH5sCiwZb9Jv3gKkN3oFXuQVc+f7tz6mD3cZOZgSR+xDrIJ059ZpGXgPt+/fqi023waOyWwPq+/Pqi023waOyOgNo/EvqRrm/Yq0KiAlk+uDqoq9qVvcw5AYZ/HLrwUyfzkSvvgbB+p/qWDTbrq/KmQbb+enqqAnSnOD2EgZU/FLrhlWY1BCxFwbs+hXq9B8mor7a1AUw+s7qzQ4km8bvnQer+5DrgEkxx4awcgfH+hvrvEgnwSy3Wgca+uDqZg4LnlrpWQQY+sjsEy87UKHIIwQX+nfraTkFSXzRPgQz+jjqTFM6Kar1FwVP/DHr6loe36OuLgVz+/TpXTJpqdXR/gR8+mLqlv64m/MCiwZb9Jv3QU3OTAzKY/CP9njw65o+F14yLfcn9wDofZfF8Ds2B/m19n/nkskmHtYENvqI9ujmntFWKhofCvu99v7ly9XqLp4qZvqS+N/lbZNR+Agugvsk+QTldpMgEHk3Jfws+SfkEZkbJxE+qfks+ZblGJYR/uc8r/q/+SLk1pdXFblDGPun+Sfj9Z6EKwpH5Ph6+VvlNply+0RJb/nc+evjSZqZEM9LsPmz+QPjDmD92hW1E/iS+SXlkqT4+CZYH/jO+SnkOFrO7omnIPiV+XnjO1Lg19utY/CP9njwEcbkLSkfIAOJBlf0oPeCqSLejVe2BVT5Ae66qXLdqk5mBIn7EOsNnSv1e0ZeA+X79uqfTa/Bt7JbA+H78uqfTa/Bt7I7A2D8SepGubdimQqICVz64uqXr2pW4DDjBhL8d+vbTJjOV6+9Brr6o+pqNMmuucqYBtT57eqtCbuc2/YRBk38VuufVZPUJbEWBuX6GeoDIBOiv9rTBSj60erWDhCbwO+cB6T7leubSS3Hl7BxB8D6IOvVSCDBPrdZBxL65epxDvadWelXBBD6y+wrLypQtsghBBD6eut/OfFIk9E9BCz6O+pYUx8pxfUWBUj8NesCWx7fuq4uBWz79+lxMlqp3tH9BHX6Zuqc/qGb7gKJBlf0oPc6TcJM98lh8I/2e/DrmjwXXTIr9yj3A+hYl8DwFTYG+bb2g+dtyfodtwQ1+of27eZx0TIq+h4K+7z2BOaa1cwufipl+pH44+VMk0n44C2C+yP5CeVVkx8QRzcm/Cr5LOTwmCAn2z2p+Sr5muXzlRH+uzyx+r35JeSxl18VhkMa+6X5K+PRnpIr0kbk+Hn5XeUQmX37GUlw+dr57uMmmqwQnUuy+bD5BuMrYOLaSbUT+JH5J+VopAv5AVgg+Mz5KuRbWrLutKci+JP5e+NVUrvXCa5h8I/2e/APxuMtKB+lA4cGUvSm94mpQN6gV7MFS/kF7qapa92GTmMEgfsT6wCdI/VZRlwD3fv66q1Nq8G8slgD2vv16q1Nq8G8sjkDWPxN6lq5tmKUCoYJUvro6pqvbFbaMOEGCfx86+1MjM5br7wGsvqo6nM0tq6typYGy/ny6qoJppy+9hAGRfxb67BVitQusRUG3voe6gkgA6Km2tEFIPrW6tgO/pqi75oHm/ub66tJIseZsG8Ht/ol6+FIE8E8t1cHCvrq6nAO5Z056VQECPrO7FIvHFDEyB8ECfp966U530ii0TwEJfo/6nJT/ijS9RQFQPw66xZbGN/Iri0FZfv86XsySanQ0fwEbvpq6pf+jJvMAocGUvSm9y5NtEzWyV3wjPZ/8OiaThdhMiX3IvcF6CuXy/D4NQH5sPaI5yvJ0h2XBDD6gfbz5inRGSrVHgb7tfYK5lDVuy5XKmH6ifjm5SKTT/i+LX/7GvkN5S6TLxAZNyP8IPkx5NCYOyejPaX5Ivmc5ciVI/6UPK76tPko5IyXehVUQxj7mvku47WetiuXRuD4cflf5eyYnPv4SG350Pnv4wqa1RBxS7D5pfkI4z5gt9p+tRD4iPko5UGkNfnkVx34w/kr5HNaf+7epyD4ifl841xSgdc8rl3wjPZ/8AfG9S0jHysEhAZM9K33kKlf3rRXrgVA+QnunKlZ3WROYAR5+xzr/Jwa9TtGWQPV+wLru02zwbOyVQPS+/3qu02zwbOyNgNR/FXqd7m2YqAKgglI+vLqoa9nVuYw3gb/+4LrAk2RzlevuQao+q7qhjSyrpTKkwbB+fbqtAmXnJX2DQY7/GHrwlWM1C+xEgbU+iPqFCD4oYnazgUX+trq3A7wmn7vlweQ+6HrvUkmx5GwbAet+ivr9EgVwTK3VAcA+u/qfg7YnRXpUAT++dLsfi8UUNjIGwT/+YHrzTnQSLXROQQc+kLqkVPdKOP1EQU2/D/rJlsc386uKgVc+wHqiDJCqbbR+ARl+m7qn/58m6QChAZM9K33IU2mTLTJV/CI9oXw55psF2wyG/cZ9wnoCJfq8PQ19/im9ozn7cjMHXkEJvp29vjm6tAjKrEe/Pqp9g/mE9XMLjEqWPp9+Onl/5Jm+LQtdvsN+Q/lE5NOEAI3GvwS+TPkvZhfJ349nPkW+Z3lrJVJ/os8pfqm+SnkepenFTxDD/uL+S/jr57nK3VG2Phk+WDl2JjI++9IZfnC+fDjAZoDEVxLp/mW+QjjPGCF2p61B/h7+SjlMKRq+d9XFPi1+SvkdVpH7vGnF/h6+X3jUFJM112uV/CI9oXw98UVLhwfsASABkj0sveZqXveyVenBTf5DO6ZqUvdRU5cBHL7IOv/nBT1JEZVA8/7Buu5TbXBo7JSA8z7Auu5TbXBo7IzA0v8WuqYucBirAp+CT/69uqzr2xW9TDZBvj7iOsPTZfOSK+0BqH6suqSNLCudcqNBrv5+uq9CY6cZfYIBjT8Z+vOVZHUJLENBs76J+oeIPWhXdrIBRH63urkDuiaS++SB4n7puvHSS3HfrBnB6b6L+v/SBnBHbdOB/n58+qGDtKd5ehKBPf51uyuLxVQ68gWBPn5hOv+OcxIxtEzBBf6Ruq7U8Yo6PUNBTD8ROsvWyLfyK4lBVf7BeqQMj6pkdHzBF/6cuqg/nKbbwKABkj0svcVTZpMkslQ8IT2jvDmmo4XdTIR9w/3Duj1lgvx/jXt+Jv2kue8yNcdagQc+mv2/ea90DkqnR7y+p32FObq1OcuHCpO+nH47eXqkoP4uS1s+wD5EuUGk24Q/jYQ/AX5NuS5mIEncD2T+Qr5oeWelWr+jzyb+pj5K+R0l8oVNkMF+3z5MuOxngosZEbO+Fj5Y+XSmO/79Uhb+bX58uMDmioRWUud+Yf5C+MxYF7aq7X992/5K+UtpJj55VcK+Kj5LuRpWhnu86cN+Gz5gOM4UiTXaa5Q8IT2jvDqxTMuEx81BX4GRPS196Kpjt7ZV6MFMPkO7qKpQt03TlgEbvsg6wmdEPUaRlEDzPsH67VNv8GNsk4DyfsC67VNv8GNsi8DSPxb6rS5yGLDCnkJOvr26sSvalYOMdYG8fuL6xBNp84vr7AGnPq16pY0vq5PyokGtfn86sYJlZw79gUGLvxq685VndQPsQkGyfoq6iUg/qE02sQFC/rg6uwO7Zog744Hgvup68ZJO8dksGMHn/oy6/9IJsEBt0oH8/n26o4O25256EYE8fnY7M0vIFD3yBEE9PmH6x0600jP0S8EE/pI6ttTwCjl9QkFK/xI6y9bL9+5riEFUvsI6pYySqls0e8EWvp06rH+dZtDAn4GRPS19w1Nkkx8yU7wgvaS8OWaqRd8Mg33CfcQ6PqWKPEQNuj4lPaT57HI9R1oBBf6ZPb+5rvQWyqYHu36lfYU5uzUCC8UKkn6avjt5e+So/jOLWb7+PgR5ROTjRARNwr8/Pg15MyYnSeBPY35Avmh5aeVh/6jPJX6kPkr5IOX4xVIQ//6dPky48aeHSx1Rsn4UPlk5eGYCfwLSVX5rfnz4xeaQBFuS5f5f/kM4xpgUdqVtfj3aPks5T+kr/n4VwX4oPkv5FRaC+7gpwf4ZPmB4x9SHNdXrk7wgvaS8N7FTi4LH7sFewZE9LX3pqmW3uBXoAUv+Q7us6lC3TlOVQRt+yXrHJ0Q9SRGTgPL+wzrq03RwXCySgPI+wfrq03RwXCyLANI/GDqybnRYuMKdgk4+vjq1K9lVi8x0wbx+4vrBk2zzhavrAac+rTqkTTKri/KhQa1+fzqxgmenBv2AQYu/Gvrw1Wq1PawBQbK+irqIyAPohTawAUL+uDq7g79mgLviweC+6nru0lKx0iwXwef+jHr9Eg0weK2Rgfz+fXqkA7snZnoQwTw+djs3S8xUPnIDgT0+YfrMDrhSMzRKwQU+knq8lPDKNT1BgUr/EnrIVs536GuHQVT+wnqkTJXqUjR6wRb+nXqs/6BmyQCewZE9LX3B02PTG/JTPCC9pLw5JqtF34yCvcI9xDoIZcs8S825fiU9pHn58gjHn4EE/pj9vvm+tB8KrAe6PqV9hDmLdUjLy4qRfpq+OvlE5Op+O4tYvv5+A/lNpOJEDw3Bfz++DLk7JiRJ7Q9ifkD+aDlzZWC/sY8kPqS+Srkp5fWFXZD+fp2+TDj5Z4KLKpGxPhR+WTlBJn6+y9JUPmv+fPjNporEZtLkfmC+Qvj/19q2mG18/dp+S3lZaSY+RhY//ei+TDkNVoq7ranAfhn+YHjCVJB1yOuTPCC9pLw28VULgsfQAZ7Bkb0sveoqZXe4VefBTL5C+7XqT/dUE5TBHL7Ius9nQv1RUZMA9D7CeuTTejBSLJIA8z7BeuTTejBSLIpA038XurTud1iDwtzCT368ernr15WXDHRBvX7ievyTNLO8K6pBqD6suqNNO2uC8qCBrn5+erWCb2cAvb/BTL8aeutVcXUzrACBs76KOokIDCi9Nm+BRD63ur4Dhub5+6JB4b7puuoSWfHI7BdB6P6LuvkSFLBu7ZEB/f58eqXDgyef+hBBPT51+zXL1VQ+cgMBPj5hussOgZJyNEoBBj6R+r+U+koxPUEBS/8SOsJW0/fe64aBVf7COqPMnSpJ9HoBF/6c+rB/pqbFAJ7Bkb0svcJTZJMcclO8IL2kPDmmq8XgTIM9wj3DehhlzbxYTbm+JT2i+c2yXAepAQT+mT28+ZY0bMq2R7n+pf2COaQ1VAvVypE+mz45uVRk7z4Ki5g+/z4CuVzk44QiTcC/AH5LOQomYcnDj6I+Qb5neUNloT+Az2N+pb5J+Tkl8kVw0P1+nz5LOMen/ArBUfD+FT5YuVAmef7aklN+bT58eNrmgsR5kuN+Yj5CePUX5baCbXy9235LeWlpHX5S1j996f5MOQCWl3ub6f+9235gePoUYLXz61O8IL2kPDgxVUuDR/FBnsGSvSs96qpg97bV58FOfkG7gWqMt1tTk8Eevse62WdA/VuRkgD2PsH631NCcIbskQD1fsC631NCcIbsiUDVfxc6tm55WJHC3AJRvrp6vevUFaSMc4G/vuF6+BMAM/HrqYGqfqt6pI0HK/nyYAGwvnz6vIJ4Zzq9fwFO/xm65hV7tShsP4F2Pok6jAgWqLV2bsFGfra6gwPQZvN7oYHj/uh65dJk8f6r1oHrPop69lIfcGTtkEHAPrs6q0OMZ5n6EAE/PnT7Msvg1ACyQkEAfqD6yY6N0nK0SUEIfpE6g5UFSmx9QEFOPxF6/Badt9PrhcFYfsE6pYypKn+0OUEaPpv6uf+vJv8AXsGSvSs9w1NnUx/yVDwhPaO8OeapBd/Mg/3DPcM6KOXN/GQNuj4mPaH54/JtB7QBBX6afbu5r3R3yoMH+j6nfYC5vvVby+LKkX6cvjj5ZCTwvhgLmD7A/kG5bCTghDSNwH8Cvko5GCZbSdoPon5Dfmc5U6WeP4/PYz6n/kl5CGYrhUTRPP6hvkq41KfxitiR8P4XPli5XuZyPukSUz5vfnx456a3hAxTIr5k/kI461fztqytPL3dfku5eWkRvl8WPz3sfkx5NJZnO4rp/z3d/mC48tRzNd8rVDwhPaO8ObFTS4QH0sHewZO9KX3q6lv3tNXnwVB+QLuJ6ou3YROTgSF+xvrhJ379I9GRwPi+wXrbE0lwvixQwPf+wDrbE0lwvixIwNg/Frq3bnqYnMLbwlR+uHqArBDVr0xzAYH/IHrzUwdz6aupAaz+qjqjjQ8r8fJfgbM+e/qAgr+nNf1+wVE/GLrhlUH1YCw/AXh+iDqNSB3or/ZuQUi+tbqGA9Zm7nuhQeY+53rhUmwx9ivWAe2+iTryEiYwXC2PwcK+ufqtQ5OnlPoPwQE+tDsxC+lUATJCAQK+oDrJTpXScbRIgQr+kHqGVQzKZ/1/wRB/ELr21qQ3yyuFAVq+wHqlzLBqeDQ4wRy+mzq9/7Sm+sBewZO9KX3FE2qTJLJVfCG9onw65qbF4AyE/cQ9wjo2Zc48bc27Pic9oHn2MnvHvEEGPpu9ubmEdIIKzAf6vqj9vrlUtaPL7IqSPp4+N7lxJPK+I4uYvsK+QDl5ZOCEBA4AvwS+SHkkZleJ7I+i/kT+Zjlg5Zx/m49jvqn+SHkUZiaFVFE8/qP+SXjfJ+mK6tHxvhj+V/lq5mx+9FJTfnG+e7jyJq/EG1Mivmc+QXjiV/02mq09Pd8+SzlGqUh+aVY/fe5+TDkqlnO7vKm/PeB+YDjtFEH2DmtVfCG9onw7cVFLhQf0Ad9BlX0n/etqVbeylegBUz5/u04qindkU5OBI77G+uQnfv0nEZHA+z7BetkTS7C6bFDA+n7AOtkTS7C6bEjA2n8Wurfue5ihwtvCVv64OoIsD9W0THMBhP8fevITCzPma6kBr/6pOqONEuvv8l+Btf56+oICgmd1/X6BVD8X+t/VRjVcbD8Be36HOo6IIqittm5BS760uojD2ubtu6FB6T7mOt/ScDHy69YB8L6IOvGSKrBY7Y/BxX64uq9Dl6eTehABA/6zey7L7ZQBskIBBX6fOsfOmlJydEiBDb6PuodVEcpnPX/BEz8P+vSWp3fHa4TBXb7/umVMs+p1tDiBH36aer//t+b6wF9BlX0n/cdTbhMp8lZ8Ij2hfDxmpEXgjIY9xX3BOj1lybxxTbx+KL2fOcAyv0eDQUd+nT24eY80gsrTh/u+qr29eV91o4v0CpL+n/42uXek7v4ny5l+xL5/eT6k2wQKTgF/Br5HuSgmUQn0z6P+Rr5leWbll3+gT2R+q/5HuRjmIEVaUT2+pj5IuOFn4kryEfJ+Gr5XeW/mZT74UlQ+c757OPVmpwQhEyN+aX5AuOGXxnbULT494P5KuUtpf74sVgA+MH5LuSiWfXu36b/94n5fuO1US3YH61Z8Ij2hfD6xT4uHB8="}
  }
}
local PARENT = {arm_lower_r='',hand_r='arm_lower_r',weapon_hand_r='hand_r',v_weapon_front='weapon_hand_r',v_weapon_blade1='v_weapon_front',v_weapon_rear='v_weapon_blade1',v_weapon_lock='v_weapon_rear',finger_ring_0_r='hand_r',finger_ring_1_r='finger_ring_0_r',finger_ring_2_r='finger_ring_1_r',finger_middle_0_r='hand_r',finger_middle_1_r='finger_middle_0_r',finger_middle_2_r='finger_middle_1_r',finger_pinky_0_r='hand_r',finger_pinky_1_r='finger_pinky_0_r',finger_pinky_2_r='finger_pinky_1_r',finger_thumb_0_r='hand_r',finger_thumb_1_r='finger_thumb_0_r',finger_thumb_2_r='finger_thumb_1_r',finger_index_0_r='hand_r',finger_index_1_r='finger_index_0_r',finger_index_2_r='finger_index_1_r',arm_lower_r_twist='arm_lower_r',arm_lower_l='',hand_l='arm_lower_l',finger_thumb_0_l='hand_l',finger_thumb_1_l='finger_thumb_0_l',finger_thumb_2_l='finger_thumb_1_l',finger_index_0_l='hand_l',finger_index_1_l='finger_index_0_l',finger_index_2_l='finger_index_1_l',finger_middle_0_l='hand_l',finger_middle_1_l='finger_middle_0_l',finger_middle_2_l='finger_middle_1_l',finger_ring_0_l='hand_l',finger_ring_1_l='finger_ring_0_l',finger_ring_2_l='finger_ring_1_l',finger_pinky_0_l='hand_l',finger_pinky_1_l='finger_pinky_0_l',finger_pinky_2_l='finger_pinky_1_l',arm_lower_l_twist='arm_lower_l'}
local PARTS_REV = {
  {name='Crane', group='crane', bullet=0, casing=false, mesh='10916316907', tex='rbxassetid://10916317539', size={0.10879,0.28459,0.13385}, color={163,162,165}, mat='Wood', refl=0, tr=0, bind={0.02621,0.37353,0.78803,-1,0,0,0,1,0,0,0,-1}},
  {name='Cylinder', group='crane', bullet=0, casing=false, mesh='5701628321', tex='rbxassetid://5701631632', size={0.29516,0.29516,0.33691}, color={163,162,165}, mat='Wood', refl=0, tr=0, bind={-0.00009,0.47143,0.58817,-1,0,0,0,1,0,0,0,-1}},
  {name='Bullet7', group='crane', bullet=7, casing=false, mesh='8698206853', tex='rbxassetid://8698206982', size={0.07028,0.02184,0.07136}, color={163,162,165}, mat='Wood', refl=0, tr=0, bind={0.06992,0.40112,0.71668,-1,0.00104,0.00006,0.00006,0,1,0.00104,1,0}},
  {name='Casing', group='crane', bullet=7, casing=true, mesh='8698208130', tex='rbxassetid://8698208257', size={0.07567,0.28864,0.07452}, color={163,162,165}, mat='Metal', refl=0, tr=0, bind={0.07083,0.40112,0.56147,-1,0.00104,0.00006,0.00006,0,1,0.00104,1,0}},
  {name='Bullet3', group='crane', bullet=3, casing=false, mesh='8698206853', tex='rbxassetid://8698206982', size={0.07028,0.02184,0.07136}, color={163,162,165}, mat='Wood', refl=0, tr=0, bind={-0.10014,0.47192,0.71687,-0.00008,0.00095,1,1,0.00008,0.00008,-0.00008,1,-0.00095}},
  {name='Casing', group='crane', bullet=3, casing=true, mesh='8698208130', tex='rbxassetid://8698208257', size={0.07567,0.28864,0.07452}, color={163,162,165}, mat='Metal', refl=0, tr=0, bind={-0.10034,0.47095,0.56165,-0.00008,0.00095,1,1,0.00008,0.00008,-0.00008,1,-0.00095}},
  {name='Bullet1', group='crane', bullet=1, casing=false, mesh='8698206853', tex='rbxassetid://8698206982', size={0.07028,0.02184,0.07136}, color={163,162,165}, mat='Wood', refl=0, tr=0, bind={-0.07156,0.54272,0.71687,-1,0.00104,0.00006,0.00006,0,1,0.00104,1,0}},
  {name='Casing', group='crane', bullet=1, casing=true, mesh='8698208130', tex='rbxassetid://8698208257', size={0.07567,0.28864,0.07452}, color={163,162,165}, mat='Metal', refl=0, tr=0, bind={-0.07066,0.54272,0.56165,-1,0.00104,0.00006,0.00006,0,1,0.00104,1,0}},
  {name='Bullet8', group='crane', bullet=8, casing=false, mesh='8698206853', tex='rbxassetid://8698206982', size={0.07028,0.02184,0.07136}, color={163,162,165}, mat='Wood', refl=0, tr=0, bind={0.0704,0.54272,0.71674,0.00008,0.00095,-1,-1,0.00008,-0.00008,0.00008,1,0.00095}},
  {name='Casing', group='crane', bullet=8, casing=true, mesh='8698208130', tex='rbxassetid://8698208257', size={0.07567,0.28864,0.07452}, color={163,162,165}, mat='Metal', refl=0, tr=0, bind={0.07024,0.5437,0.56153,-0.00008,0.00104,-1,-1,0.00001,0.00008,0.00001,1,0.00104}},
  {name='Bullet6', group='crane', bullet=6, casing=false, mesh='8698206853', tex='rbxassetid://8698206982', size={0.07028,0.02184,0.07136}, color={163,162,165}, mat='Wood', refl=0, tr=0, bind={-0.07127,0.40112,0.71687,0.00008,0.00095,-1,-1,0.00008,-0.00008,0.00008,1,0.00095}},
  {name='Casing', group='crane', bullet=6, casing=true, mesh='8698208130', tex='rbxassetid://8698208257', size={0.07567,0.28864,0.07452}, color={163,162,165}, mat='Metal', refl=0, tr=0, bind={-0.07147,0.4021,0.56165,-0.00008,0.00104,-1,-1,0.00001,0.00008,0.00001,1,0.00104}},
  {name='Bullet5', group='crane', bullet=5, casing=false, mesh='8698206853', tex='rbxassetid://8698206982', size={0.07028,0.02184,0.07136}, color={163,162,165}, mat='Wood', refl=0, tr=0, bind={0.09987,0.47217,0.71662,-0.00008,0.00095,-1,-1,-0.00008,0.00008,-0.00008,1,0.00095}},
  {name='Casing', group='crane', bullet=5, casing=true, mesh='8698208130', tex='rbxassetid://8698208257', size={0.07567,0.28864,0.07452}, color={163,162,165}, mat='Metal', refl=0, tr=0, bind={0.0997,0.47314,0.56141,-0.00008,0.00095,-1,-1,-0.00008,0.00008,-0.00008,1,0.00095}},
  {name='Bullet2', group='crane', bullet=2, casing=false, mesh='8698206853', tex='rbxassetid://8698206982', size={0.07028,0.02184,0.07136}, color={163,162,165}, mat='Wood', refl=0, tr=0, bind={-0.00088,0.57153,0.71674,-1,0.00098,0,0,0,1,0.00098,1,0}},
  {name='Casing', group='crane', bullet=2, casing=true, mesh='8698208130', tex='rbxassetid://8698208257', size={0.07567,0.28864,0.07452}, color={163,162,165}, mat='Metal', refl=0, tr=0, bind={0.00005,0.57153,0.56153,-1,0.00098,0,0,0,1,0.00098,1,0}},
  {name='Bullet4', group='crane', bullet=4, casing=false, mesh='8698206853', tex='rbxassetid://8698206982', size={0.07028,0.02184,0.07136}, color={163,162,165}, mat='Wood', refl=0, tr=0, bind={-0.00088,0.37158,0.71674,-1,0.00098,0,0,0,1,0.00098,1,0}},
  {name='Casing', group='crane', bullet=4, casing=true, mesh='8698208130', tex='rbxassetid://8698208257', size={0.07567,0.28864,0.07452}, color={163,162,165}, mat='Metal', refl=0, tr=0, bind={0.00004,0.37158,0.56168,-1,0.00098,0,0,0,1,0.00098,1,0}},
  {name='Ejector', group='crane', bullet=0, casing=false, mesh='5701628918', tex='rbxassetid://5701631632', size={0.17216,0.17216,0.32182}, color={163,162,165}, mat='Wood', refl=0, tr=0, bind={0.00051,0.47144,0.55485,-1,0,0,0,1,0,0,0,-1}},
  {name='Pin', group='crane', bullet=0, casing=false, mesh='10916198188', tex='rbxassetid://10916198513', size={0.03686,0.03594,0.28536}, color={163,162,165}, mat='Wood', refl=0, tr=0, bind={0.00414,0.47363,0.99689,1,0,0,0,1,0,0,0,1}},
  {name='Hammer', group='hammer', bullet=0, casing=false, mesh='5701633356', tex='rbxassetid://5701631632', size={0.07991,0.17994,0.2243}, color={163,162,165}, mat='Wood', refl=0, tr=0, bind={0.00051,0.50513,0.1926,-1,0,0,0,1,0,0,0,-1}},
  {name='Barrel', group='static', bullet=0, casing=false, mesh='10916178750', tex='rbxassetid://10916178907', size={0.17073,0.33816,1.10249}, color={163,162,165}, mat='Wood', refl=0, tr=0, bind={0.00414,0.54297,1.06947,1,0,0,0,1,0,0,0,1}},
  {name='Base', group='static', bullet=0, casing=false, mesh='10916570374', tex='rbxassetid://10916570864', size={0.27924,1.09736,1.21152}, color={163,162,165}, mat='Wood', refl=0, tr=0, bind={-0.00034,0.14868,0.28819,1,0,0,0,1,0,0,0,1}}
}
local MUZZLE = Vector3.new(0.004,0.52,1.621)
local CLIPS_REV = {
    names={'weapon_hand_r','muzzle','v_weapon_release','v_weapon_crane','v_weapon_cylinder','v_weapon_ejector','v_weapon_cylbullet4','v_weapon_cylbullet1','v_weapon_cylbullet5','v_weapon_cylbullet7','v_weapon_cylbullet3','v_weapon_cylbullet2','v_weapon_cylbullet8','v_weapon_cylbullet6','v_weapon_trigger','v_weapon_hammer','v_weapon_loader_handle','v_weapon_loader_holder','arm_lower_l','hand_l','finger_thumb_0_l','finger_thumb_1_l','finger_thumb_2_l','finger_index_0_l','finger_index_1_l','finger_index_2_l','finger_middle_0_l','finger_middle_1_l','finger_middle_2_l','finger_ring_0_l','finger_ring_1_l','finger_ring_2_l','finger_pinky_0_l','finger_pinky_1_l','finger_pinky_2_l','arm_lower_l_twist','arm_lower_r','hand_r','finger_thumb_0_r','finger_thumb_1_r','finger_thumb_2_r','finger_index_0_r','finger_index_1_r','finger_index_2_r','finger_middle_0_r','finger_middle_1_r','finger_middle_2_r','finger_ring_0_r','finger_ring_1_r','finger_ring_2_r','finger_pinky_0_r','finger_pinky_1_r','finger_pinky_2_r','arm_lower_r_twist','v_weapon_bip01_prop1'},
    draw={dur=1.16667, n=19, d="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"},
    idle={dur=7.5, n=30, d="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"},
    inspect={dur=5.86667, n=60, d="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"},
    prepare={dur=0.96667, n=16, d="AADfA2H5rPBbwI1AO0C9Azv+FeZbwI1AO0BNAyL92+5Z/1ulo6WuAz38d+tZ/1ulo6XVA4f96uxZ/1ulo6XRA4b9m+tZ/1ulo6VNBBH9KO1Z/1ulo6XXAy/+KO1Z/1ulo6XWA+D8Ke1Z/1ulo6UvA4j9K+1Z/1ulo6V+BIf9J+1Z/1ulo6VNBP79J+1Z/1ulo6VgA//9Ku1Z/1ulo6VfAxH9K+1Z/1ulo6XXAzj8wu1f/1ulo6XdA/L8eu9f/1ulo6UAADjeAAAAwABAAEB6ADjeAAAAwABAAEBL/GX2kfvdbQQWUcJ4ATT5b/I+PvMyI9ITAp/6M/H8YrQetb6QArj69u/bYh4fjb4DA9L6zO72YS0c2L3gAp75ou6PUcQQGBBKBCf6lO4XU5z63SgkBZH6F+80UKLpIjowA+z40O4wUWAKjhbrBJz5Ae8LUYv0Ey+uBQT6oO/0TB7k1z9SAwv4Lu+dURgUPBDGBKj4Ee8FVM/90CiJBQ35fe/GUZLs7zl5A233r+8zQx8aTAFnBKn3Wu/1R4gERyEGBfz3hu/AR+z49jBL/GX2kfvObacWjMK2BY33hf6jU5IW6KEoBG357fMUvD0qYEPeAzz7MfO1Q8gnDps7A437sfHevPfVJmTHAtj7V/DpVZsGdqalBLn7afAAvp5EbT6OBI372e49vu9FwD5gBGv7vu0s3o5fP0sMBX/6KvAf8DFgTVFLA3P6g++rxQa0S7r6Apb6hPD/t4fBHcUdBaP5IvAg/JBZVFuJA5z5BvBA/ZtZWlsKA7b5kvBYr8XJz8YABc34OvBC83ZY11oFBMz48+8B506lyqphA9/4RfDyxBu32ri2BY33hf43rG/vVV/SCfbwb9pTwIZAK0BDAOMDZPm08CrAMkA/QMsDRP4f5irAMkA/QFADJf3k7rz/d6WFpbYDQvyB67z/d6WFpdsDjP307CsI5qXkpdgDjP2l67z/d6WFpWYELv0y7SsI5qXkpbwDMf4z7SsI5qXkpfsD5/wz7SsI5qXkpTYDbf007SsI5qXkpYAEq/0y7SsI5qXkpToEF/4y7SsI5qXkpVED6v007SsI5qXkpX0DAf007SsI5qXkpd0DPPzL7b//CqBNq+AD9fyE77H/frCymwAAON4AAADAAEAAQHoAON4AAADAAEAAQEz8ZPaU+99tBRZVwnoBM/ly8kY+CTM70hQCn/o28e5i1h6mvpACufr877NiBB9nvgID0frU7qth1xucveECn/ml7qBRzxArEEsEKfqX7ipTovrqKCUFk/oa70lQpekpOjID7vjS7kJRbAqdFu0EnvkD7x9RkfQdL68FBvqj7wpNIeTcP1QDDPgw761RJBRPEMgEqvgU7xhU1f3dKIoFD/mA79lRlez3OXsDbvex70RDLBphAWkEq/dc7wlIjwRXIQgF/feI79VH8PgCMUz8ZPaU+9BtqRaRwrYFjveL/qFTkBbmoScEbvn08+y72SlhQ90DPfs58zZD/ifJmjYDkPu68Qq96NUyZMEC3fth8AFWJgZxpqcEvPty8DK+fkXrPJMEjfvi7qDBmkqhP0oEZPvN7ZznzGNGSxAFg/oz8MTvBWBoUVADdvqJ7wvG47Mhuv0CmPqK8FW4UcH2xCEFp/kq8Lz7cFlvW40Dn/kM8Nz8fFl1Ww0DuPmX8KivjMmlxgQF0fhB8OLyTFjvWgoEz/j572jnVKWkqmYD4fhK8FPF9bayuLYFjveL/jmsOu9OX9IJ9vBv2lPAhkArQIUA4wNp+cjwUMAgQDVA0wNS/jjmUMAgQDVAVAMs/fvurv+fpV2lugNM/Jfrrv+fpV2l4AOU/QztiBFtpxOn3gOV/b3rrv+fpV2lewRU/UrtiBFtpxOnnwMv/kztiBFtpxOnIQT5/ErtiBFtpxOnRQNU/UvtiBFtpxOnewTV/UrtiBFtpxOnIAQw/kvtiBFtpxOnRQPU/UztiBFtpxOnoAP5/EvtiBFtpxOn4ANE/OHts/+CmgOy4wP7/Jvvpf9PviaSAAA43gAAAMAAQABAegA43gAAAMAAQABATPxg9qX7221KFmjCeQE5+YbyST5CM5TREwKj+knxmmKxHse9igK9+hTwGWJaHk29+ALP+vHuumCpGlG81wKj+bbu0lH4EF4PQQQq+qTuZVO8+iAoHgWS+iTvh1Cz6Ws5JgPx+OLudlGTCtEV4wSd+Q7vXFGq9FcuqAUE+qzvSk0t5CU/SAMP+D/v4lFMFIIPvQSq+B/vVlTu/RIogQUN+YnvG1Kh7Dc5bwNw97/vbUNyGp4AXQSr92jvRUjFBJEg/QT895LvGUgd+UAwTPxg9qX71m2HFn/CtQWR96H+n1ODFuGhJgRw+Qn0DbzFKUVD3QNA+0/zl0ILKFyaMQOX+9TxSr0O1lVkugLn+33w9lVuBSemqQTB+4nwz77CRic7lwSN+/ruNMbVT3FALgRh+/DtPPMfZ6lKEQWH+krw3u/lX4dRUQN9+p/vEsYMtOC5/gKe+qDwZbh5wbLEIgWs+UDwy/tJWZNbjgOl+SHw6/xVWZpbDgO++azwua+3yWPGBAXV+Fbw9fInWA1bCgTU+A7wX+d/pXCqZgPn+F7wXMUht3C4tQWR96H+O6xo71hf0gn28G/aU8CGQCtAyADfA2357/DkwIdA7z/bA17+YubkwIdA7z9cAzP9Je8EAUFawVq+A1X8wOsEAUFawVroA5v9Nu3KIX2sxKvmA5395+soCC2mnKWQBJj9dO3KIX2sxKt0AxP+du3KIX2sxKtdBCP9c+3KIX2sxKtwAyb9de3KIX2sxKthBBD+de3KIX2sxKvrA0P+du3KIX2sxKtBA539du3KIX2sxKvmA/P8dO3KIX2sxKvlA0r8C+4LAQZqs0frAwD9xe/WAHc0v3QAADjeAAAAwABAAEB6ADjeAAAAwABAAEBL/Fj2yfvSbdgWjMJ1AUX5rvJrPlIzPdARAqz6b/E8YggebLyCAsP6P/BqYR4drLvrAs76IO+ZX+IYd7rHAqj52e4XUukQyw0zBCj6wu6kU5r6niYTBYz6P+++UIXpCDgTA/T4BO+4UYUKPxTUBJj5Ku+YUYv03CydBfv5xO9+TQLkzj0xAxL4Ye8wUjkU8w2pBKX4O++cVMf9kSZxBQX5ou9YUmzs1DdXA3P34e+tQ5oaD/9FBKn3hu+OSNcEBh/nBPf3re9kSCP5xi5L/Fj2yfvdbUMWVsKzBZb3yf6bU2IW1qEkBHL5MfR+vDYq6ELhA0P7ePMKQrsn1pkvA5/7AfKAvZPWiWS1AvP7q/C/VWcElqWtBMP7svDZv1JIWDmaBIz7I+8sy45U5EAVBGD7Ju5jAV6XbbYQBYj6cfCb8OlfjlFQA4T6x++PxZO0hbn+Aqb6yfD/txbCSMQeBa35Z/B7/DNZrVuKA6v5SfCa/TxZtVsKA8b51fBjr2LK/8X+BNf4ffCm8yJYGFsEBNn4NfC25silP6pfA+74hvDfxKi3FLizBZb3yf4/rCrwfF/SCfbwb9pTwIZAK0ALAdwDa/kt8X/AZ0A7QMIDUf6c5n/AZ0A7QE0DLv1g71r/j6Vvpa8DTfz861r/j6VvpdcDlf1w7Q8ijKwUrNMDlv0h7EYDp6V9pX8ElP2t7Q8ijKwUrGEDDP6w7Q8ijKwUrE0EHv2u7Q8ijKwUrGADH/2w7Q8ijKwUrE4EC/6u7Q8ijKwUrNgDPf6v7Q8ijKwUrC8Dlv2x7Q8ijKwUrNcD7fyv7Q8ijKwUrNcDRfxG7nX/KJOovNwD/fwA8LUAOiwceAAAON4AAADAAEAAQHoAON4AAADAAEAAQEX8SfYD/N1tLhfHwnMBPvnt8qw95TMD0AkCpPqq8YJhYx60u3YCufp88HVgFB3KutoCwPph71lecxiAubkCnPkT781RzhGXDSQEH/r37plTjPtzJgUFhfpw7+RQcuroNwcD6vg+731RbwsRFMcEkfle751RfPW5LJEF9vn277VN7eS1PSgDCPid7+NRHhW7DZ4Envhx749UuP5hJmYFAPnV73xSW+2tN1ADavcd8DxDdBvy/jwEofe/72RIygXuHt4E8ffk72JIGfqzLkX8SfYD/OltjxaMwrIFoPcH/5xTKhbKoSIEdPlu9DS8FCpPQ9oDQ/u08z5B3idimSMDnPs+8g6+kdbsZKYC7/vp8G1VVARvpaMEw/vs8K6/3EihOJAEh/te74nNDVdWQfoDWPtr7iX79Ja5twoFifqs8CvwA2B5UUkDf/oE8MbFL7QCuvcCofoF8SC4qcHVxBoFrfmj8B78XlmEW4YDp/mH8D/9aFmKWwYDwfkS8Xuv6cmKxvwE1/i68EbzRFgAWwIE1/hz8AzngKWLql0D6vjE8BHFRLeSuLIFoPcH/z2s0O9rX9IJ9vBv2lPAhkArQE0B2wNq+VTxW8BZQFNAuwNM/sDmW8BZQFNASAMr/YXvhP9/pX+lqgNK/CHshP9/pX+l0QOT/ZXtLyKOrDKszgOT/UbsrgKRpYileQST/dLtLyKOrDKsWwMJ/tXtLyKOrDKsSAQc/dPtLyKOrDKsWwMc/dXtLyKOrDKsSAQJ/tPtLyKOrDKs0gM7/tTtLyKOrDKsKgOT/dbtLyKOrDKs0gPr/NTtLyKOrDKs0wND/Gvumv+9kla92AP8/CXwVf/t1HmHAAA43gAAAMAAQABAegA43gAAAMAAQABAQvxC9if85G1pF+3CcwE7+RXzdj0INAnQBwKh+tDxWWGCHpu7cwK2+qTwQmAjHay61gK8+orvG15zGGK5tgKZ+TrvslEJEqUNIQQc+h3vjlPM+4MmAgWD+pbv51Cz6vk3BQPm+GXvZ1GsCx8UxQSP+YPvmFG89cksjwX1+RvwvE0s5cc9JwMF+MTvyFFaFcYNnASc+JfvhFT5/m4mZQX/+Pvvf1Kc7bs3UANn90TwF0OpGwP/PASf9+bvUUgIBgIf3gTv9wrwWUhZ+sguQvxC9if88W28FqzCsQWn9zD/nlMBFsOhIgR0+ZX0F7wGKm9D2AND+9rzE0HqJ02ZIAOb+2XyML6L1gVlogLt+xDxW1VhBHKloATC+xLxjb/mSJE4jQSF+4TvxM1hV2hB9QNW+5PuWfrklgG4CAWI+tPw/+8OYG5RRwN9+irw28UItC+69gKf+izxLbh/wQfFGQWt+crw+ftvWXNbhQOm+a7wGf16WXlbBQO/+Tnxg6+9ybjG/ATX+OHwH/NRWPVaAQTV+JrwL+djpaeqXQPo+OvwJMUct7u4sQWn9zD/xlM8EJmg0gn28G/aU8CGQCtAkAHbA2r5VPFbwFlAU0C7A0z+wOZbwFlAU0BIAyv9he+E/3+lf6WqA0r8IeyE/3+lf6XRA5P9le0vIo6sMqzOA5P9RuyuApGliKV5BJP90u0vIo6sMqxbAwn+1e0vIo6sMqxIBBz90+0vIo6sMqxbAxz91e0vIo6sMqxIBAr+0+0vIo6sMqzSAzv+1O0vIo6sMqwqA5P91u0vIo6sMqzSA+v81O0vIo6sMqzTA0P8a+6a/72SVr3YA/z8JfBV/+3UeYcAADjeAAAAwABAAEB6ADjeAAAAwABAAEBC/EL2J/zkbWkX7cJzATv5FfN2PQg0CdAHAqH60PFZYYIem7tzArb6pPBCYCUdrbrWArz6iu8aXnQYYbm2Apn5Ou+yUQkSpQ0hBBz6He+OU8z7gyYCBYP6lu/nULPq+TcFA+b4Ze9nUawLHxTFBI/5g++YUbz1ySyPBfX5G/C8TSzlxz0nAwX4xO/IUVoVxg2cBJz4l++EVPn+biZlBf/4++9/UpztuzdQA2f3RPAXQ6kbA/88BJ/35u9RSAgGAh/eBO/3CvBZSFn6yC5C/EL2J/zxbbwWrMKxBaf3MP+eUwEWw6EiBHT5lfQXvAYqb0PYA0P72vMTQeonTZkgA5v7ZfIvvonWBGWiAu37EPFcVWEEc6WgBML7EvGNv+ZIkTiNBIX7hO/EzWFXaEH1A1b7k+5Z+uSWAbgIBYj60/D/7w5gblFHA336KvDbxQi0L7r2Ap/6LPEtuH/BB8UZBa35yvD5+29Zc1uFA6b5rvAZ/XpZeVsFA7/5OfGDr73JuMb8BNf44fAf81FY9VoBBNX4mvAv52Olp6pdA+j46/AkxRy3u7ixBaf3MP/GUzwQmaDSCfbwb9pTwIZAK0DTAdsDavlU8VvAWUBTQLsDTP7A5lvAWUBTQEgDK/2F74T/f6V/paoDSvwh7IT/f6V/pdEDk/2V7S8ijqwyrM4Dk/1G7K4CkaWIpXkEk/3S7S8ijqwyrFsDCf7V7S8ijqwyrEgEHP3T7S8ijqwyrFsDHP3V7S8ijqwyrEgECf7T7S8ijqwyrNIDO/7U7S8ijqwyrCoDk/3W7S8ijqwyrNID6/zU7S8ijqwyrNMDQ/xr7pr/vZJWvdgD/Pwl8FX/7dR5hwAAON4AAADAAEAAQHoAON4AAADAAEAAQEL8QvYn/ORtaRftwnMBO/kV83Y9CDQJ0AcCofrQ8Vlhgh6bu3MCtvqk8EJgIx2sutYCvPqK7xtecxhiubYCmfk677JRCRKlDSEEHPod745Ty/uEJgIFg/qW7+dQs+r5NwUD5vhl72dRrAsfFMUEj/mD75hRvPXJLI8F9fkb8LxNLOXHPScDBfjE78hRWhXGDZwEnPiX74RU+f5uJmUF//j7739SnO27N1ADZ/dE8BdDqRsD/zwEn/fm71FICAYCH94E7/cK8FlIWfrILkL8QvYn/PFtvBaswrEFp/cw/55TARbDoSIEdPmV9Be8BipvQ9gDQ/va8xRB6SdNmSADm/tl8i6+jNYEZaIC7fsQ8VtVXQRypaAEwvsS8Y2/5kiROI0EhfuE78LNYFdoQfUDVvuT7lz65Zb/twgFiPrT8P/vDmBuUUcDffoq8NvFCLQvuvYCn/os8S24f8EHxRkFrfnK8Pn7b1lzW4UDpvmu8Bn9ell5WwUDv/k58YOvvcm4xvwE1/jh8B/zUVj1WgEE1fia8C/nY6Wnql0D6Pjr8CTFHLe7uLEFp/cw/8ZTPBCZoNIJ9vBv2lPAhkArQBUC2wNq+VTxW8BZQFNAuwNM/sDmW8BZQFNASAMr/YXvhP9/pX+lqgNK/CHshP9/pX+l0QOT/ZXtLyKOrDKszgOT/UbsrgKRpYileQST/dLtLyKOrDKsWwMJ/tXtLyKOrDKsSAQc/dPtLyKOrDKsWwMc/dXtLyKOrDKsSAQJ/tPtLyKOrDKs0gM7/tTtLyKOrDKsKgOT/dbtLyKOrDKs0gPr/NTtLyKOrDKs0wND/Gvumv+9kla92AP8/CXwVf/t1HmHAAA43gAAAMAAQABAegA43gAAAMAAQABAQvxC9if85G1pF+3CcwE7+RXzdj0INAnQBwKh+tDxWWGCHpu7cwK2+qTwQmAjHay61gK8+orvG15zGGK5tgKZ+TrvslEJEqUNIQQc+h3vjlPM+4MmAgWD+pbv51Cz6vk3BQPm+GXvZ1GsCx8UxQSP+YPvmFG89cksjwX1+RvwvE0s5cc9JwMF+MTvyFFaFcYNnASc+JfvhFT5/m4mZQX/+Pvvf1Kc7bs3UANn90TwF0OpGwP/PASf9+bvUUgIBgIf3gTv9wrwWUhZ+sguQvxC9if88W28FqzCsQWn9zD/nlMBFsOhIgR0+ZX0F7wGKm9D2AND+9rzE0HqJ02ZIAOb+2XyML6L1gVlogLt+xDxW1VeBHKloATC+xLxjb/mSJE4jQSF+4Tvws1gV2hB9QNW+5PuW/rklgG4CAWI+tPw/+8OYG5RRwN9+irw3cUHtC669gKf+izxLrh+wQbFGQWt+crw+ftvWXNbhQOm+a7wGf16WXlbBQO/+TnxhK+9ybjG/ATX+OHwH/NRWPVaAQTV+JrwL+djpaeqXQPo+OvwI8Uct7y4sQWn9zD/xlM8EJmg0gn28G/aU8CGQCtAWALbA2r5VPFbwFlAU0C7A0z+wOZbwFlAU0BIAyv9he+E/3+lf6WqA0r8IeyE/3+lf6XRA5P9le0vIo6sMqzOA5P9RuyuApGliKV5BJP90u0vIo6sMqxbAwn+1e0vIo6sMqxIBBz90+0vIo6sMqxbAxz91e0vIo6sMqxIBAn+0+0vIo6sMqzSAzv+1O0vIo6sMqwqA5P91u0vIo6sMqzSA+v81O0vIo6sMqzTA0P8a+6a/72SVr3YA/z8JfBV/+3UeYcAADjeAAAAwABAAEB6ADjeAAAAwABAAEBC/EL2J/zkbWkX7cJzATv5FfN2PQg0CdAHAqH60PFYYYMem7tzArb6pPBBYCUdrLrWArz6iu8YXnUYYbm2Apn5Ou+yUQkSpQ0hBBz6He+OU8z7gyYCBYP6lu/nULPq+TcFA+b4Ze9mUa0LHxTFBI/5g++XUb31yiyPBfX5G/C8TS3lyD0nAwX4xO/IUVkVxw2cBJz4l++EVPj+byZlBf/4++9/UpvtvDdQA2f3RPAXQ6kbA/88BJ/35u9RSAgGAh/eBO/3CvBZSFn6xy5C/EL2J/zxbbwWrMKxBaf3MP+eUwEWw6EiBHT5lfQXvAYqb0PYA0P72vMTQeonTZkgA5v7ZfIwvorWBWWiAu37EPFZVWIEcKWgBML7EvGNv+ZIkTiNBIX7hO/DzWBXaUH1A1b7k+5a+uSWAbgIBYj60/D/7w5gblFHA336KvDbxQi0L7r2Ap/6LPEtuH/BB8UZBa35yvD5+29Zc1uFA6b5rvAZ/XpZeVsFA7/5OfGDr73JuMb8BNf44fAf81FY9VoBBNX4mvAv52Olp6pdA+j46/AkxRy3u7ixBaf3MP/GUzwQmaDSCfbwb9pTwIZAK0CbAtsDavlU8VvAWUBTQLsDTP7A5lvAWUBTQEgDK/2F74T/f6V/paoDSvwh7IT/f6V/pdEDk/2V7S8ijqwyrM4Dk/1G7K4CkaWIpXkEk/3S7S8ijqwyrFsDCf7V7S8ijqwyrEgEHP3T7S8ijqwyrFsDHP3V7S8ijqwyrEgECf7T7S8ijqwyrNIDO/7U7S8ijqwyrCoDk/3W7S8ijqwyrNID6/zU7S8ijqwyrNMDQ/xr7pr/vZJWvdgD/Pwl8FX/7dR5hwAAON4AAADAAEAAQHoAON4AAADAAEAAQEL8QvYn/ORtaRftwnMBO/kV83Y9CDQJ0AcCofrQ8Vlhgh6bu3MCtvqk8EJgIx2sutYCvPqK7xtecxhiubYCmfk677JRCRKlDSEEHPod745Ty/uEJgIFg/qW7+dQs+r5NwUD5vhl72dRrAsfFMUEj/mD75hRvPXJLI8F9fkb8LxNLOXHPScDBfjE78hRWhXGDZwEnPiX74RU+f5uJmUF//j7739SnO27N1ADZ/dE8BdDqRsD/zwEn/fm71FICAYCH94E7/cK8FlIWfrILkL8QvYn/PFtvBaswrEFp/cw/55TARbDoSIEdPmV9Be8BipvQ9gDQ/va8xNB6idNmSADm/tl8jC+i9YFZaIC7fsQ8VtVYARzpaAEwvsS8Y2/5kiROI0EhfuE78TNYVdoQfUDVvuT7ln65JYBuAgFiPrT8P/vDmBuUUcDffoq8NvFCLQvuvYCn/os8S24f8EHxRkFrfnK8Pn7b1lzW4UDpvmu8Bn9ell5WwUDv/k58YOvvcm4xvwE1/jh8B/zUVj1WgEE1fia8C7nZKWoql0D6Pjr8CPFHLe8uLEFp/cw/8ZTPBCZoNIJ9vBv2lPAhkArQN0C2wNq+VTxW8BZQFNAuwNM/sDmW8BZQFNASAMr/YXvhP9/pX+lqgNK/CHshP9/pX+l0QOT/ZXtLyKOrDKszgOT/UbsrgKRpYileQST/dLtLyKOrDKsWwMJ/tXtLyKOrDKsSAQc/dPtLyKOrDKsWwMc/dXtLyKOrDKsSAQJ/tPtLyKOrDKs0gM7/tTtLyKOrDKsKgOT/dbtLyKOrDKs0gPr/NTtLyKOrDKs0wND/Gvumv+9kla92AP8/CXwVf/t1HmHAAA43gAAAMAAQABAegA43gAAAMAAQABAQvxC9if85G1pF+3CcwE7+RXzdj0INAnQBwKh+tDxWWGCHpu7cwK2+qTwQmAjHay61gK8+orvG15zGGK5tgKZ+TrvslEJEqUNIQQc+h3vjlPM+4MmAgWD+pbv51Cz6vk3BQPm+GXvZ1GsCx8UxQSP+YPvmFG89cksjwX1+RvwvE0s5cc9JwMF+MTvyFFaFcYNnASc+JfvhFT5/m4mZQX/+Pvvf1Kc7bs3UANn90TwF0OpGwP/PASf9+bvUUgIBgIf3gTv9wrwWUhZ+sguQvxC9if88W28FqzCsQWn9zD/nlMBFsOhIgR0+ZX0F7wGKm9D2AND+9rzE0HqJ02ZIAOb+2XyML6L1gVlogLt+xDxW1VgBHOloATC+xLxjb/mSJE4jQSF+4TvxM1hV2hB9QNW+5PuWfrklgG4CAWI+tPw/+8OYG5RRwN9+irw3cUHtC669gKf+izxLrh+wQbFGQWt+crw+ftvWXNbhQOm+a7wGf16WXlbBQO/+TnxhK+9ybjG/ATX+OHwH/NRWPVaAQTV+JrwL+djpaeqXQPo+OvwI8Uct7y4sQWn9zD/xlM8EJmg0gn28G/aU8CGQCtAIAPbA2r5VPFbwFlAU0C7A0z+wOZbwFlAU0BIAyv9he+E/3+lf6WqA0r8IeyE/3+lf6XRA5P9le0vIo6sMqzOA5P9RuyuApGliKV5BJP90u0vIo6sMqxbAwn+1e0vIo6sMqxIBBz90+0vIo6sMqxbAxz91e0vIo6sMqxIBAn+0+0vIo6sMqzSAzv+1O0vIo6sMqwqA5P91u0vIo6sMqzSA+v81O0vIo6sMqzTA0P8a+6a/72SVr3YA/z8JfBV/+3UeYcAADjeAAAAwABAAEB6ADjeAAAAwABAAEBC/EL2J/zkbWkX7cJzATv5FfN2PQg0CdAHAqH60PFYYYMem7tzArb6pPBBYCUdrLrWArz6ie8YXnUYYbm2Apn5Ou+yUQkSpQ0hBBz6He+OU8z7gyYCBYP6lu/nULPq+TcFA+b4Ze9mUa0LHxTFBI/5g++XUb31yiyPBfX5G/C8TS3lyD0nAwX4xO/IUVkVxw2cBJz4l++EVPj+byZlBf/4++9/UpvtvDdQA2f3RPAXQ6kbA/88BJ/35u9RSAgGAh/eBO/3CvBZSFn6xy5C/EL2J/zxbbwWrMKxBaf3MP+eUwEWw6EiBHT5lfQXvAYqb0PYA0P72vMTQeonTZkgA5v7ZfIwvorWBWWiAu37EPFbVWAEcqWgBML7EvGNv+ZIkTiNBIX7hO/DzWBXaUH1A1b7k+5a+uSWAbgIBYj60/D/7w5gblFHA336KvDbxQi0L7r2Ap/6LPEtuH/BB8UZBa35yvD5+29Zc1uFA6b5rvAZ/XpZeVsFA7/5OfGDr73JuMb8BNf44fAf81FY9VoBBNX4mvAv52Olp6pdA+j46/AkxRy3u7ixBaf3MP/GUzwQmaDSCfbwb9pTwIZAK0BjA9sDavlU8VvAWUBTQLsDTP7A5lvAWUBTQEgDK/2F74T/f6V/paoDSvwh7IT/f6V/pdEDk/2V7S8ijqwyrM4Dk/1G7K4CkaWIpXkEk/3S7S8ijqwyrFsDCf7V7S8ijqwyrEgEHP3T7S8ijqwyrFsDHP3V7S8ijqwyrEgECf7T7S8ijqwyrNIDO/7U7S8ijqwyrCoDk/3W7S8ijqwyrNID6/zU7S8ijqwyrNMDQ/xr7pr/vZJWvdgD/Pwl8FX/7dR5hwAAON4AAADAAEAAQHoAON4AAADAAEAAQEL8QvYn/ORtaRftwnMBO/kV83Y9CDQJ0AcCofrQ8Vlhgh6bu3MCtvqk8EJgIx2sutYCvPqK7xtecxhiubYCmfk677JRCRKlDSEEHPod745Ty/uEJgIFg/qW7+dQsur6NwUD5vhl72dRrAsfFMUEj/mD75hRvPXJLI8F9fkb8LxNLOXHPScDBfjE78hRWhXGDZwEnPiX74RU+f5uJmUF//j7739SnO27N1ADZ/dE8BdDqRsD/zwEn/fm71FICAYCH94E7/cK8FlIWfrILkL8QvYn/PFtvBaswrEFp/cw/55TARbDoSIEdPmV9Be8BipvQ9gDQ/va8xNB6idNmSADm/tl8i++idYEZaIC7fsQ8V1VYARzpaAEwvsS8Y2/5kiROI0EhfuE78TNYVdoQfUDVvuT7ln65JYBuAgFiPrT8P/vDmBuUUcDffoq8NvFCLQvuvYCn/os8S24f8EHxRkFrfnK8Pn7b1lzW4UDpvmu8Bn9ell5WwUDv/k58YOvvcm4xvwE1/jh8B/zUVj1WgEE1fia8C/nY6Wnql0D6Pjr8CTFHLe7uLEFp/cw/8ZTPBCZoNIJ9vBv2lPAhkArQKUD2wNq+VTxW8BZQFNAuwNM/sDmW8BZQFNASAMr/YXvhP9/pX+lqgNK/CHshP9/pX+l0QOT/ZXtLyKOrDKszgOT/UbsrgKRpYileQST/dLtLyKOrDKsWwMJ/tXtLyKOrDKsSAQc/dPtLyKOrDKsWwMc/dXtLyKOrDKsSAQJ/tPtLyKOrDKs0gM7/tTtLyKOrDKsKgOT/dbtLyKOrDKs0gPr/NTtLyKOrDKs0wND/Gvumv+9kla92AP8/CXwVf/t1HmHAAA43gAAAMAAQABAegA43gAAAMAAQABAQvxC9if85G1pF+3CcwE7+RXzdj0INAnQBwKh+tDxWWGCHpu7cwK2+qTwQmAjHay61gK8+orvG15zGGK5tgKZ+TrvslEJEqUNIQQc+h3vjlPM+4MmAgWD+pbv51Cz6vk3BQPm+GXvZ1GsCx8UxQSP+YPvmFG89cksjwX1+RvwvE0s5cc9JwMF+MTvyFFaFcYNnASc+JfvhFT5/m4mZQX/+Pvvf1Kc7bs3UANn90TwF0OpGwP/PASf9+bvUUgIBgIf3gTv9wrwWUhZ+sguQvxC9if88W28FqzCsQWn9zD/nlMBFsOhIgR0+ZX0F7wGKm9D2AND+9rzE0HqJ02ZIAOb+2XyML6L1gVlogLt+xDxW1VhBHKloATC+xLxjb/mSJE4jQSF+4TvxM1hV2hB9QNW+5PuWfrklgG4CAWI+tPw/+8OYG5RRwN9+irw3cUHtC669gKf+izxLrh+wQbFGQWt+crw+ftvWXNbhQOm+a7wGf16WXlbBQO/+Tnxg6+9ybjG/ATX+OHwH/NRWPVaAQTV+JrwL+djpaeqXQPo+OvwJMUct7u4sQWn9zD/xlM8EJmg0gn28G/aU8CGQCtAxwPbA2r5VPFbwFlAU0C7A0z+wOZbwFlAU0BIAyv9he+E/3+lf6WqA0r8IeyE/3+lf6XRA5P9le0vIo6sMqzOA5P9RuyuApGliKV5BJP90u0vIo6sMqxbAwn+1e0vIo6sMqxIBBz90+0vIo6sMqxbAxz91e0vIo6sMqxIBAn+0+0vIo6sMqzSAzv+1O0vIo6sMqwqA5P91u0vIo6sMqzSA+v81O0vIo6sMqzTA0P8a+6a/72SVr3YA/z8JfBV/+3UeYcAADjeAAAAwABAAEB6ADjeAAAAwABAAEBC/EL2J/zkbWkX7cJzATv5FfN2PQg0CdAHAqH60PFZYYIem7tzArb6pPBCYCMdrLrWArz6iu8bXnMYYrm2Apn5Ou+yUQkSpQ0hBBz6He+OU8z7gyYCBYP6lu/nULPq+TcFA+b4Ze9nUawLHxTFBI/5g++YUbz1ySyPBfX5G/C8TSzlxz0nAwX4xO/IUVoVxg2cBJz4l++EVPn+biZlBf/4++9/UpztuzdQA2f3RPAXQ6kbA/88BJ/35u9RSAgGAh/eBO/3CvBZSFn6yC5C/EL2J/zxbbwWrMKxBaf3MP+eUwEWw6EiBHT5lfQXvAYqb0PYA0P72vMTQeonTZkgA5v7ZfIwvovWBWWiAu37EPFbVWEEcqWgBML7EvGNv+ZIkTiNBIX7hO/EzWFXaEH1A1b7k+5Z+uSWAbgIBYj60/D/7w5gblFHA336KvDdxQe0Lrr2Ap/6LPEuuH7BBsUZBa35yvD5+29Zc1uFA6b5rvAZ/XpZeVsFA7/5OfGDr73JuMb8BNf44fAf81FY9VoBBNX4mvAv52Olp6pdA+j46/AkxRy3u7ixBaf3MP/GUzwQmaDSCfbwb9pTwIZAK0A="},
    reload={dur=2.26667, n=35, d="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"},
    shoot={dur=0.7, n=12, d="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"},
    shootAlt={dur=1, n=16, d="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"}
}

CLIPS.Revolver = CLIPS_REV

local SOUND_BASE = "https://raw.githubusercontent.com/Essluau/sounds/main/"
local SOUND_URLS = {
	knife_attack = SOUND_BASE .. "AtackKnifes.mp3",
	equip_Butterfly = SOUND_BASE .. "Butterfly%20Equip%20.mp3",
	inspect_Butterfly = SOUND_BASE .. "Butterfly%20Inspect.mp3",
	equip_Karambit = SOUND_BASE .. "KarambitEquip.mp3",
	inspect_Karambit = SOUND_BASE .. "KarambitInspect.mp3",
	equip_M9 = SOUND_BASE .. "M9Equip%20.mp3",
	inspect_M9 = SOUND_BASE .. "M9Inspect.mp3",
	equip_Revolver = SOUND_BASE .. "r8Equip.mp3",
	reload_Revolver = SOUND_BASE .. "r8Reload.mp3",
	shoot_Revolver = SOUND_BASE .. "r8Shoot.mp3",
}

local TEX = {
	M9 = {
		vanilla = {},
		web = { blade = "rbxassetid://129273682968286" },
		tiger = { blade = "rbxassetid://74179986078555" },
		fade = { blade = "rbxassetid://135988712040242" },
		doppler = { blade = "rbxassetid://124348496809145" },
		xescripts = { blade = "rbxassetid://125523171098345" },
	},
	Karambit = {
		vanilla = { body = "rbxassetid://82728340358802" },
		web = { body = "rbxassetid://139074773060200" },
		tiger = { body = "rbxassetid://133980435004168" },
		fade = { body = "rbxassetid://89346578556919" },
		doppler = { body = "rbxassetid://136262620617535" },
		xescripts = { body = "rbxassetid://92962371028647" },
	},
}
TEX.Butterfly = TEX.M9

local KNIVES = { "Karambit", "Butterfly", "M9" }
local KNIFE_NAMES = { Karambit = "Karambit", Butterfly = "Butterfly Knife", M9 = "M9 Bayonet" }
local SKIN_ORDER = { "vanilla", "web", "tiger", "fade", "doppler", "xescripts" }
local SKIN_NAMES = { vanilla = "Vanilla", web = "Crimson Web", tiger = "Tiger Tooth", fade = "Fade", doppler = "Doppler", xescripts = "Xescripts" }

local GLOVES = {
	{ id = "default", name = "Blackout", tint = Color3.new(1, 1, 1), stock = true },
	{ id = "arctic", name = "Arctic", tint = Color3.fromRGB(236, 244, 255) },
	{ id = "cobalt", name = "Cobalt Circuit", tint = Color3.fromRGB(80, 153, 255) },
	{ id = "crimson", name = "Crimson Pulse", tint = Color3.fromRGB(250, 74, 91) },
	{ id = "jade", name = "Jade Strike", tint = Color3.fromRGB(72, 226, 170) },
	{ id = "royal", name = "Royal Carbon", tint = Color3.fromRGB(172, 113, 255) },
	{ id = "amber", name = "Amber Fang", tint = Color3.fromRGB(255, 183, 69) },
	{ id = "mirage", name = "Mirage Sand", tint = Color3.fromRGB(239, 195, 138) },
	{ id = "graphite", name = "Graphite Weave", tint = Color3.fromRGB(107, 118, 137) },
	{ id = "night", name = "Night Ops", tint = Color3.fromRGB(77, 107, 92) },
	{ id = "cherry", name = "Black Cherry", tint = Color3.fromRGB(133, 58, 75) },
	{ id = "obsidian", name = "Obsidian", tint = Color3.fromRGB(80, 72, 111) },
}
local GLOVE_STOCK_MAP = "102774656134102"
local GLOVE_DESIGN_MAP = "137427011133405"
local SLEEVE_COLOR = { CT = Color3.fromRGB(101, 131, 184), T = Color3.fromRGB(210, 163, 105) }
local XES_COLOR = Color3.fromRGB(100, 190, 255)

local function cfFrom(t) return CFrame.new(t[1], t[2], t[3], t[4], t[5], t[6], t[7], t[8], t[9], t[10], t[11], t[12]) end
local function v3(t) return Vector3.new(t[1], t[2], t[3]) end

local function preloadOk(content)
	local ok = false
	pcall(function()
		ContentProvider:PreloadAsync({ content }, function(_, status)
			ok = (status == Enum.AssetFetchStatus.Success)
		end)
	end)
	return ok
end

local B64 = {}
do
	local s = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	for i = 1, 64 do B64[string.byte(s, i)] = i - 1 end
end
local function b64decode(s)
	local n = #s
	local buf = buffer.create(n // 4 * 3)
	local o = 0
	for i = 1, n, 4 do
		local a, b, c, d = string.byte(s, i, i + 3)
		local v = B64[a] * 262144 + B64[b] * 4096 + (B64[c] or 0) * 64 + (B64[d] or 0)
		buffer.writeu8(buf, o, v // 65536)
		buffer.writeu8(buf, o + 1, (v // 256) % 256)
		buffer.writeu8(buf, o + 2, v % 256)
		o += 3
	end
	return buf
end

local clipCache = {}
local function getClip(kind, key)
	local ck = kind .. ":" .. key
	local c = clipCache[ck]
	if c then return c end
	local set = CLIPS[kind]
	local def = set[key]
	local names = set.names
	local N = #names
	local stride = 2 + N * 12
	local buf = b64decode(def.d)
	local frames = table.create(def.n)
	for i = 0, def.n - 1 do
		local o = i * stride
		local bones = {}
		for k = 1, N do
			local q = o + 2 + (k - 1) * 12
			local qx = buffer.readi16(buf, q + 6) / 32767
			local qy = buffer.readi16(buf, q + 8) / 32767
			local qz = buffer.readi16(buf, q + 10) / 32767
			local qw = math.sqrt(math.max(0, 1 - qx * qx - qy * qy - qz * qz))
			bones[names[k]] = CFrame.new(
				buffer.readi16(buf, q) / 2000, buffer.readi16(buf, q + 2) / 2000, buffer.readi16(buf, q + 4) / 2000,
				qx, qy, qz, qw)
		end
		frames[i + 1] = { t = buffer.readu16(buf, o) / 1000, bones = bones }
	end
	c = { dur = def.dur, frames = frames, names = names, simple = (kind == "Revolver" or kind == "AWP" or kind == "SSG08") }
	clipCache[ck] = c
	return c
end

local function blend(a, b, k, names)
	local out = {}
	local function resolve(n)
		local r = out[n]
		if r then return r end
		local A, B = a[n], b[n]
		if not A then r = B elseif not B then r = A else
			local p = PARENT[n]
			if p and p ~= "" and a[p] and b[p] then
				r = resolve(p) * a[p]:ToObjectSpace(A):Lerp(b[p]:ToObjectSpace(B), k)
			else
				r = A:Lerp(B, k)
			end
		end
		out[n] = r
		return r
	end
	for _, n in ipairs(names) do resolve(n) end
	return out
end

local function lerpPose(a, b, k, names)
	local out = {}
	for _, n in ipairs(names) do
		local A, B = a[n], b[n]
		out[n] = (A and B) and A:Lerp(B, k) or (A or B)
	end
	return out
end

local function samplePose(clip, t, loop)
	local dur = clip.dur
	if loop and dur > 0 then t = t % dur else t = math.clamp(t, 0, dur) end
	local frames = clip.frames
	local lo, hi = 1, #frames
	while lo < hi do
		local mid = (lo + hi + 1) // 2
		if frames[mid].t <= t then lo = mid else hi = mid - 1 end
	end
	local f0 = frames[lo]
	local f1 = frames[math.min(lo + 1, #frames)]
	local alpha = 0
	if f0.t < f1.t then alpha = math.clamp((t - f0.t) / (f1.t - f0.t), 0, 1) end
	if alpha <= 0 then return f0.bones end
	if clip.simple then return lerpPose(f0.bones, f1.bones, alpha, clip.names) end
	return blend(f0.bones, f1.bones, alpha, clip.names)
end

local HAND_ANCHOR = Vector3.new(0.65, -0.78, -1.65)
local function nvBase(eye, idleHand, curHand)
	local b = eye * CFrame.new(HAND_ANCHOR - idleHand)
	local dz = curHand.Z - idleHand.Z
	if dz > 0 then
		local k = (1 - math.exp(-dz / 0.18)) * 0.18
		b += eye.ZVector * (k - dz)
	end
	return b
end
local function nvGuard(eye, base, weaponCF, pistol)
	local GUARD_MIN, GUARD_MAX
	if pistol then
		GUARD_MIN, GUARD_MAX = Vector3.new(-0.35, -0.2, -0.35), Vector3.new(1.5, 0.2, 0.8)
	else
		GUARD_MIN, GUARD_MAX = Vector3.new(-0.36, -0.12, -0.75), Vector3.new(0.3, 0.12, 1.4)
	end
	local rel = eye:ToObjectSpace(base * weaponCF)
	local maxZ = -math.huge
	for _, x in ipairs({ GUARD_MIN.X, GUARD_MAX.X }) do
		for _, y in ipairs({ GUARD_MIN.Y, GUARD_MAX.Y }) do
			for _, z in ipairs({ GUARD_MIN.Z, GUARD_MAX.Z }) do
				maxZ = math.max(maxZ, rel:PointToWorldSpace(Vector3.new(x, y, z)).Z)
			end
		end
	end
	local v = maxZ + 0.95
	if v > 0 then return base - eye.ZVector * v end
	return base
end

local SOUND_DIR = "KnifeVM_sounds"
local soundIds = {}
local activeSounds = {}
local longSound = nil
local soundPool, pooled = {}, {}

local function hasFn(f) return type(f) == "function" end

local function httpGet(url)
	local ok, body = pcall(function() return game:HttpGet(url) end)
	if ok and type(body) == "string" and #body > 0 then return body end
	local req = (syn and syn.request) or http_request or request
	if hasFn(req) then
		local ok2, res = pcall(req, { Url = url, Method = "GET" })
		if ok2 and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 then return res.Body end
	end
	return nil
end

local function looksLikeMp3(b)
	if type(b) ~= "string" or #b < 1000 then return false end
	if string.sub(b, 1, 3) == "ID3" then return true end
	local b1, b2 = string.byte(b, 1, 2)
	return b1 == 0xFF and b2 ~= nil and bit32.band(b2, 0xE0) == 0xE0
end

task.spawn(function()
	local getAsset = getcustomasset or getsynasset
	if not (hasFn(writefile) and hasFn(readfile) and hasFn(isfile) and hasFn(getAsset)) then
		wrn("экзекутор не поддерживает writefile/readfile/isfile/getcustomasset: звуков не будет")
		return
	end
	pcall(function() if hasFn(isfolder) and hasFn(makefolder) and not isfolder(SOUND_DIR) then makefolder(SOUND_DIR) end end)
	local total, finished, failed = 0, 0, {}
	for _ in pairs(SOUND_URLS) do total += 1 end
	for key, url in pairs(SOUND_URLS) do
		task.spawn(function()
			local path = SOUND_DIR .. "/" .. key .. ".mp3"
			local ok = false
			if isfile(path) then
				local okr, data = pcall(readfile, path)
				ok = okr and looksLikeMp3(data)
			end
			if not ok then
				local body = httpGet(url)
				if looksLikeMp3(body) then ok = pcall(writefile, path, body) end
			end
			if ok then
				local oka, id = pcall(getAsset, path)
				if oka and id then
					soundIds[key] = id
					local n = (key == "shoot_Revolver") and 4 or 2
					local list = {}
					for k = 1, n do
						local s = Instance.new("Sound")
						s.Name = "KVMPool"; s.SoundId = id; s.Volume = 0; s.Parent = SoundService
						activeSounds[s] = true; pooled[s] = true
						list[k] = s
					end
					pcall(function() ContentProvider:PreloadAsync(list) end)
					soundPool[key] = { list = list, i = 0 }
				else
					ok = false
				end
			end
			if not ok then failed[#failed + 1] = key end
			finished += 1
			if finished == total then
				table.sort(failed)
				if #failed > 0 then
					wrn("не удалось получить звуки (" .. #failed .. " из " .. total .. "): " .. table.concat(failed, ", "))
				else
					log("все звуки загружены (" .. total .. ")")
				end
			end
		end)
	end
end)

local function stopLong()
	if longSound then
		local s = longSound
		longSound = nil
		pcall(function() s:Stop() end)
		if not pooled[s] then
			activeSounds[s] = nil
			pcall(function() s:Destroy() end)
		end
	end
end

local function playSound(name, vol, skip)
	local id = soundIds[name]
	if not id then return end
	local isLong = string.find(name, "^equip_") or string.find(name, "^inspect_") or string.find(name, "^reload_")
	if isLong then stopLong() end
	local pool = soundPool[name]
	if pool then
		-- готовый заранее загруженный Sound: стартует мгновенно, без ожидания загрузки
		pool.i = pool.i % #pool.list + 1
		local ps = pool.list[pool.i]
		pcall(function() ps:Stop() end)
		ps.Volume = (vol or 0.8) * CFG.VOLUME * (string.find(name, "_Revolver$") and 1 or CFG.KNIFE_VOLUME)
		ps.TimePosition = (skip and skip > 0) and skip or 0
		ps:Play()
		if isLong then longSound = ps end
		return
	end
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = (vol or 0.8) * CFG.VOLUME * (string.find(name, "_Revolver$") and 1 or CFG.KNIFE_VOLUME)
	s.Parent = SoundService
	if skip and skip > 0 then
		local function applySkip()
			s.TimePosition = skip
		end
		if s.IsLoaded then
			applySkip()
		else
			s.Loaded:Once(applySkip)
		end
	end
	s:Play()
	activeSounds[s] = true
	if isLong then longSound = s end
	s.Ended:Once(function()
		activeSounds[s] = nil
		if longSound == s then longSound = nil end
		s:Destroy()
	end)
	task.delay(30, function() if s.Parent then activeSounds[s] = nil; s:Destroy() end end)
end

local function makeMeshPart(id, size)
	local mp
	local url = "rbxassetid://" .. id
	local ok = pcall(function() mp = AssetService:CreateMeshPartAsync(Content.fromAssetId(tonumber(id))) end)
	if not ok or not mp then
		ok = pcall(function() mp = AssetService:CreateMeshPartAsync(url) end)
	end
	if not ok or not mp then
		mp = nil
		ok = pcall(function()
			local p = Instance.new("MeshPart")
			p.MeshId = url
			mp = p
		end)
		if not ok then mp = nil end
	end
	if not mp then return nil end
	mp.Anchored = true
	mp.CanCollide = false
	mp.CanTouch = false
	mp.CanQuery = false
	mp.CastShadow = false
	mp.Massless = true
	pcall(function() mp.Size = size end)
	return mp
end

local function buildKnife(kind, skin)
	local folder = Instance.new("Folder")
	folder.Name = "Knife_" .. kind
	local items = {}
	for _, d in ipairs(PARTS[kind]) do
		if not d.skinOnly or d.skinOnly == skin then
			local mp = makeMeshPart(d.mesh, v3(d.size))
			if mp then
				mp.Name = d.name
				mp.Color = Color3.fromRGB(d.color[1], d.color[2], d.color[3])
				mp.Material = Enum.Material[d.mat]
				mp.Reflectance = d.refl
				local tex = d.tex
				local tt = TEX[kind] and TEX[kind][skin]
				if tt and tt[d.name] then tex = tt[d.name] end
				if kind == "Butterfly" and skin == "vanilla" and d.name == "blade" then
					tex = ""
					mp.Color = Color3.fromRGB(170, 176, 183)
					mp.Reflectance = 0.04
				end
				if tex ~= "" then mp.TextureID = tex end
				mp.Parent = folder
				items[#items + 1] = { mp = mp, def = d, off = cfFrom(d.off), pivot = d.pivot and v3(d.pivot) or Vector3.zero }
			else
				wrn("не удалось создать меш", kind, d.name)
			end
		end
	end
	return { kind = kind, folder = folder, items = items }
end

local function placeKnife(k, handleCF, pose)
	for _, it in ipairs(k.items) do
		local d = it.def
		local motion = d.motion and pose[d.motion]
		if motion and pose.weapon_hand_r then
			local rel = pose.weapon_hand_r:ToObjectSpace(motion)
			local sc = d.scale or 1
			it.mp.CFrame = handleCF * CFrame.new(it.pivot + (rel.Position - it.pivot) * sc) * rel.Rotation
		else
			it.mp.CFrame = handleCF * it.off
		end
	end
end

local function buildArms()
	local folder = Instance.new("Folder")
	folder.Name = "Arms"
	local rig = { folder = folder, parts = {}, first = {}, failed = false }
	for _, def in ipairs(ARMS) do
		local mp = makeMeshPart(def.mesh, v3(def.size))
		if not mp then rig.failed = true; wrn("меш рук не создан:", def.key); continue end
		mp.Name = "FirstPersonArms_" .. def.key
		mp.Color = Color3.new(1, 1, 1)
		mp.Material = Enum.Material.SmoothPlastic
		local sa = Instance.new("SurfaceAppearance")
		if def.sa then
			sa.ColorMap = "rbxassetid://" .. def.sa.color
			if def.sa.metal ~= "" then sa.MetalnessMap = "rbxassetid://" .. def.sa.metal end
			if def.sa.rough ~= "" then sa.RoughnessMap = "rbxassetid://" .. def.sa.rough end
		end
		sa.Parent = mp
		local bones, byN = {}, {}
		for _, b in ipairs(def.bones) do
			local bi = Instance.new("Bone")
			bi.Name = b[1]
			local rest = cfFrom(b[3])
			bi.CFrame = rest
			local parentRec = b[2] and byN[b[2]] or nil
			bi.Parent = parentRec and parentRec.inst or mp
			local rec = { inst = bi, name = b[1], rest = rest, parent = parentRec, top = (parentRec == nil) }
			byN[b[1]] = rec
			bones[#bones + 1] = rec
		end
		mp.Parent = folder
		local part = { mp = mp, key = def.key, bones = bones, sa = sa }
		rig.parts[#rig.parts + 1] = part
		rig[def.key] = part
		for _, rec in ipairs(bones) do
			if not rig.first[rec.name] then rig.first[rec.name] = rec end
		end
	end
	if rig.failed or #rig.parts == 0 then
		rig.fallback = {}
		for _, nm in ipairs({ "hand_r", "hand_l" }) do
			local p = Instance.new("Part")
			p.Anchored = true; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false; p.CastShadow = false
			p.Size = Vector3.new(0.5, 0.28, 0.6)
			p.Material = Enum.Material.SmoothPlastic
			p.Color = Color3.fromRGB(32, 33, 38)
			p.Parent = folder
			rig.fallback[nm] = p
		end
	end
	return rig
end

local function applyGlove(rig, glove)
	local part = rig and rig.glove
	if part then
		local sa = part.sa or part.mp:FindFirstChildOfClass("SurfaceAppearance")
		if sa then
			sa.ColorMap = "rbxassetid://" .. (glove.stock and GLOVE_STOCK_MAP or GLOVE_DESIGN_MAP)
			sa.Color = glove.tint
		end
		part.mp.Color = Color3.new(1, 1, 1)
	end
	local sl = rig and rig.sleeve
	if sl then
		local sa = sl.sa or sl.mp:FindFirstChildOfClass("SurfaceAppearance")
		if sa then sa.Color = SLEEVE_COLOR[CFG.SLEEVE_SIDE] or SLEEVE_COLOR.CT end
		sl.mp.Color = Color3.new(1, 1, 1)
	end
	if rig and rig.fallback then
		for _, p in pairs(rig.fallback) do
			p.Color = glove.stock and Color3.fromRGB(32, 33, 38) or glove.tint:Lerp(Color3.new(0, 0, 0), 0.3)
		end
	end
end

local function applyArms(rig, base, W)
	if rig.fallback then
		for nm, p in pairs(rig.fallback) do
			local c = W[nm]
			if c then p.CFrame = c end
		end
		return
	end
	local tw = {}
	for _, part in ipairs(rig.parts) do
		part.mp.CFrame = base
		for _, b in ipairs(part.bones) do
			local parentW = b.parent and tw[b.parent] or base
			local rest = parentW * b.rest
			local target = W[b.name]
			local tr = CFrame.identity
			if target then
				if b.parent then target = CFrame.new(rest.Position) * target.Rotation end
				tr = rest:Inverse() * target
			end
			b.inst.Transform = tr
			tw[b] = rest * tr
		end
	end
	for _, part in ipairs(rig.parts) do
		for _, b in ipairs(part.bones) do
			local first = rig.first[b.name]
			if first and first ~= b and b.top then
				b.inst.Transform = (base * b.rest):Inverse() * tw[first]
			end
		end
	end
	return tw
end

local PISTOL_SCALE = 0.8445223125
local REV = { MAG = 8, FIRE_INTERVAL = 0.68, RELOAD_TIME = 2.3, DRAW_TIME = 0.8 }
local BIND_PISTOL = CFrame.fromMatrix(Vector3.new(-0.018, 0, 0.134), Vector3.new(0, 1, 0), Vector3.new(0, 0, 1), Vector3.new(1, 0, 0))

local function buildRevolver()
	local folder = Instance.new("Folder")
	folder.Name = "Revolver"
	local items = {}
	for _, d in ipairs(PARTS_REV) do
		local mp = makeMeshPart(d.mesh, v3(d.size) * PISTOL_SCALE)
		if mp then
			mp.Name = d.name
			mp.Color = Color3.fromRGB(d.color[1], d.color[2], d.color[3])
			mp.Material = Enum.Material[d.mat]
			mp.Reflectance = d.refl
			mp.Transparency = d.tr
			if d.tex ~= "" then mp.TextureID = d.tex end
			mp.Parent = folder
			local b = d.bind
			items[#items + 1] = {
				mp = mp, def = d,
				binding = CFrame.new(b[1] * PISTOL_SCALE, b[2] * PISTOL_SCALE, b[3] * PISTOL_SCALE)
					* CFrame.new(0, 0, 0, b[4], b[5], b[6], b[7], b[8], b[9], b[10], b[11], b[12]),
			}
		else
			wrn("не удалось создать меш R8:", d.name)
		end
	end
	return { kind = "Revolver", folder = folder, items = items }
end

local function placeRevolver(rv, handleCF, pose, idle, shown)
	local craneRot, pivot = CFrame.identity, Vector3.zero
	if pose.v_weapon_crane and idle.v_weapon_crane then
		local idleRel = idle.weapon_hand_r:ToObjectSpace(idle.v_weapon_crane)
		local poseRel = pose.weapon_hand_r:ToObjectSpace(pose.v_weapon_crane)
		local rotation = idleRel:ToObjectSpace(poseRel).Rotation
		local k = BIND_PISTOL.Rotation:Inverse() * idleRel.Rotation
		craneRot = k * rotation * k:Inverse()
		pivot = BIND_PISTOL:PointToObjectSpace(idleRel.Position)
	end
	local craneCF = handleCF * CFrame.new(pivot) * craneRot * CFrame.new(-pivot)
	local effBase = handleCF * (pose.weapon_hand_r * BIND_PISTOL):Inverse()
	local hammerCF
	if pose.v_weapon_hammer and idle.v_weapon_hammer then
		hammerCF = effBase * pose.v_weapon_hammer * idle.v_weapon_hammer:Inverse() * idle.weapon_hand_r * BIND_PISTOL
	end
	for _, it in ipairs(rv.items) do
		local d = it.def
		if d.group == "crane" then
			it.mp.CFrame = craneCF * it.binding
		elseif d.group == "hammer" and hammerCF then
			it.mp.CFrame = hammerCF * it.binding
		else
			it.mp.CFrame = handleCF * it.binding
		end
		if d.bullet > 0 then
			it.mp.Transparency = (d.bullet <= shown) and d.tr or 1
		end
	end
end

local GUN_SKINS = {
	{ id = "vanilla", name = "Vanilla", rarity = "Common" },
	{ id = "hex", name = "Hex Steel", rarity = "Uncommon", pattern = { image = "rbxassetid://118321976272493", tint = Color3.fromRGB(210, 220, 255) } },
	{ id = "tiger", name = "Tiger Tooth", rarity = "Rare", pattern = { image = "rbxassetid://129367059688701" } },
	{ id = "crimsonweb", name = "Crimson Web", rarity = "Epic", pattern = { image = "rbxassetid://112985272557443" } },
	{ id = "casehardened", name = "Case Hardened", rarity = "Epic", pattern = { image = "rbxassetid://135736634146037" } },
	{ id = "neon", name = "Neon Circuit", rarity = "Mythic", pattern = { image = "rbxassetid://89546038731413" } },
	{ id = "asiimov", name = "Asiimov", rarity = "Legendary", pattern = { image = "rbxassetid://136012364716468" } },
	{ id = "fade", name = "Fade", rarity = "Legendary", pattern = { image = "rbxassetid://80410504345965" } },
	{ id = "magma", name = "Magma", rarity = "Legendary", paint = {
		body = { Color = Color3.fromRGB(255, 118, 40), Material = Enum.Material.CrackedLava },
		accent = { Color = Color3.fromRGB(30, 26, 26), Material = Enum.Material.Basalt },
		detail = { Color = Color3.fromRGB(58, 40, 34), Material = Enum.Material.Basalt } } },
	{ id = "gold", name = "Gold", rarity = "Legendary", paint = {
		body = { Color = Color3.fromRGB(255, 200, 72), Material = Enum.Material.Foil },
		accent = { Color = Color3.fromRGB(214, 158, 44), Material = Enum.Material.Foil },
		detail = { Color = Color3.fromRGB(190, 140, 48), Material = Enum.Material.Foil } } },
}
local GUN_SKIN_BY_ID = {}
for _, s in ipairs(GUN_SKINS) do GUN_SKIN_BY_ID[s.id] = s end
local RARITY_COLOR = {
	Common = Color3.fromRGB(176, 195, 217), Uncommon = Color3.fromRGB(94, 152, 217), Rare = Color3.fromRGB(75, 105, 255),
	Epic = Color3.fromRGB(136, 71, 255), Mythic = Color3.fromRGB(211, 44, 230), Legendary = Color3.fromRGB(235, 75, 75),
}

local GUN_SKIN_FALLBACK = {
	hex = Color3.fromRGB(150, 162, 190), tiger = Color3.fromRGB(215, 135, 35), crimsonweb = Color3.fromRGB(135, 24, 34),
	casehardened = Color3.fromRGB(62, 92, 168), neon = Color3.fromRGB(40, 215, 240), asiimov = Color3.fromRGB(232, 232, 232),
	fade = Color3.fromRGB(230, 110, 170),
}
local function applyGunSkin(rv, skinId)
	if State.ChamsAPI then
		for _, it in ipairs(rv.items) do State.ChamsAPI.forget(it.mp) end
	end
	local skin = GUN_SKIN_BY_ID[skinId] or GUN_SKINS[1]
	local paintable = {}
	for _, it in ipairs(rv.items) do
		local d = it.def
		if d.bullet == 0 and not d.casing and d.tr < 1 then paintable[#paintable + 1] = it end
	end
	for _, it in ipairs(rv.items) do
		local d = it.def
		it.mp.Color = Color3.fromRGB(d.color[1], d.color[2], d.color[3])
		it.mp.Material = Enum.Material[d.mat]
		it.mp.Reflectance = d.refl
		if it.mp:IsA("MeshPart") then it.mp.TextureID = d.tex end
	end
	if skin.pattern then
		for _, it in ipairs(paintable) do
			it.mp.Material = Enum.Material.SmoothPlastic
			it.mp.Reflectance = 0
			if it.mp:IsA("MeshPart") then it.mp.TextureID = skin.pattern.image end
			it.mp.Color = it.mp:IsA("MeshPart") and (skin.pattern.tint or Color3.new(1, 1, 1)) or (GUN_SKIN_FALLBACK[skin.id] or it.mp.Color)
		end
	elseif skin.paint then
		local sorted = table.clone(paintable)
		local function vol(it) local s = it.mp.Size; return s.X * s.Y * s.Z end
		table.sort(sorted, function(a, b) return vol(a) > vol(b) end)
		local total = 0
		for _, it in ipairs(sorted) do total += vol(it) end
		local acc = 0
		for _, it in ipairs(sorted) do
			local f = (total > 0) and (acc / total) or 0
			local role = (f < 0.55 and "body") or (f < 0.85 and "accent") or "detail"
			local p = skin.paint[role]
			if it.mp:IsA("MeshPart") then it.mp.TextureID = "" end
			it.mp.Color = p.Color
			it.mp.Material = p.Material
			it.mp.Reflectance = 0
			acc += vol(it)
		end
	end
end

local GUNS = {
	Revolver = { name = "R8 Revolver", scale = PISTOL_SCALE, bind = BIND_PISTOL, muzzle = MUZZLE, sniper = false },
}

--==================== СОСТОЯНИЕ ЧЕНДЖЕРА ====================
local HttpService = game:GetService("HttpService")
local KNIFE_LIST = { "Karambit", "Butterfly", "M9" }
local S = {
	on = CFG.ENABLED,
	knife = CFG.START_KNIFE, skin = CFG.START_SKIN, gunSkin = CFG.START_GUN_SKIN, glove = 1, sleeve = CFG.SLEEVE_SIDE,
	active = nil, kind = nil, gun = nil, tool = nil, mine = false,
	action = "idle", t0 = 0, variant = 1, cut = 0, fired = {}, events = {},
	from = nil, fromStart = 0, fromDur = 0.1, last = nil,
	reloadTime = 2.3, hideOk = false, nextHeavy = false, pendingRedraw = false, suppressUntil = 0, shown = REV.MAG, lastShot = -100, ready = false,
}
if not table.find(KNIFE_LIST, S.knife) then S.knife = "Karambit" end
for i, g in ipairs(GLOVES) do if g.id == CFG.START_GLOVE then S.glove = i end end

local SETTINGS_FILE = "KnifeVM_changer.json"
local function saveSettings()
	if not (hasFn(writefile)) then return end
	pcall(function()
		writefile(SETTINGS_FILE, HttpService:JSONEncode({
			ver = 3, on = S.on, knife = S.knife, skin = S.skin, gunSkin = S.gunSkin, glove = GLOVES[S.glove].id, sleeve = S.sleeve,
			knifeVolume = CFG.KNIFE_VOLUME, shotSkip = CFG.SHOT_SOUND_SKIP, volume = CFG.VOLUME,
			rmb = CFG.RMB_MODE, shotMode = CFG.SHOT_SOUND_MODE,
		}))
	end)
end
local function loadSettings()
	if not (hasFn(isfile) and hasFn(readfile) and isfile(SETTINGS_FILE)) then return end
	pcall(function()
		local d = HttpService:JSONDecode(readfile(SETTINGS_FILE))
		if type(d) ~= "table" then return end
		if type(d.on) == "boolean" then S.on = d.on end
		if table.find(KNIFE_LIST, d.knife) then S.knife = d.knife end
		if table.find(SKIN_ORDER, d.skin) then S.skin = d.skin end
		if GUN_SKIN_BY_ID[d.gunSkin] then S.gunSkin = d.gunSkin end
		for i, g in ipairs(GLOVES) do if g.id == d.glove then S.glove = i end end
		if d.sleeve == "CT" or d.sleeve == "T" then S.sleeve = d.sleeve; CFG.SLEEVE_SIDE = d.sleeve end
		if type(d.knifeVolume) == "number" then CFG.KNIFE_VOLUME = d.knifeVolume end
		if d.ver == 3 and type(d.shotSkip) == "number" then CFG.SHOT_SOUND_SKIP = d.shotSkip end
		if type(d.volume) == "number" then CFG.VOLUME = d.volume end
		if d.ver == 3 and (d.rmb == "off" or d.rmb == "visual" or d.rmb == "real") then CFG.RMB_MODE = d.rmb end
		if d.ver == 3 and (d.shotMode == "custom" or d.shotMode == "game") then CFG.SHOT_SOUND_MODE = d.shotMode end
	end)
end
loadSettings()

local vmFolder = Instance.new("Folder"); vmFolder.Name = "ChangerViewmodel"
local fxFolder = Instance.new("Folder"); fxFolder.Name = "ChangerFX"; fxFolder.Parent = Workspace
local rig, knifeObj
local gunObjs = {}
local muzzleCF = nil
local VMC, KC, BC, Constants
local restoreArmsFn

local function clipKind()
	if S.kind == "Gun" then return S.gun end
	return knifeObj and knifeObj.kind or S.knife
end

--==================== СБОРКА АССЕТОВ ====================
local building = false
local function buildAll()
	if building then return end
	building = true
	task.spawn(function()
		for _ = 1, 6 do
			local did = false
			if not rig then rig = buildArms(); applyGlove(rig, GLOVES[S.glove]); did = true end
			if not gunObjs.Revolver then gunObjs.Revolver = buildRevolver(); applyGunSkin(gunObjs.Revolver, S.gunSkin); did = true end
			local k, sk = S.knife, S.skin
			if not (knifeObj and knifeObj.kind == k and knifeObj.skinId == sk) then
				local o = buildKnife(k, sk)
				o.skinId = sk
				local old = knifeObj
				knifeObj = o
				if old then old.folder:Destroy() end
				did = true
			end
			if not did then break end
		end
		S.ready = true
		building = false
	end)
end

--==================== АНИМАЦИИ ====================
local function clipKey()
	local a, k = S.action, clipKind()
	if GUNS[k] then
		local m = { draw = "draw", inspect = "inspect", shoot = "shoot", reload = "reload" }
		return m[a] or "idle"
	end
	if a == "inspect" then return (k == "Butterfly") and ("inspect" .. S.variant) or "inspect" end
	if a == "cut" then return "cut" .. S.cut end
	return a
end

local function events()
	local a, k = S.action, clipKind()
	if GUNS[k] then
		if k ~= "Revolver" then return {} end
		if a == "draw" then
			return { { 0, "equip_Revolver", 0.9 } }
		elseif a == "reload" then
			local f = S.reloadTime / 2.3
			return { { 0, "reload_Revolver", 0.9 }, { 0.45 * f, "!empty" }, { 1.23 * f, "!fill" } }
		end
		return {}
	end
	if a == "draw" then return { { 0, "equip_" .. k, 0.8 } }
	elseif a == "inspect" then return { { 0, "inspect_" .. k, 0.8 } }
	elseif a == "cut" or a == "heavy" then return { { 0.08, "knife_attack", 0.8 } } end
	return {}
end

local function magSize()
	local v = S.tool and Constants and S.tool:GetAttribute(Constants.MAGAZINE_SIZE_ATTRIBUTE)
	return math.clamp(tonumber(v) or REV.MAG, 1, 8)
end

local function startAction(a, arg)
	stopLong()
	local now = os.clock()
	S.from = S.last
	S.fromStart = now
	S.fromDur = ((a == "cut" or a == "heavy") and 0.08) or (a == "shoot" and 0.05) or 0.1
	S.action = a
	S.t0 = now
	S.fired = {}
	if a == "cut" or a == "heavy" then S.knifeAnimTick = now end
	if a == "inspect" and clipKind() == "Butterfly" then S.variant = math.random(1, 3) end
	if a == "cut" then S.cut = S.cut % 2 + 1 end
	if a == "reload" then S.reloadTime = math.max(tonumber(arg) or 2.3, 0.3) end
	S.events = events()
end

local function handleCmd(c)
	if c == "!empty" then S.shown = 0
	elseif c == "!fill" then S.shown = magSize() end
end

local function evalPose(kind, now)
	local gun = GUNS[kind] ~= nil
	local names = CLIPS[kind].names
	local idleClip = getClip(kind, "idle")
	if S.action ~= "idle" then
		local clip = getClip(kind, clipKey())
		local el = now - S.t0
		for i, e in ipairs(S.events or {}) do
			if not S.fired[i] and el >= e[1] then
				S.fired[i] = true
				if string.sub(e[2], 1, 1) == "!" then handleCmd(e[2]) else playSound(e[2], e[3]) end
			end
		end
		local dur = (gun and S.action == "reload") and S.reloadTime or clip.dur
		if el >= dur then S.action = "idle"; S.t0 = now end
	end
	local pose, hammerOverride
	local act = S.action
	if act == "idle" then
		pose = samplePose(idleClip, now, true)
	else
		local clip = getClip(kind, clipKey())
		local el = now - S.t0
		local ct = el
		if gun and act == "reload" then ct = el / S.reloadTime * clip.dur end
		pose = samplePose(clip, ct, false)
		if not gun then
			local w = (act == "inspect") and 0.16 or 0.1
			local k = math.clamp((el - (clip.dur - w)) / w, 0, 1)
			if k > 0 then pose = blend(pose, samplePose(idleClip, now, true), k * k * (3 - 2 * k), names) end
		elseif act == "shoot" and kind == "Revolver" and pose.v_weapon_hammer then
			local sp = samplePose(clip, math.min(el * 0.5, clip.dur), false)
			hammerOverride = pose.weapon_hand_r * sp.weapon_hand_r:ToObjectSpace(sp.v_weapon_hammer)
		end
	end
	if S.from and now - S.fromStart < S.fromDur then
		local k = (now - S.fromStart) / S.fromDur
		k = k * k * (3 - 2 * k)
		pose = gun and lerpPose(S.from, pose, k, names) or blend(S.from, pose, k, names)
	else
		S.from = nil
	end
	if hammerOverride then pose.v_weapon_hammer = hammerOverride end
	S.last = pose
	return pose
end

--==================== ЭФФЕКТ ВСПЫШКИ ====================
local function muzzleFlash()
	if not muzzleCF then return end
	local fl = Instance.new("Part")
	fl.Shape = Enum.PartType.Ball
	fl.Anchored = true; fl.CanCollide = false; fl.CanQuery = false; fl.CanTouch = false; fl.CastShadow = false
	fl.Material = Enum.Material.Neon; fl.Color = Color3.fromRGB(255, 190, 90)
	fl.Size = Vector3.new(0.3, 0.3, 0.3)
	fl.CFrame = muzzleCF * CFrame.new(0, 0, -0.1)
	fl.Parent = fxFolder
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 190, 110); light.Range = 12; light.Brightness = 4; light.Parent = fl
	Debris:AddItem(fl, 0.05)
end

--==================== ПЕРЕХВАТ ИГРОВЫХ МОДУЛЕЙ ====================
local Hooks = {}
local patched = {}
local isKnifeVMC = setmetatable({}, { __mode = "k" })
local knifeCtl = setmetatable({}, { __mode = "k" })
local function findKnifeCtl(vmc)
	local c = knifeCtl[vmc]
	if c then return c end
	if hasFn(getgc) then
		pcall(function()
			for _, v in ipairs(getgc(true)) do
				if type(v) == "table" and rawget(v, "viewModelController") == vmc and rawget(v, "tool") ~= nil then
					knifeCtl[vmc] = v
					c = v
					break
				end
			end
		end)
	end
	return c
end
local classCache = setmetatable({}, { __mode = "k" })
local muted = {}
local muteConn

local function lname(s) return string.lower(tostring(s)) end

local function anyPattern(n, list)
	for _, pat in ipairs(list) do
		if string.find(n, pat, 1, true) then return true end
	end
	return false
end

local function classify(vmc)
	local c = classCache[vmc]
	if c ~= nil then return c or nil end
	local tool = vmc.blaster
	local res = false
	if tool then
		local n = lname(tool.Name)
		if isKnifeVMC[vmc] then res = "Knife"
		elseif n == "desert eagle" or n == "deagle" then
			res = (GUNS[CFG.PISTOL_MODEL] ~= nil) and CFG.PISTOL_MODEL or false
		else
			for _, pat in ipairs(CFG.KNIFE_NAME_PATTERNS) do
				if string.find(n, pat, 1, true) then res = "Knife"; break end
			end
		end
	end
	classCache[vmc] = res
	return res or nil
end

local KEEP_SOUND = { "head", "hit", "kill", "confirm", "elimin", "impact", "stab", "damage" }
local function shouldKeep(snd, tool)
	local path = ""
	local p = snd
	while p and p ~= tool do path = path .. lname(p.Name) .. "/"; p = p.Parent end
	for _, k in ipairs(KEEP_SOUND) do
		if string.find(path, k, 1, true) then return true end
	end
	if CFG.SHOT_SOUND_MODE == "game" and S.gun == "Revolver" and string.find(path, "shoot", 1, true) then return true end
	return false
end
local function muteSound(snd, tool)
	if (snd:IsA("Sound") or snd:IsA("AudioPlayer")) and muted[snd] == nil and not shouldKeep(snd, tool) then
		muted[snd] = snd.Volume
		snd.Volume = 0
	end
end
local function muteTool(tool)
	if not CFG.MUTE_GAME_SOUNDS or not tool then return end
	for _, d in ipairs(tool:GetDescendants()) do muteSound(d, tool) end
	if muteConn then muteConn:Disconnect() end
	muteConn = tool.DescendantAdded:Connect(function(d) muteSound(d, tool) end)
end
local suppressConns = {}
local function stopSuppress()
	for _, c in ipairs(suppressConns) do pcall(function() c:Disconnect() end) end
	table.clear(suppressConns)
end
local function unmuteAll()
	stopSuppress()
	if muteConn then muteConn:Disconnect(); muteConn = nil end
	for snd, v in pairs(muted) do
		if snd.Parent then pcall(function() snd.Volume = v end) end
	end
	table.clear(muted)
end

-- Подавитель оригинального звука выстрела: игра использует и Sound, и новый AudioPlayer (AudioCompressor),
-- а звуки по маркерам анимации создаются уже во время выстрела. Поэтому, кроме глушения звуков в самом Tool,
-- в окне после выстрела глушатся любые НОВЫЕ звуки/AudioPlayer с «выстрельными» именами (в Workspace и SoundService).
local SHOT_STRICT = { "shoot", "shot", "deagle", "eagle", "pistol" }
local SHOT_BROAD = { "shoot", "shot", "fire", "bang", "blast", "deagle", "eagle", "pistol", "discharge", "gun" }
local function audioLike(i) return i:IsA("Sound") or i:IsA("AudioPlayer") end
local function audioPath(i)
	local p, n, c = i, "", 0
	while p and p ~= Workspace and p ~= game and c < 5 do n = n .. lname(p.Name) .. "/"; p = p.Parent; c += 1 end
	return n
end
local function matchPath(path, list)
	for _, k in ipairs(KEEP_SOUND) do
		if string.find(path, k, 1, true) then return false end
	end
	for _, k in ipairs(list) do
		if string.find(path, k, 1, true) then return true end
	end
	return false
end
local function suppressOne(i)
	if muted[i] ~= nil or activeSounds[i] then return end
	muted[i] = i.Volume
	pcall(function() i.Volume = 0 end)
	pcall(function() if i:IsA("Sound") then if i.IsPlaying then i:Stop() end else i:Stop() end end)
end
local function suppressActive()
	return S.on and S.gun == "Revolver" and CFG.SHOT_SOUND_MODE == "custom" and S.active ~= nil
end
local function startSuppress()
	stopSuppress()
	if not suppressActive() then return end
	-- постоянные (уже существующие) звуки/плееры с выстрельными именами
	local roots = { SoundService, LP.Character, S.active and S.active.model }
	for _, root in ipairs(roots) do
		if root then
			for _, d in ipairs(root:GetDescendants()) do
				if audioLike(d) and muted[d] == nil and matchPath(audioPath(d), SHOT_STRICT) then suppressOne(d) end
			end
		end
	end
	local function onAdded(i)
		if not suppressActive() then return end
		if os.clock() > (S.suppressUntil or 0) then return end
		if not audioLike(i) then return end
		local hit = matchPath(audioPath(i), SHOT_BROAD)
		if CFG.DEBUG_SOUNDS then log("новый звук в окне выстрела: " .. audioPath(i) .. (hit and "  -> заглушен" or "  -> оставлен")) end
		if hit then suppressOne(i) end
	end
	suppressConns[#suppressConns + 1] = Workspace.DescendantAdded:Connect(onAdded)
	suppressConns[#suppressConns + 1] = SoundService.DescendantAdded:Connect(onAdded)
end

-- Жёсткое скрытие оригинальных рук/оружия: Transparency + LocalTransparencyModifier на всех частях,
-- прозрачность Decal/Texture, отключение SurfaceGui/BillboardGui/Beam/Trail. Всё запоминается и возвращается при выключении.
local hideSaved = setmetatable({}, { __mode = "k" })
local hideRecs = {}
local function hideable(d)
	return d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") or d:IsA("SurfaceGui")
		or d:IsA("BillboardGui") or d:IsA("Beam") or d:IsA("Trail")
end
local function getRec(root, kind, vmc)
	local rec = hideRecs[root]
	if rec then return rec end
	rec = { list = {}, kind = kind, applied = false, vmc = vmc }
	for _, d in ipairs(root:GetDescendants()) do
		if hideable(d) then rec.list[#rec.list + 1] = d end
	end
	rec.conn = root.DescendantAdded:Connect(function(d)
		if hideable(d) then rec.list[#rec.list + 1] = d end
	end)
	hideRecs[root] = rec
	return rec
end
local function enforceRec(rec)
	rec.applied = true
	for _, d in ipairs(rec.list) do
		if d.Parent then
			local sv = hideSaved[d]
			if d:IsA("BasePart") then
				if not sv then hideSaved[d] = { T = d.Transparency, L = d.LocalTransparencyModifier } end
				if d.Transparency ~= 1 then d.Transparency = 1 end
				if d.LocalTransparencyModifier ~= 1 then d.LocalTransparencyModifier = 1 end
			elseif d:IsA("Decal") or d:IsA("Texture") then
				if not sv then hideSaved[d] = { T = d.Transparency } end
				if d.Transparency ~= 1 then d.Transparency = 1 end
			else
				if not sv then hideSaved[d] = { E = d.Enabled } end
				if d.Enabled then d.Enabled = false end
			end
		end
	end
end
local function restoreRec(rec)
	if not rec.applied then return end
	rec.applied = false
	for _, d in ipairs(rec.list) do
		local sv = hideSaved[d]
		if sv and d.Parent then
			if sv.T ~= nil then d.Transparency = sv.T end
			if sv.L ~= nil and rec.kind ~= "held" then
				local keep = rec.kind == "vm" and rec.vmc and rec.vmc._cachedViewModelVisible == false
				d.LocalTransparencyModifier = keep and 1 or sv.L
			end
			if sv.E ~= nil then d.Enabled = sv.E end
		end
		hideSaved[d] = nil
	end
end
local function dropRec(root)
	local rec = hideRecs[root]
	if not rec then return end
	restoreRec(rec)
	if rec.conn then rec.conn:Disconnect() end
	hideRecs[root] = nil
end
local function restoreAllHidden()
	local roots = {}
	for root in pairs(hideRecs) do roots[#roots + 1] = root end
	for _, root in ipairs(roots) do dropRec(root) end
end
local function heldPattern(n)
	n = lname(n)
	return n == "item" or string.find(n, "blaster", 1, true) or string.find(n, "knife", 1, true)
		or string.find(n, "weapon", 1, true) or string.find(n, "gun", 1, true)
end
-- vmc.model (вьюмодел игры) скрывается всегда, пока работает чейнджер; предметы в руках персонажа: только от 1-го лица
local function hideGameVisuals(vmc, fp)
	State.CustomVMModel = vmc.model
	if vmc.model and vmc.model.Parent then enforceRec(getRec(vmc.model, "vm", vmc)) end
	local char = LP.Character
	local wanted = {}
	if fp and char then
		for _, c in ipairs(char:GetChildren()) do
			if c:IsA("Tool") or (c:IsA("Model") and heldPattern(c.Name)) then wanted[c] = true end
		end
	end
	for root in pairs(wanted) do enforceRec(getRec(root, "held")) end
	local drop = {}
	for root, rec in pairs(hideRecs) do
		if rec.kind == "held" and not wanted[root] then drop[#drop + 1] = root end
	end
	for _, root in ipairs(drop) do dropRec(root) end
end

local function deactivate()
	State.CustomVMModel = nil
	S.active, S.kind, S.gun, S.tool, S.mine = nil, nil, nil, nil, false
	S.action = "idle"; S.from = nil; S.last = nil
	stopLong()
	unmuteAll()
	restoreAllHidden()
	S.hideOk = false
	if restoreArmsFn then restoreArmsFn() end
	vmFolder.Parent = nil
end

local function activate(vmc, withDraw)
	if S.active == vmc then return end
	local kind = classify(vmc)
	if S.active then deactivate() end
	if not kind then return end
	S.active, S.tool = vmc, vmc.blaster
	if kind == "Knife" then S.kind, S.gun = "Knife", nil else S.kind, S.gun = "Gun", kind end
	S.from = nil; S.last = nil; S.action = "idle"
	S.shown = (Constants and tonumber(S.tool:GetAttribute(Constants.AMMO_ATTRIBUTE))) or magSize()
	-- звук глушим/подменяем только у ножей и револьвера (для AWP/Scout звуки игры остаются)
	if S.kind == "Knife" or S.gun == "Revolver" then
		muteTool(S.tool)
		startSuppress()
	end
	buildAll()
	if withDraw or S.pendingRedraw then S.pendingRedraw = false; startAction("draw") end
end

local function isMine(vmc) return S.on and S.active ~= nil and S.active == vmc end

local function patch(tbl, name, make)
	if type(tbl) ~= "table" then return end
	local orig = tbl[name]
	if type(orig) ~= "function" then wrn("в игровом модуле нет метода: " .. name); return end
	pcall(function() if hasFn(setreadonly) then setreadonly(tbl, false) end end)
	local ok = pcall(function() tbl[name] = make(orig) end)
	if ok then patched[#patched + 1] = { tbl, name, orig } else wrn("не удалось перехватить метод: " .. name) end
end

local function installHooks()
	local rsB = ReplicatedStorage:WaitForChild("Blaster", 15)
	local scripts = rsB and rsB:WaitForChild("Scripts", 15)
	if not scripts then wrn("не найден ReplicatedStorage.Blaster.Scripts: это не та игра"); return false end
	local function req(name)
		local inst = scripts:FindFirstChild(name)
		if not inst then return nil end
		local ok, m = pcall(require, inst)
		return ok and m or nil
	end
	VMC, KC, BC = req("ViewModelController"), req("KnifeController"), req("BlasterController")
	local okC, c = pcall(require, rsB:WaitForChild("Constants", 5))
	Constants = okC and c or nil
	if not VMC then wrn("ViewModelController не загрузился через require"); return false end

	patch(VMC, "enable", function(orig) return function(self, ...)
		local r = orig(self, ...)
		if r and S.on and not self.spectatorMode then activate(self, true) end
		return r
	end end)
	patch(VMC, "disable", function(orig) return function(self, ...)
		if S.active == self then deactivate() end
		return orig(self, ...)
	end end)
	patch(VMC, "destroy", function(orig) return function(self, ...)
		if S.active == self then deactivate() end
		return orig(self, ...)
	end end)
	patch(VMC, "update", function(orig) return function(self, ...)
		local r = orig(self, ...)
		if S.on and S.active == nil and self.enabled and not self.spectatorMode then activate(self, false) end
		-- как в чамс-хуке: сразу после обновления игры снова скрываем её вьюмодел (в том же кадре, до отрисовки)
		if S.hideOk and S.active == self and self.model and self.model.Parent then enforceRec(getRec(self.model, "vm", self)) end
		return r
	end end)
	patch(VMC, "playShootAnimation", function(orig) return function(self, ...)
		local r = orig(self, ...)
		if isMine(self) and S.kind == "Gun" then
			S.lastShot = os.clock()
			if S.gun == "Revolver" then
				S.shown = math.max(0, S.shown - 1)
				S.suppressUntil = os.clock() + 0.8
			end
			if not Config.NoShootAnim then startAction("shoot") end
			if S.gun == "Revolver" and CFG.SHOT_SOUND_MODE == "custom" then playSound("shoot_Revolver", 1, CFG.SHOT_SOUND_SKIP) end
		end
		return r
	end end)
	patch(VMC, "playReloadAnimation", function(orig) return function(self, dur, ...)
		local r = orig(self, dur, ...)
		if isMine(self) and S.kind == "Gun" then startAction("reload", dur) end
		return r
	end end)
	patch(VMC, "playInspectAnimation", function(orig) return function(self, ...)
		local r = orig(self, ...)
		if isMine(self) then startAction("inspect") end
		return r
	end end)
	patch(VMC, "stopInspectAnimation", function(orig) return function(self, ...)
		local r = orig(self, ...)
		if isMine(self) and S.action == "inspect" then
			stopLong()
			S.from = S.last; S.fromStart = os.clock(); S.fromDur = 0.1
			S.action = "idle"; S.t0 = os.clock()
		end
		return r
	end end)
	patch(VMC, "playKnifeHitAnimation", function(orig) return function(self, ...)
		local r = orig(self, ...)
		if isMine(self) and S.kind == "Knife" then
			if os.clock() - (S.attackFbTick or -1) < 0.3 then return r end -- анимацию уже запустил хук attack
			local heavy = S.nextHeavy
			S.nextHeavy = false
			startAction(heavy and "heavy" or "cut")
		end
		return r
	end end)
	patch(VMC, "getMuzzlePosition", function(orig) return function(self, ...)
		if isMine(self) and S.mine and S.kind == "Gun" and muzzleCF then return muzzleCF.Position end
		return orig(self, ...)
	end end)
	patch(VMC, "playMuzzleEffects", function(orig) return function(self, ...)
		if isMine(self) and S.mine and S.kind == "Gun" then muzzleFlash(); return end
		return orig(self, ...)
	end end)
	if KC then
		patch(KC, "new", function(orig) return function(...)
			local o = orig(...)
			if type(o) == "table" and o.viewModelController then
				isKnifeVMC[o.viewModelController] = true
				knifeCtl[o.viewModelController] = o
			end
			return o
		end end)
		patch(KC, "equip", function(orig) return function(self, ...)
			if type(self) == "table" and self.viewModelController then
				isKnifeVMC[self.viewModelController] = true
				knifeCtl[self.viewModelController] = self
			end
			return orig(self, ...)
		end end)
		patch(KC, "attack", function(orig) return function(self, ...)
			local tbl = type(self) == "table"
			local before = tbl and self.lastAttackTime
			local r = orig(self, ...)
			if tbl and self.viewModelController and isMine(self.viewModelController) and S.kind == "Knife" then
				if os.clock() - (S.knifeAnimTick or -1) > 0.05 and self.lastAttackTime ~= before then
					local heavy = S.nextHeavy
					S.nextHeavy = false
					S.attackFbTick = os.clock()
					startAction(heavy and "heavy" or "cut")
				end
			end
			return r
		end end)
	end
	if BC then
		for _, nm in ipairs({ "playLocalShootSound", "playLocalTakeOutSound", "playLocalReloadSound" }) do
			patch(BC, nm, function(orig) return function(self, ...)
				if S.on and S.active and S.active == self.viewModelController and S.gun == "Revolver" then
					if not (nm == "playLocalShootSound" and CFG.SHOT_SOUND_MODE == "game") then return end
				end
				return orig(self, ...)
			end end)
		end
	end
	return true
end

--==================== SWAY / РЕНДЕР ====================
local sway, swayVel = Vector2.zero, Vector2.zero
local lastCamCF
local bobT, bobAmp = 0, 0
local ARM_NAMES = { "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperArm", "LeftLowerArm", "LeftHand", "Right Arm", "Left Arm" }
local idleRef = {}
local armsHidden = false
local function restoreCharArms()
	if not armsHidden then return end
	armsHidden = false
	local char = LP.Character
	if char then
		for _, n in ipairs(ARM_NAMES) do
			local p = char:FindFirstChild(n)
			if p and p:IsA("BasePart") then p.LocalTransparencyModifier = 0 end
		end
	end
end
local function getIdleRef(kind)
	if not idleRef[kind] then idleRef[kind] = getClip(kind, "idle").frames[1].bones end
	return idleRef[kind]
end
restoreArmsFn = restoreCharArms
local function isFirstPerson(cam)
	if LP.CameraMode == Enum.CameraMode.LockFirstPerson then return true end
	return (cam.Focus.Position - cam.CFrame.Position).Magnitude < 1.5
end

-- чамсы основного скрипта (материал / цвет / прозрачность / хайлайт) + глянцевый мир на своих деталях
function Hooks.fpChams(obj)
	local api = State.ChamsAPI
	if not api then return end
	if rig then
		for _, p in ipairs(rig.parts) do api.applyPart(p.mp, true) end
		if rig.fallback then for _, p in pairs(rig.fallback) do api.applyPart(p, true) end end
	end
	for _, it in ipairs(obj.items) do
		local d = it.def
		-- пули/гильзы барабана прячутся самим чейнджером: чамсы их не трогают
		if not ((d.bullet or 0) > 0 or d.casing) then api.applyPart(it.mp, false) end
	end
end

local function step(dt)
	dt = math.min(dt, 0.1)
	local cam = Workspace.CurrentCamera
	local vmc = S.active
	local obj = nil
	if S.kind == "Gun" then obj = gunObjs[S.gun] elseif S.kind == "Knife" then obj = knifeObj end
	local usable = S.on and vmc and cam and S.ready and rig and obj and #obj.items > 0 and (vmc.enabled == true)
	if usable then
		local kind = clipKind()
		local pose = evalPose(kind, os.clock())
		-- когда игра сама скрывает свой вьюмодел (например, прицел снайперки), свой тоже не рисуем
		local fp = (not isThirdPersonEffective()) and isFirstPerson(cam) and not (vmc._cachedViewModelVisible == false)
		if fp then
			Hooks.fpChams(obj)
			local camCF = cam.CFrame
			if lastCamCF then
				local rx, ry = lastCamCF:ToObjectSpace(camCF):ToOrientation()
				swayVel += Vector2.new(-ry, rx) * 30
			end
			lastCamCF = camCF
			swayVel += (-sway * 120 - swayVel * 14) * dt
			sway += swayVel * dt
			sway = Vector2.new(math.clamp(sway.X, -0.25, 0.25), math.clamp(sway.Y, -0.25, 0.25))
			local char = LP.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local vel = hrp and hrp.AssemblyLinearVelocity or Vector3.zero
			local hs = Vector3.new(vel.X, 0, vel.Z).Magnitude
			bobAmp += (math.clamp(hs / 16, 0, 1) - bobAmp) * math.min(dt * 8, 1)
			bobT += dt * (5 + hs * 0.35)
			local bob = CFrame.new(math.cos(bobT) * 0.03 * bobAmp, -math.abs(math.sin(bobT)) * 0.04 * bobAmp, 0)
			local air = CFrame.new(0, math.clamp(-vel.Y * 0.003, -0.06, 0.06), 0)
			local swayCF = CFrame.new(sway.X * 0.4, sway.Y * 0.4, 0) * CFrame.Angles(sway.Y * 0.4, sway.X * 0.4, sway.X * 0.25)
			local eye = camCF * swayCF * bob * air

			local gcfg = GUNS[kind]
			local idle0 = getIdleRef(kind)
			local base
				base = nvBase(eye, idle0.hand_r.Position, pose.hand_r.Position)
				if kind ~= "Butterfly" then base = nvGuard(eye, base, pose.weapon_hand_r, gcfg ~= nil) end
			-- прицеливание / спринт / слайд из состояния игрового ViewModelController
			local aim = (vmc.canAim and tonumber(vmc.aimProgress)) or 0
			local spr = tonumber(vmc.sprintProgress) or 0
			local sld = tonumber(vmc.slideProgress) or 0
			if aim ~= 0 then base = base * CFrame.new(-0.55 * aim, 0.3 * aim, 0.25 * aim) end
			if spr ~= 0 then base = base * CFrame.new(0.12 * spr, -0.18 * spr, 0.12 * spr) * CFrame.Angles(math.rad(-12 * spr), math.rad(18 * spr), 0) end
			if sld ~= 0 then base = base * CFrame.new(0.1 * sld, -0.25 * sld, 0.1 * sld) * CFrame.Angles(math.rad(-15 * sld), 0, 0) end
			-- смещение вьюмодели из основного скрипта (Viewmodel Offset) действует и на свои модели
			if Config.VMOffsetEnabled then
				local offCF = CFrame.new((Config.VMOffsetX or 0) / 10, (Config.VMOffsetY or 0) / 10, (Config.VMOffsetZ or 0) / 10) * CFrame.Angles(0, 0, math.rad(Config.VMOffsetRoll or 0))
				base = camCF * offCF * camCF:Inverse() * base
			end

			local W = {}
			for n, c in pairs(pose) do W[n] = base * c end
			local tw = applyArms(rig, base, W)
			if gcfg then
				local handleCF = base * pose.weapon_hand_r * gcfg.bind
				local handRec = rig.first.hand_r
				if tw and handRec and tw[handRec] then
					handleCF = tw[handRec] * (base * pose.hand_r):Inverse() * handleCF
				end
				if kind == "Revolver" then
					-- патроны в барабане: синхронизация с серверным атрибутом, пока не идёт стрельба/перезарядка
					if S.action == "idle" and os.clock() - S.lastShot > 1.2 and Constants then
						local a2 = tonumber(S.tool:GetAttribute(Constants.AMMO_ATTRIBUTE))
						if a2 then S.shown = math.clamp(a2, 0, 8) end
					end
					placeRevolver(obj, handleCF, pose, idle0, S.shown)
				end
				muzzleCF = handleCF * CFrame.new(gcfg.muzzle * gcfg.scale)
			else
				placeKnife(knifeObj, base * pose.weapon_hand_r, pose)
			end

			if vmFolder.Parent ~= cam then vmFolder.Parent = cam end
			for _, go in pairs(gunObjs) do
				local want = (go == obj) and vmFolder or nil
				if go.folder.Parent ~= want then go.folder.Parent = want end
			end
			if knifeObj and knifeObj.folder.Parent ~= ((obj == knifeObj) and vmFolder or nil) then knifeObj.folder.Parent = (obj == knifeObj) and vmFolder or nil end
			if rig.folder.Parent ~= vmFolder then rig.folder.Parent = vmFolder end
			S.mine = true
			S.hideOk = true
			hideGameVisuals(vmc, true)
			local char2 = LP.Character
			if char2 then
				armsHidden = true
				for _, n in ipairs(ARM_NAMES) do
					local p = char2:FindFirstChild(n)
					if p and p:IsA("BasePart") then p.LocalTransparencyModifier = 1 end
				end
			end
			return
		end
		lastCamCF = nil
	end
	-- не рисуем свой вьюмодел
	S.mine = false
	if vmFolder.Parent then vmFolder.Parent = nil end
	restoreCharArms()
	S.hideOk = usable and true or false
	if usable then hideGameVisuals(vmc, false) else restoreAllHidden() end
end

--==================== УДАРЫ НОЖОМ (ЛКМ / ПКМ) ====================
function Hooks.rebuildKnife(draw)
	buildAll()
	if draw and S.active and S.kind == "Knife" then
		task.spawn(function()
			local t0 = os.clock()
			while (not knifeObj or knifeObj.kind ~= S.knife or knifeObj.skinId ~= S.skin) and os.clock() - t0 < 15 do task.wait(0.1) end
			if S.active and S.kind == "Knife" then startAction("draw") end
		end)
	end
end

-- Настоящий удар через контроллер ножа игры. Возвращает "ok" / "blocked" (кулдаун) / "noctl" (контроллер не найден).
function Hooks.knifeAttack(heavy)
	local vmc = S.active
	if not vmc then return "noctl" end
	local ctl = findKnifeCtl(vmc)
	if not ctl then
		local c = State.ActiveKnifeController
		if type(c) == "table" and c.viewModelController == vmc then ctl = c end
	end
	if not (ctl and ctl.attack) then return "noctl" end
	if ctl.attacking == true then return "blocked" end
	local ok, can = pcall(function() return ctl.canAttack == nil or ctl:canAttack() end)
	if ok and can == false then return "blocked" end
	S.nextHeavy = heavy
	pcall(function() ctl:attack() end)
	task.delay(0.15, function() S.nextHeavy = false end)
	return "ok"
end

connect(UIS.InputBegan, function(input, gp)
	local t = input.UserInputType
	if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.MouseButton2 then return end
	if not (S.on and S.active and S.kind == "Knife" and S.ready) then return end
	-- клик «съеден» интерфейсом: считаем его ударом только когда мышь захвачена камерой (в меню курсор свободен)
	if gp and UIS.MouseBehavior ~= Enum.MouseBehavior.LockCenter then return end
	if UIS:GetFocusedTextBox() then return end
	if t == Enum.UserInputType.MouseButton1 then
		-- ЛКМ: если игра сама не начала удар (клик потерян) — бьём через контроллер ножа
		local t0 = os.clock()
		task.delay(0.07, function()
			if (S.knifeAnimTick or 0) >= t0 then return end
			if not (S.on and S.active and S.kind == "Knife") then return end
			Hooks.knifeAttack(false)
		end)
		return
	end
	-- ПКМ: сильный удар
	if CFG.RMB_MODE == "off" then return end
	if CFG.RMB_MODE == "real" then
		local res = Hooks.knifeAttack(true)
		if res ~= "noctl" then return end
	end
	local now = os.clock()
	if S.action == "draw" or ((S.action == "cut" or S.action == "heavy") and now - S.t0 < 0.55) then return end
	startAction("heavy")
end)

--==================== API ДЛЯ ОСНОВНОГО GUI (вкладка Skins) ====================
do
	local knifeNames, skinNames, gunSkinNames, gloveNames = {}, {}, {}, {}
	for _, id in ipairs(KNIFE_LIST) do knifeNames[#knifeNames + 1] = KNIFE_NAMES[id] end
	for _, id in ipairs(SKIN_ORDER) do skinNames[#skinNames + 1] = SKIN_NAMES[id] end
	for _, gs in ipairs(GUN_SKINS) do gunSkinNames[#gunSkinNames + 1] = gs.name end
	for _, g in ipairs(GLOVES) do gloveNames[#gloveNames + 1] = g.name end
	local function idByName(map, order, name)
		for _, id in ipairs(order) do if map[id] == name then return id end end
	end
	State.Skins = {
		knifeNames = knifeNames, skinNames = skinNames, gunSkinNames = gunSkinNames, gloveNames = gloveNames,
		sleeveNames = { "CT", "T" },
		getOn = function() return S.on end,
		setOn = function(v)
			S.on = v and true or false
			if not S.on and S.active then deactivate() end
			saveSettings()
		end,
		getKnife = function() return KNIFE_NAMES[S.knife] end,
		setKnife = function(name)
			local id = idByName(KNIFE_NAMES, KNIFE_LIST, name)
			if id and id ~= S.knife then S.knife = id; Hooks.rebuildKnife(true); saveSettings() end
		end,
		getSkin = function() return SKIN_NAMES[S.skin] end,
		setSkin = function(name)
			local id = idByName(SKIN_NAMES, SKIN_ORDER, name)
			if id and id ~= S.skin then S.skin = id; Hooks.rebuildKnife(true); saveSettings() end
		end,
		getGunSkin = function()
			local gs = GUN_SKIN_BY_ID[S.gunSkin] or GUN_SKINS[1]
			return gs.name
		end,
		setGunSkin = function(name)
			for _, gs in ipairs(GUN_SKINS) do
				if gs.name == name then
					S.gunSkin = gs.id
					for _, go in pairs(gunObjs) do applyGunSkin(go, gs.id) end
					saveSettings()
					break
				end
			end
		end,
		getGlove = function() return GLOVES[S.glove].name end,
		setGlove = function(name)
			for i, g in ipairs(GLOVES) do
				if g.name == name then
					S.glove = i
					if rig then applyGlove(rig, g) end
					saveSettings()
					break
				end
			end
		end,
		getSleeve = function() return S.sleeve end,
		setSleeve = function(id)
			if id == "CT" or id == "T" then
				S.sleeve = id; CFG.SLEEVE_SIDE = id
				if rig then applyGlove(rig, GLOVES[S.glove]) end
				saveSettings()
		end
		end,
	}
end

--==================== СТАРТ / ОЧИСТКА ====================
local RS_NAME = "ModelChangerVM"
local hooksOk = installHooks()
if hooksOk then
	buildAll()
	RunService:BindToRenderStep(RS_NAME, Enum.RenderPriority.Last.Value + 10, step)
	log("Model Changer запущен: настройки во вкладке Skins основного меню. Если оружие уже в руках, оно подхватится само.")
else
	wrn("не удалось подключиться к модулям игры (см. Output)")
end

env[ENV_KEY] = function()
	pcall(function() RunService:UnbindFromRenderStep(RS_NAME) end)
	for i = #patched, 1, -1 do
		local p = patched[i]
		pcall(function() p[1][p[2]] = p[3] end)
	end
	pcall(function() if S.active then deactivate() end end)
	pcall(unmuteAll)
	pcall(restoreAllHidden)
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	for s in pairs(activeSounds) do pcall(function() s:Destroy() end) end
	pcall(function() State.CustomVMModel = nil end)
	pcall(function() vmFolder:Destroy() end)
	pcall(function() fxFolder:Destroy() end)
	pcall(restoreCharArms)
	env[ENV_KEY] = nil
end
end)

;(function()
    local Blossom = loadstring(game:HttpGet("https://pastefy.app/wJTGs1Uz/raw"))()

    task.defer(function()
        for _, v in ipairs(S.Lighting:GetChildren()) do
            if v:IsA("BlurEffect") or v:IsA("DepthOfFieldEffect") then
                pcall(function() v:Destroy() end)
            end
        end
        if not Config.NebulaEnabled then
            S.Lighting.FogEnd = 100000
            S.Lighting.FogStart = 0
        end
    end)

    local vpSize = (CurrentCamera and CurrentCamera.ViewportSize.X > 100 and CurrentCamera.ViewportSize) or Vector2.new(1280, 720)
    local defaultWidth, defaultHeight
    if IsMobile then
        if vpSize.Y < 500 then
            defaultWidth = math.clamp(math.floor(vpSize.X * 0.78), 460, 540)
            defaultHeight = math.clamp(math.floor(vpSize.Y * 0.84), 310, 360)
        else
            defaultWidth = 600
            defaultHeight = 460
        end
    else
        defaultWidth = math.clamp(math.floor(vpSize.X * 0.85), 586, 660)
        defaultHeight = math.clamp(math.floor(vpSize.Y * 0.85), 466, 500)
    end

    local Window = Blossom.new({
        Title = "essnce",
        Script = "essnce.lua",
        Build = "deagle duels",
        Width = defaultWidth,
        Height = defaultHeight,
        AllowSmaller = IsMobile,
    })
    UI.Window = Window

    Window:Category("Combat")
    local CombatTab = Window:Tab({ Name = "Combat", Icon = "target" })
    local AntiAimTab = Window:Tab({ Name = "Anti-Aim", Icon = "wrench" })

    Window:Category("Hysteria")
    local HysteriaTab = Window:Tab({ Name = "Hysteria", Icon = "star" })

    Window:Category("Visuals")
    local VisualsTab = Window:Tab({ Name = "Visuals", Icon = "globe" })
    local WorldTab = Window:Tab({ Name = "World", Icon = "globe" })
    local ESPTab = Window:Tab({ Name = "ESP", Icon = "smile" })

    Window:Category("Skins")
    local SkinsTab = Window:Tab({ Name = "Skins", Icon = "star" })

    Window:Category("Player")
    local MiscTab = Window:Tab({ Name = "Misc", Icon = "bomb" })
    local MobileTab = Window:Tab({ Name = "Mobile", Icon = "robot" })
    local SettingsTab = Window:Tab({ Name = "Settings", Icon = "gear" })

    local function parseColor(v, fallback)
        if typeof(v) == "Color3" then
            return v
        elseif typeof(v) == "table" and v.R and v.G and v.B then
            return Color3.new(v.R, v.G, v.B)
        elseif typeof(v) == "string" then
            local ok, col = pcall(function() return Color3.fromHex(v) end)
            if ok and col then return col end
        end
        return fallback
    end

    local TrackedColorControls = {}

    local function createColorToggle(section, opts, boolField, colorField, extraFn)
        local function applyNewColor(c)
            local parsed = parseColor(c, nil)
            if parsed then
                Config[colorField] = parsed
                if extraFn then extraFn(Config[boolField], parsed) end
            end
        end

        local obj = section:Toggle({
            Name = opts.Name,
            Default = Config[boolField],
            Color = Config[colorField],
            Keybind = opts.Keybind,
            Callback = function(v, c)
                if typeof(v) == "Color3" then
                    applyNewColor(v)
                    return
                end
                if typeof(v) == "boolean" then
                    Config[boolField] = v
                end
                if c ~= nil then
                    applyNewColor(c)
                elseif extraFn then
                    extraFn(Config[boolField], Config[colorField])
                end
            end,
            ColorCallback = function(c) applyNewColor(c) end,
            OnColorChanged = function(c) applyNewColor(c) end,
        })

        if typeof(obj) == "table" then
            pcall(function()
                if typeof(obj.OnColorChanged) == "function" then obj:OnColorChanged(applyNewColor) end
                if typeof(obj.ColorPicker) == "table" and typeof(obj.ColorPicker.OnChanged) == "function" then
                    obj.ColorPicker:OnChanged(applyNewColor)
                end
            end)
            table.insert(TrackedColorControls, {
                Obj = obj, ColorField = colorField, BoolField = boolField, ExtraFn = extraFn,
            })
        end

        return obj
    end

    S.RunService.RenderStepped:Connect(function()
        for _, item in ipairs(TrackedColorControls) do
            local obj = item.Obj
            if typeof(obj) == "table" then
                local currentCol = obj.Color or (typeof(obj.ColorPicker) == "table" and (obj.ColorPicker.Value or obj.ColorPicker.Color))
                if typeof(currentCol) == "Color3" and currentCol ~= Config[item.ColorField] then
                    Config[item.ColorField] = currentCol
                    if item.ExtraFn then item.ExtraFn(Config[item.BoolField], currentCol) end
                end
            end
        end
    end)

    ;(function()
        local AimSection = CombatTab:Section({ Name = "Aim", Icon = "target", Side = 1 })
        AimSection:Toggle({ Name = "Silent Aim", Default = Config.SilentAim, Callback = function(v) Config.SilentAim = v end })
        AimSection:Toggle({ Name = "Auto Shoot", Default = Config.AutoShoot, Callback = function(v) Config.AutoShoot = v end })
        AimSection:Divider()
        AimSection:Toggle({ Name = "Wall Check", Default = Config.WallCheck, Callback = function(v) Config.WallCheck = v end })
        AimSection:Toggle({ Name = "Team Check", Default = Config.TeamCheck, Callback = function(v) Config.TeamCheck = v end })
        AimSection:Toggle({ Name = "Target NPCs", Default = Config.TargetNPCs, Callback = function(v) Config.TargetNPCs = v end })
        AimSection:Divider()
        AimSection:Slider({ Name = "Hit Chance", Min = 1, Max = 100, Default = Config.HitChance, Suffix = "%", Callback = function(v) Config.HitChance = v end })
        AimSection:Dropdown({
            Name = "Target Selection",
            Options = { "Closest Distance", "Closest to Crosshair", "Lowest Health", "Highest Health" },
            Default = Config.TargetSelection,
            Callback = function(v) local m = extractDropdownString(v); if m then Config.TargetSelection = m end end
        })
        AimSection:Dropdown({
            Name = "Hitscan",
            Options = { "Head", "Torso", "Arms", "Legs" },
            Default = Config.Hitscan,
            Multi = true,
            Callback = function(v) Config.Hitscan = extractMultiDropdown(v, Config.Hitscan) end
        })
        AimSection:Dropdown({
            Name = "Prefer",
            Options = { "Head", "Torso", "Arms", "Legs" },
            Default = Config.PreferPart,
            Callback = function(v) local p = extractDropdownString(v); if p then Config.PreferPart = p end end
        })

        local FOVCheckSection = CombatTab:Section({ Name = "FOV Checks", Icon = "bullet", Side = 1 })
        FOVCheckSection:Toggle({ Name = "FOV Limit", Default = Config.FOVEnabled, Callback = function(v) Config.FOVEnabled = v end })
        createColorToggle(FOVCheckSection, { Name = "Show FOV Circle" }, "ShowFOV", "FOVColor")
        FOVCheckSection:Toggle({ Name = "FOV Glow", Default = Config.FOVGlow, Callback = function(v) Config.FOVGlow = v end })
        FOVCheckSection:Slider({ Name = "FOV Size", Min = 20, Max = 800, Default = Config.FOVRadius, Suffix = "px", Callback = function(v) Config.FOVRadius = v end })

        local WeaponSection = CombatTab:Section({ Name = "Weapon Settings", Icon = "wrench", Side = 2 })
        WeaponSection:Toggle({ Name = "Instant Reload", Default = Config.InstantReload, Callback = function(v) Config.InstantReload = v; if State.ActiveController then applyWeaponMods(State.ActiveController) end end })
        WeaponSection:Toggle({ Name = "Rapid Fire (kick risky)", Default = Config.RapidFire, Callback = function(v) Config.RapidFire = v; if State.ActiveController then applyWeaponMods(State.ActiveController) end end })
        WeaponSection:Slider({ Name = "Rapid Fire ROF", Min = 300, Max = 6000, Default = Config.RapidFireROF, Callback = function(v) Config.RapidFireROF = v; if State.ActiveController then applyWeaponMods(State.ActiveController) end end })
        WeaponSection:Divider()
        WeaponSection:Toggle({ Name = "No Recoil", Default = Config.NoRecoil, Callback = function(v) Config.NoRecoil = v; if State.ActiveController then applyWeaponMods(State.ActiveController) end end })
        WeaponSection:Toggle({ Name = "No Spread", Default = Config.NoSpread, Callback = function(v) Config.NoSpread = v; if State.ActiveController then applyWeaponMods(State.ActiveController) end end })
        WeaponSection:Toggle({ Name = "No Camera Shake", Default = Config.NoCameraShake, Callback = function(v) Config.NoCameraShake = v end })
        WeaponSection:Toggle({ Name = "No Shoot Anim", Default = Config.NoShootAnim, Callback = function(v) Config.NoShootAnim = v end })
        WeaponSection:Divider()
        WeaponSection:Toggle({ Name = "Defensive DT", Default = Config.DefensiveDT, Callback = function(v) Config.DefensiveDT = v end })
        WeaponSection:Slider({ Name = "Defensive Distance", Min = 1, Max = 15, Default = Config.DefensiveDistance, Suffix = "st", Callback = function(v) Config.DefensiveDistance = v end })
        WeaponSection:Toggle({ Name = "Fast Knife (kick risky)", Default = Config.FastKnife, Callback = function(v) Config.FastKnife = v end })
    end)()

    ;(function()
        local AntiAimSection = AntiAimTab:Section({ Name = "Anti-Aim", Icon = "wrench", Description = "Desync & angles", Side = 1 })
        UI.antiAimToggleUI = AntiAimSection:Toggle({
            Name = "Enabled",
            Default = Config.AntiAimEnabled,
            Keybind = false,
            Callback = function(v)
                Config.AntiAimEnabled = v
                if MobileButtons.Sync then MobileButtons.Sync("AntiAim", v) end
            end
        })
        AntiAimSection:Divider()
        AntiAimSection:Dropdown({ Name = "Pitch", Options = { "None", "Down", "Up", "Random" }, Default = Config.Pitch, Callback = function(v) local p = extractDropdownString(v); if p then Config.Pitch = p end end })
        AntiAimSection:Slider({ Name = "Pitch Random Range", Min = 1, Max = 25, Default = Config.PitchRandomRange, Callback = function(v) Config.PitchRandomRange = v end })
        AntiAimSection:Slider({ Name = "Pitch Random Ticks", Min = 1, Max = 30, Default = Config.PitchRandomTicks, Callback = function(v) Config.PitchRandomTicks = v end })
        AntiAimSection:Divider()
        AntiAimSection:Dropdown({ Name = "Yaw", Options = { "None", "Backwards", "Backwards Jitter", "Random", "Spin", "Spin + Jitter" }, Default = Config.Yaw, Callback = function(v) local y = extractDropdownString(v); if y then Config.Yaw = y end end })
        AntiAimSection:Slider({ Name = "Yaw Jitter Range", Min = 5, Max = 180, Default = Config.YawJitterRange, Callback = function(v) Config.YawJitterRange = v end })
        AntiAimSection:Slider({ Name = "Yaw Jitter Ticks", Min = 1, Max = 30, Default = Config.YawJitterTicks, Callback = function(v) Config.YawJitterTicks = v end })
        AntiAimSection:Slider({ Name = "Yaw Random Ticks", Min = 1, Max = 30, Default = Config.YawRandomTicks, Callback = function(v) Config.YawRandomTicks = v end })
        AntiAimSection:Slider({ Name = "Yaw Spin Speed", Min = 1, Max = 50, Default = Config.YawSpinSpeed, Callback = function(v) Config.YawSpinSpeed = v end })
    end)()

    ;(function()
        local HysteriaAASection = HysteriaTab:Section({ Name = "Anti-Aim", Icon = "wrench", Side = 1 })
        HysteriaAASection:Toggle({ Name = "Defensive", Default = Config.HysteriaDefensive, Callback = function(v) Config.HysteriaDefensive = v end })
        HysteriaAASection:Toggle({ Name = "Only in Jump", Default = Config.HysteriaDefensiveOnlyJump, Callback = function(v) Config.HysteriaDefensiveOnlyJump = v end })
        HysteriaAASection:Divider()
        HysteriaAASection:Toggle({ Name = "Freestanding", Default = Config.HysteriaFreestanding, Callback = function(v) Config.HysteriaFreestanding = v end })
        HysteriaAASection:Divider()
        UI.manualLeftToggleUI = HysteriaAASection:Toggle({
            Name = "Manual Left",
            Default = Config.HysteriaManualLeft,
            Keybind = false,
            Callback = function(v)
                Config.HysteriaManualLeft = v
                if MobileButtons.Sync then MobileButtons.Sync("ManualL", v) end
                if v and Config.HysteriaManualRight then
                    Config.HysteriaManualRight = false
                    if UI.manualRightToggleUI then UI.manualRightToggleUI:Set(false, true) end
                    if MobileButtons.Sync then MobileButtons.Sync("ManualR", false) end
                end
            end
        })
        UI.manualRightToggleUI = HysteriaAASection:Toggle({
            Name = "Manual Right",
            Default = Config.HysteriaManualRight,
            Keybind = false,
            Callback = function(v)
                Config.HysteriaManualRight = v
                if MobileButtons.Sync then MobileButtons.Sync("ManualR", v) end
                if v and Config.HysteriaManualLeft then
                    Config.HysteriaManualLeft = false
                    if UI.manualLeftToggleUI then UI.manualLeftToggleUI:Set(false, true) end
                    if MobileButtons.Sync then MobileButtons.Sync("ManualL", false) end
                end
            end
        })

        local HysteriaWidgetsSection = HysteriaTab:Section({ Name = "Widgets", Icon = "globe", Side = 2 })
        HysteriaWidgetsSection:Toggle({ Name = "Watermark", Default = Config.WidgetWatermark, Callback = function(v) Config.WidgetWatermark = v end })
        HysteriaWidgetsSection:Toggle({ Name = "Butterfly & Status", Default = Config.WidgetButterfly, Callback = function(v) Config.WidgetButterfly = v end })
        HysteriaWidgetsSection:Toggle({ Name = "Hitlogs", Default = Config.WidgetHitlogs, Callback = function(v) Config.WidgetHitlogs = v end })
        HysteriaWidgetsSection:Toggle({ Name = "Slowed", Default = Config.WidgetSlowed, Callback = function(v) Config.WidgetSlowed = v end })
        HysteriaWidgetsSection:Toggle({ Name = "Manual Arrows", Default = Config.WidgetManualArrows, Callback = function(v) Config.WidgetManualArrows = v end })
    end)()

    ;(function()
        local TracerSection = VisualsTab:Section({ Name = "Tracers", Icon = "globe", Side = 1 })
        createColorToggle(TracerSection, { Name = "Bullet Tracers" }, "TracersEnabled", "TracerColor")
        TracerSection:Toggle({ Name = "Other Tracers", Default = Config.OtherTracers, Callback = function(v) Config.OtherTracers = v end })
        TracerSection:Dropdown({
            Name = "Tracer Texture",
            Options = { "Default", "Beam", "Lightning", "Heartrate", "Chain", "Glitch", "Swirl", "Dark Beam Lines", "Pulse", "Line", "Neyrone" },
            Default = Config.TracerTexture,
            Callback = function(v) local t = extractDropdownString(v); if t then Config.TracerTexture = t end end
        })
        TracerSection:Slider({ Name = "Tracer Lifetime", Min = 1, Max = 10, Default = Config.TracerLifetime, Suffix = "s", Callback = function(v) Config.TracerLifetime = v end })
        TracerSection:Slider({ Name = "Tracer Width", Min = 1, Max = 50, Default = math.round(Config.TracerWidth * 10), Callback = function(v) Config.TracerWidth = v / 10 end })
        TracerSection:Slider({ Name = "Tracer Transparency", Min = 0, Max = 100, Default = math.round(Config.TracerTransparency * 100), Suffix = "%", Callback = function(v) Config.TracerTransparency = v / 100 end })

        local KillEffectSection = VisualsTab:Section({ Name = "Kill Effect", Icon = "star", Side = 1 })
        createColorToggle(KillEffectSection, { Name = "Enable Kill Effect" }, "KillEffectEnabled", "KillEffectColor")
        KillEffectSection:Dropdown({
            Name = "Effect Type",
            Options = { "Lightning" },
            Default = Config.KillEffectType,
            Callback = function(v) local kt = extractDropdownString(v); if kt then Config.KillEffectType = kt end end
        })

        -- ===== Skins: свои модели ножей / револьвера / рук (Model Changer) =====
        local SK = State.Skins
        if SK then
            local ModelsSection = SkinsTab:Section({ Name = "Custom Models", Icon = "star", Side = 1 })
            ModelsSection:Toggle({ Name = "Enable Custom Models", Default = SK.getOn(), Callback = function(v) SK.setOn(v) end })

            local KnifeSection = SkinsTab:Section({ Name = "Knife", Icon = "star", Side = 1 })
            KnifeSection:Dropdown({ Name = "Knife Model", Options = SK.knifeNames, Default = SK.getKnife(), Callback = function(v) local n = extractDropdownString(v); if n then SK.setKnife(n) end end })
            KnifeSection:Dropdown({ Name = "Knife Skin", Options = SK.skinNames, Default = SK.getSkin(), Callback = function(v) local n = extractDropdownString(v); if n then SK.setSkin(n) end end })

            local RevolverSection = SkinsTab:Section({ Name = "Revolver", Icon = "star", Side = 2 })
            RevolverSection:Dropdown({ Name = "Revolver Skin", Options = SK.gunSkinNames, Default = SK.getGunSkin(), Callback = function(v) local n = extractDropdownString(v); if n then SK.setGunSkin(n) end end })

            local HandsSection = SkinsTab:Section({ Name = "Hands", Icon = "star", Side = 2 })
            HandsSection:Dropdown({ Name = "Gloves", Options = SK.gloveNames, Default = SK.getGlove(), Callback = function(v) local n = extractDropdownString(v); if n then SK.setGlove(n) end end })
            HandsSection:Dropdown({ Name = "Sleeves", Options = SK.sleeveNames, Default = SK.getSleeve(), Callback = function(v) local n = extractDropdownString(v); if n then SK.setSleeve(n) end end })
        end

        local VMSection = VisualsTab:Section({ Name = "Viewmodel Offset", Icon = "wrench", Side = 1 })
        VMSection:Toggle({ Name = "Enable Custom Viewmodel", Default = Config.VMOffsetEnabled, Callback = function(v) Config.VMOffsetEnabled = v end })
        VMSection:Slider({ Name = "X", Min = -30, Max = 30, Default = Config.VMOffsetX, Callback = function(v) Config.VMOffsetX = v end })
        VMSection:Slider({ Name = "Y", Min = -30, Max = 30, Default = Config.VMOffsetY, Callback = function(v) Config.VMOffsetY = v end })
        VMSection:Slider({ Name = "Z", Min = -30, Max = 30, Default = Config.VMOffsetZ, Callback = function(v) Config.VMOffsetZ = v end })
        VMSection:Slider({ Name = "Roll", Min = -180, Max = 180, Default = Config.VMOffsetRoll, Callback = function(v) Config.VMOffsetRoll = v end })

        local CrosshairSection = VisualsTab:Section({ Name = "Custom Crosshair", Icon = "target", Side = 1 })
        createColorToggle(CrosshairSection, { Name = "Custom Crosshair" }, "CXEnabled", "CXColor")
        createColorToggle(CrosshairSection, { Name = "Outline" }, "CXOutline", "CXOutlineColor")
        CrosshairSection:Slider({ Name = "Thickness", Min = 1, Max = 4, Default = Config.CXThick, Suffix = "px", Callback = function(v) Config.CXThick = v end })
        CrosshairSection:Slider({ Name = "Length", Min = 2, Max = 30, Default = Config.CXLen, Suffix = "px", Callback = function(v) Config.CXLen = v end })
        CrosshairSection:Slider({ Name = "Gap", Min = 0, Max = 30, Default = Config.CXGap, Suffix = "px", Callback = function(v) Config.CXGap = v end })
        CrosshairSection:Slider({ Name = "Rotation", Min = 0, Max = 100, Default = 0, Suffix = "%", Callback = function(v) Config.CXRot = v * 3.6 end })
        CrosshairSection:Dropdown({ Name = "Animation", Options = { "none", "expand", "spiral", "glitch", "ripple" }, Default = Config.CXAnim, Callback = function(v) local a = extractDropdownString(v); if a then Config.CXAnim = a end end })
        CrosshairSection:Slider({ Name = "Animation Speed", Min = 1, Max = 100, Default = math.round(Config.CXSpeed * 10), Callback = function(v) Config.CXSpeed = v / 10 end })
        CrosshairSection:Toggle({ Name = "Follow Target", Default = Config.CXFollow, Callback = function(v) Config.CXFollow = v end })
        CrosshairSection:Toggle({ Name = "Fade on Equip", Default = Config.CXFade, Callback = function(v) Config.CXFade = v end })
        CrosshairSection:Divider()
        createColorToggle(CrosshairSection, { Name = "Glow" }, "CXGlow", "CXGlowColor")
        CrosshairSection:Slider({ Name = "Glow Size", Min = 10, Max = 120, Default = Config.CXGlowSize, Suffix = "px", Callback = function(v) Config.CXGlowSize = v end })
        CrosshairSection:Slider({ Name = "Glow Alpha", Min = 5, Max = 100, Default = math.round(Config.CXGlowAlpha * 100), Suffix = "%", Callback = function(v) Config.CXGlowAlpha = v / 100 end })
        CrosshairSection:Toggle({ Name = "Glow Pulse", Default = Config.CXPulse, Callback = function(v) Config.CXPulse = v end })
        CrosshairSection:Divider()
        CrosshairSection:Toggle({ Name = "Spin Game Crosshair", Default = Config.CXSpinGame, Callback = function(v) Config.CXSpinGame = v end })
        CrosshairSection:Slider({ Name = "Spin Speed", Min = 1, Max = 100, Default = Config.CXSpinSpeed, Suffix = "%", Callback = function(v) Config.CXSpinSpeed = v end })
        CrosshairSection:Dropdown({ Name = "Spin Type", Options = { "ease", "constant" }, Default = Config.CXSpinType, Callback = function(v) local st = extractDropdownString(v); if st then Config.CXSpinType = st end end })

        local WeaponChamsSection = VisualsTab:Section({ Name = "Weapon Chams", Icon = "globe", Side = 2 })
        createColorToggle(WeaponChamsSection, { Name = "Enable Weapon Chams" }, "VMChamsWeaponEnabled", "VMChamsWeaponColor", function(_, c)
            if c then Config.VMChamsWeaponHighlightFill = c; Config.VMChamsWeaponHighlightOutline = c end
            updateAllVMChams()
        end)
        WeaponChamsSection:Dropdown({ Name = "Weapon Material", Options = { "ForceField", "Neon", "Glass", "SmoothPlastic", "Highlight" }, Default = Config.VMChamsWeaponMaterial, Callback = function(v) local mat = extractDropdownString(v); if mat then Config.VMChamsWeaponMaterial = mat; updateWeaponChamsVisibility(); updateAllVMChams() end end })
        WeaponChamsSection:Slider({ Name = "Weapon Transparency", Min = 0, Max = 100, Default = math.round(Config.VMChamsWeaponTrans * 100), Suffix = "%", Callback = function(v) Config.VMChamsWeaponTrans = v / 100; updateAllVMChams() end })
        UI.wepHlFillTransSlider = WeaponChamsSection:Slider({ Name = "Highlight Fill Transparency", Min = 0, Max = 100, Default = math.round(Config.VMChamsWeaponFillTrans * 100), Suffix = "%", Callback = function(v) Config.VMChamsWeaponFillTrans = v / 100; updateAllVMChams() end })
        UI.wepHlOutlineTransSlider = WeaponChamsSection:Slider({ Name = "Highlight Outline Transparency", Min = 0, Max = 100, Default = math.round(Config.VMChamsWeaponOutlineTrans * 100), Suffix = "%", Callback = function(v) Config.VMChamsWeaponOutlineTrans = v / 100; updateAllVMChams() end })

        local ArmChamsSection = VisualsTab:Section({ Name = "Arm Chams", Icon = "globe", Side = 2 })
        createColorToggle(ArmChamsSection, { Name = "Enable Arm Chams" }, "VMChamsArmsEnabled", "VMChamsArmsColor", function(_, c)
            if c then Config.VMChamsArmsHighlightFill = c; Config.VMChamsArmsHighlightOutline = c end
            updateAllVMChams()
        end)
        ArmChamsSection:Dropdown({ Name = "Arm Material", Options = { "ForceField", "Neon", "Glass", "SmoothPlastic", "Highlight" }, Default = Config.VMChamsArmsMaterial, Callback = function(v) local mat = extractDropdownString(v); if mat then Config.VMChamsArmsMaterial = mat; updateArmChamsVisibility(); updateAllVMChams() end end })
        ArmChamsSection:Slider({ Name = "Arm Transparency", Min = 0, Max = 100, Default = math.round(Config.VMChamsArmsTrans * 100), Suffix = "%", Callback = function(v) Config.VMChamsArmsTrans = v / 100; updateAllVMChams() end })
        UI.armHlFillTransSlider = ArmChamsSection:Slider({ Name = "Arm Highlight Fill Transparency", Min = 0, Max = 100, Default = math.round(Config.VMChamsArmsFillTrans * 100), Suffix = "%", Callback = function(v) Config.VMChamsArmsFillTrans = v / 100; updateAllVMChams() end })
        UI.armHlOutlineTransSlider = ArmChamsSection:Slider({ Name = "Arm Highlight Outline Transparency", Min = 0, Max = 100, Default = math.round(Config.VMChamsArmsOutlineTrans * 100), Suffix = "%", Callback = function(v) Config.VMChamsArmsOutlineTrans = v / 100; updateAllVMChams() end })

        local SelfChamsSection = VisualsTab:Section({ Name = "Self Chams", Icon = "globe", Side = 2 })
        createColorToggle(SelfChamsSection, { Name = "Enable Self Chams" }, "SelfChamsEnabled", "SelfChamsColor", function(_, c)
            if c then Config.SelfChamsHighlightFill = c; Config.SelfChamsHighlightOutline = c end
            updateSelfChams()
        end)
        SelfChamsSection:Dropdown({ Name = "Self Material", Options = { "ForceField", "Neon", "Glass", "SmoothPlastic", "Highlight" }, Default = Config.SelfChamsMaterial, Callback = function(v) local mat = extractDropdownString(v); if mat then Config.SelfChamsMaterial = mat; updateSelfChamsVisibility(); updateSelfChams() end end })
        SelfChamsSection:Slider({ Name = "Self Transparency", Min = 0, Max = 100, Default = math.round(Config.SelfChamsTrans * 100), Suffix = "%", Callback = function(v) Config.SelfChamsTrans = v / 100; updateSelfChams() end })
        UI.selfHlFillTransSlider = SelfChamsSection:Slider({ Name = "Highlight Fill Transparency", Min = 0, Max = 100, Default = math.round(Config.SelfChamsFillTrans * 100), Suffix = "%", Callback = function(v) Config.SelfChamsFillTrans = v / 100; updateSelfChams() end })
        UI.selfHlOutlineTransSlider = SelfChamsSection:Slider({ Name = "Highlight Outline Transparency", Min = 0, Max = 100, Default = math.round(Config.SelfChamsOutlineTrans * 100), Suffix = "%", Callback = function(v) Config.SelfChamsOutlineTrans = v / 100; updateSelfChams() end })

        task.defer(function()
            updateWeaponChamsVisibility()
            updateArmChamsVisibility()
            updateSelfChamsVisibility()
        end)
    end)()

    ;(function()
        local WorldSection = WorldTab:Section({ Name = "World", Icon = "globe", Side = 1 })
        createColorToggle(WorldSection, { Name = "Part 1 (Walls / Floors)" }, "WorldGroup1Enabled", "WorldGroup1Color", function() WorldVisuals.RefreshWorldColors() end)
        createColorToggle(WorldSection, { Name = "Part 2 (Props / Details)" }, "WorldGroup2Enabled", "WorldGroup2Color", function() WorldVisuals.RefreshWorldColors() end)
        WorldSection:Divider()
        createColorToggle(WorldSection, { Name = "Floating Particles" }, "ParticlesEnabled", "ParticlesColor", function() WorldVisuals.UpdateParticles() end)
        WorldSection:Slider({ Name = "Particle Size", Min = 2, Max = 50, Default = math.round(Config.ParticlesSize * 10), Callback = function(v) Config.ParticlesSize = v / 10; WorldVisuals.UpdateParticles() end })
        WorldSection:Slider({ Name = "Float Speed", Min = 5, Max = 150, Default = math.round(Config.ParticlesSpeed * 10), Callback = function(v) Config.ParticlesSpeed = v / 10; WorldVisuals.UpdateParticles() end })
        WorldSection:Slider({ Name = "Spawn Rate", Min = 5, Max = 100, Default = Config.ParticlesRate, Callback = function(v) Config.ParticlesRate = v; WorldVisuals.UpdateParticles() end })
        WorldSection:Slider({ Name = "Particle Transparency", Min = 0, Max = 100, Default = math.round(Config.ParticlesTransparency * 100), Suffix = "%", Callback = function(v) Config.ParticlesTransparency = v / 100; WorldVisuals.UpdateParticles() end })
        WorldSection:Slider({ Name = "Area Radius", Min = 20, Max = 150, Default = Config.ParticlesRadius, Callback = function(v) Config.ParticlesRadius = v; WorldVisuals.UpdateParticles() end })

        local WeatherSection = WorldTab:Section({ Name = "Weather", Icon = "globe", Side = 1 })
        createColorToggle(WeatherSection, { Name = "Rain" }, "RainEnabled", "RainColor")
        WeatherSection:Dropdown({ Name = "Rain Type", Options = { "rain", "light rain" }, Default = Config.RainType, Callback = function(v) local rt = extractDropdownString(v); if rt then Config.RainType = rt end end })
        WeatherSection:Slider({ Name = "Rain Rate", Min = 1, Max = 100, Default = Config.RainRate, Suffix = "%", Callback = function(v) Config.RainRate = v end })
        WeatherSection:Toggle({ Name = "Rain Sound", Default = Config.RainSound, Callback = function(v) Config.RainSound = v end })
        WeatherSection:Slider({ Name = "Rain Volume", Min = 0, Max = 200, Default = Config.RainVol, Suffix = "%", Callback = function(v) Config.RainVol = v end })
        WeatherSection:Divider()
        createColorToggle(WeatherSection, { Name = "Lightning" }, "LightningEnabled", "LightningColor")
        WeatherSection:Slider({ Name = "Min Delay", Min = 1, Max = 30, Default = Config.LightningMin, Suffix = "s", Callback = function(v) Config.LightningMin = v end })
        WeatherSection:Slider({ Name = "Max Delay", Min = 1, Max = 60, Default = Config.LightningMax, Suffix = "s", Callback = function(v) Config.LightningMax = v end })
        WeatherSection:Slider({ Name = "Distance", Min = 60, Max = 600, Default = Config.LightningDist, Suffix = "st", Callback = function(v) Config.LightningDist = v end })
        WeatherSection:Slider({ Name = "Thickness", Min = 3, Max = 30, Default = Config.LightningThick, Callback = function(v) Config.LightningThick = v end })
        WeatherSection:Toggle({ Name = "Branches", Default = Config.LightningBranches, Callback = function(v) Config.LightningBranches = v end })
        WeatherSection:Toggle({ Name = "Flash", Default = Config.LightningFlash, Callback = function(v) Config.LightningFlash = v end })
        WeatherSection:Toggle({ Name = "Lightning Sound", Default = Config.LightningSound, Callback = function(v) Config.LightningSound = v end })
        WeatherSection:Slider({ Name = "Lightning Volume", Min = 0, Max = 200, Default = Config.LightningVol, Suffix = "%", Callback = function(v) Config.LightningVol = v end })
        WeatherSection:Divider()
        WeatherSection:Toggle({ Name = "Smart Ambience", Default = Config.AmbienceEnabled, Callback = function(v) Config.AmbienceEnabled = v end })
        WeatherSection:Slider({ Name = "Ambience Muffle", Min = 0, Max = 100, Default = Config.AmbienceMuffle, Suffix = "%", Callback = function(v) Config.AmbienceMuffle = v end })

        local LightingSection = WorldTab:Section({ Name = "Lighting", Icon = "globe", Side = 2 })
        UI.skyboxToggleUI = LightingSection:Toggle({
            Name = "Enable Skybox",
            Default = Config.SkyboxEnabled,
            Callback = function(v)
                Config.SkyboxEnabled = v
                if v then WorldVisuals.ApplySkybox(Config.SkyboxCurrent) else WorldVisuals.RestoreSkybox() end
            end
        })
        LightingSection:Dropdown({
            Name = "Select Skybox",
            Options = WorldVisuals.SkyboxList,
            Default = Config.SkyboxCurrent,
            Callback = function(v)
                local sbName = extractDropdownString(v)
                if sbName then
                    Config.SkyboxCurrent = sbName
                    if not Config.SkyboxEnabled then
                        Config.SkyboxEnabled = true
                        syncToggleVisual(UI.skyboxToggleUI, true)
                    end
                    WorldVisuals.ApplySkybox(Config.SkyboxCurrent)
                end
            end
        })
        LightingSection:Divider()
        LightingSection:Toggle({ Name = "Full Bright", Default = Config.FullBrightEnabled, Callback = function(v) Config.FullBrightEnabled = v; if not v then WorldVisuals.RestoreLighting() end end })
        LightingSection:Toggle({ Name = "Glossy World", Default = Config.GlossyWorldEnabled, Callback = function(v) Config.GlossyWorldEnabled = v; WorldVisuals.UpdateGlossyWorld() end })
        LightingSection:Slider({ Name = "Glossiness", Min = 5, Max = 100, Default = Config.GlossyIntensity, Suffix = "%", Callback = function(v) Config.GlossyIntensity = v; if Config.GlossyWorldEnabled then WorldVisuals.UpdateGlossyWorld() end end })
        LightingSection:Divider()
        createColorToggle(LightingSection, { Name = "World Color / Ancient" }, "WorldColorEnabled", "WorldTintColor", function() WorldVisuals.UpdateColorCorrection() end)
        LightingSection:Slider({ Name = "Brightness", Min = -100, Max = 100, Default = math.round(Config.WorldBrightness * 100), Callback = function(v) Config.WorldBrightness = v / 100; WorldVisuals.UpdateColorCorrection() end })
        LightingSection:Slider({ Name = "Contrast", Min = -100, Max = 100, Default = math.round(Config.WorldContrast * 100), Callback = function(v) Config.WorldContrast = v / 100; WorldVisuals.UpdateColorCorrection() end })
        LightingSection:Slider({ Name = "Saturation", Min = -100, Max = 100, Default = math.round(Config.WorldSaturation * 100), Callback = function(v) Config.WorldSaturation = v / 100; WorldVisuals.UpdateColorCorrection() end })
        LightingSection:Divider()
        LightingSection:Toggle({ Name = "Enable Bloom", Default = Config.BloomEnabled, Callback = function(v) Config.BloomEnabled = v; WorldVisuals.UpdateBloom() end })
        LightingSection:Slider({ Name = "Glow Intensity", Min = 0, Max = 500, Default = math.round(Config.BloomIntensity * 100), Callback = function(v) Config.BloomIntensity = v / 100; WorldVisuals.UpdateBloom() end })
        LightingSection:Slider({ Name = "Glow Size", Min = 0, Max = 56, Default = Config.BloomSize, Callback = function(v) Config.BloomSize = v; WorldVisuals.UpdateBloom() end })
        LightingSection:Slider({ Name = "Glow Threshold", Min = 50, Max = 250, Default = math.round(Config.BloomThreshold * 100), Callback = function(v) Config.BloomThreshold = v / 100; WorldVisuals.UpdateBloom() end })
        LightingSection:Divider()
        createColorToggle(LightingSection, { Name = "Atmosphere" }, "AtmosphereEnabled", "AtmosphereColor", function() WorldVisuals.UpdateAtmosphere() end)
        LightingSection:Slider({ Name = "Haze", Min = 0, Max = 100, Default = math.round(Config.AtmosphereHaze * 10), Callback = function(v) Config.AtmosphereHaze = v / 10; WorldVisuals.UpdateAtmosphere() end })
        LightingSection:Slider({ Name = "Glare", Min = 0, Max = 100, Default = math.round(Config.AtmosphereGlare * 10), Callback = function(v) Config.AtmosphereGlare = v / 10; WorldVisuals.UpdateAtmosphere() end })
        LightingSection:Slider({ Name = "Offset", Min = 0, Max = 100, Default = math.round(Config.AtmosphereOffset * 100), Callback = function(v) Config.AtmosphereOffset = v / 100; WorldVisuals.UpdateAtmosphere() end })
        LightingSection:Slider({ Name = "Density", Min = 0, Max = 100, Default = math.round(Config.AtmosphereDensity * 100), Callback = function(v) Config.AtmosphereDensity = v / 100; WorldVisuals.UpdateAtmosphere() end })
        LightingSection:Divider()
        createColorToggle(LightingSection, { Name = "Nebula Theme" }, "NebulaEnabled", "NebulaColor", function(enabled)
            if enabled then WorldVisuals.EnableNebula(); WorldVisuals.UpdateNebulaColor() else WorldVisuals.DisableNebula() end
        end)
    end)()

    ;(function()
        local BoxSection = ESPTab:Section({ Name = "Box & Visuals", Icon = "smile", Side = 1 })
        createColorToggle(BoxSection, { Name = "Box" }, "ESPBoxEnabled", "ESPBoxColor")
        createColorToggle(BoxSection, { Name = "Box Outline" }, "ESPOutlineEnabled", "ESPOutlineColor")
        createColorToggle(BoxSection, { Name = "Skeleton" }, "ESPSkeletonEnabled", "ESPSkeletonColor")
        createColorToggle(BoxSection, { Name = "Glow Chams" }, "ESPGlowChamsEnabled", "ESPGlowChamsColor", function(enabled, col)
            if GlowChamsSystem.SetEnabled then
                GlowChamsSystem.SetEnabled(enabled)
            end
            if col and GlowChamsSystem.UpdateColor then
                GlowChamsSystem.UpdateColor(col)
            end
        end)
        BoxSection:Toggle({ Name = "Team Check", Default = Config.ESPTeamCheck, Callback = function(v) Config.ESPTeamCheck = v; if GlowChamsSystem.SetEnabled then GlowChamsSystem.SetEnabled(Config.ESPGlowChamsEnabled) end end })

        local GlowSection = ESPTab:Section({ Name = "ESP Glow", Icon = "globe", Side = 1 })
        GlowSection:Toggle({ Name = "Glow Health Bar", Default = Config.ESPGlowHealth, Callback = function(v) Config.ESPGlowHealth = v end })
        GlowSection:Toggle({ Name = "Glow Ammo Bar", Default = Config.ESPGlowAmmo, Callback = function(v) Config.ESPGlowAmmo = v end })
        GlowSection:Slider({ Name = "Glow Intensity", Min = 1, Max = 100, Default = Config.ESPGlowIntensity, Suffix = "%", Callback = function(v) Config.ESPGlowIntensity = v end })

        local ElementsSection = ESPTab:Section({ Name = "Labels & Bars", Icon = "smile", Side = 2 })
        ElementsSection:Slider({ Name = "Text Size", Min = 8, Max = 24, Default = Config.ESPTextSize, Callback = function(v) Config.ESPTextSize = v end })
        ElementsSection:Divider()
        createColorToggle(ElementsSection, { Name = "Name" }, "ESPNameEnabled", "ESPNameColor")
        createColorToggle(ElementsSection, { Name = "Health Bar" }, "ESPHealthEnabled", "ESPHealthColor")
        createColorToggle(ElementsSection, { Name = "Ammo Bar" }, "ESPAmmoEnabled", "ESPAmmoColor")
        createColorToggle(ElementsSection, { Name = "Weapon" }, "ESPWeaponEnabled", "ESPWeaponColor")
        createColorToggle(ElementsSection, { Name = "Distance" }, "ESPDistanceEnabled", "ESPDistanceColor")
    end)()

    ;(function()
        local MovementSection = MiscTab:Section({ Name = "Movement", Icon = "smile", Side = 1 })
        UI.crouchSlideToggleUI = MovementSection:Toggle({
            Name = "Toggle Crouch / Slide",
            Default = Config.CrouchSlideToggle,
            Keybind = false,
            Callback = function(v)
                if State.IsCrouchSlideToggled ~= v then setCrouchSlideState(v) end
            end
        })

        MovementSection:Toggle({ Name = "Fast Strafe", Default = Config.FastStrafe, Callback = function(v) Config.FastStrafe = v end })
        MovementSection:Slider({ Name = "Strafe Speed", Min = 20, Max = 45, Default = Config.FastStrafeSpeed, Callback = function(v) Config.FastStrafeSpeed = math.min(v, 45) end })
        MovementSection:Toggle({
            Name = "No Shift Slowdown",
            Default = Config.NoShiftSlowdown,
            Callback = function(v)
                Config.NoShiftSlowdown = v
                if v and LocalPlayer.Character then
                    local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                    if hum and hum.WalkSpeed < 20 and hum.WalkSpeed > 0 then hum.WalkSpeed = 20 end
                end
            end
        })
        UI.edgeJumpToggleUI = MovementSection:Toggle({
            Name = "Edge Jump",
            Default = Config.EdgeJump,
            Keybind = false,
            Callback = function(v)
                Config.EdgeJump = v
                if MobileButtons.Sync then MobileButtons.Sync("EdgeJump", v) end
            end
        })

        UI.pixelSurfToggleUI = MovementSection:Toggle({
            Name = "Pixel Surf",
            Default = Config.PixelSurf,
            Keybind = false,
            Callback = function(v)
                Config.PixelSurf = v
                if MobileButtons.Sync then MobileButtons.Sync("PixelSurf", v) end
            end
        })

        MovementSection:Divider()

        UI.autoJumpToggleUI = MovementSection:Toggle({
            Name = "Auto Jump",
            Default = Config.AutoJump,
            Keybind = false,
            Callback = function(v)
                Config.AutoJump = v
                if MobileButtons.Sync then MobileButtons.Sync("AutoJump", v) end
            end
        })

        UI.noclipToggleUI = MovementSection:Toggle({
            Name = "Noclip",
            Default = Config.Noclip,
            Keybind = false,
            Callback = function(v)
                Config.Noclip = v
                if MobileButtons.Sync then MobileButtons.Sync("Noclip", v) end
            end
        })

        UI.flyToggleUI = MovementSection:Toggle({
            Name = "Fly",
            Default = Config.Fly,
            Keybind = false,
            Callback = function(v)
                Config.Fly = v
                if MobileButtons.Sync then MobileButtons.Sync("Fly", v) end
            end
        })

        MovementSection:Slider({
            Name = "Fly Speed",
            Min = 10,
            Max = 200,
            Default = Config.FlySpeed,
            Callback = function(v)
                Config.FlySpeed = v
            end
        })

        local CamSection = MiscTab:Section({ Name = "Camera", Icon = "globe", Side = 1 })
        UI.thirdPersonToggleUI = CamSection:Toggle({
            Name = "Third Person",
            Default = Config.ThirdPerson,
            Keybind = false,
            Callback = function(v)
                if Config.ThirdPerson ~= v then updateThirdPersonState(v) end
            end
        })
        CamSection:Toggle({ Name = "Smart Disabler", Default = Config.ThirdPersonSmartDisabler, Callback = function(v) Config.ThirdPersonSmartDisabler = v; updateThirdPersonState(Config.ThirdPerson) end })
        CamSection:Slider({ Name = "Distance", Min = 2, Max = 30, Default = Config.ThirdPersonDistance, Callback = function(v) Config.ThirdPersonDistance = v; if isThirdPersonEffective() then LocalPlayer.CameraMinZoomDistance = v; LocalPlayer.CameraMaxZoomDistance = v end end })
        CamSection:Toggle({ Name = "Smooth Third Person", Default = Config.SmoothThirdPerson, Callback = function(v) Config.SmoothThirdPerson = v end })
        CamSection:Slider({ Name = "Smoothness", Min = 1, Max = 30, Default = Config.ThirdPersonSmoothSpeed, Callback = function(v) Config.ThirdPersonSmoothSpeed = v end })
        CamSection:Slider({ Name = "Camera Lag", Min = 0, Max = 30, Default = Config.CameraLag, Callback = function(v) Config.CameraLag = v end })
        CamSection:Divider()
        UI.aspectRatioToggleUI = CamSection:Toggle({
            Name = "Aspect Ratio",
            Default = Config.AspectRatioEnabled,
            Callback = function(v)
                Config.AspectRatioEnabled = v
            end
        })
        CamSection:Slider({
            Name = "Ratio",
            Min = 0.61,
            Max = 1.60,
            Default = Config.AspectRatioValue,
            Decimals = 2,
            Callback = function(v)
                Config.AspectRatioValue = v
            end
        })
        CamSection:Toggle({
            Name = "Only World (Normal Arms)",
            Default = Config.AspectRatioWorldOnly,
            Callback = function(v)
                Config.AspectRatioWorldOnly = v
            end
        })

        local SoundList = {
            "Default", "None", "Bameware", "Bell", "Bubble", "Pick", "Pop",
            "Rust", "Skeet", "Mario Coin", "COD Hitmarker", "Minecraft XP", "Neverlose", "Fatality",
        }

        local HitsKillsSection = MiscTab:Section({ Name = "Hits / Kills", Icon = "bomb", Side = 2 })
        HitsKillsSection:Dropdown({ Name = "Hit Sound", Options = SoundList, Default = Config.HitSound, Callback = function(v) local s = extractDropdownString(v); if s then Config.HitSound = s end end })
        HitsKillsSection:Slider({ Name = "Hit Sound Volume", Min = 1, Max = 100, Default = math.round(Config.HitSoundVolume * 100), Suffix = "%", Callback = function(v) Config.HitSoundVolume = v / 100 end })
        HitsKillsSection:Divider()
        createColorToggle(HitsKillsSection, { Name = "Hit Overlay" }, "HitOverlayEnabled", "HitOverlayColor")
        HitsKillsSection:Slider({ Name = "Overlay Lifetime", Min = 3, Max = 30, Default = math.round(Config.HitOverlayDuration * 10), Callback = function(v) Config.HitOverlayDuration = v / 10 end })

        local ChatSection = MiscTab:Section({ Name = "Chat", Icon = "file", Side = 2 })
        ChatSection:Toggle({ Name = "Trash Talk", Default = Config.TrashTalk, Callback = function(v) Config.TrashTalk = v end })

        local EmotesSection = MiscTab:Section({ Name = "Emotes", Icon = "star", Side = 2 })
        UI.griddyToggleUI = EmotesSection:Toggle({
            Name = "Griddy",
            Default = Config.EmoteGriddy,
            Keybind = Enum.KeyCode.Unknown,
            Callback = function(v)
                if Config.EmoteGriddy ~= v and GriddyEmote.SetPlaying then
                    GriddyEmote.SetPlaying(v)
                end
            end
        })
    end)()

    ;(function()
        local MobileAASection = MobileTab:Section({ Name = "Combat & Anti-Aim", Icon = "wrench", Side = 1 })
        MobileAASection:Toggle({
            Name = "Freeze All Buttons",
            Default = Config.MobileFreezeButtons,
            Callback = function(v)
                Config.MobileFreezeButtons = v
            end
        })
        MobileAASection:Divider()
        MobileAASection:Toggle({
            Name = "Anti-Aim Button",
            Default = Config.MobileBtnAntiAim,
            Callback = function(v)
                Config.MobileBtnAntiAim = v
                if MobileButtons.SetVisible then MobileButtons.SetVisible("AntiAim", v) end
            end
        })
        MobileAASection:Toggle({
            Name = "Manual Left Button",
            Default = Config.MobileBtnManualL,
            Callback = function(v)
                Config.MobileBtnManualL = v
                if MobileButtons.SetVisible then MobileButtons.SetVisible("ManualL", v) end
            end
        })
        MobileAASection:Toggle({
            Name = "Manual Right Button",
            Default = Config.MobileBtnManualR,
            Callback = function(v)
                Config.MobileBtnManualR = v
                if MobileButtons.SetVisible then MobileButtons.SetVisible("ManualR", v) end
            end
        })

        local MobileMovSection = MobileTab:Section({ Name = "Movement & Camera", Icon = "smile", Side = 2 })
        MobileMovSection:Toggle({
            Name = "Crouch / Slide Button",
            Default = Config.MobileBtnCrouch,
            Callback = function(v)
                Config.MobileBtnCrouch = v
                if MobileButtons.SetVisible then MobileButtons.SetVisible("Crouch", v) end
            end
        })
        MobileMovSection:Toggle({
            Name = "Edge Jump Button",
            Default = Config.MobileBtnEdgeJump,
            Callback = function(v)
                Config.MobileBtnEdgeJump = v
                if MobileButtons.SetVisible then MobileButtons.SetVisible("EdgeJump", v) end
            end
        })
        MobileMovSection:Toggle({
            Name = "Pixel Surf Button",
            Default = Config.MobileBtnPixelSurf,
            Callback = function(v)
                Config.MobileBtnPixelSurf = v
                if MobileButtons.SetVisible then MobileButtons.SetVisible("PixelSurf", v) end
            end
        })
        MobileMovSection:Toggle({
            Name = "Auto Jump Button",
            Default = Config.MobileBtnAutoJump,
            Callback = function(v)
                Config.MobileBtnAutoJump = v
                if MobileButtons.SetVisible then MobileButtons.SetVisible("AutoJump", v) end
            end
        })
        MobileMovSection:Toggle({
            Name = "Noclip Button",
            Default = Config.MobileBtnNoclip,
            Callback = function(v)
                Config.MobileBtnNoclip = v
                if MobileButtons.SetVisible then MobileButtons.SetVisible("Noclip", v) end
            end
        })
        MobileMovSection:Toggle({
            Name = "Fly Button",
            Default = Config.MobileBtnFly,
            Callback = function(v)
                Config.MobileBtnFly = v
                if MobileButtons.SetVisible then MobileButtons.SetVisible("Fly", v) end
            end
        })
        MobileMovSection:Toggle({
            Name = "Third Person Button",
            Default = Config.MobileBtnTP,
            Callback = function(v)
                Config.MobileBtnTP = v
                if MobileButtons.SetVisible then MobileButtons.SetVisible("ThirdPerson", v) end
            end
        })
        MobileMovSection:Toggle({
            Name = "Griddy Button",
            Default = Config.MobileBtnGriddy,
            Callback = function(v)
                Config.MobileBtnGriddy = v
                if MobileButtons.SetVisible then MobileButtons.SetVisible("Griddy", v) end
            end
        })
    end)()

    Window:BuildSettings(SettingsTab)
end)()

;(function()
    local Style = {
        Background = Color3.fromRGB(42, 44, 52),
        Outline    = Color3.fromRGB(65, 68, 80),
        White      = Color3.fromRGB(255, 255, 255),
        SubText    = Color3.fromRGB(126, 130, 148),
        Gradient   = Color3.fromRGB(172, 187, 209),
    }

    local parentGui = getGuiParent()
    local oldMobGui = parentGui:FindFirstChild("EssnceMobileButtonsGui")
    if oldMobGui then oldMobGui:Destroy() end

    local mobScreen = Instance.new("ScreenGui")
    mobScreen.Name = "EssnceMobileButtonsGui"
    mobScreen.ResetOnSpawn = false
    mobScreen.IgnoreGuiInset = true
    mobScreen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    mobScreen.DisplayOrder = 600
    mobScreen.Parent = parentGui

    local buttonsRegistry = {}

    local function createBindButton(id, labelText, defaultPos, getState, onToggle)
        local button = Instance.new("TextButton")
        button.Name = "MobBtn_" .. id
        button.AnchorPoint = Vector2.new(0.5, 0.5)
        button.Position = defaultPos
        button.Size = UDim2.fromOffset(92, 34)
        button.BackgroundColor3 = Style.Background
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.Text = ""
        button.Visible = false
        button.ZIndex = 10
        button.Parent = mobScreen

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 6)
        corner.Parent = button

        local stroke = Instance.new("UIStroke")
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Thickness = 1
        stroke.Color = Style.Outline
        stroke.Parent = button

        local gradient = Instance.new("UIGradient")
        gradient.Rotation = 90
        gradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Style.Gradient)
        gradient.Parent = button

        local indicator = Instance.new("Frame")
        indicator.Name = "AccentBar"
        indicator.Position = UDim2.fromOffset(4, 7)
        indicator.Size = UDim2.fromOffset(2, 20)
        indicator.BackgroundColor3 = Style.SubText
        indicator.BorderSizePixel = 0
        indicator.ZIndex = 12
        indicator.Parent = button

        local indCorner = Instance.new("UICorner")
        indCorner.CornerRadius = UDim.new(1, 0)
        indCorner.Parent = indicator

        local title = Instance.new("TextLabel")
        title.Name = "Title"
        title.Position = UDim2.fromOffset(12, 0)
        title.Size = UDim2.new(1, -18, 1, 0)
        title.BackgroundTransparency = 1
        title.Font = Enum.Font.GothamBold
        title.Text = string.upper(labelText)
        title.TextSize = 11
        title.TextColor3 = Style.SubText
        title.TextXAlignment = Enum.TextXAlignment.Center
        title.TextYAlignment = Enum.TextYAlignment.Center
        title.TextTruncate = Enum.TextTruncate.AtEnd
        title.ZIndex = 12
        title.Parent = button

        local function renderState(isActive)
            local targetColor = isActive and Style.White or Style.SubText
            S.TweenService:Create(indicator, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                BackgroundColor3 = targetColor
            }):Play()
            S.TweenService:Create(title, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                TextColor3 = targetColor
            }):Play()
        end

        local dragging = false
        local wasDragged = false
        local dragStart = nil
        local startPos = nil

        button.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true
                wasDragged = false
                dragStart = input.Position
                startPos = button.Position
                S.TweenService:Create(button, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Size = UDim2.fromOffset(88, 32)
                }):Play()
            end
        end)

        S.UserInputService.InputChanged:Connect(function(input)
            if dragging and not Config.MobileFreezeButtons and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
                local delta = input.Position - dragStart
                if delta.Magnitude > 6 then
                    wasDragged = true
                end
                if wasDragged then
                    local screenSize = mobScreen.AbsoluteSize
                    local newX = math.clamp(startPos.X.Offset + delta.X + (startPos.X.Scale * screenSize.X), 50, screenSize.X - 50)
                    local newY = math.clamp(startPos.Y.Offset + delta.Y + (startPos.Y.Scale * screenSize.Y), 22, screenSize.Y - 22)
                    button.Position = UDim2.fromOffset(newX, newY)
                end
            end
        end)

        S.UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
                if dragging then
                    dragging = false
                    S.TweenService:Create(button, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Size = UDim2.fromOffset(92, 34)
                    }):Play()

                    if not wasDragged then
                        local nextState = not getState()
                        onToggle(nextState)
                        renderState(nextState)
                    end
                end
            end
        end)

        buttonsRegistry[id] = {
            Button = button,
            Render = renderState,
            GetState = getState,
        }
        renderState(getState())
    end

    createBindButton("AntiAim", "AA", UDim2.new(0.84, 0, 0.34, 0),
        function() return Config.AntiAimEnabled end,
        function(v)
            Config.AntiAimEnabled = v
            if UI.antiAimToggleUI then UI.antiAimToggleUI:Set(v, true) end
        end
    )

    createBindButton("ManualL", "MAN L", UDim2.new(0.84, 0, 0.41, 0),
        function() return Config.HysteriaManualLeft end,
        function(v)
            Config.HysteriaManualLeft = v
            if UI.manualLeftToggleUI then UI.manualLeftToggleUI:Set(v, true) end
            if v and Config.HysteriaManualRight then
                Config.HysteriaManualRight = false
                if UI.manualRightToggleUI then UI.manualRightToggleUI:Set(false, true) end
                if buttonsRegistry["ManualR"] then buttonsRegistry["ManualR"].Render(false) end
            end
        end
    )

    createBindButton("ManualR", "MAN R", UDim2.new(0.84, 0, 0.48, 0),
        function() return Config.HysteriaManualRight end,
        function(v)
            Config.HysteriaManualRight = v
            if UI.manualRightToggleUI then UI.manualRightToggleUI:Set(v, true) end
            if v and Config.HysteriaManualLeft then
                Config.HysteriaManualLeft = false
                if UI.manualLeftToggleUI then UI.manualLeftToggleUI:Set(false, true) end
                if buttonsRegistry["ManualL"] then buttonsRegistry["ManualL"].Render(false) end
            end
        end
    )

    createBindButton("Crouch", "CROUCH", UDim2.new(0.84, 0, 0.55, 0),
        function() return State.IsCrouchSlideToggled end,
        function(v)
            setCrouchSlideState(v)
        end
    )

    createBindButton("EdgeJump", "EDGE JMP", UDim2.new(0.84, 0, 0.62, 0),
        function() return Config.EdgeJump end,
        function(v)
            Config.EdgeJump = v
            if UI.edgeJumpToggleUI then UI.edgeJumpToggleUI:Set(v, true) end
        end
    )

    createBindButton("PixelSurf", "PX SURF", UDim2.new(0.72, 0, 0.34, 0),
        function() return Config.PixelSurf end,
        function(v)
            Config.PixelSurf = v
            if UI.pixelSurfToggleUI then UI.pixelSurfToggleUI:Set(v, true) end
        end
    )

    createBindButton("AutoJump", "AUTO JMP", UDim2.new(0.72, 0, 0.41, 0),
        function() return Config.AutoJump end,
        function(v)
            Config.AutoJump = v
            if UI.autoJumpToggleUI then UI.autoJumpToggleUI:Set(v, true) end
        end
    )

    createBindButton("Noclip", "NOCLIP", UDim2.new(0.72, 0, 0.48, 0),
        function() return Config.Noclip end,
        function(v)
            Config.Noclip = v
            if UI.noclipToggleUI then UI.noclipToggleUI:Set(v, true) end
        end
    )

    createBindButton("Fly", "FLY", UDim2.new(0.72, 0, 0.55, 0),
        function() return Config.Fly end,
        function(v)
            Config.Fly = v
            if UI.flyToggleUI then UI.flyToggleUI:Set(v, true) end
        end
    )

    createBindButton("ThirdPerson", "3RD PERS", UDim2.new(0.72, 0, 0.62, 0),
        function() return Config.ThirdPerson end,
        function(v)
            updateThirdPersonState(v)
            if UI.thirdPersonToggleUI then UI.thirdPersonToggleUI:Set(v, true) end
        end
    )

    createBindButton("Griddy", "GRIDDY", UDim2.new(0.72, 0, 0.69, 0),
        function() return Config.EmoteGriddy end,
        function(v)
            if GriddyEmote.SetPlaying then
                GriddyEmote.SetPlaying(v)
            end
        end
    )

    function MobileButtons.SetVisible(id, visible)
        local entry = buttonsRegistry[id]
        if entry and entry.Button then
            entry.Button.Visible = visible == true
            if visible then
                entry.Render(entry.GetState())
            end
        end
    end

    function MobileButtons.Sync(id, state)
        local entry = buttonsRegistry[id]
        if entry then
            entry.Render(state == true)
        end
    end
end)()

;(function()
    local dec = (crypt and crypt.base64decode) or base64decode or base64_decode
    local B64_LOGO_L = "iVBORw0KGgoAAAANSUhEUgAAABoAAAAPCAYAAAD6Ud/mAAAABHNCSVQICAgIfAhkiAAAAmlJREFUOE+9VD2IknEY/79XBMcJuljh4js15RdYTg2hNFTQIAkiTTqYo8Op4Dk0CBp3QyEuCpIldCB0WIv40uKQYClOdzqkgxG2qNxxm/Z7Xv9/uyQy4rgHHny+3t/v+XhfJXZBIl0QD1OJRqPRe71e/4Dser1+dAcC88d5NkFEW36//9jr9TKn08kCgQDL5/PnMalvPB6/bjabzOVymQjQAf3U7/eZ0WhkkiTtw39Gg65MpYd/FXoC7a9MexP+nMcpLw+HwyODwXAlnU6zSCQiEREB7M7n8yeDwYDpdDqm1WpVHPhKuVw+DYfDDwUwGmGtVotZrVYWj8e/RKNRi0ajuSTynU7nm9lsNpxtpN1uL26UzWa/B4PBa2RTB91ul+VyObrXaaFQ2KQ4+Yqi0Bpa0+nUMpvNNmq12onb7d4qlUrM5/MtsXEKtZ4IbDabGiciGQ98pftwoGXH6P4Q+Q7yHnE/u91OTV0XtbjDcgOTyYQ20ka9ler52rYTiYSbiJy4T43fhyWTSSUWizk50CvkywA7IEBZlpkAbjQazOFwMDENwNWXKZVKVdHIPZqCztDr9abFYvFQymQy+6FQ6DEf8yXym7hXQOxhZ2fns8fjsZhMpssUo67phpj2GA1qqEEhvLkySN1ESkK41WpVXd1bqIcXP8LvLWhcPIx7zCqVygbdQOyeA35Ezd0lyy/jKczsSvwNEb04E9yDTR9qFEqtGjDdojUu4jZwb0NvQOnzEHIAQ+Ex8XY04KtEf5MPSN7/Q8E2Ys/XPPtbeh0RTUOAi3eUsRZ0F/oOSh/mP8s6IgEkc+D//v/7CRz7BXkxEuNsAAAAAElFTkSuQmCC"

    local crc_table = {}
    for i = 0, 255 do
        local c = i
        for _ = 1, 8 do
            c = (bit32.band(c, 1) == 1) and bit32.bxor(0xEDB88320, bit32.rshift(c, 1)) or bit32.rshift(c, 1)
        end
        crc_table[i] = c
    end

    local function crc32(str)
        local crc = 0xFFFFFFFF
        for i = 1, #str do
            crc = bit32.bxor(bit32.rshift(crc, 8), crc_table[bit32.band(bit32.bxor(crc, str:byte(i)), 0xFF)])
        end
        return bit32.bxor(crc, 0xFFFFFFFF)
    end

    local function u32be(n)
        return string.char(
            bit32.band(bit32.rshift(n, 24), 255),
            bit32.band(bit32.rshift(n, 16), 255),
            bit32.band(bit32.rshift(n, 8), 255),
            bit32.band(n, 255)
        )
    end

    local function make_chunk(ctype, data)
        return u32be(#data) .. ctype .. data .. u32be(crc32(ctype .. data))
    end

    local function build_mask_png(w, h, mask)
        local rows = {}
        for y = 1, h do
            local line = { "\0" }
            for x = 1, w do
                line[#line + 1] = (mask[y]:sub(x, x) == "#") and "\255\255\255\255" or "\0\0\0\0"
            end
            rows[#rows + 1] = table.concat(line)
        end
        local raw = table.concat(rows)
        local s1, s2 = 1, 0
        for i = 1, #raw do
            s1 = (s1 + raw:byte(i)) % 65521
            s2 = (s2 + s1) % 65521
        end
        local adler = u32be(s2 * 65536 + s1)
        local len = #raw
        local nlen = bit32.bxor(len, 0xFFFF)
        local zlib = "\120\1\1"
            .. string.char(bit32.band(len, 255), bit32.rshift(len, 8))
            .. string.char(bit32.band(nlen, 255), bit32.rshift(nlen, 8))
            .. raw .. adler
        return "\137PNG\r\n\26\n"
            .. make_chunk("IHDR", u32be(w) .. u32be(h) .. "\8\6\0\0\0")
            .. make_chunk("IDAT", zlib)
            .. make_chunk("IEND", "")
    end

    local assetFolder = "EssncePw_Assets"
    if isfolder and makefolder and not isfolder(assetFolder) then
        pcall(function() makefolder(assetFolder) end)
    end

    local function save_and_load(name, bytes)
        if not (writefile and getcustomasset and bytes) then return "" end
        local ok, asset = pcall(function()
            local path = assetFolder .. "/" .. name
            writefile(path, bytes)
            return getcustomasset(path)
        end)
        return ok and asset or ""
    end

    local asset_l = dec and save_and_load("hysteria_part_l.png", dec(B64_LOGO_L)) or ""

    local asset_mini_bfly = save_and_load("hysteria_mini_bfly_v2.png", build_mask_png(9, 9, {
        ".##...##.",
        "####.####",
        "#########",
        "#########",
        ".#######.",
        "..#####..",
        ".###.###.",
        ".##...##.",
        ".........",
    }))

    local asset_warning = save_and_load("hysteria_warn.png", build_mask_png(16, 16, {
        "................",
        ".......##.......",
        "......####......",
        "......####......",
        ".....######.....",
        ".....##..##.....",
        "....###..###....",
        "....###..###....",
        "...####..####...",
        "...##########...",
        "..#####..#####..",
        "..#####..#####..",
        ".##############.",
        ".##############.",
        "................",
        "................",
    }))

    local asset_arrow_l = save_and_load("hysteria_arrow_l.png", build_mask_png(10, 10, {
        ".......##.",
        ".....####.",
        "...#####..",
        ".######...",
        "######....",
        "######....",
        ".######...",
        "...#####..",
        ".....####.",
        ".......##.",
    }))

    local asset_arrow_r = save_and_load("hysteria_arrow_r.png", build_mask_png(10, 10, {
        ".##.......",
        ".####.....",
        "..#####...",
        "...######.",
        "....######",
        "....######",
        "...######.",
        "..#####...",
        ".####.....",
        ".##.......",
    }))

    local asset_bfly = ""
    pcall(function()
        if writefile and isfile and getcustomasset then
            local bflyPath = assetFolder .. "/hysteria_butterfly.png"
            if not isfile(bflyPath) then
                writefile(bflyPath, game:HttpGet("https://raw.githubusercontent.com/Essluau/icons/refs/heads/main/%D0%B1%D0%B0%D0%B1%D0%BE%D1%87%D0%BA%D0%B0%20%D1%85%D0%B8%D1%81%D1%82%D0%B5%D1%80%D0%B8%D1%8F.png"))
            end
            if isfile(bflyPath) then
                asset_bfly = getcustomasset(bflyPath)
            end
        end
    end)

    local anima = {
        cache = {},
    }

    function anima.ease_out(t, p)
        return 1 - ((1 - t) ^ (p or 3))
    end

    function anima.ease_in(t, p)
        return t ^ (p or 3)
    end

    function anima.ease_in_out(t, p)
        p = p or 3
        if t < 0.5 then
            return 4 * (t ^ p)
        end
        return 1 - ((-2 * t + 2) ^ p) * 0.5
    end

    function anima.lerp(cur, target, speed, threshold, dt)
        local next_value = cur + (target - cur) * (dt or 0.016) * (speed or 8)
        if math.abs(target - next_value) < (threshold or 0.005) then
            return target
        end
        return next_value
    end

    function anima.condition(slot, active, speed, easing, dt)
        local state_slot = type(slot) == "table" and slot or anima.cache[slot]
        if not state_slot then
            state_slot = { active and 1 or 0, active }
            anima.cache[slot] = state_slot
        end

        speed = speed or 4
        local current_speed = speed
        if type(speed) == "table" then
            current_speed = active and speed[1] or speed[2]
        end

        state_slot[1] = math.clamp(state_slot[1] + (dt or 0.016) * math.abs(current_speed) * (active and 1 or -1), 0, 1)
        if state_slot[1] % 1 == 0 or current_speed < 0 then
            return state_slot[1]
        end

        local mode = active and 1 or 3
        local power = 3
        if easing then
            local selected = active and easing[1] or easing[2]
            mode = selected[1]
            power = selected[2]
        end

        if mode == 1 then
            return anima.ease_out(state_slot[1], power)
        elseif mode == 2 then
            return anima.ease_in(state_slot[1], power)
        end
        return anima.ease_in_out(state_slot[1], power)
    end

    local fontText = _G._EssnceTahomaFont or Font.fromEnum(Enum.Font.Code)
    local fontIndicator = _G._EssnceTahomaFont or Font.fromEnum(Enum.Font.Code)

    local COLOR_TEXT = Color3.fromRGB(230, 232, 240)
    local COLOR_PANEL_L1 = Color3.fromRGB(5, 6, 8)
    local COLOR_PANEL_G1 = Color3.fromRGB(5, 6, 8)
    local COLOR_BASE_ACCENT = Color3.fromRGB(163, 115, 255)

    local function mixColor(c1, c2, t)
        return c1:Lerp(c2, t)
    end

    local parent_gui = getGuiParent()
    local old = parent_gui:FindFirstChild("HysteriaHUD")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "HysteriaHUD"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 500
    gui.Parent = parent_gui

    local hudScale = Instance.new("UIScale")
    hudScale.Scale = IsMobile and 0.85 or 1.0
    hudScale.Parent = gui

    local accentTargets = {}
    local function registerAccent(obj, prop, mixFactor)
        table.insert(accentTargets, { obj = obj, prop = prop, mix = mixFactor })
    end

    local function createHysteriaLogo(parent, pos, withButterfly)
        local holder = Instance.new("Frame")
        holder.Name = "LogoUnit"
        holder.Size = UDim2.fromOffset(48, 15)
        holder.Position = pos
        holder.BackgroundTransparency = 1
        holder.ClipsDescendants = false
        holder.Parent = parent

        if withButterfly then
            local butterfly = Instance.new("ImageLabel")
            butterfly.Name = "Butterfly"
            butterfly.Size = UDim2.fromOffset(32, 32)
            butterfly.Position = UDim2.fromOffset(-3, -10)
            butterfly.BackgroundTransparency = 1
            butterfly.Image = asset_bfly
            butterfly.ZIndex = 1
            butterfly.Parent = holder
            registerAccent(butterfly, "ImageColor3")
        end

        local logoL = Instance.new("ImageLabel")
        logoL.Name = "Left"
        logoL.Size = UDim2.fromOffset(26, 15)
        logoL.Position = UDim2.fromOffset(0, 0)
        logoL.BackgroundTransparency = 1
        logoL.Image = asset_l
        logoL.ResampleMode = Enum.ResamplerMode.Pixelated
        logoL.ZIndex = 2
        logoL.Parent = holder
        registerAccent(logoL, "ImageColor3")

        local shadowR = Instance.new("TextLabel")
        shadowR.Name = "RightShadow"
        shadowR.AutomaticSize = Enum.AutomaticSize.X
        shadowR.Size = UDim2.fromOffset(0, 15)
        shadowR.Position = UDim2.fromOffset(26, -1)
        shadowR.BackgroundTransparency = 1
        shadowR.Text = "eria"
        shadowR.FontFace = fontText
        shadowR.TextSize = 14
        shadowR.TextColor3 = Color3.new(0, 0, 0)
        shadowR.TextTransparency = 0.1
        shadowR.TextXAlignment = Enum.TextXAlignment.Left
        shadowR.TextYAlignment = Enum.TextYAlignment.Center
        shadowR.ZIndex = 2
        shadowR.Parent = holder

        local logoR = Instance.new("TextLabel")
        logoR.Name = "Right"
        logoR.AutomaticSize = Enum.AutomaticSize.X
        logoR.Size = UDim2.fromOffset(0, 15)
        logoR.Position = UDim2.fromOffset(26, -2)
        logoR.BackgroundTransparency = 1
        logoR.Text = "eria"
        logoR.FontFace = fontText
        logoR.TextSize = 14
        logoR.TextColor3 = COLOR_TEXT
        logoR.TextXAlignment = Enum.TextXAlignment.Left
        logoR.TextYAlignment = Enum.TextYAlignment.Center
        logoR.ZIndex = 3
        logoR.Parent = holder

        return holder
    end

    local watermark = Instance.new("Frame")
    watermark.Name = "Watermark"
    watermark.AnchorPoint = Vector2.new(1, 0)
    watermark.Position = IsMobile and UDim2.new(1, -14, 0, 12) or UDim2.new(1, -24, 0, 24)
    watermark.AutomaticSize = Enum.AutomaticSize.X
    watermark.Size = UDim2.fromOffset(0, 24)
    watermark.BackgroundTransparency = 1
    watermark.Visible = false
    watermark.Parent = gui

    local wmLayout = Instance.new("UIListLayout")
    wmLayout.FillDirection = Enum.FillDirection.Horizontal
    wmLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    wmLayout.SortOrder = Enum.SortOrder.LayoutOrder
    wmLayout.Padding = UDim.new(0, 3)
    wmLayout.Parent = watermark

    local wmLogoBox = Instance.new("Frame")
    wmLogoBox.Name = "LogoPanel"
    wmLogoBox.Size = UDim2.fromOffset(66, 24)
    wmLogoBox.BackgroundColor3 = COLOR_PANEL_G1
    wmLogoBox.BackgroundTransparency = 0.45
    wmLogoBox.LayoutOrder = 1
    wmLogoBox.Parent = watermark

    local wmLogoCorner = Instance.new("UICorner")
    wmLogoCorner.CornerRadius = UDim.new(0, 4)
    wmLogoCorner.Parent = wmLogoBox

    createHysteriaLogo(wmLogoBox, UDim2.fromOffset(8, 5), false)

    local wmEdge = Instance.new("Frame")
    wmEdge.Name = "AccentEdge"
    wmEdge.Size = UDim2.fromOffset(2, 24)
    wmEdge.Position = UDim2.fromOffset(64, 0)
    wmEdge.BackgroundColor3 = COLOR_BASE_ACCENT
    wmEdge.BorderSizePixel = 0
    wmEdge.Parent = wmLogoBox
    local wmEdgeCorner = Instance.new("UICorner")
    wmEdgeCorner.CornerRadius = UDim.new(1, 0)
    wmEdgeCorner.Parent = wmEdge
    registerAccent(wmEdge, "BackgroundColor3")

    local localName = (LocalPlayer and LocalPlayer.Name) or "hysteria"
    local wmSegments = { localName, os.date("%H:%M"), "60fps" }
    local wmLabels = {}

    for idx, segText in ipairs(wmSegments) do
        local seg = Instance.new("Frame")
        seg.Name = "Segment_" .. idx
        seg.AutomaticSize = Enum.AutomaticSize.X
        seg.Size = UDim2.fromOffset(0, 22)
        seg.BackgroundColor3 = COLOR_PANEL_L1
        seg.BackgroundTransparency = 0.62
        seg.LayoutOrder = idx + 1
        seg.Parent = watermark

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 4)
        corner.Parent = seg

        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 8)
        pad.PaddingRight = UDim.new(0, 8)
        pad.Parent = seg

        local lbl = Instance.new("TextLabel")
        lbl.AutomaticSize = Enum.AutomaticSize.X
        lbl.Size = UDim2.fromOffset(0, 22)
        lbl.BackgroundTransparency = 1
        lbl.Text = segText
        lbl.FontFace = fontText
        lbl.TextSize = 13
        lbl.TextColor3 = COLOR_TEXT
        lbl.Parent = seg

        wmLabels[idx] = lbl
    end

    local wmTimeLabel = wmLabels[2]
    local wmFpsLabel = wmLabels[3]

    local centerLogoOffsetY = IsMobile and 24 or 32
    local centerLogo = createHysteriaLogo(gui, UDim2.new(0.5, -24, 0.5, centerLogoOffsetY), true)
    centerLogo.Visible = false

    local indicatorsHolder = Instance.new("Frame")
    indicatorsHolder.Name = "CrosshairIndicators"
    indicatorsHolder.AnchorPoint = Vector2.new(0.5, 0)
    indicatorsHolder.Position = UDim2.new(0.5, 0, 0.5, centerLogoOffsetY + 16)
    indicatorsHolder.Size = UDim2.fromOffset(140, 42)
    indicatorsHolder.BackgroundTransparency = 1
    indicatorsHolder.Visible = false
    indicatorsHolder.Parent = gui

    local indLayout = Instance.new("UIListLayout")
    indLayout.FillDirection = Enum.FillDirection.Vertical
    indLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    indLayout.SortOrder = Enum.SortOrder.LayoutOrder
    indLayout.Padding = UDim.new(0, 1)
    indLayout.Parent = indicatorsHolder

    local aaIndicators = {
        { text = "AA OFF", accentMix = 0.45 },
        { text = "NONE", accentMix = 1.00 },
        { text = "YAW 0°", accentMix = 0.90 },
    }
    local indLabels = {}

    for idx, info in ipairs(aaIndicators) do
        local lbl = Instance.new("TextLabel")
        lbl.Name = "Ind_" .. idx
        lbl.Size = UDim2.new(1, 0, 0, 10)
        lbl.BackgroundTransparency = 1
        lbl.Text = info.text
        lbl.FontFace = fontIndicator
        lbl.TextSize = 11
        lbl.TextColor3 = COLOR_TEXT
        lbl.TextXAlignment = Enum.TextXAlignment.Center
        lbl.TextYAlignment = Enum.TextYAlignment.Center
        lbl.LayoutOrder = idx
        lbl.Parent = indicatorsHolder

        local stroke = Instance.new("UIStroke")
        stroke.Thickness = 1
        stroke.Color = Color3.new(0, 0, 0)
        stroke.Transparency = 0.1
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
        stroke.Parent = lbl

        registerAccent(lbl, "TextColor3", info.accentMix)
        indLabels[idx] = lbl
    end

    local arrowOffsetX = IsMobile and 26 or 32
    local arrowLeft = Instance.new("ImageLabel")
    arrowLeft.Name = "ManualArrowLeft"
    arrowLeft.Size = UDim2.fromOffset(10, 10)
    arrowLeft.Position = UDim2.new(0.5, -arrowOffsetX, 0.5, -5)
    arrowLeft.BackgroundTransparency = 1
    arrowLeft.Image = asset_arrow_l
    arrowLeft.ImageColor3 = COLOR_TEXT
    arrowLeft.ImageTransparency = 0
    arrowLeft.ResampleMode = Enum.ResamplerMode.Pixelated
    arrowLeft.Visible = false
    arrowLeft.Parent = gui

    local arrowRight = Instance.new("ImageLabel")
    arrowRight.Name = "ManualArrowRight"
    arrowRight.Size = UDim2.fromOffset(10, 10)
    arrowRight.Position = UDim2.new(0.5, arrowOffsetX - 10, 0.5, -5)
    arrowRight.BackgroundTransparency = 1
    arrowRight.Image = asset_arrow_r
    arrowRight.ImageColor3 = COLOR_TEXT
    arrowRight.ImageTransparency = 0
    arrowRight.ResampleMode = Enum.ResamplerMode.Pixelated
    arrowRight.Visible = false
    arrowRight.Parent = gui

    local slowBaseY = IsMobile and -110 or -160
    local slowdown = Instance.new("Frame")
    slowdown.Name = "SlowdownWidget"
    slowdown.Size = UDim2.fromOffset(120, 32)
    slowdown.Position = UDim2.new(0.5, -60, 0.5, slowBaseY)
    slowdown.BackgroundTransparency = 1
    slowdown.Visible = false
    slowdown.Parent = gui

    local slowIconBox = Instance.new("Frame")
    slowIconBox.Size = UDim2.fromOffset(34, 32)
    slowIconBox.Position = UDim2.fromOffset(0, 0)
    slowIconBox.BackgroundColor3 = COLOR_PANEL_G1
    slowIconBox.BackgroundTransparency = 1
    slowIconBox.Parent = slowdown
    local slowIconCorner = Instance.new("UICorner")
    slowIconCorner.CornerRadius = UDim.new(0, 4)
    slowIconCorner.Parent = slowIconBox

    local slowEdge = Instance.new("Frame")
    slowEdge.Size = UDim2.fromOffset(2, 32)
    slowEdge.Position = UDim2.fromOffset(32, 0)
    slowEdge.BackgroundColor3 = COLOR_BASE_ACCENT
    slowEdge.BackgroundTransparency = 1
    slowEdge.BorderSizePixel = 0
    slowEdge.Parent = slowIconBox
    local slowEdgeCorner = Instance.new("UICorner")
    slowEdgeCorner.CornerRadius = UDim.new(1, 0)
    slowEdgeCorner.Parent = slowEdge
    registerAccent(slowEdge, "BackgroundColor3")

    local slowWarnIcon = Instance.new("ImageLabel")
    slowWarnIcon.Size = UDim2.fromOffset(16, 16)
    slowWarnIcon.Position = UDim2.fromOffset(8, 8)
    slowWarnIcon.BackgroundTransparency = 1
    slowWarnIcon.Image = asset_warning
    slowWarnIcon.ImageColor3 = COLOR_TEXT
    slowWarnIcon.ImageTransparency = 1
    slowWarnIcon.ResampleMode = Enum.ResamplerMode.Pixelated
    slowWarnIcon.Parent = slowIconBox

    local slowTextBox = Instance.new("Frame")
    slowTextBox.Size = UDim2.fromOffset(84, 30)
    slowTextBox.Position = UDim2.fromOffset(36, 1)
    slowTextBox.BackgroundColor3 = COLOR_PANEL_L1
    slowTextBox.BackgroundTransparency = 1
    slowTextBox.Parent = slowdown
    local slowTextCorner = Instance.new("UICorner")
    slowTextCorner.CornerRadius = UDim.new(0, 4)
    slowTextCorner.Parent = slowTextBox

    local slowTitle = Instance.new("TextLabel")
    slowTitle.Size = UDim2.fromOffset(45, 14)
    slowTitle.Position = UDim2.fromOffset(8, 4)
    slowTitle.BackgroundTransparency = 1
    slowTitle.Text = "slowed"
    slowTitle.FontFace = fontText
    slowTitle.TextSize = 12
    slowTitle.TextColor3 = COLOR_TEXT
    slowTitle.TextTransparency = 1
    slowTitle.TextXAlignment = Enum.TextXAlignment.Left
    slowTitle.Parent = slowTextBox

    local slowPct = Instance.new("TextLabel")
    slowPct.Size = UDim2.fromOffset(35, 14)
    slowPct.Position = UDim2.fromOffset(41, 4)
    slowPct.BackgroundTransparency = 1
    slowPct.Text = "50%"
    slowPct.FontFace = fontText
    slowPct.TextSize = 12
    slowPct.TextColor3 = COLOR_TEXT
    slowPct.TextTransparency = 1
    slowPct.TextXAlignment = Enum.TextXAlignment.Right
    slowPct.Parent = slowTextBox

    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.fromOffset(67, 2)
    barBg.Position = UDim2.fromOffset(8, 20)
    barBg.BackgroundColor3 = Color3.new(1, 1, 1)
    barBg.BackgroundTransparency = 1
    barBg.BorderSizePixel = 0
    barBg.Parent = slowTextBox

    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.fromOffset(34, 2)
    barFill.Position = UDim2.fromOffset(0, 0)
    barFill.BackgroundColor3 = COLOR_BASE_ACCENT
    barFill.BackgroundTransparency = 1
    barFill.BorderSizePixel = 0
    barFill.Parent = barBg
    registerAccent(barFill, "BackgroundColor3")

    local slowdownAlphaSlot = { 0 }
    local slowdownAmount = 0

    local logsHolder = Instance.new("Frame")
    logsHolder.Name = "ScreenLogs"
    logsHolder.AnchorPoint = Vector2.new(0.5, 0)
    logsHolder.Position = IsMobile and UDim2.new(0.5, 0, 0.5, 92) or UDim2.new(0.5, 0, 0.5, 150)
    logsHolder.Size = UDim2.fromOffset(380, 260)
    logsHolder.BackgroundTransparency = 1
    logsHolder.Visible = false
    logsHolder.Parent = gui

    local activeLogRows = {}
    local logCounter = 0
    local logsMasterSlot = { 0 }

    function HysteriaHUD.PushLog(kind, richText)
        if not Config.WidgetHitlogs then return end
        logCounter = logCounter + 1

        local row = Instance.new("Frame")
        row.Name = "LogRow_" .. logCounter
        row.AnchorPoint = Vector2.new(0.5, 0)
        row.Position = UDim2.new(0.5, 0, 0, 0)
        row.AutomaticSize = Enum.AutomaticSize.X
        row.Size = UDim2.fromOffset(0, 24)
        row.BackgroundTransparency = 1
        row.Parent = logsHolder

        local rowLayout = Instance.new("UIListLayout")
        rowLayout.FillDirection = Enum.FillDirection.Horizontal
        rowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
        rowLayout.Padding = UDim.new(0, 3)
        rowLayout.Parent = row

        local kindColor = COLOR_BASE_ACCENT
        if kind == "harm" then
            kindColor = Color3.fromRGB(211, 80, 80)
        elseif kind == "miss" then
            kindColor = Color3.fromRGB(166, 124, 207)
        end

        local iconBox = Instance.new("Frame")
        iconBox.Size = UDim2.fromOffset(26, 24)
        iconBox.BackgroundColor3 = COLOR_PANEL_G1
        iconBox.BackgroundTransparency = 1
        iconBox.LayoutOrder = 1
        iconBox.ZIndex = 1
        iconBox.Parent = row

        local iconCorner = Instance.new("UICorner")
        iconCorner.CornerRadius = UDim.new(0, 4)
        iconCorner.Parent = iconBox

        local miniBfly = Instance.new("ImageLabel")
        miniBfly.Name = "MiniButterfly"
        miniBfly.Size = UDim2.fromOffset(9, 9)
        miniBfly.Position = UDim2.fromOffset(8, 8)
        miniBfly.BackgroundTransparency = 1
        miniBfly.Image = asset_mini_bfly
        miniBfly.ImageColor3 = kindColor
        miniBfly.ImageTransparency = 1
        miniBfly.ResampleMode = Enum.ResamplerMode.Pixelated
        miniBfly.ZIndex = 3
        miniBfly.Parent = iconBox

        local edge = Instance.new("Frame")
        edge.Size = UDim2.fromOffset(2, 24)
        edge.Position = UDim2.fromOffset(24, 0)
        edge.BackgroundColor3 = kindColor
        edge.BackgroundTransparency = 1
        edge.BorderSizePixel = 0
        edge.ZIndex = 2
        edge.Parent = iconBox
        local edgeCorner = Instance.new("UICorner")
        edgeCorner.CornerRadius = UDim.new(1, 0)
        edgeCorner.Parent = edge

        local textBox = Instance.new("Frame")
        textBox.AutomaticSize = Enum.AutomaticSize.X
        textBox.Size = UDim2.fromOffset(0, 22)
        textBox.BackgroundColor3 = COLOR_PANEL_L1
        textBox.BackgroundTransparency = 1
        textBox.LayoutOrder = 2
        textBox.Parent = row

        local textCorner = Instance.new("UICorner")
        textCorner.CornerRadius = UDim.new(0, 4)
        textCorner.Parent = textBox

        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 7)
        pad.PaddingRight = UDim.new(0, 7)
        pad.Parent = textBox

        local lbl = Instance.new("TextLabel")
        lbl.AutomaticSize = Enum.AutomaticSize.X
        lbl.Size = UDim2.fromOffset(0, 22)
        lbl.BackgroundTransparency = 1
        lbl.RichText = true
        lbl.Text = richText
        lbl.FontFace = fontText
        lbl.TextSize = 13
        lbl.TextColor3 = COLOR_TEXT
        lbl.TextTransparency = 1
        lbl.Parent = textBox

        local entry = {
            row = row,
            iconBox = iconBox,
            miniBfly = miniBfly,
            edge = edge,
            textBox = textBox,
            lbl = lbl,
            born = os.clock(),
            progress = { 0 },
            forceExpire = false,
        }
        table.insert(activeLogRows, entry)

        local maxLogs = IsMobile and 4 or 8
        local aliveCount = 0
        for i = #activeLogRows, 1, -1 do
            if not activeLogRows[i].forceExpire then
                aliveCount = aliveCount + 1
                if aliveCount > maxLogs then
                    activeLogRows[i].forceExpire = true
                end
            end
        end
    end

    local base_r, base_g, base_b = 0.64, 0.45, 1.0
    local frameCount = 0
    local lastFpsUpdate = os.clock()
    local lastTimeStr = ""

    function HysteriaHUD.Update(dt, aaState)
        dt = dt or 0.016
        local now = os.clock()
        local pulse = math.sin(now * 2.4) * 0.5 + 0.5
        local boost = 0.10 * pulse
        local accentColor = Color3.new(
            math.clamp(base_r + boost, 0, 1),
            math.clamp(base_g + boost, 0, 1),
            math.clamp(base_b + boost, 0, 1)
        )

        for _, item in ipairs(accentTargets) do
            if item.obj and item.obj.Parent then
                if item.mix then
                    item.obj[item.prop] = mixColor(COLOR_TEXT, accentColor, item.mix)
                else
                    item.obj[item.prop] = accentColor
                end
            end
        end

        watermark.Visible = Config.WidgetWatermark == true
        if watermark.Visible then
            frameCount = frameCount + 1
            local elapsed = now - lastFpsUpdate
            if elapsed >= 0.25 then
                local currentFps = math.floor((frameCount / elapsed) + 0.5)
                wmFpsLabel.Text = string.format("%dfps", currentFps)
                frameCount = 0
                lastFpsUpdate = now
            end
            local currentTime = os.date("%H:%M")
            if currentTime ~= lastTimeStr then
                lastTimeStr = currentTime
                wmTimeLabel.Text = currentTime
            end
        end

        local showBfly = Config.WidgetButterfly == true
        centerLogo.Visible = showBfly
        indicatorsHolder.Visible = showBfly
        if showBfly then
            local aaActive = Config.AntiAimEnabled or isHysteriaDefensiveActive() or Config.HysteriaFreestanding or Config.HysteriaManualLeft or Config.HysteriaManualRight
            indLabels[1].Text = aaActive and "AA ON" or "AA OFF"
            indLabels[2].Text = (aaState and aaState.CurrentActiveAAMode) or "NONE"
            indLabels[3].Text = string.format("YAW %d°", (aaState and aaState.CurrentActiveYawDeg) or 0)
        end

        local masterAlpha = anima.condition(logsMasterSlot, Config.WidgetHitlogs == true or #activeLogRows > 0, 4, nil, dt)
        logsHolder.Visible = masterAlpha > 0.001 and #activeLogRows > 0

        if #activeLogRows > 0 then
            local curY = 4
            for i = #activeLogRows, 1, -1 do
                local item = activeLogRows[i]
                if not item.row or not item.row.Parent then
                    table.remove(activeLogRows, i)
                end
            end

            for i = 1, #activeLogRows do
                local item = activeLogRows[i]
                local alive = (Config.WidgetHitlogs == true) and (not item.forceExpire) and ((now - item.born) < 4.0) and (i < 10)
                local p = anima.condition(item.progress, alive, { 8, 1.35 }, { { 1, 3 }, { 2, 3 } }, dt)

                if p <= 0.001 and not alive then
                    if item.row and item.row.Parent then
                        item.row:Destroy()
                    end
                    item.dead = true
                elseif p > 0 then
                    local totalAlpha = p * masterAlpha
                    local xOffset = 0
                    if not alive then
                        local halfW = math.max(item.row.AbsoluteSize.X * 0.5, 60)
                        xOffset = (1 - p) * halfW * (i % 2 == 0 and -1 or 1)
                    end
                    item.row.Position = UDim2.new(0.5, math.floor(xOffset + 0.5), 0, math.floor(curY + 0.5))

                    item.iconBox.BackgroundTransparency = 1 - (140 / 255) * totalAlpha
                    item.edge.BackgroundTransparency = 1 - totalAlpha
                    item.miniBfly.ImageTransparency = 1 - totalAlpha
                    item.textBox.BackgroundTransparency = 1 - (96 / 255) * totalAlpha
                    item.lbl.TextTransparency = 1 - totalAlpha
                end

                curY = curY + 28 * math.max(p, alive and 0.35 or 0)
            end

            for i = #activeLogRows, 1, -1 do
                if activeLogRows[i].dead then
                    table.remove(activeLogRows, i)
                end
            end
        end

        local showArrows = Config.WidgetManualArrows == true
        arrowLeft.Visible = showArrows
        arrowRight.Visible = showArrows
        if showArrows then
            local leftActive = false
            local rightActive = false

            if Config.HysteriaManualLeft then
                leftActive = true
            elseif Config.HysteriaManualRight then
                rightActive = true
            else
                local deg = (aaState and aaState.CurrentActiveYawDeg) or 0
                if deg > 20 and deg < 160 then
                    leftActive = true
                elseif deg < -20 and deg > -160 then
                    rightActive = true
                end
            end

            arrowLeft.ImageColor3 = leftActive and accentColor or COLOR_TEXT
            arrowLeft.ImageTransparency = 0
            arrowRight.ImageColor3 = rightActive and accentColor or COLOR_TEXT
            arrowRight.ImageTransparency = 0
        end

        local isShiftDown = S.UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or S.UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local ws = hum and hum.WalkSpeed or 20
        local slowedRatio = math.clamp(1 - (ws / 20), 0, 1)
        local targetSlow = isShiftDown and math.max(0.5, slowedRatio) or slowedRatio
        local slowActive = (Config.WidgetSlowed == true) and (isShiftDown or slowedRatio > 0.005)

        local slowAlpha = anima.condition(slowdownAlphaSlot, slowActive, -8, nil, dt)
        slowdownAmount = anima.lerp(slowdownAmount, slowActive and targetSlow or 0, 12, 0.002, dt)

        if slowAlpha > 0.005 then
            slowdown.Visible = true
            local p = math.clamp(slowdownAmount, 0, 1)
            local warn = mixColor(COLOR_TEXT, Color3.fromRGB(240, 60, 60), p)

            local slideY = math.floor((1 - slowAlpha) * -6 + 0.5)
            slowdown.Position = UDim2.new(0.5, -60, 0.5, slowBaseY + slideY)

            slowIconBox.BackgroundTransparency = 1 - (140 / 255) * slowAlpha
            slowEdge.BackgroundTransparency = 1 - slowAlpha
            slowWarnIcon.ImageColor3 = warn
            slowWarnIcon.ImageTransparency = 1 - slowAlpha

            slowTextBox.BackgroundTransparency = 1 - (96 / 255) * slowAlpha
            slowTitle.TextTransparency = 1 - ((p * 196 + 64) / 255) * slowAlpha

            slowPct.Text = string.format("%d%%", math.floor(p * 100 + 0.5))
            slowPct.TextColor3 = warn
            slowPct.TextTransparency = 1 - slowAlpha

            barBg.BackgroundTransparency = 1 - (32 / 255) * slowAlpha
            barFill.Size = UDim2.fromOffset(math.floor(67 * p + 0.5), 2)
            barFill.BackgroundTransparency = 1 - ((p * 196 + 58) / 255) * slowAlpha
        else
            slowdown.Visible = false
        end
    end
end)()

return UI.Window
