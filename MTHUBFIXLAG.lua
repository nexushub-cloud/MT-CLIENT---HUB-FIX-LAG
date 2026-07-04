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

-- Kiem tra tien do
local log = function(msg) pcall(function() game.StarterGui:SetCore("ChatMakeSystemMessage", {Text = msg, Color = Color3.new(0,1,0)}) end) end
log("Dang tai Kavo UI...")

local ok, KavoUi = pcall(function()
    return loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()
end)

-- ====== MINIMIZE SYSTEM (dung chung) ======
local miniGui = nil
local miniBtn = nil
local mainGuiRef = nil
local isMinimized = false

local function CreateMiniButton()
    if miniGui then return end
    miniGui = Instance.new("ScreenGui")
    miniGui.Name = "MiniRestoreGui"
    miniGui.Parent = game:GetService("CoreGui")
    miniGui.Enabled = false

    miniBtn = Instance.new("ImageButton")
    miniBtn.Size = UDim2.new(0, 50, 0, 50)
    miniBtn.Position = UDim2.new(0, 20, 0, 100)
    miniBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 45)
    miniBtn.BackgroundTransparency = 0.2
    miniBtn.Image = "rbxassetid://3570695787"
    miniBtn.ImageColor3 = Color3.fromRGB(0, 255, 150)
    miniBtn.ScaleType = Enum.ScaleType.Fit
    miniBtn.Parent = miniGui
    Instance.new("UICorner", miniBtn).CornerRadius = UDim.new(1, 0)

    local lbl = Instance.new("TextLabel", miniBtn)
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = "►"
    lbl.TextColor3 = Color3.new(1, 1, 1)
    lbl.TextSize = 20
    lbl.Font = Enum.Font.SourceSansBold

    local dragging, dragStart, btnStart
    miniBtn.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; dragStart = i.Position; btnStart = miniBtn.Position
            i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    miniBtn.InputChanged:Connect(function(i)
        if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
            local d = i.Position - dragStart
            miniBtn.Position = UDim2.new(0, btnStart.X.Offset + d.X, 0, btnStart.Y.Offset + d.Y)
        end
    end)
    miniBtn.MouseButton1Click:Connect(function()
        if mainGuiRef then mainGuiRef.Enabled = true end
        if miniGui then miniGui.Enabled = false end
        isMinimized = false
    end)
end

local function MinimizeMain(gui)
    if not gui then return end
    mainGuiRef = gui
    gui.Enabled = false
    CreateMiniButton()
    miniGui.Enabled = true
    isMinimized = true
end

if not ok or not KavoUi then
    -- ====== FALLBACK UI ======
    log("Kavo load that bai, dung che do don gian")
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "SimpleFixLag"
    ScreenGui.Parent = game:GetService("CoreGui")
    ScreenGui.ResetOnSpawn = false

    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(0, 350, 0, 500)
    Frame.Position = UDim2.new(0.5, -175, 0.5, -250)
    Frame.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
    Frame.BorderSizePixel = 0
    Frame.Parent = ScreenGui
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 8)
    local sn = Instance.new("UISizeConstraint", Frame); sn.MaxSize = Vector2.new(500, 9999)

    local TitleBar = Instance.new("Frame")
    TitleBar.Size = UDim2.new(1, 0, 0, 40)
    TitleBar.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
    TitleBar.Parent = Frame
    Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 8)
    Instance.new("UIDragDetector", TitleBar)

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, -50, 1, 0)
    Title.BackgroundTransparency = 1
    Title.Text = "Fix Lag Tool (Delta)"
    Title.TextColor3 = Color3.new(0, 1, 0.5)
    Title.TextSize = 18
    Title.Font = Enum.Font.SourceSansBold
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Parent = TitleBar

    local MinBtn = Instance.new("TextButton")
    MinBtn.Size = UDim2.new(0, 30, 0, 30)
    MinBtn.Position = UDim2.new(1, -35, 0.5, -15)
    MinBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
    MinBtn.Text = "_"
    MinBtn.TextColor3 = Color3.new(1, 1, 1)
    MinBtn.TextSize = 18
    MinBtn.Font = Enum.Font.SourceSansBold
    MinBtn.Parent = TitleBar
    Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 4)
    MinBtn.MouseButton1Click:Connect(function() MinimizeMain(ScreenGui) end)

    local ScrollingFrame = Instance.new("ScrollingFrame")
    ScrollingFrame.Size = UDim2.new(1, 0, 1, -45)
    ScrollingFrame.Position = UDim2.new(0, 0, 0, 45)
    ScrollingFrame.BackgroundTransparency = 1
    ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    ScrollingFrame.ScrollBarThickness = 4
    ScrollingFrame.Parent = Frame

    local y = 0
    local function AddButton(text, cb)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -20, 0, 35)
        btn.Position = UDim2.new(0, 10, 0, y)
        btn.BackgroundColor3 = Color3.fromRGB(40, 40, 65)
        btn.Text = text
        btn.TextColor3 = Color3.new(1, 1, 1)
        btn.TextSize = 14
        btn.Font = Enum.Font.SourceSans
        btn.Parent = ScrollingFrame
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
        btn.MouseButton1Click:Connect(cb)
        y = y + 42
        ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, y)
    end

    local function AddToggle(text, get, set)
        local bg = Instance.new("Frame")
        bg.Size = UDim2.new(1, -20, 0, 35)
        bg.Position = UDim2.new(0, 10, 0, y)
        bg.BackgroundColor3 = Color3.fromRGB(35, 35, 55)
        bg.Parent = ScrollingFrame
        Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 4)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -50, 1, 0)
        lbl.BackgroundTransparency = 1; lbl.Text = text
        lbl.TextColor3 = Color3.new(1, 1, 1); lbl.TextSize = 14
        lbl.Font = Enum.Font.SourceSans; lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = bg
        local tog = Instance.new("TextButton")
        tog.Size = UDim2.new(0, 40, 0, 28)
        tog.Position = UDim2.new(1, -45, 0.5, -14)
        tog.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
        tog.Text = get() and "ON" or "OFF"
        tog.TextColor3 = get() and Color3.new(0,1,0) or Color3.new(1,0,0)
        tog.TextSize = 12; tog.Font = Enum.Font.SourceSansBold; tog.Parent = bg
        Instance.new("UICorner", tog).CornerRadius = UDim.new(0, 4)
        tog.MouseButton1Click:Connect(function()
            set(not get()); tog.Text = get() and "ON" or "OFF"
            tog.TextColor3 = get() and Color3.new(0,1,0) or Color3.new(1,0,0)
        end)
        y = y + 42; ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, y)
    end

    local State = {enabled = false, level = 1, particles = false, water = false, sound = false, billboards = false, decals = false, boost = false}
    local function Apply()
        if not State.enabled then return end
        game:GetService("Lighting").GlobalShadows = false
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        if State.level >= 2 then
            for _, o in pairs(workspace:GetDescendants()) do
                if o:IsA("Part") or o:IsA("MeshPart") then pcall(function() o.Material = Enum.Material.SmoothPlastic; o.CastShadow = false end) end
                if o:IsA("Texture") or o:IsA("Decal") then pcall(function() o:Destroy() end) end
            end
        end
        if State.level >= 3 then
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level00
            pcall(function()
                local l = game:GetService("Lighting")
                if l:FindFirstChild("Atmosphere") then l.Atmosphere:Destroy() end
                if l:FindFirstChild("Bloom") then l.Bloom:Destroy() end
                if l:FindFirstChild("Blur") then l.Blur:Destroy() end
                if l:FindFirstChild("DepthOfField") then l.DepthOfField:Destroy() end
                if l:FindFirstChild("SunRays") then l.SunRays:Destroy() end
                if l:FindFirstChild("Sky") then l.Sky:Destroy() end
            end)
        end
        if State.particles then for _, o in pairs(workspace:GetDescendants()) do if o:IsA("ParticleEmitter") or o:IsA("Smoke") or o:IsA("Fire") then pcall(function() o.Enabled = false end) end end end
        if State.water then for _, o in pairs(workspace:GetDescendants()) do if o:IsA("Part") and o.Transparency >= 0.9 then pcall(function() o.Transparency = 1 end) end end end
        if State.sound then for _, o in pairs(workspace:GetDescendants()) do if o:IsA("Sound") then pcall(function() o:Stop(); o:Destroy() end) end end end
        if State.billboards then for _, o in pairs(workspace:GetDescendants()) do if o:IsA("BillboardGui") then pcall(function() o:Destroy() end) end end end
        if State.decals then for _, o in pairs(workspace:GetDescendants()) do if o:IsA("Decal") or o:IsA("Texture") then pcall(function() o:Destroy() end) end end end
        if State.boost then
            State.particles = true; State.water = true; State.sound = true; State.billboards = true; State.decals = true
            for _, o in pairs(workspace:GetDescendants()) do
                if o:IsA("TextLabel") or o:IsA("TextButton") then pcall(function() o.Visible = false end) end
                if o:IsA("Part") or o:IsA("MeshPart") then
                    local n = o.Name:lower()
                    if n:find("tree") or n:find("plant") or n:find("grass") or n:find("bush") or n:find("leaf") or n:find("flower") or n:find("trunk") or n:find("branch") or n:find("palm") or n:find("bamboo") or n:find("foliage") or n:find("wood") or n:find("decoration") or n:find("chair") or n:find("table") or n:find("lamp") or n:find("fence") then
                        pcall(function() o.Transparency = 1; o.CanCollide = false end)
                    end
                end
            end
        end
        collectgarbage("collect")
    end

    AddToggle("Bat Fix Lag", function() return State.enabled end, function(v) State.enabled = v; if v then Apply() end end)
    AddButton("Cap do 1 (Nhe)", function() State.level = 1; if State.enabled then Apply() end end)
    AddButton("Cap do 2 (Vua)", function() State.level = 2; if State.enabled then Apply() end end)
    AddButton("Cap do 3 (Sieu muot)", function() State.level = 3; if State.enabled then Apply() end end)
    AddToggle("Xoa Particles", function() return State.particles end, function(v) State.particles = v; if State.enabled then Apply() end end)
    AddToggle("Xoa Nuoc", function() return State.water end, function(v) State.water = v; if State.enabled then Apply() end end)
    AddToggle("Xoa Am Thanh", function() return State.sound end, function(v) State.sound = v; if State.enabled then Apply() end end)
    AddToggle("Xoa Billboard", function() return State.billboards end, function(v) State.billboards = v; if State.enabled then Apply() end end)
    AddToggle("Xoa Decals", function() return State.decals end, function(v) State.decals = v; if State.enabled then Apply() end end)
    AddButton("FPS BOOST", function() State.boost = not State.boost; if State.enabled then Apply() end end)
    AddButton("Don Rac", function() collectgarbage("collect"); log("Da don rac") end)
    AddButton("Thu Gon", function() MinimizeMain(ScreenGui) end)
    AddButton("Reset", function()
        for k,_ in pairs(State) do if type(State[k]) == "boolean" then State[k] = false end end
        State.level = 1; State.enabled = false
        game:GetService("Lighting").GlobalShadows = true
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level10
        log("Da reset")
    end)

    log("Menu don gian da san sang!")
    return
end

-- ====== KAVO UI ======
log("Kavo UI tai thanh cong, dang tao menu...")

local Window = KavoUi.CreateLib("MT HUB - FIX LAG ALL GAME V10", "Midnight")
local C = {}
C.fix = false; C.level = "Cap 1"
C.particles = false; C.water = false; C.sound = false
C.billboards = false; C.constraints = false; C.beams = false
C.trails = false; C.surface = false; C.decals = false
C.attachments = false; C.click = false; C.prompts = false
C.scripts = false; C.corpses = false; C.vehicles = false
C.boost = false; C.autoclean = false; C.fps = false

local function Msg(t)
    pcall(function() game.StarterGui:SetCore("ChatMakeSystemMessage", {Text = "[Fix] " .. t, Color = Color3.new(0,1,0.5)}) end)
end

local function Clean()
    collectgarbage("collect"); collectgarbage("collect")
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("Part") and v.Anchored and #v:GetChildren() == 0 and not v:FindFirstChildOfClass("Decal") and v.Name ~= "Base" and v.Name ~= "Terrain" then
            pcall(function() v:Destroy() end)
        end
    end
end

local function ToggleFPS(on)
    C.fps = on
    if on then
        local g = Instance.new("ScreenGui"); g.Name = "FPSG"; g.Parent = game:GetService("CoreGui")
        local t = Instance.new("TextLabel")
        t.Size = UDim2.new(0,180,0,30); t.Position = UDim2.new(0,10,0,10)
        t.BackgroundTransparency = 0.5; t.BackgroundColor3 = Color3.new(0,0,0)
        t.TextColor3 = Color3.new(0,1,0); t.TextSize = 14; t.Font = Enum.Font.SourceSansBold
        t.TextXAlignment = Enum.TextXAlignment.Left; t.Parent = g
        local fc = 0; local lt = tick()
        game:GetService("RunService").RenderStepped:Connect(function()
            fc = fc + 1; local n = tick()
            if n - lt >= 1 then
                local fps = math.floor(fc / (n - lt))
                local ping = "?"
                pcall(function() ping = game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValueString() end)
                t.Text = string.format("FPS: %d | Ping: %s", fps, ping)
                fc = 0; lt = n
            end
        end)
    end
end

local function Run()
    if not C.fix then return end
    Msg("Dang ap dung Fix Lag...")
    game:GetService("Lighting").GlobalShadows = false
    settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
    if C.level == "Cap 2" or C.level == "Cap 3" then
        for _, o in pairs(workspace:GetDescendants()) do
            if o:IsA("Part") or o:IsA("MeshPart") then pcall(function() o.Material = Enum.Material.SmoothPlastic; o.CastShadow = false end) end
            if o:IsA("Texture") or o:IsA("Decal") then pcall(function() o:Destroy() end) end
        end
    end
    if C.level == "Cap 3" then
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level00
        pcall(function()
            local l = game:GetService("Lighting")
            if l:FindFirstChild("Atmosphere") then l.Atmosphere:Destroy() end
            if l:FindFirstChild("Bloom") then l.Bloom:Destroy() end
            if l:FindFirstChild("Blur") then l.Blur:Destroy() end
            if l:FindFirstChild("DepthOfField") then l.DepthOfField:Destroy() end
            if l:FindFirstChild("SunRays") then l.SunRays:Destroy() end
        end)
    end
    if C.particles then for _, o in pairs(workspace:GetDescendants()) do if o:IsA("ParticleEmitter") or o:IsA("Smoke") or o:IsA("Fire") then pcall(function() o.Enabled = false end) end end end
    if C.water then for _, o in pairs(workspace:GetDescendants()) do if o:IsA("Part") and o.Transparency >= 0.9 then pcall(function() o.Transparency = 1 end) end end end
    if C.sound then for _, o in pairs(workspace:GetDescendants()) do if o:IsA("Sound") then pcall(function() o:Stop(); o:Destroy() end) end end end
    if C.billboards then for _, o in pairs(workspace:GetDescendants()) do if o:IsA("BillboardGui") then pcall(function() o:Destroy() end) end end end
    if C.constraints then for _, o in pairs(workspace:GetDescendants()) do if o:IsA("Constraint") then pcall(function() o:Destroy() end) end end end
    if C.beams then for _, o in pairs(workspace:GetDescendants()) do if o:IsA("Beam") then pcall(function() o:Destroy() end) end end end
    if C.trails then for _, o in pairs(workspace:GetDescendants()) do if o:IsA("Trail") then pcall(function() o:Destroy() end) end end end
    if C.surface then for _, o in pairs(workspace:GetDescendants()) do if o:IsA("SurfaceGui") then pcall(function() o:Destroy() end) end end end
    if C.decals then for _, o in pairs(workspace:GetDescendants()) do if o:IsA("Decal") or o:IsA("Texture") then pcall(function() o:Destroy() end) end end end
    if C.attachments then for _, o in pairs(workspace:GetDescendants()) do if o:IsA("Attachment") then pcall(function() o:Destroy() end) end end end
    if C.click then for _, o in pairs(workspace:GetDescendants()) do if o:IsA("ClickDetector") then pcall(function() o:Destroy() end) end end end
    if C.prompts then for _, o in pairs(workspace:GetDescendants()) do if o:IsA("ProximityPrompt") then pcall(function() o:Destroy() end) end end end
    if C.corpses then for _, o in pairs(workspace:GetDescendants()) do local n = o.Name:lower(); if n:find("corpse") or n:find("ragdoll") or n:find("dead") then pcall(function() o:Destroy() end) end end end
    if C.vehicles then for _, o in pairs(workspace:GetDescendants()) do if o:IsA("VehicleSeat") or o:IsA("Seat") then pcall(function() o:Destroy() end) end end end
    if C.boost then
        for _, o in pairs(workspace:GetDescendants()) do
            if o:IsA("TextLabel") or o:IsA("TextButton") then pcall(function() o.Visible = false end) end
            if o:IsA("Part") or o:IsA("MeshPart") then
                local n = o.Name:lower()
                if n:find("tree") or n:find("plant") or n:find("grass") or n:find("bush") or n:find("leaf") or n:find("flower") or n:find("trunk") or n:find("branch") or n:find("palm") or n:find("bamboo") or n:find("vine") or n:find("weed") or n:find("mushroom") or n:find("cactus") or n:find("shrub") or n:find("foliage") or n:find("wood") or n:find("oak") or n:find("pine") or n:find("decoration") or n:find("statue") or n:find("vase") or n:find("lamp") or n:find("chair") or n:find("table") or n:find("fence") or n:find("bench") or n:find("pillar") then
                    pcall(function() o.Transparency = 1; o.CanCollide = false end)
                end
            end
            if o:IsA("UnionOperation") then pcall(function() o.Transparency = 1 end) end
        end
        Msg("Boost FPS da kich hoat")
    end
    Clean()
end

-- Tim Kavo ScreenGui de thu nho
local kavoScreenGui = nil
local function FindKavoGui()
    for _, g in pairs(game:GetService("CoreGui"):GetChildren()) do
        if g:IsA("ScreenGui") and g.Enabled and g:FindFirstChildOfClass("Frame") then
            kavoScreenGui = g; return g
        end
    end
end
task.spawn(function() task.wait(1); FindKavoGui() end)

-- Tab 1
local tab1 = Window:NewTab("Fix Lag")
local sec1 = tab1:NewSection("Chinh")

sec1:NewToggle("Bat Fix Lag", "", function(v) C.fix = v; if v then Run() end end)
sec1:NewDropdown("Cap do", "", {"Cap 1","Cap 2","Cap 3"}, function(v) C.level = v; if C.fix then Run() end end)
sec1:NewToggle("FPS Counter", "", function(v) ToggleFPS(v) end)
sec1:NewButton("Don Rac", "", function() Clean(); Msg("Da don rac") end)
sec1:NewButton("THU GON", "", function()
    if not kavoScreenGui then FindKavoGui() end
    if not kavoScreenGui then
        for _, g in pairs(game:GetService("CoreGui"):GetChildren()) do
            if g:IsA("ScreenGui") and g.Enabled then kavoScreenGui = g; break end
        end
    end
    MinimizeMain(kavoScreenGui)
end)

-- Tab 2
local tab2 = Window:NewTab("Xoa")
local sec2 = tab2:NewSection("Xoa thanh phan")

sec2:NewToggle("Particles", "", function(v) C.particles = v; if C.fix then Run() end end)
sec2:NewToggle("Nuoc", "", function(v) C.water = v; if C.fix then Run() end end)
sec2:NewToggle("Am Thanh", "", function(v) C.sound = v; if C.fix then Run() end end)
sec2:NewToggle("Billboard", "", function(v) C.billboards = v; if C.fix then Run() end end)
sec2:NewToggle("Constraints", "", function(v) C.constraints = v; if C.fix then Run() end end)
sec2:NewToggle("Beams", "", function(v) C.beams = v; if C.fix then Run() end end)
sec2:NewToggle("Trails", "", function(v) C.trails = v; if C.fix then Run() end end)
sec2:NewToggle("SurfaceGui", "", function(v) C.surface = v; if C.fix then Run() end end)
sec2:NewToggle("Decals", "", function(v) C.decals = v; if C.fix then Run() end end)
sec2:NewToggle("Attachments", "", function(v) C.attachments = v; if C.fix then Run() end end)
sec2:NewToggle("ClickDetector", "", function(v) C.click = v; if C.fix then Run() end end)
sec2:NewToggle("ProximityPrompt", "", function(v) C.prompts = v; if C.fix then Run() end end)
sec2:NewToggle("Xac Chet", "", function(v) C.corpses = v; if C.fix then Run() end end)
sec2:NewToggle("Xe Co", "", function(v) C.vehicles = v; if C.fix then Run() end end)
sec2:NewToggle("Scripts (can than)", "", function(v) C.scripts = v; if C.fix then Run() end end)

-- Tab 3
local tab3 = Window:NewTab("Boost")
local sec3 = tab3:NewSection("FPS Boost")

sec3:NewToggle("Bat FPS Boost", "", function(v) C.boost = v; if C.fix then Run() end end)
sec3:NewButton("BOOST NGAY", "", function()
    C.boost = true; C.particles = true; C.water = true; C.sound = true
    C.billboards = true; C.decals = true; C.constraints = true
    C.beams = true; C.trails = true; C.surface = true; C.attachments = true
    if C.fix then Run() end
end)

-- Tab 4
local tab4 = Window:NewTab("Khac")
local sec4 = tab4:NewSection("Khac")

sec4:NewButton("Reset", "", function()
    for k,_ in pairs(C) do if type(C[k]) == "boolean" then C[k] = false end end
    C.level = "Cap 1"; C.fix = false
    game:GetService("Lighting").GlobalShadows = true
    settings().Rendering.QualityLevel = Enum.QualityLevel.Level10
    Msg("Da reset")
end)

log("Menu da san sang! (Bam THU GON de thu nho)")



