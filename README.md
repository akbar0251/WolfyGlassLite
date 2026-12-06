# WolfyGlassLite

UI Roblox (Luau) bergaya **WOLFY glass / WindUI** — sidebar ramping + search bar, pill badge di topbar, window glass transparan, dan floating toggle — tapi **native Roblox murni, tanpa WindUI**.

Kenapa dibuat: WindUI di-load lewat `HttpGet` dan berat (ribuan instance + banyak tween), sering bikin crash terutama di HP / executor lemah. WolfyGlassLite cuma satu file, tanpa loop per-frame, tanpa `loadstring` library eksternal.

## Cara pakai

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/akbar0251/WolfyGlassLite/main/WolfyGlassLite.lua"))()
```

Atau copy-paste seluruh isi `WolfyGlassLite.lua` ke script kamu.

## Ganti identitas (nama kamu)

Semua identitas ada **sekali** di tabel `CONFIG` paling atas file — ubah di situ saja, sisanya ikut otomatis:

```lua
local CONFIG = {
    Title     = "WOLFY",   -- judul window
    Author    = "Game Name",
    Icon      = "rbxassetid://130824958223452",
    Version   = "v0.1",
    ToggleName = "WolfyIconToggle", -- nama GUI floating toggle
    SideBarWidth = 165,
}
```

## Bikin tab & fitur

Bagian `EXAMPLE` di bawah file tinggal dihapus/diganti fitur kamu:

```lua
local MainTab = UI.Tab({ Title = "Main", Icon = "home" })
local Sec = MainTab:Section({ Title = "Features", Opened = true })

Sec:Toggle({ Title = "Auto Farm", Default = false, Callback = function(v) end })
Sec:Button({ Title = "Klik", Callback = function() end })
Sec:Input({ Title = "WalkSpeed", Placeholder = "16", Numeric = true, Callback = function(n) end })
Sec:Paragraph({ Title = "Info", Text = "Teks penjelasan" })
```

Tab baru: `UI.Tab({ Title = "...", Icon = "home" })`. Icon tab bisa glyph (`home`, `settings`, `star`, `play`, `bolt`, `user`, `fish`) atau gambar `rbxassetid://...`.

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
