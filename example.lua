--[[
    Contoh pakai WolfyGlassLite — jalankan file ini di executor.
    Library-nya yang di-loadstring; file ini cuma nunjukin cara bikin window/tab/fitur.
]]

local Wolfy = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/akbar0251/WolfyGlassLite/main/WolfyGlassLite.lua"
))()

local Window = Wolfy:CreateWindow({
    Title    = "WOLFY",   -- ganti nama hub kamu di sini
    Author   = "Game Name",
    Icon     = "rbxassetid://130824958223452",
    Version  = "v0.1",
    -- Size = UDim2.fromOffset(620, 440), -- opsional, default ngikutin HP/desktop
    -- SideBarWidth = 165,                -- opsional, default 165
})

local MainTab = Window:Tab({ Title = "Main", Icon = "home" })
local Sec = MainTab:Section({ Title = "Features", Opened = true })

Sec:Toggle({
    Title = "Auto Farm (contoh)",
    Default = false,
    Callback = function(v) print("Toggle ->", v) end,
})
Sec:Button({
    Title = "Klik Saya",
    Callback = function() print("clicked") end,
})
Sec:Input({
    Title = "WalkSpeed",
    Placeholder = "16",
    Numeric = true,
    Callback = function(n) print("WalkSpeed ->", n) end,
})
Sec:Paragraph({
    Title = "Info",
    Text = "Copy pola di file ini ke script kamu, ganti callback-nya sama fitur aslimu.",
})

local SettingsTab = Window:Tab({ Title = "Settings", Icon = "settings" })
local SettingsSec = SettingsTab:Section({ Title = "Umum", Opened = true })
SettingsSec:Paragraph({
    Title = "Settings",
    Text = "Tab kedua contoh. Tambah tab lain pakai Window:Tab({ Title = ..., Icon = ... }).",
})
