repeat task.wait() until game:IsLoaded()

-- ===== CONFIG & GLOBALS =====
getgenv().AutoFarm = false 
getgenv().IsNesting = false

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

local MIN_NUM = 2
local MAX_NUM = 1000
local COLLECT_LIMIT = 10
local NEST_POS = Vector3.new(699.654, 48.998, 7972.530)
local collected = 0

-- ===== FUNCTIONS =====
local function getHRP()
    local char = player.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

-- ฟังก์ชันหาไข่ที่ใกล้ที่สุด
local function getEgg()
    local hrp = getHRP()
    if not hrp then return end
    local closest = nil
    local dist = math.huge

    for _, v in pairs(workspace:GetDescendants()) do
        local num = tonumber(v.Name)
        if num and num >= MIN_NUM and num <= MAX_NUM then
            local part = v:IsA("BasePart") and v or v:FindFirstChildWhichIsA("BasePart")
            if part and part.Anchored then
                local d = (hrp.Position - part.Position).Magnitude
                if d < dist then
                    dist = d
                    closest = part
                end
            end
        end
    end
    return closest
end

-- ปรับปรุงความไว: ใช้ CFrame ตรงตัวและลด Delay
local function collect(part)
    local hrp = getHRP()
    if not hrp or not part then return end
    
    -- วาร์ปไปทับตำแหน่งไข่ทันที
    hrp.CFrame = part.CFrame 
    
    if firetouchinterest then
        firetouchinterest(hrp, part, 0)
        task.wait() -- ดีเลย์จิ๋วเพื่อให้ Engine รับรู้การสัมผัส
        firetouchinterest(hrp, part, 1)
    end
end

-- ระบบ Nest (คงเดิมตามคำขอ)
local function doAutoNest()
    local hrp = getHRP()
    if not hrp then return end
    getgenv().IsNesting = true
    
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    hrp.CFrame = CFrame.new(NEST_POS)

    local t = tick()
    while tick() - t < 1.2 do
        hrp.CFrame = CFrame.new(NEST_POS)
        task.wait()
    end

    pcall(function()
        for _, v in pairs(game:GetDescendants()) do
            if v:IsA("RemoteEvent") then
                local n = string.lower(v.Name)
                if n:find("nest") or n:find("deposit") then
                    v:FireServer()
                end
            end
        end
    end)
    getgenv().IsNesting = false
end

-- ===== LOOPS =====
RunService.Heartbeat:Connect(function()
    local hrp = getHRP()
    if not hrp or not getgenv().AutoFarm then return end
    if hrp.Position.Y < -25 then
        hrp.CFrame = CFrame.new(NEST_POS + Vector3.new(0, 10, 0))
    end
end)

task.spawn(function()
    while true do
        -- ใช้ task.wait() แทน 0.2 เพื่อความไวสูงสุด
        task.wait() 
        
        if getgenv().AutoFarm and not getgenv().IsNesting then
            if collected >= COLLECT_LIMIT then
                doAutoNest()
                collected = 0
                task.wait(0.3) -- พักแป๊บเดียวหลังวางไข่เสร็จ
            else
                local egg = getEgg()
                if egg then
                    -- ใช้ task.spawn เพื่อให้หาไข่ใบต่อไปได้ทันทีโดยไม่ต้องรอ collect เสร็จสมบูรณ์
                    task.spawn(function()
                        collect(egg)
                    end)
                    collected = collected + 1
                    -- เพิ่มความหน่วงเล็กน้อยกันเด้ง (ถ้าเกมเตะให้ปรับเพิ่มตรงนี้)
                    task.wait(0.05) 
                end
            end
        end
    end
end)

-- ===== UI SETUP =====
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/x2zu/OPEN-SOURCE-UI-ROBLOX/refs/heads/main/X2ZU%20UI%20ROBLOX%20OPEN%20SOURCE/DummyUi-leak-by-x2zu/fetching-main/Tools/Framework.luau"))()

local Window = Library:Window({
    Title = "x2zu [ Stellar ] - Fast Farm",
    Desc = "Speed Optimized",
    Icon = 105059922903197,
    Theme = "Dark",
    Config = { Keybind = Enum.KeyCode.LeftControl, Size = UDim2.new(0, 500, 0, 400) },
    CloseUIButton = { Enabled = true, Text = "Close" }
})

local Tab = Window:Tab({Title = "Main", Icon = "star"}) do
    Tab:Section({Title = "Farming Settings"})

    Tab:Toggle({
        Title = "Enable Auto Farm (Fast)",
        Desc = "เก็บไข่แบบ Speed Mode",
        Value = false,
        Callback = function(v)
            getgenv().AutoFarm = v
        end
    })

    Tab:Slider({
        Title = "Collect Limit",
        Min = 1, Max = 100, Rounding = 0, Value = 10,
        Callback = function(val) COLLECT_LIMIT = val end
    })

    Tab:Button({
        Title = "Force Nest",
        Callback = function() task.spawn(doAutoNest) end
    })
end

Window:Notify({
    Title = "Fast Farm Loaded",
    Desc = "ปรับความไวการเก็บไข่เรียบร้อยแล้ว!",
    Time = 4
})