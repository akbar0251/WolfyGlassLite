# WolfyGlassLite

UI Roblox (Luau) bergaya **WOLFY glass / WindUI** — sidebar ramping + search bar, pill badge di topbar, window glass transparan, dan floating toggle — tapi **native Roblox murni, tanpa WindUI**.

Kenapa dibuat: WindUI di-load lewat `HttpGet` dan berat (ribuan instance + banyak tween), sering bikin crash terutama di HP / executor lemah. WolfyGlassLite cuma satu file, tanpa loop per-frame, tanpa `loadstring` library eksternal.

## Cara pakai

File `WolfyGlassLite.lua` adalah **library**: di-loadstring dia mengembalikan tabel API, belum menampilkan apa pun. UI muncul setelah `CreateWindow` dipanggil:

```lua
local Wolfy = loadstring(game:HttpGet("https://raw.githubusercontent.com/akbar0251/WolfyGlassLite/main/WolfyGlassLite.lua"))()

local Window = Wolfy:CreateWindow({
    Title    = "WOLFY",   -- ganti nama hub kamu di sini
    Author   = "Game Name",
    Icon     = "rbxassetid://130824958223452",
    Version  = "v0.1",
})
```

Atau copy-paste seluruh isi `WolfyGlassLite.lua` ke script kamu dan pakai `Wolfy:CreateWindow(...)` yang sama. Contoh lengkap yang bisa langsung dijalankan ada di [`example.lua`](example.lua).

## Ganti identitas (nama kamu)

Cukup lewat tabel di `CreateWindow` di atas (`Title`, `Author`, `Icon`, `Version`, `PremiumLabel`, `ToggleName`, `SideBarWidth`, `Size`, `Background`, `BackgroundTransparency`) — sisanya di file ikut konfigurasi itu. Nilai defaultnya ada di tabel `CONFIG` paling atas file.

## Bikin tab & fitur

Lanjutan dari `CreateWindow` di atas:

```lua
local MainTab = Window:Tab({ Title = "Main", Icon = "home" })
local Sec = MainTab:Section({ Title = "Features", Opened = true })

Sec:Toggle({ Title = "Auto Farm", Default = false, Callback = function(v) end })
Sec:Button({ Title = "Klik", Callback = function() end })
Sec:Input({ Title = "WalkSpeed", Placeholder = "16", Numeric = true, Callback = function(n) end })
Sec:Paragraph({ Title = "Info", Text = "Teks penjelasan" })
```

Tab baru: `Window:Tab({ Title = "...", Icon = "home" })`. Window object juga punya `Toggle()` / `Open()` / `Close()`. Satu loadstring membuat satu window; loadstring ulang untuk reset (GUI lama dibersihkan otomatis). Icon tab bisa glyph (`home`, `settings`, `star`, `play`, `bolt`, `user`, `fish`) atau gambar `rbxassetid://...`.

## Fitur UI

- Window glass transparan (background image `0.65`), bisa di-drag dari topbar, tombol minimize
- Pill topbar: label premium/versi + nama executor (radius 999)
- Sidebar 165px dengan search bar yang memfilter elemen
- Section collapsible (borderless, gaya WindUI)
- Elemen: Toggle (dengan handle `Set`/`Get`), Button, Input teks/numerik, Paragraph
- Floating toggle 44×44: drag untuk pindah, tap untuk buka/tutup window
- Re-execute script tidak menumpuk GUI lama (GUI sebelumnya di-destroy dulu)

## Catatan

Belum ada Dropdown/Slider (pakai Input numerik untuk nilai yang presisi). UI sengaja dibuat seringan mungkin untuk HP dan executor lemah.

## Lisensi

MIT — bebas dipakai, dimodifikasi, dan dibagikan.
