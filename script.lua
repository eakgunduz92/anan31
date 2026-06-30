-- [[ KÜTÜPHANE YÜKLEME ]]
local KavoLib = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()

-- [[ ANA PENCERE ]]
local Window = KavoLib.CreateLib("Eren's Ultimate Shinobi Hub v2.0", "DarkTheme")

-- [[ DEĞİŞKENLER VE AYARLAR ]]
_G.AutoLog = false
_G.SafeMode = true
_G.AdminDetector = true
_G.InfiniteJump = false
_G.AutoSpin = false
_G.SelectedBloodline = "Dingan"
_G.InfiniteChakra = false
_G.AutoStat = false
_G.SelectedStat = "Ninjutsu"

-- [[ SEKMELER ]]
local MainTab = Window:NewTab("Güvenlik & Farm")
local CombatTab = Window:NewTab("Karakter & Çakra")
local SpinTab = Window:NewTab("Bloodline Spin")
local MovementTab = Window:NewTab("PVP & Hareket")

-- [[ SEKSİYONLAR ]]
local MainSection = MainTab:NewSection("Kullanıcı: EREN YERLİ")
local CombatSection = CombatTab:NewSection("Çakra ve Gelişim")
local SpinSection = SpinTab:NewSection("Bloodline Çevirici")
local MovementSection = MovementTab:NewSection("Hız ve Zıplama")

-- ========================================================
-- [ GÜVENLİK KATMANI ]
-- ========================================================
local VirtualUser = game:GetService("VirtualUser")
game:GetService("Players").LocalPlayer.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new(0,0))
end)

MainSection:NewLabel("Anti-AFK Sistemi Arka Planda Aktif!")

task.spawn(function()
    while task.wait(1) do
        if _G.AdminDetector then
            local Players = game:GetService("Players")
            local LocalPlayer = Players.LocalPlayer
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    local distance = (player.Character.HumanoidRootPart.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
                    if distance < 60 then
                        _G.AutoLog = false
                    end
                end
            end
        end
    end
end)

-- ========================================================
-- [ AUTO-FARM MODÜLÜ ]
-- ========================================================
MainSection:NewToggle("Güvenli Oto Kütük (Auto-Log)", "Kütüklere yerin altından vurur.", function(Value)
    _G.AutoLog = Value
    local Player = game.Players.LocalPlayer
    
    task.spawn(function()
        while _G.AutoLog do
            local delayTime = 0.1
            if _G.SafeMode then
                delayTime = math.random(12, 18) / 100
            end
            task.wait(delayTime)
            
            local WorkspaceLogs = game:GetService("Workspace"):FindFirstChild("Training Logs")
            if WorkspaceLogs then
                for _, log in pairs(WorkspaceLogs:GetChildren()) do
                    if log:IsA("BasePart") or log:FindFirstChild("Yumruk") then
                        if Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
                            Player.Character.HumanoidRootPart.CFrame = log.CFrame * CFrame.new(0, -15, 0)
                            game:GetService("Players").LocalPlayer.Character.Combat.RemoteEvent:FireServer("Yumruk")
                            break
                        end
                    end
                end
            end
        end
    end)
end)

MainSection:NewToggle("Rastgele Vuruş Ritmi (Safe Mode)", "Anti-Ban gecikmesi.", function(v) _G.SafeMode = v end)
MainSection:NewToggle("Yakında Oyuncu Olursa Durdur", "Admin koruması.", function(v) _G.AdminDetector = v end)

-- ========================================================
-- [ ÇAKRA & STAT SİSTEMİ ]
-- ========================================================
CombatSection:NewToggle("Sınırsız Çakra (Infinite Chakra)", "Çakrayı otomatik doldurur.", function(Value)
    _G.InfiniteChakra = Value
    task.spawn(function()
        while _G.InfiniteChakra do
            task.wait(0.5)
            if game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("Karakter") then
                game:GetService("Players").LocalPlayer.Character.Combat.RemoteEvent:FireServer("ChargeChakra", true)
            end
        end
    end)
end)

CombatSection:NewDropdown("Geliştirilecek Stat Sec:", "Puanların harcanacağı alan.", {"Ninjutsu", "Taijutsu", "HP", "Chakra"}, function(Value)
    _G.SelectedStat = Value
end)

CombatSection:NewToggle("Otomatik Stat Puanı Bas (Auto Stat)", "Seçilen stata puan yatırır.", function(Value)
    _G.AutoStat = Value
    task.spawn(function()
        while _G.AutoStat do
            task.wait(1)
            game:GetService("Players").LocalPlayer.Character.Combat.RemoteEvent:FireServer("AddStat", _G.SelectedStat, 1)
        end
    end)
end)

-- ========================================================
-- [ AUTO-SPIN MODÜLÜ ]
-- ========================================================
SpinSection:NewDropdown("Aradığın Bloodline'ı Seç:", "Gelmesini istediğin yetenek.", {"Dingan", "Borumaki", "Shindai Akuma", "Kamaki", "Alphirama Shizen", "Deva Sengoku", "Indra Akuma"}, function(Value)
    _G.SelectedBloodline = Value
end)

SpinSection:NewToggle("Otomatik Spin At (Auto Spin)", "Seçilen gelene kadar çevirir.", function(Value)
    _G.AutoSpin = Value
    task.spawn(function()
        while _G.AutoSpin do
            task.wait(2.5)
            local currentBL = game.Players.LocalPlayer.Statz.Bloodline.Slot1.Value
            if currentBL == _G.SelectedBloodline then
                _G.AutoSpin = false
                break
            else
                game:GetService("ReplicatedStorage").BaseRemoteEvent:FireServer("SpinBloodline", 1)
            end
        end
    end)
end)

-- ========================================================
-- [ PVP & HAREKET MODÜLÜ ]
-- ========================================================
game:GetService("UserInputService").JumpRequest:Connect(function()
    if _G.InfiniteJump then
        game:GetService("Players").LocalPlayer.Character:FindFirstChildOfClass('Humanoid'):ChangeState("Jumping")
    end
end)

MovementSection:NewToggle("Sonsuz Zıplama (Infinite Jump)", "Havada zıplamanızı sağlar.", function(Value)
    _G.InfiniteJump = Value
end)

MovementSection:NewSlider("Yürüme Hızı (WalkSpeed)", "Karakter hızı.", 120, 16, function(Value)
    game.Players.LocalPlayer.Character.Humanoid.WalkSpeed = Value
end)
