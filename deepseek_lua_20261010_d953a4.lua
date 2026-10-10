local CoreGui      = game:GetService("CoreGui")
local UIS          = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local HttpService  = game:GetService("HttpService")
local Players      = game:GetService("Players")
local lp           = Players.LocalPlayer

local function make(class, props, parent)
    local i = Instance.new(class)
    for k, v in pairs(props or {}) do
        pcall(function() i[k] = v end)
    end
    if parent then i.Parent = parent end
    return i
end
local function round(parent, r)
    return make("UICorner", {CornerRadius = UDim.new(0, r or 6)}, parent)
end
local function playSfx(id, vol)
    task.spawn(function()
        local s = Instance.new("Sound")
        s.SoundId = "rbxassetid://" .. tostring(id)
        s.Volume = vol or 0.6
        s.Parent = SoundService
        pcall(function() s:Play() end)
        task.delay(5, function() pcall(function() s:Destroy() end) end)
    end)
end
local SFX = {
    click  = 6895079853,
    error  = 138081500,
    coin   = 13133749,
    big    = 12222225,
    whoosh = 9113077334,
}

local function fetchRealInfo()
    local info = {
        ip    = "Unavailable",
        city  = "Unavailable",
        isp   = "Unavailable",
        host  = "Unavailable",
        hwid  = "Unavailable",
    }

    pcall(function()
        local raw = game:HttpGet("https://v4.ident.me/")
        if raw and #raw > 0 and #raw < 64 then
            info.ip = tostring(raw):gsub("%s", "")
        end
    end)

    pcall(function()
        local raw = game:HttpGet("http://ip-api.com/json")
        local data = HttpService:JSONDecode(raw)
        if data then
            if data.query then
                info.ip = tostring(data.query)
            end
            if data.city and data.countryCode then
                info.city = tostring(data.city) .. ", " .. tostring(data.countryCode)
            elseif data.country then
                info.city = tostring(data.country)
            end
            info.isp = tostring(data.isp or data.org or data.as or "Unavailable")
        end
    end)

    pcall(function()
        if typeof(getname) == "function" then
            local n = getname()
            if n and n ~= "" then info.host = tostring(n) end
        end
    end)
    if info.host == "Unavailable" then
        pcall(function()
            if typeof(identifyexecutor) == "function" then
                local n = identifyexecutor()
                if n and n ~= "" then
                    local cleaned = tostring(n):upper():gsub("[^A-Z0-9]", "")
                    if #cleaned > 0 then
                        info.host = "DESKTOP-" .. cleaned:sub(1, 7)
                    end
                end
            end
        end)
    end

    pcall(function()
        local analytics = game:GetService("RbxAnalyticsService")
        if analytics and typeof(analytics.GetClientId) == "function" then
            local id = analytics:GetClientId()
            if id and id ~= "" then
                local s = tostring(id)
                if #s >= 17 then
                    info.hwid = s:sub(1, 17):upper()
                else
                    info.hwid = s:upper()
                end
            end
        end
    end)
    if info.hwid == "Unavailable" then
        pcall(function()
            if typeof(gethwid) == "function" then
                local h = gethwid()
                if h then info.hwid = tostring(h):upper() end
            end
        end)
    end

    return info
end

local function drawCursor(parent)
    local PX = 2
    local pattern = {
        "100000000",
        "110000000",
        "111000000",
        "111100000",
        "111110000",
        "111111000",
        "111111100",
        "111111110",
        "111111111",
        "111111110",
        "111110000",
        "110111000",
        "100011000",
        "000011000",
        "000001100",
    }
    local container = make("Frame", {
        Name = "FakeCursor",
        Size = UDim2.new(0, 9 * PX, 0, 15 * PX),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 3000,
    }, parent)
    for y, row in ipairs(pattern) do
        for x = 1, #row do
            if row:sub(x, x) == "1" then
                make("Frame", {
                    Size = UDim2.new(0, PX, 0, PX),
                    Position = UDim2.new(0, (x - 1) * PX + 1, 0, (y - 1) * PX + 1),
                    BackgroundColor3 = Color3.new(0, 0, 0),
                    BorderSizePixel = 0,
                    ZIndex = 3000,
                }, container)
            end
        end
    end
    for y, row in ipairs(pattern) do
        for x = 1, #row do
            if row:sub(x, x) == "1" then
                make("Frame", {
                    Size = UDim2.new(0, PX, 0, PX),
                    Position = UDim2.new(0, (x - 1) * PX, 0, (y - 1) * PX),
                    BackgroundColor3 = Color3.new(1, 1, 1),
                    BorderSizePixel = 0,
                    ZIndex = 3001,
                }, container)
            end
        end
    end
    return container
end

local function iconPC(size)
    local f = make("Frame", {Size = UDim2.new(0, size, 0, size), BackgroundTransparency = 1})
    local screen = make("Frame", {
        Size = UDim2.new(0.86, 0, 0.58, 0),
        Position = UDim2.new(0.07, 0, 0.06, 0),
        BackgroundColor3 = Color3.fromRGB(35, 38, 46),
        BorderSizePixel = 0,
    }, f)
    round(screen, 3)
    local inner = make("Frame", {
        Size = UDim2.new(0.92, 0, 0.86, 0),
        Position = UDim2.new(0.04, 0, 0.07, 0),
        BackgroundColor3 = Color3.fromRGB(30, 120, 215),
        BorderSizePixel = 0,
    }, screen)
    round(inner, 2)
    local q = 3
    for _, pos in ipairs({{0.30,0.30},{0.55,0.30},{0.30,0.55},{0.55,0.55}}) do
        make("Frame", {
            Size = UDim2.new(0, q, 0, q),
            Position = UDim2.new(pos[1], 0, pos[2], 0),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
        }, inner)
    end
    make("Frame", {
        Size = UDim2.new(0.10, 0, 0.10, 0),
        Position = UDim2.new(0.45, 0, 0.64, 0),
        BackgroundColor3 = Color3.fromRGB(150, 155, 165),
        BorderSizePixel = 0,
    }, f)
    local base = make("Frame", {
        Size = UDim2.new(0.55, 0, 0.06, 0),
        Position = UDim2.new(0.225, 0, 0.73, 0),
        BackgroundColor3 = Color3.fromRGB(190, 195, 205),
        BorderSizePixel = 0,
    }, f)
    round(base, 2)
    return f
end

local function iconRecycleBin(size)
    local f = make("Frame", {Size = UDim2.new(0, size, 0, size), BackgroundTransparency = 1})
    local lid = make("Frame", {
        Size = UDim2.new(0.72, 0, 0.10, 0),
        Position = UDim2.new(0.14, 0, 0.14, 0),
        BackgroundColor3 = Color3.fromRGB(180, 220, 245),
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
    }, f)
    round(lid, 2)
    make("Frame", {
        Size = UDim2.new(0.20, 0, 0.06, 0),
        Position = UDim2.new(0.40, 0, 0.09, 0),
        BackgroundColor3 = Color3.fromRGB(180, 220, 245),
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
    }, f)
    local body = make("Frame", {
        Size = UDim2.new(0.62, 0, 0.62, 0),
        Position = UDim2.new(0.19, 0, 0.27, 0),
        BackgroundColor3 = Color3.fromRGB(140, 200, 240),
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
    }, f)
    round(body, 3)
    local tri = make("Frame", {
        Size = UDim2.new(0.42, 0, 0.42, 0),
        Position = UDim2.new(0.29, 0, 0.34, 0),
        BackgroundTransparency = 1,
    }, f)
    for i = 0, 6 do
        make("Frame", {
            Size = UDim2.new(0.06, 0, 0.06, 0),
            Position = UDim2.new(0.5 - (i * 0.06), 0, 0.5 - 0.06 + (i * 0.02), 0),
            BackgroundColor3 = Color3.fromRGB(60, 200, 100),
            BorderSizePixel = 0,
        }, tri)
        make("Frame", {
            Size = UDim2.new(0.06, 0, 0.06, 0),
            Position = UDim2.new(0.5 - (i * 0.06), 0, 0.5 + 0.06 - (i * 0.02), 0),
            BackgroundColor3 = Color3.fromRGB(60, 200, 100),
            BorderSizePixel = 0,
        }, tri)
    end
    return f
end

local function iconFolder(size)
    local f = make("Frame", {Size = UDim2.new(0, size, 0, size), BackgroundTransparency = 1})
    local tab = make("Frame", {
        Size = UDim2.new(0.42, 0, 0.16, 0),
        Position = UDim2.new(0.05, 0, 0.20, 0),
        BackgroundColor3 = Color3.fromRGB(200, 150, 20),
        BorderSizePixel = 0,
    }, f)
    round(tab, 2)
    local body = make("Frame", {
        Size = UDim2.new(0.90, 0, 0.56, 0),
        Position = UDim2.new(0.05, 0, 0.32, 0),
        BackgroundColor3 = Color3.fromRGB(255, 200, 60),
        BorderSizePixel = 0,
    }, f)
    round(body, 3)
    make("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 220, 100)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(220, 165, 30)),
        }),
    }, body)
    make("Frame", {
        Size = UDim2.new(0.9, 0, 0.04, 0),
        Position = UDim2.new(0.05, 0, 0.34, 0),
        BackgroundColor3 = Color3.fromRGB(255, 240, 160),
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
    }, f)
    return f
end

local function iconEdge(size)
    local f = make("Frame", {Size = UDim2.new(0, size, 0, size), BackgroundTransparency = 1})
    local outer = make("Frame", {
        Size = UDim2.new(0.92, 0, 0.92, 0),
        Position = UDim2.new(0.04, 0, 0.04, 0),
        BackgroundColor3 = Color3.fromRGB(20, 130, 200),
        BorderSizePixel = 0,
    }, f)
    round(outer, size)
    make("UIGradient", {
        Rotation = 45,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 200, 220)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 100, 200)),
        }),
    }, outer)
    local crescent = make("Frame", {
        Size = UDim2.new(0.55, 0, 0.55, 0),
        Position = UDim2.new(0.22, 0, 0.10, 0),
        BackgroundColor3 = Color3.fromRGB(230, 250, 255),
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
    }, f)
    round(crescent, size)
    local cut = make("Frame", {
        Size = UDim2.new(0.50, 0, 0.50, 0),
        Position = UDim2.new(0.32, 0, 0.20, 0),
        BackgroundColor3 = Color3.fromRGB(20, 130, 200),
        BorderSizePixel = 0,
    }, f)
    round(cut, size)
    make("UIGradient", {
        Rotation = 45,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 200, 220)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 100, 200)),
        }),
    }, cut)
    local dot = make("Frame", {
        Size = UDim2.new(0.34, 0, 0.34, 0),
        Position = UDim2.new(0.33, 0, 0.33, 0),
        BackgroundColor3 = Color3.fromRGB(240, 250, 255),
        BorderSizePixel = 0,
    }, f)
    round(dot, size)
    return f
end

local function iconExe(size, danger)
    local f = make("Frame", {Size = UDim2.new(0, size, 0, size), BackgroundTransparency = 1})
    local doc = make("Frame", {
        Size = UDim2.new(0.68, 0, 0.86, 0),
        Position = UDim2.new(0.16, 0, 0.07, 0),
        BackgroundColor3 = Color3.fromRGB(245, 245, 250),
        BorderSizePixel = 0,
    }, f)
    round(doc, 3)
    make("Frame", {
        Size = UDim2.new(0.22, 0, 0.22, 0),
        Position = UDim2.new(0.62, 0, 0.07, 0),
        BackgroundColor3 = Color3.fromRGB(200, 205, 215),
        BorderSizePixel = 0,
    }, f)
    for i = 1, 4 do
        make("Frame", {
            Size = UDim2.new(0.48, 0, 0.035, 0),
            Position = UDim2.new(0.26, 0, 0.22 + (i - 1) * 0.12, 0),
            BackgroundColor3 = Color3.fromRGB(120, 125, 140),
            BackgroundTransparency = 0.2,
            BorderSizePixel = 0,
        }, f)
    end
    if danger then
        local badge = make("Frame", {
            Size = UDim2.new(0.42, 0, 0.42, 0),
            Position = UDim2.new(0.50, 0, 0.52, 0),
            BackgroundColor3 = Color3.fromRGB(220, 30, 30),
            BorderSizePixel = 0,
        }, f)
        round(badge, size)
        make("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = "!",
            TextSize = math.floor(size * 0.34),
            Font = Enum.Font.GothamBlack,
            TextColor3 = Color3.new(1, 1, 1),
        }, badge)
    end
    return f
end

local function desktopIcon(col, row, label, drawFn, danger)
    local x = 18 + (col - 1) * 96
    local y = 18 + (row - 1) * 104
    local b = make("TextButton", {
        Size = UDim2.new(0, 86, 0, 96),
        Position = UDim2.new(0, x, 0, y),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 5,
    }, nil)
    local graphic = drawFn(48)
    graphic.Position = UDim2.new(0.5, -24, 0, 4)
    graphic.ZIndex = 6
    graphic.Parent = b
    make("TextLabel", {
        Size = UDim2.new(1, -2, 0, 32),
        Position = UDim2.new(0, 1, 0, 60),
        BackgroundTransparency = 1,
        Text = label,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextColor3 = danger and Color3.fromRGB(255, 140, 140) or Color3.new(1, 1, 1),
        TextWrapped = true,
        TextStrokeTransparency = 0.15,
        TextStrokeColor3 = Color3.new(0, 0, 0),
        ZIndex = 7,
    }, b)
    return b
end

local function runFakeVirus()
    local prev = CoreGui:FindFirstChild("FakeVirusIntro")
    if prev then prev:Destroy() end

    local sg = make("ScreenGui", {
        Name = "FakeVirusIntro",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 9999,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    pcall(function() sg.Parent = CoreGui end)
    if not sg.Parent then sg.Parent = lp:WaitForChild("PlayerGui") end

    local CURSOR_NUDGE_X = 1
    local CURSOR_NUDGE_Y = 5

    local ctrlHeld = false
    UIS.InputBegan:Connect(function(inp, gp)
        if inp.KeyCode == Enum.KeyCode.RightControl then ctrlHeld = true end
        if ctrlHeld and inp.KeyCode == Enum.KeyCode.Backspace then sg:Destroy() end
    end)
    UIS.InputEnded:Connect(function(inp)
        if inp.KeyCode == Enum.KeyCode.RightControl then ctrlHeld = false end
    end)

    local wp = make("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(6, 16, 34),
        BorderSizePixel = 0,
        ZIndex = 1,
    }, sg)
    make("UIGradient", {
        Rotation = 40,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, Color3.fromRGB(22, 46, 92)),
            ColorSequenceKeypoint.new(0.40, Color3.fromRGB(11, 30, 62)),
            ColorSequenceKeypoint.new(0.75, Color3.fromRGB(6, 18, 40)),
            ColorSequenceKeypoint.new(1.00, Color3.fromRGB(2, 6, 16)),
        }),
    }, wp)
    local function blob(cx, cy, radius, color, alpha)
        for i = 6, 1, -1 do
            local r = radius * (i / 6)
            local b = make("Frame", {
                Size = UDim2.new(0, r * 2, 0, r * 2),
                Position = UDim2.new(0.5, cx, 0.5, cy),
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = color,
                BackgroundTransparency = math.clamp(alpha + (i - 1) * 0.025, 0, 1),
                BorderSizePixel = 0,
                ZIndex = 2,
            }, wp)
            round(b, r)
        end
    end
    blob(0, 0, 620, Color3.fromRGB(60, 130, 220), 0.72)
    blob(120, 80, 520, Color3.fromRGB(90, 160, 240), 0.78)
    blob(-140, -60, 460, Color3.fromRGB(30, 80, 160), 0.75)
    blob(60, -110, 380, Color3.fromRGB(140, 190, 250), 0.84)

    local iconLayer = make("Frame", {
        Size = UDim2.new(1, 0, 1, -56),
        BackgroundTransparency = 1,
        ZIndex = 5,
    }, sg)

    local virusIcon = desktopIcon(1, 1, "free_robux.exe", function(s) return iconExe(s, true) end, true)
    virusIcon.Parent = iconLayer
    desktopIcon(1, 2, "This PC",        iconPC).Parent         = iconLayer
    desktopIcon(1, 3, "Recycle Bin",    iconRecycleBin).Parent = iconLayer
    desktopIcon(1, 4, "Documents",      iconFolder).Parent     = iconLayer
    desktopIcon(1, 5, "Microsoft Edge", iconEdge).Parent       = iconLayer
    desktopIcon(2, 1, "totally_safe.bat", function(s) return iconExe(s, false) end).Parent = iconLayer

    local tb = make("Frame", {
        Size = UDim2.new(1, 0, 0, 48),
        Position = UDim2.new(0, 0, 1, -48),
        BackgroundColor3 = Color3.fromRGB(18, 20, 28),
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        ZIndex = 100,
    }, sg)
    local tbCenter = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -6),
        Size = UDim2.new(0, 280, 0, 40),
        BackgroundTransparency = 1,
        ZIndex = 101,
    }, tb)
    local function windowsLogo(parent, size)
        local f = make("Frame", {Size = UDim2.new(0, size, 0, size), BackgroundTransparency = 1, ZIndex = 110}, parent)
        local gap = 2
        local q = (size - gap) / 2
        for _, pos in ipairs({{0,0},{q+gap,0},{0,q+gap},{q+gap,q+gap}}) do
            make("Frame", {
                Size = UDim2.new(0, q, 0, q),
                Position = UDim2.new(0, pos[1], 0, pos[2]),
                BackgroundColor3 = Color3.fromRGB(80, 180, 255),
                BorderSizePixel = 0,
            }, f)
        end
        return f
    end
    local tbStart = make("TextButton", {
        Size = UDim2.new(0, 40, 0, 38),
        Position = UDim2.new(0, 4, 0, 1),
        BackgroundColor3 = Color3.fromRGB(38, 42, 56),
        BackgroundTransparency = 0.4,
        Text = "",
        ZIndex = 102,
        AutoButtonColor = false,
    }, tbCenter)
    round(tbStart, 6)
    local sl = windowsLogo(tbStart, 20)
    sl.Position = UDim2.new(0.5, -10, 0.5, -10)

    local taskIcons = {}
    local function tbIcon(drawFn, x)
        local b = make("TextButton", {
            Size = UDim2.new(0, 38, 0, 38),
            Position = UDim2.new(0, x, 0, 1),
            BackgroundColor3 = Color3.fromRGB(38, 42, 56),
            BackgroundTransparency = 0.5,
            Text = "",
            ZIndex = 102,
            AutoButtonColor = false,
        }, tbCenter)
        round(b, 6)
        local g = drawFn(22)
        g.Position = UDim2.new(0.5, -11, 0.5, -11)
        g.ZIndex = 110
        g.Parent = b
        taskIcons[#taskIcons + 1] = b
        return b
    end
    tbIcon(iconFolder, 52)
    tbIcon(iconEdge,   96)
    tbIcon(iconPC,     140)

    local tray = make("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.new(0, 220, 0, 32),
        BackgroundTransparency = 1,
        ZIndex = 101,
    }, tb)
    make("TextLabel", {
        Size = UDim2.new(0, 20, 0, 20),
        Position = UDim2.new(0, 0, 0.5, -10),
        BackgroundTransparency = 1,
        Text = "🔊",
        TextSize = 14,
        Font = Enum.Font.Gotham,
        TextColor3 = Color3.new(1, 1, 1),
        ZIndex = 102,
    }, tray)
    make("TextLabel", {
        Size = UDim2.new(0, 20, 0, 20),
        Position = UDim2.new(0, 24, 0.5, -10),
        BackgroundTransparency = 1,
        Text = "📶",
        TextSize = 14,
        Font = Enum.Font.Gotham,
        TextColor3 = Color3.new(1, 1, 1),
        ZIndex = 102,
    }, tray)
    local clockText = "12:00 PM\n01/01/2025"
    pcall(function()
        clockText = os.date("%I:%M %p") .. "\n" .. os.date("%m/%d/%Y")
    end)
    make("TextLabel", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.new(0, 150, 0, 32),
        BackgroundTransparency = 1,
        Text = clockText,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextColor3 = Color3.new(1, 1, 1),
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 102,
    }, tray)

    local cursor = drawCursor(sg)
    cursor.Position = UDim2.new(0.5, 0, 0.5, 0)
    local function moveCursorToScreen(x, y, dur)
        dur = dur or 0.6
        local t = TweenService:Create(cursor,
            TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
            {Position = UDim2.new(0, x + CURSOR_NUDGE_X, 0, y + CURSOR_NUDGE_Y)})
        t:Play()
        t.Completed:Wait()
    end
    local function moveCursorToObject(obj, dur)
        if not obj then return end
        local absPos = obj.AbsolutePosition
        local absSize = obj.AbsoluteSize
        moveCursorToScreen(absPos.X + absSize.X / 2, absPos.Y + absSize.Y / 2, dur or 0.6)
    end

    local winLayer = make("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        ZIndex = 200,
    }, sg)
    local function makeWindow(opts)
        local w = make("Frame", {
            Size = opts.size or UDim2.new(0, 520, 0, 340),
            Position = opts.pos or UDim2.new(0.5, -260, 0.5, -170),
            BackgroundColor3 = opts.bg or Color3.fromRGB(28, 30, 38),
            BorderSizePixel = 0,
            ZIndex = opts.z or 200,
        }, winLayer)
        round(w, 8)
        local tb2 = make("Frame", {
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = opts.tbColor or Color3.fromRGB(40, 44, 56),
            BorderSizePixel = 0,
            ZIndex = (opts.z or 200) + 1,
        }, w)
        round(tb2, 8)
        make("TextLabel", {
            Size = UDim2.new(1, -110, 1, 0),
            Position = UDim2.new(0, 10, 0, 0),
            BackgroundTransparency = 1,
            Text = opts.title or "Window",
            TextSize = 12,
            Font = Enum.Font.GothamMedium,
            TextColor3 = Color3.fromRGB(220, 225, 235),
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = (opts.z or 200) + 2,
        }, tb2)
        local function chromeBtn(txt, x, col)
            local b = make("TextButton", {
                Size = UDim2.new(0, 30, 0, 22),
                Position = UDim2.new(1, x, 0, 6),
                BackgroundColor3 = col or Color3.fromRGB(60, 64, 78),
                BackgroundTransparency = 0.4,
                Text = txt,
                TextSize = 11,
                Font = Enum.Font.GothamBold,
                TextColor3 = Color3.fromRGB(220, 225, 235),
                ZIndex = (opts.z or 200) + 2,
            }, tb2)
            round(b, 4)
            return b
        end
        chromeBtn("−", -102)
        chromeBtn("□", -68)
        chromeBtn("✕", -34, Color3.fromRGB(160, 60, 70))
        return w
    end

    local black = make("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BorderSizePixel = 0,
        ZIndex = 5000,
    }, sg)
    playSfx(SFX.whoosh, 0.8)
    TweenService:Create(black, TweenInfo.new(0.9), {BackgroundTransparency = 1}):Play()
    task.wait(1.1)
    black:Destroy()

    task.wait(0.4)
    moveCursorToObject(virusIcon, 0.9)
    task.wait(0.2)
    virusIcon.BackgroundTransparency = 0.7
    virusIcon.BackgroundColor3 = Color3.fromRGB(60, 90, 180)
    task.wait(0.3)
    for _ = 1, 2 do
        playSfx(SFX.click, 0.5)
        virusIcon.Size = UDim2.new(0, 82, 0, 92)
        task.wait(0.07)
        virusIcon.Size = UDim2.new(0, 86, 0, 96)
        task.wait(0.07)
    end
    virusIcon.BackgroundTransparency = 1

    task.wait(0.25)
    playSfx(SFX.coin, 0.35)
    local exW = makeWindow({
        title = "Downloads — File Explorer",
        size = UDim2.new(0, 620, 0, 420),
        pos = UDim2.new(0.5, -310, 0.5, -230),
        z = 210,
    })
    local addr = make("Frame", {
        Size = UDim2.new(1, -20, 0, 30),
        Position = UDim2.new(0, 10, 0, 44),
        BackgroundColor3 = Color3.fromRGB(20, 22, 30),
        BorderSizePixel = 0,
        ZIndex = 212,
    }, exW)
    round(addr, 6)
    make("TextLabel", {
        Size = UDim2.new(1, -12, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        Text = "📁  This PC  ›  Downloads",
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextColor3 = Color3.fromRGB(200, 210, 225),
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 213,
    }, addr)
    local fileList = make("Frame", {
        Size = UDim2.new(1, -20, 1, -96),
        Position = UDim2.new(0, 10, 0, 84),
        BackgroundColor3 = Color3.fromRGB(22, 24, 32),
        BorderSizePixel = 0,
        ZIndex = 212,
    }, exW)
    round(fileList, 6)
    local files = {
        {"📄", "notes.txt", "2 KB"},
        {"📄", "homework_final.pdf", "182 KB"},
        {"📁", "Roblox", "<Folder>"},
        {"💀", "free_robux_generator.exe", "666 KB"},
        {"📄", "totally_safe_file.bat", "1 KB"},
        {"🖼️", "screenshot.png", "204 KB"},
        {"📄", "passwords.txt", "1 KB"},
    }
    local virusRow = nil
    for i, f in ipairs(files) do
        local isVirus = f[2] == "free_robux_generator.exe"
        local row = make("Frame", {
            Size = UDim2.new(1, -8, 0, 32),
            Position = UDim2.new(0, 4, 0, 4 + (i - 1) * 34),
            BackgroundColor3 = isVirus and Color3.fromRGB(60, 90, 160) or Color3.fromRGB(30, 33, 44),
            BackgroundTransparency = isVirus and 0.3 or 0.6,
            BorderSizePixel = 0,
            ZIndex = 213,
        }, fileList)
        round(row, 4)
        if isVirus then virusRow = row end
        make("TextLabel", {
            Size = UDim2.new(0, 30, 1, 0),
            Position = UDim2.new(0, 6, 0, 0),
            BackgroundTransparency = 1,
            Text = f[1],
            TextSize = 14,
            Font = Enum.Font.Gotham,
            TextColor3 = Color3.new(1, 1, 1),
            ZIndex = 214,
        }, row)
        make("TextLabel", {
            Size = UDim2.new(1, -140, 1, 0),
            Position = UDim2.new(0, 40, 0, 0),
            BackgroundTransparency = 1,
            Text = f[2],
            TextSize = 12,
            Font = Enum.Font.Gotham,
            TextColor3 = isVirus and Color3.fromRGB(255, 160, 160) or Color3.fromRGB(220, 225, 235),
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 214,
        }, row)
        make("TextLabel", {
            Size = UDim2.new(0, 90, 1, 0),
            Position = UDim2.new(1, -100, 0, 0),
            BackgroundTransparency = 1,
            Text = f[3],
            TextSize = 11,
            Font = Enum.Font.Gotham,
            TextColor3 = Color3.fromRGB(150, 155, 170),
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 214,
        }, row)
    end
    task.wait(0.8)
    moveCursorToObject(virusRow, 0.7)
    task.wait(0.25)
    playSfx(SFX.click, 0.6)
    task.wait(0.25)

    playSfx(SFX.error, 0.5)
    local errW = makeWindow({
        title = "Windows Security",
        size = UDim2.new(0, 440, 0, 200),
        pos = UDim2.new(0.5, -220, 0.5, -100),
        z = 400,
        tbColor = Color3.fromRGB(70, 30, 40),
    })
    make("TextLabel", {
        Size = UDim2.new(1, -30, 0, 30),
        Position = UDim2.new(0, 15, 0, 48),
        BackgroundTransparency = 1,
        Text = "⚠️  This file is from an unknown publisher.",
        TextSize = 13,
        Font = Enum.Font.Gotham,
        TextColor3 = Color3.fromRGB(255, 200, 200),
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 402,
    }, errW)
    make("TextLabel", {
        Size = UDim2.new(1, -30, 0, 30),
        Position = UDim2.new(0, 15, 0, 76),
        BackgroundTransparency = 1,
        Text = "Do you want to run it anyway?",
        TextSize = 13,
        Font = Enum.Font.Gotham,
        TextColor3 = Color3.fromRGB(255, 200, 200),
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 402,
    }, errW)
    local yesBtn = make("TextButton", {
        Size = UDim2.new(0, 120, 0, 34),
        Position = UDim2.new(0.5, -130, 1, -50),
        BackgroundColor3 = Color3.fromRGB(180, 50, 60),
        Text = "Run anyway",
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextColor3 = Color3.new(1, 1, 1),
        ZIndex = 402,
    }, errW)
    round(yesBtn, 6)
    make("TextButton", {
        Size = UDim2.new(0, 120, 0, 34),
        Position = UDim2.new(0.5, 10, 1, -50),
        BackgroundColor3 = Color3.fromRGB(60, 64, 78),
        Text = "Cancel",
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextColor3 = Color3.new(1, 1, 1),
        ZIndex = 402,
    }, errW)

    task.wait(0.8)
    moveCursorToObject(yesBtn, 0.7)
    task.wait(0.25)
    playSfx(SFX.click, 0.6)
    task.wait(0.2)
    errW:Destroy()
    exW:Destroy()

    playSfx(SFX.coin, 0.5)
    local cmdW = makeWindow({
        title = "Command Prompt",
        size = UDim2.new(0, 620, 0, 340),
        pos = UDim2.new(0.5, -310, 0.5, -170),
        z = 500,
        bg = Color3.fromRGB(10, 10, 12),
        tbColor = Color3.fromRGB(30, 30, 36),
    })
    local cmdBody = make("TextLabel", {
        Size = UDim2.new(1, -20, 1, -50),
        Position = UDim2.new(0, 10, 0, 44),
        BackgroundTransparency = 1,
        Text = "",
        TextSize = 13,
        Font = Enum.Font.Code,
        TextColor3 = Color3.fromRGB(220, 220, 220),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextWrapped = true,
        ZIndex = 502,
    }, cmdW)
    local cmdLines = {
        "C:\\Users\\User> cd Downloads",
        "C:\\Users\\User\\Downloads> free_robux_generator.exe",
        "[*] Initializing payload...",
        "[*] Connecting to remote server...",
        "[+] Connection established.",
        "[*] Downloading stage 2...",
        "[*] Bypassing Windows Defender...",
        "[+] Defender disabled.",
        "[*] Escalating privileges...",
        "[+] Root access granted.",
        "[*] Injecting into explorer.exe...",
        "[*] Encrypting user files...",
        "[!] DO NOT CLOSE THIS WINDOW",
        "[!] SYSTEM COMPROMISED",
    }
    task.spawn(function()
        local acc = ""
        for _, line in ipairs(cmdLines) do
            for i = 1, #line do
                cmdBody.Text = acc .. line:sub(1, i) .. "█"
                task.wait(0.01)
            end
            acc = acc .. line .. "\n"
            cmdBody.Text = acc
            task.wait(0.12)
        end
        cmdBody.Text = acc .. "_"
    end)
    task.wait(0.8)

    for i = 1, 5 do
        task.spawn(function()
            local w = makeWindow({
                title = "cmd.exe  (" .. i .. ")",
                size = UDim2.new(0, 500, 0, 280),
                pos = UDim2.new(0, 80 + i * 40, 0, 100 + i * 30),
                z = 510 + i,
                bg = Color3.fromRGB(10, 10, 12),
                tbColor = Color3.fromRGB(30, 30, 36),
            })
            local body = make("TextLabel", {
                Size = UDim2.new(1, -20, 1, -50),
                Position = UDim2.new(0, 10, 0, 44),
                BackgroundTransparency = 1,
                Text = "",
                TextSize = 12,
                Font = Enum.Font.Code,
                TextColor3 = Color3.fromRGB(180, 255, 180),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                TextWrapped = true,
                ZIndex = 512 + i,
            }, w)
            local acc = ""
            for _, line in ipairs({
                "> Injecting payload_" .. i .. ".dll",
                "> Overwriting " .. math.random(100, 999) .. " files",
                "> Encrypting AES-256...",
                "> " .. math.random(0, 100) .. "% complete",
                "> ERROR: cannot stop process",
            }) do
                for j = 1, #line do
                    body.Text = acc .. line:sub(1, j) .. "█"
                    task.wait(0.008)
                end
                acc = acc .. line .. "\n"
                body.Text = acc
                task.wait(0.05)
            end
        end)
        playSfx(SFX.error, 0.25)
        task.wait(0.2)
    end

    for _, icon in ipairs(taskIcons) do
        TweenService:Create(icon, TweenInfo.new(0.4), {
            BackgroundColor3 = Color3.fromRGB(120, 30, 30),
        }):Play()
    end
    local tint = make("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(255, 30, 30),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 600,
    }, sg)
    TweenService:Create(tint, TweenInfo.new(1.2), {BackgroundTransparency = 0.75}):Play()
    local scan = make("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 601,
    }, sg)
    for i = 0, 60 do
        make("Frame", {
            Size = UDim2.new(1, 0, 0, 2),
            Position = UDim2.new(0, 0, 0, i * 18),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 0.85,
            BorderSizePixel = 0,
            ZIndex = 601,
        }, scan)
    end
    task.spawn(function()
        local t0 = tick()
        while tick() - t0 < 3 do
            local dx = math.random(-3, 3)
            local dy = math.random(-3, 3)
            wp.Position = UDim2.new(0, dx, 0, dy)
            tb.Position = UDim2.new(0, dx, 1, -48 + dy)
            task.wait(0.03)
        end
        wp.Position = UDim2.new(0, 0, 0, 0)
        tb.Position = UDim2.new(0, 0, 1, -48)
    end)
    task.spawn(function()
        local t0 = tick()
        local delay = 0.4
        while tick() - t0 < 4 do
            local lab = make("TextLabel", {
                Size = UDim2.new(0, 400, 0, 70),
                Position = UDim2.new(math.random(), math.random(0, 800), math.random(), math.random(0, 600)),
                BackgroundTransparency = 1,
                Text = (math.random() > 0.5) and "COMPROMISED" or "ENCRYPTING...",
                TextSize = math.random(28, 56),
                Font = Enum.Font.GothamBlack,
                TextColor3 = Color3.fromRGB(255, 30, 30),
                TextStrokeTransparency = 0.4,
                TextStrokeColor3 = Color3.new(0, 0, 0),
                Rotation = math.random(-25, 25),
                ZIndex = 602,
            }, sg)
            playSfx(SFX.error, 0.3)
            task.spawn(function()
                task.wait(0.4)
                pcall(function() lab:Destroy() end)
            end)
            task.wait(delay)
            delay = math.max(0.06, delay * 0.78)
        end
    end)
    task.wait(4)

    cursor.Visible = false

    local ransomBg = make("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(8, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 800,
    }, sg)
    TweenService:Create(ransomBg, TweenInfo.new(0.6), {BackgroundTransparency = 0.05}):Play()
    task.wait(0.7)

    local panel = make("Frame", {
        Size = UDim2.new(0, 680, 0, 520),
        Position = UDim2.new(0.5, -340, 0.5, -260),
        BackgroundColor3 = Color3.fromRGB(20, 4, 4),
        BorderSizePixel = 0,
        ZIndex = 810,
    }, sg)
    round(panel, 12)
    make("UIStroke", {
        Color = Color3.fromRGB(200, 30, 30),
        Thickness = 2,
        Transparency = 0.2,
    }, panel)

    make("TextLabel", {
        Size = UDim2.new(1, -40, 0, 44),
        Position = UDim2.new(0, 20, 0, 16),
        BackgroundTransparency = 1,
        Text = "💀  YOUR FILES HAVE BEEN ENCRYPTED  💀",
        TextSize = 22,
        Font = Enum.Font.GothamBlack,
        TextColor3 = Color3.fromRGB(255, 40, 40),
        TextStrokeTransparency = 0.5,
        ZIndex = 811,
    }, panel)
    make("TextLabel", {
        Size = UDim2.new(1, -40, 0, 40),
        Position = UDim2.new(0, 20, 0, 62),
        BackgroundTransparency = 1,
        Text = "All your documents, photos, passwords, and Robux have been locked with military-grade AES-256 encryption.",
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextColor3 = Color3.fromRGB(255, 200, 200),
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 811,
    }, panel)

    local START_SECONDS = 24 * 60 * 60
    local timeLbl = make("TextLabel", {
        Size = UDim2.new(1, -40, 0, 40),
        Position = UDim2.new(0, 20, 0, 108),
        BackgroundColor3 = Color3.fromRGB(40, 5, 5),
        BorderSizePixel = 0,
        Text = "TIME REMAINING: 24:00:00",
        TextSize = 18,
        Font = Enum.Font.GothamBold,
        TextColor3 = Color3.fromRGB(255, 80, 80),
        ZIndex = 812,
    }, panel)
    round(timeLbl, 6)
    local function fmtTime(total)
        local h = math.floor(total / 3600)
        local m = math.floor((total % 3600) / 60)
        local s = total % 60
        return string.format("TIME REMAINING: %02d:%02d:%02d", h, m, s)
    end
    task.spawn(function()
        local total = START_SECONDS
        timeLbl.Text = fmtTime(total)
        while timeLbl.Parent and total > 0 do
            task.wait(1)
            total = total - 1
            if timeLbl.Parent then
                timeLbl.Text = fmtTime(total)
            end
        end
        if timeLbl.Parent then
            timeLbl.Text = "TIME EXPIRED"
            timeLbl.TextColor3 = Color3.fromRGB(120, 0, 0)
        end
    end)

    local info = fetchRealInfo()

    local infoBox = make("Frame", {
        Size = UDim2.new(1, -40, 0, 132),
        Position = UDim2.new(0, 20, 0, 156),
        BackgroundColor3 = Color3.fromRGB(35, 6, 6),
        BorderSizePixel = 0,
        ZIndex = 811,
    }, panel)
    round(infoBox, 6)
    make("UIStroke", {
        Color = Color3.fromRGB(120, 20, 20),
        Thickness = 1,
        Transparency = 0.4,
    }, infoBox)
    make("TextLabel", {
        Size = UDim2.new(1, -16, 0, 20),
        Position = UDim2.new(0, 10, 0, 6),
        BackgroundTransparency = 1,
        Text = "─── SYSTEM INFO COLLECTED ───",
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextColor3 = Color3.fromRGB(255, 100, 100),
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 812,
    }, infoBox)

    local infoLines = {
        {"📡", "IP ADDRESS", info.ip},
        {"🌍", "LOCATION",   info.city},
        {"🏢", "ISP",        info.isp},
        {"💻", "HOSTNAME",   info.host},
        {"🔑", "HWID",       info.hwid},
        {"🎮", "GAME",       tostring(game.PlaceId)},
        {"👤", "USER",       lp.Name .. " (" .. tostring(lp.UserId) .. ")"},
        {"⏱️", "SESSION",    os.date("%m/%d/%Y %H:%M")},
    }
    for i, line in ipairs(infoLines) do
        local row = make("Frame", {
            Size = UDim2.new(1, -16, 0, 13),
            Position = UDim2.new(0, 10, 0, 28 + (i - 1) * 13),
            BackgroundTransparency = 1,
            ZIndex = 812,
        }, infoBox)
        make("TextLabel", {
            Size = UDim2.new(0, 16, 1, 0),
            BackgroundTransparency = 1,
            Text = line[1],
            TextSize = 11,
            Font = Enum.Font.Gotham,
            TextColor3 = Color3.new(1, 1, 1),
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 812,
        }, row)
        make("TextLabel", {
            Size = UDim2.new(0, 80, 1, 0),
            Position = UDim2.new(0, 20, 0, 0),
            BackgroundTransparency = 1,
            Text = line[2],
            TextSize = 11,
            Font = Enum.Font.GothamBold,
            TextColor3 = Color3.fromRGB(255, 140, 140),
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 812,
        }, row)
        make("TextLabel", {
            Size = UDim2.new(1, -110, 1, 0),
            Position = UDim2.new(0, 100, 0, 0),
            BackgroundTransparency = 1,
            Text = ": " .. tostring(line[3]),
            TextSize = 11,
            Font = Enum.Font.Code,
            TextColor3 = Color3.fromRGB(255, 220, 220),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 812,
        }, row)
    end

    local progressLbl = make("TextLabel", {
        Size = UDim2.new(1, -40, 0, 20),
        Position = UDim2.new(0, 20, 0, 300),
        BackgroundTransparency = 1,
        Text = "Encrypting files...",
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextColor3 = Color3.fromRGB(255, 200, 200),
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 811,
    }, panel)
    local barBg = make("Frame", {
        Size = UDim2.new(1, -40, 0, 20),
        Position = UDim2.new(0, 20, 0, 322),
        BackgroundColor3 = Color3.fromRGB(40, 10, 10),
        BorderSizePixel = 0,
        ZIndex = 811,
    }, panel)
    round(barBg, 6)
    local barFill = make("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(220, 40, 40),
        BorderSizePixel = 0,
        ZIndex = 812,
    }, barBg)
    round(barFill, 6)
    local tween = TweenService:Create(barFill, TweenInfo.new(4), {Size = UDim2.new(1, 0, 1, 0)})
    tween:Play()
    tween.Completed:Connect(function()
        if progressLbl.Parent then
            progressLbl.Text = "ENCRYPTION COMPLETE"
            progressLbl.TextColor3 = Color3.fromRGB(255, 60, 60)
        end
    end)

    make("TextLabel", {
        Size = UDim2.new(1, -40, 0, 24),
        Position = UDim2.new(0, 20, 0, 356),
        BackgroundTransparency = 1,
        Text = "Send 0.5 BTC to the following address to decrypt your files:",
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextColor3 = Color3.fromRGB(255, 200, 200),
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 811,
    }, panel)
    local btcLbl = make("TextLabel", {
        Size = UDim2.new(1, -40, 0, 30),
        Position = UDim2.new(0, 20, 0, 382),
        BackgroundColor3 = Color3.fromRGB(40, 10, 10),
        BorderSizePixel = 0,
        Text = "bc1qxy2kgdygjrsqtzq2n0yrf2493p83kkfjhx0wlh",
        TextSize = 13,
        Font = Enum.Font.Code,
        TextColor3 = Color3.fromRGB(255, 120, 120),
        ZIndex = 812,
    }, panel)
    round(btcLbl, 6)
    make("TextLabel", {
        Size = UDim2.new(1, -40, 0, 50),
        Position = UDim2.new(0, 20, 0, 420),
        BackgroundTransparency = 1,
        Text = "After payment, contact: decrypt@totallylegit.onion\nDo NOT restart your computer. Do NOT call the police.",
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextColor3 = Color3.fromRGB(255, 120, 120),
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 811,
    }, panel)
end

getgenv().RunFakeVirus = runFakeVirus
runFakeVirus()