--[[
    ███╗   ███╗████████╗     ██████╗██╗     ██╗███████╗███╗   ██╗████████╗
    ████╗ ████║╚══██╔══╝    ██╔════╝██║     ██║██╔════╝████╗  ██║╚══██╔══╝
    ██╔████╔██║   ██║       ██║     ██║     ██║█████╗  ██╔██╗ ██║   ██║
    ██║╚██╔╝██║   ██║       ██║     ██║     ██║██╔══╝  ██║╚██╗██║   ██║
    ██║ ╚═╝ ██║   ██║       ╚██████╗███████╗██║███████╗██║ ╚████║   ██║
    ╚═╝     ╚═╝   ╚═╝        ╚═════╝╚══════╝╚═╝╚══════╝╚═╝  ╚═══╝   ╚═╝

    MT CLIENT - HUB FIX LAG
    ==================================================
    Executor  : Delta Executor
    Version   : 2.0.0
    Author    : MT Development
    ==================================================
]]

-- ==================================================
-- SERVICES
-- ==================================================
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local MarketService = game:GetService("MarketplaceService")
local Stats = game:GetService("Stats")
local Debris = game:GetService("Debris")
local Collection = game:GetService("CollectionService")
local Teams = game:GetService("Teams")

-- ==================================================
-- PLAYER / CLIENT VARS
-- ==================================================
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = Workspace.CurrentCamera

-- ==================================================
-- CONSTANTS
-- ==================================================
local VERSION = "2.0.0"
local AUTHOR = "MT Development"
local EXECUTOR = "Delta Executor"
local AUTO_SAVE_INTERVAL = 30
local FPS_UPDATE_INTERVAL = 1
local OPTIMIZE_INTERVAL = 5

-- ==================================================
-- TWEEN INFO
-- ==================================================
local TweenInfo_Default = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TweenInfo_Fast = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TweenInfo_Slow = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TweenInfo_Bounce = TweenInfo.new(0.4, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out)

-- ==================================================
-- COLORS
-- ==================================================
local Colors = {
    Primary = Color3.fromRGB(88, 101, 242),
    Secondary = Color3.fromRGB(120, 80, 240),
    Accent = Color3.fromRGB(0, 200, 255),
    Success = Color3.fromRGB(0, 200, 83),
    Warning = Color3.fromRGB(255, 193, 7),
    Error = Color3.fromRGB(255, 82, 82),
    Info = Color3.fromRGB(33, 150, 243),
    Dark = Color3.fromRGB(15, 15, 25),
    Darker = Color3.fromRGB(10, 10, 18),
    Light = Color3.fromRGB(240, 240, 250),
    White = Color3.fromRGB(255, 255, 255),
    Black = Color3.fromRGB(0, 0, 0),
    Glass = Color3.fromRGB(20, 20, 35),
    Text = Color3.fromRGB(200, 200, 215),
    TextDim = Color3.fromRGB(140, 140, 160),
    Card = Color3.fromRGB(25, 25, 40),
    Border = Color3.fromRGB(60, 60, 80),
    ToggleOn = Color3.fromRGB(0, 200, 83),
    ToggleOff = Color3.fromRGB(60, 60, 80),
    GradientStart = Color3.fromRGB(88, 101, 242),
    GradientEnd = Color3.fromRGB(120, 80, 240),
}

-- ==================================================
-- STATE
-- ==================================================
local State = {
    IsOpen = true,
    Theme = "Dark",
    Language = "English",
    Shader = "Default Roblox",
    AccentColor = Colors.Primary,
    Transparency = 0.15,
    UiScale = 1.0,
    AnimSpeed = 1.0,
    BlurEnabled = true,
    SoundEnabled = true,
    AutoSave = true,
    LoadLastConfig = true,
    ActiveToggles = {},
    ActiveShader = nil,
    WindowPosition = nil,
    WindowSize = nil,
    TimePlayed = 0,
    StartTime = tick(),
    LastOptimize = tick(),
    OptimizeLoop = nil,
    HomeLoop = nil,
    ShaderApplied = false,
    FixLagMaster = false,
    OriginalSettings = {},
    ToggleCallbacks = {},
}

-- ==================================================
-- TRANSLATIONS
-- ==================================================
local Translations = {
    English = {
        AppTitle = "MT CLIENT",
        AppSubtitle = "HUB FIX LAG",
        Home = "Home",
        FixLag = "Fix Lag",
        Shader = "Shader",
        Settings = "Settings",
        CurrentFPS = "Current FPS",
        RAMTotal = "RAM Total",
        RAMUsed = "RAM Used",
        RobloxMemory = "Roblox Memory",
        Ping = "Ping",
        Executor = "Executor",
        PlayerName = "Player Name",
        UserID = "User ID",
        GameName = "Game Name",
        PlaceID = "Place ID",
        TimePlayed = "Time Played",
        CurrentTime = "Current Time",
        BoostFPS = "BOOST FPS",
        FPSBoostEnabled = "FPS BOOST ENABLED",
        FPSBoostDisabled = "FPS BOOST DISABLED",
        FixLagMaster = "Fix Lag Master",
        RemoveTextures = "Remove Textures",
        RemoveDecals = "Remove Decals",
        RemoveSurfaceAppearance = "Remove SurfaceAppearance",
        RemoveSky = "Remove Sky",
        RemoveAtmosphere = "Remove Atmosphere",
        RemoveClouds = "Remove Clouds",
        RemoveShadows = "Remove Shadows",
        RemoveBloom = "Remove Bloom",
        RemoveSunRays = "Remove Sun Rays",
        RemoveBlur = "Remove Blur",
        RemoveColorCorrection = "Remove Color Correction",
        RemoveDepthOfField = "Remove Depth Of Field",
        RemoveParticleEffects = "Remove Particle Effects",
        RemoveFire = "Remove Fire",
        RemoveSmoke = "Remove Smoke",
        RemoveSparkles = "Remove Sparkles",
        RemoveExplosionEffects = "Remove Explosion Effects",
        RemoveTrails = "Remove Trails",
        RemoveBeams = "Remove Beams",
        RemoveHighlight = "Remove Highlight",
        RemoveNPCEffects = "Remove NPC Effects",
        RemoveAnimationEffects = "Remove Animation Effects",
        LowGraphics = "Low Graphics",
        BoosterFPS = "Booster FPS",
        GarbageCollector = "Garbage Collector",
        MemoryCleaner = "Memory Cleaner",
        AutoOptimize = "Auto Optimize",
        ExtremeFPSMode = "Extreme FPS Mode",
        MobileOptimization = "Mobile Optimization",
        RestoreOriginalGraphics = "Restore Original Graphics",
        DefaultRoblox = "Default Roblox",
        FPSShader = "FPS Shader",
        VibrantShader = "Vibrant Shader",
        BrightShader = "Bright Shader",
        DarkShader = "Dark Shader",
        UltraShader = "Ultra Shader",
        NightMode = "Night Mode",
        DayMode = "Day Mode",
        SunsetMode = "Sunset Mode",
        CartoonShader = "Cartoon Shader",
        RealisticShader = "Realistic Shader",
        Language = "Language",
        Search = "Search...",
        Appearance = "Appearance",
        Theme = "Theme",
        Dark = "Dark",
        Light = "Light",
        AMOLED = "AMOLED",
        AccentColor = "Accent Color",
        Transparency = "Transparency",
        UIScale = "UI Scale",
        AnimSpeed = "Animation Speed",
        Blur = "Blur",
        Sound = "Sound",
        SaveConfig = "Save Config",
        LoadConfig = "Load Config",
        NewConfig = "New Config",
        DeleteConfig = "Delete Config",
        RenameConfig = "Rename Config",
        ExportConfig = "Export Config",
        ImportConfig = "Import Config",
        AutoSave = "Auto Save",
        LoadLast = "Load Last Config",
        FeatureEnabled = "Feature Enabled",
        FeatureDisabled = "Feature Disabled",
        ConfigSaved = "Config Saved",
        ConfigLoaded = "Config Loaded",
        ConfigDeleted = "Config Deleted",
        ConfigExported = "Config Exported",
        ConfigImported = "Config Imported",
        SuccessMsg = "Success",
        WarningMsg = "Warning",
        ErrorMsg = "Error",
        InfoMsg = "Information",
        Close = "Close",
        NoConfigs = "No saved configs",
        EnterName = "Enter name...",
        ConfirmDelete = "Are you sure?",
        Yes = "Yes",
        No = "No",
        Restoring = "Restoring...",
        Active = "Active",
        Inactive = "Inactive",
        ON = "ON",
        OFF = "OFF",
        SearchLanguage = "Search language...",
        MobileOptimized = "Mobile Optimized",
        FPSBoosted = "FPS Boosted",
        ShaderAppliedMsg = "Shader Applied",
        ShaderRemoved = "Shader Removed",
        ConfigName = "Config Name",
    },
    Vietnamese = {
        AppTitle = "MT CLIENT",
        AppSubtitle = "HUB FIX LAG",
        Home = "Trang Ch\u1EE7",
        FixLag = "Fix Lag",
        Shader = "Shader",
        Settings = "C\u00E0i \u0110\u1EB7t",
        CurrentFPS = "FPS Hi\u1EC7n T\u1EA1i",
        RAMTotal = "RAM T\u1ED5ng",
        RAMUsed = "RAM \u0110\u00E3 D\u00F9ng",
        RobloxMemory = "B\u1ED9 Nh\u1EDB Roblox",
        Ping = "Ping",
        Executor = "Tr\u00ECnh Ch\u1EA1y",
        PlayerName = "T\u00EAn Ng\u01B0\u1EDDi Ch\u01A1i",
        UserID = "ID Ng\u01B0\u1EDDi D\u00F9ng",
        GameName = "T\u00EAn Game",
        PlaceID = "ID Place",
        TimePlayed = "Th\u1EDDi Gian Ch\u01A1i",
        CurrentTime = "Th\u1EDDi Gian Hi\u1EC7n T\u1EA1i",
        BoostFPS = "T\u0102NG FPS",
        FPSBoostEnabled = "\u0110\u00C3 B\u1EACT T\u0102NG FPS",
        FPSBoostDisabled = "\u0110\u00C3 T\u1EACT T\u0102NG FPS",
        FixLagMaster = "Fix Lag Ch\u00EDnh",
        RemoveTextures = "X\u00F3a Textures",
        RemoveDecals = "X\u00F3a Decals",
        RemoveSurfaceAppearance = "X\u00F3a SurfaceAppearance",
        RemoveSky = "X\u00F3a B\u1EA7u Tr\u1EDDi",
        RemoveAtmosphere = "X\u00F3a Kh\u00ED Quy\u1EC3n",
        RemoveClouds = "X\u00F3a M\u00E2y",
        RemoveShadows = "X\u00F3a B\u00F3ng",
        RemoveBloom = "X\u00F3a Bloom",
        RemoveSunRays = "X\u00F3a Tia N\u1EAFng",
        RemoveBlur = "X\u00F3a L\u00E0m M\u1EDD",
        RemoveColorCorrection = "X\u00F3a Ch\u1EC9nh M\u00E0u",
        RemoveDepthOfField = "X\u00F3a \u0110\u1ED9 S\u00E2u",
        RemoveParticleEffects = "X\u00F3a Hi\u1EC7u \u1EE8ng H\u1EA1t",
        RemoveFire = "X\u00F3a L\u1EEDa",
        RemoveSmoke = "X\u00F3a Kh\u00F3i",
        RemoveSparkles = "X\u00F3a L\u1EA5p L\u00E1nh",
        RemoveExplosionEffects = "X\u00F3a Hi\u1EC7u \u1EE8ng N\u1ED5",
        RemoveTrails = "X\u00F3a \u0110\u01B0\u1EDDng M\u00F2n",
        RemoveBeams = "X\u00F3a Tia S\u00E1ng",
        RemoveHighlight = "X\u00F3a L\u00E0m N\u1ED5i B\u1EADt",
        RemoveNPCEffects = "X\u00F3a Hi\u1EC7u \u1EE8ng NPC",
        RemoveAnimationEffects = "X\u00F3a Hi\u1EC7u \u1EE8ng Ho\u1EA1t \u1EA2nh",
        LowGraphics = "\u0110\u1ED3 H\u1ECDa Th\u1EA5p",
        BoosterFPS = "T\u0103ng FPS",
        GarbageCollector = "D\u1ECDn R\u00E1c",
        MemoryCleaner = "D\u1ECDn B\u1ED9 Nh\u1EDB",
        AutoOptimize = "T\u1EF1 \u0110\u1ED9ng T\u1ED1i \u01AFu",
        ExtremeFPSMode = "Ch\u1EBF \u0110\u1ED9 FPS C\u1EF1c \u0110\u1EA1i",
        MobileOptimization = "T\u1ED1i \u01AFu Di \u0110\u1ED9ng",
        RestoreOriginalGraphics = "Kh\u00F4i Ph\u1EE5c \u0110\u1ED3 H\u1ECDa",
        DefaultRoblox = "Roblox M\u1EB7c \u0110\u1ECBnh",
        FPSShader = "Shader FPS",
        VibrantShader = "Shader S\u1ED1ng \u0110\u1ED9ng",
        BrightShader = "Shader S\u00E1ng",
        DarkShader = "Shader T\u1ED1i",
        UltraShader = "Shader Si\u00EAu",
        NightMode = "Ch\u1EBF \u0110\u1ED9 T\u1ED1i",
        DayMode = "Ch\u1EBF \u0110\u1ED9 Ng\u00E0y",
        SunsetMode = "Ch\u1EBF \u0110\u1ED9 Ho\u00E0ng H\u00F4n",
        CartoonShader = "Shader Ho\u1EA1t H\u00ECnh",
        RealisticShader = "Shader Ch\u00E2n Th\u1EF1c",
        Language = "Ng\u00F4n Ng\u1EEF",
        Search = "T\u00ECm ki\u1EBFm...",
        Appearance = "Giao Di\u1EC7n",
        Theme = "Ch\u1EE7 \u0110\u1EC1",
        Dark = "T\u1ED1i",
        Light = "S\u00E1ng",
        AMOLED = "AMOLED",
        AccentColor = "M\u00E0u Nh\u1EA5n",
        Transparency = "\u0110\u1ED9 Trong Su\u1ED1t",
        UIScale = "T\u1EF7 L\u1EC7 UI",
        AnimSpeed = "T\u1ED1c \u0110\u1ED9 Ho\u1EA1t \u1EA2nh",
        Blur = "L\u00E0m M\u1EDD",
        Sound = "\u00C2m Thanh",
        SaveConfig = "L\u01B0u C\u1EA5u H\u00ECnh",
        LoadConfig = "T\u1EA3i C\u1EA5u H\u00ECnh",
        NewConfig = "C\u1EA5u H\u00ECnh M\u1EDBi",
        DeleteConfig = "X\u00F3a C\u1EA5u H\u00ECnh",
        RenameConfig = "\u0110\u1ED5i T\u00EAn",
        ExportConfig = "Xu\u1EA5t C\u1EA5u H\u00ECnh",
        ImportConfig = "Nh\u1EADp C\u1EA5u H\u00ECnh",
        AutoSave = "T\u1EF1 \u0110\u1ED9ng L\u01B0u",
        LoadLast = "T\u1EA3i C\u1EA5u H\u00ECnh Cu\u1ED1i",
        FeatureEnabled = "\u0110\u00E3 B\u1EADt T\u00EDnh N\u0103ng",
        FeatureDisabled = "\u0110\u00E3 T\u1EACT T\u00EDnh N\u0103ng",
        ConfigSaved = "\u0110\u00E3 L\u01B0u C\u1EA5u H\u00ECnh",
        ConfigLoaded = "\u0110\u00E3 T\u1EA3i C\u1EA5u H\u00ECnh",
        ConfigDeleted = "\u0110\u00E3 X\u00F3a C\u1EA5u H\u00ECnh",
        ConfigExported = "\u0110\u00E3 Xu\u1EA5t C\u1EA5u H\u00ECnh",
        ConfigImported = "\u0110\u00E3 Nh\u1EADp C\u1EA5u H\u00ECnh",
        SuccessMsg = "Th\u00E0nh C\u00F4ng",
        WarningMsg = "C\u1EA3nh B\u00E1o",
        ErrorMsg = "L\u1ED7i",
        InfoMsg = "Th\u00F4ng Tin",
        Close = "\u0110\u00F3ng",
        NoConfigs = "Kh\u00F4ng c\u00F3 c\u1EA5u h\u00ECnh",
        EnterName = "Nh\u1EADp t\u00EAn...",
        ConfirmDelete = "B\u1EA1n c\u00F3 ch\u1EAFc?",
        Yes = "C\u00F3",
        No = "Kh\u00F4ng",
        Restoring = "\u0110ang kh\u00F4i ph\u1EE5c...",
        Active = "Ho\u1EA1t \u0110\u1ED9ng",
        Inactive = "Kh\u00F4ng Ho\u1EA1t \u0110\u1ED9ng",
        ON = "B\u1EACT",
        OFF = "T\u1EACT",
        SearchLanguage = "T\u00ECm ng\u00F4n ng\u1EEF...",
        MobileOptimized = "\u0110\u00E3 T\u1ED1i \u01AFu Di \u0110\u1ED9ng",
        FPSBoosted = "\u0110\u00E3 T\u0103ng FPS",
        ShaderAppliedMsg = "\u0110\u00E3 \u00C1p D\u1EE5ng Shader",
        ShaderRemoved = "\u0110\u00E3 X\u00F3a Shader",
        ConfigName = "T\u00EAn C\u1EA5u H\u00ECnh",
    },
}
    Thai = {
        AppTitle = "MT CLIENT",
        AppSubtitle = "HUB FIX LAG",
        Home = "\u0E2B\u0E19\u0E49\u0E32\u0E41\u0E23\u0E01",
        FixLag = "\u0E41\u0E01\u0E49\u0E41\u0E25\u0E47\u0E01",
        Shader = "\u0E40\u0E0A\u0E40\u0E14\u0E2D\u0E23\u0E4C",
        Settings = "\u0E15\u0E31\u0E49\u0E07\u0E04\u0E48\u0E32",
        CurrentFPS = "FPS \u0E1B\u0E31\u0E08\u0E08\u0E38\u0E1A\u0E31\u0E19",
        RAMTotal = "RAM \u0E17\u0E31\u0E49\u0E07\u0E2B\u0E21\u0E14",
        RAMUsed = "RAM \u0E17\u0E35\u0E48\u0E43\u0E0A\u0E49",
        RobloxMemory = "\u0E2B\u0E19\u0E48\u0E27\u0E22\u0E04\u0E27\u0E32\u0E21\u0E08\u0E33 Roblox",
        Ping = "\u0E1B\u0E34\u0E07",
        Executor = "\u0E15\u0E31\u0E27\u0E40\u0E23\u0E35\u0E22\u0E01\u0E43\u0E0A\u0E49",
        PlayerName = "\u0E0A\u0E37\u0E48\u0E2D\u0E1C\u0E39\u0E49\u0E40\u0E25\u0E48\u0E19",
        UserID = "\u0E23\u0E2B\u0E31\u0E2A\u0E1C\u0E39\u0E49\u0E43\u0E0A\u0E49",
        GameName = "\u0E0A\u0E37\u0E48\u0E2D\u0E40\u0E01\u0E21",
        PlaceID = "\u0E23\u0E2B\u0E31\u0E2A\u0E2A\u0E16\u0E32\u0E19\u0E17\u0E35\u0E48",
        TimePlayed = "\u0E40\u0E27\u0E25\u0E32\u0E40\u0E25\u0E48\u0E19",
        CurrentTime = "\u0E40\u0E27\u0E25\u0E32\u0E1B\u0E31\u0E08\u0E08\u0E38\u0E1A\u0E31\u0E19",
        BoostFPS = "\u0E40\u0E1E\u0E34\u0E48\u0E21 FPS",
        FPSBoostEnabled = "\u0E40\u0E1B\u0E34\u0E14\u0E43\u0E0A\u0E49\u0E07\u0E32\u0E19\u0E40\u0E1E\u0E34\u0E48\u0E21 FPS \u0E41\u0E25\u0E49\u0E27",
        FPSBoostDisabled = "\u0E1B\u0E34\u0E14\u0E43\u0E0A\u0E49\u0E07\u0E32\u0E19\u0E40\u0E1E\u0E34\u0E48\u0E21 FPS \u0E41\u0E25\u0E49\u0E27",
        FixLagMaster = "\u0E41\u0E01\u0E49\u0E41\u0E25\u0E47\u0E01\u0E2B\u0E25\u0E31\u0E01",
        RemoveTextures = "\u0E25\u0E1A\u0E1E\u0E37\u0E49\u0E19\u0E1C\u0E34\u0E27",
        RemoveDecals = "\u0E25\u0E1A\u0E25\u0E32\u0E22\u0E15\u0E01\u0E41\u0E15\u0E48\u0E07",
        RemoveSurfaceAppearance = "\u0E25\u0E1A\u0E25\u0E31\u0E01\u0E29\u0E13\u0E30\u0E1E\u0E37\u0E49\u0E19\u0E1C\u0E34\u0E27",
        RemoveSky = "\u0E25\u0E1A\u0E17\u0E49\u0E2D\u0E07\u0E1F\u0E49\u0E32",
        RemoveAtmosphere = "\u0E25\u0E1A\u0E1A\u0E23\u0E23\u0E22\u0E32\u0E01\u0E32\u0E28",
        RemoveClouds = "\u0E25\u0E1A\u0E40\u0E21\u0E06",
        RemoveShadows = "\u0E25\u0E1A\u0E40\u0E07\u0E32",
        RemoveBloom = "\u0E25\u0E1A Bloom",
        RemoveSunRays = "\u0E25\u0E1A\u0E41\u0E2A\u0E07\u0E41\u0E14\u0E14",
        RemoveBlur = "\u0E25\u0E1A\u0E04\u0E27\u0E32\u0E21\u0E40\u0E1A\u0E25\u0E2D",
        RemoveColorCorrection = "\u0E25\u0E1A\u0E01\u0E32\u0E23\u0E1B\u0E23\u0E31\u0E1A\u0E2A\u0E35",
        RemoveDepthOfField = "\u0E25\u0E1A\u0E04\u0E27\u0E32\u0E21\u0E25\u0E36\u0E01\u0E02\u0E2D\u0E07\u0E20\u0E32\u0E1E",
        RemoveParticleEffects = "\u0E25\u0E1A\u0E40\u0E2D\u0E1F\u0E40\u0E1F\u0E01\u0E15\u0E4C\u0E2D\u0E19\u0E38\u0E20\u0E32\u0E04",
        RemoveFire = "\u0E25\u0E1A\u0E44\u0E1F",
        RemoveSmoke = "\u0E25\u0E1A\u0E04\u0E27\u0E31\u0E19",
        RemoveSparkles = "\u0E25\u0E1B\u0E23\u0E30\u0E01\u0E32\u0E22",
        RemoveExplosionEffects = "\u0E25\u0E1A\u0E40\u0E2D\u0E1F\u0E40\u0E1F\u0E01\u0E15\u0E4C\u0E23\u0E30\u0E40\u0E1A\u0E34\u0E14",
        RemoveTrails = "\u0E25\u0E1A\u0E23\u0E2D\u0E22\u0E17\u0E32\u0E07",
        RemoveBeams = "\u0E25\u0E1A\u0E25\u0E33\u0E41\u0E2A\u0E07",
        RemoveHighlight = "\u0E25\u0E1A\u0E44\u0E2E\u0E44\u0E25\u0E15\u0E4C",
        RemoveNPCEffects = "\u0E25\u0E1A\u0E40\u0E2D\u0E1F\u0E40\u0E1F\u0E01\u0E15\u0E4C NPC",
        RemoveAnimationEffects = "\u0E25\u0E1A\u0E40\u0E2D\u0E1F\u0E40\u0E1F\u0E01\u0E15\u0E4C\u0E41\u0E2D\u0E19\u0E34\u0E40\u0E21\u0E0A\u0E31\u0E19",
        LowGraphics = "\u0E01\u0E23\u0E32\u0E1F\u0E34\u0E01\u0E15\u0E48\u0E33",
        BoosterFPS = "\u0E40\u0E1E\u0E34\u0E48\u0E21 FPS",
        GarbageCollector = "\u0E40\u0E01\u0E47\u0E1A\u0E02\u0E22\u0E30",
        MemoryCleaner = "\u0E17\u0E33\u0E04\u0E27\u0E32\u0E21\u0E2A\u0E30\u0E2D\u0E32\u0E14\u0E2B\u0E19\u0E48\u0E27\u0E22\u0E04\u0E27\u0E32\u0E21\u0E08\u0E33",
        AutoOptimize = "\u0E1B\u0E23\u0E31\u0E1A\u0E41\u0E15\u0E48\u0E07\u0E2D\u0E31\u0E15\u0E42\u0E19\u0E21\u0E31\u0E15\u0E34",
        ExtremeFPSMode = "\u0E42\u0E2B\u0E21\u0E14 FPS \u0E2A\u0E39\u0E07\u0E2A\u0E38\u0E14",
        MobileOptimization = "\u0E40\u0E1E\u0E34\u0E48\u0E21\u0E1B\u0E23\u0E30\u0E2A\u0E34\u0E17\u0E18\u0E34\u0E20\u0E32\u0E1E\u0E21\u0E37\u0E2D\u0E16\u0E37\u0E2D",
        RestoreOriginalGraphics = "\u0E04\u0E37\u0E19\u0E04\u0E48\u0E32\u0E01\u0E23\u0E32\u0E1F\u0E34\u0E01\u0E40\u0E14\u0E34\u0E21",
        DefaultRoblox = "Roblox \u0E40\u0E23\u0E34\u0E48\u0E21\u0E15\u0E49\u0E19",
        FPSShader = "\u0E40\u0E0A\u0E40\u0E14\u0E2D\u0E23\u0E4C FPS",
        VibrantShader = "\u0E40\u0E0A\u0E40\u0E14\u0E2D\u0E23\u0E4C\u0E2A\u0E14\u0E43\u0E2A",
        BrightShader = "\u0E40\u0E0A\u0E40\u0E14\u0E2D\u0E23\u0E4C\u0E2A\u0E27\u0E48\u0E32\u0E07",
        DarkShader = "\u0E40\u0E0A\u0E40\u0E14\u0E2D\u0E23\u0E4C\u0E21\u0E37\u0E14",
        UltraShader = "\u0E40\u0E0A\u0E40\u0E14\u0E2D\u0E23\u0E4C\u0E2D\u0E31\u0E25\u0E15\u0E23\u0E32",
        NightMode = "\u0E42\u0E2B\u0E21\u0E14\u0E01\u0E25\u0E32\u0E07\u0E04\u0E37\u0E19",
        DayMode = "\u0E42\u0E2B\u0E21\u0E14\u0E01\u0E25\u0E32\u0E07\u0E27\u0E31\u0E19",
        SunsetMode = "\u0E42\u0E2B\u0E21\u0E14\u0E1E\u0E23\u0E30\u0E2D\u0E32\u0E17\u0E34\u0E15\u0E22\u0E4C\u0E15\u0E01",
        CartoonShader = "\u0E40\u0E0A\u0E40\u0E14\u0E2D\u0E23\u0E4C\u0E01\u0E32\u0E23\u0E4C\u0E15\u0E39\u0E19",
        RealisticShader = "\u0E40\u0E0A\u0E40\u0E14\u0E2D\u0E23\u0E4C\u0E2A\u0E21\u0E08\u0E23\u0E34\u0E07",
        Language = "\u0E20\u0E32\u0E29\u0E32",
        Search = "\u0E04\u0E49\u0E19\u0E2B\u0E32...",
        Appearance = "\u0E25\u0E31\u0E01\u0E29\u0E13\u0E30",
        Theme = "\u0E18\u0E35\u0E21",
        Dark = "\u0E21\u0E37\u0E14",
        Light = "\u0E2A\u0E27\u0E48\u0E32\u0E07",
        AMOLED = "AMOLED",
        AccentColor = "\u0E2A\u0E35\u0E40\u0E19\u0E49\u0E19",
        Transparency = "\u0E04\u0E27\u0E32\u0E21\u0E42\u0E1B\u0E23\u0E48\u0E07\u0E43\u0E2A",
        UIScale = "\u0E02\u0E19\u0E32\u0E14 UI",
        AnimSpeed = "\u0E04\u0E27\u0E32\u0E21\u0E40\u0E23\u0E47\u0E27\u0E2D\u0E19\u0E34\u0E40\u0E21\u0E0A\u0E31\u0E19",
        Blur = "\u0E40\u0E1A\u0E25\u0E2D",
        Sound = "\u0E40\u0E2A\u0E35\u0E22\u0E07",
        SaveConfig = "\u0E1A\u0E31\u0E19\u0E17\u0E36\u0E01\u0E01\u0E32\u0E23\u0E15\u0E31\u0E49\u0E07\u0E04\u0E48\u0E32",
        LoadConfig = "\u0E42\u0E2B\u0E25\u0E14\u0E01\u0E32\u0E23\u0E15\u0E31\u0E49\u0E07\u0E04\u0E48\u0E32",
        NewConfig = "\u0E15\u0E31\u0E49\u0E07\u0E04\u0E48\u0E32\u0E43\u0E2B\u0E21\u0E48",
        DeleteConfig = "\u0E25\u0E1A\u0E01\u0E32\u0E23\u0E15\u0E31\u0E49\u0E07\u0E04\u0E48\u0E32",
        RenameConfig = "\u0E40\u0E1B\u0E25\u0E35\u0E48\u0E22\u0E19\u0E0A\u0E37\u0E48\u0E2D",
        ExportConfig = "\u0E2A\u0E48\u0E07\u0E2D\u0E2D\u0E01",
        ImportConfig = "\u0E19\u0E33\u0E40\u0E02\u0E49\u0E32",
        AutoSave = "\u0E1A\u0E31\u0E19\u0E17\u0E36\u0E01\u0E2D\u0E31\u0E15\u0E42\u0E19\u0E21\u0E31\u0E15\u0E34",
        LoadLast = "\u0E42\u0E2B\u0E25\u0E14\u0E01\u0E32\u0E23\u0E15\u0E31\u0E49\u0E07\u0E04\u0E48\u0E32\u0E25\u0E48\u0E32\u0E2A\u0E38\u0E14",
        FeatureEnabled = "\u0E40\u0E1B\u0E34\u0E14\u0E43\u0E0A\u0E49\u0E07\u0E32\u0E19\u0E04\u0E38\u0E13\u0E2A\u0E21\u0E1A\u0E31\u0E15\u0E34",
        FeatureDisabled = "\u0E1B\u0E34\u0E14\u0E43\u0E0A\u0E49\u0E07\u0E32\u0E19\u0E04\u0E38\u0E13\u0E2A\u0E21\u0E1A\u0E31\u0E15\u0E34",
        ConfigSaved = "\u0E1A\u0E31\u0E19\u0E17\u0E36\u0E01\u0E01\u0E32\u0E23\u0E15\u0E31\u0E49\u0E07\u0E04\u0E48\u0E32\u0E41\u0E25\u0E49\u0E27",
        ConfigLoaded = "\u0E42\u0E2B\u0E25\u0E14\u0E01\u0E32\u0E23\u0E15\u0E31\u0E49\u0E07\u0E04\u0E48\u0E32\u0E41\u0E25\u0E49\u0E27",
        ConfigDeleted = "\u0E25\u0E1A\u0E01\u0E32\u0E23\u0E15\u0E31\u0E49\u0E07\u0E04\u0E48\u0E32\u0E41\u0E25\u0E49\u0E27",
        ConfigExported = "\u0E2A\u0E48\u0E07\u0E2D\u0E2D\u0E01\u0E01\u0E32\u0E23\u0E15\u0E31\u0E49\u0E07\u0E04\u0E48\u0E32\u0E41\u0E25\u0E49\u0E27",
        ConfigImported = "\u0E19\u0E33\u0E40\u0E02\u0E49\u0E32\u0E01\u0E32\u0E23\u0E15\u0E31\u0E49\u0E07\u0E04\u0E48\u0E32\u0E41\u0E25\u0E49\u0E27",
        SuccessMsg = "\u0E2A\u0E33\u0E40\u0E23\u0E47\u0E08",
        WarningMsg = "\u0E04\u0E33\u0E40\u0E15\u0E37\u0E2D\u0E19",
        ErrorMsg = "\u0E02\u0E49\u0E2D\u0E1C\u0E34\u0E14\u0E1E\u0E25\u0E32\u0E14",
        InfoMsg = "\u0E02\u0E49\u0E2D\u0E21\u0E39\u0E25",
        Close = "\u0E1B\u0E34\u0E14",
        NoConfigs = "\u0E44\u0E21\u0E48\u0E21\u0E35\u0E01\u0E32\u0E23\u0E15\u0E31\u0E49\u0E07\u0E04\u0E48\u0E32",
        EnterName = "\u0E43\u0E2A\u0E48\u0E0A\u0E37\u0E48\u0E2D...",
        ConfirmDelete = "\u0E04\u0E38\u0E13\u0E41\u0E19\u0E48\u0E43\u0E08?",
        Yes = "\u0E43\u0E0A\u0E48",
        No = "\u0E44\u0E21\u0E48",
        Restoring = "\u0E01\u0E33\u0E25\u0E31\u0E07\u0E04\u0E37\u0E19\u0E04\u0E48\u0E32...",
        Active = "\u0E40\u0E1B\u0E34\u0E14",
        Inactive = "\u0E1B\u0E34\u0E14",
        ON = "\u0E40\u0E1B\u0E34\u0E14",
        OFF = "\u0E1B\u0E34\u0E14",
        SearchLanguage = "\u0E04\u0E49\u0E19\u0E2B\u0E32\u0E20\u0E32\u0E29\u0E32...",
        MobileOptimized = "\u0E1B\u0E23\u0E31\u0E1A\u0E41\u0E15\u0E48\u0E07\u0E21\u0E37\u0E2D\u0E16\u0E37\u0E2D",
        FPSBoosted = "\u0E40\u0E1E\u0E34\u0E48\u0E21 FPS \u0E41\u0E25\u0E49\u0E27",
        ShaderAppliedMsg = "\u0E43\u0E0A\u0E49\u0E40\u0E0A\u0E40\u0E14\u0E2D\u0E23\u0E4C\u0E41\u0E25\u0E49\u0E27",
        ShaderRemoved = "\u0E25\u0E1A\u0E40\u0E0A\u0E40\u0E14\u0E2D\u0E23\u0E4C\u0E41\u0E25\u0E49\u0E27",
        ConfigName = "\u0E0A\u0E37\u0E48\u0E2D\u0E01\u0E32\u0E23\u0E15\u0E31\u0E49\u0E07\u0E04\u0E48\u0E32",
    },
}
    Chinese = {
        AppTitle = "MT CLIENT",
        AppSubtitle = "HUB FIX LAG",
        Home = "\u4E3B\u9875",
        FixLag = "\u4FEE\u590D\u5361\u987F",
        Shader = "\u7740\u8272\u5668",
        Settings = "\u8BBE\u7F6E",
        CurrentFPS = "\u5F53\u524DFPS",
        RAMTotal = "\u603B\u5185\u5B58",
        RAMUsed = "\u5DF2\u7528\u5185\u5B58",
        RobloxMemory = "Roblox\u5185\u5B58",
        Ping = "\u5EF6\u8FDF",
        Executor = "\u6267\u884C\u5668",
        PlayerName = "\u73A9\u5BB6\u540D",
        UserID = "\u7528\u6237ID",
        GameName = "\u6E38\u620F\u540D",
        PlaceID = "\u5730\u70B9ID",
        TimePlayed = "\u6E38\u620F\u65F6\u95F4",
        CurrentTime = "\u5F53\u524D\u65F6\u95F4",
        BoostFPS = "\u63D0\u5347FPS",
        FPSBoostEnabled = "FPS\u63D0\u5347\u5DF2\u542F\u7528",
        FPSBoostDisabled = "FPS\u63D0\u5347\u5DF2\u7981\u7528",
        FixLagMaster = "\u5361\u987F\u4FEE\u590D\u4E3B\u63A7",
        RemoveTextures = "\u79FB\u9664\u7EB9\u7406",
        RemoveDecals = "\u79FB\u9664\u8D34\u82B1",
        RemoveSurfaceAppearance = "\u79FB\u9664\u8868\u9762\u5916\u89C2",
        RemoveSky = "\u79FB\u9664\u5929\u7A7A",
        RemoveAtmosphere = "\u79FB\u9664\u5927\u6C14",
        RemoveClouds = "\u79FB\u9664\u4E91\u6735",
        RemoveShadows = "\u79FB\u9664\u9634\u5F71",
        RemoveBloom = "\u79FB\u9664\u6CDB\u5149",
        RemoveSunRays = "\u79FB\u9664\u592A\u9633\u5149",
        RemoveBlur = "\u79FB\u9664\u6A21\u7CCA",
        RemoveColorCorrection = "\u79FB\u9664\u8272\u5F69\u6821\u6B63",
        RemoveDepthOfField = "\u79FB\u9664\u666F\u6DF1",
        RemoveParticleEffects = "\u79FB\u9664\u7C92\u5B50\u6548\u679C",
        RemoveFire = "\u79FB\u9664\u706B\u7130",
        RemoveSmoke = "\u79FB\u9664\u70DF\u96FE",
        RemoveSparkles = "\u79FB\u9664\u95EA\u5149",
        RemoveExplosionEffects = "\u79FB\u9664\u7206\u70B8\u6548\u679C",
        RemoveTrails = "\u79FB\u9664\u8F68\u8FF9",
        RemoveBeams = "\u79FB\u9664\u5149\u675F",
        RemoveHighlight = "\u79FB\u9664\u9AD8\u4EAE",
        RemoveNPCEffects = "\u79FB\u9664NPC\u6548\u679C",
        RemoveAnimationEffects = "\u79FB\u9664\u52A8\u753B\u6548\u679C",
        LowGraphics = "\u4F4E\u753B\u8D28",
        BoosterFPS = "FPS\u589E\u5F3A",
        GarbageCollector = "\u5783\u573E\u56DE\u6536",
        MemoryCleaner = "\u5185\u5B58\u6E05\u7406",
        AutoOptimize = "\u81EA\u52A8\u4F18\u5316",
        ExtremeFPSMode = "\u6781\u9650FPS\u6A21\u5F0F",
        MobileOptimization = "\u79FB\u52A8\u7AEF\u4F18\u5316",
        RestoreOriginalGraphics = "\u6062\u590D\u539F\u59CB\u753B\u8D28",
        DefaultRoblox = "\u9ED8\u8BA4Roblox",
        FPSShader = "FPS\u7740\u8272\u5668",
        VibrantShader = "\u9C9C\u8273\u7740\u8272\u5668",
        BrightShader = "\u660E\u4EAE\u7740\u8272\u5668",
        DarkShader = "\u6697\u8272\u7740\u8272\u5668",
        UltraShader = "\u6781\u81F4\u7740\u8272\u5668",
        NightMode = "\u591C\u95F4\u6A21\u5F0F",
        DayMode = "\u65E5\u95F4\u6A21\u5F0F",
        SunsetMode = "\u65E5\u843D\u6A21\u5F0F",
        CartoonShader = "\u5361\u901A\u7740\u8272\u5668",
        RealisticShader = "\u771F\u5B9E\u7740\u8272\u5668",
        Language = "\u8BED\u8A00",
        Search = "\u641C\u7D22...",
        Appearance = "\u5916\u89C2",
        Theme = "\u4E3B\u9898",
        Dark = "\u6DF1\u8272",
        Light = "\u6D45\u8272",
        AMOLED = "AMOLED",
        AccentColor = "\u5F3A\u8C03\u8272",
        Transparency = "\u900F\u660E\u5EA6",
        UIScale = "UI\u7F29\u653E",
        AnimSpeed = "\u52A8\u753B\u901F\u5EA6",
        Blur = "\u6A21\u7CCA",
        Sound = "\u97F3\u6548",
        SaveConfig = "\u4FDD\u5B58\u914D\u7F6E",
        LoadConfig = "\u52A0\u8F7D\u914D\u7F6E",
        NewConfig = "\u65B0\u5EFA\u914D\u7F6E",
        DeleteConfig = "\u5220\u9664\u914D\u7F6E",
        RenameConfig = "\u91CD\u547D\u540D\u914D\u7F6E",
        ExportConfig = "\u5BFC\u51FA\u914D\u7F6E",
        ImportConfig = "\u5BFC\u5165\u914D\u7F6E",
        AutoSave = "\u81EA\u52A8\u4FDD\u5B58",
        LoadLast = "\u52A0\u8F7D\u4E0A\u6B21\u914D\u7F6E",
        FeatureEnabled = "\u529F\u80FD\u5DF2\u542F\u7528",
        FeatureDisabled = "\u529F\u80FD\u5DF2\u7981\u7528",
        ConfigSaved = "\u914D\u7F6E\u5DF2\u4FDD\u5B58",
        ConfigLoaded = "\u914D\u7F6E\u5DF2\u52A0\u8F7D",
        ConfigDeleted = "\u914D\u7F6E\u5DF2\u5220\u9664",
        ConfigExported = "\u914D\u7F6E\u5DF2\u5BFC\u51FA",
        ConfigImported = "\u914D\u7F6E\u5DF2\u5BFC\u5165",
        SuccessMsg = "\u6210\u529F",
        WarningMsg = "\u8B66\u544A",
        ErrorMsg = "\u9519\u8BEF",
        InfoMsg = "\u4FE1\u606F",
        Close = "\u5173\u95ED",
        NoConfigs = "\u6CA1\u6709\u4FDD\u5B58\u7684\u914D\u7F6E",
        EnterName = "\u8F93\u5165\u540D\u79F0...",
        ConfirmDelete = "\u786E\u5B9A\u5220\u9664\uFF1F",
        Yes = "\u662F",
        No = "\u5426",
        Restoring = "\u6062\u590D\u4E2D...",
        Active = "\u5DF2\u6FC0\u6D3B",
        Inactive = "\u672A\u6FC0\u6D3B",
        ON = "\u5F00",
        OFF = "\u5173",
        SearchLanguage = "\u641C\u7D22\u8BED\u8A00...",
        MobileOptimized = "\u79FB\u52A8\u7AEF\u5DF2\u4F18\u5316",
        FPSBoosted = "FPS\u5DF2\u63D0\u5347",
        ShaderAppliedMsg = "\u7740\u8272\u5668\u5DF2\u5E94\u7528",
        ShaderRemoved = "\u7740\u8272\u5668\u5DF2\u79FB\u9664",
        ConfigName = "\u914D\u7F6E\u540D\u79F0",
    },
}
    Japanese = {
        AppTitle = "MT CLIENT"; AppSubtitle = "HUB FIX LAG"; Home = "\u30DB\u30FC\u30E0"; FixLag = "\u30E9\u30B0\u4FEE\u6B63";
        Shader = "\u30B7\u30A7\u30FC\u30C0\u30FC"; Settings = "\u8A2D\u5B9A"; CurrentFPS = "\u73FE\u5728\u306EFPS";
        RAMTotal = "RAM\u5408\u8A08"; RAMUsed = "\u4F7F\u7528\u4E2DRAM"; RobloxMemory = "Roblox\u30E1\u30E2\u30EA";
        Ping = "Ping"; Executor = "\u5B9F\u884C\u74B0\u5883"; PlayerName = "\u30D7\u30EC\u30A4\u30E4\u30FC\u540D";
        UserID = "\u30E6\u30FC\u30B6\u30FCID"; GameName = "\u30B2\u30FC\u30E0\u540D"; PlaceID = "\u30D7\u30EC\u30A4\u30B9ID";
        TimePlayed = "\u30D7\u30EC\u30A4\u6642\u9593"; CurrentTime = "\u73FE\u5728\u6642\u523B"; BoostFPS = "FPS\u30D6\u30FC\u30B9\u30C8";
        FPSBoostEnabled = "FPS\u30D6\u30FC\u30B9\u30C8\u6709\u52B9\u5316"; FPSBoostDisabled = "FPS\u30D6\u30FC\u30B9\u30C8\u7121\u52B9\u5316";
        FixLagMaster = "\u30E9\u30B0\u4FEE\u6B63\u30DE\u30B9\u30BF\u30FC"; RemoveTextures = "\u30C6\u30AF\u30B9\u30C1\u30E3\u524A\u9664";
        RemoveDecals = "\u30C7\u30AB\u30FC\u30EB\u524A\u9664"; RemoveSurfaceAppearance = "\u8868\u9762\u5916\u89B3\u524A\u9664";
        RemoveSky = "\u7A7A\u524A\u9664"; RemoveAtmosphere = "\u5927\u6C17\u524A\u9664"; RemoveClouds = "\u96F2\u524A\u9664";
        RemoveShadows = "\u5F71\u524A\u9664"; RemoveBloom = "\u30D6\u30EB\u30FC\u30E0\u524A\u9664"; RemoveSunRays = "\u592A\u967D\u5149\u7DDA\u524A\u9664";
        RemoveBlur = "\u307C\u304B\u3057\u524A\u9664"; RemoveColorCorrection = "\u8272\u88DC\u6B63\u524A\u9664";
        RemoveDepthOfField = "\u88AB\u5199\u754C\u6DF1\u5EA6\u524A\u9664"; RemoveParticleEffects = "\u30D1\u30FC\u30C6\u30A3\u30AF\u30EB\u52B9\u679C\u524A\u9664";
        RemoveFire = "\u706B\u524A\u9664"; RemoveSmoke = "\u7159\u524A\u9664"; RemoveSparkles = "\u304D\u3089\u3081\u304D\u524A\u9664";
        RemoveExplosionEffects = "\u7206\u767A\u52B9\u679C\u524A\u9664"; RemoveTrails = "\u8ECC\u8DE1\u524A\u9664"; RemoveBeams = "\u30D3\u30FC\u30E0\u524A\u9664";
        RemoveHighlight = "\u30CF\u30A4\u30E9\u30A4\u30C8\u524A\u9664"; RemoveNPCEffects = "NPC\u52B9\u679C\u524A\u9664";
        RemoveAnimationEffects = "\u30A2\u30CB\u30E1\u52B9\u679C\u524A\u9664"; LowGraphics = "\u4F4E\u30B0\u30E9\u30D5\u30A3\u30C3\u30AF";
        BoosterFPS = "FPS\u30D6\u30FC\u30B9\u30BF\u30FC"; GarbageCollector = "\u30AC\u30D9\u30FC\u30B8\u30B3\u30EC\u30AF\u30BF";
        MemoryCleaner = "\u30E1\u30E2\u30EA\u30AF\u30EA\u30FC\u30CA\u30FC"; AutoOptimize = "\u81EA\u52D5\u6700\u9069\u5316";
        ExtremeFPSMode = "\u6975\u9650FPS\u30E2\u30FC\u30C9"; MobileOptimization = "\u30E2\u30D0\u30A4\u30EB\u6700\u9069\u5316";
        RestoreOriginalGraphics = "\u5143\u306E\u30B0\u30E9\u30D5\u30A3\u30C3\u30AF\u306B\u623B\u3059"; DefaultRoblox = "\u30C7\u30D5\u30A9\u30EB\u30C8Roblox";
        FPSShader = "FPS\u30B7\u30A7\u30FC\u30C0\u30FC"; VibrantShader = "\u9BAE\u3084\u304B\u30B7\u30A7\u30FC\u30C0\u30FC";
        BrightShader = "\u660E\u308B\u3044\u30B7\u30A7\u30FC\u30C0\u30FC"; DarkShader = "\u6697\u3044\u30B7\u30A7\u30FC\u30C0\u30FC";
        UltraShader = "\u30A6\u30EB\u30C8\u30E9\u30B7\u30A7\u30FC\u30C0\u30FC"; NightMode = "\u30CA\u30A4\u30C8\u30E2\u30FC\u30C9";
        DayMode = "\u30C7\u30A4\u30E2\u30FC\u30C9"; SunsetMode = "\u30B5\u30F3\u30BB\u30C3\u30C8\u30E2\u30FC\u30C9";
        CartoonShader = "\u30A2\u30CB\u30E1\u30B7\u30A7\u30FC\u30C0\u30FC"; RealisticShader = "\u30EA\u30A2\u30EB\u30B7\u30A7\u30FC\u30C0\u30FC";
        Language = "\u8A00\u8A9E"; Search = "\u691C\u7D22..."; Appearance = "\u5916\u89B3"; Theme = "\u30C6\u30FC\u30DE";
        Dark = "\u30C0\u30FC\u30AF"; Light = "\u30E9\u30A4\u30C8"; AMOLED = "AMOLED"; AccentColor = "\u30A2\u30AF\u30BB\u30F3\u30C8\u30AB\u30E9\u30FC";
        Transparency = "\u900F\u660E\u5EA6"; UIScale = "UI\u30B9\u30B1\u30FC\u30EB"; AnimSpeed = "\u30A2\u30CB\u30E1\u901F\u5EA6";
        Blur = "\u307C\u304B\u3057"; Sound = "\u30B5\u30A6\u30F3\u30C9"; SaveConfig = "\u8A2D\u5B9A\u4FDD\u5B58"; LoadConfig = "\u8A2D\u5B9A\u8AAD\u307F\u8FBC\u307F";
        NewConfig = "\u65B0\u898F\u8A2D\u5B9A"; DeleteConfig = "\u8A2D\u5B9A\u524A\u9664"; RenameConfig = "\u540D\u524D\u5909\u66F4";
        ExportConfig = "\u8A2D\u5B9A\u30A8\u30AF\u30B9\u30DD\u30FC\u30C8"; ImportConfig = "\u8A2D\u5B9A\u30A4\u30F3\u30DD\u30FC\u30C8";
        AutoSave = "\u81EA\u52D5\u4FDD\u5B58"; LoadLast = "\u6700\u5F8C\u306E\u8A2D\u5B9A\u3092\u8AAD\u307F\u8FBC\u3080";
        FeatureEnabled = "\u6A5F\u80FD\u6709\u52B9\u5316"; FeatureDisabled = "\u6A5F\u80FD\u7121\u52B9\u5316";
        ConfigSaved = "\u8A2D\u5B9A\u3092\u4FDD\u5B58\u3057\u307E\u3057\u305F"; ConfigLoaded = "\u8A2D\u5B9A\u3092\u8AAD\u307F\u8FBC\u307F\u307E\u3057\u305F";
        ConfigDeleted = "\u8A2D\u5B9A\u3092\u524A\u9664\u3057\u307E\u3057\u305F"; ConfigExported = "\u8A2D\u5B9A\u3092\u30A8\u30AF\u30B9\u30DD\u30FC\u30C8\u3057\u307E\u3057\u305F";
        ConfigImported = "\u8A2D\u5B9A\u3092\u30A4\u30F3\u30DD\u30FC\u30C8\u3057\u307E\u3057\u305F"; SuccessMsg = "\u6210\u529F";
        WarningMsg = "\u8B66\u544A"; ErrorMsg = "\u30A8\u30E9\u30FC"; InfoMsg = "\u60C5\u5831"; Close = "\u9589\u3058\u308B";
        NoConfigs = "\u4FDD\u5B58\u3055\u308C\u305F\u8A2D\u5B9A\u304C\u3042\u308A\u307E\u305B\u3093"; EnterName = "\u540D\u524D\u3092\u5165\u529B...";
        ConfirmDelete = "\u672C\u5F53\u306B\u524A\u9664\u3057\u307E\u3059\u304B\uFF1F"; Yes = "\u306F\u3044"; No = "\u3044\u3044\u3048";
        Restoring = "\u5FA9\u5143\u4E2D..."; Active = "\u6709\u52B9"; Inactive = "\u7121\u52B9"; ON = "\u30AA\u30F3"; OFF = "\u30AA\u30D5";
        SearchLanguage = "\u8A00\u8A9E\u3092\u691C\u7D22..."; MobileOptimized = "\u30E2\u30D0\u30A4\u30EB\u6700\u9069\u5316\u6E08\u307F";
        FPSBoosted = "FPS\u30D6\u30FC\u30B9\u30C8\u6E08\u307F"; ShaderAppliedMsg = "\u30B7\u30A7\u30FC\u30C0\u30FC\u9069\u7528\u6E08\u307F";
        ShaderRemoved = "\u30B7\u30A7\u30FC\u30C0\u30FC\u524A\u9664\u6E08\u307F"; ConfigName = "\u8A2D\u5B9A\u540D",
    },
    Korean = {
        AppTitle = "MT CLIENT"; AppSubtitle = "HUB FIX LAG"; Home = "\uD64D"; FixLag = "\uB809 \uC218\uC815";
        Shader = "\uC170\uC774\uB354"; Settings = "\uC124\uC815"; CurrentFPS = "\uD604\uC7AC FPS";
        RAMTotal = "\uC804\uCCB4 RAM"; RAMUsed = "\uC0AC\uC6A9 \uC911\uC778 RAM"; RobloxMemory = "Roblox \uBA54\uBAA8\uB9AC";
        Ping = "\uD551"; Executor = "\uC2E4\uD589\uAE30"; PlayerName = "\uD50C\uB808\uC774\uC5B4 \uC774\uB984";
        UserID = "\uC0AC\uC6A9\uC790 ID"; GameName = "\uAC8C\uC784 \uC774\uB984"; PlaceID = "\uC7A5\uC18C ID";
        TimePlayed = "\uD50C\uB808\uC774 \uC2DC\uAC04"; CurrentTime = "\uD604\uC7AC \uC2DC\uAC04"; BoostFPS = "FPS \uBD80\uC2A4\uD2B8";
        FPSBoostEnabled = "FPS \uBD80\uC2A4\uD2B8 \uD65C\uC131\uD654\uB428"; FPSBoostDisabled = "FPS \uBD80\uC2A4\uD2B8 \uBE44\uD65C\uC131\uD654\uB428";
        FixLagMaster = "\uB809 \uC218\uC815 \uB9C8\uC2A4\uD130"; RemoveTextures = "\uD14D\uC2A4\uCC98 \uC81C\uAC70";
        RemoveDecals = "\uB370\uCE7C \uC81C\uAC70"; RemoveSurfaceAppearance = "\uD45C\uBA74 \uC678\uAD00 \uC81C\uAC70";
        RemoveSky = "\uD558\uB298 \uC81C\uAC70"; RemoveAtmosphere = "\uB300\uAE30 \uC81C\uAC70"; RemoveClouds = "\uAD6C\uB984 \uC81C\uAC70";
        RemoveShadows = "\uADF8\uB9BC\uC790 \uC81C\uAC70"; RemoveBloom = "\uBE14\uB8EC \uC81C\uAC70"; RemoveSunRays = "\uD574\uBE4B \uC81C\uAC70";
        RemoveBlur = "\uBE14\uB7EC \uC81C\uAC70"; RemoveColorCorrection = "\uC0C9\uC0C1 \uBCF4\uC815 \uC81C\uAC70";
        RemoveDepthOfField = "\uD53C\uC0AC\uACC4 \uC2EC\uB3C4 \uC81C\uAC70"; RemoveParticleEffects = "\uC785\uC790 \uD6A8\uACFC \uC81C\uAC70";
        RemoveFire = "\uBD88 \uC81C\uAC70"; RemoveSmoke = "\uC5F0\uAE30 \uC81C\uAC70"; RemoveSparkles = "\uBC18\uC9DD\uC784 \uC81C\uAC70";
        RemoveExplosionEffects = "\uD3ED\uBC1C \uD6A8\uACFC \uC81C\uAC70"; RemoveTrails = "\uADE4\uC801 \uC81C\uAC70"; RemoveBeams = "\uBE54 \uC81C\uAC70";
        RemoveHighlight = "\uD558\uC774\uB77C\uC774\uD2B8 \uC81C\uAC70"; RemoveNPCEffects = "NPC \uD6A8\uACFC \uC81C\uAC70";
        RemoveAnimationEffects = "\uC560\uB2C8\uBA54\uC774\uC158 \uD6A8\uACFC \uC81C\uAC70"; LowGraphics = "\uC800\uC0AC\uC591 \uADF8\uB798\uD53D";
        BoosterFPS = "FPS \uBD80\uC2A4\uD130"; GarbageCollector = "\uAC00\uBE44\uC9C0 \uCEEC\uB809\uD130"; MemoryCleaner = "\uBA54\uBAA8\uB9AC \uD074\uB9AC\uB108";
        AutoOptimize = "\uC790\uB3D9 \uCD5C\uC801\uD654"; ExtremeFPSMode = "\uADF9\uD55C FPS \uBAA8\uB4DC";
        MobileOptimization = "\uBAA8\uBC14\uC77C \uCD5C\uC801\uD654"; RestoreOriginalGraphics = "\uC6D0\uB798 \uADF8\uB798\uD53D \uBCF5\uC6D0";
        DefaultRoblox = "\uAE30\uBCF8 Roblox"; FPSShader = "FPS \uC170\uC774\uB354"; VibrantShader = "\uC120\uBA85\uD55C \uC170\uC774\uB354";
        BrightShader = "\uBC1D\uC740 \uC170\uC774\uB354"; DarkShader = "\uC5B4\uB450\uC6B4 \uC170\uC774\uB354"; UltraShader = "\uC6B8\uD2B8\uB77C \uC170\uC774\uB354";
        NightMode = "\uC57C\uAC04 \uBAA8\uB4DC"; DayMode = "\uC8FC\uAC04 \uBAA8\uB4DC"; SunsetMode = "\uC77C\uABB0 \uBAA8\uB4DC";
        CartoonShader = "\uB9CC\uD654 \uC170\uC774\uB354"; RealisticShader = "\uB9AC\uC5BC\uB9AC\uC2A4\uD2F1 \uC170\uC774\uB354";
        Language = "\uC5B8\uC5B4"; Search = "\uAC80\uC0C9..."; Appearance = "\uC678\uAD00"; Theme = "\uD14C\uB9C8";
        Dark = "\uB2E4\uD06C"; Light = "\uB77C\uC774\uD2B8"; AMOLED = "AMOLED"; AccentColor = "\uAC15\uC870 \uC0C9\uC0C1";
        Transparency = "\uD22C\uBA85\uB3C4"; UIScale = "UI \uD06C\uAE30"; AnimSpeed = "\uC560\uB2C8\uBA54\uC774\uC158 \uC18D\uB3C4";
        Blur = "\uBE14\uB7EC"; Sound = "\uC0AC\uC6B4\uB4DC"; SaveConfig = "\uC124\uC815 \uC800\uC7A5"; LoadConfig = "\uC124\uC815 \uBD88\uB7EC\uC624\uAE30";
        NewConfig = "\uC0C8 \uC124\uC815"; DeleteConfig = "\uC124\uC815 \uC0AD\uC81C"; RenameConfig = "\uC774\uB984 \uBCC0\uACBD";
        ExportConfig = "\uC124\uC815 \uB0B4\uBCF4\uB0B4\uAE30"; ImportConfig = "\uC124\uC815 \uAC00\uC838\uC624\uAE30";
        AutoSave = "\uC790\uB3D9 \uC800\uC7A5"; LoadLast = "\uB9C8\uC9C0\uB9C9 \uC124\uC815 \uBD88\uB7EC\uC624\uAE30";
        FeatureEnabled = "\uAE30\uB2A5 \uD65C\uC131\uD654\uB428"; FeatureDisabled = "\uAE30\uB2A5 \uBE44\uD65C\uC131\uD654\uB428";
        ConfigSaved = "\uC124\uC815\uC774 \uC800\uC7A5\uB418\uC5C8\uC2B5\uB2C8\uB2E4"; ConfigLoaded = "\uC124\uC815\uC774 \uBD88\uB7EC\uC654\uC9C0\uC168\uC2B5\uB2C8\uB2E4";
        ConfigDeleted = "\uC124\uC815\uC774 \uC0AD\uC81C\uB418\uC5C8\uC2B5\uB2C8\uB2E4"; ConfigExported = "\uC124\uC815\uC774 \uB0B4\uBCF4\uB0B4\uC84C\uC2B5\uB2C8\uB2E4";
        ConfigImported = "\uC124\uC815\uC774 \uAC00\uC838\uC654\uC9C0\uC168\uC2B5\uB2C8\uB2E4"; SuccessMsg = "\uC131\uACF5";
        WarningMsg = "\uACBD\uACE0"; ErrorMsg = "\uC624\uB958"; InfoMsg = "\uC815\uBCF4"; Close = "\uB2EB\uAE30";
        NoConfigs = "\uC800\uC7A5\uB41C \uC124\uC815\uC774 \uC5C6\uC2B5\uB2C8\uB2E4"; EnterName = "\uC774\uB984 \uC785\uB825...";
        ConfirmDelete = "\uD655\uC2E4\uD569\uB2C8\uAE4C?"; Yes = "\uC608"; No = "\uC544\uB2C8\uC624";
        Restoring = "\uBCF5\uC6D0 \uC911..."; Active = "\uD65C\uC131"; Inactive = "\uBE44\uD65C\uC131"; ON = "\uCFE8\uC9D0"; OFF = "\uA04C\uC9D0";
        SearchLanguage = "\uC5B8\uC5B4 \uAC80\uC0C9..."; MobileOptimized = "\uBAA8\uBC14\uC77C \uCD5C\uC801\uD654\uB428";
        FPSBoosted = "FPS \uBD80\uC2A4\uD2B8\uB428"; ShaderAppliedMsg = "\uC170\uC774\uB354 \uC801\uC6A9\uB428";
        ShaderRemoved = "\uC170\uC774\uB354 \uC81C\uAC70\uB428"; ConfigName = "\uC124\uC815 \uC774\uB984",
    },
}
    Spanish = {
        AppTitle = "MT CLIENT"; AppSubtitle = "HUB FIX LAG"; Home = "Inicio"; FixLag = "Arreglar Lag";
        Shader = "Shader"; Settings = "Ajustes"; CurrentFPS = "FPS Actual"; RAMTotal = "RAM Total";
        RAMUsed = "RAM Usada"; RobloxMemory = "Memoria Roblox"; Ping = "Ping"; Executor = "Ejecutor";
        PlayerName = "Nombre del Jugador"; UserID = "ID de Usuario"; GameName = "Nombre del Juego";
        PlaceID = "ID del Lugar"; TimePlayed = "Tiempo Jugado"; CurrentTime = "Hora Actual";
        BoostFPS = "AUMENTAR FPS"; FPSBoostEnabled = "AUMENTO DE FPS ACTIVADO"; FPSBoostDisabled = "AUMENTO DE FPS DESACTIVADO";
        FixLagMaster = "Maestro Antilag"; RemoveTextures = "Eliminar Texturas"; RemoveDecals = "Eliminar Calcoman\u00EDas";
        RemoveSurfaceAppearance = "Eliminar Apariencia Superficial"; RemoveSky = "Eliminar Cielo"; RemoveAtmosphere = "Eliminar Atm\u00F3sfera";
        RemoveClouds = "Eliminar Nubes"; RemoveShadows = "Eliminar Sombras"; RemoveBloom = "Eliminar Bloom";
        RemoveSunRays = "Eliminar Rayos Solares"; RemoveBlur = "Eliminar Desenfoque"; RemoveColorCorrection = "Eliminar Correcci\u00F3n de Color";
        RemoveDepthOfField = "Eliminar Profundidad de Campo"; RemoveParticleEffects = "Eliminar Efectos de Part\u00EDculas";
        RemoveFire = "Eliminar Fuego"; RemoveSmoke = "Eliminar Humo"; RemoveSparkles = "Eliminar Destellos";
        RemoveExplosionEffects = "Eliminar Efectos de Explosi\u00F3n"; RemoveTrails = "Eliminar Estelas"; RemoveBeams = "Eliminar Haces";
        RemoveHighlight = "Eliminar Resaltado"; RemoveNPCEffects = "Eliminar Efectos NPC"; RemoveAnimationEffects = "Eliminar Efectos Animaci\u00F3n";
        LowGraphics = "Gr\u00E1ficos Bajos"; BoosterFPS = "Aumentar FPS"; GarbageCollector = "Recolector Basura";
        MemoryCleaner = "Limpiador Memoria"; AutoOptimize = "Auto Optimizar"; ExtremeFPSMode = "Modo FPS Extremo";
        MobileOptimization = "Optimizaci\u00F3n M\u00F3vil"; RestoreOriginalGraphics = "Restaurar Gr\u00E1ficos Originales";
        DefaultRoblox = "Roblox Predeterminado"; FPSShader = "Shader FPS"; VibrantShader = "Shader Vibrante";
        BrightShader = "Shader Brillante"; DarkShader = "Shader Oscuro"; UltraShader = "Shader Ultra";
        NightMode = "Modo Noche"; DayMode = "Modo D\u00EDa"; SunsetMode = "Modo Atardecer";
        CartoonShader = "Shader Caricatura"; RealisticShader = "Shader Realista"; Language = "Idioma"; Search = "Buscar...";
        Appearance = "Apariencia"; Theme = "Tema"; Dark = "Oscuro"; Light = "Claro"; AMOLED = "AMOLED";
        AccentColor = "Color de Acento"; Transparency = "Transparencia"; UIScale = "Escala UI"; AnimSpeed = "Velocidad Animaci\u00F3n";
        Blur = "Desenfoque"; Sound = "Sonido"; SaveConfig = "Guardar Config"; LoadConfig = "Cargar Config";
        NewConfig = "Nueva Config"; DeleteConfig = "Eliminar Config"; RenameConfig = "Renombrar"; ExportConfig = "Exportar Config";
        ImportConfig = "Importar Config"; AutoSave = "Auto Guardar"; LoadLast = "Cargar \u00DAltima Config";
        FeatureEnabled = "Funci\u00F3n Activada"; FeatureDisabled = "Funci\u00F3n Desactivada"; ConfigSaved = "Config Guardada";
        ConfigLoaded = "Config Cargada"; ConfigDeleted = "Config Eliminada"; ConfigExported = "Config Exportada";
        ConfigImported = "Config Importada"; SuccessMsg = "\u00C9xito"; WarningMsg = "Advertencia"; ErrorMsg = "Error";
        InfoMsg = "Informaci\u00F3n"; Close = "Cerrar"; NoConfigs = "Sin configs guardadas"; EnterName = "Ingresa nombre...";
        ConfirmDelete = "\u00BFEst\u00E1s seguro?"; Yes = "S\u00ED"; No = "No"; Restoring = "Restaurando...";
        Active = "Activo"; Inactive = "Inactivo"; ON = "ENCENDIDO"; OFF = "APAGADO"; SearchLanguage = "Buscar idioma...";
        MobileOptimized = "Optimizado M\u00F3vil"; FPSBoosted = "FPS Aumentados"; ShaderAppliedMsg = "Shader Aplicado";
        ShaderRemoved = "Shader Eliminado"; ConfigName = "Nombre Config",
    },
    French = {
        AppTitle = "MT CLIENT"; AppSubtitle = "HUB FIX LAG"; Home = "Accueil"; FixLag = "Corriger Lag";
        Shader = "Shader"; Settings = "Param\u00E8tres"; CurrentFPS = "FPS Actuels"; RAMTotal = "RAM Totale";
        RAMUsed = "RAM Utilis\u00E9e"; RobloxMemory = "M\u00E9moire Roblox"; Ping = "Ping"; Executor = "Ex\u00E9cuteur";
        PlayerName = "Nom du Joueur"; UserID = "ID Utilisateur"; GameName = "Nom du Jeu"; PlaceID = "ID du Lieu";
        TimePlayed = "Temps de Jeu"; CurrentTime = "Heure Actuelle"; BoostFPS = "BOOSTER FPS";
        FPSBoostEnabled = "BOOST FPS ACTIV\u00C9"; FPSBoostDisabled = "BOOST FPS D\u00C9SACTIV\u00C9";
        FixLagMaster = "Ma\u00EEtre Anti-Lag"; RemoveTextures = "Supprimer Textures"; RemoveDecals = "Supprimer D\u00E9calcomanies";
        RemoveSurfaceAppearance = "Supprimer Apparence Surface"; RemoveSky = "Supprimer Ciel"; RemoveAtmosphere = "Supprimer Atmosph\u00E8re";
        RemoveClouds = "Supprimer Nuages"; RemoveShadows = "Supprimer Ombres"; RemoveBloom = "Supprimer Bloom";
        RemoveSunRays = "Supprimer Rayons Soleil"; RemoveBlur = "Supprimer Flou"; RemoveColorCorrection = "Supprimer Correction Couleur";
        RemoveDepthOfField = "Supprimer Profondeur Champ"; RemoveParticleEffects = "Supprimer Effets Particules";
        RemoveFire = "Supprimer Feu"; RemoveSmoke = "Supprimer Fum\u00E9e"; RemoveSparkles = "Supprimer Scintillements";
        RemoveExplosionEffects = "Supprimer Effets Explosion"; RemoveTrails = "Supprimer Tra\u00EEn\u00E9es"; RemoveBeams = "Supprimer Faisceaux";
        RemoveHighlight = "Supprimer Surbrillance"; RemoveNPCEffects = "Supprimer Effets PNJ"; RemoveAnimationEffects = "Supprimer Effets Animation";
        LowGraphics = "Basse Graphique"; BoosterFPS = "Booster FPS"; GarbageCollector = "Collecteur D\u00E9chets";
        MemoryCleaner = "Nettoyeur M\u00E9moire"; AutoOptimize = "Auto Optimiser"; ExtremeFPSMode = "Mode FPS Extr\u00EAme";
        MobileOptimization = "Optimisation Mobile"; RestoreOriginalGraphics = "Restaurer Graphiques Originaux";
        DefaultRoblox = "Roblox Par D\u00E9faut"; FPSShader = "Shader FPS"; VibrantShader = "Shader Vibrant";
        BrightShader = "Shader Lumineux"; DarkShader = "Shader Sombre"; UltraShader = "Shader Ultra";
        NightMode = "Mode Nuit"; DayMode = "Mode Jour"; SunsetMode = "Mode Coucher Soleil";
        CartoonShader = "Shader Dessin Anim\u00E9"; RealisticShader = "Shader R\u00E9aliste"; Language = "Langue"; Search = "Rechercher...";
        Appearance = "Apparence"; Theme = "Th\u00E8me"; Dark = "Sombre"; Light = "Clair"; AMOLED = "AMOLED";
        AccentColor = "Couleur Accent"; Transparency = "Transparence"; UIScale = "\u00C9chelle UI"; AnimSpeed = "Vitesse Animation";
        Blur = "Flou"; Sound = "Son"; SaveConfig = "Sauvegarder Config"; LoadConfig = "Charger Config";
        NewConfig = "Nouvelle Config"; DeleteConfig = "Supprimer Config"; RenameConfig = "Renommer"; ExportConfig = "Exporter Config";
        ImportConfig = "Importer Config"; AutoSave = "Auto Sauvegarder"; LoadLast = "Charger Derni\u00E8re Config";
        FeatureEnabled = "Fonction Activ\u00E9e"; FeatureDisabled = "Fonction D\u00E9sactiv\u00E9e"; ConfigSaved = "Config Sauvegard\u00E9e";
        ConfigLoaded = "Config Charg\u00E9e"; ConfigDeleted = "Config Supprim\u00E9e"; ConfigExported = "Config Export\u00E9e";
        ConfigImported = "Config Import\u00E9e"; SuccessMsg = "Succ\u00E8s"; WarningMsg = "Avertissement"; ErrorMsg = "Erreur";
        InfoMsg = "Information"; Close = "Fermer"; NoConfigs = "Aucune config sauvegard\u00E9e"; EnterName = "Entrez nom...";
        ConfirmDelete = "\u00CAtes-vous s\u00FBr ?"; Yes = "Oui"; No = "Non"; Restoring = "Restauration...";
        Active = "Actif"; Inactive = "Inactif"; ON = "ACTIV\u00C9"; OFF = "D\u00C9SACTIV\u00C9"; SearchLanguage = "Rechercher langue...";
        MobileOptimized = "Optimis\u00E9 Mobile"; FPSBoosted = "FPS Boost\u00E9s"; ShaderAppliedMsg = "Shader Appliqu\u00E9";
        ShaderRemoved = "Shader Retir\u00E9"; ConfigName = "Nom Config",
    },
    German = {
        AppTitle = "MT CLIENT"; AppSubtitle = "HUB FIX LAG"; Home = "Startseite"; FixLag = "Lag Beheben";
        Shader = "Shader"; Settings = "Einstellungen"; CurrentFPS = "Aktuelle FPS"; RAMTotal = "RAM Gesamt";
        RAMUsed = "RAM Genutzt"; RobloxMemory = "Roblox Speicher"; Ping = "Ping"; Executor = "Ausf\u00FChrer";
        PlayerName = "Spielername"; UserID = "Benutzer-ID"; GameName = "Spielname"; PlaceID = "Orts-ID";
        TimePlayed = "Spielzeit"; CurrentTime = "Aktuelle Zeit"; BoostFPS = "FPS BOOSTEN";
        FPSBoostEnabled = "FPS-BOOST AKTIVIERT"; FPSBoostDisabled = "FPS-BOOST DEAKTIVIERT";
        FixLagMaster = "Anti-Lag Master"; RemoveTextures = "Texturen Entfernen"; RemoveDecals = "Aufkleber Entfernen";
        RemoveSurfaceAppearance = "Oberfl\u00E4chenerscheinung Entfernen"; RemoveSky = "Himmel Entfernen"; RemoveAtmosphere = "Atmosph\u00E4re Entfernen";
        RemoveClouds = "Wolken Entfernen"; RemoveShadows = "Schatten Entfernen"; RemoveBloom = "Bloom Entfernen";
        RemoveSunRays = "Sonnenstrahlen Entfernen"; RemoveBlur = "Unsch\u00E4rfe Entfernen"; RemoveColorCorrection = "Farbkorrektur Entfernen";
        RemoveDepthOfField = "Tiefensch\u00E4rfe Entfernen"; RemoveParticleEffects = "Partikeleffekte Entfernen";
        RemoveFire = "Feuer Entfernen"; RemoveSmoke = "Rauch Entfernen"; RemoveSparkles = "Glitzern Entfernen";
        RemoveExplosionEffects = "Explosionseffekte Entfernen"; RemoveTrails = "Spuren Entfernen"; RemoveBeams = "Strahlen Entfernen";
        RemoveHighlight = "Hervorhebung Entfernen"; RemoveNPCEffects = "NPC-Effekte Entfernen"; RemoveAnimationEffects = "Animationseffekte Entfernen";
        LowGraphics = "Niedrige Grafik"; BoosterFPS = "FPS-Booster"; GarbageCollector = "Speicherbereiniger";
        MemoryCleaner = "Speicherreiniger"; AutoOptimize = "Auto Optimieren"; ExtremeFPSMode = "Extrem FPS Modus";
        MobileOptimization = "Mobil Optimierung"; RestoreOriginalGraphics = "Originalgrafik Wiederherstellen";
        DefaultRoblox = "Standard Roblox"; FPSShader = "FPS Shader"; VibrantShader = "Lebhafter Shader";
        BrightShader = "Heller Shader"; DarkShader = "Dunkler Shader"; UltraShader = "Ultra Shader";
        NightMode = "Nachtmodus"; DayMode = "Tagmodus"; SunsetMode = "Sonnenuntergangsmodus";
        CartoonShader = "Cartoon Shader"; RealisticShader = "Realistischer Shader"; Language = "Sprache"; Search = "Suchen...";
        Appearance = "Erscheinungsbild"; Theme = "Design"; Dark = "Dunkel"; Light = "Hell"; AMOLED = "AMOLED";
        AccentColor = "Akzentfarbe"; Transparency = "Transparenz"; UIScale = "UI-Skalierung"; AnimSpeed = "Animationsgeschwindigkeit";
        Blur = "Unsch\u00E4rfe"; Sound = "Sound"; SaveConfig = "Config Speichern"; LoadConfig = "Config Laden";
        NewConfig = "Neue Config"; DeleteConfig = "Config L\u00F6schen"; RenameConfig = "Umbenennen"; ExportConfig = "Config Exportieren";
        ImportConfig = "Config Importieren"; AutoSave = "Auto Speichern"; LoadLast = "Letzte Config Laden";
        FeatureEnabled = "Funktion Aktiviert"; FeatureDisabled = "Funktion Deaktiviert"; ConfigSaved = "Config Gespeichert";
        ConfigLoaded = "Config Geladen"; ConfigDeleted = "Config Gel\u00F6scht"; ConfigExported = "Config Exportiert";
        ConfigImported = "Config Importiert"; SuccessMsg = "Erfolg"; WarningMsg = "Warnung"; ErrorMsg = "Fehler";
        InfoMsg = "Information"; Close = "Schlie\u00DFen"; NoConfigs = "Keine Configs gespeichert"; EnterName = "Name eingeben...";
        ConfirmDelete = "Sind Sie sicher?"; Yes = "Ja"; No = "Nein"; Restoring = "Wiederherstellen...";
        Active = "Aktiv"; Inactive = "Inaktiv"; ON = "AN"; OFF = "AUS"; SearchLanguage = "Sprache suchen...";
        MobileOptimized = "Mobil Optimiert"; FPSBoosted = "FPS Geboostet"; ShaderAppliedMsg = "Shader Angewendet";
        ShaderRemoved = "Shader Entfernt"; ConfigName = "Config Name",
    },
}
    Russian = {
        AppTitle = "MT CLIENT"; AppSubtitle = "HUB FIX LAG"; Home = "\u0413\u043B\u0430\u0432\u043D\u0430\u044F";
        FixLag = "\u0418\u0441\u043F\u0440\u0430\u0432\u0438\u0442\u044C \u041B\u0430\u0433\u0438"; Shader = "\u0428\u0435\u0439\u0434\u0435\u0440";
        Settings = "\u041D\u0430\u0441\u0442\u0440\u043E\u0439\u043A\u0438"; CurrentFPS = "\u0422\u0435\u043A\u0443\u0449\u0438\u0439 FPS";
        RAMTotal = "\u0412\u0441\u0435\u0433\u043E RAM"; RAMUsed = "\u0418\u0441\u043F\u043E\u043B\u044C\u0437\u043E\u0432\u0430\u043D\u043E RAM";
        RobloxMemory = "\u041F\u0430\u043C\u044F\u0442\u044C Roblox"; Ping = "\u041F\u0438\u043D\u0433"; Executor = "\u0418\u0441\u043F\u043E\u043B\u043D\u0438\u0442\u0435\u043B\u044C";
        PlayerName = "\u0418\u043C\u044F \u0418\u0433\u0440\u043E\u043A\u0430"; UserID = "ID \u041F\u043E\u043B\u044C\u0437\u043E\u0432\u0430\u0442\u0435\u043B\u044F";
        GameName = "\u041D\u0430\u0437\u0432\u0430\u043D\u0438\u0435 \u0418\u0433\u0440\u044B"; PlaceID = "ID \u041C\u0435\u0441\u0442\u0430";
        TimePlayed = "\u0412\u0440\u0435\u043C\u044F \u0412 \u0418\u0433\u0440\u0435"; CurrentTime = "\u0422\u0435\u043A\u0443\u0449\u0435\u0435 \u0412\u0440\u0435\u043C\u044F";
        BoostFPS = "\u0423\u0412\u0415\u041B\u0418\u0427\u0418\u0422\u042C FPS"; FPSBoostEnabled = "\u0423\u0412\u0415\u041B\u0418\u0427\u0415\u041D\u0418\u0415 FPS \u0412\u041A\u041B\u042E\u0427\u0415\u041D\u041E";
        FPSBoostDisabled = "\u0423\u0412\u0415\u041B\u0418\u0427\u0415\u041D\u0418\u0415 FPS \u0412\u042B\u041A\u041B\u042E\u0427\u0415\u041D\u041E";
        FixLagMaster = "\u0413\u043B\u0430\u0432\u043D\u044B\u0439 Anti-Lag"; RemoveTextures = "\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u0422\u0435\u043A\u0441\u0442\u0443\u0440\u044B";
        RemoveDecals = "\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u041D\u0430\u043A\u043B\u0435\u0439\u043A\u0438"; RemoveSurfaceAppearance = "\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u0412\u043D\u0435\u0448\u043D\u0438\u0439 \u0412\u0438\u0434";
        RemoveSky = "\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u041D\u0435\u0431\u043E"; RemoveAtmosphere = "\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u0410\u0442\u043C\u043E\u0441\u0444\u0435\u0440\u0443";
        RemoveClouds = "\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u041E\u0431\u043B\u0430\u043A\u0430"; RemoveShadows = "\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u0422\u0435\u043D\u0438";
        RemoveBloom = "\u0423\u0434\u0430\u043B\u0438\u0442\u044C Bloom"; RemoveSunRays = "\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u0421\u043E\u043B\u043D\u0435\u0447\u043D\u044B\u0435 \u041B\u0443\u0447\u0438";
        RemoveBlur = "\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u0420\u0430\u0437\u043C\u044B\u0442\u0438\u0435"; RemoveColorCorrection = "\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u0426\u0432\u0435\u0442\u043E\u043A\u043E\u0440\u0440\u0435\u043A\u0446\u0438\u044E";
        RemoveDepthOfField = "\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u0413\u043B\u0443\u0431\u0438\u043D\u0443 \u0420\u0435\u0437\u043A\u043E\u0441\u0442\u0438";
        RemoveParticleEffects = "\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u042D\u0444\u0444\u0435\u043A\u0442\u044B \u0427\u0430\u0441\u0442\u0438\u0446"; RemoveFire = "\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u041E\u0433\u043E\u043D\u044C";
        RemoveSmoke = "\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u0414\u044B\u043C"; RemoveSparkles = "\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u0418\u0441\u043A\u0440\u044B";
        RemoveExplosionEffects = "\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u042D\u0444\u0444\u0435\u043A\u0442\u044B \u0412\u0437\u0440\u044B\u0432\u0430"; RemoveTrails = "\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u0421\u043B\u0435\u0434\u044B";
        RemoveBeams = "\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u041B\u0443\u0447\u0438"; RemoveHighlight = "\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u041F\u043E\u0434\u0441\u0432\u0435\u0442\u043A\u0443";
        RemoveNPCEffects = "\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u042D\u0444\u0444\u0435\u043A\u0442\u044B NPC"; RemoveAnimationEffects = "\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u042D\u0444\u0444\u0435\u043A\u0442\u044B \u0410\u043D\u0438\u043C\u0430\u0446\u0438\u0438";
        LowGraphics = "\u041D\u0438\u0437\u043A\u0430\u044F \u0413\u0440\u0430\u0444\u0438\u043A\u0430"; BoosterFPS = "\u0423\u0441\u043A\u043E\u0440\u0438\u0442\u0435\u043B\u044C FPS";
        GarbageCollector = "\u0421\u0431\u043E\u0440\u0449\u0438\u043A \u041C\u0443\u0441\u043E\u0440\u0430"; MemoryCleaner = "\u041E\u0447\u0438\u0441\u0442\u0438\u0442\u0435\u043B\u044C \u041F\u0430\u043C\u044F\u0442\u0438";
        AutoOptimize = "\u0410\u0432\u0442\u043E \u041E\u043F\u0442\u0438\u043C\u0438\u0437\u0430\u0446\u0438\u044F"; ExtremeFPSMode = "\u042D\u043A\u0441\u0442\u0440\u0435\u043C\u0430\u043B\u044C\u043D\u044B\u0439 FPS";
        MobileOptimization = "\u041C\u043E\u0431\u0438\u043B\u044C\u043D\u0430\u044F \u041E\u043F\u0442\u0438\u043C\u0438\u0437\u0430\u0446\u0438\u044F";
        RestoreOriginalGraphics = "\u0412\u043E\u0441\u0441\u0442\u0430\u043D\u043E\u0432\u0438\u0442\u044C \u0413\u0440\u0430\u0444\u0438\u043A\u0443";
        DefaultRoblox = "\u0421\u0442\u0430\u043D\u0434\u0430\u0440\u0442\u043D\u044B\u0439 Roblox"; FPSShader = "FPS \u0428\u0435\u0439\u0434\u0435\u0440";
        VibrantShader = "\u042F\u0440\u043A\u0438\u0439 \u0428\u0435\u0439\u0434\u0435\u0440"; BrightShader = "\u0421\u0432\u0435\u0442\u043B\u044B\u0439 \u0428\u0435\u0439\u0434\u0435\u0440";
        DarkShader = "\u0422\u0451\u043C\u043D\u044B\u0439 \u0428\u0435\u0439\u0434\u0435\u0440"; UltraShader = "\u0423\u043B\u044C\u0442\u0440\u0430 \u0428\u0435\u0439\u0434\u0435\u0440";
        NightMode = "\u041D\u043E\u0447\u043D\u043E\u0439 \u0420\u0435\u0436\u0438\u043C"; DayMode = "\u0414\u043D\u0435\u0432\u043D\u043E\u0439 \u0420\u0435\u0436\u0438\u043C";
        SunsetMode = "\u0420\u0435\u0436\u0438\u043C \u0417\u0430\u043A\u0430\u0442\u0430"; CartoonShader = "\u041C\u0443\u043B\u044C\u0442\u044F\u0448\u043D\u044B\u0439 \u0428\u0435\u0439\u0434\u0435\u0440";
        RealisticShader = "\u0420\u0435\u0430\u043B\u0438\u0441\u0442\u0438\u0447\u043D\u044B\u0439 \u0428\u0435\u0439\u0434\u0435\u0440"; Language = "\u042F\u0437\u044B\u043A";
        Search = "\u041F\u043E\u0438\u0441\u043A..."; Appearance = "\u0412\u043D\u0435\u0448\u043D\u0438\u0439 \u0412\u0438\u0434"; Theme = "\u0422\u0435\u043C\u0430";
        Dark = "\u0422\u0451\u043C\u043D\u0430\u044F"; Light = "\u0421\u0432\u0435\u0442\u043B\u0430\u044F"; AMOLED = "AMOLED";
        AccentColor = "\u0410\u043A\u0446\u0435\u043D\u0442\u043D\u044B\u0439 \u0426\u0432\u0435\u0442"; Transparency = "\u041F\u0440\u043E\u0437\u0440\u0430\u0447\u043D\u043E\u0441\u0442\u044C";
        UIScale = "\u041C\u0430\u0441\u0448\u0442\u0430\u0431 UI"; AnimSpeed = "\u0421\u043A\u043E\u0440\u043E\u0441\u0442\u044C \u0410\u043D\u0438\u043C\u0430\u0446\u0438\u0438";
        Blur = "\u0420\u0430\u0437\u043C\u044B\u0442\u0438\u0435"; Sound = "\u0417\u0432\u0443\u043A"; SaveConfig = "\u0421\u043E\u0445\u0440\u0430\u043D\u0438\u0442\u044C \u041A\u043E\u043D\u0444\u0438\u0433";
        LoadConfig = "\u0417\u0430\u0433\u0440\u0443\u0437\u0438\u0442\u044C \u041A\u043E\u043D\u0444\u0438\u0433"; NewConfig = "\u041D\u043E\u0432\u044B\u0439 \u041A\u043E\u043D\u0444\u0438\u0433";
        DeleteConfig = "\u0423\u0434\u0430\u043B\u0438\u0442\u044C \u041A\u043E\u043D\u0444\u0438\u0433"; RenameConfig = "\u041F\u0435\u0440\u0435\u0438\u043C\u0435\u043D\u043E\u0432\u0430\u0442\u044C";
        ExportConfig = "\u042D\u043A\u0441\u043F\u043E\u0440\u0442 \u041A\u043E\u043D\u0444\u0438\u0433\u0430"; ImportConfig = "\u0418\u043C\u043F\u043E\u0440\u0442 \u041A\u043E\u043D\u0444\u0438\u0433\u0430";
        AutoSave = "\u0410\u0432\u0442\u043E\u0441\u043E\u0445\u0440\u0430\u043D\u0435\u043D\u0438\u0435"; LoadLast = "\u0417\u0430\u0433\u0440\u0443\u0437\u0438\u0442\u044C \u041F\u043E\u0441\u043B\u0435\u0434\u043D\u0438\u0439";
        FeatureEnabled = "\u0424\u0443\u043D\u043A\u0446\u0438\u044F \u0412\u043A\u043B\u044E\u0447\u0435\u043D\u0430"; FeatureDisabled = "\u0424\u0443\u043D\u043A\u0446\u0438\u044F \u0412\u044B\u043A\u043B\u044E\u0447\u0435\u043D\u0430";
        ConfigSaved = "\u041A\u043E\u043D\u0444\u0438\u0433 \u0421\u043E\u0445\u0440\u0430\u043D\u0451\u043D"; ConfigLoaded = "\u041A\u043E\u043D\u0444\u0438\u0433 \u0417\u0430\u0433\u0440\u0443\u0436\u0435\u043D";
        ConfigDeleted = "\u041A\u043E\u043D\u0444\u0438\u0433 \u0423\u0434\u0430\u043B\u0451\u043D"; ConfigExported = "\u041A\u043E\u043D\u0444\u0438\u0433 \u042D\u043A\u0441\u043F\u043E\u0440\u0442\u0438\u0440\u043E\u0432\u0430\u043D";
        ConfigImported = "\u041A\u043E\u043D\u0444\u0438\u0433 \u0418\u043C\u043F\u043E\u0440\u0442\u0438\u0440\u043E\u0432\u0430\u043D"; SuccessMsg = "\u0423\u0441\u043F\u0435\u0445";
        WarningMsg = "\u041F\u0440\u0435\u0434\u0443\u043F\u0440\u0435\u0436\u0434\u0435\u043D\u0438\u0435"; ErrorMsg = "\u041E\u0448\u0438\u0431\u043A\u0430"; InfoMsg = "\u0418\u043D\u0444\u043E\u0440\u043C\u0430\u0446\u0438\u044F";
        Close = "\u0417\u0430\u043A\u0440\u044B\u0442\u044C"; NoConfigs = "\u041D\u0435\u0442 \u0441\u043E\u0445\u0440\u0430\u043D\u0451\u043D\u043D\u044B\u0445 \u043A\u043E\u043D\u0444\u0438\u0433\u043E\u0432";
        EnterName = "\u0412\u0432\u0435\u0434\u0438\u0442\u0435 \u0438\u043C\u044F..."; ConfirmDelete = "\u0412\u044B \u0443\u0432\u0435\u0440\u0435\u043D\u044B?"; Yes = "\u0414\u0430"; No = "\u041D\u0435\u0442";
        Restoring = "\u0412\u043E\u0441\u0441\u0442\u0430\u043D\u043E\u0432\u043B\u0435\u043D\u0438\u0435..."; Active = "\u0410\u043A\u0442\u0438\u0432\u043D\u043E";
        Inactive = "\u041D\u0435\u0430\u043A\u0442\u0438\u0432\u043D\u043E"; ON = "\u0412\u041A\u041B"; OFF = "\u0412\u042B\u041A\u041B";
        SearchLanguage = "\u041F\u043E\u0438\u0441\u043A \u044F\u0437\u044B\u043A\u0430..."; MobileOptimized = "\u041C\u043E\u0431\u0438\u043B\u044C\u043D\u0430\u044F \u041E\u043F\u0442\u0438\u043C\u0438\u0437\u0430\u0446\u0438\u044F";
        FPSBoosted = "FPS \u0423\u0432\u0435\u043B\u0438\u0447\u0435\u043D"; ShaderAppliedMsg = "\u0428\u0435\u0439\u0434\u0435\u0440 \u041F\u0440\u0438\u043C\u0435\u043D\u0451\u043D";
        ShaderRemoved = "\u0428\u0435\u0439\u0434\u0435\u0440 \u0423\u0434\u0430\u043B\u0451\u043D"; ConfigName = "\u0418\u043C\u044F \u041A\u043E\u043D\u0444\u0438\u0433\u0430",
    },
    Arabic = {
        AppTitle = "MT CLIENT"; AppSubtitle = "HUB FIX LAG"; Home = "\u0627\u0644\u0631\u0626\u064A\u0633\u064A\u0629";
        FixLag = "\u0625\u0635\u0644\u0627\u062D \u0627\u0644\u062A\u0623\u062E\u064A\u0631"; Shader = "\u062A\u0638\u0644\u064A\u0644";
        Settings = "\u0627\u0644\u0625\u0639\u062F\u0627\u062F\u0627\u062A"; CurrentFPS = "\u0645\u0639\u062F\u0644 \u0627\u0644\u0625\u0637\u0627\u0631\u0627\u062A";
        RAMTotal = "\u0625\u062C\u0645\u0627\u0644\u064A RAM"; RAMUsed = "RAM \u0627\u0644\u0645\u0633\u062A\u062E\u062F\u0645";
        RobloxMemory = "\u0630\u0627\u0643\u0631\u0629 Roblox"; Ping = "\u0628\u064A\u0646\u063A"; Executor = "\u0627\u0644\u0645\u0646\u0641\u0630";
        PlayerName = "\u0627\u0633\u0645 \u0627\u0644\u0644\u0627\u0639\u0628"; UserID = "\u0645\u0639\u0631\u0641 \u0627\u0644\u0645\u0633\u062A\u062E\u062F\u0645";
        GameName = "\u0627\u0633\u0645 \u0627\u0644\u0644\u0639\u0628\u0629"; PlaceID = "\u0645\u0639\u0631\u0641 \u0627\u0644\u0645\u0643\u0627\u0646";
        TimePlayed = "\u0648\u0642\u062A \u0627\u0644\u0644\u0639\u0628"; CurrentTime = "\u0627\u0644\u0648\u0642\u062A \u0627\u0644\u062D\u0627\u0644\u064A";
        BoostFPS = "\u062A\u0639\u0632\u064A\u0632 FPS"; FPSBoostEnabled = "\u062A\u0645 \u062A\u0641\u0639\u064A\u0644 \u062A\u0639\u0632\u064A\u0632 FPS";
        FPSBoostDisabled = "\u062A\u0645 \u0625\u0644\u063A\u0627\u0621 \u062A\u0639\u0632\u064A\u0632 FPS"; FixLagMaster = "\u0627\u0644\u062A\u062D\u0643\u0645 \u0627\u0644\u0631\u0626\u064A\u0633\u064A";
        RemoveTextures = "\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u0642\u0648\u0627\u0645"; RemoveDecals = "\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u0645\u0644\u0635\u0642\u0627\u062A";
        RemoveSurfaceAppearance = "\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u0645\u0638\u0647\u0631 \u0627\u0644\u0633\u0637\u062D\u064A"; RemoveSky = "\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u0633\u0645\u0627\u0621";
        RemoveAtmosphere = "\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u063A\u0644\u0627\u0641 \u0627\u0644\u062C\u0648\u064A"; RemoveClouds = "\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u0633\u062D\u0628";
        RemoveShadows = "\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u0638\u0644\u0627\u0644"; RemoveBloom = "\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u062A\u0648\u0647\u062C";
        RemoveSunRays = "\u0625\u0632\u0627\u0644\u0629 \u0623\u0634\u0639\u0629 \u0627\u0644\u0634\u0645\u0633"; RemoveBlur = "\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u0636\u0628\u0627\u0628\u064A\u0629";
        RemoveColorCorrection = "\u0625\u0632\u0627\u0644\u0629 \u062A\u0635\u062D\u064A\u062D \u0627\u0644\u0623\u0644\u0648\u0627\u0646"; RemoveDepthOfField = "\u0625\u0632\u0627\u0644\u0629 \u0639\u0645\u0642 \u0627\u0644\u0645\u062C\u0627\u0644";
        RemoveParticleEffects = "\u0625\u0632\u0627\u0644\u0629 \u062A\u0623\u062B\u064A\u0631\u0627\u062A \u0627\u0644\u062C\u0633\u064A\u0645\u0627\u062A"; RemoveFire = "\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u0646\u0627\u0631";
        RemoveSmoke = "\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u062F\u062E\u0627\u0646"; RemoveSparkles = "\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u0628\u0631\u064A\u0642";
        RemoveExplosionEffects = "\u0625\u0632\u0627\u0644\u0629 \u062A\u0623\u062B\u064A\u0631\u0627\u062A \u0627\u0644\u0627\u0646\u0641\u062C\u0627\u0631"; RemoveTrails = "\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u0645\u0633\u0627\u0631\u0627\u062A";
        RemoveBeams = "\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u0623\u0634\u0639\u0629"; RemoveHighlight = "\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u0625\u0628\u0631\u0627\u0632";
        RemoveNPCEffects = "\u0625\u0632\u0627\u0644\u0629 \u062A\u0623\u062B\u064A\u0631\u0627\u062A \u0627\u0644\u0634\u062E\u0635\u064A\u0627\u062A"; RemoveAnimationEffects = "\u0625\u0632\u0627\u0644\u0629 \u062A\u0623\u062B\u064A\u0631\u0627\u062A \u0627\u0644\u062D\u0631\u0643\u0629";
        LowGraphics = "\u0631\u0633\u0648\u0645\u0627\u062A \u0645\u0646\u062E\u0641\u0636\u0629"; BoosterFPS = "\u0645\u0639\u0632\u0632 FPS"; GarbageCollector = "\u062C\u0627\u0645\u0639 \u0627\u0644\u0642\u0645\u0627\u0645\u0629";
        MemoryCleaner = "\u0645\u0646\u0638\u0641 \u0627\u0644\u0630\u0627\u0643\u0631\u0629"; AutoOptimize = "\u062A\u062D\u0633\u064A\u0646 \u062A\u0644\u0642\u0627\u0626\u064A";
        ExtremeFPSMode = "\u0648\u0636\u0639 FPS \u0627\u0644\u0645\u062A\u0637\u0631\u0641"; MobileOptimization = "\u062A\u062D\u0633\u064A\u0646 \u0627\u0644\u0645\u062D\u0645\u0648\u0644";
        RestoreOriginalGraphics = "\u0627\u0633\u062A\u0639\u0627\u062F\u0629 \u0627\u0644\u0631\u0633\u0648\u0645\u0627\u062A \u0627\u0644\u0623\u0635\u0644\u064A\u0629";
        DefaultRoblox = "Roblox \u0627\u0644\u0627\u0641\u062A\u0631\u0627\u0636\u064A"; FPSShader = "\u062A\u0638\u0644\u064A\u0644 FPS"; VibrantShader = "\u062A\u0638\u0644\u064A\u0644 \u0646\u0627\u0628\u0636";
        BrightShader = "\u062A\u0638\u0644\u064A\u0644 \u0633\u0627\u0637\u0639"; DarkShader = "\u062A\u0638\u0644\u064A\u0644 \u062F\u0627\u0643\u0646"; UltraShader = "\u062A\u0638\u0644\u064A\u0644 \u0641\u0627\u0626\u0642";
        NightMode = "\u0648\u0636\u0639 \u0644\u064A\u0644\u064A"; DayMode = "\u0648\u0636\u0639 \u0646\u0647\u0627\u0631\u064A"; SunsetMode = "\u0648\u0636\u0639 \u0627\u0644\u063A\u0631\u0648\u0628";
        CartoonShader = "\u062A\u0638\u0644\u064A\u0644 \u0643\u0631\u062A\u0648\u0646\u064A"; RealisticShader = "\u062A\u0638\u0644\u064A\u0644 \u0648\u0627\u0642\u0639\u064A"; Language = "\u0627\u0644\u0644\u063A\u0629";
        Search = "\u0628\u062D\u062B..."; Appearance = "\u0627\u0644\u0645\u0638\u0647\u0631"; Theme = "\u0627\u0644\u0633\u0645\u0629"; Dark = "\u062F\u0627\u0643\u0646";
        Light = "\u0641\u0627\u062A\u062D"; AMOLED = "AMOLED"; AccentColor = "\u0644\u0648\u0646 \u0627\u0644\u062A\u0645\u064A\u0632"; Transparency = "\u0627\u0644\u0634\u0641\u0627\u0641\u064A\u0629";
        UIScale = "\u0645\u0642\u064A\u0627\u0633 \u0627\u0644\u0648\u0627\u062C\u0647\u0629"; AnimSpeed = "\u0633\u0631\u0639\u0629 \u0627\u0644\u062D\u0631\u0643\u0629"; Blur = "\u0636\u0628\u0627\u0628\u064A\u0629";
        Sound = "\u0635\u0648\u062A"; SaveConfig = "\u062D\u0641\u0638 \u0627\u0644\u0625\u0639\u062F\u0627\u062F\u0627\u062A"; LoadConfig = "\u062A\u062D\u0645\u064A\u0644 \u0627\u0644\u0625\u0639\u062F\u0627\u062F\u0627\u062A";
        NewConfig = "\u0625\u0639\u062F\u0627\u062F\u0627\u062A \u062C\u062F\u064A\u062F\u0629"; DeleteConfig = "\u062D\u0630\u0641 \u0627\u0644\u0625\u0639\u062F\u0627\u062F\u0627\u062A";
        RenameConfig = "\u0625\u0639\u0627\u062F\u0629 \u062A\u0633\u0645\u064A\u0629"; ExportConfig = "\u062A\u0635\u062F\u064A\u0631 \u0627\u0644\u0625\u0639\u062F\u0627\u062F\u0627\u062A";
        ImportConfig = "\u0627\u0633\u062A\u064A\u0631\u0627\u062F \u0627\u0644\u0625\u0639\u062F\u0627\u062F\u0627\u062A"; AutoSave = "\u062D\u0641\u0638 \u062A\u0644\u0642\u0627\u0626\u064A";
        LoadLast = "\u062A\u062D\u0645\u064A\u0644 \u0622\u062E\u0631 \u0625\u0639\u062F\u0627\u062F\u0627\u062A"; FeatureEnabled = "\u0627\u0644\u0645\u064A\u0632\u0629 \u0645\u0641\u0639\u0644\u0629";
        FeatureDisabled = "\u0627\u0644\u0645\u064A\u0632\u0629 \u0645\u0639\u0637\u0644\u0629"; ConfigSaved = "\u062A\u0645 \u062D\u0641\u0638 \u0627\u0644\u0625\u0639\u062F\u0627\u062F\u0627\u062A";
        ConfigLoaded = "\u062A\u0645 \u062A\u062D\u0645\u064A\u0644 \u0627\u0644\u0625\u0639\u062F\u0627\u062F\u0627\u062A"; ConfigDeleted = "\u062A\u0645 \u062D\u0630\u0641 \u0627\u0644\u0625\u0639\u062F\u0627\u062F\u0627\u062A";
        ConfigExported = "\u062A\u0645 \u062A\u0635\u062F\u064A\u0631 \u0627\u0644\u0625\u0639\u062F\u0627\u062F\u0627\u062A"; ConfigImported = "\u062A\u0645 \u0627\u0633\u062A\u064A\u0631\u0627\u062F \u0627\u0644\u0625\u0639\u062F\u0627\u062F\u0627\u062A";
        SuccessMsg = "\u0646\u062C\u0627\u062D"; WarningMsg = "\u062A\u062D\u0630\u064A\u0631"; ErrorMsg = "\u062E\u0637\u0623"; InfoMsg = "\u0645\u0639\u0644\u0648\u0645\u0627\u062A";
        Close = "\u0625\u063A\u0644\u0627\u0642"; NoConfigs = "\u0644\u0627 \u062A\u0648\u062C\u062F \u0625\u0639\u062F\u0627\u062F\u0627\u062A \u0645\u062D\u0641\u0648\u0638\u0629";
        EnterName = "\u0623\u062F\u062E\u0644 \u0627\u0644\u0627\u0633\u0645..."; ConfirmDelete = "\u0647\u0644 \u0623\u0646\u062A \u0645\u062A\u0623\u0643\u062F\u061F"; Yes = "\u0646\u0639\u0645";
        No = "\u0644\u0627"; Restoring = "\u062C\u0627\u0631\u064D \u0627\u0644\u0627\u0633\u062A\u0639\u0627\u062F\u0629..."; Active = "\u0646\u0634\u0637"; Inactive = "\u063A\u064A\u0631 \u0646\u0634\u0637";
        ON = "\u062A\u0634\u063A\u064A\u0644"; OFF = "\u0625\u064A\u0642\u0627\u0641"; SearchLanguage = "\u0628\u062D\u062B \u0639\u0646 \u0644\u063A\u0629...";
        MobileOptimized = "\u0645\u062D\u0633\u0651\u0646 \u0644\u0644\u0645\u062D\u0645\u0648\u0644"; FPSBoosted = "\u062A\u0645 \u062A\u0639\u0632\u064A\u0632 FPS";
        ShaderAppliedMsg = "\u062A\u0645 \u062A\u0637\u0628\u064A\u0642 \u0627\u0644\u062A\u0638\u0644\u064A\u0644"; ShaderRemoved = "\u062A\u0645 \u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u062A\u0638\u0644\u064A\u0644";
        ConfigName = "\u0627\u0633\u0645 \u0627\u0644\u0625\u0639\u062F\u0627\u062F\u0627\u062A",
    },
}
    Portuguese = {
        AppTitle = "MT CLIENT"; AppSubtitle = "HUB FIX LAG"; Home = "In\u00EDcio"; FixLag = "Corrigir Lag";
        Shader = "Shader"; Settings = "Configura\u00E7\u00F5es"; CurrentFPS = "FPS Atual"; RAMTotal = "RAM Total";
        RAMUsed = "RAM Usada"; RobloxMemory = "Mem\u00F3ria Roblox"; Ping = "Ping"; Executor = "Executor";
        PlayerName = "Nome do Jogador"; UserID = "ID do Usu\u00E1rio"; GameName = "Nome do Jogo"; PlaceID = "ID do Local";
        TimePlayed = "Tempo de Jogo"; CurrentTime = "Hora Atual"; BoostFPS = "AUMENTAR FPS";
        FPSBoostEnabled = "AUMENTO DE FPS ATIVADO"; FPSBoostDisabled = "AUMENTO DE FPS DESATIVADO";
        FixLagMaster = "Mestre Anti-Lag"; RemoveTextures = "Remover Texturas"; RemoveDecals = "Remover Decalques";
        RemoveSurfaceAppearance = "Remover Apar\u00EAncia de Superf\u00EDcie"; RemoveSky = "Remover C\u00E9u";
        RemoveAtmosphere = "Remover Atmosfera"; RemoveClouds = "Remover Nuvens"; RemoveShadows = "Remover Sombras";
        RemoveBloom = "Remover Bloom"; RemoveSunRays = "Remover Raios Solares"; RemoveBlur = "Remover Desfoque";
        RemoveColorCorrection = "Remover Corre\u00E7\u00E3o de Cor"; RemoveDepthOfField = "Remover Profundidade de Campo";
        RemoveParticleEffects = "Remover Efeitos de Part\u00EDculas"; RemoveFire = "Remover Fogo"; RemoveSmoke = "Remover Fuma\u00E7a";
        RemoveSparkles = "Remover Brilhos"; RemoveExplosionEffects = "Remover Efeitos de Explos\u00E3o"; RemoveTrails = "Remover Rastros";
        RemoveBeams = "Remover Feixes"; RemoveHighlight = "Remover Destaque"; RemoveNPCEffects = "Remover Efeitos NPC";
        RemoveAnimationEffects = "Remover Efeitos de Anima\u00E7\u00E3o"; LowGraphics = "Gr\u00E1ficos Baixos"; BoosterFPS = "Aumentar FPS";
        GarbageCollector = "Coletor de Lixo"; MemoryCleaner = "Limpador de Mem\u00F3ria"; AutoOptimize = "Auto Otimizar";
        ExtremeFPSMode = "Modo FPS Extremo"; MobileOptimization = "Otimiza\u00E7\u00E3o M\u00F3vel";
        RestoreOriginalGraphics = "Restaurar Gr\u00E1ficos Originais"; DefaultRoblox = "Roblox Padr\u00E3o"; FPSShader = "Shader FPS";
        VibrantShader = "Shader Vibrante"; BrightShader = "Shader Claro"; DarkShader = "Shader Escuro"; UltraShader = "Shader Ultra";
        NightMode = "Modo Noturno"; DayMode = "Modo Diurno"; SunsetMode = "Modo P\u00F4r do Sol"; CartoonShader = "Shader Cartoon";
        RealisticShader = "Shader Realista"; Language = "Idioma"; Search = "Pesquisar..."; Appearance = "Apar\u00EAncia"; Theme = "Tema";
        Dark = "Escuro"; Light = "Claro"; AMOLED = "AMOLED"; AccentColor = "Cor de Destaque"; Transparency = "Transpar\u00EAncia";
        UIScale = "Escala da UI"; AnimSpeed = "Velocidade Anima\u00E7\u00E3o"; Blur = "Desfoque"; Sound = "Som";
        SaveConfig = "Salvar Config"; LoadConfig = "Carregar Config"; NewConfig = "Nova Config"; DeleteConfig = "Excluir Config";
        RenameConfig = "Renomear"; ExportConfig = "Exportar Config"; ImportConfig = "Importar Config"; AutoSave = "Auto Salvar";
        LoadLast = "Carregar \u00DAltima Config"; FeatureEnabled = "Fun\u00E7\u00E3o Ativada"; FeatureDisabled = "Fun\u00E7\u00E3o Desativada";
        ConfigSaved = "Config Salva"; ConfigLoaded = "Config Carregada"; ConfigDeleted = "Config Exclu\u00EDda"; ConfigExported = "Config Exportada";
        ConfigImported = "Config Importada"; SuccessMsg = "Sucesso"; WarningMsg = "Aviso"; ErrorMsg = "Erro"; InfoMsg = "Informa\u00E7\u00E3o";
        Close = "Fechar"; NoConfigs = "Nenhuma config salva"; EnterName = "Digite o nome..."; ConfirmDelete = "Tem certeza?";
        Yes = "Sim"; No = "N\u00E3o"; Restoring = "Restaurando..."; Active = "Ativo"; Inactive = "Inativo"; ON = "LIGADO"; OFF = "DESLIGADO";
        SearchLanguage = "Pesquisar idioma..."; MobileOptimized = "Otimizado M\u00F3vel"; FPSBoosted = "FPS Aumentado";
        ShaderAppliedMsg = "Shader Aplicado"; ShaderRemoved = "Shader Removido"; ConfigName = "Nome da Config",
    },
    Indonesian = {
        AppTitle = "MT CLIENT"; AppSubtitle = "HUB FIX LAG"; Home = "Beranda"; FixLag = "Perbaiki Lag";
        Shader = "Shader"; Settings = "Pengaturan"; CurrentFPS = "FPS Saat Ini"; RAMTotal = "Total RAM";
        RAMUsed = "RAM Terpakai"; RobloxMemory = "Memori Roblox"; Ping = "Ping"; Executor = "Eksekutor";
        PlayerName = "Nama Pemain"; UserID = "ID Pengguna"; GameName = "Nama Game"; PlaceID = "ID Tempat";
        TimePlayed = "Waktu Bermain"; CurrentTime = "Waktu Saat Ini"; BoostFPS = "TINGKATKAN FPS";
        FPSBoostEnabled = "PENINGKATAN FPS DIAKTIFKAN"; FPSBoostDisabled = "PENINGKATAN FPS DINONAKTIFKAN";
        FixLagMaster = "Master Perbaiki Lag"; RemoveTextures = "Hapus Textures"; RemoveDecals = "Hapus Decals";
        RemoveSurfaceAppearance = "Hapus SurfaceAppearance"; RemoveSky = "Hapus Langit"; RemoveAtmosphere = "Hapus Atmosfer";
        RemoveClouds = "Hapus Awan"; RemoveShadows = "Hapus Bayangan"; RemoveBloom = "Hapus Bloom";
        RemoveSunRays = "Hapus Sinar Matahari"; RemoveBlur = "Hapus Blur"; RemoveColorCorrection = "Hapus Koreksi Warna";
        RemoveDepthOfField = "Hapus Depth Of Field"; RemoveParticleEffects = "Hapus Efek Partikel"; RemoveFire = "Hapus Api";
        RemoveSmoke = "Hapus Asap"; RemoveSparkles = "Hapus Kilauan"; RemoveExplosionEffects = "Hapus Efek Ledakan";
        RemoveTrails = "Hapus Jejak"; RemoveBeams = "Hapus Sinar"; RemoveHighlight = "Hapus Sorotan";
        RemoveNPCEffects = "Hapus Efek NPC"; RemoveAnimationEffects = "Hapus Efek Animasi"; LowGraphics = "Grafik Rendah";
        BoosterFPS = "Booster FPS"; GarbageCollector = "Pembersih Sampah"; MemoryCleaner = "Pembersih Memori";
        AutoOptimize = "Optimasi Otomatis"; ExtremeFPSMode = "Mode FPS Ekstrim"; MobileOptimization = "Optimasi Mobile";
        RestoreOriginalGraphics = "Kembalikan Grafik Asli"; DefaultRoblox = "Roblox Bawaan"; FPSShader = "Shader FPS";
        VibrantShader = "Shader Cerah"; BrightShader = "Shader Terang"; DarkShader = "Shader Gelap"; UltraShader = "Shader Ultra";
        NightMode = "Mode Malam"; DayMode = "Mode Siang"; SunsetMode = "Mode Senja"; CartoonShader = "Shader Kartun";
        RealisticShader = "Shader Realistis"; Language = "Bahasa"; Search = "Cari..."; Appearance = "Tampilan"; Theme = "Tema";
        Dark = "Gelap"; Light = "Terang"; AMOLED = "AMOLED"; AccentColor = "Warna Aksen"; Transparency = "Transparansi";
        UIScale = "Skala UI"; AnimSpeed = "Kecepatan Animasi"; Blur = "Blur"; Sound = "Suara"; SaveConfig = "Simpan Konfig";
        LoadConfig = "Muat Konfig"; NewConfig = "Konfig Baru"; DeleteConfig = "Hapus Konfig"; RenameConfig = "Ubah Nama";
        ExportConfig = "Ekspor Konfig"; ImportConfig = "Impor Konfig"; AutoSave = "Simpan Otomatis"; LoadLast = "Muat Konfig Terakhir";
        FeatureEnabled = "Fitur Diaktifkan"; FeatureDisabled = "Fitur Dinonaktifkan"; ConfigSaved = "Konfig Disimpan";
        ConfigLoaded = "Konfig Dimuat"; ConfigDeleted = "Konfig Dihapus"; ConfigExported = "Konfig Diekspor";
        ConfigImported = "Konfig Diimpor"; SuccessMsg = "Berhasil"; WarningMsg = "Peringatan"; ErrorMsg = "Error";
        InfoMsg = "Informasi"; Close = "Tutup"; NoConfigs = "Tidak ada konfig tersimpan"; EnterName = "Masukkan nama...";
        ConfirmDelete = "Apakah kamu yakin?"; Yes = "Ya"; No = "Tidak"; Restoring = "Memulihkan..."; Active = "Aktif";
        Inactive = "Nonaktif"; ON = "HIDUP"; OFF = "MATI"; SearchLanguage = "Cari bahasa..."; MobileOptimized = "Optimasi Mobile";
        FPSBoosted = "FPS Ditingkatkan"; ShaderAppliedMsg = "Shader Diterapkan"; ShaderRemoved = "Shader Dihapus"; ConfigName = "Nama Konfig",
    },
}
}

-- ==================================================
-- LANGUAGE HELPER
-- ==================================================
local Lang = Translations[State.Language] or Translations.English

local function SetLanguage(lang)
    if Translations[lang] then
        State.Language = lang
        Lang = Translations[lang]
        return true
    end
    return false
end

local function T(key)
    return Lang[key] or Translations.English[key] or key
end

-- ==================================================
-- UTILITY FUNCTIONS
-- ==================================================
local function FormatBytes(bytes)
    if not bytes then return "0 B" end
    local units = {"B", "KB", "MB", "GB"}
    local i = 1
    while bytes >= 1024 and i < #units do
        bytes = bytes / 1024
        i = i + 1
    end
    return string.format("%.1f %s", bytes, units[i])
end

local function GetPing()
    local perf = Stats:FindFirstChild("PerformanceStats")
    if perf then
        local ping = perf:FindFirstChild("DataPing")
        if ping then return math.floor(ping.Value * 1000) .. " ms" end
    end
    return "0 ms"
end

local function GetFPS()
    local perf = Stats:FindFirstChild("PerformanceStats")
    if perf then
        local fps = perf:FindFirstChild("FPS")
        if fps then return math.floor(fps.Value) end
    end
    return 0
end

local function GetRobloxMemory()
    local mem = Stats:FindFirstChild("PerformanceStats")
    if mem then
        local m = mem:FindFirstChild("MemoryUsage")
        if m then return FormatBytes(m.Value) end
    end
    return "0 MB"
end

local function GetTotalRAM()
    return FormatBytes(Stats:GetTotalMemoryBytes())
end

local function GetUsedRAM()
    return FormatBytes(Stats:GetMemoryBytesUsed())
end

local function GetGameName()
    local ok, info = pcall(function()
        return MarketService:GetProductInfo(game.PlaceId)
    end)
    if ok and info and info.Name then
        return info.Name
    end
    return "Unknown"
end

local function FormatTime(seconds)
    local hours = math.floor(seconds / 3600)
    local minutes = math.floor((seconds % 3600) / 60)
    local secs = math.floor(seconds % 60)
    return string.format("%02d:%02d:%02d", hours, minutes, secs)
end

local function GetCurrentTimeStr()
    return os.date("%I:%M:%S %p")
end

-- ==================================================
-- ORIGINAL LIGHTING SETTINGS BACKUP
-- ==================================================
local function BackupLighting()
    if next(State.OriginalSettings) then return end
    State.OriginalSettings = {
        Ambient = Lighting.Ambient,
        Brightness = Lighting.Brightness,
        ColorShift_Top = Lighting.ColorShift_Top,
        ColorShift_Bottom = Lighting.ColorShift_Bottom,
        EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
        EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
        GlobalShadows = Lighting.GlobalShadows,
        OutdoorAmbient = Lighting.OutdoorAmbient,
        ShadowSoftness = Lighting.ShadowSoftness,
        Technology = Lighting.Technology,
        ClockTime = Lighting.ClockTime,
        GeographicLatitude = Lighting.GeographicLatitude,
        ExposureCompensation = Lighting.ExposureCompensation,
        FogEnd = Lighting.FogEnd,
        FogStart = Lighting.FogStart,
        FogColor = Lighting.FogColor,
    }
end

local function RestoreLighting()
    if not next(State.OriginalSettings) then return end
    for k, v in pairs(State.OriginalSettings) do
        pcall(function() Lighting[k] = v end)
    end
    State.OriginalSettings = {}
end

-- ==================================================
-- NOTIFICATION SYSTEM
-- ==================================================
local NotificationSystem = {}
NotificationSystem.__index = NotificationSystem

function NotificationSystem.New(parent)
    local self = setmetatable({}, NotificationSystem)
    self.Parent = parent
    self.Container = Instance.new("Frame")
    self.Container.Name = "NotificationContainer"
    self.Container.Size = UDim2.new(0, 350, 0, 0)
    self.Container.Position = UDim2.new(1, -380, 0, 20)
    self.Container.BackgroundTransparency = 1
    self.Container.BorderSizePixel = 0
    self.Container.ZIndex = 1000
    self.Container.Parent = parent
    self.Queue = {}
    self.Processing = false
    return self
end

function NotificationSystem:Show(title, message, ntype, duration)
    if not ntype then ntype = "info" end
    if not duration then duration = 3.5 end
    table.insert(self.Queue, {Title = title, Message = message, Type = ntype, Duration = duration})
    if not self.Processing then self:ProcessQueue() end
end

function NotificationSystem:ProcessQueue()
    if #self.Queue == 0 then self.Processing = false return end
    self.Processing = true
    local data = table.remove(self.Queue, 1)
    self:SpawnNotification(data.Title, data.Message, data.Type, data.Duration)
end

function NotificationSystem:SpawnNotification(title, message, ntype, duration)
    local notif = Instance.new("Frame")
    notif.Name = "Notification"
    notif.Size = UDim2.new(1, 0, 0, 0)
    notif.BackgroundTransparency = 1
    notif.BorderSizePixel = 0
    notif.ClipsDescendants = true
    notif.Parent = self.Container

    local card = Instance.new("Frame")
    card.Name = "Card"
    card.Size = UDim2.new(1, 0, 0, 80)
    card.BackgroundColor3 = Color3.fromRGB(22, 22, 35)
    card.BackgroundTransparency = 0.1
    card.BorderSizePixel = 0
    card.Parent = notif

    local cardCorner = Instance.new("UICorner")
    cardCorner.CornerRadius = UDim.new(0, 12)
    cardCorner.Parent = card

    local cardStroke = Instance.new("UIStroke")
    cardStroke.Color = Color3.fromRGB(50, 50, 70)
    cardStroke.Thickness = 1
    cardStroke.Transparency = 0.5
    cardStroke.Parent = card

    local iconColors = {
        success = Color3.fromRGB(0, 200, 83),
        warning = Color3.fromRGB(255, 193, 7),
        error = Color3.fromRGB(255, 82, 82),
        info = Color3.fromRGB(33, 150, 243),
    }
    local iconChars = {success = "\u2713", warning = "\u26A0", error = "\u2715", info = "\u2139"}

    local iconFrame = Instance.new("Frame")
    iconFrame.Name = "IconFrame"
    iconFrame.Size = UDim2.new(0, 36, 0, 36)
    iconFrame.Position = UDim2.new(0, 12, 0.5, -18)
    iconFrame.BackgroundColor3 = iconColors[ntype] or iconColors.info
    iconFrame.BackgroundTransparency = 0.85
    iconFrame.BorderSizePixel = 0
    iconFrame.Parent = card

    local iconCorner = Instance.new("UICorner")
    iconCorner.CornerRadius = UDim.new(1, 0)
    iconCorner.Parent = iconFrame

    local iconLabel = Instance.new("TextLabel")
    iconLabel.Size = UDim2.new(1, 0, 1, 0)
    iconLabel.BackgroundTransparency = 1
    iconLabel.Text = iconChars[ntype] or "\u2139"
    iconLabel.TextColor3 = iconColors[ntype] or iconColors.info
    iconLabel.TextSize = 20
    iconLabel.Font = Enum.Font.GothamBold
    iconLabel.TextScaled = true
    iconLabel.Parent = iconFrame

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -60, 0, 20)
    titleLabel.Position = UDim2.new(0, 56, 0, 12)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = title
    titleLabel.TextColor3 = Color3.fromRGB(220, 220, 240)
    titleLabel.TextSize = 15
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = card

    local msgLabel = Instance.new("TextLabel")
    msgLabel.Size = UDim2.new(1, -60, 0, 20)
    msgLabel.Position = UDim2.new(0, 56, 0, 36)
    msgLabel.BackgroundTransparency = 1
    msgLabel.Text = message
    msgLabel.TextColor3 = Color3.fromRGB(160, 160, 180)
    msgLabel.TextSize = 13
    msgLabel.Font = Enum.Font.Gotham
    msgLabel.TextXAlignment = Enum.TextXAlignment.Left
    msgLabel.TextTruncate = Enum.TextTruncate.AtEnd
    msgLabel.Parent = card

    local progress = Instance.new("Frame")
    progress.Name = "Progress"
    progress.Size = UDim2.new(1, 0, 0, 3)
    progress.Position = UDim2.new(0, 0, 1, -3)
    progress.BackgroundColor3 = iconColors[ntype] or iconColors.info
    progress.BackgroundTransparency = 0.4
    progress.BorderSizePixel = 0
    progress.Parent = card

    local progressCorner = Instance.new("UICorner")
    progressCorner.CornerRadius = UDim.new(0, 2)
    progressCorner.Parent = progress

    notif.Size = UDim2.new(1, 0, 0, 90)
    card.Position = UDim2.new(0, 50, 0, 0)
    card.BackgroundTransparency = 0.3

    TweenService:Create(card, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 0.1,
    }):Play()
    TweenService:Create(progress, TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.In), {
        Size = UDim2.new(0, 0, 0, 3),
    }):Play()

    task.delay(duration, function()
        TweenService:Create(card, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Position = UDim2.new(0, 50, 0, 0), BackgroundTransparency = 1,
        }):Play()
        TweenService:Create(notif, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Size = UDim2.new(1, 0, 0, 0),
        }):Play()
        task.delay(0.3, function()
            notif:Destroy()
            self:ProcessQueue()
        end)
    end)
end
-- ==================================================
-- CREATE MAIN GUI
-- ==================================================
local function CreateGUI()
    -- Main ScreenGui
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "MT_Client_Hub"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    local ok, err = pcall(function() ScreenGui.Parent = CoreGui end)
    if not ok then ScreenGui.Parent = PlayerGui end

    -- Blur ScreenGui
    local BlurGui = Instance.new("ScreenGui")
    BlurGui.Name = "MT_Client_Blur"
    BlurGui.ResetOnSpawn = false
    BlurGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    local bok, berr = pcall(function() BlurGui.Parent = CoreGui end)
    if not bok then BlurGui.Parent = PlayerGui end

    local BlurEffect = Instance.new("Frame")
    BlurEffect.Name = "BlurEffect"
    BlurEffect.Size = UDim2.new(1, 0, 1, 0)
    BlurEffect.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    BlurEffect.BackgroundTransparency = 1
    BlurEffect.BorderSizePixel = 0
    BlurEffect.Parent = BlurGui

    local BlurUI = Instance.new("UIBlurEffect")
    BlurUI.Name = "Blur"
    BlurUI.Size = UDim2.new(1, 0, 1, 0)
    BlurUI.Enabled = State.BlurEnabled
    BlurUI.Parent = BlurEffect
    State.BlurUI = BlurUI

    -- Notifications
    local Notifications = NotificationSystem.New(ScreenGui)
    State.Notifications = Notifications

    -- Main Window
    local Window = Instance.new("Frame")
    Window.Name = "MainWindow"
    Window.Size = UDim2.new(0, 750, 0, 520)
    Window.Position = UDim2.new(0.5, -375, 0.5, -260)
    Window.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
    Window.BackgroundTransparency = State.Transparency
    Window.BorderSizePixel = 0
    Window.ClipsDescendants = true
    Window.Parent = ScreenGui

    local WindowCorner = Instance.new("UICorner")
    WindowCorner.CornerRadius = UDim.new(0, 16)
    WindowCorner.Parent = Window

    local WindowStroke = Instance.new("UIStroke")
    WindowStroke.Color = Color3.fromRGB(60, 60, 80)
    WindowStroke.Thickness = 1.5
    WindowStroke.Transparency = 0.6
    WindowStroke.Parent = Window

    local WindowGradient = Instance.new("UIGradient")
    WindowGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 20, 35)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(18, 18, 30)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 20, 35)),
    })
    WindowGradient.Rotation = 45
    WindowGradient.Parent = Window

    -- Dragging
    local dragging, dragInput, dragStart, startPos
    Window.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragStart = input.Position; startPos = Window.Position; dragging = true
        end
    end)
    Window.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    Window.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            Window.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    -- Header
    local Header = Instance.new("Frame")
    Header.Name = "Header"
    Header.Size = UDim2.new(1, 0, 0, 70)
    Header.BackgroundTransparency = 1
    Header.BorderSizePixel = 0
    Header.Parent = Window

    local HeaderGradient = Instance.new("UIGradient")
    HeaderGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(88, 101, 242)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 80, 240)),
    })
    HeaderGradient.Rotation = 45
    HeaderGradient.Parent = Header

    local HeaderTitle = Instance.new("TextLabel")
    HeaderTitle.Size = UDim2.new(0, 200, 0, 28)
    HeaderTitle.Position = UDim2.new(0, 20, 0, 10)
    HeaderTitle.BackgroundTransparency = 1
    HeaderTitle.Text = T("AppTitle")
    HeaderTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
    HeaderTitle.TextSize = 22
    HeaderTitle.Font = Enum.Font.GothamBold
    HeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
    HeaderTitle.Parent = Header

    local HeaderSub = Instance.new("TextLabel")
    HeaderSub.Size = UDim2.new(0, 200, 0, 18)
    HeaderSub.Position = UDim2.new(0, 20, 0, 38)
    HeaderSub.BackgroundTransparency = 1
    HeaderSub.Text = T("AppSubtitle")
    HeaderSub.TextColor3 = Color3.fromRGB(180, 180, 220)
    HeaderSub.TextSize = 13
    HeaderSub.Font = Enum.Font.Gotham
    HeaderSub.TextXAlignment = Enum.TextXAlignment.Left
    HeaderSub.Parent = Header

    local HeaderVer = Instance.new("TextLabel")
    HeaderVer.Size = UDim2.new(0, 80, 0, 18)
    HeaderVer.Position = UDim2.new(1, -90, 0, 10)
    HeaderVer.BackgroundTransparency = 1
    HeaderVer.Text = "v" .. VERSION
    HeaderVer.TextColor3 = Color3.fromRGB(140, 140, 200)
    HeaderVer.TextSize = 11
    HeaderVer.Font = Enum.Font.Gotham
    HeaderVer.TextXAlignment = Enum.TextXAlignment.Right
    HeaderVer.Parent = Header

    local CloseButton = Instance.new("ImageButton")
    CloseButton.Name = "CloseButton"
    CloseButton.Size = UDim2.new(0, 28, 0, 28)
    CloseButton.Position = UDim2.new(1, -38, 0, 10)
    CloseButton.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
    CloseButton.BackgroundTransparency = 0.3
    CloseButton.BorderSizePixel = 0
    CloseButton.Parent = Header

    local CloseCorner = Instance.new("UICorner")
    CloseCorner.CornerRadius = UDim.new(1, 0)
    CloseCorner.Parent = CloseButton

    local CloseIcon = Instance.new("TextLabel")
    CloseIcon.Size = UDim2.new(1, 0, 1, 0)
    CloseIcon.BackgroundTransparency = 1
    CloseIcon.Text = "\u2715"
    CloseIcon.TextColor3 = Color3.fromRGB(255, 255, 255)
    CloseIcon.TextSize = 16
    CloseIcon.Font = Enum.Font.GothamBold
    CloseIcon.Parent = CloseButton

    CloseButton.MouseButton1Click:Connect(function()
        State.IsOpen = false
        TweenService:Create(Window, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Size = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 1,
        }):Play()
        task.delay(0.3, function() ScreenGui.Enabled = false end)
    end)
    CloseButton.MouseEnter:Connect(function()
        TweenService:Create(CloseButton, TweenInfo_Fast, {BackgroundTransparency = 0}):Play()
    end)
    CloseButton.MouseLeave:Connect(function()
        TweenService:Create(CloseButton, TweenInfo_Fast, {BackgroundTransparency = 0.3}):Play()
    end)

    -- Tab Bar
    local TabBar = Instance.new("Frame")
    TabBar.Name = "TabBar"
    TabBar.Size = UDim2.new(1, 0, 0, 40)
    TabBar.Position = UDim2.new(0, 0, 0, 70)
    TabBar.BackgroundColor3 = Color3.fromRGB(12, 12, 22)
    TabBar.BackgroundTransparency = 0.3
    TabBar.BorderSizePixel = 0
    TabBar.Parent = Window

    local TabList = Instance.new("UIListLayout")
    TabList.FillDirection = Enum.FillDirection.Horizontal
    TabList.HorizontalAlignment = Enum.HorizontalAlignment.Left
    TabList.VerticalAlignment = Enum.VerticalAlignment.Center
    TabList.Padding = UDim.new(0, 4)
    TabList.Parent = TabBar

    local TabPadding = Instance.new("UIPadding")
    TabPadding.PaddingLeft = UDim.new(0, 16)
    TabPadding.PaddingRight = UDim.new(0, 16)
    TabPadding.Parent = TabBar

    local Tabs = {"Home", "FixLag", "Shader", "Settings"}
    local TabIcons = {"\uD83C\uDFE0", "\u26A1", "\uD83C\uDFA8", "\u2699"}
    local TabButtons = {}
    local ActiveTab = "Home"

    local TabContent = Instance.new("Frame")
    TabContent.Name = "TabContent"
    TabContent.Size = UDim2.new(1, 0, 1, -115)
    TabContent.Position = UDim2.new(0, 0, 0, 115)
    TabContent.BackgroundTransparency = 1
    TabContent.BorderSizePixel = 0
    TabContent.Parent = Window

    for i, tabName in ipairs(Tabs) do
        local btn = Instance.new("TextButton")
        btn.Name = tabName .. "Tab"
        btn.Size = UDim2.new(0, 100, 0, 30)
        btn.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
        btn.BackgroundTransparency = 0.6
        btn.BorderSizePixel = 0
        btn.Text = ""
        btn.Parent = TabBar

        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 8)
        btnCorner.Parent = btn

        local btnIcon = Instance.new("TextLabel")
        btnIcon.Size = UDim2.new(0, 20, 1, 0)
        btnIcon.Position = UDim2.new(0, 8, 0, 0)
        btnIcon.BackgroundTransparency = 1
        btnIcon.Text = TabIcons[i]
        btnIcon.TextSize = 14
        btnIcon.Parent = btn

        local btnText = Instance.new("TextLabel")
        btnText.Size = UDim2.new(1, -32, 1, 0)
        btnText.Position = UDim2.new(0, 30, 0, 0)
        btnText.BackgroundTransparency = 1
        btnText.Text = T(tabName)
        btnText.TextColor3 = Colors.TextDim
        btnText.TextSize = 13
        btnText.Font = Enum.Font.GothamMedium
        btnText.TextXAlignment = Enum.TextXAlignment.Left
        btnText.Parent = btn

        local btnHighlight = Instance.new("Frame")
        btnHighlight.Name = "Highlight"
        btnHighlight.Size = UDim2.new(1, -10, 0, 2)
        btnHighlight.Position = UDim2.new(0, 5, 1, -3)
        btnHighlight.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
        btnHighlight.BackgroundTransparency = 1
        btnHighlight.BorderSizePixel = 0
        btnHighlight.Parent = btn

        local hlCorner = Instance.new("UICorner")
        hlCorner.CornerRadius = UDim.new(0, 1)
        hlCorner.Parent = btnHighlight

        if tabName == "Home" then
            btn.BackgroundTransparency = 0.3
            btn.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
            btnHighlight.BackgroundTransparency = 0
            btnText.TextColor3 = Color3.fromRGB(255, 255, 255)
        end

        btn.MouseButton1Click:Connect(function()
            if ActiveTab == tabName then return end
            ActiveTab = tabName
            for _, ob in ipairs(TabButtons) do
                local hl = ob:FindFirstChild("Highlight")
                local tx = ob:FindFirstChild("Label")
                TweenService:Create(ob, TweenInfo_Fast, {BackgroundTransparency = 0.6, BackgroundColor3 = Color3.fromRGB(30, 30, 50)}):Play()
                if hl then TweenService:Create(hl, TweenInfo_Fast, {BackgroundTransparency = 1}):Play() end
                if tx then TweenService:Create(tx, TweenInfo_Fast, {TextColor3 = Colors.TextDim}):Play() end
            end
            TweenService:Create(btn, TweenInfo_Fast, {BackgroundTransparency = 0.3, BackgroundColor3 = Color3.fromRGB(88, 101, 242)}):Play()
            TweenService:Create(btnHighlight, TweenInfo_Fast, {BackgroundTransparency = 0}):Play()
            TweenService:Create(btnText, TweenInfo_Fast, {TextColor3 = Color3.fromRGB(255, 255, 255)}):Play()
            for _, c in ipairs(TabContent:GetChildren()) do
                if c:IsA("Frame") or c:IsA("ScrollingFrame") then c.Visible = false end
            end
            local tc = TabContent:FindFirstChild(tabName .. "Content")
            if tc then tc.Visible = true end
        end)
        btn.MouseEnter:Connect(function()
            if ActiveTab ~= tabName then TweenService:Create(btn, TweenInfo_Fast, {BackgroundTransparency = 0.4, BackgroundColor3 = Color3.fromRGB(40, 40, 65)}):Play() end
        end)
        btn.MouseLeave:Connect(function()
            if ActiveTab ~= tabName then TweenService:Create(btn, TweenInfo_Fast, {BackgroundTransparency = 0.6, BackgroundColor3 = Color3.fromRGB(30, 30, 50)}):Play() end
        end)
        table.insert(TabButtons, btn)
    end

    -- Home Content
    local HomeContent = Instance.new("ScrollingFrame")
    HomeContent.Name = "HomeContent"
    HomeContent.Size = UDim2.new(1, 0, 1, 0)
    HomeContent.BackgroundTransparency = 1
    HomeContent.BorderSizePixel = 0
    HomeContent.ScrollBarThickness = 0
    HomeContent.CanvasSize = UDim2.new(0, 0, 0, 0)
    HomeContent.Parent = TabContent

    local HomeList = Instance.new("UIListLayout")
    HomeList.FillDirection = Enum.FillDirection.Vertical
    HomeList.HorizontalAlignment = Enum.HorizontalAlignment.Center
    HomeList.Padding = UDim.new(0, 8)
    HomeList.Parent = HomeContent

    local HomePad = Instance.new("UIPadding")
    HomePad.PaddingTop = UDim.new(0, 12)
    HomePad.PaddingLeft = UDim.new(0, 12)
    HomePad.PaddingRight = UDim.new(0, 12)
    HomePad.Parent = HomeContent

    local HomeInfoItems = {}
    local function CreateHomeCard(title, value, icon, color)
        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, 0, 0, 52)
        card.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
        card.BackgroundTransparency = 0.3
        card.BorderSizePixel = 0
        card.Parent = HomeContent

        local cardCorner = Instance.new("UICorner")
        cardCorner.CornerRadius = UDim.new(0, 10)
        cardCorner.Parent = card

        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(45, 45, 65)
        stroke.Thickness = 1
        stroke.Transparency = 0.7
        stroke.Parent = card

        local iFrame = Instance.new("Frame")
        iFrame.Size = UDim2.new(0, 32, 0, 32)
        iFrame.Position = UDim2.new(0, 10, 0.5, -16)
        iFrame.BackgroundColor3 = color or Colors.Primary
        iFrame.BackgroundTransparency = 0.85
        iFrame.BorderSizePixel = 0
        iFrame.Parent = card
        local iCorner = Instance.new("UICorner")
        iCorner.CornerRadius = UDim.new(0, 8)
        iCorner.Parent = iFrame

        local iLabel = Instance.new("TextLabel")
        iLabel.Size = UDim2.new(1, 0, 1, 0)
        iLabel.BackgroundTransparency = 1
        iLabel.Text = icon or "\u2139"
        iLabel.TextSize = 16
        iLabel.Parent = iFrame

        local tLabel = Instance.new("TextLabel")
        tLabel.Size = UDim2.new(0, 150, 0, 18)
        tLabel.Position = UDim2.new(0, 50, 0, 8)
        tLabel.BackgroundTransparency = 1
        tLabel.Text = title
        tLabel.TextColor3 = Colors.TextDim
        tLabel.TextSize = 12
        tLabel.Font = Enum.Font.Gotham
        tLabel.TextXAlignment = Enum.TextXAlignment.Left
        tLabel.Parent = card

        local vLabel = Instance.new("TextLabel")
        vLabel.Size = UDim2.new(1, -60, 0, 20)
        vLabel.Position = UDim2.new(0, 50, 0, 26)
        vLabel.BackgroundTransparency = 1
        vLabel.Text = value
        vLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        vLabel.TextSize = 15
        vLabel.Font = Enum.Font.GothamBold
        vLabel.TextXAlignment = Enum.TextXAlignment.Left
        vLabel.Parent = card

        return {Card = card, Value = vLabel}
    end

    table.insert(HomeInfoItems, CreateHomeCard(T("CurrentFPS"), "0 FPS", "\u26A1", Color3.fromRGB(0, 200, 255)))
    table.insert(HomeInfoItems, CreateHomeCard(T("RAMTotal"), "0 MB", "\uD83D\uDCBE", Color3.fromRGB(88, 101, 242)))
    table.insert(HomeInfoItems, CreateHomeCard(T("RAMUsed"), "0 MB", "\uD83D\uDCCA", Color3.fromRGB(120, 80, 240)))
    table.insert(HomeInfoItems, CreateHomeCard(T("RobloxMemory"), "0 MB", "\uD83E\uDDE0", Color3.fromRGB(0, 200, 83)))
    table.insert(HomeInfoItems, CreateHomeCard(T("Ping"), "0 ms", "\uD83C\uDF10", Color3.fromRGB(255, 193, 7)))
    table.insert(HomeInfoItems, CreateHomeCard(T("Executor"), EXECUTOR, "\u2699", Color3.fromRGB(33, 150, 243)))
    table.insert(HomeInfoItems, CreateHomeCard(T("PlayerName"), LocalPlayer.Name, "\uD83D\uDC64", Color3.fromRGB(255, 152, 0)))
    table.insert(HomeInfoItems, CreateHomeCard(T("UserID"), tostring(LocalPlayer.UserId), "\uD83C\uDD94", Color3.fromRGB(233, 30, 99)))
    table.insert(HomeInfoItems, CreateHomeCard(T("GameName"), GetGameName(), "\uD83C\uDFAE", Color3.fromRGB(0, 230, 118)))
    table.insert(HomeInfoItems, CreateHomeCard(T("PlaceID"), tostring(game.PlaceId), "\uD83D\uDCCD", Color3.fromRGB(255, 87, 34)))
    table.insert(HomeInfoItems, CreateHomeCard(T("TimePlayed"), "00:00:00", "\u23F1", Color3.fromRGB(156, 39, 176)))
    table.insert(HomeInfoItems, CreateHomeCard(T("CurrentTime"), GetCurrentTimeStr(), "\uD83D\uDD50", Color3.fromRGB(0, 188, 212)))

    task.wait(0.05)
    HomeContent.CanvasSize = UDim2.new(0, 0, 0, HomeList.AbsoluteContentSize.Y + 20)
    -- Fix Lag Content
    local FixLagContent = Instance.new("ScrollingFrame")
    FixLagContent.Name = "FixLagContent"
    FixLagContent.Size = UDim2.new(1, 0, 1, 0)
    FixLagContent.BackgroundTransparency = 1
    FixLagContent.BorderSizePixel = 0
    FixLagContent.ScrollBarThickness = 4
    FixLagContent.ScrollBarImageColor3 = Color3.fromRGB(88, 101, 242)
    FixLagContent.ScrollBarImageTransparency = 0.5
    FixLagContent.Visible = false
    FixLagContent.Parent = TabContent

    local FLList = Instance.new("UIListLayout")
    FLList.FillDirection = Enum.FillDirection.Vertical
    FLList.Padding = UDim.new(0, 6)
    FLList.Parent = FixLagContent

    local FLPad = Instance.new("UIPadding")
    FLPad.PaddingTop = UDim.new(0, 12)
    FLPad.PaddingLeft = UDim.new(0, 12)
    FLPad.PaddingRight = UDim.new(0, 12)
    FLPad.Parent = FixLagContent

    local ToggleStates = {}
    local ToggleRefs = {}

    local function CreateToggle(parent, label, key, default)
        if default == nil then default = false end
        local container = Instance.new("Frame")
        container.Name = "Toggle_" .. key
        container.Size = UDim2.new(1, 0, 0, 42)
        container.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
        container.BackgroundTransparency = 0.4
        container.BorderSizePixel = 0
        container.Parent = parent

        local cCorner = Instance.new("UICorner")
        cCorner.CornerRadius = UDim.new(0, 8)
        cCorner.Parent = container

        local cStroke = Instance.new("UIStroke")
        cStroke.Color = Color3.fromRGB(45, 45, 65)
        cStroke.Thickness = 1
        cStroke.Transparency = 0.75
        cStroke.Parent = container

        local lWidget = Instance.new("TextLabel")
        lWidget.Size = UDim2.new(1, -70, 1, 0)
        lWidget.Position = UDim2.new(0, 14, 0, 0)
        lWidget.BackgroundTransparency = 1
        lWidget.Text = label
        lWidget.TextColor3 = Colors.Text
        lWidget.TextSize = 13
        lWidget.Font = Enum.Font.GothamMedium
        lWidget.TextXAlignment = Enum.TextXAlignment.Left
        lWidget.Parent = container

        local tFrame = Instance.new("Frame")
        tFrame.Size = UDim2.new(0, 44, 0, 22)
        tFrame.Position = UDim2.new(1, -58, 0.5, -11)
        tFrame.BackgroundColor3 = default and Colors.ToggleOn or Colors.ToggleOff
        tFrame.BackgroundTransparency = 0.3
        tFrame.BorderSizePixel = 0
        tFrame.Parent = container

        local tCorner = Instance.new("UICorner")
        tCorner.CornerRadius = UDim.new(1, 0)
        tCorner.Parent = tFrame

        local tKnob = Instance.new("Frame")
        tKnob.Size = UDim2.new(0, 18, 0, 18)
        tKnob.Position = UDim2.new(0, default and 24 or 2, 0.5, -9)
        tKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        tKnob.BorderSizePixel = 0
        tKnob.Parent = tFrame

        local kCorner = Instance.new("UICorner")
        kCorner.CornerRadius = UDim.new(1, 0)
        kCorner.Parent = tKnob

        local sLabel = Instance.new("TextLabel")
        sLabel.Size = UDim2.new(0, 30, 1, 0)
        sLabel.Position = UDim2.new(1, -32, 0, 0)
        sLabel.BackgroundTransparency = 1
        sLabel.Text = default and T("ON") or T("OFF")
        sLabel.TextColor3 = default and Colors.ToggleOn or Colors.TextDim
        sLabel.TextSize = 10
        sLabel.Font = Enum.Font.GothamBold
        sLabel.TextXAlignment = Enum.TextXAlignment.Center
        sLabel.Parent = container

        local isOn = default
        ToggleStates[key] = isOn
        State.ActiveToggles[key] = isOn

        local function UpdateToggle(state, silent)
            isOn = state; ToggleStates[key] = state; State.ActiveToggles[key] = state
            TweenService:Create(tFrame, TweenInfo_Fast, {BackgroundColor3 = state and Colors.ToggleOn or Colors.ToggleOff}):Play()
            TweenService:Create(tKnob, TweenInfo_Fast, {Position = UDim2.new(0, state and 24 or 2, 0.5, -9)}):Play()
            TweenService:Create(sLabel, TweenInfo_Fast, {TextColor3 = state and Colors.ToggleOn or Colors.TextDim}):Play()
            sLabel.Text = state and T("ON") or T("OFF")
            if not silent then
                if state then Notifications:Show(T("FeatureEnabled"), label, "success", 2)
                else Notifications:Show(T("FeatureDisabled"), label, "info", 2) end
            end
        end

        container.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                UpdateToggle(not isOn)
                if State.OnToggleChanged then State.OnToggleChanged(key, isOn) end
                local ripple = Instance.new("Frame")
                ripple.Size = UDim2.new(0, 0, 0, 0)
                ripple.Position = UDim2.new(0, input.Position.X - container.AbsolutePosition.X - 100, 0, input.Position.Y - container.AbsolutePosition.Y - 100)
                ripple.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                ripple.BackgroundTransparency = 0.85
                ripple.BorderSizePixel = 0
                ripple.Parent = container
                Instance.new("UICorner").CornerRadius = UDim.new(1, 0)
                TweenService:Create(ripple, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(0, 200, 0, 200), BackgroundTransparency = 1}):Play()
                task.delay(0.6, function() ripple:Destroy() end)
            end
        end)

        return {Container = container, Update = UpdateToggle, IsOn = function() return isOn end, Set = function(s) UpdateToggle(s, true) end}
    end

    local FixLagToggleKeys = {
        "FixLagMaster", "RemoveTextures", "RemoveDecals", "RemoveSurfaceAppearance",
        "RemoveSky", "RemoveAtmosphere", "RemoveClouds", "RemoveShadows",
        "RemoveBloom", "RemoveSunRays", "RemoveBlur", "RemoveColorCorrection",
        "RemoveDepthOfField", "RemoveParticleEffects", "RemoveFire", "RemoveSmoke",
        "RemoveSparkles", "RemoveExplosionEffects", "RemoveTrails", "RemoveBeams",
        "RemoveHighlight", "RemoveNPCEffects", "RemoveAnimationEffects",
        "LowGraphics", "BoosterFPS", "GarbageCollector", "MemoryCleaner",
        "AutoOptimize", "ExtremeFPSMode", "MobileOptimization", "RestoreOriginalGraphics",
    }

    for _, key in ipairs(FixLagToggleKeys) do
        ToggleRefs[key] = CreateToggle(FixLagContent, T(key), key, false)
    end

    task.wait(0.05)
    FixLagContent.CanvasSize = UDim2.new(0, 0, 0, FLList.AbsoluteContentSize.Y + 20)

    -- Shader Content
    local ShaderContent = Instance.new("ScrollingFrame")
    ShaderContent.Name = "ShaderContent"
    ShaderContent.Size = UDim2.new(1, 0, 1, 0)
    ShaderContent.BackgroundTransparency = 1
    ShaderContent.BorderSizePixel = 0
    ShaderContent.ScrollBarThickness = 4
    ShaderContent.ScrollBarImageColor3 = Color3.fromRGB(88, 101, 242)
    ShaderContent.ScrollBarImageTransparency = 0.5
    ShaderContent.Visible = false
    ShaderContent.Parent = TabContent

    local SHList = Instance.new("UIListLayout")
    SHList.FillDirection = Enum.FillDirection.Vertical
    SHList.Padding = UDim.new(0, 6)
    SHList.Parent = ShaderContent

    local SHPad = Instance.new("UIPadding")
    SHPad.PaddingTop = UDim.new(0, 12)
    SHPad.PaddingLeft = UDim.new(0, 12)
    SHPad.PaddingRight = UDim.new(0, 12)
    SHPad.Parent = ShaderContent

    local ShaderOptions = {"DefaultRoblox", "FPSShader", "VibrantShader", "BrightShader", "DarkShader", "UltraShader", "NightMode", "DayMode", "SunsetMode", "CartoonShader", "RealisticShader"}
    local ShaderButtons = {}
    local ActiveShaderKey = "DefaultRoblox"

    for _, key in ipairs(ShaderOptions) do
        local btn = Instance.new("TextButton")
        btn.Name = key
        btn.Size = UDim2.new(1, 0, 0, 44)
        btn.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
        btn.BackgroundTransparency = 0.4
        btn.BorderSizePixel = 0
        btn.Text = ""
        btn.Parent = ShaderContent

        Instance.new("UICorner").CornerRadius = UDim.new(0, 10)
        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(45, 45, 65)
        stroke.Thickness = 1
        stroke.Transparency = 0.75
        stroke.Parent = btn

        local bLabel = Instance.new("TextLabel")
        bLabel.Size = UDim2.new(1, -50, 1, 0)
        bLabel.Position = UDim2.new(0, 16, 0, 0)
        bLabel.BackgroundTransparency = 1
        bLabel.Text = T(key)
        bLabel.TextColor3 = Colors.Text
        bLabel.TextSize = 13
        bLabel.Font = Enum.Font.GothamMedium
        bLabel.TextXAlignment = Enum.TextXAlignment.Left
        bLabel.Parent = btn

        local cFrame = Instance.new("Frame")
        cFrame.Size = UDim2.new(0, 20, 0, 20)
        cFrame.Position = UDim2.new(1, -30, 0.5, -10)
        cFrame.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
        cFrame.BackgroundTransparency = key == ActiveShaderKey and 0.2 or 1
        cFrame.BorderSizePixel = 0
        cFrame.Parent = btn

        Instance.new("UICorner").CornerRadius = UDim.new(0, 6)
        local cIcon = Instance.new("TextLabel")
        cIcon.Size = UDim2.new(1, 0, 1, 0)
        cIcon.BackgroundTransparency = 1
        cIcon.Text = "\u2713"
        cIcon.TextColor3 = Color3.fromRGB(255, 255, 255)
        cIcon.TextSize = 14
        cIcon.Font = Enum.Font.GothamBold
        cIcon.Visible = key == ActiveShaderKey
        cIcon.Parent = cFrame

        btn.MouseButton1Click:Connect(function()
            if ActiveShaderKey == key then return end
            ActiveShaderKey = key; State.Shader = key
            for _, ob in ipairs(ShaderButtons) do
                local cf = ob:FindFirstChild("Check")
                local ci = cf and cf:FindFirstChild("Icon")
                if cf then TweenService:Create(cf, TweenInfo_Fast, {BackgroundTransparency = 1}):Play() end
                if ci then ci.Visible = false end
            end
            TweenService:Create(cFrame, TweenInfo_Fast, {BackgroundTransparency = 0.2}):Play()
            cIcon.Visible = true
            if State.OnShaderChanged then State.OnShaderChanged(key) end
            Notifications:Show(T("ShaderAppliedMsg"), T(key), "success", 2)
        end)
        btn.MouseEnter:Connect(function()
            if ActiveShaderKey ~= key then TweenService:Create(btn, TweenInfo_Fast, {BackgroundTransparency = 0.2}):Play() end
        end)
        btn.MouseLeave:Connect(function()
            if ActiveShaderKey ~= key then TweenService:Create(btn, TweenInfo_Fast, {BackgroundTransparency = 0.4}):Play() end
        end)
        table.insert(ShaderButtons, btn)
    end

    task.wait(0.05)
    ShaderContent.CanvasSize = UDim2.new(0, 0, 0, SHList.AbsoluteContentSize.Y + 20)
    -- Settings Content
    local SettingsContent = Instance.new("ScrollingFrame")
    SettingsContent.Name = "SettingsContent"
    SettingsContent.Size = UDim2.new(1, 0, 1, 0)
    SettingsContent.BackgroundTransparency = 1
    SettingsContent.BorderSizePixel = 0
    SettingsContent.ScrollBarThickness = 4
    SettingsContent.ScrollBarImageColor3 = Color3.fromRGB(88, 101, 242)
    SettingsContent.ScrollBarImageTransparency = 0.5
    SettingsContent.Visible = false
    SettingsContent.Parent = TabContent

    local STList = Instance.new("UIListLayout")
    STList.FillDirection = Enum.FillDirection.Vertical
    STList.Padding = UDim.new(0, 8)
    STList.Parent = SettingsContent

    local STPad = Instance.new("UIPadding")
    STPad.PaddingTop = UDim.new(0, 12)
    STPad.PaddingLeft = UDim.new(0, 12)
    STPad.PaddingRight = UDim.new(0, 12)
    STPad.Parent = SettingsContent

    -- Language
    local LSect = Instance.new("Frame"); LSect.Size = UDim2.new(1, 0, 0, 0); LSect.BackgroundTransparency = 1; LSect.BorderSizePixel = 0; LSect.Parent = SettingsContent
    local LLList = Instance.new("UIListLayout"); LLList.Padding = UDim.new(0, 6); LLList.Parent = LSect
    local LLabel = Instance.new("TextLabel"); LLabel.Size = UDim2.new(1, 0, 0, 24); LLabel.BackgroundTransparency = 1; LLabel.Text = T("Language"); LLabel.TextColor3 = Colors.Primary; LLabel.TextSize = 14; LLabel.Font = Enum.Font.GothamBold; LLabel.TextXAlignment = Enum.TextXAlignment.Left; LLabel.Parent = LSect

    local SearchBox = Instance.new("TextBox")
    SearchBox.Size = UDim2.new(1, 0, 0, 36)
    SearchBox.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
    SearchBox.BackgroundTransparency = 0.3
    SearchBox.BorderSizePixel = 0
    SearchBox.PlaceholderText = T("SearchLanguage")
    SearchBox.PlaceholderColor3 = Colors.TextDim
    SearchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    SearchBox.TextSize = 13
    SearchBox.Font = Enum.Font.Gotham
    SearchBox.ClearTextOnFocus = false
    SearchBox.Parent = LSect
    Instance.new("UICorner").CornerRadius = UDim.new(0, 8)
    local sStroke = Instance.new("UIStroke"); sStroke.Color = Color3.fromRGB(45, 45, 65); sStroke.Thickness = 1; sStroke.Transparency = 0.7; sStroke.Parent = SearchBox

    local LFrame = Instance.new("Frame"); LFrame.Name = "LFrame"; LFrame.Size = UDim2.new(1, 0, 0, 0); LFrame.BackgroundTransparency = 1; LFrame.BorderSizePixel = 0; LFrame.ClipsDescendants = true; LFrame.Parent = LSect
    local LFL = Instance.new("UIListLayout"); LFL.Padding = UDim.new(0, 4); LFL.Parent = LFrame

    local LangKeys = {"English", "Vietnamese", "Thai", "Chinese", "Japanese", "Korean", "Spanish", "French", "German", "Russian", "Arabic", "Portuguese", "Indonesian"}
    local LangBtns = {}
    local LangRefs = {}

    local function MakeLangBtn(lk)
        local btn = Instance.new("TextButton")
        btn.Name = lk; btn.Size = UDim2.new(1, 0, 0, 34); btn.BackgroundColor3 = Color3.fromRGB(20, 20, 35); btn.BackgroundTransparency = 0.5; btn.BorderSizePixel = 0; btn.Text = ""; btn.Parent = LFrame
        Instance.new("UICorner").CornerRadius = UDim.new(0, 8)
        local stroke = Instance.new("UIStroke"); stroke.Color = Color3.fromRGB(45, 45, 65); stroke.Thickness = 1; stroke.Transparency = 0.8; stroke.Parent = btn
        local flag = Instance.new("TextLabel"); flag.Size = UDim2.new(0, 24, 1, 0); flag.Position = UDim2.new(0, 8, 0, 0); flag.BackgroundTransparency = 1; flag.Text = ""; flag.TextSize = 16; flag.Parent = btn
        local name = Instance.new("TextLabel"); name.Size = UDim2.new(1, -70, 1, 0); name.Position = UDim2.new(0, 38, 0, 0); name.BackgroundTransparency = 1; name.Text = lk; name.TextColor3 = Colors.Text; name.TextSize = 13; name.Font = Enum.Font.GothamMedium; name.TextXAlignment = Enum.TextXAlignment.Left; name.Parent = btn
        local cf = Instance.new("Frame"); cf.Size = UDim2.new(0, 18, 0, 18); cf.Position = UDim2.new(1, -26, 0.5, -9); cf.BackgroundColor3 = Colors.Primary; cf.BackgroundTransparency = lk == State.Language and 0.2 or 1; cf.BorderSizePixel = 0; cf.Parent = btn
        Instance.new("UICorner").CornerRadius = UDim.new(0, 5)
        local ci = Instance.new("TextLabel"); ci.Size = UDim2.new(1, 0, 1, 0); ci.BackgroundTransparency = 1; ci.Text = "\u2713"; ci.TextColor3 = Color3.fromRGB(255, 255, 255); ci.TextSize = 12; ci.Font = Enum.Font.GothamBold; ci.Visible = lk == State.Language; ci.Parent = cf
        btn.MouseButton1Click:Connect(function()
            if State.Language == lk then return end
            SetLanguage(lk)
            for _, ob in ipairs(LangBtns) do
                local ocf = ob:FindFirstChild("Check"); local oci = ocf and ocf:FindFirstChild("Icon")
                if ocf then TweenService:Create(ocf, TweenInfo_Fast, {BackgroundTransparency = 1}):Play() end
                if oci then oci.Visible = false end
            end
            TweenService:Create(cf, TweenInfo_Fast, {BackgroundTransparency = 0.2}):Play()
            ci.Visible = true
            RefreshUI()
            Notifications:Show(T("SuccessMsg"), lk .. " " .. T("ConfigLoaded"), "success", 2)
        end)
        btn.MouseEnter:Connect(function() TweenService:Create(btn, TweenInfo_Fast, {BackgroundTransparency = 0.3}):Play() end)
        btn.MouseLeave:Connect(function() TweenService:Create(btn, TweenInfo_Fast, {BackgroundTransparency = 0.5}):Play() end)
        table.insert(LangBtns, btn)
        LangRefs[lk] = btn
        return btn
    end

    for _, lk in ipairs(LangKeys) do MakeLangBtn(lk) end
    SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        local q = SearchBox.Text:lower()
        for _, lk in ipairs(LangKeys) do
            local btn = LangRefs[lk]
            if btn then btn.Visible = q == "" or lk:lower():find(q, 1, true) ~= nil end
        end
        task.wait(0.05); LFrame.Size = UDim2.new(1, 0, 0, LFL.AbsoluteContentSize.Y)
    end)
    task.wait(0.05); LFrame.Size = UDim2.new(1, 0, 0, LFL.AbsoluteContentSize.Y)
    LSect.Size = UDim2.new(1, 0, 0, LLList.AbsoluteContentSize.Y)

    -- Appearance
    local ASect = Instance.new("Frame"); ASect.Size = UDim2.new(1, 0, 0, 0); ASect.BackgroundTransparency = 1; ASect.BorderSizePixel = 0; ASect.Parent = SettingsContent
    local ALList = Instance.new("UIListLayout"); ALList.Padding = UDim.new(0, 6); ALList.Parent = ASect
    local ALabel = Instance.new("TextLabel"); ALabel.Size = UDim2.new(1, 0, 0, 24); ALabel.BackgroundTransparency = 1; ALabel.Text = T("Appearance"); ALabel.TextColor3 = Colors.Primary; ALabel.TextSize = 14; ALabel.Font = Enum.Font.GothamBold; ALabel.TextXAlignment = Enum.TextXAlignment.Left; ALabel.Parent = ASect

    -- Theme Row
    local TRow = Instance.new("Frame"); TRow.Size = UDim2.new(1, 0, 0, 36); TRow.BackgroundTransparency = 1; TRow.Parent = ASect
    local TLabel = Instance.new("TextLabel"); TLabel.Size = UDim2.new(0, 80, 1, 0); TLabel.BackgroundTransparency = 1; TLabel.Text = T("Theme"); TLabel.TextColor3 = Colors.Text; TLabel.TextSize = 13; TLabel.Font = Enum.Font.GothamMedium; TLabel.TextXAlignment = Enum.TextXAlignment.Left; TLabel.Parent = TRow

    local function MakeThemeBtn(tname, pos)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 60, 0, 30)
        btn.Position = UDim2.new(0, 85 + ((pos-1) * 68), 0.5, -15)
        btn.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
        btn.BackgroundTransparency = 0.4
        btn.BorderSizePixel = 0
        btn.Text = ""
        btn.Parent = TRow
        Instance.new("UICorner").CornerRadius = UDim.new(0, 8)
        local hl = Instance.new("Frame"); hl.Size = UDim2.new(1, 0, 0, 2); hl.Position = UDim2.new(0, 0, 1, -2); hl.BackgroundColor3 = Colors.Primary; hl.BorderSizePixel = 0; hl.Parent = btn
        Instance.new("UICorner").CornerRadius = UDim.new(0, 1)
        local tx = Instance.new("TextLabel"); tx.Size = UDim2.new(1, 0, 1, 0); tx.BackgroundTransparency = 1; tx.Text = T(tname); tx.TextColor3 = Colors.Text; tx.TextSize = 12; tx.Font = Enum.Font.GothamMedium; tx.Parent = btn
        btn.MouseButton1Click:Connect(function()
            State.Theme = tname
            ApplyTheme(tname)
            Notifications:Show(T("SuccessMsg"), tname .. " " .. T("ConfigLoaded"), "success", 2)
        end)
        return btn
    end
    MakeThemeBtn("Dark", 1); MakeThemeBtn("Light", 2); MakeThemeBtn("AMOLED", 3)

    -- Config Section
    local CSect = Instance.new("Frame"); CSect.Size = UDim2.new(1, 0, 0, 0); CSect.BackgroundTransparency = 1; CSect.BorderSizePixel = 0; CSect.Parent = SettingsContent
    local CLList = Instance.new("UIListLayout"); CLList.Padding = UDim.new(0, 6); CLList.Parent = CSect

    local function ConfigButton(label, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 36)
        btn.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
        btn.BackgroundTransparency = 0.4
        btn.BorderSizePixel = 0
        btn.Text = ""
        btn.Parent = CSect
        Instance.new("UICorner").CornerRadius = UDim.new(0, 8)
        local stroke = Instance.new("UIStroke"); stroke.Color = Color3.fromRGB(45, 45, 65); stroke.Thickness = 1; stroke.Transparency = 0.75; stroke.Parent = btn
        local tx = Instance.new("TextLabel"); tx.Size = UDim2.new(1, -16, 1, 0); tx.Position = UDim2.new(0, 16, 0, 0); tx.BackgroundTransparency = 1; tx.Text = label; tx.TextColor3 = Colors.Text; tx.TextSize = 13; tx.Font = Enum.Font.GothamMedium; tx.TextXAlignment = Enum.TextXAlignment.Left; tx.Parent = btn
        btn.MouseButton1Click:Connect(callback)
        btn.MouseEnter:Connect(function() TweenService:Create(btn, TweenInfo_Fast, {BackgroundTransparency = 0.2}):Play() end)
        btn.MouseLeave:Connect(function() TweenService:Create(btn, TweenInfo_Fast, {BackgroundTransparency = 0.4}):Play() end)
        return btn
    end

    ConfigButton(T("SaveConfig"), function() SaveConfig(); Notifications:Show(T("SuccessMsg"), T("ConfigSaved"), "success", 2) end)
    ConfigButton(T("LoadConfig"), function() LoadConfig(); Notifications:Show(T("SuccessMsg"), T("ConfigLoaded"), "success", 2) end)

    task.wait(0.05); CSect.Size = UDim2.new(1, 0, 0, CLList.AbsoluteContentSize.Y)
    task.wait(0.1)
    SettingsContent.CanvasSize = UDim2.new(0, 0, 0, STList.AbsoluteContentSize.Y + 20)

    State._TabContent = TabContent
    State._HomeInfoItems = HomeInfoItems

    return {
        ScreenGui = ScreenGui, BlurGui = BlurGui, Window = Window,
        HomeContent = HomeContent, HomeInfoItems = HomeInfoItems,
        FixLagContent = FixLagContent, ToggleRefs = ToggleRefs,
        ShaderContent = ShaderContent, ShaderButtons = ShaderButtons, ShaderOptions = ShaderOptions,
        SettingsContent = SettingsContent, TabContent = TabContent,
        Notifications = Notifications, BlurUI = BlurUI,
    }
end
-- ==================================================
-- FPS OPTIMIZATION FUNCTIONS
-- ==================================================
local function RemoveAllOfType(className)
    local instances = Workspace:GetDescendants()
    local count = 0
    for _, inst in ipairs(instances) do
        if inst:IsA(className) then
            inst:Destroy()
            count = count + 1
        end
    end
    return count
end

local function ApplyFixLag(forceOff)
    local active = not forceOff and State.ActiveToggles.FixLagMaster and State.ActiveToggles
    if forceOff or not active then
        -- Restore defaults where possible
        Lighting.GlobalShadows = true
        Lighting.FogEnd = State.OriginalSettings.FogEnd or 100000
        pcall(function() Workspace.Terrain.Decoration = true end)
        State.FixLagMaster = false
        return
    end

    State.FixLagMaster = true
    BackupLighting()

    if active.RemoveTextures then RemoveAllOfType("Texture") end
    if active.RemoveSurfaceAppearance then RemoveAllOfType("SurfaceAppearance") end
    if active.RemoveDecals then RemoveAllOfType("Decal") end
    if active.RemoveParticleEffects then
        RemoveAllOfType("ParticleEmitter")
        RemoveAllOfType("Trail")
    end
    if active.RemoveSmoke then RemoveAllOfType("Smoke") end
    if active.RemoveFire then RemoveAllOfType("Fire") end
    if active.RemoveSparkles then RemoveAllOfType("Sparkles") end
    if active.RemoveExplosionEffects then RemoveAllOfType("Explosion") end
    if active.RemoveTrails then RemoveAllOfType("Trail") end
    if active.RemoveBeams then RemoveAllOfType("Beam") end
    if active.RemoveHighlight then RemoveAllOfType("Highlight") end
    if active.RemoveAtmosphere then
        local atmos = Lighting:FindFirstChildOfClass("Atmosphere")
        if atmos then atmos:Destroy() end
    end
    if active.RemoveClouds then
        local clouds = Lighting:FindFirstChildOfClass("Clouds")
        if clouds then clouds:Destroy() end
    end
    if active.RemoveSky then
        local sky = Lighting:FindFirstChildOfClass("Sky")
        if sky then sky:Destroy() end
    end
    if active.RemoveBloom then
        local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
        if bloom then bloom.Enabled = false end
    end
    if active.RemoveSunRays then
        local sunRays = Lighting:FindFirstChildOfClass("SunRaysEffect")
        if sunRays then sunRays.Enabled = false end
    end
    if active.RemoveBlur then
        local blur = Lighting:FindFirstChildOfClass("BlurEffect")
        if blur then blur.Enabled = false end
    end
    if active.RemoveColorCorrection then
        local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
        if cc then cc.Enabled = false end
    end
    if active.RemoveDepthOfField then
        local dof = Lighting:FindFirstChildOfClass("DepthOfFieldEffect")
        if dof then dof.Enabled = false end
    end
    if active.RemoveShadows then
        Lighting.GlobalShadows = false
    end
    if active.LowGraphics then
        pcall(function() Workspace.Terrain.Decoration = false end)
        Lighting.FogEnd = 100
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("BasePart") then
                v.Material = Enum.Material.Plastic
            end
        end
    end
    if active.BoosterFPS then
        settings().Rendering.QualityLevel = 1
        settings().Rendering.FrameRateTarget = 120
    end
    if active.ExtremeFPSMode then
        Lighting.GlobalShadows = false
        settings().Rendering.QualityLevel = 1
        settings().Rendering.FrameRateTarget = 240
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("BasePart") then v.Material = Enum.Material.Plastic end
            if v:IsA("Decal") then v:Destroy() end
            if v:IsA("Texture") then v:Destroy() end
        end
    end
    if active.MobileOptimization then
        settings().Rendering.QualityLevel = 1
        settings().Rendering.FrameRateTarget = 60
    end
    if active.RestoreOriginalGraphics then
        RestoreLighting()
        settings().Rendering.QualityLevel = 10
        settings().Rendering.FrameRateTarget = 60
        pcall(function() Workspace.Terrain.Decoration = true end)
    end
end

-- ==================================================
-- SHADER FUNCTIONS
-- ==================================================
local function ApplyShader(shaderKey)
    BackupLighting()
    RestoreLighting()

    if not shaderKey or shaderKey == "DefaultRoblox" then
        State.ShaderApplied = false
        return
    end

    State.ShaderApplied = true

    if shaderKey == "FPSShader" then
        Lighting.Brightness = 2; Lighting.Ambient = Color3.fromRGB(100, 100, 100)
        Lighting.ColorShift_Top = Color3.fromRGB(200, 200, 230); Lighting.ColorShift_Bottom = Color3.fromRGB(0, 0, 0)
        Lighting.EnvironmentDiffuseScale = 0.5; Lighting.EnvironmentSpecularScale = 0.2
    elseif shaderKey == "VibrantShader" then
        Lighting.Brightness = 1.5; Lighting.Ambient = Color3.fromRGB(150, 100, 200)
        Lighting.ColorShift_Top = Color3.fromRGB(255, 200, 255); Lighting.ColorShift_Bottom = Color3.fromRGB(50, 0, 100)
        Lighting.EnvironmentDiffuseScale = 1.2; Lighting.EnvironmentSpecularScale = 1.5
    elseif shaderKey == "BrightShader" then
        Lighting.Brightness = 3; Lighting.Ambient = Color3.fromRGB(200, 200, 200)
        Lighting.ColorShift_Top = Color3.fromRGB(255, 255, 255); Lighting.ColorShift_Bottom = Color3.fromRGB(200, 200, 200)
        Lighting.ExposureCompensation = 1; Lighting.EnvironmentDiffuseScale = 1.5
    elseif shaderKey == "DarkShader" then
        Lighting.Brightness = 0.5; Lighting.Ambient = Color3.fromRGB(30, 30, 30)
        Lighting.ColorShift_Top = Color3.fromRGB(50, 50, 80); Lighting.ColorShift_Bottom = Color3.fromRGB(0, 0, 0)
        Lighting.ExposureCompensation = -1; Lighting.OutdoorAmbient = Color3.fromRGB(20, 20, 50)
    elseif shaderKey == "UltraShader" then
        Lighting.Brightness = 2.5; Lighting.Ambient = Color3.fromRGB(180, 180, 220)
        Lighting.ColorShift_Top = Color3.fromRGB(255, 230, 200); Lighting.ColorShift_Bottom = Color3.fromRGB(100, 80, 150)
        Lighting.EnvironmentDiffuseScale = 2; Lighting.EnvironmentSpecularScale = 2
        Lighting.ShadowSoftness = 5; Lighting.Technology = Enum.Technology.Future
    elseif shaderKey == "NightMode" then
        Lighting.ClockTime = 0; Lighting.Brightness = 0.3
        Lighting.Ambient = Color3.fromRGB(10, 10, 30); Lighting.OutdoorAmbient = Color3.fromRGB(5, 5, 20)
        Lighting.ColorShift_Top = Color3.fromRGB(20, 20, 50); Lighting.ColorShift_Bottom = Color3.fromRGB(0, 0, 10)
        Lighting.ShadowSoftness = 10
    elseif shaderKey == "DayMode" then
        Lighting.ClockTime = 12; Lighting.Brightness = 2.5
        Lighting.Ambient = Color3.fromRGB(200, 200, 200); Lighting.OutdoorAmbient = Color3.fromRGB(180, 180, 200)
        Lighting.ColorShift_Top = Color3.fromRGB(255, 255, 255); Lighting.ColorShift_Bottom = Color3.fromRGB(150, 150, 200)
    elseif shaderKey == "SunsetMode" then
        Lighting.ClockTime = 18; Lighting.Brightness = 1.5
        Lighting.Ambient = Color3.fromRGB(200, 100, 50); Lighting.OutdoorAmbient = Color3.fromRGB(150, 80, 30)
        Lighting.ColorShift_Top = Color3.fromRGB(255, 150, 80); Lighting.ColorShift_Bottom = Color3.fromRGB(100, 30, 0)
        Lighting.FogColor = Color3.fromRGB(200, 100, 50)
    elseif shaderKey == "CartoonShader" then
        Lighting.Brightness = 1.8; Lighting.Ambient = Color3.fromRGB(200, 200, 255)
        Lighting.ColorShift_Top = Color3.fromRGB(255, 200, 200); Lighting.ColorShift_Bottom = Color3.fromRGB(100, 100, 200)
        Lighting.EnvironmentDiffuseScale = 0.8; Lighting.EnvironmentSpecularScale = 2
        Lighting.Technology = Enum.Technology.Compatibility
    elseif shaderKey == "RealisticShader" then
        Lighting.Brightness = 1.2; Lighting.Ambient = Color3.fromRGB(80, 80, 100)
        Lighting.ColorShift_Top = Color3.fromRGB(220, 220, 255); Lighting.ColorShift_Bottom = Color3.fromRGB(30, 30, 60)
        Lighting.EnvironmentDiffuseScale = 1.5; Lighting.EnvironmentSpecularScale = 2
        Lighting.Technology = Enum.Technology.Future; Lighting.ShadowSoftness = 8
        Lighting.ExposureCompensation = 0.5
    end
end

-- ==================================================
-- CONFIG SYSTEM
-- ==================================================
local Configs = {}
local CurrentConfig = "Default"

local function GetConfigPath(name)
    return "MT_Client_Config_" .. name
end

local function SaveConfig(name)
    local configName = name or CurrentConfig
    local data = {
        Theme = State.Theme, Language = State.Language, Shader = State.Shader,
        AccentColor = {R = State.AccentColor.R, G = State.AccentColor.G, B = State.AccentColor.B},
        Transparency = State.Transparency, UiScale = State.UiScale, AnimSpeed = State.AnimSpeed,
        BlurEnabled = State.BlurEnabled, SoundEnabled = State.SoundEnabled,
        AutoSave = State.AutoSave, LoadLastConfig = State.LoadLastConfig,
        Toggles = {}, WindowPosition = State.WindowPosition, WindowSize = State.WindowSize,
    }
    for k, v in pairs(State.ActiveToggles) do data.Toggles[k] = v end
    local ok, json = pcall(function() return HttpService:JSONEncode(data) end)
    if ok then pcall(writefile, GetConfigPath(configName), json) end
    Configs[configName] = data
    CurrentConfig = configName
end

local function LoadConfig(name)
    local configName = name or CurrentConfig
    local path = GetConfigPath(configName)
    if not isfile(path) then Notifications:Show(T("ErrorMsg"), T("NoConfigs"), "error", 2) return end
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
    if not ok then Notifications:Show(T("ErrorMsg"), T("ErrorMsg"), "error", 2) return end

    State.Theme = data.Theme or "Dark"
    State.Language = data.Language or "English"
    SetLanguage(State.Language)
    if data.Shader then ApplyShader(data.Shader) end
    if data.AccentColor then State.AccentColor = Color3.fromRGB(data.AccentColor.R, data.AccentColor.G, data.AccentColor.B) end
    if data.Transparency then State.Transparency = data.Transparency end
    if data.UiScale then State.UiScale = data.UiScale end
    if data.AnimSpeed then State.AnimSpeed = data.AnimSpeed end
    if data.BlurEnabled ~= nil then State.BlurEnabled = data.BlurEnabled end
    if data.SoundEnabled ~= nil then State.SoundEnabled = data.SoundEnabled end
    if data.AutoSave ~= nil then State.AutoSave = data.AutoSave end
    if data.LoadLastConfig ~= nil then State.LoadLastConfig = data.LoadLastConfig end

    if data.Toggles then
        for k, v in pairs(data.Toggles) do
            State.ActiveToggles[k] = v
            if ToggleRefs[k] then ToggleRefs[k]:Set(v) end
        end
    end
    ApplyFixLag()
    RefreshUI()
    Notifications:Show(T("SuccessMsg"), T("ConfigLoaded"), "success", 2)
end

local function ListConfigs()
    local ok, files = pcall(listfiles)
    if not ok then return {} end
    local configs = {}
    for _, f in ipairs(files) do
        local name = f:match("MT_Client_Config_(.+)")
        if name then table.insert(configs, name) end
    end
    return configs
end

-- ==================================================
-- THEME / UI REFRESH
-- ==================================================
function ApplyTheme(theme)
    if theme == "Light" then
        Window.BackgroundColor3 = Color3.fromRGB(235, 235, 245)
        for _, item in ipairs(HomeInfoItems) do
            item.Card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            item.Card:FindFirstChild("Value").TextColor3 = Color3.fromRGB(30, 30, 50)
        end
        Notifications:Show(T("SuccessMsg"), T("Theme") .. ": Light", "success", 1.5)
    elseif theme == "AMOLED" then
        Window.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        Notifications:Show(T("SuccessMsg"), T("Theme") .. ": AMOLED", "success", 1.5)
    else
        Window.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
        for _, item in ipairs(HomeInfoItems) do
            item.Card.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
            item.Card:FindFirstChild("Value").TextColor3 = Color3.fromRGB(255, 255, 255)
        end
        Notifications:Show(T("SuccessMsg"), T("Theme") .. ": Dark", "success", 1.5)
    end
end

function RefreshUI()
    local tabContent = State._TabContent
    if not tabContent then return end
    local function UpdateTexts(obj)
        if obj:IsA("TextLabel") and obj.Name ~= "Value" and obj.Name ~= "Icon" then
            for _, child in ipairs(obj:GetChildren()) do
                if child:IsA("TextLabel") and (child.Name == "Label" or child.Name == "Title" or child.Name == "Subtitle") then
                    local key = child.Name
                end
            end
        end
        for _, child in ipairs(obj:GetChildren()) do
            if child:IsA("TextLabel") and child.Name == "Label" then
                -- Check parent tab name
                local parent = child.Parent
                if parent then
                    local tabName = parent.Name:gsub("Tab$", "")
                    local trans = T(tabName)
                    if trans ~= tabName then child.Text = trans end
                end
            end
            UpdateTexts(child)
        end
    end
    UpdateTexts(tabContent)
end

-- ==================================================
-- HOME UPDATE LOOP
-- ==================================================
local StartTime = tick()

local function StartHomeLoop()
    State.HomeLoop = task.spawn(function()
        while State.IsOpen and task.wait(FPS_UPDATE_INTERVAL) do
            pcall(function()
                if not State.IsOpen then return end
                local fps = GetFPS()
                local ping = GetPing()
                local rMem = GetRobloxMemory()
                local tRAM = GetTotalRAM()
                local uRAM = GetUsedRAM()
                local timePlayed = tick() - StartTime

                if #HomeInfoItems >= 12 then
                    HomeInfoItems[1].Value.Text = fps .. " FPS"
                    HomeInfoItems[2].Value.Text = tRAM
                    HomeInfoItems[3].Value.Text = uRAM
                    HomeInfoItems[4].Value.Text = rMem
                    HomeInfoItems[5].Value.Text = ping
                    HomeInfoItems[8].Value.Text = tostring(LocalPlayer.UserId)
                    HomeInfoItems[10].Value.Text = tostring(game.PlaceId)
                    HomeInfoItems[11].Value.Text = FormatTime(timePlayed)
                    HomeInfoItems[12].Value.Text = GetCurrentTimeStr()
                end
            end)
        end
    end)
end

-- ==================================================
-- OPTIMIZATION LOOP
-- ==================================================
local function StartOptimizeLoop()
    State.OptimizeLoop = task.spawn(function()
        while State.IsOpen and task.wait(OPTIMIZE_INTERVAL) do
            pcall(function()
                if not State.IsOpen then return end
                if State.ActiveToggles.AutoOptimize then
                    ApplyFixLag()
                end
                if State.ActiveToggles.GarbageCollector then
                    collectgarbage("collect")
                end
                if State.ActiveToggles.MemoryCleaner then
                    collectgarbage("collect")
                end
            end)
        end
    end)
end

-- ==================================================
-- TOGGLE CHANGE HANDLER
-- ==================================================
State.OnToggleChanged = function(key, value)
    if key == "FixLagMaster" then
        ApplyFixLag()
        if value then Notifications:Show(T("FPSBoostEnabled"), "", "success", 2)
        else Notifications:Show(T("FPSBoostDisabled"), "", "info", 2) end
    elseif key == "AutoOptimize" then
        if value then StartOptimizeLoop() end
    elseif key == "Blur" then
        State.BlurEnabled = value
        if State.BlurUI then State.BlurUI.Enabled = value end
    elseif key == "BoosterFPS" or key == "ExtremeFPSMode" or key == "LowGraphics" or key == "MobileOptimization"
        or key == "RestoreOriginalGraphics" or key == "RemoveShadows" or key == "RemoveSky"
        or key == "RemoveAtmosphere" or key == "RemoveClouds" or key == "RemoveBloom"
        or key == "RemoveSunRays" or key == "RemoveBlur" or key == "RemoveColorCorrection"
        or key == "RemoveDepthOfField" or key == "RemoveTextures" or key == "RemoveDecals"
        or key == "RemoveSurfaceAppearance" or key == "RemoveParticleEffects"
        or key == "RemoveFire" or key == "RemoveSmoke" or key == "RemoveSparkles"
        or key == "RemoveExplosionEffects" or key == "RemoveTrails" or key == "RemoveBeams"
        or key == "RemoveHighlight" or key == "RemoveNPCEffects" or key == "RemoveAnimationEffects" then
        ApplyFixLag()
    end
    -- Auto save on toggle change
    if State.AutoSave then
        SaveConfig()
    end
end

-- ==================================================
-- SHADER CHANGE HANDLER
-- ==================================================
State.OnShaderChanged = function(key)
    ApplyShader(key)
    if State.AutoSave then SaveConfig() end
end

-- ==================================================
-- INITIALIZATION
-- ==================================================
local GUI = CreateGUI()
Window = GUI.Window
HomeInfoItems = GUI.HomeInfoItems
ToggleRefs = GUI.ToggleRefs
Notifications = GUI.Notifications

-- Start loops
StartHomeLoop()
StartOptimizeLoop()

-- Auto load config
if State.LoadLastConfig then
    task.delay(1, function()
        local configs = ListConfigs()
        if #configs > 0 then
            LoadConfig(configs[#configs])
        end
    end)
end

-- Auto save every 30 seconds
task.spawn(function()
    while State.IsOpen and task.wait(30) do
        if State.AutoSave then SaveConfig() end
    end
end)

-- Open animation
TweenService:Create(Window, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
    Size = UDim2.new(0, 750, 0, 520),
}):Play()

Notifications:Show(T("AppTitle"), T("AppSubtitle") .. " v" .. VERSION, "success", 3)
Notifications:Show(T("InfoMsg"), EXECUTOR .. " - " .. T("MobileOptimized"), "info", 3)

-- ==================================================
-- CLEANUP ON EXIT
-- ==================================================
task.spawn(function()
    while task.wait(1) do
        if not State.IsOpen then
            if State.HomeLoop then task.cancel(State.HomeLoop) end
            if State.OptimizeLoop then task.cancel(State.OptimizeLoop) end
            break
        end
    end
end)

print("[MT CLIENT] Loaded successfully - " .. VERSION .. " - " .. EXECUTOR)
