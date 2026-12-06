--[[
    WolfyGlassLite — replica tampilan WindUI glass template, tapi native Roblox.
    Tanpa loadstring / HttpGet WindUI (itu penyebab berat & crash di HP/executor lemah).
    Enteng karena: tanpa RenderStepped/Heartbeat loop, tanpa tween berlebihan,
    cuma 2 ScreenGui (window + floating toggle), Canvas pakai AutomaticCanvasSize.
    File ini library: loadstring file ini MENGEMBALIKAN api, tidak menampilkan apa pun.
    UI muncul setelah Wolfy:CreateWindow(cfg) dipanggil. Contoh lengkap di example.lua.
]]

local Players   = game:GetService("Players")
local CoreGui   = game:GetService("CoreGui")
local UserInput = game:GetService("UserInputService")

local IsMobile = UserInput.TouchEnabled and not UserInput.KeyboardEnabled and not UserInput.MouseEnabled

-- IDENTITY: ubah nama di sini saja, sisanya ikut CONFIG.
local CONFIG = {
    Title                  = "WOLFY",
    Author                 = "Game Name",
    Folder                 = "WolfyHub", -- tidak dipakai native UI, disimpan utk kompatibilitas rename
    Icon                   = "rbxassetid://130824958223452",
    Background             = "rbxassetid://127295801178451",
    BackgroundTransparency = 0.65,
    Version                = "v0.1",
    PremiumLabel           = "Premium",
    ToggleName             = "WolfyIconToggle",
    GuiName                = "WolfyGlassLite",
    SideBarWidth           = 165,
}

local C = {
    shade  = Color3.fromRGB(15, 15, 18),
    panel  = Color3.fromRGB(26, 26, 32),
    box    = Color3.fromRGB(29, 29, 36),
    active = Color3.fromRGB(52, 52, 62),
    pill   = Color3.fromRGB(45, 45, 52),
    track  = Color3.fromRGB(60, 60, 70),
    on     = Color3.fromRGB(235, 235, 240),
    text   = Color3.fromRGB(235, 235, 240),
    sub    = Color3.fromRGB(155, 155, 165),
    stroke = Color3.fromRGB(120, 120, 135),
}
local FB, FM, FR = Enum.Font.GothamBold, Enum.Font.GothamMedium, Enum.Font.Gotham

-- Icon tab: pakai "rbxassetid://..." utk gambar asli, atau nama di bawah ini.
local ICONS = { home = "⌂", settings = "⚙", star = "★", play = "▶", bolt = "⚡", user = "●", fish = "◉" }

-- Executor (cuma utk pill topbar, aman kalau executor tidak support)
local ExecutorName = "Unknown"
pcall(function()
    if identifyexecutor then
        local n = identifyexecutor()
        if n and n ~= "" then ExecutorName = tostring(n) end
    end
end)
if #ExecutorName > 20 then ExecutorName = ExecutorName:sub(1, 20) .. "…" end

-- ===== helpers mini (ini yang bikin code pendek, bukan copy-paste Instance.new) =====
local function new(cls, props, parent)
    local o = Instance.new(cls)
    if props then for k, v in pairs(props) do o[k] = v end end
    o.Parent = parent
    return o
end
local function corner(o, r)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r); c.Parent = o; return c
end
local function stroke(o, col, trans, thick)
    local s = Instance.new("UIStroke")
    s.Color = col or C.stroke; s.Transparency = trans or 0.5; s.Thickness = thick or 1; s.Parent = o; return s
end
local function padding(o, l, t, r, b)
    local p = Instance.new("UIPadding")
    p.PaddingLeft = UDim.new(0, l or 0); p.PaddingTop = UDim.new(0, t or 0)
    p.PaddingRight = UDim.new(0, r or 0); p.PaddingBottom = UDim.new(0, b or 0); p.Parent = o; return p
end
local function layout(o, dir, pad, halign)
    local l = Instance.new("UIListLayout")
    l.FillDirection = dir or Enum.FillDirection.Vertical
    l.Padding = UDim.new(0, pad or 0)
    l.SortOrder = Enum.SortOrder.LayoutOrder
    if halign then l.HorizontalAlignment = halign end
    l.Parent = o; return l
end
local function txt(parent, text, ts, font, color)
    return new("TextLabel", {
        BackgroundTransparency = 1, Text = text, TextSize = ts, Font = font,
        TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center, BorderSizePixel = 0, Parent = parent,
    })
end
local function drag(handle, target, onClick)
    local dragging, moved, dragStart, startPos = false, false, nil, nil
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging, moved, dragStart, startPos = true, false, input.Position, target.Position
        end
    end)
    UserInput.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - dragStart
            if d.Magnitude > 8 then moved = true end
            if moved then
                target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end
    end)
    UserInput.InputEnded:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            if not moved and onClick then onClick() end
        end
    end)
end

local searchable = {} -- utk search bar: {obj=element, title="..."}
local tabs = {}
local function selectTab(entry)
    for _, t in ipairs(tabs) do
        local act = t == entry
        t.btn.BackgroundTransparency = act and 0 or 1
        t.page.Visible = act
        t.title.TextColor3 = act and C.text or C.sub
        if t.iconLbl then t.iconLbl.TextColor3 = act and C.text or C.sub end
    end
end

-- ===== API =====
-- Cara pakai:
--   local Wolfy  = loadstring(game:HttpGet(URL))()
--   local Window = Wolfy:CreateWindow({ Title = "WOLFY", Author = "...", Icon = "rbxassetid://..." })
--   local Tab    = Window:Tab({ Title = "Main", Icon = "home" })
--   local Sec    = Tab:Section({ Title = "Features", Opened = true })
--   Sec:Toggle({ Title = "...", Callback = function(v) end })
-- 1 window per load; loadstring ulang file ini untuk membuat window baru (GUI lama dibersihkan).
local Wolfy = {}
local _created = nil

function Wolfy:CreateWindow(cfg)
    cfg = cfg or {}
    for k, v in pairs(cfg) do CONFIG[k] = v end
    if _created then return _created end
    searchable, tabs = {}, {}

    -- Parent: gethui() kalau ada, fallback CoreGui. Re-run script tidak numpuk GUI lama.
    local Parent
    do
        local ok, res = pcall(function() return gethui and gethui() end)
        Parent = (ok and res) or CoreGui
        for _, n in { CONFIG.GuiName, CONFIG.ToggleName } do
            local old = Parent:FindFirstChild(n)
            if old then old:Destroy() end
        end
    end

    -- ===== Window (glass persis template: bg image 0.65 + shade gelap tipis) =====
    local Gui = new("ScreenGui", { Name = CONFIG.GuiName, ResetOnSpawn = false, DisplayOrder = 998 }, Parent)

    local Win = new("Frame", {
        Size = CONFIG.Size or (IsMobile and UDim2.fromOffset(530, 340) or UDim2.fromOffset(620, 440)),
        Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true, Parent = Gui,
    })
    corner(Win, 12); stroke(Win, C.stroke, 0.45, 1)
    new("Frame", { Name = "Shade", Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.shade, BackgroundTransparency = 0.32, BorderSizePixel = 0, Parent = Win })
    new("ImageLabel", {
        Name = "Bg", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        Image = CONFIG.Background, ImageTransparency = CONFIG.BackgroundTransparency,
        ScaleType = Enum.ScaleType.Crop, Parent = Win,
    })

    -- Topbar
    local TopBar = new("Frame", { Name = "TopBar", Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, BorderSizePixel = 0, Parent = Win })
    new("ImageLabel", {
        Position = UDim2.fromOffset(12, 10), Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1,
        Image = CONFIG.Icon, ScaleType = Enum.ScaleType.Fit, Parent = TopBar,
    })
    local TitleLbl = txt(TopBar, CONFIG.Title, 18, FB, C.text)
    TitleLbl.Position = UDim2.fromOffset(48, 4); TitleLbl.Size = UDim2.new(1, -230, 0, 22); TitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    local AuthorLbl = txt(TopBar, CONFIG.Author, 11, FM, C.sub)
    AuthorLbl.Position = UDim2.fromOffset(48, 26); AuthorLbl.Size = UDim2.new(1, -230, 0, 16); AuthorLbl.TextTruncate = Enum.TextTruncate.AtEnd
    new("Frame", { Position = UDim2.new(0, 0, 0, 48), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.stroke, BackgroundTransparency = 0.65, BorderSizePixel = 0, Parent = Win })

    -- Pill badges (Radius 999, solid 45,45,52 — tanpa Gradient [0]= yang bikin tag gagal)
    local Pills = new("Frame", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -44, 0, 13),
        AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 22),
        BackgroundTransparency = 1, BorderSizePixel = 0, Parent = TopBar,
    })
    layout(Pills, Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Right)
    local pillOrder = 0
    local function pill(text)
        pillOrder += 1
        local f = new("Frame", {
            AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 22), LayoutOrder = pillOrder,
            BackgroundColor3 = C.pill, BackgroundTransparency = 0.1, BorderSizePixel = 0, Parent = Pills,
        })
        corner(f, 999); stroke(f, C.stroke, 0.55, 1); padding(f, 10, 0, 10, 0)
        layout(f, Enum.FillDirection.Horizontal, 0, Enum.HorizontalAlignment.Center)
        local l = txt(f, text, 11, FM, C.text)
        l.AutomaticSize = Enum.AutomaticSize.XY; l.Size = UDim2.fromScale(1, 1); l.TextXAlignment = Enum.TextXAlignment.Center
    end
    pill(CONFIG.PremiumLabel .. " | " .. CONFIG.Version)
    pill("Executor: " .. ExecutorName)

    local MinBtn = new("TextButton", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 10), Size = UDim2.fromOffset(28, 28),
        BackgroundColor3 = C.pill, BackgroundTransparency = 0.1, BorderSizePixel = 0, AutoButtonColor = false,
        Text = "–", Font = FB, TextSize = 16, TextColor3 = C.text, Parent = TopBar,
    })
    corner(MinBtn, 8)
    MinBtn.Activated:Connect(function() Win.Visible = false end)

    -- Body: sidebar | content
    local Body = new("Frame", { Position = UDim2.fromOffset(0, 49), Size = UDim2.new(1, 0, 1, -49), BackgroundTransparency = 1, BorderSizePixel = 0, Parent = Win })
    local SideBar = new("Frame", {
        Size = UDim2.new(0, CONFIG.SideBarWidth, 1, 0), BackgroundColor3 = C.panel,
        BackgroundTransparency = 0.25, BorderSizePixel = 0, Parent = Body,
    })
    padding(SideBar, 8, 8, 8, 8); layout(SideBar, Enum.FillDirection.Vertical, 8)

    local SearchBox = new("TextBox", {
        Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = Color3.fromRGB(34, 34, 42), BackgroundTransparency = 0.1,
        BorderSizePixel = 0, Font = FM, TextSize = 13, TextColor3 = C.text, PlaceholderColor3 = C.sub,
        Text = "", PlaceholderText = "Search...", ClearTextOnFocus = false, Parent = SideBar,
    })
    corner(SearchBox, 8); stroke(SearchBox, C.stroke, 0.55, 1); SearchBox.LayoutOrder = 1
    SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        local q = SearchBox.Text:lower()
        for _, e in ipairs(searchable) do
            e.obj.Visible = q == "" or e.title:find(q, 1, true) ~= nil
        end
    end)

    local TabScroll = new("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, -42), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, ScrollBarImageTransparency = 0.5, ScrollBarImageColor3 = C.sub,
        CanvasSize = UDim2.fromOffset(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = SideBar,
    })
    layout(TabScroll, Enum.FillDirection.Vertical, 4); TabScroll.LayoutOrder = 2

    local Content = new("Frame", {
        Position = UDim2.fromOffset(CONFIG.SideBarWidth + 1, 0), Size = UDim2.new(1, -(CONFIG.SideBarWidth + 1), 1, 0),
        BackgroundTransparency = 1, BorderSizePixel = 0, Parent = Body,
    })

    -- ===== Section + elemen =====
    local function createSection(inner, cfg)
        local order = 0
        local box = new("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
            BackgroundColor3 = C.box, BackgroundTransparency = 0.15, BorderSizePixel = 0, Parent = inner,
        })
        box.LayoutOrder = #inner:GetChildren() -- layout di inner mengurutkan dari LayoutOrder
        corner(box, 10); stroke(box, C.stroke, 0.6, 1); layout(box, Enum.FillDirection.Vertical, 0)

        local opened = cfg.Opened == true
        local header = new("TextButton", {
            Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1, BorderSizePixel = 0,
            AutoButtonColor = false, Text = "", Parent = box,
        })
        header.LayoutOrder = 1
        local hTitle = txt(header, cfg.Title or "Section", 14, FB, C.text)
        hTitle.Position = UDim2.fromOffset(12, 0); hTitle.Size = UDim2.new(1, -48, 1, 0); hTitle.TextTruncate = Enum.TextTruncate.AtEnd
        local chev = txt(header, opened and "–" or "+", 16, FB, C.sub)
        chev.AnchorPoint = Vector2.new(1, 0.5); chev.Position = UDim2.new(1, -12, 0.5, 0)
        chev.Size = UDim2.fromOffset(20, 38); chev.TextXAlignment = Enum.TextXAlignment.Center

        local body = new("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
            BackgroundTransparency = 1, BorderSizePixel = 0, Visible = opened, Parent = box,
        })
        body.LayoutOrder = 2; padding(body, 10, 2, 10, 10); layout(body, Enum.FillDirection.Vertical, 8)
        header.Activated:Connect(function()
            opened = not opened; body.Visible = opened; chev.Text = opened and "–" or "+"
        end)

        local function row(title)
            order += 1
            local r = new("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
                BackgroundTransparency = 1, BorderSizePixel = 0, Parent = body,
            })
            r.LayoutOrder = order
            layout(r, Enum.FillDirection.Horizontal, 8).VerticalAlignment = Enum.VerticalAlignment.Center
            if title then table.insert(searchable, { obj = r, title = title:lower() }) end
            return r
        end
        local function fire(cb, ...)
            if cb then pcall(cb, ...) end
        end

        local sec = {}
        function sec.Toggle(_, cfgE)
            local r = row(cfgE.Title)
            local l = txt(r, cfgE.Title or "", 14, FM, C.text)
            l.Size = UDim2.new(1, -54, 0, 32); l.TextTruncate = Enum.TextTruncate.AtEnd; l.LayoutOrder = 1
            local track = new("TextButton", {
                Size = UDim2.fromOffset(46, 24), BackgroundColor3 = C.track, BorderSizePixel = 0, LayoutOrder = 2,
                AutoButtonColor = false, Text = "", Parent = r,
            })
            corner(track, 999); stroke(track, C.stroke, 0.5, 1)
            local knob = new("Frame", {
                Size = UDim2.fromOffset(20, 20), Position = UDim2.new(0, 2, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = C.text, BorderSizePixel = 0, Parent = track,
            })
            corner(knob, 999)
            local state = cfgE.Default == true
            local function set(v, cb)
                state = v == true
                track.BackgroundColor3 = state and C.on or C.track
                knob.Position = state and UDim2.new(1, -22, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
                if cb then fire(cfgE.Callback, state) end
            end
            set(state, false)
            track.Activated:Connect(function() set(not state, true) end)
            return { Set = function(_, v) set(v, false) end, Get = function() return state end }
        end

        function sec.Button(_, cfgE)
            local b = new("TextButton", {
                AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 36),
                BackgroundColor3 = C.active, BackgroundTransparency = 0.1, BorderSizePixel = 0,
                AutoButtonColor = false, Font = FM, TextSize = 14, TextColor3 = C.text,
                Text = cfgE.Title or "Button", Parent = body,
            })
            order += 1; b.LayoutOrder = order; corner(b, 8); stroke(b, C.stroke, 0.55, 1)
            if cfgE.Title then table.insert(searchable, { obj = b, title = cfgE.Title:lower() }) end
            b.Activated:Connect(function() fire(cfgE.Callback) end)
            return b
        end

        function sec.Input(_, cfgE)
            local r = row(cfgE.Title)
            local l = txt(r, cfgE.Title or "", 14, FM, C.text)
            l.Size = UDim2.new(1, -148, 0, 32); l.TextTruncate = Enum.TextTruncate.AtEnd; l.LayoutOrder = 1
            local boxIn = new("TextBox", {
                Size = UDim2.fromOffset(140, 32), LayoutOrder = 2, BackgroundColor3 = Color3.fromRGB(34, 34, 42),
                BackgroundTransparency = 0.1, BorderSizePixel = 0, Font = FM, TextSize = 13,
                TextColor3 = C.text, PlaceholderColor3 = C.sub, Text = tostring(cfgE.Default or ""),
                PlaceholderText = cfgE.Placeholder or "Type...", ClearTextOnFocus = false, Parent = r,
            })
            corner(boxIn, 8); stroke(boxIn, C.stroke, 0.55, 1)
            boxIn.FocusLost:Connect(function(enter)
                if not enter then return end
                if cfgE.Numeric then
                    local n = tonumber(boxIn.Text)
                    if n then fire(cfgE.Callback, n) end
                else
                    fire(cfgE.Callback, boxIn.Text)
                end
            end)
            return { Set = function(_, v) boxIn.Text = tostring(v) end, Get = function() return boxIn.Text end }
        end

        function sec.Paragraph(_, cfgE)
            order += 1
            local f = new("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
                BackgroundTransparency = 1, BorderSizePixel = 0, Parent = body,
            })
            f.LayoutOrder = order; layout(f, Enum.FillDirection.Vertical, 2)
            local t = txt(f, cfgE.Title or "", 14, FB, C.text)
            t.AutomaticSize = Enum.AutomaticSize.Y; t.Size = UDim2.new(1, 0, 0, 0); t.TextWrapped = true; t.LayoutOrder = 1
            local d = txt(f, cfgE.Text or cfgE.Desc or "", 12, FR, C.sub)
            d.AutomaticSize = Enum.AutomaticSize.Y; d.Size = UDim2.new(1, 0, 0, 0); d.TextWrapped = true; d.LayoutOrder = 2
            if cfgE.Title then table.insert(searchable, { obj = f, title = cfgE.Title:lower() }) end
            return f
        end

        return sec
    end

    -- ===== Tab =====
    local UI = {}
    function UI.Tab(cfg)
        local btn = new("TextButton", {
            Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = C.active, BackgroundTransparency = 1,
            BorderSizePixel = 0, AutoButtonColor = false, Text = "", Parent = TabScroll,
        })
        btn.LayoutOrder = #tabs + 1; corner(btn, 8)
        local iconLbl, titleX = nil, 12
        if type(cfg.Icon) == "string" and cfg.Icon:sub(1, 13) == "rbxassetid://" then
            new("ImageLabel", {
                Position = UDim2.fromOffset(10, 9), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1,
                Image = cfg.Icon, ScaleType = Enum.ScaleType.Fit, Parent = btn,
            })
            titleX = 34
        else
            local glyph = ICONS[cfg.Icon] or (type(cfg.Icon) == "string" and #cfg.Icon <= 2 and cfg.Icon) or "•"
            iconLbl = txt(btn, glyph, 15, FB, C.sub)
            iconLbl.Position = UDim2.fromOffset(10, 0); iconLbl.Size = UDim2.fromOffset(20, 36)
            iconLbl.TextXAlignment = Enum.TextXAlignment.Center
            titleX = 36
        end
        local title = txt(btn, cfg.Title or "Tab", 14, FM, C.sub)
        title.Position = UDim2.fromOffset(titleX, 0); title.Size = UDim2.new(1, -(titleX + 8), 1, 0); title.TextTruncate = Enum.TextTruncate.AtEnd

        local page = new("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
            ScrollBarThickness = 3, ScrollBarImageTransparency = 0.5, ScrollBarImageColor3 = C.sub,
            CanvasSize = UDim2.fromOffset(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = Content,
        })
        local inner = new("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
            BackgroundTransparency = 1, BorderSizePixel = 0, Parent = page,
        })
        padding(inner, 12, 12, 12, 12); layout(inner, Enum.FillDirection.Vertical, 12)

        local entry = { btn = btn, page = page, title = title, iconLbl = iconLbl }
        table.insert(tabs, entry)
        btn.Activated:Connect(function() selectTab(entry) end)
        if #tabs == 1 then selectTab(entry) end

        return { Section = function(_, c) return createSection(inner, c) end }
    end

    drag(TopBar, Win)

    -- ===== Floating toggle 44x44 (drag = pindah, tap = buka/tutup) =====
    local ToggleGui = new("ScreenGui", {
        Name = CONFIG.ToggleName, ResetOnSpawn = false, DisplayOrder = 999, Parent = Parent,
    })
    local ToggleBtn = new("TextButton", {
        Name = "ToggleBtn", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 18, 0.45, 0),
        Size = UDim2.fromOffset(44, 44), BackgroundColor3 = Color3.fromRGB(16, 16, 20),
        BackgroundTransparency = 0.15, BorderSizePixel = 0, AutoButtonColor = false, Text = "", Parent = ToggleGui,
    })
    corner(ToggleBtn, 12); stroke(ToggleBtn, C.stroke, 0.35, 1.2)
    new("ImageLabel", {
        Name = "Icon", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.76, 0.76), BackgroundTransparency = 1, Image = CONFIG.Icon,
        ScaleType = Enum.ScaleType.Fit, Parent = ToggleBtn,
    })
    drag(ToggleBtn, ToggleBtn, function() Win.Visible = not Win.Visible end)

    local WindowObj = {
        Tab = UI.Tab,
        Toggle = function() Win.Visible = not Win.Visible end,
        Open = function() Win.Visible = true end,
        Close = function() Win.Visible = false end,
    }
    _created = WindowObj
    return WindowObj
end

return Wolfy
