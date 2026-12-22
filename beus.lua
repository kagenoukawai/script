--[[
    ╔══════════════════════════════════════════════════════════╗
    ║              BEUS HUB  v2.2  —  ALL-IN-ONE               ║
    ║     macOS UI • Console Verify • 5 Routes • Demo Ready    ║
    ║              Developer: [<>]                             ║
    ╚══════════════════════════════════════════════════════════╝
    
    WORKS OUT OF THE BOX — Demo keys below, no config needed
    Demo Keys: BEUS-DEMO-0001  |  BEUS-PREM-0002  |  BEUS-VIPX-0003
--]]

--=============================================================
-- [1] CONFIG — chỉnh sửa tại đây khi deploy
--=============================================================

local Config = {
    brand = {
        name            = "Beus Hub",
        tagline         = "Premium Script",
        version         = "2.2",
        developer       = "[<>]",
        consoleTitle    = "Beus Hub Verification in progress",
        consoleSubtitle = "Premium Script | Allowed List 2.0",
    },

    theme = {
        background    = Color3.fromRGB(28, 28, 30),
        surface       = Color3.fromRGB(44, 44, 46),
        surfaceHover  = Color3.fromRGB(58, 58, 60),
        border        = Color3.fromRGB(72, 72, 74),
        textPrimary   = Color3.fromRGB(245, 245, 247),
        textSecondary = Color3.fromRGB(152, 152, 157),
        textMuted     = Color3.fromRGB(99, 99, 102),
        accent        = Color3.fromRGB(10, 132, 255),
        accentHover   = Color3.fromRGB(30, 150, 255),
        success       = Color3.fromRGB(48, 209, 88),
        error         = Color3.fromRGB(255, 69, 58),
        warning       = Color3.fromRGB(255, 159, 10),
        discord       = Color3.fromRGB(88, 101, 242),
        discordHover  = Color3.fromRGB(105, 118, 255),
        termBg        = Color3.fromRGB(18, 18, 20),
        termText      = Color3.fromRGB(224, 224, 228),
        termMuted     = Color3.fromRGB(120, 120, 128),
        termGreen     = Color3.fromRGB(80, 250, 123),
    },

    anim = {
        screenFade  = 0.22,
        buttonHover = 0.14,
        buttonPress = 0.08,
    },

    links = {
        getKey  = "https://discord.gg/beushub",
        discord = "https://discord.gg/beushub",
    },

    -- === 5 ROUTES ===
    routes = {
        truev2   = "https://raw.githubusercontent.com/YOUR_USER/YOUR_REPO/main/truev2.lua",
        mainfree = "https://raw.githubusercontent.com/YOUR_USER/YOUR_REPO/main/mainfree.lua",
        pvp      = "https://raw.githubusercontent.com/YOUR_USER/YOUR_REPO/main/pvp.lua",
        aimbot   = "https://raw.githubusercontent.com/YOUR_USER/YOUR_REPO/main/aimbot.lua",
        kaitun   = "https://raw.githubusercontent.com/YOUR_USER/YOUR_REPO/main/kaitun.lua",
    },
    defaultRoute = "mainfree",

    games = {
        [2753915549] = { name = "Blox Fruits", server = "Sea 1" },
        [4442272183] = { name = "Blox Fruits", server = "Sea 2" },
        [7441598534] = { name = "Blox Fruits", server = "Sea 3" },
    },

    auth = {
        keyFormat    = "^BEUS%-%u%u%u%u%-%u%u%u%u$",
        rateLimit    = { max = 5, window = 60 },
        sessionCache = true,
    },

    -- === BLACKLIST ===
    blacklist = {
        ["123123"] = { reason = "Key Banned" },
    },

    -- === VALID KEYS (hoạt động ngay) ===
    keys = {
        ["BEUS-DEMO-0001"] = { tier = "Trial",    expires = nil },
        ["BEUS-PREM-0002"] = { tier = "Premium",  expires = nil },
        ["BEUS-VIPX-0003"] = { tier = "VIP",      expires = nil },
        ["BEUS-LIFE-0004"] = { tier = "Lifetime", expires = nil },
    },

    consoleMessages = {
        { text = "Server Testing...",                             delay = 0.9, color = "muted" },
        { text = "Connected, Waiting for Access...",              delay = 1.4, color = "muted" },
        { text = "Key System 2.0 is currently being verified...", delay = 1.8, color = "muted" },
        { text = "Key being checked",                             delay = 1.4, color = "muted" },
        { text = "Server-Side Authentication",                    delay = 1.8, color = "muted" },
        { text = "Success...",                                    delay = 0.9, color = "green" },
    },

    compactLoadingDuration = 1.0,
}

--=============================================================
-- [2] SERVICES & HELPERS
--=============================================================

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui          = game:GetService("CoreGui")
local LocalPlayer      = Players.LocalPlayer

local function getGuiParent()
    local ok = pcall(function()
        local t = Instance.new("Folder")
        t.Parent = CoreGui
        t:Destroy()
    end)
    return ok and CoreGui or LocalPlayer:WaitForChild("PlayerGui")
end

local function copy(text)
    pcall(function()
        if setclipboard then setclipboard(text)
        elseif toclipboard then toclipboard(text)
        elseif Clipboard and Clipboard.set then Clipboard.set(text)
        end
    end)
end

local function tween(obj, prop, dur, style)
    local t = TweenService:Create(obj,
        TweenInfo.new(dur or 0.2, style or Enum.EasingStyle.Quad,
            Enum.EasingDirection.Out), prop)
    t:Play()
    return t
end

local function corner(px)
    local u = Instance.new("UICorner")
    u.CornerRadius = UDim.new(0, px)
    return u
end

local function stroke(color, thick)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thick or 1
    return s
end

local function makeLabel(parent, pos, size, text, opt)
    opt = opt or {}
    local l = Instance.new("TextLabel")
    l.Text                    = text or ""
    l.Position                = pos
    l.Size                    = size
    l.BackgroundTransparency  = 1
    l.TextColor3              = opt.color or Config.theme.textPrimary
    l.Font                    = opt.font or Enum.Font.GothamMedium
    l.TextSize                = opt.size or 13
    l.TextXAlignment          = opt.align or Enum.TextXAlignment.Center
    l.TextYAlignment          = opt.valign or Enum.TextYAlignment.Center
    l.TextWrapped             = opt.wrap or false
    l.Parent                  = parent
    return l
end

local function makeButton(parent, pos, size, style)
    style = style or {}
    local b = Instance.new("TextButton")
    b.Text             = style.text or ""
    b.TextColor3       = style.textColor or Config.theme.textPrimary
    b.Font             = style.font or Enum.Font.GothamMedium
    b.TextSize         = style.textSize or 13
    b.Position         = pos
    b.Size             = size
    b.BackgroundColor3 = style.bg or Config.theme.surface
    b.BorderSizePixel  = 0
    b.AutoButtonColor  = false
    b.Parent           = parent
    b:SetAttribute("bgN", b.BackgroundColor3)
    b:SetAttribute("bgH", style.bgHover or Config.theme.surfaceHover)
    corner(style.radius or 10).Parent = b

    b.MouseEnter:Connect(function()
        tween(b, { BackgroundColor3 = b:GetAttribute("bgH") }, Config.anim.buttonHover):Play()
    end)
    b.MouseLeave:Connect(function()
        tween(b, { BackgroundColor3 = b:GetAttribute("bgN") }, Config.anim.buttonHover):Play()
    end)
    b.MouseButton1Down:Connect(function()
        tween(b, { BackgroundTransparency = 0.15 }, Config.anim.buttonPress):Play()
    end)
    b.MouseButton1Up:Connect(function()
        tween(b, { BackgroundTransparency = 0 }, Config.anim.buttonPress):Play()
    end)
    return b
end

--=============================================================
-- [3] VECTOR ICONS (pure Frame drawing)
--=============================================================

local Icons = {}

local function bar(parent, pScale, sScale, rot, color, radius)
    local f = Instance.new("Frame")
    f.Position         = UDim2.fromScale(pScale[1], pScale[2])
    f.Size             = UDim2.fromScale(sScale[1], sScale[2])
    f.AnchorPoint      = Vector2.new(0.5, 0.5)
    f.Rotation         = rot or 0
    f.BackgroundColor3 = color
    f.BorderSizePixel  = 0
    f.Parent           = parent
    if radius then corner(radius).Parent = f end
    return f
end

function Icons.check(px, color)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(0, px, 0, px)
    c.BackgroundTransparency = 1
    bar(c, {0.28, 0.65}, {0.35, 0.13},  45, color, 8)
    bar(c, {0.63, 0.42}, {0.72, 0.13}, -53, color, 8)
    return c
end

function Icons.arrowRight(px, color)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(0, px, 0, px)
    c.BackgroundTransparency = 1
    bar(c, {0.55, 0.38}, {0.44, 0.13},  34, color, 6)
    bar(c, {0.55, 0.62}, {0.44, 0.13}, -34, color, 6)
    return c
end

function Icons.spinner(px, color)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(0, px, 0, px)
    c.BackgroundTransparency = 1
    for i = 0, 7 do
        local a = (i / 8) * math.pi * 2
        local s = bar(c, {0.5 + math.cos(a) * 0.34, 0.5 + math.sin(a) * 0.34},
                         {0.16, 0.10}, math.deg(a) + 90, color, 5)
        s.BackgroundTransparency = (i / 8) * 0.75
    end
    task.spawn(function()
        while c.Parent do
            c.Rotation = (c.Rotation + 4) % 360
            task.wait(0.016)
        end
    end)
    return c
end

function Icons.brandMark(px, color, bg)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(0, px, 0, px)
    c.BackgroundColor3 = color
    c.BorderSizePixel = 0
    corner(px * 0.24).Parent = c

    local inner = Instance.new("Frame")
    inner.Size = UDim2.new(0, px * 0.5, 0, px * 0.5)
    inner.Position = UDim2.fromScale(0.25, 0.25)
    inner.BackgroundColor3 = bg
    inner.BorderSizePixel = 0
    inner.Parent = c
    corner(px * 0.25).Parent = inner

    local ch = Icons.check(px * 0.32, color)
    ch.Position = UDim2.fromScale(0.34, 0.34)
    ch.Parent = inner
    return c
end

function Icons.key(px, color, bg)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(0, px, 0, px)
    c.BackgroundTransparency = 1
    local head = Instance.new("Frame")
    head.Size = UDim2.new(0, px * 0.38, 0, px * 0.38)
    head.Position = UDim2.fromScale(0.08, 0.31)
    head.BackgroundColor3 = color
    head.BorderSizePixel = 0
    head.Parent = c
    corner(px * 0.19).Parent = head

    local hole = Instance.new("Frame")
    hole.Size = UDim2.new(0, px * 0.15, 0, px * 0.15)
    hole.Position = UDim2.fromScale(0.19, 0.42)
    hole.BackgroundColor3 = bg
    hole.BorderSizePixel = 0
    hole.Parent = c
    corner(px * 0.075).Parent = hole

    bar(c, {0.62, 0.5}, {0.55, 0.14}, 0, color, 8)
    bar(c, {0.72, 0.63}, {0.10, 0.18}, 0, color, 4)
    bar(c, {0.85, 0.63}, {0.10, 0.18}, 0, color, 4)
    return c
end

--=============================================================
-- [4] KEY SYSTEM (with BLACKLIST + RATE LIMIT)
--=============================================================

local KeySystem = {}
KeySystem.__index = KeySystem

function KeySystem.new(keys, cfg)
    return setmetatable({
        keys = keys or {},
        cfg = cfg or { max = 5, window = 60 },
        attempts = {},
        session = nil,
    }, KeySystem)
end

function KeySystem:_trim(s) return (s or ""):gsub("^%s*(.-)%s*$", "%1") end

function KeySystem:_rateLimited()
    local now, keep = os.time(), {}
    for _, t in ipairs(self.attempts) do
        if now - t < self.cfg.window then table.insert(keep, t) end
    end
    self.attempts = keep
    return #self.attempts >= self.cfg.max
end

function KeySystem:_record() table.insert(self.attempts, os.time()) end

function KeySystem:validate(rawKey)
    local key = self:_trim(rawKey)
    if key == "" then
        return { valid = false, code = "EMPTY", reason = "Key is empty." }
    end

    -- BLACKLIST first
    local banned = Config.blacklist[key]
    if banned then
        return { valid = false, code = "BANNED", reason = banned.reason or "Key Banned" }
    end

    if self:_rateLimited() then
        return { valid = false, code = "RATE_LIMIT",
                 reason = "Too many attempts. Please wait and retry." }
    end
    self:_record()

    local fmt = Config.auth.keyFormat
    if fmt and not key:match(fmt) then
        return { valid = false, code = "FORMAT",
                 reason = "Invalid format. Expected: BEUS-XXXX-XXXX" }
    end

    local data = self.keys[key]
    if not data then
        return { valid = false, code = "NOT_FOUND", reason = "Key not recognized." }
    end

    if data.expires and os.time() > data.expires then
        return { valid = false, code = "EXPIRED", reason = "Key has expired." }
    end

    self.session = {
        key = key, tier = data.tier,
        expires = data.expires, validatedAt = os.time(),
    }
    if Config.auth.sessionCache then
        getgenv().__BEUS_HUB_SESSION = self.session
    end
    return { valid = true, tier = data.tier, expires = data.expires }
end

--=============================================================
-- [5] TERMINAL CONSOLE VERIFICATION
--=============================================================

local function showConsoleVerification(onComplete)
    for _, p in ipairs({ CoreGui, LocalPlayer:WaitForChild("PlayerGui") }) do
        local old = p:FindFirstChild("BEUS_Console")
        if old then old:Destroy() end
    end

    local gui = Instance.new("ScreenGui")
    gui.Name           = "BEUS_Console"
    gui.ResetOnSpawn   = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.IgnoreGuiInset = true
    gui.DisplayOrder   = 1000
    gui.Parent         = getGuiParent()

    local win = Instance.new("Frame")
    win.Size             = UDim2.new(0, 520, 0, 360)
    win.Position         = UDim2.new(0.5, -260, 0.5, -180)
    win.BackgroundColor3 = Config.theme.termBg
    win.BorderSizePixel  = 0
    win.Parent           = gui
    corner(12).Parent    = win

    local winStroke = stroke(Config.theme.border, 1)
    winStroke.Transparency = 0.3
    winStroke.Parent = win

    local tb = Instance.new("Frame")
    tb.Size             = UDim2.new(1, 0, 0, 34)
    tb.BackgroundColor3 = Config.theme.surface
    tb.BorderSizePixel  = 0
    tb.Parent           = win
    corner(12).Parent   = tb

    local tbFill = Instance.new("Frame")
    tbFill.Size             = UDim2.new(1, 0, 0, 12)
    tbFill.Position         = UDim2.new(0, 0, 1, -12)
    tbFill.BackgroundColor3 = Config.theme.surface
    tbFill.BorderSizePixel  = 0
    tbFill.Parent           = tb

    local function tl(color, x)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 11, 0, 11)
        b.Position = UDim2.new(0, x, 0.5, -5)
        b.BackgroundColor3 = color
        b.Text = ""
        b.BorderSizePixel = 0
        b.AutoButtonColor = false
        b.Parent = tb
        corner(6).Parent = b
    end
    tl(Color3.fromRGB(255, 95, 86),  14)
    tl(Color3.fromRGB(255, 189, 46), 32)
    tl(Color3.fromRGB(39, 201, 63),  50)

    makeLabel(tb, UDim2.new(0, 90, 1, 0), UDim2.new(0, 120, 0, 1),
        "Terminal",
        { size = 11, color = Config.theme.textSecondary })

    local body = Instance.new("Frame")
    body.Size = UDim2.new(1, -32, 1, -48)
    body.Position = UDim2.new(0, 16, 0, 42)
    body.BackgroundTransparency = 1
    body.Parent = win

    makeLabel(body, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 18),
        Config.brand.consoleTitle,
        { size = 13, font = Enum.Font.Code, color = Config.theme.termText,
          align = Enum.TextXAlignment.Left })
    makeLabel(body, UDim2.new(0, 0, 0, 20), UDim2.new(1, 0, 0, 14),
        Config.brand.consoleSubtitle,
        { size = 11, font = Enum.Font.Code, color = Config.theme.termMuted,
          align = Enum.TextXAlignment.Left })

    local div = Instance.new("Frame")
    div.Size = UDim2.new(1, 0, 0, 1)
    div.Position = UDim2.new(0, 0, 0, 40)
    div.BackgroundColor3 = Config.theme.border
    div.BackgroundTransparency = 0.5
    div.BorderSizePixel = 0
    div.Parent = body

    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 1, -48)
    holder.Position = UDim2.new(0, 0, 0, 46)
    holder.BackgroundTransparency = 1
    holder.Parent = body

    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 4)
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Parent = holder

    win.BackgroundTransparency = 1
    tb.BackgroundTransparency = 1
    tbFill.BackgroundTransparency = 1
    winStroke.Transparency = 1
    tween(win, { BackgroundTransparency = 0 }, 0.25):Play()
    tween(tb, { BackgroundTransparency = 0 }, 0.25):Play()
    tween(tbFill, { BackgroundTransparency = 0 }, 0.25):Play()
    tween(winStroke, { Transparency = 0.3 }, 0.25):Play()

    task.spawn(function()
        task.wait(0.3)
        for i, msg in ipairs(Config.consoleMessages) do
            local color = Config.theme.termText
            if msg.color == "green" then color = Config.theme.termGreen
            elseif msg.color == "muted" then color = Config.theme.termMuted
            elseif msg.color == "error" then color = Config.theme.error end

            local line = makeLabel(holder, UDim2.new(0, 0, 0, 16), UDim2.new(1, 0, 0, 16),
                "> " .. msg.text,
                { size = 12, font = Enum.Font.Code, color = color,
                  align = Enum.TextXAlignment.Left })
            line.LayoutOrder = i
            line.TextTransparency = 1
            tween(line, { TextTransparency = 0 }, 0.1):Play()
            task.wait(msg.delay)
        end

        task.wait(0.4)
        tween(win, { BackgroundTransparency = 1 }, 0.25):Play()
        tween(tb, { BackgroundTransparency = 1 }, 0.25):Play()
        tween(tbFill, { BackgroundTransparency = 1 }, 0.25):Play()
        tween(winStroke, { Transparency = 1 }, 0.25):Play()

        for _, d in ipairs(win:GetDescendants()) do
            if d:IsA("GuiObject") then
                if d:IsA("TextLabel") or d:IsA("TextButton") then
                    tween(d, { TextTransparency = 1 }, 0.25):Play()
                end
                if d:IsA("Frame") and d.BackgroundTransparency < 1 then
                    tween(d, { BackgroundTransparency = 1 }, 0.25):Play()
                end
            end
        end
        task.wait(0.3)
        gui:Destroy()
        if onComplete then onComplete() end
    end)
end

--=============================================================
-- [6] COMPACT LOADING UI
--=============================================================

local function showCompactLoading(onComplete)
    for _, p in ipairs({ CoreGui, LocalPlayer:WaitForChild("PlayerGui") }) do
        local old = p:FindFirstChild("BEUS_CompactLoading")
        if old then old:Destroy() end
    end

    local gui = Instance.new("ScreenGui")
    gui.Name           = "BEUS_CompactLoading"
    gui.ResetOnSpawn   = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.IgnoreGuiInset = true
    gui.DisplayOrder   = 1001
    gui.Parent         = getGuiParent()

    local win = Instance.new("Frame")
    win.Size             = UDim2.new(0, 220, 0, 56)
    win.Position         = UDim2.new(0.5, -110, 0.5, -28)
    win.BackgroundColor3 = Config.theme.background
    win.BorderSizePixel  = 0
    win.Parent           = gui
    corner(12).Parent    = win

    local st = stroke(Config.theme.border, 1)
    st.Transparency = 0.4
    st.Parent = win

    local spinner = Icons.spinner(24, Config.theme.accent)
    spinner.Position = UDim2.new(0, 16, 0.5, -12)
    spinner.Parent = win

    makeLabel(win, UDim2.new(0, 52, 0, 0), UDim2.new(1, -60, 1, 0),
        "Loading...",
        { size = 13, align = Enum.TextXAlignment.Left })

    win.BackgroundTransparency = 1
    st.Transparency = 1
    tween(win, { BackgroundTransparency = 0 }, 0.2):Play()
    tween(st, { Transparency = 0.4 }, 0.2):Play()

    task.delay(Config.compactLoadingDuration, function()
        tween(win, { BackgroundTransparency = 1 }, 0.2):Play()
        tween(st, { Transparency = 1 }, 0.2):Play()
        task.wait(0.25)
        gui:Destroy()
        if onComplete then onComplete() end
    end)
end

--=============================================================
-- [7] DEMO MODE BADGE (khi URL chưa cấu hình)
--=============================================================

local function showLoadedBadge(route)
    local gui = Instance.new("ScreenGui")
    gui.Name           = "BEUS_LoadedBadge"
    gui.ResetOnSpawn   = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.IgnoreGuiInset = true
    gui.DisplayOrder   = 1002
    gui.Parent         = getGuiParent()

    local win = Instance.new("Frame")
    win.Size             = UDim2.new(0, 300, 0, 72)
    win.Position         = UDim2.new(1, -320, 1, -92)
    win.BackgroundColor3 = Config.theme.background
    win.BorderSizePixel  = 0
    win.BackgroundTransparency = 1
    win.Parent           = gui
    corner(12).Parent    = win

    local st = stroke(Config.theme.success, 1)
    st.Transparency = 1
    st.Parent = win

    local checkIcon = Icons.check(30, Config.theme.success)
    checkIcon.Position = UDim2.new(0, 16, 0.5, -15)
    checkIcon.Parent = win

    makeLabel(win, UDim2.new(0, 60, 0, 14), UDim2.new(1, -76, 0, 20),
        Config.brand.name .. " Loaded",
        { size = 13, font = Enum.Font.GothamBold, align = Enum.TextXAlignment.Left })
    makeLabel(win, UDim2.new(0, 60, 0, 36), UDim2.new(1, -76, 0, 18),
        "Route: " .. route .. "  (Demo Mode)",
        { size = 11, color = Config.theme.textSecondary,
          align = Enum.TextXAlignment.Left })

    tween(win, { BackgroundTransparency = 0 }, 0.3):Play()
    tween(st, { Transparency = 0.5 }, 0.3):Play()

    task.delay(4.5, function()
        tween(win, { BackgroundTransparency = 1 }, 0.3):Play()
        tween(st, { Transparency = 1 }, 0.3):Play()
        task.wait(0.4)
        gui:Destroy()
    end)
end

--=============================================================
-- [8] SCREEN MANAGER
--=============================================================

local Screens = {}
Screens.__index = Screens

function Screens.new(container)
    return setmetatable({ container = container, list = {}, current = nil }, Screens)
end

function Screens:add(name, screen)
    screen.Name = name
    screen.Size = UDim2.fromScale(1, 1)
    screen.BackgroundTransparency = 1
    screen.Visible = false
    screen.Parent = self.container
    self.list[name] = screen
end

function Screens:show(name)
    if self.current == name then return end
    local old = self.current and self.list[self.current]
    local new = self.list[name]
    if not new then return end

    if old then
        tween(old, { BackgroundTransparency = 1 }, Config.anim.screenFade):Play()
        for _, d in ipairs(old:GetDescendants()) do
            if d:IsA("GuiObject") then
                if d.BackgroundTransparency < 1 then
                    tween(d, { BackgroundTransparency = 1 }, Config.anim.screenFade):Play()
                end
                if d:IsA("TextLabel") or d:IsA("TextBox") or d:IsA("TextButton") then
                    tween(d, { TextTransparency = 1 }, Config.anim.screenFade):Play()
                end
            end
        end
        task.delay(Config.anim.screenFade, function()
            if old then old.Visible = false end
        end)
    end

    self.current = name
    new.Visible = true
    for _, d in ipairs(new:GetDescendants()) do
        if d:IsA("GuiObject") then
            local isBg   = d.BackgroundTransparency < 1
            local isText = d:IsA("TextLabel") or d:IsA("TextBox") or d:IsA("TextButton")
            if isBg then d.BackgroundTransparency = 1 end
            if isText then d.TextTransparency = 1 end
            if isBg then tween(d, { BackgroundTransparency = 0 }, Config.anim.screenFade):Play() end
            if isText then tween(d, { TextTransparency = 0 }, Config.anim.screenFade):Play() end
        end
    end
end

--=============================================================
-- [9] NOTIFICATION TOASTS
--=============================================================

local function createNotifier(gui)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(0, 260, 0, 100)
    holder.Position = UDim2.new(1, -280, 1, -110)
    holder.BackgroundTransparency = 1
    holder.Parent = gui

    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 8)
    list.VerticalAlignment = Enum.VerticalAlignment.Bottom
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Parent = holder

    return function(msg, kind)
        local color = Config.theme.accent
        if kind == "success" then color = Config.theme.success
        elseif kind == "error" then color = Config.theme.error
        elseif kind == "warning" then color = Config.theme.warning end

        local t = Instance.new("Frame")
        t.Size = UDim2.new(1, 0, 0, 42)
        t.BackgroundColor3 = Config.theme.surface
        t.BackgroundTransparency = 1
        t.BorderSizePixel = 0
        t.Parent = holder
        corner(10).Parent = t

        local st = stroke(color, 1)
        st.Transparency = 1
        st.Parent = t

        local accent = Instance.new("Frame")
        accent.Size = UDim2.new(0, 3, 1, -12)
        accent.Position = UDim2.new(0, 0, 0, 6)
        accent.BackgroundColor3 = color
        accent.BorderSizePixel = 0
        accent.BackgroundTransparency = 1
        accent.Parent = t
        corner(2).Parent = accent

        local lbl = makeLabel(t, UDim2.new(0, 14, 0, 0), UDim2.new(1, -20, 1, 0),
            msg, { size = 11, align = Enum.TextXAlignment.Left, wrap = true })
        lbl.TextTransparency = 1

        tween(t, { BackgroundTransparency = 0 }, 0.2):Play()
        tween(st, { Transparency = 0.6 }, 0.2):Play()
        tween(accent, { BackgroundTransparency = 0 }, 0.2):Play()
        tween(lbl, { TextTransparency = 0 }, 0.2):Play()

        task.delay(2.4, function()
            tween(t, { BackgroundTransparency = 1 }, 0.25):Play()
            tween(st, { Transparency = 1 }, 0.25):Play()
            tween(accent, { BackgroundTransparency = 1 }, 0.25):Play()
            tween(lbl, { TextTransparency = 1 }, 0.25):Play()
            task.wait(0.3)
            t:Destroy()
        end)
    end
end

--=============================================================
-- [10] MAIN UI BUILDER (Welcome / Key Screens)
--=============================================================

local function buildMainUI(gameInfo, activeRoute)
    for _, p in ipairs({ CoreGui, LocalPlayer:WaitForChild("PlayerGui") }) do
        local old = p:FindFirstChild("BEUS_Hub_v2")
        if old then old:Destroy() end
    end

    local gui = Instance.new("ScreenGui")
    gui.Name           = "BEUS_Hub_v2"
    gui.ResetOnSpawn   = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.IgnoreGuiInset = true
    gui.DisplayOrder   = 999
    gui.Parent         = getGuiParent()

    local Win = Instance.new("Frame")
    Win.Size             = UDim2.new(0, 540, 0, 420)
    Win.Position         = UDim2.new(0.5, -270, 0.5, -210)
    Win.BackgroundColor3 = Config.theme.background
    Win.BorderSizePixel  = 0
    Win.Parent           = gui
    corner(14).Parent    = Win

    local wStroke = stroke(Config.theme.border, 1)
    wStroke.Transparency = 0.35
    wStroke.Parent = Win

    -- Title bar
    local TB = Instance.new("Frame")
    TB.Size             = UDim2.new(1, 0, 0, 44)
    TB.BackgroundColor3 = Config.theme.surface
    TB.BorderSizePixel  = 0
    TB.Parent           = Win
    corner(14).Parent   = TB

    local TBFill = Instance.new("Frame")
    TBFill.Size             = UDim2.new(1, 0, 0, 14)
    TBFill.Position         = UDim2.new(0, 0, 1, -14)
    TBFill.BackgroundColor3 = Config.theme.surface
    TBFill.BorderSizePixel  = 0
    TBFill.Parent           = TB

    local function light(color, x)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 12, 0, 12)
        b.Position = UDim2.new(0, x, 0.5, -6)
        b.BackgroundColor3 = color
        b.Text = ""
        b.BorderSizePixel = 0
        b.AutoButtonColor = false
        b.Parent = TB
        corner(6).Parent = b
        return b
    end
    local BtnClose = light(Color3.fromRGB(255, 95, 86), 16)
    local BtnMin   = light(Color3.fromRGB(255, 189, 46), 36)
    light(Color3.fromRGB(39, 201, 63), 56)

    local titleLbl = makeLabel(TB, UDim2.new(1, -110, 1, 0), UDim2.new(0, 90, 0, 1),
        Config.brand.name .. "  —  " .. Config.brand.version,
        { size = 12, color = Config.theme.textSecondary })

    -- Footer
    local Footer = Instance.new("Frame")
    Footer.Size             = UDim2.new(1, 0, 0, 30)
    Footer.Position         = UDim2.new(0, 0, 1, -30)
    Footer.BackgroundColor3 = Config.theme.surface
    Footer.BorderSizePixel  = 0
    Footer.Parent           = Win
    corner(14).Parent       = Footer

    local FootFill = Instance.new("Frame")
    FootFill.Size = UDim2.new(1, 0, 0, 14)
    FootFill.Position = UDim2.new(0, 0, 0, 0)
    FootFill.BackgroundColor3 = Config.theme.surface
    FootFill.BorderSizePixel = 0
    FootFill.Parent = Footer

    makeLabel(Footer, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0),
        "Developed by " .. Config.brand.developer .. "  •  " ..
        Config.brand.name .. " " .. Config.brand.version,
        { size = 10, color = Config.theme.textMuted, font = Enum.Font.Gotham })

    -- Content
    local Content = Instance.new("Frame")
    Content.Size = UDim2.new(1, -48, 1, -94)
    Content.Position = UDim2.new(0, 24, 0, 54)
    Content.BackgroundTransparency = 1
    Content.Parent = Win

    -- Dragging
    local dragging, dragStart, startPos = false, nil, nil
    local function startDrag(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = Win.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end
    TB.InputBegan:Connect(startDrag)
    titleLbl.InputBegan:Connect(startDrag)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local d = input.Position - dragStart
            Win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
                                     startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)

    BtnClose.MouseButton1Click:Connect(function() gui:Destroy() end)

    local minimized = false
    BtnMin.MouseButton1Click:Connect(function()
        minimized = not minimized
        if minimized then
            tween(Win, { Size = UDim2.new(0, 540, 0, 44) }, 0.22):Play()
            Content.Visible = false
            Footer.Visible = false
        else
            tween(Win, { Size = UDim2.new(0, 540, 0, 420) }, 0.22):Play()
            Content.Visible = true
            Footer.Visible = true
        end
    end)

    -- Fade in
    Win.BackgroundTransparency = 1
    TB.BackgroundTransparency = 1
    TBFill.BackgroundTransparency = 1
    Footer.BackgroundTransparency = 1
    FootFill.BackgroundTransparency = 1
    wStroke.Transparency = 1
    tween(Win, { BackgroundTransparency = 0 }, 0.3):Play()
    tween(TB, { BackgroundTransparency = 0 }, 0.3):Play()
    tween(TBFill, { BackgroundTransparency = 0 }, 0.3):Play()
    tween(Footer, { BackgroundTransparency = 0 }, 0.3):Play()
    tween(FootFill, { BackgroundTransparency = 0 }, 0.3):Play()
    tween(wStroke, { Transparency = 0.35 }, 0.3):Play()

    local screens = Screens.new(Content)
    local notify  = createNotifier(gui)

    -- === WELCOME SCREEN ===
    do
        local s = Instance.new("Frame")
        screens:add("welcome", s)

        local brand = Icons.brandMark(84, Config.theme.accent, Config.theme.background)
        brand.Position = UDim2.new(0.5, -42, 0, 6)
        brand.Parent = s

        makeLabel(s, UDim2.new(0, 0, 0, 104), UDim2.new(1, 0, 0, 28),
            Config.brand.name, { size = 24, font = Enum.Font.GothamBold })
        makeLabel(s, UDim2.new(0, 0, 0, 132), UDim2.new(1, 0, 0, 18),
            Config.brand.tagline, { size = 13, color = Config.theme.textSecondary })

        local pill = Instance.new("Frame")
        pill.Size = UDim2.new(0, 200, 0, 28)
        pill.Position = UDim2.new(0.5, -100, 0, 158)
        pill.BackgroundColor3 = Config.theme.surface
        pill.BorderSizePixel = 0
        pill.Parent = s
        corner(14).Parent = pill
        local pillSt = stroke(Config.theme.border, 1)
        pillSt.Transparency = 0.5
        pillSt.Parent = pill

        local dot = Instance.new("Frame")
        dot.Size = UDim2.new(0, 8, 0, 8)
        dot.Position = UDim2.new(0, 12, 0.5, -4)
        dot.BackgroundColor3 = Config.theme.success
        dot.BorderSizePixel = 0
        dot.Parent = pill
        corner(4).Parent = dot

        makeLabel(pill, UDim2.new(0, 26, 0, 0), UDim2.new(1, -30, 1, 0),
            "Ready  •  " .. gameInfo.server .. "  •  " .. activeRoute,
            { size = 11, color = Config.theme.textSecondary,
              align = Enum.TextXAlignment.Left })

        local startBtn = makeButton(s, UDim2.new(0.5, -100, 0, 204), UDim2.new(0, 200, 0, 46), {
            text = "Continue", font = Enum.Font.GothamBold, textSize = 14,
            bg = Config.theme.accent, bgHover = Config.theme.accentHover,
        })
        local arrow = Icons.arrowRight(16, Config.theme.textPrimary)
        arrow.Position = UDim2.new(1, -30, 0.5, -8)
        arrow.Parent = startBtn

        local discBtn = makeButton(s, UDim2.new(0.5, -100, 0, 258), UDim2.new(0, 200, 0, 40), {
            text = "Join Discord Server", textSize = 12,
            bg = Config.theme.discord, bgHover = Config.theme.discordHover,
        })

        makeLabel(s, UDim2.new(0, 0, 0, 304), UDim2.new(1, 0, 0, 16),
            "A valid key is required to continue.",
            { size = 11, color = Config.theme.textMuted })

        startBtn.MouseButton1Click:Connect(function() screens:show("key") end)
        discBtn.MouseButton1Click:Connect(function()
            copy(Config.links.discord)
            notify("Discord link copied to clipboard", "success")
        end)
    end

    -- === KEY SCREEN ===
    local keyInput
    do
        local s = Instance.new("Frame")
        screens:add("key", s)

        local keyIcon = Icons.key(52, Config.theme.accent, Config.theme.background)
        keyIcon.Position = UDim2.new(0.5, -26, 0, 0)
        keyIcon.Parent = s

        makeLabel(s, UDim2.new(0, 0, 0, 60), UDim2.new(1, 0, 0, 22),
            "Enter Your Key", { size = 17, font = Enum.Font.GothamBold })
        makeLabel(s, UDim2.new(0, 0, 0, 84), UDim2.new(1, 0, 0, 16),
            "Format: BEUS-XXXX-XXXX",
            { size = 11, color = Config.theme.textMuted })

        local inputWrap = Instance.new("Frame")
        inputWrap.Size = UDim2.new(1, 0, 0, 46)
        inputWrap.Position = UDim2.new(0, 0, 0, 112)
        inputWrap.BackgroundColor3 = Config.theme.surface
        inputWrap.BorderSizePixel = 0
        inputWrap.Parent = s
        corner(10).Parent = inputWrap
        local inputSt = stroke(Config.theme.border, 1)
        inputSt.Transparency = 0.4
        inputSt.Parent = inputWrap

        local input = Instance.new("TextBox")
        input.Size = UDim2.new(1, -32, 1, 0)
        input.Position = UDim2.new(0, 16, 0, 0)
        input.BackgroundTransparency = 1
        input.PlaceholderText = "Paste your key (try: BEUS-DEMO-0001)"
        input.PlaceholderColor3 = Config.theme.textMuted
        input.Text = ""
        input.TextColor3 = Config.theme.textPrimary
        input.Font = Enum.Font.GothamMedium
        input.TextSize = 14
        input.TextXAlignment = Enum.TextXAlignment.Left
        input.ClearTextOnFocus = false
        input.Parent = inputWrap
        keyInput = input

        local counter = makeLabel(s, UDim2.new(1, -80, 0, 162), UDim2.new(0, 80, 0, 14),
            "0 / 14", { size = 10, color = Config.theme.textMuted,
                        align = Enum.TextXAlignment.Right })

        local submitBtn = makeButton(s, UDim2.new(0, 0, 0, 184), UDim2.new(0.5, -6, 0, 46), {
            text = "Submit Key", font = Enum.Font.GothamBold, textSize = 13,
            bg = Config.theme.accent, bgHover = Config.theme.accentHover,
        })
        local getKeyBtn = makeButton(s, UDim2.new(0.5, 6, 0, 184), UDim2.new(0.5, -6, 0, 46), {
            text = "Get Key", font = Enum.Font.GothamBold, textSize = 13,
            bg = Config.theme.surface, bgHover = Config.theme.surfaceHover,
        })

        local backBtn = makeButton(s, UDim2.new(0, 0, 0, 240), UDim2.new(0.35, -6, 0, 38), {
            text = "Back", textColor = Config.theme.textSecondary, textSize = 12,
            bg = Config.theme.surface, bgHover = Config.theme.surfaceHover,
        })
        local discBtn = makeButton(s, UDim2.new(0.35, 6, 0, 240), UDim2.new(0.65, -6, 0, 38), {
            text = "Discord Server", textSize = 12,
            bg = Config.theme.discord, bgHover = Config.theme.discordHover,
        })

        local status = makeLabel(s, UDim2.new(0, 0, 0, 288), UDim2.new(1, 0, 0, 18),
            "", { size = 12, color = Config.theme.textMuted })

        makeLabel(s, UDim2.new(0, 0, 0, 308), UDim2.new(1, 0, 0, 16),
            "Demo keys: BEUS-DEMO-0001  •  BEUS-PREM-0002  •  BEUS-VIPX-0003",
            { size = 10, color = Config.theme.textMuted })

        input.Focused:Connect(function()
            tween(inputSt, { Color = Config.theme.accent, Transparency = 0 }, 0.15):Play()
        end)
        input.FocusLost:Connect(function()
            tween(inputSt, { Color = Config.theme.border, Transparency = 0.4 }, 0.15):Play()
        end)

        input:GetPropertyChangedSignal("Text"):Connect(function()
            local txt = input.Text or ""
            counter.Text = #txt .. " / 14"
            if txt == "" then counter.TextColor3 = Config.theme.textMuted
            elseif txt:match(Config.auth.keyFormat) then counter.TextColor3 = Config.theme.success
            else counter.TextColor3 = Config.theme.warning end
        end)

        local function shake(el)
            local base = el.Position
            for _ = 1, 3 do
                tween(el, { Position = base + UDim2.new(0, 8, 0, 0) }, 0.05):Play()
                task.wait(0.05)
                tween(el, { Position = base - UDim2.new(0, 8, 0, 0) }, 0.05):Play()
                task.wait(0.05)
            end
            tween(el, { Position = base }, 0.05):Play()
        end

        local keysys = KeySystem.new(Config.keys, Config.auth.rateLimit)

        local function doSubmit()
            local key = input.Text
            status.Text = "Validating key..."
            status.TextColor3 = Config.theme.textSecondary
            submitBtn.Text = "Validating..."
            task.wait(0.35)

            local res = keysys:validate(key)
            if res.valid then
                status.Text = "Key accepted. Loading " .. activeRoute .. "..."
                status.TextColor3 = Config.theme.success
                task.wait(0.5)
                gui:Destroy()
                -- Hand off to console verification chain
                showConsoleVerification(function()
                    showCompactLoading(function()
                        -- runScript is passed in from entry
                        if _G.__BEUS_RUN then _G.__BEUS_RUN(activeRoute) end
                    end)
                end)
            else
                local prefix = res.code == "BANNED" and "Key Banned: " or ""
                status.Text = prefix .. res.reason
                status.TextColor3 = Config.theme.error
                submitBtn.Text = "Submit Key"
                shake(inputWrap)
            end
        end

        submitBtn.MouseButton1Click:Connect(doSubmit)
        input.FocusLost:Connect(function(enter) if enter then doSubmit() end end)

        getKeyBtn.MouseButton1Click:Connect(function()
            copy(Config.links.getKey)
            status.Text = "Get-key link copied to clipboard"
            status.TextColor3 = Config.theme.accent
        end)
        discBtn.MouseButton1Click:Connect(function()
            copy(Config.links.discord)
            status.Text = "Discord link copied to clipboard"
            status.TextColor3 = Config.theme.discord
        end)
        backBtn.MouseButton1Click:Connect(function()
            screens:show("welcome")
        end)
    end

    -- Auto-focus when key screen appears
    local origShow = screens.show
    screens.show = function(self, name)
        origShow(self, name)
        if name == "key" and keyInput then
            task.wait(0.3)
            pcall(function() keyInput:CaptureFocus() end)
        end
    end

    screens:show("welcome")
    return gui
end

--=============================================================
-- [11] ENTRY POINT — FULL FLOW
--=============================================================

if not game:IsLoaded() then game.Loaded:Wait() end

-- ---------- Game check ----------
local gameInfo = Config.games[game.PlaceId]
if not gameInfo then
    LocalPlayer:Kick(string.format(
        "[%s]  GAME NOT SUPPORTED\n\n" ..
        "This hub only supports Blox Fruits (Sea 1 / 2 / 3).\n" ..
        "PlaceId: %s",
        Config.brand.name, tostring(game.PlaceId)))
    return
end

-- ---------- Route check ----------
local configRoute = getgenv().__BEUS_HUB_SCRIPT_ROUTE
local activeRoute
if configRoute and configRoute ~= "" then
    if not Config.routes[configRoute] then
        LocalPlayer:Kick(string.format(
            "[%s]  WRONG PATH\n\n" ..
            "Unknown route: %s\n" ..
            "Available: truev2, mainfree, pvp, aimbot, kaitun\n\n" ..
            'Fix: getgenv().__BEUS_HUB_SCRIPT_ROUTE = "mainfree"',
            Config.brand.name, tostring(configRoute)))
        return
    end
    activeRoute = configRoute
else
    activeRoute = Config.defaultRoute
end

-- ---------- Script runner (with demo fallback) ----------
local function isPlaceholder(url)
    return not url or url == "" or url:find("YOUR_USER") ~= nil
end

local function runScript(route)
    local url = Config.routes[route]
    if isPlaceholder(url) then
        -- Demo mode: hiển thị badge thành công, không cần URL thật
        print(string.format("[%s] Demo Mode | Route: %s (URL chưa cấu hình)",
            Config.brand.name, route))
        print(string.format("[%s] Chỉnh Config.routes.%s để load script thật",
            Config.brand.name, route))
        showLoadedBadge(route)
        return true
    end

    local ok, err = pcall(function()
        loadstring(game:HttpGet(url))()
    end)
    if not ok then
        LocalPlayer:Kick("[" .. Config.brand.name ..
            "] Script load failed: " .. tostring(err))
        return false
    end
    return true
end

_G.__BEUS_RUN = runScript

-- ---------- Full success chain ----------
local function runFullChain(route)
    showConsoleVerification(function()
        showCompactLoading(function()
            runScript(route)
        end)
    end)
end

-- ---------- Config path (key in getgenv) ----------
local configKey = getgenv().key or getgenv().Key or getgenv().__BEUS_HUB_KEY or ""

if configKey ~= "" then
    print("[" .. Config.brand.name .. "] Config key detected — validating...")
    local keysys = KeySystem.new(Config.keys, Config.auth.rateLimit)
    local res = keysys:validate(configKey)

    if res.valid then
        print("[" .. Config.brand.name .. "] Key valid | Tier: " .. res.tier)
        print("[" .. Config.brand.name .. "] Route: " .. activeRoute)
        runFullChain(activeRoute)
    else
        LocalPlayer:Kick(string.format(
            "[%s]  %s\n\n" ..
            "Code: %s\n" ..
            "Reason: %s\n\n" ..
            'Update config: getgenv().key = "BEUS-DEMO-0001"',
            Config.brand.name,
            res.code == "BANNED" and "KEY BANNED" or "KEY INVALID",
            res.code, res.reason))
    end
    return
end

-- ---------- UI path (no config key) ----------
print("[" .. Config.brand.name .. "] No config key — launching UI...")
buildMainUI(gameInfo, activeRoute)
