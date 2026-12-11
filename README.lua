--!nocheck
--[[ RIP X | ULTIMATE v4.4 (yeni surum: vehicle fly, hava durumu, foto tema, gelistirici sekmesi; v4.3: teshisli surum; fling bolumu DEGISTIRILMEDI) (onceki: v4.2 duzeltilmis surum: tanimsiz global'ler, sekme ici ZIndex, Ozel sekmesi; fling bolumu DEGISTIRILMEDI) ]]

local Players    = game:GetService("Players")
local UIS        = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Tween      = game:GetService("TweenService")
local Lighting   = game:GetService("Lighting")
local Stats      = game:GetService("Stats")
local Http       = game:GetService("HttpService")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")
local VERSION = "v4.4"

-- önceki çalıştırmayı temizle
if type(_G.RIPX_CLEANUP) == "function" then pcall(_G.RIPX_CLEANUP) end

---------------------------------------------------------------- İLERİ BİLDİRİMLER
local SHELL
local consolePush
local abortRoute, setVehNoCollide, bindAction, resetConfig
local applyTheme, applyScale
local BINDS, KB_HANDLERS, W_KB_RENDER = {}, {}, {}
local TOGGLE_RENDER = {}
local setFeature, emergency
local UIREF = {}
local T = { coords = {}, hist = {}, fpsH = {}, pingH = {}, memH = {}, flyVel = Vector3.zero,
    curSpeed = 0, fc = { yaw = 0, pitch = 0 }, frames = 0, lastWarn = 0, autoNext = 0, flingT0 = 0, timers = {} }
local vehicle, mainPart = nil, nil

---------------------------------------------------------------- 0. SABİTLER
local LIMITS = {
    flySpeed = {20, 600}, vehSpeed = {20, 600}, spinPower = {100, 2000},
    flingPower = {200, 3000}, flingDur = {0.2, 6}, flingOffset = {0, 25},
    clickDur = {0.2, 6}, dwell = {0.1, 5}, fov = {40, 120},
    uiScale = {0.7, 1.3}, uiAnim = {0, 0.6}, uiTransp = {0, 0.7},
    freecamSpeed = {10, 300}, jumpPower = {20, 300}, lowFpsLimit = {10, 60}, accHue = {0, 1},
    carFlingPower = {200, 3000},
    menuW = {280, 520}, menuH = {360, 700}, cornerPx = {0, 24}, btnH = {30, 60}, fontSize = {10, 20}, pad = {4, 24},
    walkSpeed = {8, 200}, smooth = {0, 0.5}, carYaw = {0, 270}, weatherInt = {0, 1}, tod = {0, 24},
    perfLevel = {1, 3}, fpsCap = {15, 360},
}
local THEMES = {
    klasik     = {BG=Color3.fromRGB(236,233,216), PANEL=Color3.fromRGB(255,255,255),
                  ACC=Color3.fromRGB(49,106,197), ORG=Color3.fromRGB(255,120,30),
                  W=Color3.fromRGB(0,0,0), G=Color3.fromRGB(113,111,100),
                  OK=Color3.fromRGB(24,150,70), INFO=Color3.fromRGB(0,70,170),
                  WARN=Color3.fromRGB(176,96,0), ONACC=Color3.fromRGB(255,255,255),
                  LINE=Color3.fromRGB(172,168,153)},
    varsayilan = {BG=Color3.fromRGB(15,15,18), PANEL=Color3.fromRGB(24,24,29),
                  ACC=Color3.fromRGB(210,35,45), ORG=Color3.fromRGB(255,120,30),
                  W=Color3.fromRGB(240,240,240), G=Color3.fromRGB(150,150,160),
                  OK=Color3.fromRGB(60,210,120), INFO=Color3.fromRGB(90,160,255),
                  WARN=Color3.fromRGB(240,190,60), ONACC=Color3.fromRGB(255,255,255),
                  LINE=Color3.fromRGB(60,60,70)},
    gece       = {BG=Color3.fromRGB(8,10,16), PANEL=Color3.fromRGB(16,20,32),
                  ACC=Color3.fromRGB(80,120,255), ORG=Color3.fromRGB(120,180,255),
                  W=Color3.fromRGB(220,230,255), G=Color3.fromRGB(120,140,175),
                  OK=Color3.fromRGB(70,200,170), INFO=Color3.fromRGB(120,170,255),
                  WARN=Color3.fromRGB(230,190,90), ONACC=Color3.fromRGB(255,255,255),
                  LINE=Color3.fromRGB(45,55,85)},
    kontrast   = {BG=Color3.fromRGB(0,0,0), PANEL=Color3.fromRGB(28,28,28),
                  ACC=Color3.fromRGB(255,225,0), ORG=Color3.fromRGB(255,255,255),
                  W=Color3.fromRGB(255,255,255), G=Color3.fromRGB(200,200,200),
                  OK=Color3.fromRGB(0,255,120), INFO=Color3.fromRGB(0,200,255),
                  WARN=Color3.fromRGB(255,180,0), ONACC=Color3.fromRGB(0,0,0),
                  LINE=Color3.fromRGB(255,255,255)},
    ozel       = {BG=Color3.fromRGB(18,18,24), PANEL=Color3.fromRGB(30,30,38),
                  ACC=Color3.fromRGB(80,120,255), ORG=Color3.fromRGB(255,160,60),
                  W=Color3.fromRGB(235,235,240), G=Color3.fromRGB(150,150,165),
                  OK=Color3.fromRGB(60,210,120), INFO=Color3.fromRGB(130,170,255),
                  WARN=Color3.fromRGB(240,190,60), ONACC=Color3.fromRGB(255,255,255),
                  LINE=Color3.fromRGB(70,70,85)},
}
for i = 1, 12 do
    local t = {}
    for k, v in pairs(THEMES.gece) do t[k] = v end
    local hue = ((i - 1) * 0.083) % 1
    t.BG = Color3.fromRGB(10, 10, 14); t.PANEL = Color3.fromRGB(22, 22, 30)
    t.ACC = Color3.fromHSV(hue, 0.65, 0.9); t.INFO = Color3.fromHSV(hue, 0.4, 1)
    THEMES["foto" .. i] = t
end
local COL = {}
for k, v in pairs(THEMES.klasik) do COL[k] = v end

local CONFIG_FILE = "RIPX_v44_config.json"
local CONFIG_VER  = 9
local MAX_TOASTS  = 5
local TRANSIENT   = { flingOn = true, freecam = true, carFlingOn = true, vfly = true }

local IS_TOUCH = UIS.TouchEnabled and not UIS.KeyboardEnabled
local SCALE = 0.86
local SAFE_TOP = 0

---------------------------------------------------------------- 1. DURUM
local S = {
    fly=false, flySpeed=110, noclip=false, spin=false, spinPower=800,
    infZoom=false, fullbright=false, fov=70, fovOn=false, crosshair=false,
    esp=false, espHl=true, espTag=false, espDist=false,
    fpsShow=false, pingShow=false, antiAfk=true,
    flingOn=false, clickFling=false, flingMode="vehicle", flingPower=900,
    flingDur=1.5, flingOffset=3, flingReturn=true, clickDur=1.5,
    vehSpeed=110, vehStab=false,
    vfly=false, vflyFollow=true, vflyStab=true, vflyCam=false, carYaw=0, smooth=0,
    walkOn=false, walkSpeed=32,
    uiScale=0.90, uiAnim=0.25, uiTransp=0, theme="klasik",
    menuW=340, menuH=480, cornerPx=12, btnH=42, fontSize=14, pad=12, scrollOn=true, animOn=true,
    soundOn=true, dwell=0.6,
    lang="tr", menuLock=false, miniMenu=false, perfMode=false, perfLevel=2, fpsCapOn=false, fpsCap=60,
    lowFpsWarn=true, lowFpsLimit=25,
    jumpOn=false, jumpPower=50, waypointShow=false, freecam=false, freecamSpeed=60,
    vehAlign=false, flingRamp=true, flingAuto=false,
    accHue=0.6, hudSpeed=false,
    carFlingOn=false, carFlingPower=900,
    weather="Açık", weatherInt=0.6, todOn=false, tod=14, wxSound="",
    devMode=true, autoSave=false, crashGuard=true, dnd=false, notifFilter="hepsi",
    cfTab="Ozel", cfKind="buton",
}
local DEFAULTS = {}
for k, v in pairs(S) do DEFAULTS[k] = v end

local FEATURE_KEY = { fly="fly", noclip="noclip", spin="spin", antiafk="antiAfk", esp="esp",
    fling="flingOn", freecam="freecam", perf="perfMode", carfling="carFlingOn", vfly="vfly" }

local DIRS = {f=false, b=false, l=false, r=false, u=false, d=false}
local JOY = Vector2.zero
local JOY_ACTIVE = false
local JOY_ID = nil
local CONNS = {}
local FEATURES = {}
local STATE_WATCHERS = {}
local CONTROL_RENDER = {}
local ERRORS = {}
local SCALED = {}
local THEMED = {}
local espCache = {}
local burstUntil = 0
local flingTarget = nil
local flingHome = nil
local origPlat = {}
local savedVel = {}
local ORIG_LIGHT = {
    Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, Brightness = Lighting.Brightness,
}

---------------------------------------------------------------- 2. YARDIMCILAR
local RNG = { inst = Random.new() }
function T.rf(a, b) return RNG.inst:NextNumber(a, b) end

function T.clampNum(v, lo, hi)
    v = tonumber(v)
    if not v then return nil end
    if v ~= v then return lo end
    return math.clamp(v, lo, hi)
end

function T.stamp()
    local ok, d = pcall(os.date, "%H:%M:%S")
    return ok and d or "--:--:--"
end

function T.flatDir(v)
    local f = Vector3.new(v.X, 0, v.Z)
    return f.Magnitude > 1e-3 and f.Unit or Vector3.zero
end

function T.isVec3(v) return typeof(v) == "Vector3" end
function T.cam() return workspace.CurrentCamera end

function T.hum()
    local c = LP.Character
    if not c or not c.Parent then return nil end
    local h = c:FindFirstChildOfClass("Humanoid")
    if not h or h.Health <= 0 then return nil end
    return h
end

function T.hrp()
    local h = T.hum()
    if not h then return nil end
    return LP.Character:FindFirstChild("HumanoidRootPart")
end

function T.alive() return T.hum() ~= nil and T.hrp() ~= nil end

function T.conn(fn)
    local ok, c = pcall(fn)
    if ok and c then table.insert(CONNS, c) end
    return ok and c or nil
end

function T.disconnectAll()
    for _, c in ipairs(CONNS) do pcall(function() c:Disconnect() end) end
    table.clear(CONNS)
end

-- kamera yönü: dik bakışta da geçerli, yukarı bakışta ters dönmez
function T.camForward(cf)
    local look = cf.LookVector
    local f = T.flatDir(look)
    if f.Magnitude > 0.2 then return f end
    local up = T.flatDir(cf.UpVector)
    if up.Magnitude == 0 then return Vector3.zero end
    return look.Y < 0 and up or -up
end

---------------------------------------------------------------- 3. HATA / LOG
local lastErr = { key = "", t = 0 }
function T.logErr(src, err)
    if T.crashNote then pcall(T.crashNote) end
    local key = tostring(src) .. tostring(err)
    if key == lastErr.key and os.clock() - lastErr.t < 2 then return end
    lastErr.key, lastErr.t = key, os.clock()
    local rec = { t = T.stamp(), src = tostring(src), msg = tostring(err) }
    table.insert(ERRORS, 1, rec)
    if #ERRORS > 100 then table.remove(ERRORS) end
    if type(consolePush) == "function" then pcall(consolePush, rec) end
    if T.updateDiag then pcall(T.updateDiag) end
end

function T.safe(src, fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then T.logErr(src, err) end
    return ok, err
end

T.DIAG = true
---------------------------------------------------------------- 4. DURUM DOĞRULAMA
function T.setState(key, value)
    local lim = LIMITS[key]
    if lim then
        local n = T.clampNum(value, lim[1], lim[2])
        if not n then return false end
        value = n
    elseif type(DEFAULTS[key]) == "boolean" then
        value = value and true or false
    elseif key == "theme" then
        if not THEMES[value] then value = "klasik" end
    elseif key == "flingMode" then
        if value ~= "vehicle" and value ~= "char" then value = "vehicle" end
    end
    S[key] = value
    local w = STATE_WATCHERS[key]
    if w then T.safe("watch:" .. key, w, value) end
    return true
end

function T.refreshControls()
    for _, r in pairs(TOGGLE_RENDER) do pcall(r) end
    for _, r in pairs(CONTROL_RENDER) do pcall(r) end
end

---------------------------------------------------------------- 5. ÖLÇEK / TEMA
local REPAINT = {}

function T.pruneList(list)
    local j = 0
    for i = 1, #list do
        local e = list[i]
        if e.o and e.o.Parent then j = j + 1; list[j] = e end
    end
    for i = #list, j + 1, -1 do list[i] = nil end
end

applyScale = function()
    SCALE = 1   -- boyutlandirma artik UIScale + tasarim degerleri ile yapilir
    T.pruneList(SCALED)
    local hk, fk, ck = S.btnH / 36, S.fontSize / 13, S.cornerPx / 12
    for _, e in ipairs(SCALED) do
        if e.kind == "size" then
            e.o.Size = UDim2.fromOffset(e.base.X, e.base.Y)
        elseif e.kind == "text" then
            e.o.TextSize = math.max(9, math.floor(e.base * fk + 0.5))
        elseif e.kind == "corner" then
            e.o.CornerRadius = UDim.new(0, math.floor(e.base * ck + 0.5))
        elseif e.kind == "height" then
            local sz = e.o.Size
            e.o.Size = UDim2.new(sz.X.Scale, sz.X.Offset, 0, math.floor(e.base * hk + 0.5))
        end
    end
    if SHELL and SHELL.MAIN then
        SHELL.MAIN.Size = UDim2.fromOffset(S.menuW, S.menuH)
        if SHELL.uiscale then SHELL.uiscale.Scale = S.uiScale end
        if SHELL.applyLook then SHELL.applyLook() end
    end
end

function T.regScale(o, base, kind)
    table.insert(SCALED, { o = o, base = base, kind = kind })
    return o
end

function T.refreshEnv()
    IS_TOUCH = UIS.TouchEnabled and not UIS.KeyboardEnabled
    SAFE_TOP = IS_TOUCH and 26 or 0
end

function T.customTheme()
    local h = S.accHue
    local t = THEMES.ozel
    t.ACC = Color3.fromHSV(h, 0.75, 0.85)
    t.INFO = Color3.fromHSV(h, 0.45, 1)
    t.ORG = Color3.fromHSV((h + 0.08) % 1, 0.8, 1)
end

applyTheme = function(name)
    name = name or S.theme
    if name == "ozel" then T.customTheme() end
    local t = THEMES[name] or THEMES.klasik
    for k, v in pairs(t) do COL[k] = v end
    T.pruneList(THEMED)
    for _, e in ipairs(THEMED) do
        pcall(function() e.o[e.prop] = COL[e.key] end)
    end
    T.pruneList(REPAINT)
    for _, e in ipairs(REPAINT) do pcall(e.fn) end
    if SHELL and SHELL.refreshTab then pcall(SHELL.refreshTab) end
end

function T.bindTheme(o, prop, key)
    table.insert(THEMED, { o = o, prop = prop, key = key })
    pcall(function() o[prop] = COL[key] end)
    return o
end

---------------------------------------------------------------- 6. GUI
local GUI = Instance.new("ScreenGui")
GUI.Name = "RIPX_ULTIMATE"
GUI.ResetOnSpawn = false
GUI.IgnoreGuiInset = false
GUI.DisplayOrder = 1000
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GUI.Parent = PG
local GUI_OK = true

---------------------------------------------------------------- 7. TOAST / DİL / BİLDİRİM GEÇMİŞİ
local EN = {
    -- sekmeler
    ["Ana"]="Main", ["Hareket"]="Movement", ["Rota"]="Route", ["Araç"]="Vehicle", ["Karakter"]="Character",
    ["Görsel"]="Visual", ["Performans"]="Performance", ["Sistem"]="System", ["Modül"]="Modules",
    ["Bildirim"]="Alerts", ["Ayarlar"]="Settings", ["Özel"]="Custom",
    -- başlıklar
    ["DURUM"]="STATUS", ["PROFİL"]="PROFILE", ["HIZLI"]="QUICK", ["HIZ"]="SPEED", ["HAREKET PROFİLİ"]="MOVE PROFILE",
    ["ZIPLAMA"]="JUMP", ["KAMERA"]="CAMERA", ["MOD"]="MODE", ["GÜÇ"]="POWER", ["HEDEF"]="TARGET", ["KONTROL"]="CONTROL",
    ["NOKTALAR"]="POINTS", ["ARAÇ"]="VEHICLE", ["ALARM"]="ALARM", ["BİLGİ"]="INFO", ["KOORDİNATLAR"]="COORDINATES",
    ["WAYPOINT"]="WAYPOINT", ["GEÇMİŞ"]="HISTORY", ["GÖRÜŞ"]="VIEW", ["GRAFİKLER"]="GRAPHS", ["BELLEK"]="MEMORY",
    ["BAĞLANTI"]="CONNECTION", ["KAYNAK"]="RESOURCES", ["PERFORMANS MODU"]="PERFORMANCE MODE", ["KONSOL"]="CONSOLE",
    ["KOMUT"]="COMMAND", ["ARAÇLAR"]="TOOLS", ["RAPOR"]="REPORT", ["MODÜLLER"]="MODULES", ["BİLDİRİMLER"]="NOTIFICATIONS",
    ["ARAYÜZ"]="INTERFACE", ["TEMA"]="THEME", ["SEKME DÜZENİ"]="TAB ORDER", ["TUŞLAR"]="KEYS", ["CONFIG"]="CONFIG",
    ["GÜVENLİK"]="SECURITY", ["TELEMETRİ"]="TELEMETRY", ["OYUN PROFİLİ"]="GAME PROFILE", ["ÖZEL"]="CUSTOM",
    -- etiketler / butonlar
    ["Hedef Seç (en yakın)"]="Pick Target (nearest)", ["ACİL DURDURMA"]="EMERGENCY STOP",
    ["Karakter hızı"]="Character speed", ["Araç hızı"]="Vehicle speed", ["Araç stabilizasyonu"]="Vehicle stabilizer",
    ["Araç yönü takip"]="Vehicle follows heading", ["Spin gücü"]="Spin power", ["Nokta bekleme"]="Point wait",
    ["Rota aktifken manuel hareket devre dışı kalır."]="Manual movement is disabled during a route.",
    ["Zıplama kontrolü"]="Jump control", ["Zıplama gücü"]="Jump power", ["Freecam hızı"]="Freecam speed",
    ["Freecam"]="Freecam", ["Hareket profili"]="Move profile", ["Profil"]="Profile",
    ["Otomatik profil"]="Auto profile", ["Bu oyun için kaydet"]="Save for this game",
    ["Profili uygula"]="Apply profile", ["Fling modu"]="Fling mode", ["Güç"]="Power", ["Süre"]="Duration",
    ["Sapma"]="Spread", ["Bitince geri dön"]="Return when done", ["Rampa (yumuşak başlangıç)"]="Ramp-up",
    ["Otomatik hedef değiştir"]="Auto-cycle target", ["Tıklayarak hedef seç"]="Click to pick target",
    ["Sürekli fling"]="Continuous fling", ["Fling Başlat"]="Start Fling", ["Fling Durdur"]="Stop Fling",
    ["Önceki Hedef"]="Previous Target", ["Sonraki Hedef"]="Next Target", ["En Yakın Hedef"]="Nearest Target",
    ["Hedefi Temizle"]="Clear Target", ["Düşük güç"]="Low power", ["Orta güç"]="Medium power", ["Yüksek güç"]="High power",
    ["Kayıtlı nokta: "]="Saved points: ", ["Mevcut Konumu Ekle"]="Add Current Position", ["Son Noktayı Sil"]="Delete Last Point",
    ["Listeyi Temizle"]="Clear List", ["Rotayı Başlat"]="Start Route", ["Döngülü Başlat"]="Start Looped",
    ["Rotayı Durdur"]="Stop Route", ["Koordinatları Rotaya Aktar"]="Copy Coordinates to Route",
    ["Aracı Buraya Getir"]="Bring Vehicle Here", ["Parça Listesini Yenile"]="Refresh Part List",
    ["Yakınlık alarmı"]="Proximity alarm", ["Ses"]="Volume", ["Yarıçap"]="Radius",
    ["Konumu Kaydet"]="Save Position", ["Son Konumu Sil"]="Delete Last Position", ["Tüm Konumları Sil"]="Clear Positions",
    ["Waypoint işaretleri"]="Waypoint markers", ["Hız göstergesi (ekran)"]="Speed meter (HUD)",
    ["Güvenli Yeniden Doğma"]="Safe Respawn", ["Geçmişi Yenile"]="Refresh History",
    ["Fullbright"]="Fullbright", ["Crosshair"]="Crosshair", ["InfZoom"]="InfZoom", ["FOV"]="FOV", ["ESP"]="ESP",
    ["Highlight"]="Highlight", ["İsim"]="Name", ["Mesafe"]="Distance", ["FPS"]="FPS", ["Ping"]="Ping",
    ["Performans modu"]="Performance mode", ["Düşük FPS uyarısı"]="Low FPS warning", ["Uyarı sınırı"]="Warning limit",
    ["Konsolu Temizle"]="Clear Console", ["Self-Test Çalıştır"]="Run Self-Test", ["Durum Denetimi"]="Health Check",
    ["Çakışma Denetimi"]="Conflict Check", ["Hata Raporu Oluştur"]="Build Error Report", ["Güncellemeyi Kontrol Et"]="Check for Update",
    ["Otomatik Temizlik"]="Auto Cleanup", ["Komut yaz (help)"]="Type command (help)",
    ["Rapor burada görünür (kopyalanamazsa elle seç)"]="Report appears here (select manually if copy fails)",
    ["Hepsini Kapat"]="Disable All", ["Modül Durumunu Yaz"]="Print Module Status", ["Bildirimleri Temizle"]="Clear Notifications",
    ["Ölçek"]="Scale", ["Saydamlık"]="Transparency", ["Animasyon süresi"]="Animation time", ["Köşe yuvarlaklığı"]="Corner radius",
    ["Özel tema rengi"]="Custom theme hue", ["Tema"]="Theme", ["Dil"]="Language", ["Menü kilidi"]="Menu lock",
    ["Mini menü"]="Mini menu", ["Otomatik Ölçek"]="Auto Scale", ["Sekmeyi Yukarı"]="Move Tab Up", ["Sekmeyi Aşağı"]="Move Tab Down",
    ["Kaydet"]="Save", ["Yükle"]="Load", ["Varsayılanlara Dön"]="Reset to Defaults",
    ["Fly"]="Fly", ["Noclip"]="Noclip", ["Spin"]="Spin", ["Anti-AFK"]="Anti-AFK", ["Fling"]="Fling",
    ["Acil Durdur"]="Emergency", ["Menü"]="Menu", ["Hedef Seç"]="Pick Target", ["Rotayı Başlat "]="Start Route ",
    ["Sürekli Fling"]="Loop Fling", ["Sonraki Hedef "]="Next Target ", ["Ses efektleri"]="Sound effects",
    ["Pil/ağ: yok"]="Net: n/a", ["Hedef: —"]="Target: —", ["Araç: —"]="Vehicle: —",
    ["Buraya kendi özelliğini ekle."]="Add your own feature here.",
    -- bildirimler
    ["Hedef bulunamadı"]="No target found", ["Karakter hazır değil"]="Character not ready", ["Fling: araç gerekli"]="Fling: vehicle required",
    ["Fling (hedefsiz)"]="Fling (no target)", ["Rota tamamlandı"]="Route finished", ["Konum yok"]="No position", ["Araç yok"]="No vehicle",
    ["Menü kilitli"]="Menu is locked", ["ACİL DURDURMA — tüm sistemler sıfırlandı"]="EMERGENCY STOP — everything reset",
    ["Varsayılanlara dönüldü"]="Reset to defaults", ["Config kaydedildi"]="Config saved", ["Kayıt hatası"]="Save error",
    ["Yüklenecek config yok"]="No config to load", ["Konuma dönüldü"]="Returned to position",
    ["Güvenli yeniden doğma..."]="Safe respawn...", ["Fly açık"]="Fly on", ["Fly kapalı"]="Fly off",
    ["Freecam açık"]="Freecam on", ["Freecam kapalı"]="Freecam off", ["Performans modu açık"]="Performance mode on",
    ["Performans modu kapalı"]="Performance mode off", ["Temizlik tamam"]="Cleanup done",
    ["Sorun bulunamadı"]="No problems found", ["Çakışma yok"]="No conflicts", ["Rapor panoya kopyalandı"]="Report copied",
    ["Rapor hazır (aşağıdan kopyala)"]="Report ready (copy from below)", ["Güncelleme adresi ayarlanmamış"]="Update URL not set",
    ["Sürüm güncel"]="Up to date", ["Konum kaydedildi"]="Position saved",
}

function T.L(s)
    if S.lang == "en" then return EN[s] or s end
    return s
end

local LANG_ITEMS = {}
function T.tx(o, src)
    o.Text = T.L(src)
    table.insert(LANG_ITEMS, { o = o, src = src })
    return o
end

function T.applyLang()
    T.pruneList(LANG_ITEMS)
    for _, e in ipairs(LANG_ITEMS) do e.o.Text = T.L(e.src) end
end

local NOTIFS = {}
local notifPush

local toastHolder
local liveToasts = {}

function T.ensureToastHolder()
    if toastHolder and toastHolder.Parent then return toastHolder end
    if not GUI or not GUI.Parent then return nil end
    toastHolder = Instance.new("Frame", GUI)
    toastHolder.Name = "Toasts"
    toastHolder.Size = UDim2.new(0, 250 * SCALE, 0, 0)
    toastHolder.Position = UDim2.new(1, -12, 0, 10 + SAFE_TOP)
    toastHolder.AnchorPoint = Vector2.new(1, 0)
    toastHolder.BackgroundTransparency = 1
    toastHolder.AutomaticSize = Enum.AutomaticSize.Y
    toastHolder.ZIndex = 900
    local l = Instance.new("UIListLayout", toastHolder)
    l.Padding = UDim.new(0, 5)
    l.SortOrder = Enum.SortOrder.LayoutOrder
    return toastHolder
end

local toastN = 0
function T.notify(msg, kind)
    kind = kind or "info"
    local text = T.L(tostring(msg))
    local rec = { t = T.stamp(), kind = kind, msg = text }
    table.insert(NOTIFS, 1, rec)
    if #NOTIFS > 100 then table.remove(NOTIFS) end
    if notifPush then pcall(notifPush, rec) end
    if S.dnd and kind ~= "err" then return end

    local holder = T.ensureToastHolder()
    if not holder then return end

    while #liveToasts >= MAX_TOASTS do
        local oldCard = table.remove(liveToasts, 1)
        if oldCard and oldCard.Parent then oldCard:Destroy() end
    end

    toastN = toastN + 1
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.BackgroundTransparency = S.uiTransp
    card.ZIndex = 901
    card.LayoutOrder = toastN
    card.BorderSizePixel = 0
    card.Parent = holder
    T.bindTheme(card, "BackgroundColor3", "PANEL")
    local c = Instance.new("UICorner", card); T.regScale(c, 6, "corner")
    local st = Instance.new("UIStroke", card)
    st.Thickness = 1; st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    T.bindTheme(st, "Color", "LINE")
    local pad = Instance.new("UIPadding", card)
    pad.PaddingTop = UDim.new(0, 8); pad.PaddingBottom = UDim.new(0, 8)
    pad.PaddingLeft = UDim.new(0, 12); pad.PaddingRight = UDim.new(0, 10)

    local colorKey = (kind == "err" and "ACC") or (kind == "ok" and "OK") or (kind == "warn" and "WARN") or "INFO"
    local bar = Instance.new("Frame", card)
    bar.Size = UDim2.new(0, 4, 1, 0)
    bar.ZIndex = 902
    bar.BorderSizePixel = 0
    T.bindTheme(bar, "BackgroundColor3", colorKey)

    local lb = Instance.new("TextLabel", card)
    lb.Size = UDim2.new(1, -6, 0, 0)
    lb.AutomaticSize = Enum.AutomaticSize.Y
    lb.Position = UDim2.new(0, 6, 0, 0)
    lb.BackgroundTransparency = 1
    lb.Text = text
    T.bindTheme(lb, "TextColor3", "W")
    lb.Font = Enum.Font.Arial
    lb.TextWrapped = true
    lb.TextXAlignment = Enum.TextXAlignment.Left
    lb.ZIndex = 902
    T.regScale(lb, 12, "text")

    table.insert(liveToasts, card)
    if S.soundOn then
        local snd = Instance.new("Sound", GUI)
        snd.SoundId = "rbxasset://sounds/electronicpingshort.wav"
        snd.Volume = kind == "err" and 0.4 or 0.15
        snd:Play()
        task.delay(1, function() if snd then snd:Destroy() end end)
    end
    task.delay(2.8, function()
        for i, x in ipairs(liveToasts) do
            if x == card then table.remove(liveToasts, i) break end
        end
        if card and card.Parent then card:Destroy() end
    end)
end

---------------------------------------------------------------- 8. SÜRÜKLEME
-- döndürdüğü fonksiyon: "az önce sürüklendi mi" (tıklamayı bastırmak için)
function T.makeDraggable(frame, handle)
    handle = handle or frame
    local dragging, startPos, startInput, moved = false, nil, nil, false
    T.conn(function() return handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; moved = false
            startPos = frame.Position
            startInput = i.Position
        end
    end) end)
    T.conn(function() return UIS.InputChanged:Connect(function(i)
        if not dragging then return end
        if i.UserInputType ~= Enum.UserInputType.MouseMovement
        and i.UserInputType ~= Enum.UserInputType.Touch then return end
        local d = i.Position - startInput
        if d.Magnitude > 6 then moved = true end
        if moved then
            frame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end) end)
    T.conn(function() return UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end) end)
    return function() return moved end
end

---------------------------------------------------------------- 9. WIDGET ALTYAPISI
local W = {}
local currentPage
local ORDER = setmetatable({}, { __mode = "k" })
local SEARCH = {}

function T.mk(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props or {}) do pcall(function() o[k] = v end) end
    parent = parent or currentPage
    if parent and parent == currentPage then
        ORDER[parent] = (ORDER[parent] or 0) + 1
        o.LayoutOrder = ORDER[parent]
    end
    o.Parent = parent
    return o
end

function T.reg(o, src)
    table.insert(SEARCH, { o = o, text = (tostring(src or "") .. " " .. (EN[src] or "")):lower() })
    return o
end

function T.locked(key)
    if S.menuLock and key ~= "menuLock" then
        T.notify("Menü kilitli", "warn")
        return true
    end
    return false
end

function T.stroke(o, key)
    local s = Instance.new("UIStroke")
    s.Thickness = 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = o
    T.bindTheme(s, "Color", key or "LINE")
    return s
end

-- klasik menü öğesi görünümü: beyaz zemin, üzerine gelince mavi vurgu + beyaz yazı
function T.hoverStyle(b)
    local hover, down = false, false
    local first = true
    local function paint()
        local on = hover or down
        local bg, fg = on and COL.ACC or COL.PANEL, on and COL.ONACC or COL.W
        if S.animOn and not first and b.Parent then
            Tween:Create(b, TweenInfo.new(0.12), { BackgroundColor3 = bg, TextColor3 = fg }):Play()
        else
            b.BackgroundColor3 = bg
            b.TextColor3 = fg
        end
        first = false
    end
    b.MouseEnter:Connect(function() hover = true; paint() end)
    b.MouseLeave:Connect(function() hover = false; down = false; paint() end)
    b.MouseButton1Down:Connect(function() down = true; paint() end)
    b.MouseButton1Up:Connect(function() down = false; paint() end)
    table.insert(REPAINT, { o = b, fn = paint })
    paint()
end

function T.row()
    local r = T.mk("Frame", { Size = UDim2.new(1, 0, 0, 34 * SCALE), BackgroundTransparency = 1 })
    T.regScale(r, 34, "height")
    return r
end

function W.header(text)
    local l = T.mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 22 * SCALE), BackgroundTransparency = 1,
        Font = Enum.Font.ArialBold, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Bottom,
    })
    T.tx(l, text)
    T.bindTheme(l, "TextColor3", "ACC")
    T.regScale(l, 12, "text")
    local line = Instance.new("Frame", l)
    line.Size = UDim2.new(1, 0, 0, 1)
    line.Position = UDim2.new(0, 0, 1, 0)
    line.AnchorPoint = Vector2.new(0, 1)
    line.BorderSizePixel = 0
    T.bindTheme(line, "BackgroundColor3", "LINE")
    return T.reg(l, text)
end

function W.label(text, colorKey)
    local l = T.mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 18), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, Font = Enum.Font.Arial,
        TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
    })
    T.tx(l, text)
    T.bindTheme(l, "TextColor3", colorKey or "G")
    T.regScale(l, 12, "text")
    return T.reg(l, text)
end

function W.button(text, onClick)
    local b = T.mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 36 * SCALE), AutoButtonColor = false,
        Font = Enum.Font.Arial, BorderSizePixel = 0,
    })
    T.tx(b, text)
    T.regScale(b, 12, "text"); T.regScale(b, 36, "height")
    T.regScale(Instance.new("UICorner", b), 8, "corner")
    T.stroke(b)
    T.hoverStyle(b)
    b.Activated:Connect(function() T.safe("btn:" .. tostring(text), onClick) end)
    return T.reg(b, text)
end

function W.toggle(key, label, onChange)
    local r = T.row()
    local lbl = T.mk("TextLabel", {
        Size = UDim2.new(1, -60, 1, 0), BackgroundTransparency = 1,
        Font = Enum.Font.Arial, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, r)
    T.tx(lbl, label)
    T.bindTheme(lbl, "TextColor3", "W")
    T.regScale(lbl, 13, "text")

    local track = T.mk("TextButton", {
        Size = UDim2.fromOffset(46 * SCALE, 22 * SCALE), AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0), AutoButtonColor = false, Text = "", BorderSizePixel = 0,
    }, r)
    T.regScale(track, Vector2.new(46, 22), "size")
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
    T.stroke(track)
    local knob = T.mk("Frame", {
        Size = UDim2.new(0.4, 0, 0.72, 0), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.24, 0, 0.5, 0), BorderSizePixel = 0,
    }, track)
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local function render()
        local on = S[key] and true or false
        track.BackgroundColor3 = on and COL.OK or COL.PANEL
        knob.BackgroundColor3 = on and COL.ONACC or COL.G
        Tween:Create(knob, TweenInfo.new(S.uiAnim, Enum.EasingStyle.Quad), {
            Position = UDim2.new(on and 0.76 or 0.24, 0, 0.5, 0),
        }):Play()
    end
    local prevRender = TOGGLE_RENDER[key]
    TOGGLE_RENDER[key] = function() if prevRender then pcall(prevRender) end render() end
    table.insert(REPAINT, { o = track, fn = render })
    track.Activated:Connect(function()
        if T.locked(key) then return end
        T.undoState(key, S[key])
        T.setState(key, not S[key])
        if onChange then T.safe("toggle:" .. key, onChange, S[key]) end
        render()
    end)
    render()
    return T.reg(r, label)
end

function W.slider(key, label, step, onChange)
    local lim = LIMITS[key] or { 0, 100 }
    local box = T.mk("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1 })
    local lbl = T.mk("TextLabel", {
        Size = UDim2.new(1, -64, 0, 20), BackgroundTransparency = 1,
        Font = Enum.Font.Arial, TextXAlignment = Enum.TextXAlignment.Left,
    }, box)
    T.bindTheme(lbl, "TextColor3", "W")
    T.regScale(lbl, 12, "text")

    local bar = T.mk("Frame", { Size = UDim2.new(1, 0, 0, 8), Position = UDim2.new(0, 0, 0, 30), BorderSizePixel = 0 }, box)
    T.bindTheme(bar, "BackgroundColor3", "PANEL")
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
    T.stroke(bar)
    local fill = T.mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0 }, bar)
    T.bindTheme(fill, "BackgroundColor3", "ACC")
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local function paint()
        local a = (S[key] - lim[1]) / math.max(1e-6, lim[2] - lim[1])
        fill.Size = UDim2.new(math.clamp(a, 0, 1), 0, 1, 0)
        lbl.Text = string.format("%s: %s", T.L(label), tostring(S[key]))
    end
    local prevPaint = CONTROL_RENDER[key]
    CONTROL_RENDER[key] = function() if prevPaint then pcall(prevPaint) end paint() end

    local function apply(v)
        if T.locked(key) then return end
        if step then v = math.floor(v / step + 0.5) * step end
        v = math.floor(v * 1000 + 0.5) / 1000
        T.undoState(key, S[key])
        T.setState(key, v)
        paint()
        if onChange then T.safe("slider:" .. key, onChange, S[key]) end
    end

    local drag = false
    local function fromX(x)
        local w = math.max(1, bar.AbsoluteSize.X)
        local a = math.clamp((x - bar.AbsolutePosition.X) / w, 0, 1)
        apply(lim[1] + (lim[2] - lim[1]) * a)
    end

    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag = true; fromX(i.Position.X)
        end
    end)
    T.conn(function() return UIS.InputChanged:Connect(function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            fromX(i.Position.X)
        end
    end) end)
    T.conn(function() return UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
    end) end)

    local function small(txt, x)
        local b = T.mk("TextButton", {
            Size = UDim2.fromOffset(28, 22), AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, x, 0, 0), AutoButtonColor = false,
            Text = txt, Font = Enum.Font.ArialBold, TextSize = 14, BorderSizePixel = 0,
        }, box)
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
        T.stroke(b)
        T.hoverStyle(b)
        return b
    end
    small("-", -32).Activated:Connect(function() apply(S[key] - (step or 1)) end)
    small("+", 0).Activated:Connect(function() apply(S[key] + (step or 1)) end)

    paint()
    return T.reg(box, label)
end

function T.sideButton(r, w, h)
    local b = T.mk("TextButton", {
        Size = UDim2.fromOffset(w * SCALE, h * SCALE), AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0), AutoButtonColor = false,
        Font = Enum.Font.Arial, Text = "", BorderSizePixel = 0,
    }, r)
    T.regScale(b, 12, "text"); T.regScale(b, Vector2.new(w, h), "size")
    T.regScale(Instance.new("UICorner", b), 8, "corner")
    T.stroke(b)
    T.hoverStyle(b)
    return b
end

function W.keybind(action, label)
    local r = T.row()
    local lbl = T.mk("TextLabel", {
        Size = UDim2.new(1, -140, 1, 0), BackgroundTransparency = 1,
        Font = Enum.Font.Arial, TextXAlignment = Enum.TextXAlignment.Left,
    }, r)
    T.tx(lbl, label)
    T.bindTheme(lbl, "TextColor3", "W"); T.regScale(lbl, 13, "text")
    local btn = T.sideButton(r, 100, 26)
    local function render()
        btn.Text = BINDS[action] and BINDS[action].Name or "YOK"
    end
    W_KB_RENDER[action] = render
    btn.Activated:Connect(function()
        if T.locked("keybind") then return end
        btn.Text = "..."
        W.capturing = true
        local capture
        capture = UIS.InputBegan:Connect(function(i)
            if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
            capture:Disconnect()
            task.defer(function() W.capturing = false end)
            if i.KeyCode ~= Enum.KeyCode.Escape then bindAction(action, i.KeyCode) end
            render()
        end)
    end)
    render()
    return T.reg(r, label)
end

function W.select(key, label, options, onChange)
    local r = T.row()
    local lbl = T.mk("TextLabel", {
        Size = UDim2.new(1, -140, 1, 0), BackgroundTransparency = 1,
        Font = Enum.Font.Arial, TextXAlignment = Enum.TextXAlignment.Left,
    }, r)
    T.tx(lbl, label)
    T.bindTheme(lbl, "TextColor3", "W"); T.regScale(lbl, 13, "text")
    local btn = T.sideButton(r, 100, 26)
    local function render() btn.Text = T.L(tostring(S[key])) end
    local prevR = CONTROL_RENDER[key]
    CONTROL_RENDER[key] = function() if prevR then pcall(prevR) end render() end
    btn.Activated:Connect(function()
        if T.locked(key) then return end
        local idx = 1
        for i, o in ipairs(options) do if o == S[key] then idx = i break end end
        local nxt = options[idx % #options + 1]
        T.undoState(key, S[key])
        T.setState(key, nxt)
        render()
        if onChange then T.safe("select:" .. key, onChange, S[key]) end
    end)
    render()
    return T.reg(r, label)
end

function W.input(placeholder, onSubmit, height)
    local box = T.mk("TextBox", {
        Size = UDim2.new(1, 0, 0, height or 30), Font = Enum.Font.Code, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
        ClearTextOnFocus = false, TextWrapped = true, BorderSizePixel = 0, Text = "",
        MultiLine = (height or 30) > 40,
    })
    box.PlaceholderText = T.L(placeholder)
    T.bindTheme(box, "BackgroundColor3", "PANEL")
    T.bindTheme(box, "TextColor3", "W")
    T.bindTheme(box, "PlaceholderColor3", "G")
    T.stroke(box)
    Instance.new("UIPadding", box).PaddingLeft = UDim.new(0, 6)
    if onSubmit then
        box.FocusLost:Connect(function(enter)
            if enter then T.safe("input", onSubmit, box.Text) end
        end)
    end
    T.attachOSK(box, (height or 30) > 40, onSubmit)
    return T.reg(box, placeholder)
end

local lineN = 0
function W.area(height)
    local list = T.mk("ScrollingFrame", {
        Size = UDim2.new(1, 0, 0, height or 160), BorderSizePixel = 0,
        ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
    })
    T.bindTheme(list, "BackgroundColor3", "PANEL")
    T.stroke(list)
    local l = Instance.new("UIListLayout", list)
    l.Padding = UDim.new(0, 2); l.SortOrder = Enum.SortOrder.LayoutOrder
    Instance.new("UIPadding", list).PaddingLeft = UDim.new(0, 5)
    return T.reg(list, "")
end

function W.addLine(list, text, colorKey, onClick, order)
    lineN = lineN + 1
    local b = Instance.new(onClick and "TextButton" or "TextLabel")
    b.Size = UDim2.new(1, -8, 0, 0)
    b.AutomaticSize = Enum.AutomaticSize.Y
    b.BackgroundTransparency = 1
    b.Font = Enum.Font.Arial
    b.TextSize = 12
    b.TextWrapped = true
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.LayoutOrder = order or lineN
    b.Text = text
    if onClick then
        b.AutoButtonColor = false
        b.Activated:Connect(function() T.safe("line", onClick) end)
    end
    b.Parent = list
    T.bindTheme(b, "TextColor3", colorKey or "W")
    return b
end

function W.graph(label, colorKey)
    local box = T.mk("Frame", { Size = UDim2.new(1, 0, 0, 88), BackgroundTransparency = 1 })
    local lbl = T.mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Font = Enum.Font.Arial,
        TextXAlignment = Enum.TextXAlignment.Left, TextSize = 12,
    }, box)
    T.bindTheme(lbl, "TextColor3", "W")
    local plot = T.mk("Frame", { Size = UDim2.new(1, 0, 0, 62), Position = UDim2.new(0, 0, 0, 22), BorderSizePixel = 0 }, box)
    T.bindTheme(plot, "BackgroundColor3", "PANEL")
    T.stroke(plot)
    local bars = {}
    for i = 1, 60 do
        local b = Instance.new("Frame")
        b.BorderSizePixel = 0
        b.AnchorPoint = Vector2.new(0, 1)
        b.Position = UDim2.new((i - 1) / 60, 0, 1, 0)
        b.Size = UDim2.new(1 / 60, -1, 0, 0)
        b.Parent = plot
        T.bindTheme(b, "BackgroundColor3", colorKey)
        bars[i] = b
    end
    local g = {}
    function g.set(arr, maxv, text)
        lbl.Text = T.L(label) .. ": " .. tostring(text)
        local n = #arr
        for i = 1, 60 do
            local v = arr[n - 60 + i]
            bars[i].Size = UDim2.new(1 / 60, -1, v and math.clamp(v / maxv, 0, 1) or 0, 0)
        end
    end
    T.reg(box, label)
    return g
end

---------------------------------------------------------------- 10. KABUK / SEKMELER
local PAGES = {}

function T.updateDiag()
    local d = UIREF.diag
    if not (d and d.Parent) then return end
    local vis, vname
    for n, p in pairs(PAGES) do if p.Visible then vis, vname = p, n break end end
    local zb = (GUI and GUI.ZIndexBehavior and GUI.ZIndexBehavior.Name) or "?"
    local line
    if vis then
        local shown, total = 0, 0
        for _, c in ipairs(vis:GetChildren()) do
            if c:IsA("GuiObject") then
                total = total + 1
                if c.Visible then shown = shown + 1 end
            end
        end
        local cont = vis.Parent
        line = string.format("%s: %d/%d oge | sayfa %.0fx%.0f | alan %.0fx%.0f | Z:%s | hata:%d",
            tostring(vname), shown, total, vis.AbsoluteSize.X, vis.AbsoluteSize.Y,
            cont and cont.AbsoluteSize.X or 0, cont and cont.AbsoluteSize.Y or 0, zb, #ERRORS)
    else
        line = "sayfa secili degil | Z:" .. zb .. " | hata:" .. #ERRORS
    end
    local e = ERRORS[1]
    d.Text = line .. (e and ("\n! " .. e.src .. ": " .. string.sub(e.msg, 1, 110)) or "")
end

-- dönen yin-yang
function T.disc(parent, size, cx, cy, color)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(size, 0, size, 0)
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.Position = UDim2.new(cx, 0, cy, 0)
    f.BackgroundColor3 = color
    f.BorderSizePixel = 0
    f.Parent = parent
    Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
    return f
end

function T.buildYinYang(parent)
    local WHITE, BLACK = Color3.fromRGB(245, 245, 245), Color3.fromRGB(20, 20, 20)
    -- gri boyalı zemin
    local back = T.disc(parent, 1, 0.5, 0.5, Color3.fromRGB(150, 150, 150))
    local bs = Instance.new("UIStroke", back)
    bs.Thickness = 2; bs.Color = Color3.fromRGB(95, 95, 95)
    local spin = Instance.new("Frame")
    spin.Size = UDim2.new(0.86, 0, 0.86, 0)
    spin.AnchorPoint = Vector2.new(0.5, 0.5)
    spin.Position = UDim2.new(0.5, 0, 0.5, 0)
    spin.BackgroundTransparency = 1
    spin.Parent = back
    local base = T.disc(spin, 1, 0.5, 0.5, WHITE)
    local g = Instance.new("UIGradient", base)
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, WHITE), ColorSequenceKeypoint.new(0.5, WHITE),
        ColorSequenceKeypoint.new(0.501, BLACK), ColorSequenceKeypoint.new(1, BLACK),
    })
    local rim = Instance.new("UIStroke", base)
    rim.Thickness = 1.5; rim.Color = BLACK
    T.disc(spin, 0.5, 0.5, 0.25, WHITE)
    T.disc(spin, 0.5, 0.5, 0.75, BLACK)
    T.disc(spin, 0.14, 0.5, 0.25, BLACK)
    T.disc(spin, 0.14, 0.5, 0.75, WHITE)
    return spin
end

function T.buildMini()
    local f = T.mk("Frame", {
        Size = UDim2.fromOffset(124, 0), AutomaticSize = Enum.AutomaticSize.Y,
        Position = UDim2.new(1, -140, 0.5, 0), Visible = false, ZIndex = 650, BorderSizePixel = 0,
    }, GUI)
    T.bindTheme(f, "BackgroundColor3", "BG")
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 6)
    T.stroke(f)
    local ll = Instance.new("UIListLayout", f)
    ll.Padding = UDim.new(0, 3); ll.SortOrder = Enum.SortOrder.LayoutOrder
    local pd = Instance.new("UIPadding", f)
    pd.PaddingTop = UDim.new(0, 4); pd.PaddingBottom = UDim.new(0, 4)
    pd.PaddingLeft = UDim.new(0, 4); pd.PaddingRight = UDim.new(0, 4)

    local handle = Instance.new("TextLabel")
    handle.Size = UDim2.new(1, 0, 0, 20); handle.LayoutOrder = 0; handle.Text = "::: RIP X :::"
    handle.Font = Enum.Font.ArialBold; handle.TextSize = 11; handle.BorderSizePixel = 0
    handle.Parent = f
    T.bindTheme(handle, "BackgroundColor3", "ACC"); T.bindTheme(handle, "TextColor3", "ONACC")
    Instance.new("UICorner", handle).CornerRadius = UDim.new(0, 4)

    local btns = {}
    local n = 0
    local function add(label, key, fn)
        n = n + 1
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, 0, 0, 28); b.LayoutOrder = n; b.AutoButtonColor = false
        b.Font = Enum.Font.Arial; b.TextSize = 12; b.BorderSizePixel = 0
        b.Parent = f
        T.tx(b, label)
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
        T.stroke(b)
        b.Activated:Connect(function() T.safe("mini:" .. label, fn) end)
        table.insert(btns, { b = b, key = key })
    end
    add("Fly", "fly", function() setFeature("fly", not S.fly) end)
    add("Noclip", "noclip", function() setFeature("noclip", not S.noclip) end)
    add("Vehicle Fly", "vfly", function() setFeature("vfly", not S.vfly) end)
    add("Freecam", "freecam", function() setFeature("freecam", not S.freecam) end)
    add("Acil Durdur", nil, function() emergency() end)

    local function refresh()
        for _, e in ipairs(btns) do
            local on = e.key and S[e.key]
            e.b.BackgroundColor3 = on and COL.ACC or COL.PANEL
            e.b.TextColor3 = on and COL.ONACC or COL.W
        end
    end
    table.insert(REPAINT, { o = f, fn = refresh })
    T.makeDraggable(f, handle)
    refresh()
    return f, refresh
end

function T.buildShell()
    local BUBBLE = T.mk("TextButton", {
        Size = UDim2.fromOffset(58, 58), Position = UDim2.new(0, 12, 0.42, 0),
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 800,
    }, GUI)
    T.regScale(BUBBLE, Vector2.new(58, 58), "size")
    local spin = T.buildYinYang(BUBBLE)
    T.conn(function() return RunService.RenderStepped:Connect(function()
        spin.Rotation = (os.clock() * 110) % 360
    end) end)

    local MAIN = T.mk("Frame", {
        Size = UDim2.fromOffset(S.menuW, S.menuH), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0), Visible = false, ZIndex = 500,
        ClipsDescendants = true, BorderSizePixel = 0,
    }, GUI)
    local uis = Instance.new("UIScale", MAIN)
    uis.Scale = S.uiScale
    T.bindTheme(MAIN, "BackgroundColor3", "BG")
    T.regScale(Instance.new("UICorner", MAIN), 12, "corner")
    T.stroke(MAIN)
    -- foto tema arka plani (en altta) + karartma
    local bgImg = Instance.new("ImageLabel")
    bgImg.Name = "RIPX_BG"
    bgImg.AnchorPoint = Vector2.new(0.5, 0.5)
    bgImg.Position = UDim2.fromScale(0.5, 0.5)
    bgImg.Size = UDim2.fromScale(1.05, 1.05)
    bgImg.BackgroundTransparency = 1
    bgImg.ScaleType = Enum.ScaleType.Crop
    bgImg.ZIndex = 500
    bgImg.Visible = false
    bgImg.Parent = MAIN
    local bgDim = Instance.new("Frame")
    bgDim.Name = "RIPX_DIM"
    bgDim.Size = UDim2.fromScale(1, 1)
    bgDim.BackgroundColor3 = Color3.new(0, 0, 0)
    bgDim.BackgroundTransparency = 0.4
    bgDim.BorderSizePixel = 0
    bgDim.ZIndex = 500
    bgDim.Visible = false
    bgDim.Parent = MAIN
    UIREF.bgImg, UIREF.bgDim = bgImg, bgDim

    local TOP = T.mk("Frame", { Size = UDim2.new(1, 0, 0, 36), ZIndex = 501, BorderSizePixel = 0 }, MAIN)
    T.bindTheme(TOP, "BackgroundColor3", "ACC")
    local title = T.mk("TextLabel", {
        Size = UDim2.new(1, -160, 1, 0), Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1, Text = "RIP X " .. VERSION,
        Font = Enum.Font.ArialBold, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 502,
    }, TOP)
    T.bindTheme(title, "TextColor3", "ONACC"); T.regScale(title, 15, "text")

    local fpsLbl = T.mk("TextLabel", {
        Size = UDim2.fromOffset(110, 20), Position = UDim2.new(1, -150, 0, 8),
        BackgroundTransparency = 1, Text = "", Font = Enum.Font.Code, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 502, Visible = false,
    }, TOP)
    T.bindTheme(fpsLbl, "TextColor3", "ONACC")

    local close = T.mk("TextButton", {
        Size = UDim2.fromOffset(26, 24), Position = UDim2.new(1, -34, 0, 6),
        AutoButtonColor = false, Text = "×", Font = Enum.Font.ArialBold, ZIndex = 502, TextSize = 18,
        BackgroundColor3 = Color3.fromRGB(205, 65, 45), TextColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
    }, TOP)
    Instance.new("UICorner", close).CornerRadius = UDim.new(0, 4)
    local cs = Instance.new("UIStroke", close)
    cs.Thickness = 1; cs.Color = Color3.new(1, 1, 1)

    local TABS = T.mk("ScrollingFrame", {
        Size = UDim2.new(1, 0, 0, 32), Position = UDim2.new(0, 0, 0, 38),
        BackgroundTransparency = 1, ScrollBarThickness = 2,
        ScrollingDirection = Enum.ScrollingDirection.X, ZIndex = 501,
        AutomaticCanvasSize = Enum.AutomaticSize.X, CanvasSize = UDim2.new(0, 0, 0, 0),
        BorderSizePixel = 0,
    }, MAIN)
    local tl = Instance.new("UIListLayout", TABS)
    tl.FillDirection = Enum.FillDirection.Horizontal
    tl.Padding = UDim.new(0, 4)
    tl.SortOrder = Enum.SortOrder.LayoutOrder
    tl.VerticalAlignment = Enum.VerticalAlignment.Center
    Instance.new("UIPadding", TABS).PaddingLeft = UDim.new(0, 6)

    local searchBox = T.mk("TextBox", {
        Size = UDim2.new(1, -12, 0, 26), Position = UDim2.new(0, 6, 0, 72), ZIndex = 501,
        Font = Enum.Font.Arial, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false, Text = "", BorderSizePixel = 0,
    }, MAIN)
    searchBox.PlaceholderText = "🔍 Ara / Search"
    T.bindTheme(searchBox, "BackgroundColor3", "PANEL"); T.bindTheme(searchBox, "TextColor3", "W")
    T.bindTheme(searchBox, "PlaceholderColor3", "G")
    Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 4)
    T.stroke(searchBox)
    Instance.new("UIPadding", searchBox).PaddingLeft = UDim.new(0, 8)
    T.attachOSK(searchBox, false)
    local countLbl = T.mk("TextLabel", {
        Size = UDim2.fromOffset(80, 26), Position = UDim2.new(1, -92, 0, 72), BackgroundTransparency = 1,
        Font = Enum.Font.Arial, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 503, Text = "",
    }, MAIN)
    T.bindTheme(countLbl, "TextColor3", "G")

    local CONTENT = T.mk("ScrollingFrame", {
        Size = UDim2.new(1, -12, 1, -134), Position = UDim2.new(0, 6, 0, 100),
        ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0), BorderSizePixel = 0, ZIndex = 501,
    }, MAIN)
    T.bindTheme(CONTENT, "BackgroundColor3", "BG")
    CONTENT.BackgroundTransparency = 1

    -- TESHIS SERIDI: sayfa/eleman/boyut/ZIndex durumunu ve son hatayi ekranda gosterir (kapatmak icin T.DIAG = false)
    if T.DIAG then
        local strip = T.mk("TextLabel", {
            Size = UDim2.new(1, -12, 0, 28), Position = UDim2.new(1, -6, 1, -3), AnchorPoint = Vector2.new(1, 1),
            BackgroundTransparency = 1, Font = Enum.Font.Code, TextSize = 10, TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
            ZIndex = 505, Text = "teshis...",
        }, MAIN)
        T.bindTheme(strip, "TextColor3", "WARN")
        UIREF.diag = strip
    end
    local cl = Instance.new("UIListLayout", CONTENT)
    cl.Padding = UDim.new(0, 6); cl.SortOrder = Enum.SortOrder.LayoutOrder
    local cpad = Instance.new("UIPadding", CONTENT)
    cpad.PaddingLeft = UDim.new(0, 4); cpad.PaddingRight = UDim.new(0, 8); cpad.PaddingTop = UDim.new(0, 4)

    local curName
    local tabBtns, tabNames, tabLabels = {}, {}, {}
    local pageLayouts = {}

    local function refreshTab()
        for n, b in pairs(tabBtns) do
            local on = (n == curName)
            local bg, fg = on and COL.ACC or COL.PANEL, on and COL.ONACC or COL.W
            if S.animOn and b.Parent and MAIN.Visible then
                Tween:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = bg, TextColor3 = fg }):Play()
            else
                b.BackgroundColor3 = bg
                b.TextColor3 = fg
            end
        end
    end
    local function openPage(name)
        if not PAGES[name] then return end
        for n, p in pairs(PAGES) do p.Visible = (n == name) end
        curName = name
        currentPage = PAGES[name]
        refreshTab()
        if S.animOn and S.uiAnim > 0 then
            cpad.PaddingTop = UDim.new(0, 22)
            Tween:Create(cpad, TweenInfo.new(S.uiAnim, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { PaddingTop = UDim.new(0, 4) }):Play()
        end
        CONTENT.CanvasPosition = Vector2.zero
    end
    local function relayout()
        for i, n in ipairs(tabNames) do tabBtns[n].LayoutOrder = i end
    end
    local function moveTab(name, dir)
        local idx = table.find(tabNames, name)
        if not idx then return end
        local j = idx + dir
        if j < 1 or j > #tabNames then return end
        tabNames[idx], tabNames[j] = tabNames[j], tabNames[idx]
        relayout()
    end
    local function setOrder(list)
        local new, seen = {}, {}
        for _, n in ipairs(list or {}) do
            if tabBtns[n] and not seen[n] then table.insert(new, n); seen[n] = true end
        end
        for _, n in ipairs(tabNames) do
            if not seen[n] then table.insert(new, n) end
        end
        tabNames = new
        relayout()
    end

    local function addTab(name, label)
        local page = T.mk("Frame", {
            Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1,
            AutomaticSize = Enum.AutomaticSize.Y, Visible = false, ZIndex = 501,
        }, CONTENT)
        local pl = Instance.new("UIListLayout", page)
        pl.Padding = UDim.new(0, 6); pl.SortOrder = Enum.SortOrder.LayoutOrder
        PAGES[name] = page
        table.insert(pageLayouts, pl)
        local function fit() page.Size = UDim2.new(1, 0, 0, pl.AbsoluteContentSize.Y) end
        pl:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fit)

        local tab = T.mk("TextButton", {
            Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X,
            Name = name, AutoButtonColor = false,
            Font = Enum.Font.Arial, ZIndex = 502, TextSize = 12, BorderSizePixel = 0,
        }, TABS)
        T.tx(tab, label)
        local pad = Instance.new("UIPadding", tab)
        pad.PaddingLeft = UDim.new(0, 10); pad.PaddingRight = UDim.new(0, 10)
        Instance.new("UICorner", tab).CornerRadius = UDim.new(0, 4)
        T.stroke(tab)
        tab.Activated:Connect(function() searchBox.Text = ""; openPage(name) end)
        tabBtns[name] = tab
        tabLabels[name] = label
        table.insert(tabNames, name)
        relayout()
        return page
    end

    local function doSearch()
        local q = string.lower(searchBox.Text or "")
        if q == "" then
            for _, e in ipairs(SEARCH) do if e.o.Parent then e.o.Visible = true end end
            countLbl.Text = ""
            openPage(curName or "Ana")
            return
        end
        local hits, pageHit = 0, {}
        for _, e in ipairs(SEARCH) do
            if e.o.Parent then
                local m = string.find(e.text, q, 1, true) ~= nil
                e.o.Visible = m
                if m and string.find(e.text, "%S") then hits = hits + 1; pageHit[e.o.Parent] = true end
            end
        end
        for _, p in pairs(PAGES) do p.Visible = (pageHit[p] == true) end
        countLbl.Text = hits .. " " .. T.t("sonuç", "results")
    end
    searchBox:GetPropertyChangedSignal("Text"):Connect(doSearch)

    local menuTok = 0
    local function toggleMenu()
        if T.oskHide then pcall(T.oskHide) end
        menuTok = menuTok + 1
        local tok = menuTok
        local opening = not MAIN.Visible
        local d = S.uiAnim
        if S.animOn and d > 0 then
            if opening then
                uis.Scale = S.uiScale * 0.85
                MAIN.Visible = true
                Tween:Create(uis, TweenInfo.new(d, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = S.uiScale }):Play()
            else
                Tween:Create(uis, TweenInfo.new(d, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = S.uiScale * 0.85 }):Play()
                task.delay(d, function()
                    if menuTok == tok then MAIN.Visible = false; uis.Scale = S.uiScale end
                end)
            end
        else
            MAIN.Visible = opening
            uis.Scale = S.uiScale
        end
        if opening and not curName then openPage("Ana") end
    end

    local function applyLook()
        local g = math.floor(S.pad / 2)
        cl.Padding = UDim.new(0, g)
        for _, l in ipairs(pageLayouts) do l.Padding = UDim.new(0, g) end
        cpad.PaddingLeft = UDim.new(0, math.floor(S.pad / 3))
        cpad.PaddingRight = UDim.new(0, S.pad - math.floor(S.pad / 3))
        CONTENT.ScrollingEnabled = S.scrollOn
        CONTENT.ScrollBarThickness = S.scrollOn and 3 or 0
    end
    local function setTabText(name, text)
        local b = tabBtns[name]
        if b and b.Text ~= text then b.Text = text end
    end
    local function setTabVisible(name, v)
        local b = tabBtns[name]
        if b then b.Visible = v and true or false end
    end

    local bubbleMoved = T.makeDraggable(BUBBLE)
    BUBBLE.Activated:Connect(function() if not bubbleMoved() then toggleMenu() end end)
    close.Activated:Connect(toggleMenu)
    T.makeDraggable(MAIN, TOP)

    local mini, miniRefresh = T.buildMini()

    local frames, last = 0, os.clock()
    T.conn(function() return RunService.RenderStepped:Connect(function()
        frames = frames + 1
        local now = os.clock()
        if now - last >= 0.5 then
            if S.fpsShow or S.pingShow then
                local ping = 0
                pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
                fpsLbl.Visible = true
                fpsLbl.Text = (S.fpsShow and ("FPS " .. math.floor(frames / (now - last))) or "")
                    .. ((S.fpsShow and S.pingShow) and " " or "")
                    .. (S.pingShow and ("PING " .. ping) or "")
            else
                fpsLbl.Visible = false
            end
            frames, last = 0, now
        end
    end) end)

    return {
        MAIN = MAIN, BUBBLE = BUBBLE, addTab = addTab, openPage = openPage,
        toggleMenu = toggleMenu, refreshTab = refreshTab, moveTab = moveTab, setOrder = setOrder,
        getOrder = function() return tabNames end, tabLabels = tabLabels, mini = mini, miniRefresh = miniRefresh,
        doSearch = doSearch, uiscale = uis, applyLook = applyLook, setTabText = setTabText, setTabVisible = setTabVisible,
    }
end

---------------------------------------------------------------- 11. KONSOL
local consoleList
local consoleN = 0
T.clog = {}
function T.pushConsole(rec, replay)
    if not replay then
        table.insert(T.clog, string.format("[%s] %s — %s", rec.t, rec.src, rec.msg))
        if #T.clog > 300 then table.remove(T.clog, 1) end
    end
    if not consoleList or not consoleList.Parent then return end
    consoleN = consoleN + 1
    local line = Instance.new("TextLabel")
    line.Size = UDim2.new(1, -8, 0, 0)
    line.AutomaticSize = Enum.AutomaticSize.Y
    line.BackgroundTransparency = 1
    line.Font = Enum.Font.Code
    line.TextWrapped = true
    line.TextSize = 10
    line.TextXAlignment = Enum.TextXAlignment.Left
    line.LayoutOrder = -consoleN
    line.Text = string.format("[%s] %s — %s", rec.t, rec.src, rec.msg)
    line.Parent = consoleList
    T.bindTheme(line, "TextColor3", "ACC")
    local kids = consoleList:GetChildren()
    if #kids > 120 then
        for _, k in ipairs(kids) do
            if k:IsA("TextLabel") then k:Destroy() break end
        end
    end
end
consolePush = T.pushConsole  -- DÜZELTME: eskiden tanımsız 'pushConsole' idi (nil kalıyordu)

---------------------------------------------------------------- 12. KEYBIND
local ACTION_LABELS = {
    fly = "Fly", noclip = "Noclip", spin = "Spin", emergency = "Acil Durdur",
    menu = "Menü", fling = "Fling", route = "Rotayı Başlat", target = "Hedef Seç",
    flingLoop = "Sürekli Fling", freecam = "Freecam", nextTarget = "Sonraki Hedef", vfly = "Vehicle Fly",
}

bindAction = function(action, key)
    for other, k in pairs(BINDS) do
        if k == key and other ~= action then
            BINDS[other] = nil
            local r = W_KB_RENDER[other]
            if r then pcall(r) end
            T.notify(T.L(ACTION_LABELS[other] or other) .. " -> " .. key.Name .. " ✓", "warn")
        end
    end
    BINDS[action] = key
end

function T.defaultBinds()
    table.clear(BINDS)
    BINDS.fly = Enum.KeyCode.F
    BINDS.noclip = Enum.KeyCode.G
    BINDS.spin = Enum.KeyCode.R
    BINDS.emergency = Enum.KeyCode.X
    BINDS.menu = Enum.KeyCode.RightShift
    BINDS.route = Enum.KeyCode.V
    BINDS.freecam = Enum.KeyCode.Y
    BINDS.vfly = Enum.KeyCode.B
end

T.conn(function() return UIS.InputBegan:Connect(function(i, gp)
    if gp or W.capturing then return end
    if i.UserInputType == Enum.UserInputType.Keyboard then
        for action, key in pairs(BINDS) do
            if key == i.KeyCode then
                local h = KB_HANDLERS[action]
                if h then T.safe("key:" .. action, h) end
                return
            end
        end
    end
end) end)

---------------------------------------------------------------- 13. ARAÇ SİSTEMİ
local vehParts, vehRoots = {}, {}
local origCollide = {}
local noCollideSet = false
local vehWatchers = {}
local refreshQueued = false
local lastVehicle = nil  -- en son binilen araç; koltuktan inince de hatırlanır (Araç Fling için)

-- Araç Fling'in hedef aldığı araç: önce şu an binilen, yoksa en son binilen (hâlâ varsa)
function T.carTarget()
    if vehicle and vehicle.Parent then return vehicle end
    if lastVehicle and lastVehicle.Parent then return lastVehicle end
    return nil
end

function T.isSeat(s)
    return s and (s:IsA("VehicleSeat") or s:IsA("Seat"))
end

function T.rootModel(seat)
    local fallback = seat:FindFirstAncestorOfClass("Model")
    local m, best = fallback, nil
    while m do
        local hasSeat = m:FindFirstChildWhichIsA("VehicleSeat", true)
                     or m:FindFirstChildWhichIsA("Seat", true)
        if m.PrimaryPart and hasSeat then best = m break end
        local p = m.Parent
        if not (p and p:IsA("Model")) then break end
        m = p
    end
    return best or fallback
end

function T.refreshVehParts()
    table.clear(vehParts); table.clear(vehRoots)
    mainPart = nil
    if not vehicle then return end
    local best, bestVol = nil, 0
    local set = {}
    for _, d in ipairs(vehicle:GetDescendants()) do
        if d:IsA("BasePart") then
            table.insert(vehParts, d)
            set[d] = true
            if d.AssemblyRootPart == d then table.insert(vehRoots, d) end
            local v = d.Size.X * d.Size.Y * d.Size.Z
            if v > bestVol and d.Transparency < 0.95 then best, bestVol = d, v end
        end
    end
    local pp = vehicle.PrimaryPart
    if pp and set[pp] and pp.Transparency < 0.95 then mainPart = pp else mainPart = best end
    for p in pairs(origCollide) do
        if not set[p] then origCollide[p] = nil end
    end
    -- çarpışma kapalıysa yalnızca yeni parçaları kaydet+kapat (orijinal değerler bozulmaz)
    if noCollideSet then
        for _, p in ipairs(vehParts) do
            if origCollide[p] == nil then
                origCollide[p] = p.CanCollide
                p.CanCollide = false
            end
        end
    end
end

function T.queueRefresh()
    if refreshQueued then return end
    refreshQueued = true
    task.defer(function()
        refreshQueued = false
        T.refreshVehParts()
    end)
end

function T.watchVehicle()
    for _, c in ipairs(vehWatchers) do pcall(function() c:Disconnect() end) end
    table.clear(vehWatchers)
    if not vehicle then return end
    table.insert(vehWatchers, vehicle.DescendantAdded:Connect(function(d)
        if d:IsA("BasePart") then T.queueRefresh() end
    end))
    table.insert(vehWatchers, vehicle.DescendantRemoving:Connect(function(d)
        if d:IsA("BasePart") then T.queueRefresh() end
    end))
end

setVehNoCollide = function(v)
    if v then
        if noCollideSet or not vehicle then return end
        for _, p in ipairs(vehParts) do
            origCollide[p] = p.CanCollide
            p.CanCollide = false
        end
        noCollideSet = true
    elseif noCollideSet then
        for p, orig in pairs(origCollide) do
            if p.Parent then p.CanCollide = orig end
        end
        table.clear(origCollide)
        noCollideSet = false
    end
end

function T.clearVehicle(restore)
    if restore then setVehNoCollide(false) else table.clear(origCollide); noCollideSet = false end
    vehicle, mainPart = nil, nil
    table.clear(vehParts); table.clear(vehRoots)
    flingHome = nil
    T.watchVehicle()
end

function T.detectVehicle()
    local h = T.hum()
    local seat = h and h.SeatPart
    if not (T.isSeat(seat) and seat.Parent and seat:IsDescendantOf(workspace)) then
        if vehicle then T.clearVehicle(true) end
        return
    end
    local m = T.rootModel(seat)
    if not m or not m:IsDescendantOf(workspace) then return end
    if m ~= vehicle then
        if vehicle then setVehNoCollide(false) end
        vehicle = m
        lastVehicle = m
        T.refreshVehParts()
        T.watchVehicle()
        flingHome = nil
        T.notify("Araç: " .. (m.Name or "?"), "info")
    end
end

function T.zeroVel()
    for _, p in ipairs(vehRoots) do
        p.AssemblyLinearVelocity = Vector3.zero
        p.AssemblyAngularVelocity = Vector3.zero
    end
end

function T.saveVel()
    table.clear(savedVel)
    local targets = vehicle and vehParts or { T.hrp() }
    for _, p in ipairs(targets) do
        if p then savedVel[p] = { p.AssemblyLinearVelocity, p.AssemblyAngularVelocity } end
    end
end

function T.restoreVel()
    for p, v in pairs(savedVel) do
        if p.Parent then
            p.AssemblyLinearVelocity = v[1]
            p.AssemblyAngularVelocity = v[2]
        end
    end
    table.clear(savedVel)
end

---------------------------------------------------------------- 14. FLING (DEĞİŞTİRİLMEDİ)
function T.targetPos()
    if not flingTarget then return nil end
    local c = flingTarget.Character
    local r = c and c:FindFirstChild("HumanoidRootPart")
    if r and r.Parent then return r.Position end
end

function T.nearestPlayer(maxDist)
    local r = T.hrp()
    if not r then return nil end
    local best, bd = nil, maxDist or 300
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP and pl.Character then
            local rr = pl.Character:FindFirstChild("HumanoidRootPart")
            if rr then
                local d = (rr.Position - r.Position).Magnitude
                if d < bd then best, bd = pl, d end
            end
        end
    end
    return best
end

function T.pickTarget()
    local n = T.nearestPlayer()
    if n then
        flingTarget = n
        T.notify("Hedef: " .. n.Name, "ok")
    else
        T.notify("Hedef bulunamadı", "warn")
    end
end

function T.saveHome()
    if S.flingMode == "vehicle" and vehicle and mainPart then
        flingHome = { kind = "vehicle", model = vehicle, cf = vehicle:GetPivot() }
    else
        local r = T.hrp()
        if r then flingHome = { kind = "char", hrp = r, cf = r.CFrame } end
    end
end

function T.returnHome()
    local h = flingHome
    flingHome = nil
    if not h then return end
    if h.kind == "vehicle" then
        if h.model and h.model.Parent then
            h.model:PivotTo(h.cf)
            if h.model == vehicle then T.zeroVel() end
        end
    elseif h.hrp and h.hrp.Parent then
        h.hrp.CFrame = h.cf
    end
end

function T.restorePlat()
    local h = origPlat.h
    if h and h.Parent then
        h.PlatformStand = origPlat.p
        h.AutoRotate = origPlat.a
    end
    origPlat = {}
end

function T.flingTick()
    if not T.alive() then return end
    local o, pw = S.flingOffset, S.flingPower
    if S.flingRamp then pw = pw * math.clamp((os.clock() - T.flingT0) / 0.5, 0.2, 1) end
    if S.flingMode == "vehicle" then
        if not (vehicle and mainPart) then
            if not vehicle then T.notify("Fling: araç yok", "warn") end
            return
        end
        setVehNoCollide(true)
        local base = T.targetPos() or mainPart.Position
        local pos = base + Vector3.new(T.rf(-o, o), 0, T.rf(-o, o))
        vehicle:PivotTo(CFrame.new(pos) * CFrame.Angles(T.rf(-3, 3), T.rf(-3, 3), T.rf(-3, 3)))
        for _, p in ipairs(vehParts) do
            p.AssemblyLinearVelocity = Vector3.new(T.rf(-pw, pw), T.rf(pw * 0.2, pw * 0.8), T.rf(-pw, pw))
            p.AssemblyAngularVelocity = Vector3.new(T.rf(-pw, pw), T.rf(-pw, pw), T.rf(-pw, pw))
        end
    else
        local r, h = T.hrp(), T.hum()
        if not (r and h) then return end
        if not origPlat.h then
            origPlat = { h = h, p = h.PlatformStand, a = h.AutoRotate }
        end
        h.PlatformStand = true
        h.AutoRotate = false
        local base = T.targetPos() or r.Position
        r.CFrame = CFrame.new(base + Vector3.new(T.rf(-o, o), 0, T.rf(-o, o)))
            * CFrame.Angles(T.rf(-3, 3), T.rf(-3, 3), T.rf(-3, 3))
        r.AssemblyLinearVelocity = Vector3.new(T.rf(-pw * 1.5, pw * 1.5), pw * 0.5, T.rf(-pw * 1.5, pw * 1.5))
        r.AssemblyAngularVelocity = Vector3.new(T.rf(-pw, pw), T.rf(-pw, pw), T.rf(-pw, pw))
    end
end

function T.startFling(dur)
    if not T.alive() then T.notify("Karakter hazır değil", "warn") return end
    if S.flingMode == "vehicle" and not vehicle then
        T.notify("Fling: araç gerekli", "warn") return
    end
    if S.flingReturn and not flingHome then T.saveHome() end
    T.saveVel()
    T.flingT0 = os.clock()
    burstUntil = os.clock() + (dur or S.flingDur)
    if not flingTarget then flingTarget = T.nearestPlayer() end
    if flingTarget then T.notify("Fling -> " .. flingTarget.Name, "ok")
    else T.notify("Fling (hedefsiz)", "info") end
    T.checkConflicts("fling")
end

function T.stopFling(restore)
    burstUntil = 0
    if S.flingOn then return end
    T.restorePlat()
    setVehNoCollide(S.noclip)
    if restore ~= false then
        if S.flingReturn then T.returnHome() else T.restoreVel() end
    end
end

-- ARAÇ FLING: binili olsun olmasın, en son kullanılan aracı fırlatır.
-- Karakter flingi ve "vehicle" (koltuk) durumundan tamamen bağımsız çalışır.
local carFlingParts = {}
local carFlingCache = nil
local carFlingOrigCollide = {}
function T.carFlingRefresh(v)
    if carFlingCache == v then return end
    carFlingCache = v
    table.clear(carFlingParts)
    table.clear(carFlingOrigCollide)
    if not v then return end
    for _, d in ipairs(v:GetDescendants()) do
        if d:IsA("BasePart") then
            table.insert(carFlingParts, d)
            carFlingOrigCollide[d] = d.CanCollide
            d.CanCollide = false
        end
    end
end

function T.carFlingRestore()
    for p, orig in pairs(carFlingOrigCollide) do
        if p.Parent then p.CanCollide = orig end
    end
    table.clear(carFlingOrigCollide)
    carFlingCache = nil
end

function T.carFlingTick()
    local v = T.carTarget()
    if not v then return end
    T.carFlingRefresh(v)
    if #carFlingParts == 0 then return end
    local o, pw = S.flingOffset, S.carFlingPower
    local base = T.targetPos() or v:GetPivot().Position
    local pos = base + Vector3.new(T.rf(-o, o), 0, T.rf(-o, o))
    pcall(function() v:PivotTo(CFrame.new(pos) * CFrame.Angles(T.rf(-3, 3), T.rf(-3, 3), T.rf(-3, 3))) end)
    for _, p in ipairs(carFlingParts) do
        if p.Parent then
            p.AssemblyLinearVelocity = Vector3.new(T.rf(-pw, pw), T.rf(pw * 0.2, pw * 0.8), T.rf(-pw, pw))
            p.AssemblyAngularVelocity = Vector3.new(T.rf(-pw, pw), T.rf(-pw, pw), T.rf(-pw, pw))
        end
    end
end

---------------------------------------------------------------- 14.5 FLING EKLERİ
function T.playerList()
    local t = {}
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") then
            table.insert(t, pl)
        end
    end
    table.sort(t, function(a, b) return a.Name:lower() < b.Name:lower() end)
    return t
end

function T.cycleTarget(dir, quiet)
    local list = T.playerList()
    if #list == 0 then
        flingTarget = nil
        if not quiet then T.notify("Hedef bulunamadı", "warn") end
        return
    end
    local idx = flingTarget and table.find(list, flingTarget) or (dir > 0 and 0 or #list + 1)
    idx = ((idx - 1 + dir) % #list) + 1
    flingTarget = list[idx]
    if not quiet then T.notify("Hedef: " .. flingTarget.Name, "ok") end
end

---------------------------------------------------------------- 15. HAREKET / ROTA / VEHICLE FLY
local points = {}
local routeJob = nil

abortRoute = function(reason)
    if not routeJob then return end
    routeJob = nil
    if reason then T.notify("Rota iptal: " .. reason, "warn") end
end

function T.validPoints()
    if #points == 0 then return false, "nokta yok" end
    for i, p in ipairs(points) do
        if not T.isVec3(p) then return false, "nokta " .. i .. " Vector3 değil" end
    end
    return true
end

-- Binili olsa da olmasa da kontrol edilen aracın parça/kök listesi (1 sn önbellek)
T.carInfo = nil
function T.carInfoFor(car)
    local ci = T.carInfo
    local now = os.clock()
    if ci and ci.model == car and now - ci.t < 1 then return ci end
    ci = { model = car, parts = {}, roots = {}, t = now, main = nil }
    local bestVol = 0
    for _, d in ipairs(car:GetDescendants()) do
        if d:IsA("BasePart") then
            table.insert(ci.parts, d)
            if d.AssemblyRootPart == d then table.insert(ci.roots, d) end
            local v = d.Size.X * d.Size.Y * d.Size.Z
            if v > bestVol and d.Transparency < 0.95 then ci.main, bestVol = d, v end
        end
    end
    T.carInfo = ci
    return ci
end

-- araç çarpışmasını (rota / vehicle fly) kapat-aç; orijinal değerleri korur
T.carNC = { car = nil, orig = {}, on = false }
function T.carCollide(on)
    local nc = T.carNC
    if on then
        if noCollideSet then return end   -- eski (binili) noclip sistemi zaten kapattı
        local car = T.carTarget()
        if not car then return end
        if nc.on and nc.car ~= car then T.carCollide(false) end
        local ci = T.carInfoFor(car)
        nc.on, nc.car = true, car
        for _, p in ipairs(ci.parts) do
            if nc.orig[p] == nil then nc.orig[p] = p.CanCollide end
            if p.CanCollide then p.CanCollide = false end
        end
    elseif nc.on then
        for p, o in pairs(nc.orig) do
            if p.Parent then p.CanCollide = o end
        end
        nc.orig = {}
        nc.on, nc.car = false, nil
    end
end

function T.carZero(car)
    local ci = T.carInfoFor(car)
    for _, p in ipairs(ci.roots) do
        p.AssemblyLinearVelocity = Vector3.zero
        p.AssemblyAngularVelocity = Vector3.zero
    end
end

function T.carMove(car, pos, rot)
    local piv = car:GetPivot()
    car:PivotTo(CFrame.new(pos) * (rot or piv.Rotation))
    T.carZero(car)
end

-- hedef dönüş: dir (yatay yön) varsa o yöne bak + ön yön ofseti; yoksa mevcut yönü koru (dik)
function T.carRotFor(piv, dir, dt, force)
    local yaw = math.rad(S.carYaw)
    if dir and dir.Magnitude > 0 and (force or S.vflyFollow) then
        local target = CFrame.lookAt(Vector3.zero, dir) * CFrame.Angles(0, yaw, 0)
        return piv.Rotation:Lerp(target, math.min(1, dt * 8))
    end
    if S.vflyStab or force then
        local f = T.flatDir(piv.LookVector)
        if f.Magnitude == 0 then return piv.Rotation end
        return CFrame.lookAt(Vector3.zero, f)
    end
    return piv.Rotation
end

function T.startRoute(loop)
    local ok, why = T.validPoints()
    if not ok then T.notify("Rota: " .. why, "err") return false end
    local car = T.carTarget()
    if not car then
        T.notify("Rota: araç yok — araca bir kez bin, sonra inebilirsin", "err")
        return false
    end
    local list = {}
    for i = 1, #points do list[i] = i end
    routeJob = { list = list, i = 1, wait = os.clock() + S.dwell, loop = loop and true or false, car = car }
    T.notify("Rota başladı (" .. #list .. " nokta) — araç: " .. tostring(car.Name), "ok")
    if T.checkConflicts then T.checkConflicts("route") end
    return true
end

function T.validRoute()
    if not routeJob then return false end
    if type(routeJob.list) ~= "table" or #routeJob.list == 0 then return false end
    if type(routeJob.i) ~= "number" or routeJob.i ~= routeJob.i then return false end
    if routeJob.i < 1 or routeJob.i > #routeJob.list then return false end
    if type(routeJob.wait) ~= "number" then return false end
    return true
end

function T.routeText()
    if not routeJob then return T.t("Rota: durdu", "Route: idle") end
    return string.format("%s %d/%d%s", T.t("Rota nokta", "Route point"), routeJob.i, #routeJob.list,
        routeJob.loop and " (loop)" or "")
end

function T.moveVehicle(pos, rot)  -- eski API (uyumluluk)
    local car = T.carTarget()
    if car then T.carMove(car, pos, rot) end
end

-- ---------- Vehicle Fly (araç binili de olsa olmasa da kontrol edilir)
function T.vflyStart()
    local car = T.carTarget()
    if not car then
        T.notify("Vehicle Fly: araç yok — araca bir kez bin, sonra inebilirsin", "warn")
        S.vfly = false
        return
    end
    T.vf = { car = car, vel = Vector3.zero }
    local h = T.hum()
    if h then T.vf.ws, T.vf.jp, T.vf.ujp = h.WalkSpeed, h.JumpPower, h.UseJumpPower end
    T.vflyOwn()
    T.notify("Vehicle Fly açık: " .. tostring(car.Name), "ok")
end

function T.vflyOwn()
    -- ağ sahipliği: aracı sunucuya yaymak için simülasyon yarıçapını büyüt (executor desteklerse)
    pcall(function() if sethiddenproperty then sethiddenproperty(LP, "SimulationRadius", 1e9) end end)
    pcall(function() LP.MaximumSimulationRadius = 1e9 end)
end

function T.vflyStop()
    local vf = T.vf
    T.vf = nil
    if not vf then return end
    local h = T.hum()
    if h then
        if vf.ws then h.WalkSpeed = vf.ws end
        if vf.ujp ~= nil then h.UseJumpPower = vf.ujp end
        if vf.jp then h.JumpPower = vf.jp end
    end
    local c = T.cam()
    if c and vf.subj then pcall(function() c.CameraSubject = h or vf.subj end) end
    if not routeJob then T.carCollide(false) end
    T.notify("Vehicle Fly kapalı", "info")
end

function T.vflyTick(dt)
    local car = T.carTarget()
    if not car then
        if T.every("vf_nocar", 3) then T.notify("Vehicle Fly: araç yok — araca bir kez bin", "warn") end
        return
    end
    local vf = T.vf
    if not vf then return end
    if vf.car ~= car then vf.car = car; T.notify("Vehicle Fly araç: " .. tostring(car.Name), "info") end
    local ci = T.carInfoFor(car)
    T.carCollide(true)
    if T.every("vf_own", 4) then T.vflyOwn() end

    -- koltukta değilsek karakteri sabitle (WASD karakteri yürütmesin)
    local h = T.hum()
    if h and not h.SeatPart then
        if h.WalkSpeed ~= 0 then h.WalkSpeed = 0 end
        h.UseJumpPower = true
        if h.JumpPower ~= 0 then h.JumpPower = 0 end
    end

    local c = T.cam()
    if S.vflyCam and c and ci.main then
        if not vf.subj then vf.subj = c.CameraSubject end
        if c.CameraSubject ~= ci.main then pcall(function() c.CameraSubject = ci.main end) end
    end

    local v = Vector3.zero
    if c and not S.freecam then
        local cf = c.CFrame
        local fwd = T.camForward(cf)
        local rgt = T.flatDir(cf.RightVector)
        if DIRS.f then v = v + fwd end
        if DIRS.b then v = v - fwd end
        if DIRS.r then v = v + rgt end
        if DIRS.l then v = v - rgt end
        if DIRS.u then v = v + Vector3.yAxis end
        if DIRS.d then v = v - Vector3.yAxis end
        if JOY_ACTIVE then v = v + fwd * (-JOY.Y) + rgt * JOY.X end
    end
    local want = v.Magnitude > 0 and v.Unit * S.vehSpeed or Vector3.zero
    if S.smooth > 0 then
        vf.vel = vf.vel:Lerp(want, 1 - math.exp(-dt / S.smooth))
    else
        vf.vel = want
    end
    local piv = car:GetPivot()
    local hdir = T.flatDir(vf.vel)
    local rot = T.carRotFor(piv, hdir.Magnitude > 0 and hdir or nil, dt)
    if vf.vel.Magnitude > 0.05 then
        T.carMove(car, piv.Position + vf.vel * dt, rot)
    else
        T.carMove(car, piv.Position, rot)   -- yerinde tut: hızı sıfırla, dönüşü dengele
    end
end

function T.moveTick(dt)
    if vehicle and not vehicle.Parent then T.clearVehicle(false) end

    -- ROTA: kontrol edilen ARAÇ gider (karakter değil), binili olsun olmasın
    if routeJob then
        if not T.validRoute() then abortRoute("geçersiz durum") return end
        local car = routeJob.car
        if not (car and car.Parent) then abortRoute("araç yok oldu") return end
        T.carCollide(true)
        if os.clock() < routeJob.wait then T.carZero(car) return end
        local tp = points[routeJob.list[routeJob.i]]
        if not T.isVec3(tp) then abortRoute("nokta silindi") return end
        local piv = car:GetPivot()
        local diff = tp - piv.Position
        local step = S.vehSpeed * dt
        local rot = T.carRotFor(piv, T.flatDir(diff), dt, true)
        if diff.Magnitude <= step then
            T.carMove(car, tp, rot)
            if routeJob.i < #routeJob.list then
                routeJob.i = routeJob.i + 1
                routeJob.wait = os.clock() + S.dwell
            elseif routeJob.loop then
                routeJob.i = 1
                routeJob.wait = os.clock() + S.dwell
            else
                abortRoute(nil)
                T.notify("Rota tamamlandı", "ok")
            end
        else
            T.carMove(car, piv.Position + diff.Unit * step, rot)
        end
        return
    end

    if S.vfly then
        T.vflyTick(dt)
    else
        T.carCollide(false)
    end

    if S.fly and T.alive() and not S.freecam and not S.vfly then
        local c = T.cam()
        if c then
            local cf = c.CFrame
            local fwd = T.camForward(cf)
            local rgt = T.flatDir(cf.RightVector)
            local v = Vector3.zero
            if DIRS.f then v = v + fwd end
            if DIRS.b then v = v - fwd end
            if DIRS.r then v = v + rgt end
            if DIRS.l then v = v - rgt end
            if DIRS.u then v = v + Vector3.yAxis end
            if DIRS.d then v = v - Vector3.yAxis end
            if JOY_ACTIVE then v = v + fwd * (-JOY.Y) + rgt * JOY.X end

            local speed = vehicle and S.vehSpeed or S.flySpeed
            local want = v.Magnitude > 0 and v.Unit * speed or Vector3.zero
            if S.smooth > 0 then
                T.flyVel = T.flyVel:Lerp(want, 1 - math.exp(-dt / S.smooth))
            else
                T.flyVel = want
            end
            if T.flyVel.Magnitude > 0.05 then
                local step = T.flyVel * dt
                if vehicle then
                    local piv = vehicle:GetPivot()
                    local rot
                    if S.vflyFollow then
                        local dir = T.flatDir(T.flyVel)
                        if dir.Magnitude > 0 then
                            rot = piv.Rotation:Lerp(CFrame.lookAt(Vector3.zero, dir) * CFrame.Angles(0, math.rad(S.carYaw), 0), math.min(1, dt * 6))
                        end
                    end
                    vehicle:PivotTo(CFrame.new(piv.Position + step) * (rot or piv.Rotation))
                    T.zeroVel()
                    if S.vflyStab then
                        for _, p in ipairs(vehRoots) do p.AssemblyAngularVelocity = Vector3.zero end
                    end
                else
                    local r = T.hrp()
                    if r then
                        r.CFrame = r.CFrame + step
                        r.AssemblyLinearVelocity = Vector3.zero
                    end
                end
            end
        end
    else
        T.flyVel = Vector3.zero
    end

    -- spin fly'dan bağımsız
    if S.spin and vehicle then
        vehicle:PivotTo(vehicle:GetPivot() * CFrame.Angles(0, (S.spinPower / 100) * dt, 0))
        T.zeroVel()
    end
end

---------------------------------------------------------------- 16. GÖRSEL
local crosshair

function T.applyFullbright(on)
    if on then
        Lighting.Ambient = Color3.fromRGB(178, 178, 178)
        Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
        Lighting.Brightness = 2
    else
        Lighting.Ambient = ORIG_LIGHT.Ambient
        Lighting.OutdoorAmbient = ORIG_LIGHT.OutdoorAmbient
        Lighting.Brightness = ORIG_LIGHT.Brightness
    end
end

function T.applyFov()
    local c = T.cam()
    if not c then return end
    c.FieldOfView = S.infZoom and 25 or S.fov
end

function T.espFor(pl)
    local e = espCache[pl]
    local ch = pl.Character
    local head = ch and (ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart"))
    if not head then return end
    if not e then e = {}; espCache[pl] = e end
    if S.espHl and not e.hl then
        local hl = Instance.new("Highlight")
        hl.Name = "RIPX_HL"
        hl.FillColor = COL.ACC
        hl.FillTransparency = 0.6
        hl.OutlineColor = COL.W
        hl.Adornee = ch
        hl.Parent = GUI
        e.hl = hl
    end
    if (S.espTag or S.espDist) and not e.tag then
        local bb = Instance.new("BillboardGui")
        bb.Name = "RIPX_TAG"
        bb.Size = UDim2.fromOffset(160, 34)
        bb.StudsOffset = Vector3.new(0, 2.6, 0)
        bb.AlwaysOnTop = true
        bb.Adornee = head
        bb.Parent = GUI
        local tl = Instance.new("TextLabel", bb)
        tl.Size = UDim2.new(1, 0, 1, 0)
        tl.BackgroundTransparency = 1
        tl.Font = Enum.Font.GothamBold
        tl.TextColor3 = COL.W
        tl.TextSize = 12
        tl.TextStrokeTransparency = 0.4
        e.tag, e.tagLbl, e.tagAdornee = bb, tl, head
    end
    if e.hl then e.hl.Adornee = ch end
    if e.tag then
        if e.tagAdornee ~= head then e.tagAdornee = head; e.tag.Adornee = head end
        local parts = {}
        if S.espTag then table.insert(parts, pl.Name) end
        if S.espDist then
            local r = T.hrp()
            if r then table.insert(parts, math.floor((head.Position - r.Position).Magnitude) .. "m") end
        end
        e.tagLbl.Text = table.concat(parts, " ")
    end
end

function T.espClean(pl)
    local e = espCache[pl]
    if not e then return end
    if e.hl then e.hl:Destroy() end
    if e.tag then e.tag:Destroy() end
    espCache[pl] = nil
end

function T.applyEsp(on)
    if not on then
        for pl in pairs(espCache) do T.espClean(pl) end
        table.clear(espCache)
    end
end

function T.refreshCrosshair()
    if crosshair then crosshair.Visible = S.crosshair end
end

---------------------------------------------------------------- 17. GÖRÜŞ DÜZELTMELERİ + HAVA DURUMU
local alarmSound   -- (eski alarm kaldırıldı; T.cleanup referansı için duruyor)

-- ---------- overlay (üst katman, GuiInset yok): crosshair + yağmur/kar + şimşek
function T.overlay()
    if T.OVER and T.OVER.Parent then return T.OVER end
    local o = Instance.new("ScreenGui")
    o.Name = "RIPX_OVERLAY"
    o.ResetOnSpawn = false
    o.IgnoreGuiInset = true
    o.DisplayOrder = 900
    o.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    o.Parent = PG
    T.OVER = o
    return o
end

-- ---------- Fullbright (her 0.25 sn yeniden uygulanır; oyun geri alırsa tekrar basar)
function T.applyFullbright(on)
    if on then
        if not T.fbSaved then
            T.fbSaved = { Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient,
                Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, FogEnd = Lighting.FogEnd,
                GlobalShadows = Lighting.GlobalShadows }
        end
        Lighting.Ambient = Color3.fromRGB(178, 178, 178)
        Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
        Lighting.Brightness = 2
        Lighting.FogEnd = 1e6
        Lighting.GlobalShadows = false
        if not S.todOn then Lighting.ClockTime = 14 end
    elseif T.fbSaved then
        local s = T.fbSaved
        T.fbSaved = nil
        Lighting.Ambient = s.Ambient
        Lighting.OutdoorAmbient = s.OutdoorAmbient
        Lighting.Brightness = s.Brightness
        Lighting.FogEnd = s.FogEnd
        Lighting.GlobalShadows = s.GlobalShadows
        if not S.todOn then Lighting.ClockTime = s.ClockTime end
    end
end

-- ---------- FOV: oyun kamerası her kare FOV'u sıfırlıyor -> kamera betiğinden SONRA çalışan BindToRenderStep
function T.applyFov()
    local c = T.cam()
    if c and S.fovOn then c.FieldOfView = S.fov end
end

function T.bindFov()
    pcall(function() RunService:UnbindFromRenderStep("RIPX_FOV") end)
    local pri = 201
    pcall(function() pri = Enum.RenderPriority.Camera.Value + 1 end)
    T.fovBound = pcall(function()
        RunService:BindToRenderStep("RIPX_FOV", pri, function()
            if not S.fovOn or S.freecam then return end
            local c = T.cam()
            if c and c.FieldOfView ~= S.fov then c.FieldOfView = S.fov end
        end)
    end)
end

-- ---------- InfZoom: FOV'u 25'e çekmek yerine gerçek zoom mesafesi sınırlarını kaldırır
function T.zoomStep()
    if S.infZoom then
        if not T.zoomSaved then
            T.zoomSaved = { max = LP.CameraMaxZoomDistance, min = LP.CameraMinZoomDistance }
        end
        if LP.CameraMaxZoomDistance ~= 100000 then LP.CameraMaxZoomDistance = 100000 end
        if LP.CameraMinZoomDistance ~= 0.5 then LP.CameraMinZoomDistance = 0.5 end
    elseif T.zoomSaved then
        local z = T.zoomSaved
        T.zoomSaved = nil
        LP.CameraMaxZoomDistance = z.max or 128
        LP.CameraMinZoomDistance = z.min or 0.5
    end
end

-- ---------- Crosshair: GuiInset'siz overlay'de tam merkez, "+" şekli
function T.buildCrosshair()
    local o = T.overlay()
    if crosshair and crosshair.Parent then crosshair:Destroy() end
    local f = Instance.new("Frame")
    f.Name = "Crosshair"
    f.Size = UDim2.fromOffset(26, 26)
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.Position = UDim2.new(0.5, 0, 0.5, 0)
    f.BackgroundTransparency = 1
    f.Visible = false
    f.ZIndex = 50
    f.Parent = o
    local function bar(w, h)
        local b = Instance.new("Frame")
        b.Size = UDim2.fromOffset(w, h)
        b.AnchorPoint = Vector2.new(0.5, 0.5)
        b.Position = UDim2.new(0.5, 0, 0.5, 0)
        b.BackgroundColor3 = Color3.new(1, 1, 1)
        b.BorderSizePixel = 0
        b.ZIndex = 51
        b.Parent = f
        local s = Instance.new("UIStroke", b)
        s.Thickness = 1; s.Color = Color3.new(0, 0, 0)
    end
    bar(22, 2); bar(2, 22)
    crosshair = f
    T.refreshCrosshair()
end

function T.refreshCrosshair()
    if crosshair then crosshair.Visible = S.crosshair and true or false end
end

-- ---------- HAVA DURUMU (yalnızca istemci tarafı; harici asset yok)
T.WX = { pr = nil, k = 1, snap = nil, pool = {}, poolKind = nil, active = 0, nextBolt = 0 }
T.WEATHERS = { "Açık", "Bulutlu", "Yağmurlu", "Fırtına", "Karlı", "Sisli" }

local WX_PRESETS = {
    ["Bulutlu"]  = { cover = 0.65, dens = 0.55, ccol = Color3.fromRGB(210, 214, 220), adens = 0.30,
                     acol = Color3.fromRGB(196, 203, 212), haze = 1.2, bright = 0.85, sat = -0.12, cb = -0.02,
                     tint = Color3.fromRGB(235, 238, 245) },
    ["Yağmurlu"] = { cover = 0.92, dens = 0.80, ccol = Color3.fromRGB(120, 126, 136), adens = 0.45,
                     acol = Color3.fromRGB(140, 150, 165), haze = 2.2, bright = 0.55, sat = -0.30, cb = -0.07,
                     tint = Color3.fromRGB(205, 215, 235), rain = 1 },
    ["Fırtına"]  = { cover = 1.0, dens = 1.0, ccol = Color3.fromRGB(70, 74, 84), adens = 0.58,
                     acol = Color3.fromRGB(95, 105, 120), haze = 2.6, bright = 0.32, sat = -0.38, cb = -0.12,
                     tint = Color3.fromRGB(190, 200, 225), rain = 2, bolt = true },
    ["Karlı"]    = { cover = 0.85, dens = 0.70, ccol = Color3.fromRGB(235, 238, 245), adens = 0.40,
                     acol = Color3.fromRGB(225, 232, 245), haze = 1.6, bright = 0.80, sat = -0.22, cb = 0.02,
                     tint = Color3.fromRGB(225, 235, 255), snow = true },
    ["Sisli"]    = { cover = 0.40, dens = 0.30, ccol = Color3.fromRGB(200, 204, 208), adens = 0.75,
                     acol = Color3.fromRGB(192, 196, 200), haze = 3.0, bright = 0.70, sat = -0.20, cb = 0,
                     tint = Color3.fromRGB(235, 235, 238), fogEnd = 350 },
}

function T.wxSnap()
    if T.WX.snap then return end
    T.WX.snap = { ClockTime = Lighting.ClockTime, Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient,
        Brightness = Lighting.Brightness, FogEnd = Lighting.FogEnd, FogStart = Lighting.FogStart,
        FogColor = Lighting.FogColor }
end

function T.wxRestore()
    local wx = T.WX
    local s = wx.snap
    if s then
        Lighting.ClockTime = s.ClockTime
        Lighting.Ambient = s.Ambient
        Lighting.OutdoorAmbient = s.OutdoorAmbient
        Lighting.Brightness = s.Brightness
        Lighting.FogEnd = s.FogEnd
        Lighting.FogStart = s.FogStart
        Lighting.FogColor = s.FogColor
    end
    if wx.atmoOwn and wx.atmo then wx.atmo:Destroy()
    elseif wx.atmo and wx.atmoSave then
        for k, v in pairs(wx.atmoSave) do pcall(function() wx.atmo[k] = v end) end
    end
    if wx.cloudOwn and wx.cloud then wx.cloud:Destroy()
    elseif wx.cloud and wx.cloudSave then
        for k, v in pairs(wx.cloudSave) do pcall(function() wx.cloud[k] = v end) end
    end
    if wx.cc then wx.cc:Destroy() end
    if wx.sound then wx.sound:Stop() end
    if wx.frame then wx.frame.Visible = false end
    wx.snap, wx.atmo, wx.atmoOwn, wx.atmoSave, wx.cloud, wx.cloudOwn, wx.cloudSave, wx.cc = nil, nil, nil, nil, nil, nil, nil, nil
    wx.pr, wx.active = nil, 0
end

function T.wxLight()
    local wx = T.WX
    local pr, k, s = wx.pr, wx.k, wx.snap
    if not (pr and s) then return end
    local f = math.clamp(1 - (1 - pr.bright) * k, 0.15, 1)
    if wx.atmo and wx.atmo.Parent then
        wx.atmo.Density = math.clamp(pr.adens * (0.6 + 0.4 * k), 0, 1)
        wx.atmo.Color = pr.acol
        wx.atmo.Decay = pr.acol
        wx.atmo.Haze = pr.haze
        wx.atmo.Glare = 0
        wx.atmo.Offset = pr.fogEnd and 0.25 or 0
    end
    if wx.cloud and wx.cloud.Parent then
        wx.cloud.Cover = math.clamp(pr.cover * (0.6 + 0.4 * k), 0, 1)
        wx.cloud.Density = math.clamp(pr.dens * (0.6 + 0.4 * k), 0, 1)
        wx.cloud.Color = pr.ccol
    end
    if wx.cc and wx.cc.Parent then
        wx.cc.Brightness = pr.cb * k
        wx.cc.Saturation = pr.sat * k
        wx.cc.TintColor = pr.tint
        wx.cc.Contrast = 0.04 * k
    end
    if not S.fullbright then
        Lighting.Brightness = s.Brightness * f
        Lighting.Ambient = s.Ambient:Lerp(Color3.fromRGB(70, 75, 85), math.clamp((1 - f) * 0.9, 0, 0.85))
        Lighting.OutdoorAmbient = s.OutdoorAmbient:Lerp(Color3.fromRGB(70, 75, 85), math.clamp((1 - f) * 0.9, 0, 0.85))
    end
    if pr.fogEnd then
        Lighting.FogEnd = math.clamp(pr.fogEnd / k, 60, 1e5)
        Lighting.FogStart = 0
        Lighting.FogColor = pr.acol
    end
end

function T.wxTod()
    if S.todOn then
        T.wxSnap()
        if Lighting.ClockTime ~= S.tod then Lighting.ClockTime = S.tod end
    end
end

function T.wxOverlay()
    local wx = T.WX
    local pr, k = wx.pr, wx.k
    local want = 0
    if pr and pr.rain then want = (pr.rain == 2) and 150 or 90 end
    if pr and pr.snow then want = 70 end
    want = math.min(220, math.floor(want * math.clamp(k, 0.4, 1.6)))
    if want == 0 then
        if wx.frame then wx.frame.Visible = false end
        wx.active = 0
        return
    end
    if not (wx.frame and wx.frame.Parent) then
        local fr = Instance.new("Frame")
        fr.Name = "RIPX_WX"
        fr.Size = UDim2.new(1, 0, 1, 0)
        fr.BackgroundTransparency = 1
        fr.ClipsDescendants = true
        fr.ZIndex = 1
        fr.Parent = T.overlay()
        wx.frame = fr
        wx.pool, wx.poolKind = {}, nil
    end
    wx.frame.Visible = true
    local kind = pr.snow and "snow" or "rain"
    if wx.poolKind ~= kind then
        for _, d in ipairs(wx.pool) do d.f:Destroy() end
        wx.pool, wx.poolKind = {}, kind
    end
    local sz = wx.frame.AbsoluteSize
    for i = #wx.pool + 1, want do
        local f = Instance.new("Frame")
        f.BorderSizePixel = 0
        f.ZIndex = 2
        local d = { f = f, x = T.rf(0, math.max(1, sz.X)), y = T.rf(0, math.max(1, sz.Y)) }
        if kind == "rain" then
            f.Size = UDim2.fromOffset(2, math.floor(T.rf(14, 26)))
            f.BackgroundColor3 = Color3.fromRGB(205, 215, 230)
            f.BackgroundTransparency = T.rf(0.35, 0.65)
            f.Rotation = 12
            d.v = T.rf(650, 1000)
        else
            local s = math.floor(T.rf(3, 7))
            f.Size = UDim2.fromOffset(s, s)
            f.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            f.BackgroundTransparency = T.rf(0.1, 0.45)
            Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
            d.v = T.rf(40, 110)
            d.w = T.rf(1, 2.4)
        end
        f.Parent = wx.frame
        wx.pool[i] = d
    end
    for i = 1, #wx.pool do wx.pool[i].f.Visible = (i <= want) end
    wx.active = want
end

function T.wxBolt()
    local wx = T.WX
    local o = T.overlay()
    if not (wx.flash and wx.flash.Parent) then
        local fl = Instance.new("Frame")
        fl.Name = "RIPX_FLASH"
        fl.Size = UDim2.new(1, 0, 1, 0)
        fl.BackgroundColor3 = Color3.fromRGB(235, 240, 255)
        fl.BackgroundTransparency = 1
        fl.BorderSizePixel = 0
        fl.ZIndex = 5
        fl.Parent = o
        wx.flash = fl
    end
    local fl = wx.flash
    fl.BackgroundTransparency = 0.25
    Tween:Create(fl, TweenInfo.new(0.18), { BackgroundTransparency = 0.7 }):Play()
    task.delay(0.2, function()
        if not fl.Parent then return end
        fl.BackgroundTransparency = 0.4
        Tween:Create(fl, TweenInfo.new(0.45), { BackgroundTransparency = 1 }):Play()
    end)
    if not S.fullbright then Lighting.Brightness = (wx.snap and wx.snap.Brightness or 2) + 1.5 end
end

function T.wxSound()
    local wx = T.WX
    local id = tostring(S.wxSound or ""):match("%d+")
    if id and wx.pr and wx.pr.rain then
        if not (wx.sound and wx.sound.Parent) then
            local sn = Instance.new("Sound")
            sn.Name = "RIPX_RAIN"
            sn.Looped = true
            sn.Parent = GUI
            wx.sound = sn
        end
        wx.sound.SoundId = "rbxassetid://" .. id
        wx.sound.Volume = math.clamp(0.25 + 0.15 * wx.k, 0, 1)
        if not wx.sound.IsPlaying then wx.sound:Play() end
    elseif wx.sound then
        wx.sound:Stop()
    end
end

function T.applyWeather()
    local wx = T.WX
    T.wxRestore()
    local pr = WX_PRESETS[S.weather]
    if pr then
        T.wxSnap()
        wx.pr = pr
        wx.k = 0.4 + 1.2 * S.weatherInt
        local at = Lighting:FindFirstChildOfClass("Atmosphere")
        if at then
            wx.atmo, wx.atmoOwn = at, false
            wx.atmoSave = { Density = at.Density, Color = at.Color, Decay = at.Decay, Haze = at.Haze,
                Glare = at.Glare, Offset = at.Offset }
        else
            at = Instance.new("Atmosphere"); at.Name = "RIPX_ATMO"; at.Parent = Lighting
            wx.atmo, wx.atmoOwn = at, true
        end
        local terrain = workspace:FindFirstChildOfClass("Terrain") or workspace.Terrain
        if terrain then
            local cl = terrain:FindFirstChildOfClass("Clouds")
            if cl then
                wx.cloud, wx.cloudOwn = cl, false
                wx.cloudSave = { Cover = cl.Cover, Density = cl.Density, Color = cl.Color }
            else
                cl = Instance.new("Clouds"); cl.Name = "RIPX_CLOUDS"; cl.Parent = terrain
                wx.cloud, wx.cloudOwn = cl, true
            end
        end
        local cc = Instance.new("ColorCorrectionEffect")
        cc.Name = "RIPX_CC"
        cc.Parent = Lighting
        wx.cc = cc
        wx.nextBolt = os.clock() + 3
        T.wxLight()
        T.wxOverlay()
        T.wxSound()
    end
    T.wxTod()
    if S.weather ~= "Açık" then T.notify("Hava: " .. tostring(S.weather), "info") end
end

-- 0.25 sn'de bir (extraStep): oyun ışığı geri ayarlarsa yeniden uygula + şimşek
function T.wxStep()
    local wx = T.WX
    if wx.pr then
        T.wxLight()
        if wx.pr.bolt and os.clock() >= wx.nextBolt then
            wx.nextBolt = os.clock() + T.rf(4, 12)
            T.wxBolt()
        end
    end
    T.wxTod()
    if S.fullbright then T.applyFullbright(true) end
    if S.infZoom then T.zoomStep() end
end

-- yağmur / kar animasyonu (her kare, yalnızca aktifken)
T.conn(function() return RunService.RenderStepped:Connect(function(dt)
    local wx = T.WX
    if wx.active == 0 or not (wx.frame and wx.frame.Visible) then return end
    dt = math.min(dt, 0.1)
    local sz = wx.frame.AbsoluteSize
    local W_, H_ = math.max(1, sz.X), math.max(1, sz.Y)
    local snow = (wx.poolKind == "snow")
    local now = os.clock()
    for i = 1, wx.active do
        local d = wx.pool[i]
        if d then
            d.y = d.y + d.v * dt
            if snow then d.x = d.x + math.sin(now * d.w + i) * 25 * dt
            else d.x = d.x - 190 * dt end
            if d.y > H_ + 24 or d.x < -24 then
                d.y = -24
                d.x = T.rf(0, W_ + 120)
            end
            d.f.Position = UDim2.fromOffset(d.x, d.y)
        end
    end
end) end)

---------------------------------------------------------------- 18. FEATURE MANAGER
function T.regFeature(id, startFn, stopFn, requires)
    FEATURES[id] = { isRunning = false, start = startFn, stop = stopFn, requires = requires }
end

function T.depsOk(f)
    for _, r in ipairs(f.requires or {}) do
        if r == "vehicle" and not vehicle then return false, "araç gerekli" end
        if r == "char" and not T.alive() then return false, "karakter gerekli" end
    end
    return true
end

-- çakışma tablosu: iki özellik aynı anda açıksa birbirini bozar
T.CONFLICTS = {
    { "fling", "fly", "Fling konumu sürekli değiştirir, Fly ezilir" },
    { "fling", "spin", "Fling ve Spin aynı araç dönüşünü kullanır" },
    { "fling", "route", "Fling rota hareketini bozar" },
    { "fling", "freecam", "Freecam sırasında fling hedefi izlenemez" },
    { "route", "fly", "Rota aktifken Fly girdileri yok sayılır" },
    { "freecam", "fly", "Freecam açıkken Fly girdileri kamerayı yönetir" },
    { "route", "freecam", "Freecam rota takibini zorlaştırır" },
}

function T.isActive(name)
    if name == "fly" then return S.fly end
    if name == "spin" then return S.spin end
    if name == "noclip" then return S.noclip end
    if name == "freecam" then return S.freecam end
    if name == "route" then return routeJob ~= nil end
    if name == "fling" then return S.flingOn or os.clock() < burstUntil end
    return false
end

function T.findConflicts(only)
    local out = {}
    for _, c in ipairs(T.CONFLICTS) do
        if (not only or only == c[1] or only == c[2]) and T.isActive(c[1]) and T.isActive(c[2]) then
            table.insert(out, string.format("%s + %s: %s", c[1], c[2], c[3]))
        end
    end
    return out
end

function T.checkConflicts(only)
    local list = T.findConflicts(only)
    for _, s in ipairs(list) do T.notify("Çakışma — " .. s, "warn") end
    return list
end

-- S durumunu ve toggle görünümünü gerçek durumla eşitler
setFeature = function(id, on)
    on = on and true or false
    local f = FEATURES[id]
    if not f then
        T.logErr("setFeature", "bilinmeyen özellik: " .. tostring(id))
        T.notify("Bilinmeyen özellik: " .. tostring(id), "err")
        return false
    end
    local key = FEATURE_KEY[id]
    local function sync(v)
        if key then
            T.setState(key, v)
            local r = TOGGLE_RENDER[key]
            if r then pcall(r) end
        end
        if SHELL and SHELL.miniRefresh then pcall(SHELL.miniRefresh) end
    end
    if on == f.isRunning then sync(on) return true end
    if on then
        local ok, why = T.depsOk(f)
        if not ok then T.notify(id .. ": " .. why, "warn"); sync(false) return false end
    end
    local ok, err = pcall(on and f.start or f.stop)
    if not ok then
        T.logErr(id, err)
        pcall(on and f.stop or f.start)
        sync(f.isRunning)
        T.notify(id .. " başlatılamadı", "err")
        return false
    end
    f.isRunning = on
    sync(on)
    if on then T.checkConflicts(id) end
    return true
end

function T.killAllFeatures(except)
    local ids = {}
    for id in pairs(FEATURES) do
        if not (except and except[id]) then table.insert(ids, id) end
    end
    for _, id in ipairs(ids) do setFeature(id, false) end
end

---------------------------------------------------------------- 19. ACİL DURDURMA
-- bildirimsiz sıfırlama (emergency ve güvenli respawn kullanır)
function T.quiesce()
    T.killAllFeatures({ antiafk = true, perf = true })
    for _, k in ipairs({ "fly", "noclip", "spin", "esp", "vfly", "freecam" }) do T.setState(k, false) end
    burstUntil = 0
    flingTarget = nil
    abortRoute(nil)
    table.clear(DIRS)
    JOY = Vector2.zero
    JOY_ACTIVE = false
    T.flyVel = Vector3.zero
    T.restorePlat()
    setVehNoCollide(false)
    pcall(function() T.carCollide(false) end)
    T.restoreVel()
    flingHome = nil
    if alarmSound then alarmSound:Stop() end
    S.flingOn = false
    T.refreshControls()
    if SHELL and SHELL.miniRefresh then pcall(SHELL.miniRefresh) end
end

emergency = function()
    T.quiesce()
    T.applyFullbright(false)
    T.setState("fullbright", false)
    T.refreshControls()
    T.notify("ACİL DURDURMA — tüm sistemler sıfırlandı", "err")
end

---------------------------------------------------------------- 20. RESPAWN
function T.onCharacter(char)
    task.wait(0.4)
    burstUntil = 0
    flingHome = nil
    origPlat = {}
    table.clear(savedVel)
    table.clear(DIRS)
    abortRoute(nil)
    T.jpApplied = false
    T.walkApplied = false
    if T.pendingCF then
        local cf = T.pendingCF
        T.pendingCF = nil
        local r = char and char:WaitForChild("HumanoidRootPart", 5)
        if r then
            task.wait(0.25)
            r.CFrame = cf
            T.notify("Konuma dönüldü", "ok")
        end
        return
    end
    local r = char and char:FindFirstChild("HumanoidRootPart")
    if r and vehicle and vehicle.Parent then
        pcall(function() r.CFrame = CFrame.new(vehicle:GetPivot().Position + Vector3.new(0, 4, 0)) end)
    end
end

---------------------------------------------------------------- 21. JOYSTICK
function T.buildJoystick()
    local pad = T.mk("Frame", {
        Size = UDim2.fromOffset(110, 110), Position = UDim2.new(0, 18, 1, -140 - SAFE_TOP),
        BackgroundTransparency = 0.6, Visible = false, ZIndex = 700,
    }, GUI)
    T.bindTheme(pad, "BackgroundColor3", "PANEL")
    Instance.new("UICorner", pad).CornerRadius = UDim.new(1, 0)
    local knob = T.mk("Frame", {
        Size = UDim2.fromOffset(46, 46), Position = UDim2.new(0.5, -23, 0.5, -23),
        BackgroundTransparency = 0.2, ZIndex = 701,
    }, pad)
    T.bindTheme(knob, "BackgroundColor3", "ACC")
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local function reset()
        JOY = Vector2.zero
        JOY_ACTIVE = false
        JOY_ID = nil
        knob.Position = UDim2.new(0.5, -23, 0.5, -23)
    end

    pad.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch then JOY_ID = i; JOY_ACTIVE = true end
    end)
    T.conn(function() return UIS.InputChanged:Connect(function(i)
        if not JOY_ACTIVE or i ~= JOY_ID then return end
        local center = pad.AbsolutePosition + pad.AbsoluteSize / 2
        local d = Vector2.new(i.Position.X, i.Position.Y) - center
        local m = math.min(d.Magnitude, pad.AbsoluteSize.X / 2)
        local n = d.Magnitude > 0 and d.Unit or Vector2.zero
        JOY = n * (m / (pad.AbsoluteSize.X / 2))
        knob.Position = UDim2.new(0.5, -23 + n.X * m, 0.5, -23 + n.Y * m)
    end) end)
    T.conn(function() return UIS.InputEnded:Connect(function(i)
        if i == JOY_ID then reset() end
    end) end)

    STATE_WATCHERS.fly = function(v)
        pad.Visible = (v and UIS.TouchEnabled) and true or false
        if not v then reset() end
    end
    return pad
end

---------------------------------------------------------------- 22. SELF TEST
function T.selfTest()
    local results = {}
    local function check(name, cond)
        table.insert(results, (cond and "OK " or "FAIL ") .. name)
        if not cond then T.logErr("selftest", name) end
    end
    check("clampNum üst sınır", T.clampNum(9999, 0, 100) == 100)
    check("clampNum nan", T.clampNum(0 / 0, 5, 100) == 5)
    check("clampNum nil", T.clampNum(nil, 5, 100) == nil)
    check("flatDir dik", T.flatDir(Vector3.new(0, -1, 0)).Magnitude == 0)
    check("flatDir yatay", math.abs(T.flatDir(Vector3.new(0, 0, -5)).Magnitude - 1) < 1e-6)
    check("isVec3", T.isVec3(Vector3.one) and not T.isVec3(CFrame.new()))
    local down = CFrame.lookAt(Vector3.zero, Vector3.new(0, -1, 0) + Vector3.new(0, 0, -0.001))
    check("camForward aşağı bakış", T.camForward(down).Magnitude > 0.9)
    local saved = points
    points = { Vector3.zero, "x" }
    check("validPoints tip hatası", select(1, T.validPoints()) == false)
    points = {}
    check("validPoints boş", select(1, T.validPoints()) == false)
    points = saved
    local oldS = S.flySpeed
    T.setState("flySpeed", 1e9)
    check("setState sınır", S.flySpeed == LIMITS.flySpeed[2])
    T.setState("flySpeed", oldS)
    check("tema tablosu", THEMES[S.theme] ~= nil)
    local ok = 0
    for _, r in ipairs(results) do if r:sub(1, 2) == "OK" then ok = ok + 1 end end
    return ok, #results, results
end

---------------------------------------------------------------- 22.5 ARAÇ KUTUSU (T)
function T.t(tr, en) return S.lang == "en" and en or tr end

function T.every(name, iv)
    local now = os.clock()
    local last = T.timers[name]
    if not last then T.timers[name] = now return false end
    if now - last >= iv then T.timers[name] = now return true end
    return false
end

function T.pushHist(a, v)
    a[#a + 1] = v
    if #a > 60 then table.remove(a, 1) end
end

-- ---------- performans örnekleme / grafikler / bağlantı / bellek
function T.sample()
    local now = os.clock()
    T.frames = T.frames + 1
    T.lastSample = T.lastSample or now
    T.t0 = T.t0 or now
    local el = now - T.lastSample
    if el < 1 then return end
    T.lastSample = now
    local fps = T.frames / el
    T.frames = 0
    local ping, mem, recv, send = 0, 0, 0, 0
    pcall(function() ping = Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
    pcall(function() mem = Stats:GetTotalMemoryUsageMb() end)
    pcall(function() recv = Stats.DataReceiveKbps; send = Stats.DataSendKbps end)
    T.pushHist(T.fpsH, fps); T.pushHist(T.pingH, ping); T.pushHist(T.memH, mem)
    T.last = { fps = fps, ping = ping, mem = mem }

    if S.lowFpsWarn and now - T.t0 > 6 and fps < S.lowFpsLimit and now - T.lastWarn > 10 then
        T.lastWarn = now
        T.notify(T.t("Düşük FPS: ", "Low FPS: ") .. math.floor(fps), "warn")
    end

    if SHELL and SHELL.MAIN.Visible then
        if UIREF.gFps then UIREF.gFps.set(T.fpsH, 120, string.format("%.0f", fps)) end
        if UIREF.tiles then
            UIREF.tiles.set(1, string.format("%.0f", fps), fps >= 50 and "OK" or (fps >= 30 and "WARN" or "ACC"))
            UIREF.tiles.set(2, string.format("%.0f ms", ping), ping < 120 and "OK" or (ping < 250 and "WARN" or "ACC"))
            UIREF.tiles.set(3, string.format("%.0f MB", mem), "INFO")
        end
        if UIREF.gMem then
            local hi = 100
            for _, v in ipairs(T.memH) do if v > hi then hi = v end end
            UIREF.gMem.set(T.memH, hi, string.format("%.0f MB", mem))
        end
        if UIREF.gPing then
            local mx = 100
            for _, v in ipairs(T.pingH) do if v > mx then mx = v end end
            UIREF.gPing.set(T.pingH, mx, string.format("%.0f ms", ping))
        end
        if UIREF.mem then
            local lo, hi = mem, mem
            for _, v in ipairs(T.memH) do lo = math.min(lo, v); hi = math.max(hi, v) end
            UIREF.mem.Text = string.format("%s: %.0f MB (min %.0f / max %.0f)", T.t("İstemci belleği", "Client memory"), mem, lo, hi)
        end
        if UIREF.net then
            local st = ping < 120 and T.t("İyi", "Good") or (ping < 250 and T.t("Orta", "Fair") or T.t("Kötü", "Poor"))
            UIREF.net.Text = string.format("%s: %s | Ping %.0f ms | ↓%.0f ↑%.0f KB/s", T.t("Bağlantı", "Connection"), st, ping, recv, send)
        end
        if UIREF.res then UIREF.res.Text = T.resText() end
    end
end

function T.resText()
    local run, total, esp = 0, 0, 0
    for _, f in pairs(FEATURES) do
        total = total + 1
        if f.isRunning then run = run + 1 end
    end
    for _ in pairs(espCache) do esp = esp + 1 end
    return string.format("%s: %d | %s: %d/%d | Toast: %d | ESP: %d | UI: %d",
        T.t("Bağlantı", "Conns"), #CONNS, T.t("Modül", "Modules"), run, total, #liveToasts, esp, #SCALED + #THEMED)
end

-- ---------- performans modu
function T.perf(on)
    if on then
        if T.perfSaved then return end
        local sv = { shadows = Lighting.GlobalShadows, fx = {}, parts = {} }
        T.perfSaved = sv
        Lighting.GlobalShadows = false
        if S.perfLevel >= 2 then
            pcall(function()
                sv.q = settings().Rendering.QualityLevel
                settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
            end)
        end
        if S.perfLevel >= 3 then
            pcall(function() sv.deco = workspace.Terrain.Decoration; workspace.Terrain.Decoration = false end)
        end
        for _, e in ipairs(Lighting:GetChildren()) do
            if e:IsA("PostEffect") and e.Enabled then e.Enabled = false; table.insert(sv.fx, e) end
        end
        task.spawn(function()
            if S.perfLevel < 2 then return end
            local n = 0
            for _, d in ipairs(workspace:GetDescendants()) do
                if T.perfSaved ~= sv then return end
                if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Smoke")
                    or d:IsA("Fire") or d:IsA("Sparkles") then
                    if d.Enabled then d.Enabled = false; table.insert(sv.parts, d) end
                end
                n = n + 1
                if n % 400 == 0 then task.wait() end
            end
        end)
    else
        local sv = T.perfSaved
        if not sv then return end
        T.perfSaved = nil
        Lighting.GlobalShadows = sv.shadows
        pcall(function() if sv.deco ~= nil then workspace.Terrain.Decoration = sv.deco end end)
        pcall(function() if sv.q then settings().Rendering.QualityLevel = sv.q end end)
        for _, e in ipairs(sv.fx) do if e.Parent then e.Enabled = true end end
        for _, d in ipairs(sv.parts) do if d.Parent then d.Enabled = true end end
    end
end

-- ---------- koordinat kaydedici / waypoint / hareket geçmişi
function T.curPos()
    if vehicle and vehicle.Parent then return vehicle:GetPivot().Position end
    local r = T.hrp()
    return r and r.Position
end

function T.tp(pos)
    if vehicle and vehicle.Parent then
        vehicle:PivotTo(CFrame.new(pos + Vector3.new(0, 3, 0)) * vehicle:GetPivot().Rotation)
        T.zeroVel()
    else
        local r = T.hrp()
        if r then r.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0)) end
    end
end

function T.refreshCoords()
    local list = UIREF.coordList
    if not (list and list.Parent) then return end
    for _, c in ipairs(list:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
    for i, c in ipairs(T.coords) do
        local p = c.pos
        W.addLine(list, string.format("%d. %s (%.0f, %.0f, %.0f)", i, c.name, p.X, p.Y, p.Z), "W", function() T.tp(p) end, i)
    end
end

function T.rebuildWp()
    if T.wp then T.wp:Destroy(); T.wp = nil end
    if not S.waypointShow then return end
    local f = Instance.new("Folder")
    f.Name = "RIPX_WP"
    f.Parent = workspace
    T.wp = f
    for _, c in ipairs(T.coords) do
        local p = Instance.new("Part")
        p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
        p.Material = Enum.Material.Neon; p.Color = COL.ACC; p.Transparency = 0.35
        p.Size = Vector3.new(0.6, 40, 0.6)
        p.CFrame = CFrame.new(c.pos + Vector3.new(0, 20, 0))
        p.Parent = f
        local bb = Instance.new("BillboardGui")
        bb.Size = UDim2.fromOffset(150, 26); bb.StudsOffset = Vector3.new(0, 22, 0)
        bb.AlwaysOnTop = true; bb.Adornee = p; bb.Parent = p
        local lb = Instance.new("TextLabel", bb)
        lb.Size = UDim2.new(1, 0, 1, 0); lb.BackgroundTransparency = 1
        lb.Font = Enum.Font.ArialBold; lb.TextSize = 13; lb.TextColor3 = Color3.new(1, 1, 1)
        lb.TextStrokeTransparency = 0.3; lb.Text = c.name
        c.label = lb
    end
end

function T.saveCoord(name)
    local base = T.curPos()
    if not base then T.notify("Konum yok", "warn") return end
    name = name or ("K" .. (#T.coords + 1))
    table.insert(T.coords, { name = name, pos = base })
    T.refreshCoords()
    T.rebuildWp()
    T.notify("Konum kaydedildi", "ok")
end

function T.wpLabels()
    if not T.wp then return end
    local base = T.curPos()
    if not base then return end
    for _, c in ipairs(T.coords) do
        if c.label and c.label.Parent then
            c.label.Text = string.format("%s %.0fm", c.name, (c.pos - base).Magnitude)
        end
    end
end

function T.histStep()
    local p = T.curPos()
    if not p then return end
    local last = T.hist[#T.hist]
    if last and (last.pos - p).Magnitude < 3 then return end
    table.insert(T.hist, { t = T.stamp(), pos = p })
    if #T.hist > 30 then table.remove(T.hist, 1) end
end

function T.refreshHist()
    local list = UIREF.histList
    if not (list and list.Parent) then return end
    for _, c in ipairs(list:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
    for i = #T.hist, math.max(1, #T.hist - 9), -1 do
        local h = T.hist[i]
        W.addLine(list, string.format("[%s] %.0f, %.0f, %.0f", h.t, h.pos.X, h.pos.Y, h.pos.Z), "W", function() T.tp(h.pos) end, #T.hist - i)
    end
end

-- ---------- bilgi paneli / görünüm / zıplama
function T.infoText()
    local r, h = T.hrp(), T.hum()
    if not (r and h) then return T.t("Karakter yok", "No character") end
    local p = r.Position
    local st = tostring(h:GetState()):gsub("Enum.HumanoidStateType.", "")
    return string.format("%s: %.0f st/s\n%s: %.0f, %.0f, %.0f\n%s: %s | HP %.0f/%.0f\n%s: %s",
        T.t("Hız", "Speed"), T.curSpeed, T.t("Konum", "Position"), p.X, p.Y, p.Z,
        T.t("Durum", "State"), st, h.Health, h.MaxHealth,
        T.t("Araç", "Vehicle"), vehicle and vehicle.Name or "—")
end

function T.appearText()
    local h = T.hum()
    if not h then return "—" end
    local animator = h:FindFirstChildOfClass("Animator")
    local tracks = animator and #animator:GetPlayingAnimationTracks() or 0
    local acc = 0
    for _, c in ipairs(LP.Character:GetChildren()) do if c:IsA("Accessory") then acc = acc + 1 end end
    return string.format("Rig: %s | %s: %d | %s: %d | HipHeight: %.1f",
        h.RigType.Name, T.t("Animasyon", "Animations"), tracks, T.t("Aksesuar", "Accessories"), acc, h.HipHeight)
end

function T.jumpStep()
    local h = T.hum()
    if not h then return end
    if S.jumpOn then
        if not T.jpApplied then T.jpOrig = h.JumpPower; T.jpOrigUse = h.UseJumpPower; T.jpApplied = true end
        h.UseJumpPower = true
        h.JumpPower = S.jumpPower
    elseif T.jpApplied then
        h.JumpPower = T.jpOrig or 50
        h.UseJumpPower = T.jpOrigUse ~= false
        T.jpApplied = false
    end
end

function T.buildHud()
    local l = Instance.new("TextLabel")
    l.Name = "SpeedHud"
    l.Size = UDim2.fromOffset(160, 24)
    l.AnchorPoint = Vector2.new(0.5, 0)
    l.Position = UDim2.new(0.5, 0, 0, 6 + SAFE_TOP)
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.ArialBold
    l.TextSize = 18
    l.TextColor3 = Color3.new(1, 1, 1)
    l.TextStrokeTransparency = 0.3
    l.Visible = false
    l.ZIndex = 600
    l.Parent = GUI
    UIREF.hud = l
end

-- ---------- freecam
function T.freecamStart()
    local c = T.cam()
    if not c then error("kamera yok") end
    local fc = T.fc
    fc.saved = { type = c.CameraType, subj = c.CameraSubject }
    local h = T.hum()
    if h then fc.ws = h.WalkSpeed; h.WalkSpeed = 0 end
    local look = c.CFrame.LookVector
    fc.yaw = math.atan2(-look.X, -look.Z)
    fc.pitch = math.asin(math.clamp(look.Y, -1, 1))
    fc.pos = c.CFrame.Position
    c.CameraType = Enum.CameraType.Scriptable
    T.notify("Freecam açık", "ok")
end

function T.freecamStop()
    local c, fc = T.cam(), T.fc
    if c then
        c.CameraType = Enum.CameraType.Custom
        local h = T.hum()
        c.CameraSubject = (h or (fc.saved and fc.saved.subj))
    end
    local h = T.hum()
    if h and fc.ws then h.WalkSpeed = fc.ws end
    UIS.MouseBehavior = Enum.MouseBehavior.Default
    fc.saved, fc.ws, fc.pos = nil, nil, nil
    T.notify("Freecam kapalı", "info")
end

function T.freecamStep(dt)
    if not S.freecam then return end
    local c, fc = T.cam(), T.fc
    if not c or not fc.pos then return end
    dt = math.min(dt, 0.1)
    if c.CameraType ~= Enum.CameraType.Scriptable then c.CameraType = Enum.CameraType.Scriptable end
    if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        UIS.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
        local d = UIS:GetMouseDelta()
        fc.yaw = fc.yaw - d.X * 0.004
        fc.pitch = math.clamp(fc.pitch - d.Y * 0.004, -1.5, 1.5)
    else
        UIS.MouseBehavior = Enum.MouseBehavior.Default
    end
    local rot = CFrame.fromOrientation(fc.pitch, fc.yaw, 0)
    local v = Vector3.zero
    if DIRS.f then v += rot.LookVector end
    if DIRS.b then v -= rot.LookVector end
    if DIRS.r then v += rot.RightVector end
    if DIRS.l then v -= rot.RightVector end
    if DIRS.u then v += Vector3.yAxis end
    if DIRS.d then v -= Vector3.yAxis end
    if JOY_ACTIVE then v += rot.LookVector * (-JOY.Y) + rot.RightVector * JOY.X end
    if v.Magnitude > 0 then fc.pos = fc.pos + v.Unit * S.freecamSpeed * dt end
    c.CFrame = CFrame.new(fc.pos) * rot
    c.Focus = c.CFrame
end

function T.hookInput()
    T.conn(function() return RunService.RenderStepped:Connect(function(dt)
        T.safe("freecam", T.freecamStep, dt)
    end) end)
    T.conn(function() return UIS.InputChanged:Connect(function(i)
        if S.freecam and i.UserInputType == Enum.UserInputType.Touch and i ~= JOY_ID then
            T.fc.yaw = T.fc.yaw - i.Delta.X * 0.005
            T.fc.pitch = math.clamp(T.fc.pitch - i.Delta.Y * 0.005, -1.5, 1.5)
        end
    end) end)
end

-- ---------- güvenli yeniden doğma
function T.safeRespawn()
    local r, h = T.hrp(), T.hum()
    if not (r and h) then T.notify("Karakter hazır değil", "warn") return end
    T.pendingCF = r.CFrame
    T.quiesce()
    T.notify("Güvenli yeniden doğma...", "info")
    h.Health = 0
end

-- ---------- denetimler
function T.health()
    local p = {}
    if not (GUI and GUI.Parent) then table.insert(p, "GUI yok") end
    if not SHELL then table.insert(p, "SHELL yok (UI derlenmemiş)") end
    if not consoleList then table.insert(p, "konsol listesi yok") end
    for id, f in pairs(FEATURES) do
        local key = FEATURE_KEY[id]
        if key and S[key] ~= f.isRunning then table.insert(p, id .. ": durum senkron değil") end
        local ok, why = T.depsOk(f)
        if f.isRunning and not ok then table.insert(p, id .. ": bağımlılık eksik (" .. why .. ")") end
        if not f.start or not f.stop then table.insert(p, id .. ": modül eksik") end
    end
    if vehicle then
        if not mainPart then table.insert(p, "araç: ana parça yok") end
        if #vehParts == 0 then table.insert(p, "araç: parça listesi boş") end
        local dead = 0
        for _, x in ipairs(vehParts) do if not x.Parent then dead = dead + 1 end end
        if dead > 0 then table.insert(p, "araç: " .. dead .. " parça yok olmuş") end
    end
    if routeJob and not T.validRoute() then table.insert(p, "rota durumu bozuk") end
    for i, pt in ipairs(points) do
        if not T.isVec3(pt) then table.insert(p, "rota noktası " .. i .. " geçersiz") end
    end
    for k in pairs(DEFAULTS) do
        if S[k] == nil then table.insert(p, "eksik ayar: " .. k) end
    end
    return p
end

function T.copy(txt)
    local fn = setclipboard or toclipboard
    if type(fn) == "function" then return (pcall(fn, txt)) end
    return false
end

function T.report()
    local lines = {
        "RIPX " .. VERSION, "PlaceId: " .. tostring(game.PlaceId), "Zaman: " .. T.stamp(),
        "Dokunmatik: " .. tostring(IS_TOUCH), "Araç: " .. (vehicle and vehicle.Name or "yok"), "",
        "-- Özellikler --",
    }
    for id, f in pairs(FEATURES) do table.insert(lines, id .. " = " .. tostring(f.isRunning)) end
    table.insert(lines, "")
    table.insert(lines, "-- Durum denetimi --")
    local hp = T.health()
    if #hp == 0 then table.insert(lines, "sorun yok") end
    for _, s in ipairs(hp) do table.insert(lines, s) end
    table.insert(lines, "")
    table.insert(lines, "-- Hatalar (son 30) --")
    for i = 1, math.min(30, #ERRORS) do
        local e = ERRORS[i]
        table.insert(lines, string.format("[%s] %s — %s", e.t, e.src, e.msg))
    end
    return table.concat(lines, "\n")
end

T.UPDATE_URL = ""  -- örn. ham dosya adresi; içinde VERSION = "v4.1" geçmeli
function T.checkUpdate()
    if T.UPDATE_URL == "" then T.notify("Güncelleme adresi ayarlanmamış", "warn") return end
    task.spawn(function()
        local ok, body = pcall(function() return game:HttpGet(T.UPDATE_URL) end)
        if not ok or type(body) ~= "string" then T.notify("Güncelleme kontrolü başarısız", "err") return end
        local latest = body:match('VERSION%s*=%s*"(v[%d%.]+)"') or body:match("^%s*(v[%d%.]+)")
        if not latest then T.notify("Sürüm okunamadı", "warn") return end
        if latest ~= VERSION then T.notify("Yeni sürüm: " .. latest .. " (şu an " .. VERSION .. ")", "warn")
        else T.notify("Sürüm güncel", "ok") end
    end)
end

function T.cleanup()
    local n = 0
    for _, c in ipairs(GUI:GetChildren()) do
        if (c.Name == "RIPX_HL" or c.Name == "RIPX_TAG") and (not c.Adornee or not c.Adornee.Parent) then
            c:Destroy(); n = n + 1
        elseif c:IsA("Sound") and c ~= alarmSound and not c.IsPlaying then
            c:Destroy(); n = n + 1
        end
    end
    for pl in pairs(espCache) do
        if not pl.Parent then T.espClean(pl) end
    end
    T.pruneList(SCALED); T.pruneList(THEMED); T.pruneList(REPAINT); T.pruneList(LANG_ITEMS); T.pruneList(SEARCH)
    T.notify("Temizlik tamam", "ok")
    return n
end

function T.moduleLines()
    local out = {}
    for _, id in ipairs(T.MODULES) do
        local f = FEATURES[id]
        if f then
            local ok, why = T.depsOk(f)
            table.insert(out, string.format("%s %s — %s", f.isRunning and "●" or "○", id,
                f.isRunning and T.t("çalışıyor", "running") or (ok and T.t("durdu", "stopped") or why)))
        end
    end
    return out
end
T.MODULES = { "fly", "vfly", "noclip", "spin", "carfling", "freecam", "esp", "perf", "antiafk" }

-- ---------- komut konsolu
function T.out(msg)
    T.pushConsole({ t = T.stamp(), src = "cmd", msg = tostring(msg) })
end

function T.flag(a, cur)
    a = a and a:lower()
    if a == "on" or a == "1" or a == "aç" or a == "ac" or a == "true" then return true end
    if a == "off" or a == "0" or a == "kapat" or a == "false" then return false end
    return not cur
end

function T.findPlayer(part)
    part = (part or ""):lower()
    if part == "" then return nil end
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP and (pl.Name:lower():find(part, 1, true) or pl.DisplayName:lower():find(part, 1, true)) then return pl end
    end
end

function T.numArg(a, name)
    local n = tonumber(a)
    if not n then T.out(name .. ": " .. T.t("sayı gerekli", "number required")) end
    return n
end

T.CMDS = {
    help = { "komut listesi", function()
        local n = {}
        for k in pairs(T.CMDS) do n[#n + 1] = k end
        table.sort(n)
        T.out(table.concat(n, ", "))
    end },
    fly = { "fly [on|off]", function(a) setFeature("fly", T.flag(a[1], S.fly)) end },
    noclip = { "noclip [on|off]", function(a) setFeature("noclip", T.flag(a[1], S.noclip)) end },
    spin = { "spin [on|off]", function(a) setFeature("spin", T.flag(a[1], S.spin)) end },
    freecam = { "freecam [on|off]", function(a) setFeature("freecam", T.flag(a[1], S.freecam)) end },
    perf = { "perf [on|off]", function(a) setFeature("perf", T.flag(a[1], S.perfMode)) end },
    carfling = { "carfling [on|off]", function(a) setFeature("carfling", T.flag(a[1], S.carFlingOn)) end },
    esp = { "esp [on|off]", function(a) setFeature("esp", T.flag(a[1], S.esp)) end },
    fling = { "fling [burst|loop|stop|next|prev|clear|<oyuncu>]", function(a)
        local sub = (a[1] or "burst"):lower()
        if sub == "burst" then T.startFling()
        elseif sub == "loop" then setFeature("fling", T.flag(a[2], S.flingOn))
        elseif sub == "stop" then setFeature("fling", false); T.stopFling()
        elseif sub == "next" then T.cycleTarget(1)
        elseif sub == "prev" then T.cycleTarget(-1)
        elseif sub == "clear" then flingTarget = nil; T.out("hedef temizlendi")
        else
            local pl = T.findPlayer(sub)
            if pl then flingTarget = pl; T.out("hedef: " .. pl.Name) else T.out("oyuncu yok") end
        end
    end },
    speed = { "speed <n>", function(a) local n = T.numArg(a[1], "speed"); if n then T.setState("flySpeed", n); T.refreshControls() end end },
    vspeed = { "vspeed <n>", function(a) local n = T.numArg(a[1], "vspeed"); if n then T.setState("vehSpeed", n); T.refreshControls() end end },
    fov = { "fov <n>", function(a) local n = T.numArg(a[1], "fov"); if n then T.setState("fov", n); T.applyFov(); T.refreshControls() end end },
    jump = { "jump <n|off>", function(a)
        if a[1] == "off" then T.setState("jumpOn", false) else
            local n = T.numArg(a[1], "jump")
            if n then T.setState("jumpPower", n); T.setState("jumpOn", true) end
        end
        T.refreshControls()
    end },
    tp = { "tp <x> <y> <z>", function(a)
        local x, y, z = tonumber(a[1]), tonumber(a[2]), tonumber(a[3])
        if x and y and z then T.tp(Vector3.new(x, y, z)) else T.out("tp <x> <y> <z>") end
    end },
    ["goto"] = { "goto <oyuncu>", function(a)
        local pl = T.findPlayer(a[1])
        local r = pl and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
        if r then T.tp(r.Position) else T.out("oyuncu yok") end
    end },
    wp = { "wp [isim]", function(a) T.saveCoord(a[1]) end },
    wps = { "kayıtlı konumlar", function()
        for i, c in ipairs(T.coords) do T.out(string.format("%d. %s (%.0f, %.0f, %.0f)", i, c.name, c.pos.X, c.pos.Y, c.pos.Z)) end
        if #T.coords == 0 then T.out("kayıt yok") end
    end },
    tpwp = { "tpwp <n>", function(a)
        local c = T.coords[tonumber(a[1]) or 0]
        if c then T.tp(c.pos) else T.out("geçersiz numara") end
    end },
    wpdel = { "wpdel <n>", function(a)
        local i = tonumber(a[1]) or 0
        if T.coords[i] then table.remove(T.coords, i); T.refreshCoords(); T.rebuildWp() else T.out("geçersiz numara") end
    end },
    profile = { "profile list|save <ad>|load <ad>|del <ad>", function(a)
        local sub = (a[1] or "list"):lower()
        if sub == "save" then T.profSave(a[2])
        elseif sub == "load" then T.profLoad(a[2])
        elseif sub == "del" then T.profDelete(a[2])
        else T.out("profiller: " .. table.concat(T.profNames(), ", ")) end
    end },
    vfly = { "vfly [on|off]", function(a) setFeature("vfly", T.flag(a[1], S.vfly)) end },
    undo = { "son işlemi geri al", function() T.undo() end },
    theme = { "theme klasik|varsayilan|gece|kontrast|ozel", function(a)
        if THEMES[a[1] or ""] then T.setState("theme", a[1]); T.refreshControls() else T.out("geçersiz tema") end
    end },
    lang = { "lang tr|en", function(a)
        if a[1] == "tr" or a[1] == "en" then T.setState("lang", a[1]); T.refreshControls() else T.out("lang tr|en") end
    end },
    scale = { "scale <0.7-1.3>", function(a) local n = T.numArg(a[1], "scale"); if n then T.setState("uiScale", n); T.refreshControls() end end },
    emergency = { "acil durdur", function() emergency() end },
    respawn = { "güvenli yeniden doğma", function() T.safeRespawn() end },
    clear = { "konsolu temizle", function()
        table.clear(T.clog)
        if consoleList then for _, c in ipairs(consoleList:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end end
    end },
    status = { "modül durumu", function() for _, l in ipairs(T.moduleLines()) do T.out(l) end end },
    check = { "durum denetimi", function()
        local p = T.health()
        if #p == 0 then T.out("sorun yok") end
        for _, s in ipairs(p) do T.out("! " .. s) end
    end },
    conflicts = { "çakışma denetimi", function()
        local p = T.findConflicts()
        if #p == 0 then T.out("çakışma yok") end
        for _, s in ipairs(p) do T.out("! " .. s) end
    end },
    update = { "güncelleme kontrolü", function() T.checkUpdate() end },
    report = { "hata raporu", function() T.doReport() end },
    lock = { "lock [on|off]", function(a) T.setState("menuLock", T.flag(a[1], S.menuLock)); T.refreshControls() end },
    mini = { "mini [on|off]", function(a) T.setState("miniMenu", T.flag(a[1], S.miniMenu)); T.refreshControls() end },
    cleanup = { "otomatik temizlik", function() T.cleanup() end },
}

function T.run(text)
    local parts = {}
    for w in tostring(text):gmatch("%S+") do parts[#parts + 1] = w end
    if #parts == 0 then return end
    local name = table.remove(parts, 1):lower()
    local c = T.CMDS[name]
    if not c then T.out("? " .. name .. " (help)") return end
    T.out("> " .. text)
    T.safe("cmd:" .. name, c[2], parts)
end

function T.doReport()
    local txt = T.report()
    if UIREF.report then UIREF.report.Text = txt end
    if T.copy(txt) then T.notify("Rapor panoya kopyalandı", "ok")
    else T.notify("Rapor hazır (aşağıdan kopyala)", "info") end
end

-- ---------- sekme düzenleyici
function T.refreshTabEditor()
    local list = UIREF.tabList
    if not (list and list.Parent and SHELL) then return end
    for _, c in ipairs(list:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
    for i, n in ipairs(SHELL.getOrder()) do
        local mark = (n == T.selTab) and "▶ " or " "
        W.addLine(list, mark .. T.L(SHELL.tabLabels[n] or n), "W", function()
            T.selTab = n
            T.refreshTabEditor()
        end, i)
    end
end

-- ---------- bildirim merkezi
T.nN = 0
notifPush = function(rec)
    local list = UIREF.notifList
    if not (list and list.Parent) then return end
    T.nN = T.nN + 1
    local col = (rec.kind == "err" and "ACC") or (rec.kind == "ok" and "OK") or (rec.kind == "warn" and "WARN") or "INFO"
    W.addLine(list, string.format("[%s] %s", rec.t, rec.msg), col, nil, -T.nN)
    local kids = list:GetChildren()
    if #kids > 130 then
        for _, k in ipairs(kids) do
            if k:IsA("TextLabel") then k:Destroy() break end
        end
    end
end

-- ---------- her kare / yavaş döngü
function T.extraStep(dt)
    T.sample()

    local now = os.clock()
    local pos = T.curPos()
    if pos and T.lastPos and T.lastT then
        local d = now - T.lastT
        if d > 0 then T.curSpeed = T.curSpeed + ((pos - T.lastPos).Magnitude / d - T.curSpeed) * 0.3 end
    end
    T.lastPos, T.lastT = pos, now

    -- sürekli fling: otomatik hedef değişimi
    if S.flingOn and S.flingAuto and now >= T.autoNext then
        T.autoNext = now + math.max(0.4, S.flingDur)
        T.cycleTarget(1, true)
    end

    if S.jumpOn or T.jpApplied then
        if T.every("jump", 0.25) then T.jumpStep() end
    end

    if T.every("hist", 1) then T.histStep() end

    if S.walkOn or T.walkApplied then
        if T.every("walk", 0.25) then T.walkStep() end
    end
    if T.every("wx", 0.25) then T.wxStep() end
    if T.every("badge", 0.4) then T.badge() end
    if S.autoSave and T.every("autosave", 30) then T.saveConfig(true) end

    if T.every("ui", 0.25) then
        if UIREF.diag then pcall(T.updateDiag) end
        if UIREF.hud then
            UIREF.hud.Visible = S.hudSpeed
            if S.hudSpeed then UIREF.hud.Text = string.format("%.0f st/s", T.curSpeed) end
        end
        if SHELL then
            if SHELL.mini then SHELL.mini.Visible = S.miniMenu end
            if SHELL.MAIN.Visible then
                if UIREF.info then UIREF.info.Text = T.infoText() end
                if UIREF.appear then UIREF.appear.Text = T.appearText() end
                if UIREF.vehLbl then UIREF.vehLbl.Text = T.t("Araç: ", "Vehicle: ") .. (vehicle and vehicle.Name or "—") end
                if UIREF.carLbl then
                    local cc = T.carTarget()
                    UIREF.carLbl.Text = T.t("Kontrol edilen araç: ", "Controlled vehicle: ") .. (cc and cc.Name or "—")
                end
                if UIREF.routeLbl then UIREF.routeLbl.Text = T.routeText() end
                if T.quickPaint then T.quickPaint() end
                T.refreshUndo(); T.refreshCrashLbl()
            end
            pcall(SHELL.miniRefresh)
        end
    end
    if T.every("wp", 0.5) then T.wpLabels() end
    if S.esp and UIREF.espCount and T.every("espc", 0.5) then
        local n = 0
        for _ in pairs(espCache) do n = n + 1 end
        UIREF.espCount.Text = T.t("ESP: ", "ESP: ") .. n .. T.t(" oyuncu işaretli", " players marked")
    end
    if T.every("hist2", 2) and SHELL and SHELL.MAIN.Visible then T.refreshHist() end
    if T.every("clean", 90) then T.cleanup() end
end

---------------------------------------------------------------- 23. CONFIG
function T.configSnapshot()
    local t = { _ver = CONFIG_VER }
    for k, v in pairs(S) do
        if not TRANSIENT[k] then t[k] = v end
    end
    local b = {}
    for a, key in pairs(BINDS) do b[a] = key.Name end
    t._binds = b
    t._tabs = SHELL and SHELL.getOrder() or {}
    local cs = {}
    for _, c in ipairs(T.coords) do cs[#cs + 1] = { n = c.name, x = c.pos.X, y = c.pos.Y, z = c.pos.Z } end
    t._coords = cs
    return t
end

function T.syncAll()
    applyTheme(S.theme)
    applyScale()
    T.applyLang()
    T.applyFov()
    T.applyFullbright(S.fullbright)
    T.refreshCrosshair()
    T.applyEsp(false)
    for id, key in pairs(FEATURE_KEY) do setFeature(id, S[key]) end
    for _, r in pairs(W_KB_RENDER) do pcall(r) end
    T.rebuildWp()
    T.refreshCoords()
    T.refreshTabEditor()
    T.refreshControls()
end

function T.mergeConfig(data)
    if type(data) ~= "table" then return false, "kök tablo değil" end
    if data._ver and tonumber(data._ver) ~= CONFIG_VER then
        T.notify("Config sürümü " .. tostring(data._ver) .. " -> " .. CONFIG_VER, "warn")
    end
    local applied = 0
    for k, def in pairs(DEFAULTS) do
        local v = data[k]
        if not TRANSIENT[k] and v ~= nil and type(v) == type(def) then
            T.setState(k, v)
            applied = applied + 1
        end
    end
    if type(data._binds) == "table" then
        for a, name in pairs(data._binds) do
            if type(name) == "string" then
                local ok, kc = pcall(function() return Enum.KeyCode:FromName(name) end)
                if ok and kc then BINDS[a] = kc end
            end
        end
    end
    if type(data._tabs) == "table" and SHELL then SHELL.setOrder(data._tabs) end
    if type(data._coords) == "table" then
        table.clear(T.coords)
        for _, c in ipairs(data._coords) do
            if type(c) == "table" and tonumber(c.x) and tonumber(c.y) and tonumber(c.z) then
                table.insert(T.coords, { name = tostring(c.n or "K"), pos = Vector3.new(c.x, c.y, c.z) })
            end
        end
    end
    return true, applied
end

function T.saveConfig(quiet)
    if type(writefile) ~= "function" then T.notify("writefile yok", "err") return end
    local ok, err = pcall(function() writefile(CONFIG_FILE, Http:JSONEncode(T.configSnapshot())) end)
    if ok then if not quiet then T.notify("Config kaydedildi", "ok") end else T.logErr("saveConfig", err) T.notify("Kayıt hatası", "err") end
end

function T.loadConfig()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then return false end
    local okF, exists = pcall(isfile, CONFIG_FILE)
    if not okF or not exists then return false end
    local ok, raw = pcall(readfile, CONFIG_FILE)
    if not ok or not raw then T.notify("Config okunamadı", "err") return false end
    local dok, data = pcall(function() return Http:JSONDecode(raw) end)
    if not dok then
        T.notify("Config bozuk, varsayılana dönülüyor", "err")
        resetConfig()
        return false
    end
    local mok, res = T.mergeConfig(data)
    if not mok then resetConfig() return false end
    T.syncAll()
    T.notify("Config yüklendi (" .. tostring(res) .. " alan)", "ok")
    return true
end

resetConfig = function()
    for k, v in pairs(DEFAULTS) do T.setState(k, v) end
    T.defaultBinds()
    T.syncAll()
    T.notify("Varsayılanlara dönüldü", "info")
end


---------------------------------------------------------------- 23.5 v4.4 MODÜLLERİ (ekran klavyesi, geri al, profiller, özel özellikler, çökme koruması, foto tema, bildirim merkezi)

-- ================= EKRAN KLAVYESİ (mobilde sistem klavyesi açılmazsa) =================
T.OSK = { frame = nil, box = nil, ml = false, shift = false, sym = false, token = 0 }
T.SUBMIT = setmetatable({}, { __mode = "k" })

local OSK_LET = {
    { "q", "w", "e", "r", "t", "y", "u", "ı", "o", "p", "ğ", "ü" },
    { "a", "s", "d", "f", "g", "h", "j", "k", "l", "ş", "i" },
    { "SHIFT", "z", "x", "c", "v", "b", "n", "m", "ö", "ç", "BACK" },
}
local OSK_SYM = {
    { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0" },
    { "-", "/", ":", ";", "(", ")", "=", "+", "*", "%" },
    { "#", "!", "?", ".", ",", "'", "\"", "_", "<", ">", "BACK" },
}
local TR_UP = { i = "İ", ["ı"] = "I", ["ç"] = "Ç", ["ğ"] = "Ğ", ["ö"] = "Ö", ["ş"] = "Ş", ["ü"] = "Ü" }

function T.oskBuild()
    local o = T.OSK
    if o.frame and o.frame.Parent then return o.frame end
    local f = Instance.new("Frame")
    f.Name = "RIPX_OSK"
    f.Size = UDim2.new(1, 0, 0, 236)
    f.AnchorPoint = Vector2.new(0, 1)
    f.Position = UDim2.new(0, 0, 1, 0)
    f.BorderSizePixel = 0
    f.ZIndex = 950
    f.Visible = false
    f.Parent = GUI
    T.bindTheme(f, "BackgroundColor3", "BG")
    T.stroke(f)
    local pad = Instance.new("UIPadding", f)
    pad.PaddingTop = UDim.new(0, 4); pad.PaddingBottom = UDim.new(0, 4)
    pad.PaddingLeft = UDim.new(0, 4); pad.PaddingRight = UDim.new(0, 4)
    local ll = Instance.new("UIListLayout", f)
    ll.Padding = UDim.new(0, 4); ll.SortOrder = Enum.SortOrder.LayoutOrder
    o.frame = f
    return f
end

function T.oskPress(k)
    local o = T.OSK
    local box = o.box
    if not box or not box.Parent then T.oskHide() return end
    if k == "SHIFT" then o.shift = not o.shift; T.oskRender() return end
    if k == "SYM" then o.sym = not o.sym; T.oskRender() return end
    if k == "HIDE" then T.oskHide() return end
    if k == "BACK" then
        local t = box.Text
        local n = utf8.len(t) or #t
        if n > 0 then
            local off = utf8.offset(t, -1)
            box.Text = off and t:sub(1, off - 1) or ""
        end
        return
    end
    if k == "SPACE" then box.Text = box.Text .. " " return end
    if k == "NL" then box.Text = box.Text .. "\n" return end
    if k == "ENTER" then
        local cb = T.SUBMIT[box]
        local txt = box.Text
        T.oskHide()
        local focused = false
        pcall(function() focused = box:IsFocused() end)
        if focused then pcall(function() box:ReleaseFocus(true) end)
        elseif cb then T.safe("osk-submit", cb, txt) end
        return
    end
    local ch = k
    if o.shift and not o.sym then
        ch = TR_UP[k] or string.upper(k)
        o.shift = false
        T.oskRender()
    end
    box.Text = box.Text .. ch
end

function T.oskRender()
    local o = T.OSK
    local f = o.frame
    if not f then return end
    for _, c in ipairs(f:GetChildren()) do
        if c:IsA("GuiObject") then c:Destroy() end
    end
    local rows = o.sym and OSK_SYM or OSK_LET
    local order = 0
    local function mkRow(keys)
        order = order + 1
        local r = Instance.new("Frame")
        r.Size = UDim2.new(1, 0, 0, 40)
        r.BackgroundTransparency = 1
        r.LayoutOrder = order
        r.Parent = f
        local l = Instance.new("UIListLayout", r)
        l.FillDirection = Enum.FillDirection.Horizontal
        l.Padding = UDim.new(0, 3)
        l.HorizontalAlignment = Enum.HorizontalAlignment.Center
        local ws, sum = {}, 0
        for idx, k in ipairs(keys) do
            local w = 1 / #keys
            if k == "SHIFT" or k == "BACK" then w = 1.35 / #keys end
            if k == "SYM" then w = 0.16 end
            if k == "SPACE" then w = o.ml and 0.3 or 0.42 end
            if k == "ENTER" then w = 0.17 end
            if k == "NL" or k == "HIDE" then w = 0.1 end
            if k == "." or k == "," then if #keys <= 8 and (keys[1] == "SYM") then w = 0.07 end end
            ws[idx] = w; sum = sum + w
        end
        for idx, k in ipairs(keys) do
            local label = k
            local w = ws[idx] * math.min(1, 0.985 / sum)
            if k == "SHIFT" then label = o.shift and "⬆" or "⇧" end
            if k == "BACK" then label = "⌫" end
            if k == "SYM" then label = o.sym and "ABC" or "?123" end
            if k == "SPACE" then label = "boşluk" end
            if k == "ENTER" then label = "Bitti" end
            if k == "NL" then label = "↵" end
            if k == "HIDE" then label = "⌄" end
            if o.shift and not o.sym and #k <= 2 and k ~= "NL" then label = TR_UP[k] or string.upper(k) end
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(w, -3, 1, 0)
            b.AutoButtonColor = false
            b.Text = label
            b.Font = Enum.Font.ArialBold
            b.TextSize = 16
            b.BorderSizePixel = 0
            b.ZIndex = 951
            b.Parent = r
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
            T.stroke(b)
            T.hoverStyle(b)
            b.Activated:Connect(function() T.safe("osk:" .. tostring(k), T.oskPress, k) end)
        end
    end
    mkRow(rows[1]); mkRow(rows[2]); mkRow(rows[3])
    local last = { "SYM", "HIDE", "SPACE", ".", "," }
    if o.ml then table.insert(last, "NL") end
    table.insert(last, "ENTER")
    -- son satırda genişlikler sabit: sayıyla bölünmesin
    mkRow(last)
end

function T.oskShow(box, ml)
    local o = T.OSK
    T.oskBuild()
    o.box, o.ml = box, ml and true or false
    o.shift, o.sym = false, false
    T.oskRender()
    o.frame.Visible = true
end

function T.oskHide()
    local o = T.OSK
    if o.frame then o.frame.Visible = false end
    o.box = nil
end

function T.oskCheck(box, ml)
    if not UIS.TouchEnabled then return end
    local o = T.OSK
    o.token = o.token + 1
    local token = o.token
    task.delay(0.35, function()
        if o.token ~= token then return end
        if UIS.OnScreenKeyboardVisible then return end   -- sistem klavyesi açıldı
        if box and box.Parent then T.oskShow(box, ml) end
    end)
end

-- TextBox'a mobil klavye desteği: dokununca odağı zorla, açılmazsa yerleşik klavye
function T.attachOSK(box, ml, onSubmit)
    if onSubmit then T.SUBMIT[box] = onSubmit end
    pcall(function() box.Active = true end)
    pcall(function() box.Selectable = true end)
    box.Focused:Connect(function() T.oskCheck(box, ml) end)
    box.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            local focused = false
            pcall(function() focused = box:IsFocused() end)
            if not focused then
                task.defer(function() pcall(function() box:CaptureFocus() end) end)
            end
            T.oskCheck(box, ml)
        end
    end)
end

-- ================= GERİ AL =================
T.UNDO = {}
function T.undoPush(label, fn)
    if T.undoBusy then return end
    local now = os.clock()
    local top = T.UNDO[#T.UNDO]
    if top and top.label == label and now - top.t < 0.8 then top.t = now return end
    table.insert(T.UNDO, { label = label, fn = fn, t = now })
    if #T.UNDO > 50 then table.remove(T.UNDO, 1) end
    if T.refreshUndo then T.refreshUndo() end
end

function T.undoState(key, old)
    T.undoPush(key, function()
        local id
        for fid, k in pairs(FEATURE_KEY) do if k == key then id = fid end end
        if id and FEATURES[id] then setFeature(id, old) else T.setState(key, old) end
        T.refreshControls()
    end)
end

function T.undo()
    local e = table.remove(T.UNDO)
    if not e then T.notify("Geri alınacak işlem yok", "warn") return end
    T.undoBusy = true
    local ok, err = pcall(e.fn)
    T.undoBusy = false
    if not ok then T.logErr("undo", err) end
    T.notify("Geri alındı: " .. tostring(e.label), "info")
    if T.refreshUndo then T.refreshUndo() end
end

function T.refreshUndo()
    if not UIREF.undoLbl then return end
    local top = T.UNDO[#T.UNDO]
    UIREF.undoLbl.Text = string.format("%s: %d | %s: %s", T.t("Geri alınabilir işlem", "Undo steps"), #T.UNDO,
        T.t("son", "last"), top and tostring(top.label) or "—")
end

-- ================= PROFİL YÖNETİCİSİ (adlandırılmış ayar profilleri) =================
local PROF_FILE = "RIPX_profiles.json"
T.profs, T.profSel = {}, nil

function T.profLoadFile()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then return end
    local ok, exists = pcall(isfile, PROF_FILE)
    if not (ok and exists) then return end
    local rok, raw = pcall(readfile, PROF_FILE)
    if not rok then return end
    local dok, data = pcall(function() return Http:JSONDecode(raw) end)
    if dok and type(data) == "table" then T.profs = data end
end

function T.profSaveFile()
    if type(writefile) ~= "function" then T.notify("writefile yok — profil sadece bu oturumda", "warn") return false end
    local ok, err = pcall(function() writefile(PROF_FILE, Http:JSONEncode(T.profs)) end)
    if not ok then T.logErr("profSave", err) end
    return ok
end

function T.profNames()
    local n = {}
    for k in pairs(T.profs) do n[#n + 1] = k end
    table.sort(n)
    return n
end

function T.profSave(name)
    name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if name == "" then T.notify("Profil adı yaz", "warn") return end
    local snap = T.configSnapshot()
    T.profs[name] = snap
    T.profSel = name
    T.profSaveFile()
    T.refreshProfs()
    T.notify("Profil kaydedildi: " .. name, "ok")
end

function T.profLoad(name)
    local snap = name and T.profs[name]
    if not snap then T.notify("Profil seç", "warn") return end
    local ok = T.mergeConfig(snap)
    if ok then T.syncAll(); T.notify("Profil yüklendi: " .. name, "ok") end
end

function T.profDelete(name)
    if not (name and T.profs[name]) then T.notify("Profil seç", "warn") return end
    T.profs[name] = nil
    if T.profSel == name then T.profSel = nil end
    T.profSaveFile()
    T.refreshProfs()
    T.notify("Profil silindi: " .. name, "info")
end

function T.refreshProfs()
    local list = UIREF.profList
    if not (list and list.Parent) then return end
    for _, c in ipairs(list:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
    local names = T.profNames()
    if #names == 0 then W.addLine(list, T.t("(profil yok)", "(no profiles)"), "G", nil, 1) end
    for i, n in ipairs(names) do
        W.addLine(list, ((n == T.profSel) and "▶ " or " ") .. n, "W", function()
            T.profSel = n
            T.refreshProfs()
        end, i)
    end
end

-- ================= ÇÖKME KORUMASI =================
T.crash = { times = {}, tripped = false }

function T.crashNote()
    if not S.crashGuard or T.crash.tripped then return end
    local now = os.clock()
    local t = T.crash.times
    t[#t + 1] = now
    while #t > 0 and now - t[1] > 5 do table.remove(t, 1) end
    if #t >= 8 then T.crashTrip() end
end

function T.crashTrip()
    if T.crash.tripped then return end
    T.crash.tripped = true
    task.defer(function()
        pcall(T.quiesce)
        pcall(function() abortRoute(nil) end)
        pcall(function() T.carCollide(false) end)
        T.notify("Crash Protection: 5 sn'de 8+ hata — özellikler güvenli şekilde kapatıldı (Geliştirici > Güvenli modu sıfırla)", "err")
        if T.refreshCrashLbl then T.refreshCrashLbl() end
    end)
end

function T.crashReset()
    T.crash.tripped = false
    table.clear(T.crash.times)
    T.notify("Güvenli mod sıfırlandı", "ok")
    if T.refreshCrashLbl then T.refreshCrashLbl() end
end

function T.refreshCrashLbl()
    if UIREF.crashLbl then
        UIREF.crashLbl.Text = T.crash.tripped and T.t("Durum: GÜVENLİ MOD (özellikler kapalı)", "Status: SAFE MODE")
            or string.format("%s (%d/8)", T.t("Durum: normal", "Status: normal"), #T.crash.times)
    end
end

-- ================= ÖZEL ÖZELLİK EKLEYİCİ (kalıcı) =================
local CUSTOM_FILE = "RIPX_custom.json"
T.custom, T.cfSel = {}, nil

function T.customSave()
    local out = {}
    for _, it in ipairs(T.custom) do
        out[#out + 1] = { id = it.id, name = it.name, tab = it.tab, kind = it.kind, code = it.code }
    end
    if type(writefile) ~= "function" then T.notify("writefile yok — özellik sadece bu oturumda", "warn") return false end
    local ok, err = pcall(function() writefile(CUSTOM_FILE, Http:JSONEncode(out)) end)
    if not ok then T.logErr("customSave", err); T.notify("Kayıt hatası", "err") end
    return ok
end

function T.customLoadFile()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then return end
    local ok, exists = pcall(isfile, CUSTOM_FILE)
    if not (ok and exists) then return end
    local rok, raw = pcall(readfile, CUSTOM_FILE)
    if not rok then return end
    local dok, data = pcall(function() return Http:JSONDecode(raw) end)
    if dok and type(data) == "table" then
        for _, it in ipairs(data) do
            if type(it) == "table" and type(it.code) == "string" and type(it.name) == "string" then
                T.custom[#T.custom + 1] = { id = tostring(it.id or #T.custom + 1), name = it.name, tab = tostring(it.tab or "Özel"),
                    kind = tostring(it.kind or "buton"), code = it.code }
            end
        end
    end
end

function T.customRun(item, state)
    local ls = loadstring or load
    if type(ls) ~= "function" then T.notify("Bu executor'da loadstring yok", "err") return false end
    local fn, err = ls(item.code, "=RIPX_" .. tostring(item.name))
    if not fn then
        T.logErr("custom:" .. tostring(item.name), err)
        T.notify("Kod hatası (" .. tostring(item.name) .. "): " .. tostring(err), "err")
        return false
    end
    local ok, e2 = pcall(fn, state, T, S, W)
    if not ok then
        T.logErr("custom:" .. tostring(item.name), e2)
        T.notify("Çalışma hatası (" .. tostring(item.name) .. "): " .. tostring(e2), "err")
        return false
    end
    return true
end

function T.customBuild(item)
    if item.kind == "otomatik" then return end
    local page = PAGES[item.tab]
    if not page then T.logErr("custom", "sekme yok: " .. tostring(item.tab)) return end
    local before = {}
    for _, c in ipairs(page:GetChildren()) do before[c] = true end
    local prev = currentPage
    currentPage = page
    local ok, err = pcall(function()
        if item.kind == "toggle" then
            local key = "cf_" .. item.id
            S[key] = false; DEFAULTS[key] = false; TRANSIENT[key] = true
            W.toggle(key, item.name, function(v) T.customRun(item, v) end)
        else
            W.button(item.name, function() T.customRun(item, true) end)
        end
    end)
    currentPage = prev
    if not ok then T.logErr("customBuild", err) end
    item.objs = {}
    for _, c in ipairs(page:GetChildren()) do
        if not before[c] and c:IsA("GuiObject") then table.insert(item.objs, c) end
    end
end

function T.customAdd(name, tab, kind, code)
    name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if name == "" then T.notify("Özellik adı yaz", "warn") return end
    if tostring(code or ""):gsub("%s", "") == "" then T.notify("Kod boş", "warn") return end
    local ls = loadstring or load
    if type(ls) == "function" then
        local fn, err = ls(code, "=RIPX_check")
        if not fn then T.notify("Kod derlenmedi: " .. tostring(err), "err") return end
    end
    T.cfN = (T.cfN or 0) + 1
    local item = { id = tostring(os.time()) .. "_" .. T.cfN, name = name, tab = tab, kind = kind, code = code }
    table.insert(T.custom, item)
    T.customBuild(item)
    if kind == "otomatik" then T.customRun(item, true) end
    T.customSave()
    T.refreshCustom()
    T.notify("Özellik eklendi: " .. name .. " → " .. tostring(tab), "ok")
end

function T.customDelete(item)
    if not item then T.notify("Listeden seç", "warn") return end
    for i, it in ipairs(T.custom) do
        if it == item then table.remove(T.custom, i) break end
    end
    for _, o in ipairs(item.objs or {}) do pcall(function() o:Destroy() end) end
    T.cfSel = nil
    T.customSave()
    T.refreshCustom()
    T.notify("Özellik silindi: " .. tostring(item.name), "info")
end

function T.refreshCustom()
    local list = UIREF.cfList
    if not (list and list.Parent) then return end
    for _, c in ipairs(list:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
    if #T.custom == 0 then W.addLine(list, T.t("(eklenmiş özellik yok)", "(none added)"), "G", nil, 1) end
    for i, it in ipairs(T.custom) do
        W.addLine(list, string.format("%s%s [%s · %s]", (it == T.cfSel) and "▶ " or " ", it.name, it.tab, it.kind), "W", function()
            T.cfSel = it
            T.refreshCustom()
        end, i)
    end
end

-- ================= FOTO TEMALAR =================
T.PHOTO = {
    { "https://i.ibb.co/671vB1CB/profil-foto.png",        "https://ibb.co/W4PDtPJt" },
    { "https://i.ibb.co/qYJCp9g3/profil1-kirmizi-x.png",  "https://ibb.co/VYwxTDCc" },
    { "https://i.ibb.co/FLLK9887/clip-1784943930940.png", "https://ibb.co/JwwKNrrk" },
    { "https://i.ibb.co/5ggPvLrq/clip1778255280306.png",  "https://ibb.co/KppJ7W2C" },
    { "https://i.ibb.co/B27kT35L/clip-1786111639706.png", "https://ibb.co/LdqK9RXS" },
    { "https://i.ibb.co/FkxxxHKY/clip-1784657761277.png", "https://ibb.co/GfxxxH0M" },
    { "https://i.ibb.co/Jjx0czCZ/clip-1784058222195.png", "https://ibb.co/gZvHrD6Y" },
    { "https://i.ibb.co/pjDwxRrh/clip-1785352184994.png", "https://ibb.co/JjLtKyF3" },
    { "https://i.ibb.co/8g2rHWCP/clip-1786038240218.png", "https://ibb.co/TMR4sVfP" },
    { "https://i.ibb.co/279dG6WJ/clip-1786346021437.png", "https://ibb.co/xSk6xsXZ" },
    { "https://i.ibb.co/FbMSFN7g/clip-1786346035391.png", "https://ibb.co/SX8hzWvR" },
    { "https://i.ibb.co/bMchCdDc/clip1776507527427.png",  "https://ibb.co/pBYDMX5Y" },
}
T.photoCache = {}

function T.photoLoad(idx, cb)
    local def = T.PHOTO[idx]
    if not def then return end
    if T.photoCache[idx] then cb(T.photoCache[idx]) return end
    if type(writefile) ~= "function" or type(getcustomasset) ~= "function" or type(isfile) ~= "function" then
        T.notify("Foto tema için writefile/getcustomasset gerekir — bu executor desteklemiyor, renk teması kullanılıyor", "warn")
        return
    end
    task.spawn(function()
        local path = "RIPX_themes/foto" .. idx .. ".png"
        pcall(function()
            if makefolder and not (isfolder and isfolder("RIPX_themes")) then makefolder("RIPX_themes") end
        end)
        local have = false
        pcall(function() have = isfile(path) end)
        if not have then
            T.notify("Foto tema indiriliyor (" .. idx .. ")...", "info")
            local ok, body = pcall(function() return game:HttpGet(def[1]) end)
            if not ok or type(body) ~= "string" or #body < 100 then
                ok, body = pcall(function()
                    local html = game:HttpGet(def[2])
                    local u = html:match('property="og:image"%s+content="([^"]+)"') or html:match('content="([^"]+)"%s+property="og:image"')
                    return u and game:HttpGet(u)
                end)
            end
            if not ok or type(body) ~= "string" or #body < 100 then T.notify("Foto indirilemedi", "err") return end
            local wok, werr = pcall(writefile, path, body)
            if not wok then T.logErr("photo", werr); T.notify("Foto kaydedilemedi", "err") return end
        end
        local aok, asset = pcall(getcustomasset, path)
        if not aok or not asset then T.notify("Foto yüklenemedi", "err") return end
        T.photoCache[idx] = asset
        if S.theme == "foto" .. idx then cb(asset) end
    end)
end

function T.applyBackground()
    local bg, dim = UIREF.bgImg, UIREF.bgDim
    if not bg then return end
    local n = tostring(S.theme):match("^foto(%d+)$")
    if T.kbTween then pcall(function() T.kbTween:Cancel() end); T.kbTween = nil end
    if not n then
        bg.Visible = false
        if dim then dim.Visible = false end
        return
    end
    T.photoLoad(tonumber(n), function(asset)
        bg.Image = asset
        bg.Visible = true
        if dim then dim.Visible = true end
        if S.animOn then
            bg.Size = UDim2.fromScale(1.03, 1.03)
            T.kbTween = Tween:Create(bg, TweenInfo.new(18, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
                { Size = UDim2.fromScale(1.14, 1.14) })
            T.kbTween:Play()
        else
            bg.Size = UDim2.fromScale(1.05, 1.05)
        end
    end)
end

T.THEME_LIST = { "klasik", "varsayilan", "gece", "kontrast", "ozel" }
for i = 1, 12 do T.THEME_LIST[#T.THEME_LIST + 1] = "foto" .. i end

function T.themeLabel(n)
    local i = tostring(n):match("^foto(%d+)$")
    if i then return "Foto Tema " .. i end
    return n
end

function T.refreshThemeList()
    local list = UIREF.themeList
    if not (list and list.Parent) then return end
    for _, c in ipairs(list:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
    for i, n in ipairs(T.THEME_LIST) do
        W.addLine(list, ((n == S.theme) and "▶ " or " ") .. T.themeLabel(n), "W", function()
            T.undoState("theme", S.theme)
            T.setState("theme", n)
            T.refreshThemeList()
        end, i)
    end
end

-- ================= BİLDİRİM MERKEZİ =================
T.notifCards = {}
T.nN = 0
T.unseen = 0
T.NF = { ["hepsi"] = true, ["hata"] = "err", ["uyarı"] = "warn", ["başarı"] = "ok", ["bilgi"] = "info" }

function T.notifMatch(kind)
    local f = T.NF[S.notifFilter or "hepsi"]
    return f == true or f == kind
end

function T.notifApplyFilter()
    for _, c in ipairs(T.notifCards) do
        if c.f.Parent then c.f.Visible = T.notifMatch(c.kind) end
    end
end

local function esc(s) return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end

notifPush = function(rec)
    if not (SHELL and PAGES.Bildirim and PAGES.Bildirim.Visible) then T.unseen = T.unseen + 1 end
    local list = UIREF.notifList
    if not (list and list.Parent) then return end
    T.nN = T.nN + 1
    local key = (rec.kind == "err" and "ACC") or (rec.kind == "ok" and "OK") or (rec.kind == "warn" and "WARN") or "INFO"
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -8, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.BorderSizePixel = 0
    card.LayoutOrder = -T.nN
    card.Parent = list
    T.bindTheme(card, "BackgroundColor3", "BG")
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 5)
    local bar = Instance.new("Frame", card)
    bar.Size = UDim2.new(0, 4, 1, 0); bar.BorderSizePixel = 0
    T.bindTheme(bar, "BackgroundColor3", key)
    local lb = Instance.new("TextLabel", card)
    lb.Size = UDim2.new(1, -14, 0, 0)
    lb.Position = UDim2.new(0, 10, 0, 0)
    lb.AutomaticSize = Enum.AutomaticSize.Y
    lb.BackgroundTransparency = 1
    lb.Font = Enum.Font.Arial
    lb.TextSize = 12
    lb.TextWrapped = true
    lb.RichText = true
    lb.TextXAlignment = Enum.TextXAlignment.Left
    lb.Text = string.format("<b>%s</b> %s", esc(rec.t), esc(rec.msg))
    T.bindTheme(lb, "TextColor3", "W")
    local pad = Instance.new("UIPadding", card)
    pad.PaddingTop = UDim.new(0, 4); pad.PaddingBottom = UDim.new(0, 4)
    card.Visible = T.notifMatch(rec.kind)
    table.insert(T.notifCards, { f = card, kind = rec.kind })
    if #T.notifCards > 100 then
        local old = table.remove(T.notifCards, 1)
        if old.f.Parent then old.f:Destroy() end
    end
end

function T.notifText()
    local lines = {}
    for i = #NOTIFS, 1, -1 do
        local n = NOTIFS[i]
        lines[#lines + 1] = string.format("[%s] (%s) %s", n.t, n.kind, n.msg)
    end
    return table.concat(lines, "\n")
end

function T.notifClear()
    table.clear(NOTIFS)
    for _, c in ipairs(T.notifCards) do if c.f.Parent then c.f:Destroy() end end
    table.clear(T.notifCards)
    T.unseen = 0
end

function T.notifCopy()
    local txt = T.notifText()
    if txt == "" then T.notify("Kopyalanacak bildirim yok", "warn") return end
    if T.copy(txt) then T.notify("Bildirimler panoya kopyalandı", "ok")
    elseif UIREF.notifBox then
        UIREF.notifBox.Text = txt
        T.notify("Pano yok — metin aşağıdaki kutuda, elle seç", "info")
    end
end

function T.badge()
    if not (SHELL and SHELL.setTabText) then return end
    if PAGES.Bildirim and PAGES.Bildirim.Visible then T.unseen = 0 end
    SHELL.setTabText("Bildirim", "Bildirim" .. (T.unseen > 0 and (" •" .. math.min(99, T.unseen)) or ""))
end

-- ================= KONSOL KOPYALAMA =================
function T.consoleText()
    return table.concat(T.clog or {}, "\n")
end

function T.copyConsole()
    local txt = T.consoleText()
    if txt == "" then T.notify("Konsol boş", "warn") return end
    if T.copy(txt) then
        T.notify("Konsolun tamamı panoya kopyalandı (" .. #(T.clog or {}) .. " satır)", "ok")
    elseif UIREF.consoleBox then
        UIREF.consoleBox.Text = txt
        T.notify("Pano yok — metin alttaki kutuda, elle seç", "info")
    end
end

-- ================= KOORDİNAT LİSTESİ (satır başına TP + sil) =================
function T.refreshCoords()
    local list = UIREF.coordList
    if not (list and list.Parent) then return end
    for _, c in ipairs(list:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
    if #T.coords == 0 then W.addLine(list, T.t("(kayıtlı konum yok)", "(no saved positions)"), "G", nil, 1) end
    for i, c in ipairs(T.coords) do
        local p = c.pos
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -8, 0, 28)
        row.BackgroundTransparency = 1
        row.LayoutOrder = i
        row.Parent = list
        local lb = Instance.new("TextLabel", row)
        lb.Size = UDim2.new(1, -84, 1, 0)
        lb.BackgroundTransparency = 1
        lb.Font = Enum.Font.Arial
        lb.TextSize = 12
        lb.TextXAlignment = Enum.TextXAlignment.Left
        lb.TextTruncate = Enum.TextTruncate.AtEnd
        lb.Text = string.format("%d. %s (%.0f, %.0f, %.0f)", i, c.name, p.X, p.Y, p.Z)
        T.bindTheme(lb, "TextColor3", "W")
        local function btn(txt, x, w)
            local b = Instance.new("TextButton", row)
            b.Size = UDim2.fromOffset(w, 24)
            b.AnchorPoint = Vector2.new(1, 0.5)
            b.Position = UDim2.new(1, x, 0.5, 0)
            b.AutoButtonColor = false
            b.Text = txt
            b.Font = Enum.Font.ArialBold
            b.TextSize = 12
            b.BorderSizePixel = 0
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
            T.stroke(b)
            T.hoverStyle(b)
            return b
        end
        btn("TP", -32, 44).Activated:Connect(function() T.safe("tp", T.tp, p) end)
        btn("✕", 0, 28).Activated:Connect(function()
            local item = table.remove(T.coords, i)
            T.undoPush("konum sil", function()
                table.insert(T.coords, math.min(i, #T.coords + 1), item)
                T.refreshCoords(); T.rebuildWp()
            end)
            T.refreshCoords(); T.rebuildWp()
        end)
    end
end

-- ================= GÖSTERGE KARTLARI (Performans) =================
function W.tiles(labels)
    local box = T.mk("Frame", { Size = UDim2.new(1, 0, 0, 54), BackgroundTransparency = 1 })
    local l = Instance.new("UIListLayout", box)
    l.FillDirection = Enum.FillDirection.Horizontal
    l.Padding = UDim.new(0, 6)
    local out = {}
    for i, name in ipairs(labels) do
        local t = Instance.new("TextLabel")
        t.Size = UDim2.new(1 / #labels, -5, 1, 0)
        t.BorderSizePixel = 0
        t.Font = Enum.Font.ArialBold
        t.TextSize = 15
        t.RichText = true
        t.Text = name .. "\n—"
        t.LayoutOrder = i
        t.Parent = box
        T.bindTheme(t, "BackgroundColor3", "PANEL")
        T.bindTheme(t, "TextColor3", "W")
        Instance.new("UICorner", t).CornerRadius = UDim.new(0, 6)
        T.stroke(t)
        out[i] = { lbl = t, name = name }
    end
    T.reg(box, "")
    function out.set(i, value, colorKey)
        local e = out[i]
        if not e then return end
        local c = COL[colorKey or "W"] or COL.W
        e.lbl.Text = string.format('<font size="10">%s</font>\n<font color="rgb(%d,%d,%d)">%s</font>', e.name,
            math.floor(c.R * 255), math.floor(c.G * 255), math.floor(c.B * 255), tostring(value))
    end
    return out
end

-- ================= HESAP KARTI (Ana) =================
function T.buildAccountCard()
    local card = T.mk("Frame", { Size = UDim2.new(1, 0, 0, 184), BorderSizePixel = 0 })
    T.bindTheme(card, "BackgroundColor3", "PANEL")
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
    T.stroke(card)

    local av = Instance.new("ImageLabel", card)
    av.Size = UDim2.fromOffset(68, 68)
    av.Position = UDim2.new(0, 8, 0, 8)
    av.BorderSizePixel = 0
    T.bindTheme(av, "BackgroundColor3", "BG")
    Instance.new("UICorner", av).CornerRadius = UDim.new(1, 0)
    T.stroke(av, "ACC")
    task.spawn(function()
        local ok, img = pcall(function()
            return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
        end)
        if ok and img and av.Parent then av.Image = img end
    end)

    local age = tonumber(LP.AccountAge) or 0
    local joined = "?"
    pcall(function() joined = os.date("%d.%m.%Y", os.time() - age * 86400) end)
    local info = Instance.new("TextLabel", card)
    info.Size = UDim2.new(0, 150, 0, 96)
    info.Position = UDim2.new(0, 8, 0, 80)
    info.BackgroundTransparency = 1
    info.Font = Enum.Font.Arial
    info.TextSize = 12
    info.RichText = true
    info.TextWrapped = true
    info.TextXAlignment = Enum.TextXAlignment.Left
    info.TextYAlignment = Enum.TextYAlignment.Top
    T.bindTheme(info, "TextColor3", "W")
    info.Text = string.format("<b>%s</b>\n@%s\n%s: %d %s (%.1f %s)\n%s: %s\nID: %s",
        esc(LP.DisplayName), esc(LP.Name), T.t("Hesap yaşı", "Account age"), age, T.t("gün", "days"), age / 365.25,
        T.t("yıl", "yrs"), T.t("Katılma", "Joined"), joined, tostring(LP.UserId))

    local grid = Instance.new("Frame", card)
    grid.Size = UDim2.new(1, -172, 1, -16)
    grid.Position = UDim2.new(0, 164, 0, 8)
    grid.BackgroundTransparency = 1
    local gl = Instance.new("UIGridLayout", grid)
    gl.CellSize = UDim2.new(0.5, -4, 0, 36)
    gl.CellPadding = UDim2.fromOffset(6, 6)
    gl.SortOrder = Enum.SortOrder.LayoutOrder

    T.quick = {}
    local defs = {
        { "Fly", "fly", "fly" }, { "Vehicle Fly", "vfly", "vfly" }, { "Noclip", "noclip", "noclip" },
        { "Spin", "spin", "spin" }, { "Freecam", "freecam", "freecam" }, { "Anti-AFK", "antiafk", "antiAfk" },
    }
    for i, d in ipairs(defs) do
        local b = Instance.new("TextButton")
        b.LayoutOrder = i
        b.AutoButtonColor = false
        b.Font = Enum.Font.ArialBold
        b.TextSize = 12
        b.BorderSizePixel = 0
        b.Parent = grid
        T.tx(b, d[1])
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        T.stroke(b)
        b.Activated:Connect(function()
            T.undoState(d[3], S[d[3]])
            setFeature(d[2], not S[d[3]])
        end)
        table.insert(T.quick, { b = b, key = d[3] })
    end
    function T.quickPaint()
        for _, e in ipairs(T.quick) do
            if e.b.Parent then
                local on = S[e.key]
                e.b.BackgroundColor3 = on and COL.ACC or COL.BG
                e.b.TextColor3 = on and COL.ONACC or COL.W
            end
        end
    end
    table.insert(REPAINT, { o = card, fn = T.quickPaint })
    T.quickPaint()
    T.reg(card, "hesap account fly noclip spin freecam anti-afk vehicle fly")
    return card
end

-- ================= YETENEK DENETİMİ (geliştirici) =================
function T.capsText()
    local function has(f) return type(f) == "function" and "✔" or "✘" end
    return string.format("writefile %s | readfile %s | isfile %s | getcustomasset %s | setclipboard %s | loadstring %s | sethiddenproperty %s | setfpscap %s",
        has(writefile), has(readfile), has(isfile), has(getcustomasset), has(setclipboard or toclipboard),
        has(loadstring), has(sethiddenproperty), has(setfpscap))
end

function T.applyFpsCap()
    if type(setfpscap) ~= "function" then return end
    pcall(setfpscap, S.fpsCapOn and math.floor(S.fpsCap) or 0)
end

function T.devApplyVisibility()
    if SHELL and SHELL.setTabVisible then SHELL.setTabVisible("Gelistirici", S.devMode) end
    if UIREF.diag then UIREF.diag.Visible = S.devMode end
end

-- yürüme hızı (gerçek WalkSpeed)
function T.walkStep()
    local h = T.hum()
    if not h then return end
    if S.vfly or S.freecam then return end
    if S.walkOn then
        if not T.walkApplied then T.walkOrig = h.WalkSpeed; T.walkApplied = true end
        if h.WalkSpeed ~= S.walkSpeed then h.WalkSpeed = S.walkSpeed end
    elseif T.walkApplied then
        h.WalkSpeed = T.walkOrig or 16
        T.walkApplied = false
    end
end


---------------------------------------------------------------- 24. UI DERLEME
-- DÜZELTME: sekme içeriğini her koşulda öne al (ZIndex) + sayfa başına eleman sayısını konsola yaz
function T.raisePages()
    for name, page in pairs(PAGES) do
        for _, x in ipairs(page:GetDescendants()) do
            if x:IsA("GuiObject") then x.ZIndex = 510 end
        end
        page.DescendantAdded:Connect(function(x)
            if x:IsA("GuiObject") then x.ZIndex = 510 end
        end)
        local n = #page:GetChildren()
        warn(string.format("[RIPX] sayfa %s: %d eleman", name, n))
        if n <= 1 then T.logErr("ui:" .. name, "sayfa bos (eleman sayisi " .. n .. ")") end
    end
end

function T.buildUI()
    SHELL = T.buildShell()
    local P = {}
    -- sekme sırası: Araç ve Modül kaldırıldı; boş sekmeler en sonda
    for _, d in ipairs({
        { "Ana", "Ana" }, { "Hareket", "Hareket" }, { "Fling", "Fling" }, { "Rota", "Rota" },
        { "Karakter", "Karakter" }, { "Gorsel", "Görsel" }, { "Perf", "Performans" },
        { "Ozel", "Özel" }, { "Sistem", "Sistem" }, { "Bildirim", "Bildirim" }, { "Ayarlar", "Ayarlar" },
        { "Gelistirici", "Geliştirici" }, { "Loop", "Loop" }, { "ClickFling", "Click Fling" }, { "Ozel2", "Özel 2" },
    }) do P[d[1]] = SHELL.addTab(d[1], d[2]) end

    local genv = (getgenv and getgenv()) or _G
    local function emptyTab(page, title, hook)
        currentPage = page
        W.header(title)
        W.label("Boş sekme — buraya kendi özelliğini ekle.", "G")
        local custom = genv[hook]
        if type(custom) == "function" then custom(W, page, T, S) end
    end

    -- ANA
    do
        local ok, err = pcall(function()
            currentPage = P.Ana
            T.buildAccountCard()
            W.header("DURUM")
            UIREF.vehLbl = W.label("Araç: —", "G")
            UIREF.carLbl = W.label("Kontrol edilen araç: —", "G")
            W.button("ACİL DURDURMA", function() emergency() end)
            W.button("Geri Al (Ctrl+Z)", function() T.undo() end)
        end)
        if not ok then T.logErr("ui:ANA", err) end
    end

    -- HAREKET
    do
        local ok, err = pcall(function()
            currentPage = P.Hareket
            W.header("UÇUŞ (KARAKTER)")
            W.toggle("fly", "Fly", function(v) setFeature("fly", v) end)
            W.slider("flySpeed", "Uçuş hızı", 5)
            W.header("VEHICLE FLY")
            W.label("Araca bir kez bin, sonra inebilirsin: araç binili de olsa olmasa da kontrol edilir. WASD + Boşluk/Ctrl (kameraya göre) ya da joystick.", "G")
            W.toggle("vfly", "Vehicle Fly", function(v) setFeature("vfly", v) end)
            W.slider("vehSpeed", "Araç hızı", 5)
            W.toggle("vflyFollow", "Araç gittiği yöne dönsün")
            W.toggle("vflyStab", "Araç dik dursun (dengele)")
            W.select("carYaw", "Ön yön ofseti (°)", { 0, 90, 180, 270 })
            W.toggle("vflyCam", "Kamera aracı takip etsin")
            W.slider("smooth", "Yumuşatma", 0.02)
            W.header("KARAKTER")
            W.toggle("walkOn", "Yürüme hızını değiştir")
            W.slider("walkSpeed", "Yürüme hızı", 2)
            W.toggle("jumpOn", "Zıplama gücünü değiştir")
            W.slider("jumpPower", "Zıplama gücü", 5)
            W.header("DİĞER")
            W.slider("spinPower", "Spin gücü", 25)
            W.slider("freecamSpeed", "Freecam hızı", 5)
        end)
        if not ok then T.logErr("ui:HAREKET", err) end
    end

    -- FLING (boş; senin dolduracağın yer)
    pcall(function() emptyTab(P.Fling, "FLING", "RIPX_FLING") end)

    -- ROTA
    do
        local ok, err = pcall(function()
            currentPage = P.Rota
            W.header("ROTA (ARAÇ GİDER)")
            W.label("Rotayı karakter değil ARAÇ takip eder; binili olsa da olmasa da. Araca en az bir kez binmiş olmalısın.", "G")
            UIREF.routeLbl = W.label("Rota: durdu", "W")
            local listLbl = W.label("Kayıtlı nokta: 0", "G")
            local function updPts() listLbl.Text = T.L("Kayıtlı nokta: ") .. #points end
            T.updPts = updPts
            W.header("NOKTALAR")
            W.button("Aracın konumunu ekle", function()
                local car = T.carTarget()
                if not car then T.notify("Araç yok — önce araca bir kez bin", "warn") return end
                table.insert(points, car:GetPivot().Position)
                updPts(); T.notify("Araç noktası eklendi (" .. #points .. ")", "ok")
            end)
            W.button("Karakterin konumunu ekle", function()
                local r = T.hrp()
                if not r then T.notify("Karakter yok", "warn") return end
                table.insert(points, r.Position)
                updPts(); T.notify("Karakter noktası eklendi (" .. #points .. ")", "ok")
            end)
            W.button("Kayıtlı koordinatları rotaya aktar", function()
                for _, c in ipairs(T.coords) do table.insert(points, c.pos) end
                updPts()
            end)
            W.button("Son noktayı sil", function()
                local p = table.remove(points)
                if p then T.undoPush("rota noktası sil", function() table.insert(points, p); updPts() end) end
                updPts()
            end)
            W.button("Listeyi temizle", function()
                local copy = {}
                for i, p in ipairs(points) do copy[i] = p end
                T.undoPush("rota listesi temizle", function() for i, p in ipairs(copy) do points[i] = p end; updPts() end)
                table.clear(points); updPts(); abortRoute(nil)
            end)
            W.header("ÇALIŞTIR")
            W.slider("dwell", "Nokta bekleme", 0.1)
            W.slider("vehSpeed", "Araç hızı", 5)
            W.select("carYaw", "Ön yön ofseti (°)", { 0, 90, 180, 270 })
            W.button("Rotayı Başlat", function() T.startRoute(false) end)
            W.button("Döngülü Başlat", function() T.startRoute(true) end)
            W.button("Rotayı Durdur", function() abortRoute("manuel") end)
        end)
        if not ok then T.logErr("ui:ROTA", err) end
    end

    -- KARAKTER
    do
        local ok, err = pcall(function()
            currentPage = P.Karakter
            W.header("BİLGİ")
            UIREF.info = W.label("—", "W")
            UIREF.appear = W.label("—", "G")
            W.toggle("hudSpeed", "Hız göstergesi (ekran)")
            W.header("KOORDİNATLAR")
            UIREF.coordList = W.area(150)
            W.button("Konumu Kaydet", function() T.saveCoord() end)
            W.button("Tüm Konumları Sil", function()
                local copy = {}
                for i, c in ipairs(T.coords) do copy[i] = c end
                T.undoPush("tüm konumlar", function() for i, c in ipairs(copy) do T.coords[i] = c end; T.refreshCoords(); T.rebuildWp() end)
                table.clear(T.coords); T.refreshCoords(); T.rebuildWp()
            end)
            W.toggle("waypointShow", "Waypoint işaretleri")
            W.header("GEÇMİŞ")
            UIREF.histList = W.area(120)
            W.button("Geçmişi Yenile", T.refreshHist)
            W.header("GÜVENLİ")
            W.button("Güvenli Yeniden Doğma", T.safeRespawn)
        end)
        if not ok then T.logErr("ui:KARAKTER", err) end
    end

    -- GÖRSEL
    do
        local ok, err = pcall(function()
            currentPage = P.Gorsel
            W.header("GÖRÜŞ")
            W.toggle("fullbright", "Fullbright")
            W.toggle("crosshair", "Crosshair")
            W.toggle("infZoom", "InfZoom (sınırsız yakınlaştırma)")
            W.toggle("fovOn", "FOV değiştir")
            W.slider("fov", "FOV", 1)
            W.header("HAVA DURUMU")
            W.select("weather", "Hava", T.WEATHERS)
            W.slider("weatherInt", "Yoğunluk", 0.05)
            W.toggle("todOn", "Saati sabitle")
            W.slider("tod", "Saat (0-24)", 0.25)
            UIREF.wxBox = W.input("Yağmur sesi asset ID (isteğe bağlı, sadece rakam)", function(txt)
                T.setState("wxSound", tostring(txt):match("%d+") or "")
                T.wxSound()
            end)
            W.label("Hava yalnızca senin ekranında görünür (istemci tarafı). Kapatınca oyunun orijinal ışığı geri gelir.", "G")
            W.header("ESP")
            W.toggle("esp", "ESP", function(v) setFeature("esp", v) end)
            W.toggle("espHl", "Highlight")
            W.toggle("espTag", "İsim")
            W.toggle("espDist", "Mesafe")
            UIREF.espCount = W.label("ESP: 0 oyuncu işaretli", "G")
        end)
        if not ok then T.logErr("ui:GÖRSEL", err) end
    end

    -- PERFORMANS
    do
        local ok, err = pcall(function()
            currentPage = P.Perf
            W.header("ANLIK")
            UIREF.tiles = W.tiles({ "FPS", "Ping", "Bellek" })
            W.header("GRAFİKLER")
            UIREF.gFps = W.graph("FPS", "OK")
            UIREF.gPing = W.graph("Ping", "INFO")
            UIREF.gMem = W.graph("Bellek", "WARN")
            UIREF.net = W.label("—", "W")
            UIREF.res = W.label("—", "G")
            W.header("PERFORMANS MODU")
            W.toggle("perfMode", "Performans modu", function(v) setFeature("perf", v) end)
            W.slider("perfLevel", "Seviye (1 hafif · 2 orta · 3 sert)", 1, function()
                if S.perfMode then setFeature("perf", false); setFeature("perf", true) end
            end)
            W.toggle("fpsCapOn", "FPS sınırı uygula (setfpscap)", function() T.applyFpsCap() end)
            W.slider("fpsCap", "FPS sınırı", 5, function() T.applyFpsCap() end)
            W.toggle("lowFpsWarn", "Düşük FPS uyarısı")
            W.slider("lowFpsLimit", "Uyarı sınırı", 1)
            W.header("TELEMETRİ")
            W.toggle("fpsShow", "FPS (başlıkta)")
            W.toggle("pingShow", "Ping (başlıkta)")
        end)
        if not ok then T.logErr("ui:PERFORMANS", err) end
    end

    -- ÖZEL (aynen korundu)
    do
        local ok, err = pcall(function()
            currentPage = P.Ozel
            W.header("ÖZEL")
            W.label("Buraya kendi özelliğini ekle.", "G")
            -- Menüyü elle düzenlemeden eklemek için script'ten ÖNCE şunu çalıştır:
            -- getgenv().RIPX_CUSTOM = function(W, page, T, S) W.button("Test", function() T.notify("ok","ok") end) end
            local custom = genv.RIPX_CUSTOM
            if type(custom) == "function" then custom(W, P.Ozel, T, S) end
        end)
        if not ok then T.logErr("ui:ÖZEL", err) end
    end

    -- SİSTEM
    do
        local ok, err = pcall(function()
            currentPage = P.Sistem
            W.header("KONSOL")
            local cWrap = T.mk("Frame", { Size = UDim2.new(1, 0, 0, 180), BackgroundTransparency = 1 })
            consoleList = T.mk("ScrollingFrame", {
                Size = UDim2.new(1, 0, 1, 0), ScrollBarThickness = 2, AutomaticCanvasSize = Enum.AutomaticSize.Y,
                CanvasSize = UDim2.new(0, 0, 0, 0), BorderSizePixel = 0,
            }, cWrap)
            T.bindTheme(consoleList, "BackgroundColor3", "PANEL")
            T.stroke(consoleList)
            local cl2 = Instance.new("UIListLayout", consoleList)
            cl2.Padding = UDim.new(0, 2); cl2.SortOrder = Enum.SortOrder.LayoutOrder
            for i = #ERRORS, 1, -1 do T.pushConsole(ERRORS[i], true) end
            T.reg(cWrap, "")
            W.button("Konsolun Tamamını Kopyala", T.copyConsole)
            UIREF.consoleBox = W.input("Pano yoksa konsol metni burada görünür (elle seç)", nil, 80)
            W.header("KOMUT")
            local cmdBox
            cmdBox = W.input("Komut yaz (help)", function(txt)
                T.run(txt)
                cmdBox.Text = ""
            end)
            W.header("ARAÇLAR")
            W.button("Konsolu Temizle", function() T.CMDS.clear[2]() end)
            W.button("Self-Test Çalıştır", function()
                local ok2, total, res = T.selfTest()
                for _, r in ipairs(res) do T.pushConsole({ t = T.stamp(), src = "test", msg = r }) end
                T.notify(string.format("Test: %d/%d", ok2, total), ok2 == total and "ok" or "err")
            end)
            W.button("Durum Denetimi", function()
                local p = T.health()
                if #p == 0 then T.notify("Sorun bulunamadı", "ok") end
                for _, s in ipairs(p) do T.pushConsole({ t = T.stamp(), src = "health", msg = s }) end
                if #p > 0 then T.notify(#p .. " sorun — konsola bak", "warn") end
            end)
            W.button("Çakışma Denetimi", function()
                local p = T.findConflicts()
                if #p == 0 then T.notify("Çakışma yok", "ok") end
                for _, s in ipairs(p) do T.pushConsole({ t = T.stamp(), src = "conflict", msg = s }) end
            end)
            W.button("Otomatik Temizlik", function() T.cleanup() end)
            W.button("Güncellemeyi Kontrol Et", T.checkUpdate)
            W.header("RAPOR")
            W.button("Hata Raporu Oluştur", T.doReport)
            UIREF.report = W.input("Rapor burada görünür (kopyalanamazsa elle seç)", nil, 120)
        end)
        if not ok then T.logErr("ui:SİSTEM", err) end
    end

    -- BİLDİRİM
    do
        local ok, err = pcall(function()
            currentPage = P.Bildirim
            W.header("BİLDİRİM MERKEZİ")
            W.select("notifFilter", "Filtre", { "hepsi", "hata", "uyarı", "başarı", "bilgi" }, function() T.notifApplyFilter() end)
            W.toggle("dnd", "Rahatsız etme (toast gösterme)")
            UIREF.notifList = W.area(300)
            for i = #NOTIFS, 1, -1 do notifPush(NOTIFS[i]) end
            W.button("Bildirimleri Kopyala", T.notifCopy)
            UIREF.notifBox = W.input("Pano yoksa bildirim metni burada görünür", nil, 80)
            W.button("Bildirimleri Temizle", T.notifClear)
        end)
        if not ok then T.logErr("ui:BİLDİRİM", err) end
    end

    -- AYARLAR
    do
        local ok, err = pcall(function()
            currentPage = P.Ayarlar
            W.header("ARAYÜZ")
            W.slider("uiTransp", "Saydamlık", 0.05)
            W.toggle("soundOn", "Ses efektleri")
            W.select("lang", "Dil", { "tr", "en" })
            W.header("TEMA (renk + foto)")
            UIREF.themeList = W.area(190)
            T.refreshThemeList()
            W.slider("accHue", "Özel tema rengi", 0.02)
            W.header("GÜVENLİK")
            W.toggle("menuLock", "Menü kilidi")
            W.toggle("miniMenu", "Mini menü")
            W.header("SEKME DÜZENİ")
            UIREF.tabList = W.area(150)
            W.button("Sekmeyi Yukarı", function() if T.selTab then SHELL.moveTab(T.selTab, -1); T.refreshTabEditor() end end)
            W.button("Sekmeyi Aşağı", function() if T.selTab then SHELL.moveTab(T.selTab, 1); T.refreshTabEditor() end end)
            W.header("TUŞLAR")
            for _, a in ipairs({ "fly", "vfly", "noclip", "spin", "freecam", "emergency", "menu", "route" }) do
                W.keybind(a, ACTION_LABELS[a])
            end
            W.header("CONFIG")
            W.button("Kaydet", function() T.saveConfig() end)
            W.button("Yükle", function() if not T.loadConfig() then T.notify("Yüklenecek config yok", "warn") end end)
            W.button("Varsayılanlara Dön", function() resetConfig() end)
            W.label("Config: " .. CONFIG_FILE .. " (v" .. CONFIG_VER .. ")", "G")
        end)
        if not ok then T.logErr("ui:AYARLAR", err) end
    end

    -- GELİŞTİRİCİ
    do
        local ok, err = pcall(function()
            currentPage = P.Gelistirici
            W.header("GELİŞTİRİCİ MODU")
            W.toggle("devMode", "Geliştirici modu (sekme + teşhis şeridi)")
            W.label(T.capsText(), "G")
            W.header("MENÜ TASARIM DEĞERLERİ")
            W.slider("menuW", "Menü genişliği (px)", 10)
            W.slider("menuH", "Menü yüksekliği (px)", 10)
            W.slider("uiScale", "UI Scale", 0.05)
            W.slider("cornerPx", "Köşe yuvarlaklığı (px)", 1)
            W.slider("btnH", "Buton yüksekliği (px)", 1)
            W.slider("fontSize", "Yazı boyutu (px)", 1)
            W.slider("pad", "Kenar boşluğu (px)", 1)
            W.toggle("scrollOn", "Kaydırma")
            W.toggle("animOn", "Animasyon")
            W.slider("uiAnim", "Animasyon süresi (sn)", 0.02)
            W.button("Tasarım değerlerini sıfırla (340×480 · 0.90 · 12 · 42 · 14 · 12)", function()
                for _, k in ipairs({ "menuW", "menuH", "uiScale", "cornerPx", "btnH", "fontSize", "pad", "scrollOn", "animOn", "uiAnim" }) do
                    T.setState(k, DEFAULTS[k])
                end
                T.refreshControls()
            end)
            W.header("AYARLARI KAYDET (SAVE SETTINGS)")
            W.toggle("autoSave", "Otomatik kaydet (30 sn)")
            W.button("Şimdi kaydet", function() T.saveConfig() end)
            W.button("Kayıttan yükle", function() if not T.loadConfig() then T.notify("Kayıt yok", "warn") end end)
            W.button("Ayarları JSON olarak kopyala", function()
                local txt = Http:JSONEncode(T.configSnapshot())
                if T.copy(txt) then T.notify("Ayarlar panoya kopyalandı", "ok")
                elseif UIREF.cfgBox then UIREF.cfgBox.Text = txt; T.notify("Pano yok — metin kutuda", "info") end
            end)
            UIREF.cfgBox = W.input("Pano yoksa ayar JSON'u burada görünür", nil, 70)
            W.header("PROFİL YÖNETİCİSİ")
            UIREF.profList = W.area(110)
            local nameBox = W.input("Profil adı", nil, 30)
            W.button("Bu ayarları profil olarak kaydet", function() T.profSave(nameBox.Text ~= "" and nameBox.Text or T.profSel) end)
            W.button("Seçili profili yükle", function() T.profLoad(T.profSel) end)
            W.button("Seçili profili sil", function() T.profDelete(T.profSel) end)
            T.refreshProfs()
            W.header("GERİ AL (UNDO)")
            UIREF.undoLbl = W.label("—", "G")
            W.button("Son işlemi geri al", function() T.undo() end)
            W.header("ÇÖKME KORUMASI")
            W.toggle("crashGuard", "Crash Protection (5 sn'de 8+ hata → güvenli mod)")
            UIREF.crashLbl = W.label("—", "G")
            W.button("Güvenli modu sıfırla", function() T.crashReset() end)
            W.header("KENDİ ÖZELLİĞİNİ EKLE (KALICI)")
            W.label("Ad, hedef sekme, tür ve Luau kodu yaz → Ekle. Kod `state, T, S, W` alır (buton: true, toggle: açık/kapalı, otomatik: menü açılışında çalışır). Dosyaya kaydedilir, menü her açıldığında aynı gelir.", "G")
            local cfName = W.input("Özellik adı", nil, 30)
            W.select("cfTab", "Hedef sekme", { "Ana", "Hareket", "Fling", "Rota", "Karakter", "Gorsel", "Perf", "Ozel", "Sistem", "Bildirim", "Ayarlar", "Gelistirici", "Loop", "ClickFling", "Ozel2" })
            W.select("cfKind", "Tür", { "buton", "toggle", "otomatik" })
            local cfCode = W.input("-- Luau kodu (ör: T.notify('merhaba','ok'))", nil, 140)
            W.button("Ekle", function() T.customAdd(cfName.Text, S.cfTab, S.cfKind, cfCode.Text) end)
            W.button("Test et (bir kez çalıştır)", function() T.customRun({ name = cfName.Text ~= "" and cfName.Text or "test", code = cfCode.Text }, true) end)
            W.header("EKLENMİŞ ÖZELLİKLER")
            UIREF.cfList = W.area(110)
            W.button("Seçili özelliği sil", function() T.customDelete(T.cfSel) end)
            T.refreshCustom()
        end)
        if not ok then T.logErr("ui:GELİŞTİRİCİ", err) end
    end

    -- LOOP / CLICK FLING / ÖZEL 2 (boş; senin dolduracağın yerler)
    pcall(function() emptyTab(P.Loop, "LOOP", "RIPX_LOOP") end)
    pcall(function() emptyTab(P.ClickFling, "CLICK FLING", "RIPX_CLICKFLING") end)
    pcall(function() emptyTab(P.Ozel2, "ÖZEL 2", "RIPX_CUSTOM2") end)

    T.refreshTabEditor()
    T.refreshCoords()
    T.refreshUndo()
    T.refreshCrashLbl()
    T.raisePages()
    T.devApplyVisibility()
    applyScale()
    SHELL.openPage("Ana")
    currentPage = nil
end

---------------------------------------------------------------- 25. ÖZELLİKLER
local afkConn

T.regFeature("fly", function()
    if not T.alive() then error("karakter yok") end
    T.flyVel = Vector3.zero
    T.notify("Fly açık", "ok")
end, function()
    T.notify("Fly kapalı", "info")
end, { "char" })

T.regFeature("noclip", function() end, function() end)

T.regFeature("spin", function() end, function() end, { "vehicle" })

T.regFeature("antiafk", function()
    if afkConn then afkConn:Disconnect() end
    afkConn = LP.Idled:Connect(function()
        pcall(function()
            local VU = game:GetService("VirtualUser")
            VU:CaptureController()
            VU:ClickButton2(Vector2.zero)
        end)
    end)
end, function()
    if afkConn then afkConn:Disconnect(); afkConn = nil end
end)

T.regFeature("esp", function() end, function() T.applyEsp(false) end)

T.regFeature("fling", function()
    if not T.alive() then error("karakter yok") end
    if S.flingMode == "vehicle" and not vehicle then error("araç gerekli") end
    if S.flingReturn and not flingHome then T.saveHome() end
    T.saveVel()
    T.flingT0 = os.clock()
    T.autoNext = os.clock() + S.flingDur
    S.flingOn = true
    if not flingTarget then flingTarget = T.nearestPlayer() end
    T.notify(flingTarget and ("Fling -> " .. flingTarget.Name) or "Fling (hedefsiz)", "ok")
end, function()
    S.flingOn = false
    T.stopFling()
end, { "char" })

T.regFeature("freecam", function() T.freecamStart() end, function() T.freecamStop() end)

T.regFeature("vfly", function() T.vflyStart() end, function() T.vflyStop() end)

T.regFeature("carfling", function()
    if not T.carTarget() then error("araç yok (hiç araca binmedin)") end
    T.notify("Araç fling açık", "ok")
end, function()
    T.carFlingRestore()
    T.notify("Araç fling kapalı", "info")
end)

T.regFeature("perf", function() T.perf(true); T.notify("Performans modu açık", "ok") end,
    function() T.perf(false); T.notify("Performans modu kapalı", "info") end)

---------------------------------------------------------------- 26. ANA DÖNGÜ
local alarmAcc, espAcc, vehAcc, carFlingAcc = 0, 0, 0, 0
local wasFling = false

function T.mainStep(dt)
    dt = math.min(dt or 0, 1 / 20)
    if T.crash.tripped then T.extraStep(dt) return end

    vehAcc = vehAcc + dt
    if vehAcc >= 0.1 then
        vehAcc = 0
        T.detectVehicle()
    end

    if flingTarget and (not flingTarget.Parent or not flingTarget.Character) then flingTarget = nil end

    local activeFling = S.flingOn or os.clock() < burstUntil
    if activeFling then
        wasFling = true
        if S.flingReturn and not flingHome then T.saveHome() end
        T.flingTick()
    else
        if burstUntil ~= 0 and os.clock() >= burstUntil then
            burstUntil = 0
            T.stopFling()
        end
        if wasFling then
            wasFling = false
            -- karakter modunda fling sonrası kalan hızı temizle
            local r = T.hrp()
            if r and not vehicle then
                r.AssemblyLinearVelocity = Vector3.zero
                r.AssemblyAngularVelocity = Vector3.zero
            end
        end
        T.moveTick(dt)
    end

    -- araç çarpışması: noclip/fly/fling'den herhangi biri istiyorsa kapalı
    if vehicle then
        setVehNoCollide((S.noclip or S.fly or activeFling) and not T.carNC.on)
    end

    if S.esp then
        espAcc = espAcc + dt
        if espAcc >= 0.25 then
            espAcc = 0
            for _, pl in ipairs(Players:GetPlayers()) do
                if pl ~= LP then T.espFor(pl) end
            end
        end
    end

    if S.carFlingOn then
        carFlingAcc = carFlingAcc + dt
        if carFlingAcc >= 0.08 then carFlingAcc = 0; T.safe("carfling", T.carFlingTick) end
    end

    T.extraStep(dt)
end

T.conn(function() return RunService.Heartbeat:Connect(function(dt)
    T.safe("loop", T.mainStep, dt)
end) end)

-- karakter noclip (humanoid parçaları her kare geri açtığı için Stepped'de)
T.conn(function() return RunService.Stepped:Connect(function()
    if (S.noclip or S.fly) and not vehicle then
        local c = LP.Character
        if c then
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end
    end
end) end)

---------------------------------------------------------------- 27. GİRDİ / KAMERA
T.conn(function() return UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    local k = i.KeyCode
    if k == Enum.KeyCode.W then DIRS.f = true
    elseif k == Enum.KeyCode.S then DIRS.b = true
    elseif k == Enum.KeyCode.A then DIRS.l = true
    elseif k == Enum.KeyCode.D then DIRS.r = true
    elseif k == Enum.KeyCode.Space then DIRS.u = true
    elseif k == Enum.KeyCode.LeftControl then DIRS.d = true
    elseif k == Enum.KeyCode.Z and UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
        T.undo()
    elseif k == Enum.KeyCode.Escape then
        if SHELL and SHELL.MAIN.Visible then SHELL.toggleMenu() end
    end
    if S.clickFling and i.UserInputType == Enum.UserInputType.MouseButton1 then
        local c = T.cam()
        if c then
            local m = UIS:GetMouseLocation()
            local ray = c:ViewportPointToRay(m.X, m.Y)
            local rp = RaycastParams.new()
            rp.FilterType = Enum.RaycastFilterType.Exclude
            local ex = { GUI }
            if LP.Character then table.insert(ex, LP.Character) end
            rp.FilterDescendantsInstances = ex
            local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, rp)
            if hit and hit.Instance then
                local mdl = hit.Instance:FindFirstAncestorOfClass("Model")
                local pl = mdl and Players:GetPlayerFromCharacter(mdl)
                if pl and pl ~= LP then flingTarget = pl; T.notify("Hedef: " .. pl.Name, "ok") end
            end
        end
    end
end) end)

T.conn(function() return UIS.InputEnded:Connect(function(i)
    local k = i.KeyCode
    if k == Enum.KeyCode.W then DIRS.f = false
    elseif k == Enum.KeyCode.S then DIRS.b = false
    elseif k == Enum.KeyCode.A then DIRS.l = false
    elseif k == Enum.KeyCode.D then DIRS.r = false
    elseif k == Enum.KeyCode.Space then DIRS.u = false
    elseif k == Enum.KeyCode.LeftControl then DIRS.d = false
    end
end) end)

-- DÜZELTME: eskiden tanımsız global 'applyFov' / 'espClean' veriliyordu (bağlantı hiç kurulmuyordu)
T.conn(function() return workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(T.applyFov) end)
T.conn(function() return UIS:GetPropertyChangedSignal("KeyboardEnabled"):Connect(function()
    T.refreshEnv(); applyScale()
end) end)
T.conn(function() return LP.CharacterAdded:Connect(T.onCharacter) end)
T.conn(function() return Players.PlayerRemoving:Connect(T.espClean) end)
T.conn(function() return game:GetService("GuiService").MenuOpened:Connect(function() table.clear(DIRS) end) end)

T.bindFov()

---------------------------------------------------------------- 28. BAŞLATMA
do
    T.defaultBinds()
    T.refreshEnv()
    applyTheme(S.theme)
    applyScale()

    local uiOk, uiErr = pcall(T.buildUI)
    if not uiOk then
        GUI_OK = false
        T.logErr("buildUI", uiErr)
        warn("[RIPX] buildUI hatasi: " .. tostring(uiErr))
    end

    local joystickOk, joystickErr = pcall(T.buildJoystick)
    if not joystickOk then T.logErr("joystick", joystickErr) end

    T.buildCrosshair()

    pcall(T.buildHud)
    T.hookInput()

    -- DÜZELTME: watcher'lara tanımsız global yerine T.* fonksiyonları verildi
    STATE_WATCHERS.crosshair = T.refreshCrosshair
    STATE_WATCHERS.uiTransp = function(v)
        if SHELL then SHELL.MAIN.BackgroundTransparency = v end
    end
    STATE_WATCHERS.theme = function(v) applyTheme(v); T.applyBackground(); T.refreshThemeList() end
    STATE_WATCHERS.accHue = function() if S.theme == "ozel" then applyTheme("ozel") end end
    STATE_WATCHERS.uiScale = applyScale
    for _, k in ipairs({ "menuW", "menuH", "cornerPx", "btnH", "fontSize", "pad", "scrollOn" }) do STATE_WATCHERS[k] = applyScale end
    STATE_WATCHERS.fovOn = T.applyFov
    STATE_WATCHERS.weather = T.applyWeather
    STATE_WATCHERS.weatherInt = function()
        if T.WX.pr then T.WX.k = 0.4 + 1.2 * S.weatherInt; T.wxLight(); T.wxOverlay(); T.wxSound() end
    end
    STATE_WATCHERS.todOn = function() if S.todOn then T.wxTod() else T.applyWeather() end end
    STATE_WATCHERS.tod = function() T.wxTod() end
    STATE_WATCHERS.devMode = T.devApplyVisibility
    STATE_WATCHERS.notifFilter = function() T.notifApplyFilter() end
    STATE_WATCHERS.animOn = function() T.applyBackground() end
    STATE_WATCHERS.fov = T.applyFov
    STATE_WATCHERS.infZoom = T.zoomStep
    STATE_WATCHERS.fullbright = T.applyFullbright
    STATE_WATCHERS.waypointShow = function() T.rebuildWp() end
    STATE_WATCHERS.lang = function()
        T.applyLang()
        T.refreshControls()
        T.refreshTabEditor()
        if SHELL and SHELL.doSearch then SHELL.doSearch() end
    end
    STATE_WATCHERS.espHl = function() if S.esp then T.applyEsp(false) end end
    STATE_WATCHERS.espTag = STATE_WATCHERS.espHl
    STATE_WATCHERS.espDist = STATE_WATCHERS.espHl

    KB_HANDLERS.menu = function() if SHELL then SHELL.toggleMenu() end end
    KB_HANDLERS.emergency = function() emergency() end
    KB_HANDLERS.vfly = function() setFeature("vfly", not S.vfly) end
    KB_HANDLERS.fly = function() setFeature("fly", not S.fly) end
    KB_HANDLERS.noclip = function() setFeature("noclip", not S.noclip) end
    KB_HANDLERS.spin = function() setFeature("spin", not S.spin) end
    KB_HANDLERS.freecam = function() setFeature("freecam", not S.freecam) end
    KB_HANDLERS.route = function() if routeJob then abortRoute("manuel") else T.startRoute(false) end end

    T.safe("loadConfig", T.loadConfig)  -- DÜZELTME: eskiden tanımsız 'loadConfig'

    T.safe("fx", function()
        applyScale(); T.applyBackground(); T.refreshThemeList()
        if S.weather ~= "Açık" or S.todOn then T.applyWeather() end
        T.zoomStep(); T.refreshCrosshair(); T.applyFpsCap(); T.devApplyVisibility()
    end)
    T.safe("profLoad", T.profLoadFile)
    T.safe("customLoad", function()
        T.customLoadFile()
        for _, it in ipairs(T.custom) do T.customBuild(it) end
    end)

    if S.antiAfk then setFeature("antiafk", true) end
    if S.fly then setFeature("fly", true) end
    if S.noclip then setFeature("noclip", true) end
    if S.esp then setFeature("esp", true) end
    if S.perfMode then setFeature("perf", true) end
    if S.freecam then T.setState("freecam", false) end
    T.rebuildWp()
    T.applyFov()
    T.applyLang()
    T.safe("customAuto", function()
        for _, it in ipairs(T.custom) do
            if it.kind == "otomatik" then T.customRun(it, true) end
        end
    end)

    T.notify("RIP X " .. VERSION .. " yüklendi", "ok")
    if not GUI_OK then T.notify("UI derlemesi kısmen başarısız — Sistem > Konsol", "err") end
end

---------------------------------------------------------------- 29. TEMİZLİK
_G.RIPX_CLEANUP = function()
    pcall(T.killAllFeatures)   -- DÜZELTME: tanımsız global'di
    pcall(function() abortRoute(nil) end)
    pcall(function() setVehNoCollide(false) end)
    pcall(function() T.carFlingRestore() end)
    pcall(T.restorePlat)       -- DÜZELTME: tanımsız global'di
    pcall(function() T.applyEsp(false) end)
    pcall(function() T.applyFullbright(false) end)
    pcall(function() T.perf(false) end)
    pcall(function() T.wxRestore() end)
    pcall(function() T.zoomSaved = nil; S.infZoom = false; T.zoomStep() end)
    pcall(function() T.carCollide(false) end)
    pcall(function() T.vflyStop() end)
    pcall(function() RunService:UnbindFromRenderStep("RIPX_FOV") end)
    pcall(function() if T.kbTween then T.kbTween:Cancel() end end)
    pcall(function() if T.OVER then T.OVER:Destroy() end end)
    pcall(function() if T.saveConfig and S.autoSave then T.saveConfig(true) end end)
    pcall(function() if T.wp then T.wp:Destroy() end end)
    pcall(function() UIS.MouseBehavior = Enum.MouseBehavior.Default end)
    pcall(function()
        local c = T.cam()
        if c and c.CameraType == Enum.CameraType.Scriptable then c.CameraType = Enum.CameraType.Custom end
    end)
    for _, c in ipairs(vehWatchers) do pcall(function() c:Disconnect() end) end
    if afkConn then pcall(function() afkConn:Disconnect() end) end
    T.disconnectAll()
    if GUI then pcall(function() GUI:Destroy() end) end
end
