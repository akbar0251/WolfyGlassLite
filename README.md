# WolfyUI

UI Roblox (Luau) bergaya **WOLFY glass / WindUI** — sidebar ramping + search bar, pill badge di topbar, window glass transparan, floating toggle — tapi **native Roblox murni, tanpa WindUI**.

Kenapa dibuat: WindUI di-load lewat `HttpGet` dan berat (ribuan instance + banyak tween), sering bikin crash terutama di HP / executor lemah. WolfyUI cuma satu file (`WOLFY`), tanpa loop per-frame.

## Cara pakai

File `WOLFY` adalah **library**: di-loadstring dia mengembalikan tabel API `WolfyUI`, belum menampilkan apa pun. UI muncul setelah `CreateWindow` dipanggil. Pakai `?t=os.time()` di URL supaya tidak ketarik cache GitHub:

```lua
local WolfyUI = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/akbar0251/WolfyUI/refs/heads/main/WOLFY?t=" .. tostring(os.time())
))()

local Window = WolfyUI:CreateWindow({
    Title                       = "WOLFY",   -- ganti nama hub kamu di sini
    Icon                        = "rbxassetid://130824958223452",
    Author                      = "Game Name",
    Transparent                 = true,
    Background                  = "rbxassetid://127295801178451",
    BackgroundImageTransparency = 0.65,
    SideBarWidth                = 165,
    HideSearchBar               = false,
})
```

Contoh lengkap yang bisa langsung dijalankan ada di [`example.lua`](example.lua).

## API

```lua
-- Pill di topbar (manual, sesuai WindUI)
Window:Tag({ Title = "Premium | v0.1", Color = Color3.fromRGB(45, 45, 52), Radius = 999 })
Window:Tag({ Title = "Executor: " .. ExecutorName, Color = Color3.fromRGB(45, 45, 52), Radius = 999 })

-- Tab & section
local MainTab = Window:Tab({ Title = "Main", Icon = "home" })
local Sec = MainTab:Section({ Title = "Auto Farm", Opened = true })

-- Elemen (Desc = teks kecil di bawah judul, Value = nilai awal)
Sec:Toggle({
    Title = "Auto RideGO", Desc = "Otomatis ambil order penumpang", Value = false,
    Callback = function(v) end,
})
Sec:Dropdown({
    Title = "Pilih Pekerjaan", Desc = "Pilih rute duty",
    Values = { "RideGO", "Courier", "Barista", "Office" }, Value = "RideGO",
    Callback = function(val) end,
})
Sec:Input({
    Title = "Fly Height", Desc = "Ketinggian terbang (studs)",
    Placeholder = "15", Value = "15", Numeric = true,
    Callback = function(val) end,
})
Sec:Button({ Title = "Klik", Callback = function() end })
Sec:Paragraph({ Title = "Info", Text = "Teks penjelasan" })

-- Notifikasi pojok kanan atas
WolfyUI:Notify({ Title = "Auto RideGO", Content = "Aktif", Duration = 2 })

-- Kontrol window dari code
Window:Toggle()  -- buka/tutup
Window:Open()
Window:Close()
```

Icon tab bisa glyph (`home`, `settings`, `star`, `play`, `bolt`, `user`, `fish`) atau gambar `rbxassetid://...`.

## Fitur UI

- Window glass transparan (background image `0.65`), bisa di-drag dari topbar, tombol minimize
- Pill topbar manual lewat `Window:Tag` (radius 999, warna bebas)
- Sidebar 165px dengan search bar yang memfilter elemen (`HideSearchBar` untuk menyembunyikan)
- Section collapsible (borderless, gaya WindUI)
- Elemen: Toggle, Dropdown, Button, Input teks/numerik, Paragraph — semua mendukung `Desc`
- Floating toggle 44×44: drag untuk pindah, tap untuk buka/tutup window
- Re-execute script tidak menumpuk GUI lama (GUI sebelumnya di-destroy dulu)
- Satu loadstring membuat satu window; loadstring ulang untuk reset

## Catatan

API dibuat mirip WindUI supaya script yang tadinya pakai WindUI gampang dipindah: cukup ganti URL loadstring-nya. Animasi/resize handle WindUI tidak direplikasi — UI sengaja dibuat seringan mungkin untuk HP dan executor lemah.

## Lisensi

MIT — bebas dipakai, dimodifikasi, dan dibagikan.
