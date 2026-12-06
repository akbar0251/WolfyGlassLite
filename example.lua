--[[
    Contoh pakai WolfyUI — jalankan file ini di executor.
    Pola loadstring pakai ?t=os.time() supaya tidak ketarik cache GitHub.
]]

local WolfyUI = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/akbar0251/WolfyUI/refs/heads/main/WOLFY?t=" .. tostring(os.time())
))()

local ExecutorName = (identifyexecutor and identifyexecutor()) or "Unknown"

local Window = WolfyUI:CreateWindow({
    Title                       = "WOLFY",
    Icon                        = "rbxassetid://130824958223452",
    Author                      = "Drag Drive Simulator",
    Transparent                 = true,
    Background                  = "rbxassetid://127295801178451",
    BackgroundImageTransparency = 0.65,
    SideBarWidth                = 165,
    HideSearchBar               = false,
})

Window:Tag({ Title = "Premium | v0.1", Color = Color3.fromRGB(45, 45, 52), Radius = 999 })
Window:Tag({ Title = "Executor: " .. tostring(ExecutorName), Color = Color3.fromRGB(45, 45, 52), Radius = 999 })

local MainTab = Window:Tab({ Title = "Main", Icon = "home" })
local PlayerTab = Window:Tab({ Title = "Player", Icon = "user" })

local FarmSec = MainTab:Section({ Title = "Auto Farm", Opened = true })

FarmSec:Toggle({
    Title = "Auto RideGO",
    Desc  = "Otomatis ambil dan selesaikan order penumpang",
    Value = false,
    Callback = function(v)
        WolfyUI:Notify({ Title = "Auto RideGO", Content = v and "Aktif" or "Nonaktif", Duration = 2 })
    end,
})

FarmSec:Dropdown({
    Title  = "Pilih Pekerjaan",
    Desc   = "Pilih rute duty yang dijalankan",
    Values = { "RideGO", "Courier", "Barista", "Office" },
    Value  = "RideGO",
    Callback = function(val)
        print("Job:", val)
    end,
})

FarmSec:Input({
    Title       = "Fly Height",
    Desc        = "Ketinggian terbang kendaraan (studs)",
    Placeholder = "15",
    Value       = "15",
    Numeric     = true,
    Callback = function(val)
        print("Height:", val)
    end,
})
