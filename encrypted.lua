-- ============================================================
-- SCRIPT HUB N - Blox Fruits hub (logic Banana Cat + UI make by N)
-- Tab Information: cap do / beli / fragments / quest / dao / mirage / kitsune /...
-- Tab Farming     : Farm Levels (Normal) | Farm Nearest | Farm Material | Auto Mastery (chon dao, khong quest)
-- Tab Auto Farm   : Kill Mob / Kill Boss / Summon Bosses / Fishing / Chest / Berry / Observation / Devil Fruit (BananaCat)
-- APIs            : _G.AutoFarmNM {Start, Stop, Mode ("Normal"|"Nearest"|"Material"|"Mastery"), Config, Status}
--                    _G.FlySystem {To, Move, Cancel, Stop, SetSpeed, IsFlying}
--                    _G.KillMob / KillBoss / AutoKillBoss / AutoFishing / AutoChest / AutoBerry / FarmObservation / DevilFruit
-- ============================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")

local plr = Players.LocalPlayer
local Remotes = RS:WaitForChild("Remotes")
local CommF = Remotes:WaitForChild("CommF_")

local Net = require(RS:WaitForChild("Modules"):WaitForChild("Net"))
local RegisterAttack = Net:RemoteEvent("RegisterAttack", true)
local RegisterHit = Net:RemoteEvent("RegisterHit", true)

-- dung instance cu neu execute lai (loop/sweep cu se tu dung)
pcall(function() if _G.AutoFarmNM and _G.AutoFarmNM.Stop then _G.AutoFarmNM.Stop() end end)
pcall(function() if _G.FlySystem and _G.FlySystem.Stop then _G.FlySystem.Stop() end end)
pcall(function() if _G.AutoMastery and _G.AutoMastery.Stop then _G.AutoMastery.Stop() end end)
pcall(function() if _G.KillMob and _G.KillMob.Stop then _G.KillMob.Stop() end end)
pcall(function() if _G.KillBoss and _G.KillBoss.Stop then _G.KillBoss.Stop() end end)
pcall(function() if _G.AutoKillBoss and _G.AutoKillBoss.Stop then _G.AutoKillBoss.Stop() end end)
pcall(function() if _G.AutoElite and _G.AutoElite.Stop then _G.AutoElite.Stop() end end)
pcall(function() if _G.AutoFishing and _G.AutoFishing.Stop then _G.AutoFishing.Stop() end end)
pcall(function() if _G.AutoChest and _G.AutoChest.Stop then _G.AutoChest.Stop() end end)
pcall(function() if _G.AutoBerry and _G.AutoBerry.Stop then _G.AutoBerry.Stop() end end)
pcall(function() if _G.FarmObservation and _G.FarmObservation.Stop then _G.FarmObservation.Stop() end end)
pcall(function() if _G.DevilFruit and _G.DevilFruit.Stop then _G.DevilFruit.Stop() end end)
pcall(function() if _G.AutoRaid and _G.AutoRaid.Stop then _G.AutoRaid.Stop() end end)
pcall(function() if _G.AutoYama and _G.AutoYama.Stop then _G.AutoYama.Stop() end end)
pcall(function() if _G.AutoTushita and _G.AutoTushita.Stop then _G.AutoTushita.Stop() end end)
local VIM = game:GetService("VirtualInputManager")
print("[HUB] ck1: services+require+stop-old OK")

-- ============ MODULE ============
local AutoFarm = {
    Enabled = false,
    Status = "idle",
    Mode = "Normal",   -- "Normal" = farm quest | "Nearest" = quai gan nhat | "Material" = material da chon | "Mastery" = xay dung mastery gun/fruit
    Config = {
        Speed = 350,        -- studs/s kiểu source Vxeze (330-350); hạ nếu bị teleport về
        AttackRange = 300,
        QuestRange = 40,
        AutoSeaTravel = true,
        NearestRange = 3000,   -- Nearest: quái trong khoảng này mới farm
        SelectedMaterial = nil, -- Farm Material: ten material (xem MaterialData)
        Island = "Haunted Castle",  -- Mastery: dao farm (Sea 3): "Haunted Castle" | "Chocolate Land"
        KillAt = 30,             -- Mastery: xay dung skill khi HP quai <= % nay
        Method = "Fruit",        -- Mastery: "Fruit" (Z X C V F) | "Gun" (chi Z X)
        Skills = { Z = true, X = true, C = true, V = true, F = false }, -- chieu xay dung (chon tren UI)
        Hold = 0.15,             -- giu phim skill (giay)
        AutoEquipFruit = true,   -- tu mang Blox Fruit khi xay dung skill
        SkillAimbot = true,      -- aim skill vao dau quai
        Weapon = "Melee",       -- Settings: do M1 chinh "Melee"|"Sword"|"Gun"|"Fruit" (tu equip khi farm)
        AutoHaki = true,        -- tu dong bat Aura (Buso) khi join/respawn
        AutoM1 = true,          -- tu dong bam M1 (LeftClickRemote / RegisterHit, copy message31 + 3nn)
        Debug = true,
    },
}
_G.AutoFarmNM = AutoFarm

-- World detect
local World1, World2, World3
if game.PlaceId == 2753915549 or game.PlaceId == 85211729168715 then
    World1 = true
elseif game.PlaceId == 4442272183 or game.PlaceId == 79091703265657 then
    World2 = true
elseif game.PlaceId == 7449423635 or game.PlaceId == 100117331123089 then
    World3 = true
end
local SeaIndex = World1 and 1 or (World2 and 2 or (World3 and 3 or 1))
local Mon, LevelQuest, NameQuest, NameMon, CFrameQuest, CFrameMon
local LastTravel = 0

-- ============ DEBUG CONTEXT: đảo + NPC + lv ============
local ISLANDS = {
    [1] = {
        ["Starter Island"] = Vector3.new(1071, 16, 1427),
        ["Starter Marine"] = Vector3.new(-2573, 7, 2047),
        ["Middle Town"] = Vector3.new(-656, 8, 1437),
        ["Jungle"] = Vector3.new(-1250, 12, 341),
        ["Pirate Village"] = Vector3.new(-1122, 5, 3856),
        ["Desert"] = Vector3.new(1094, 6, 4193),
        ["Frozen Village"] = Vector3.new(1198, 27, -1212),
        ["Marine Ford"] = Vector3.new(-4505, 21, 4261),
        ["Colosseum"] = Vector3.new(-1428, 7, -3014),
        ["Sky Island"] = Vector3.new(-4970, 718, -2622),
        ["Upper Sky"] = Vector3.new(-7952, 5546, -321),
        ["Prison"] = Vector3.new(4854, 6, 740),
        ["Magma Village"] = Vector3.new(-5232, 9, 8468),
        ["Underwater City"] = Vector3.new(61164, 12, 1820),
        ["Fountain City"] = Vector3.new(5133, 5, 4038),
        ["Mob Island"] = Vector3.new(-2850, 7, 5355),
    },
    [2] = {
        ["First Spot"] = Vector3.new(83, 18, 2835),
        ["Cafe"] = Vector3.new(-385, 73, 297),
        ["Kingdom of Rose"] = Vector3.new(-500, 60, 1600),
        ["Green Bit"] = Vector3.new(-2372, 73, -3167),
        ["Colosseum"] = Vector3.new(-1837, 45, 1360),
        ["Flamingo Mansion"] = Vector3.new(-390, 332, 673),
        ["Factory"] = Vector3.new(430, 210, -433),
        ["Docks"] = Vector3.new(-923, 8, 1810),
        ["Doghouse"] = Vector3.new(-1984, 125, -82),
        ["Graveyard"] = Vector3.new(-5710, 126, -775),
        ["Ghost Island"] = Vector3.new(-5572, 195, -795),
        ["Snow Mountain"] = Vector3.new(1385, 454, -4990),
        ["Hot and Cold"] = Vector3.new(-6027, 15, -5072),
        ["Lava"] = Vector3.new(-5280, 7, -5618),
        ["Cursed Ship"] = Vector3.new(902, 125, 33072),
        ["Frosted Island"] = Vector3.new(5400, 28, -6237),
        ["Forgotten Island"] = Vector3.new(-3043, 239, -10192),
        ["Usoapp Island"] = Vector3.new(4749, 8, 2850),
        ["Skull Island"] = Vector3.new(-2956, 123, -9981),
        ["Mansion"] = Vector3.new(-494, 339, 593),
        ["Raid Lab"] = Vector3.new(-6503, 251, -4495),
    },
    [3] = {
        ["Port Town"] = Vector3.new(-287, 30, 5388),
        ["Hydra Town"] = Vector3.new(5289, 1012, 392),
        ["Hydra Arena"] = Vector3.new(5021, 174, -2011),
        ["Great Tree"] = Vector3.new(3000, 100, -6400),
        ["Castle on the Sea"] = Vector3.new(-5502, 324, -2863),
        ["Mansion"] = Vector3.new(-12538, 339, -7817),
        ["Floating Turtle"] = Vector3.new(-10164, 340, -8321),
        ["Turtle Center"] = Vector3.new(-12008, 339, -9179),
        ["Haunted Castle"] = Vector3.new(-9515, 142, 5535),
        ["Peanut Island"] = Vector3.new(-2100, 38, -10106),
        ["Ice Cream Island"] = Vector3.new(-950, 59, -10907),
        ["Cake Land"] = Vector3.new(-1900, 50, -12100),
        ["Chocolate Land"] = Vector3.new(379, 130, -12721),
        ["Tiki Outpost"] = Vector3.new(-16456, 530, 436),
        ["Submerged Island"] = Vector3.new(11000, -2100, 9700),
    },
}

local QuestNPCName = "?"

local function getIslandName(pos)
    if not pos then return "?" end
    local best, bestD = "Biển", 1500
    for name, p in pairs(ISLANDS[SeaIndex] or {}) do
        local d = (pos - p).Magnitude
        if d < bestD then best, bestD = name, d end
    end
    return best
end

local function findQuestNPCName(questId)
    -- Lay ten NPC thuoc quest tu GuideModule.Data.NPCList (r.NPCName + r.InternalQuestName) (3nn:4949)
    if not questId then return "?" end
    local ok, name = pcall(function()
        local m = RS:FindFirstChild("GuideModule")
        local G = m and require(m)
        if G and G.Data and G.Data.NPCList then
            for _, r in pairs(G.Data.NPCList) do
                if type(r) == "table" and r.InternalQuestName == questId and r.NPCName then
                    return tostring(r.NPCName)
                end
            end
        end
        return "?"
    end)
    if ok and name then return name end
    return "?"
end

local function ctx()
    local lvl = (plr.Data and plr.Data.Level and plr.Data.Level.Value) or 0
    local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
    local island = getIslandName(root and root.Position)
    return string.format("S%d | đảo: %s | NPC: %s | Lv.%d", SeaIndex, island, QuestNPCName, lvl)
end

local DBG_LAST, DBG_AT = "", 0
local DBG_SEEN, DBG_COUNT = {}, 0
local function dbg(msg)
    AutoFarm.Status = msg
    if not AutoFarm.Config.Debug then return end
    -- Chi in khi thay doi muc tieu/func: msg nao da in thi bo qua (khong spam moi tick)
    if DBG_SEEN[msg] then return end
    DBG_SEEN[msg] = true
    DBG_COUNT = DBG_COUNT + 1
    if DBG_COUNT > 500 then
        DBG_SEEN, DBG_COUNT = {}, 0
    end
    DBG_LAST, DBG_AT = msg, tick()
    print(string.format("[AutoFarm] %s | %s | %s", os.date("%X"), ctx(), msg))
end

-- ============ CHECK QUEST ============
local function CheckQuest()
    local MyLevel = plr.Data.Level.Value
    if World1 then
        if MyLevel <= 9 then
            Mon, LevelQuest, NameQuest, NameMon = "Bandit", 1, "BanditQuest1", "Bandit"
            CFrameQuest = CFrame.new(1059.37195, 15.4495068, 1550.4231)
            CFrameMon = CFrame.new(1045.9626464844, 27.002508163452, 1560.8203125)
        elseif MyLevel <= 14 then
            Mon, LevelQuest, NameQuest, NameMon = "Monkey", 1, "JungleQuest", "Monkey"
            CFrameQuest = CFrame.new(-1598.08911, 35.5501175, 153.377838)
            CFrameMon = CFrame.new(-1448.5180664062, 67.853012084961, 11.465796470642)
        elseif MyLevel <= 29 then
            Mon, LevelQuest, NameQuest, NameMon = "Gorilla", 2, "JungleQuest", "Gorilla"
            CFrameQuest = CFrame.new(-1598.08911, 35.5501175, 153.377838)
            CFrameMon = CFrame.new(-1129.8836669922, 40.46354675293, -525.42370605469)
        elseif MyLevel <= 39 then
            Mon, LevelQuest, NameQuest, NameMon = "Pirate", 1, "BuggyQuest1", "Pirate"
            CFrameQuest = CFrame.new(-1141.07483, 4.10001802, 3831.5498)
            CFrameMon = CFrame.new(-1103.5134277344, 13.752052307129, 3896.0910644531)
        elseif MyLevel <= 59 then
            Mon, LevelQuest, NameQuest, NameMon = "Brute", 2, "BuggyQuest1", "Brute"
            CFrameQuest = CFrame.new(-1141.07483, 4.10001802, 3831.5498)
            CFrameMon = CFrame.new(-1140.0837402344, 14.809885025024, 4322.9213867188)
        elseif MyLevel <= 74 then
            Mon, LevelQuest, NameQuest, NameMon = "Desert Bandit", 1, "DesertQuest", "Desert Bandit"
            CFrameQuest = CFrame.new(894.488647, 5.14000702, 4392.43359)
            CFrameMon = CFrame.new(924.7998046875, 6.4486746788025, 4481.5859375)
        elseif MyLevel <= 89 then
            Mon, LevelQuest, NameQuest, NameMon = "Desert Officer", 2, "DesertQuest", "Desert Officer"
            CFrameQuest = CFrame.new(894.488647, 5.14000702, 4392.43359)
            CFrameMon = CFrame.new(1608.2822265625, 8.6142244338989, 4371.0073242188)
        elseif MyLevel <= 99 then
            Mon, LevelQuest, NameQuest, NameMon = "Snow Bandit", 1, "SnowQuest", "Snow Bandit"
            CFrameQuest = CFrame.new(1389.74451, 88.1519318, -1298.90796)
            CFrameMon = CFrame.new(1354.3479003906, 87.272773742676, -1393.9465332031)
        elseif MyLevel <= 119 then
            Mon, LevelQuest, NameQuest, NameMon = "Snowman", 2, "SnowQuest", "Snowman"
            CFrameQuest = CFrame.new(1389.74451, 88.1519318, -1298.90796)
            CFrameMon = CFrame.new(1201.6412353516, 144.57958984375, -1550.0670166016)
        elseif MyLevel <= 149 then
            Mon, LevelQuest, NameQuest, NameMon = "Chief Petty Officer", 1, "MarineQuest2", "Chief Petty Officer"
            CFrameQuest = CFrame.new(-5039.58643, 27.3500385, 4324.68018)
            CFrameMon = CFrame.new(-4881.2309570312, 22.652044296265, 4273.7524414062)
        elseif MyLevel <= 174 then
            Mon, LevelQuest, NameQuest, NameMon = "Sky Bandit", 1, "SkyQuest", "Sky Bandit"
            CFrameQuest = CFrame.new(-4839.53027, 716.368591, -2619.44165)
            CFrameMon = CFrame.new(-4953.20703125, 295.74420166016, -2899.2290039062)
        elseif MyLevel <= 189 then
            Mon, LevelQuest, NameQuest, NameMon = "Dark Master", 2, "SkyQuest", "Dark Master"
            CFrameQuest = CFrame.new(-4839.53027, 716.368591, -2619.44165)
            CFrameMon = CFrame.new(-5259.8447265625, 391.39767456055, -2229.0354003906)
        elseif MyLevel <= 209 then
            Mon, LevelQuest, NameQuest, NameMon = "Prisoner", 1, "PrisonerQuest", "Prisoner"
            CFrameQuest = CFrame.new(5308.93115, 1.65517521, 475.120514)
            CFrameMon = CFrame.new(5098.9736328125, -0.3204058110714, 474.23733520508)
        elseif MyLevel <= 249 then
            Mon, LevelQuest, NameQuest, NameMon = "Dangerous Prisoner", 2, "PrisonerQuest", "Dangerous Prisoner"
            CFrameQuest = CFrame.new(5308.93115, 1.65517521, 475.120514)
            CFrameMon = CFrame.new(5654.5634765625, 15.633401870728, 866.29919433594)
        elseif MyLevel <= 274 then
            Mon, LevelQuest, NameQuest, NameMon = "Toga Warrior", 1, "ColosseumQuest", "Toga Warrior"
            CFrameQuest = CFrame.new(-1580.04663, 6.35000277, -2986.47534)
            CFrameMon = CFrame.new(-1820.21484375, 51.683856964111, -2740.6650390625)
        elseif MyLevel <= 299 then
            Mon, LevelQuest, NameQuest, NameMon = "Gladiator", 2, "ColosseumQuest", "Gladiator"
            CFrameQuest = CFrame.new(-1580.04663, 6.35000277, -2986.47534)
            CFrameMon = CFrame.new(-1292.8381347656, 56.380882263184, -3339.0314941406)
        elseif MyLevel <= 324 then
            Mon, LevelQuest, NameQuest, NameMon = "Military Soldier", 1, "MagmaQuest", "Military Soldier"
            CFrameQuest = CFrame.new(-5313.37012, 10.9500084, 8515.29395)
            CFrameMon = CFrame.new(-5411.1645507812, 11.081554412842, 8454.29296875)
        elseif MyLevel <= 374 then
            Mon, LevelQuest, NameQuest, NameMon = "Military Spy", 2, "MagmaQuest", "Military Spy"
            CFrameQuest = CFrame.new(-5313.37012, 10.9500084, 8515.29395)
            CFrameMon = CFrame.new(-5802.8681640625, 86.262413024902, 8828.859375)
        elseif MyLevel <= 399 then
            Mon, LevelQuest, NameQuest, NameMon = "Fishman Warrior", 1, "FishmanQuest", "Fishman Warrior"
            CFrameQuest = CFrame.new(61122.65234375, 18.497442245483, 1569.3997802734)
            CFrameMon = CFrame.new(60878.30078125, 18.482830047607, 1543.7574462891)
        elseif MyLevel <= 449 then
            Mon, LevelQuest, NameQuest, NameMon = "Fishman Commando", 2, "FishmanQuest", "Fishman Commando"
            CFrameQuest = CFrame.new(61122.65234375, 18.497442245483, 1569.3997802734)
            CFrameMon = CFrame.new(61922.6328125, 18.482830047607, 1493.9343261719)
        elseif MyLevel <= 474 then
            Mon, LevelQuest, NameQuest, NameMon = "God's Guard", 1, "SkyExp1Quest", "God's Guard"
            CFrameQuest = CFrame.new(-4721.88867, 843.874695, -1949.96643)
            CFrameMon = CFrame.new(-4710.04296875, 845.27697753906, -1927.3079833984)
        elseif MyLevel <= 524 then
            Mon, LevelQuest, NameQuest, NameMon = "Shanda", 2, "SkyExp1Quest", "Shanda"
            CFrameQuest = CFrame.new(-7859.09814, 5544.19043, -381.476196)
            CFrameMon = CFrame.new(-7678.4897460938, 5566.4038085938, -497.21560668945)
        elseif MyLevel <= 549 then
            Mon, LevelQuest, NameQuest, NameMon = "Royal Squad", 1, "SkyExp2Quest", "Royal Squad"
            CFrameQuest = CFrame.new(-7906.81592, 5634.6626, -1411.99194)
            CFrameMon = CFrame.new(-7624.2524414062, 5658.1333007812, -1467.3542480469)
        elseif MyLevel <= 624 then
            Mon, LevelQuest, NameQuest, NameMon = "Royal Soldier", 2, "SkyExp2Quest", "Royal Soldier"
            CFrameQuest = CFrame.new(-7906.81592, 5634.6626, -1411.99194)
            CFrameMon = CFrame.new(-7836.7534179688, 5645.6640625, -1790.6236572266)
        elseif MyLevel <= 649 then
            Mon, LevelQuest, NameQuest, NameMon = "Galley Pirate", 1, "FountainQuest", "Galley Pirate"
            CFrameQuest = CFrame.new(5259.81982, 37.3500175, 4050.0293)
            CFrameMon = CFrame.new(5551.0219726562, 78.901351928711, 3930.4128417969)
        else
            Mon, LevelQuest, NameQuest, NameMon = "Galley Captain", 2, "FountainQuest", "Galley Captain"
            CFrameQuest = CFrame.new(5259.81982, 37.3500175, 4050.0293)
            CFrameMon = CFrame.new(5441.9516601562, 42.502059936523, 4950.09375)
        end
    elseif World2 then
        if MyLevel <= 724 then
            Mon, LevelQuest, NameQuest, NameMon = "Raider", 1, "Area1Quest", "Raider"
            CFrameQuest = CFrame.new(-429.543518, 71.7699966, 1836.18188)
            CFrameMon = CFrame.new(-728.32672119141, 52.779319763184, 2345.7705078125)
        elseif MyLevel <= 774 then
            Mon, LevelQuest, NameQuest, NameMon = "Mercenary", 2, "Area1Quest", "Mercenary"
            CFrameQuest = CFrame.new(-429.543518, 71.7699966, 1836.18188)
            CFrameMon = CFrame.new(-1004.3244018555, 80.158866882324, 1424.6193847656)
        elseif MyLevel <= 799 then
            Mon, LevelQuest, NameQuest, NameMon = "Swan Pirate", 1, "Area2Quest", "Swan Pirate"
            CFrameQuest = CFrame.new(638.43811, 71.769989, 918.282898)
            CFrameMon = CFrame.new(1068.6643066406, 137.61428833008, 1322.1060791016)
        elseif MyLevel <= 874 then
            Mon, LevelQuest, NameQuest, NameMon = "Factory Staff", 2, "Area2Quest", "Factory Staff"
            CFrameQuest = CFrame.new(632.698608, 73.1055908, 918.666321)
            CFrameMon = CFrame.new(73.078674316406, 81.863441467285, -27.470672607422)
        elseif MyLevel <= 899 then
            Mon, LevelQuest, NameQuest, NameMon = "Marine Lieutenant", 1, "MarineQuest3", "Marine Lieutenant"
            CFrameQuest = CFrame.new(-2440.79639, 71.7140732, -3216.06812)
            CFrameMon = CFrame.new(-2821.3723144531, 75.897277832031, -3070.0891113281)
        elseif MyLevel <= 949 then
            Mon, LevelQuest, NameQuest, NameMon = "Marine Captain", 2, "MarineQuest3", "Marine Captain"
            CFrameQuest = CFrame.new(-2440.79639, 71.7140732, -3216.06812)
            CFrameMon = CFrame.new(-1861.2310791016, 80.176582336426, -3254.6975097656)
        elseif MyLevel <= 974 then
            Mon, LevelQuest, NameQuest, NameMon = "Zombie", 1, "ZombieQuest", "Zombie"
            CFrameQuest = CFrame.new(-5497.06152, 47.5923004, -795.237061)
            CFrameMon = CFrame.new(-5657.7768554688, 78.969734191895, -928.68701171875)
        elseif MyLevel <= 999 then
            Mon, LevelQuest, NameQuest, NameMon = "Vampire", 2, "ZombieQuest", "Vampire"
            CFrameQuest = CFrame.new(-5497.06152, 47.5923004, -795.237061)
            CFrameMon = CFrame.new(-6037.66796875, 32.184638977051, -1340.6597900391)
        elseif MyLevel <= 1049 then
            Mon, LevelQuest, NameQuest, NameMon = "Snow Trooper", 1, "SnowMountainQuest", "Snow Trooper"
            CFrameQuest = CFrame.new(609.858826, 400.119904, -5372.25928)
            CFrameMon = CFrame.new(549.14733886719, 427.38705444336, -5563.6987304688)
        elseif MyLevel <= 1099 then
            Mon, LevelQuest, NameQuest, NameMon = "Winter Warrior", 2, "SnowMountainQuest", "Winter Warrior"
            CFrameQuest = CFrame.new(609.858826, 400.119904, -5372.25928)
            CFrameMon = CFrame.new(1142.7451171875, 475.63980102539, -5199.4165039062)
        elseif MyLevel <= 1124 then
            Mon, LevelQuest, NameQuest, NameMon = "Lab Subordinate", 1, "IceSideQuest", "Lab Subordinate"
            CFrameQuest = CFrame.new(-6064.06885, 15.2422857, -4902.97852)
            CFrameMon = CFrame.new(-5707.4716796875, 15.951709747314, -4513.3920898438)
        elseif MyLevel <= 1174 then
            Mon, LevelQuest, NameQuest, NameMon = "Horned Warrior", 2, "IceSideQuest", "Horned Warrior"
            CFrameQuest = CFrame.new(-6064.06885, 15.2422857, -4902.97852)
            CFrameMon = CFrame.new(-6341.3666992188, 15.951770782471, -5723.162109375)
        elseif MyLevel <= 1199 then
            Mon, LevelQuest, NameQuest, NameMon = "Magma Ninja", 1, "FireSideQuest", "Magma Ninja"
            CFrameQuest = CFrame.new(-5428.03174, 15.0622921, -5299.43457)
            CFrameMon = CFrame.new(-5449.6728515625, 76.658744812012, -5808.2006835938)
        elseif MyLevel <= 1249 then
            Mon, LevelQuest, NameQuest, NameMon = "Lava Pirate", 2, "FireSideQuest", "Lava Pirate"
            CFrameQuest = CFrame.new(-5428.03174, 15.0622921, -5299.43457)
            CFrameMon = CFrame.new(-5213.3315429688, 49.737880706787, -4701.451171875)
        elseif MyLevel <= 1274 then
            Mon, LevelQuest, NameQuest, NameMon = "Ship Deckhand", 1, "ShipQuest1", "Ship Deckhand"
            CFrameQuest = CFrame.new(1037.80127, 125.092171, 32911.6016)
            CFrameMon = CFrame.new(1212.0111083984, 150.79205322266, 33059.24609375)
        elseif MyLevel <= 1299 then
            Mon, LevelQuest, NameQuest, NameMon = "Ship Engineer", 2, "ShipQuest1", "Ship Engineer"
            CFrameQuest = CFrame.new(1037.80127, 125.092171, 32911.6016)
            CFrameMon = CFrame.new(919.47863769531, 43.544013977051, 32779.96875)
        elseif MyLevel <= 1324 then
            Mon, LevelQuest, NameQuest, NameMon = "Ship Steward", 1, "ShipQuest2", "Ship Steward"
            CFrameQuest = CFrame.new(968.80957, 125.092171, 33244.125)
            CFrameMon = CFrame.new(919.43853759766, 129.55599975586, 33436.03515625)
        elseif MyLevel <= 1349 then
            Mon, LevelQuest, NameQuest, NameMon = "Ship Officer", 2, "ShipQuest2", "Ship Officer"
            CFrameQuest = CFrame.new(968.80957, 125.092171, 33244.125)
            CFrameMon = CFrame.new(1036.0179443359, 181.4390411377, 33315.7265625)
        elseif MyLevel <= 1374 then
            Mon, LevelQuest, NameQuest, NameMon = "Arctic Warrior", 1, "FrostQuest", "Arctic Warrior"
            CFrameQuest = CFrame.new(5667.6582, 26.7997818, -6486.08984)
            CFrameMon = CFrame.new(5966.24609375, 62.970020294189, -6179.3828125)
        elseif MyLevel <= 1424 then
            Mon, LevelQuest, NameQuest, NameMon = "Snow Lurker", 2, "FrostQuest", "Snow Lurker"
            CFrameQuest = CFrame.new(5667.6582, 26.7997818, -6486.08984)
            CFrameMon = CFrame.new(5407.0737304688, 69.194374084473, -6880.8803710938)
        elseif MyLevel <= 1449 then
            Mon, LevelQuest, NameQuest, NameMon = "Sea Soldier", 1, "ForgottenQuest", "Sea Soldier"
            CFrameQuest = CFrame.new(-3054.44458, 235.544281, -10142.8193)
            CFrameMon = CFrame.new(-3028.2236328125, 64.674514770508, -9775.4267578125)
        else
            Mon, LevelQuest, NameQuest, NameMon = "Water Fighter", 2, "ForgottenQuest", "Water Fighter"
            CFrameQuest = CFrame.new(-3054.44458, 235.544281, -10142.8193)
            CFrameMon = CFrame.new(-3352.9013671875, 285.01556396484, -10534.841796875)
        end
    elseif World3 then
        if MyLevel <= 1524 then
            Mon, LevelQuest, NameQuest, NameMon = "Pirate Millionaire", 1, "PiratePortQuest", "Pirate Millionaire"
            CFrameQuest = CFrame.new(-450.104645, 107.681458, 5950.72607)
            CFrameMon = CFrame.new(-245.99638366699, 47.30615234375, 5584.1005859375)
        elseif MyLevel <= 1574 then
            Mon, LevelQuest, NameQuest, NameMon = "Pistol Billionaire", 2, "PiratePortQuest", "Pistol Billionaire"
            CFrameQuest = CFrame.new(-450.104645, 107.681458, 5950.72607)
            CFrameMon = CFrame.new(-54.8110352, 83.7698746, 5947.84082)
        elseif MyLevel <= 1599 then
            Mon, LevelQuest, NameQuest, NameMon = "Dragon Crew Warrior", 1, "DragonCrewQuest", "Dragon Crew Warrior"
            CFrameQuest = CFrame.new(6750.4931640625, 127.44916534424, -711.03088378906)
            CFrameMon = CFrame.new(6709.76367, 52.3442993, -1139.02966)
        elseif MyLevel <= 1624 then
            Mon, LevelQuest, NameQuest, NameMon = "Dragon Crew Archer", 2, "DragonCrewQuest", "Dragon Crew Archer"
            CFrameQuest = CFrame.new(6750.4931640625, 127.44916534424, -711.03088378906)
            CFrameMon = CFrame.new(6668.76172, 481.376923, 329.12207)
        elseif MyLevel <= 1649 then
            Mon, LevelQuest, NameQuest, NameMon = "Hydra Enforcer", 1, "VenomCrewQuest", "Hydra Enforcer"
            CFrameQuest = CFrame.new(5206.4018554688, 1004.1049804688, 748.35046386719)
            CFrameMon = CFrame.new(4547.11523, 1003.10217, 334.194824)
        elseif MyLevel <= 1699 then
            Mon, LevelQuest, NameQuest, NameMon = "Venomous Assailant", 2, "VenomCrewQuest", "Venomous Assailant"
            CFrameQuest = CFrame.new(5206.4018554688, 1004.1049804688, 748.35046386719)
            CFrameMon = CFrame.new(4674.92676, 1134.82654, 996.308838)
        elseif MyLevel <= 1724 then
            Mon, LevelQuest, NameQuest, NameMon = "Marine Commodore", 1, "MarineTreeIsland", "Marine Commodore"
            CFrameQuest = CFrame.new(2180.54126, 27.8156815, -6741.5498)
            CFrameMon = CFrame.new(2286.0078125, 73.133918762207, -7159.8090820312)
        elseif MyLevel <= 1774 then
            Mon, LevelQuest, NameQuest, NameMon = "Marine Rear Admiral", 2, "MarineTreeIsland", "Marine Rear Admiral"
            CFrameQuest = CFrame.new(2179.98828125, 28.731239318848, -6740.0551757813)
            CFrameMon = CFrame.new(3656.7736816406, 160.52406311035, -7001.5986328125)
        elseif MyLevel <= 1799 then
            Mon, LevelQuest, NameQuest, NameMon = "Fishman Raider", 1, "DeepForestIsland3", "Fishman Raider"
            CFrameQuest = CFrame.new(-10581.6563, 330.872955, -8761.18652)
            CFrameMon = CFrame.new(-10407.526367188, 331.76263427734, -8368.5166015625)
        elseif MyLevel <= 1824 then
            Mon, LevelQuest, NameQuest, NameMon = "Fishman Captain", 2, "DeepForestIsland3", "Fishman Captain"
            CFrameQuest = CFrame.new(-10581.6563, 330.872955, -8761.18652)
            CFrameMon = CFrame.new(-10994.701171875, 352.38140869141, -9002.1103515625)
        elseif MyLevel <= 1849 then
            Mon, LevelQuest, NameQuest, NameMon = "Forest Pirate", 1, "DeepForestIsland", "Forest Pirate"
            CFrameQuest = CFrame.new(-13234.04, 331.488495, -7625.40137)
            CFrameMon = CFrame.new(-13274.478515625, 332.37814331055, -7769.5805664062)
        elseif MyLevel <= 1899 then
            Mon, LevelQuest, NameQuest, NameMon = "Mythological Pirate", 2, "DeepForestIsland", "Mythological Pirate"
            CFrameQuest = CFrame.new(-13234.04, 331.488495, -7625.40137)
            CFrameMon = CFrame.new(-13680.607421875, 501.08154296875, -6991.189453125)
        elseif MyLevel <= 1924 then
            Mon, LevelQuest, NameQuest, NameMon = "Jungle Pirate", 1, "DeepForestIsland2", "Jungle Pirate"
            CFrameQuest = CFrame.new(-12680.3818, 389.971039, -9902.01953)
            CFrameMon = CFrame.new(-12256.16015625, 331.73828125, -10485.836914062)
        elseif MyLevel <= 1974 then
            Mon, LevelQuest, NameQuest, NameMon = "Musketeer Pirate", 2, "DeepForestIsland2", "Musketeer Pirate"
            CFrameQuest = CFrame.new(-12680.3818, 389.971039, -9902.01953)
            CFrameMon = CFrame.new(-13457.904296875, 391.54565429688, -9859.177734375)
        elseif MyLevel <= 1999 then
            Mon, LevelQuest, NameQuest, NameMon = "Reborn Skeleton", 1, "HauntedQuest1", "Reborn Skeleton"
            CFrameQuest = CFrame.new(-9479.2168, 141.215088, 5566.09277)
            CFrameMon = CFrame.new(-8763.7236328125, 165.72299194336, 6159.8618164062)
        elseif MyLevel <= 2024 then
            Mon, LevelQuest, NameQuest, NameMon = "Living Zombie", 2, "HauntedQuest1", "Living Zombie"
            CFrameQuest = CFrame.new(-9479.2168, 141.215088, 5566.09277)
            CFrameMon = CFrame.new(-10144.131835938, 138.6266784668, 5838.0888671875)
        elseif MyLevel <= 2049 then
            Mon, LevelQuest, NameQuest, NameMon = "Demonic Soul", 1, "HauntedQuest2", "Demonic Soul"
            CFrameQuest = CFrame.new(-9516.99316, 172.017181, 6078.46533)
            CFrameMon = CFrame.new(-9505.8720703125, 172.10482788086, 6158.9931640625)
        elseif MyLevel <= 2074 then
            Mon, LevelQuest, NameQuest, NameMon = "Posessed Mummy", 2, "HauntedQuest2", "Posessed Mummy"
            CFrameQuest = CFrame.new(-9516.99316, 172.017181, 6078.46533)
            CFrameMon = CFrame.new(-9582.0224609375, 6.2515273094177, 6205.478515625)
        elseif MyLevel <= 2099 then
            Mon, LevelQuest, NameQuest, NameMon = "Peanut Scout", 1, "NutsIslandQuest", "Peanut Scout"
            CFrameQuest = CFrame.new(-2104.3908691406, 38.104167938232, -10194.21875)
            CFrameMon = CFrame.new(-2143.2419433594, 47.721984863281, -10029.995117188)
        elseif MyLevel <= 2124 then
            Mon, LevelQuest, NameQuest, NameMon = "Peanut President", 2, "NutsIslandQuest", "Peanut President"
            CFrameQuest = CFrame.new(-2104.3908691406, 38.104167938232, -10194.21875)
            CFrameMon = CFrame.new(-1859.3540039062, 38.103168487549, -10422.4296875)
        elseif MyLevel <= 2149 then
            Mon, LevelQuest, NameQuest, NameMon = "Ice Cream Chef", 1, "IceCreamIslandQuest", "Ice Cream Chef"
            CFrameQuest = CFrame.new(-820.64825439453, 65.819526672363, -10965.795898438)
            CFrameMon = CFrame.new(-872.24658203125, 65.81957244873, -10919.95703125)
        elseif MyLevel <= 2199 then
            Mon, LevelQuest, NameQuest, NameMon = "Ice Cream Commander", 2, "IceCreamIslandQuest", "Ice Cream Commander"
            CFrameQuest = CFrame.new(-820.64825439453, 65.819526672363, -10965.795898438)
            CFrameMon = CFrame.new(-558.06103515625, 112.04895782471, -11290.774414062)
        elseif MyLevel <= 2224 then
            Mon, LevelQuest, NameQuest, NameMon = "Cookie Crafter", 1, "CakeQuest1", "Cookie Crafter"
            CFrameQuest = CFrame.new(-2021.32007, 37.7982254, -12028.7295)
            CFrameMon = CFrame.new(-2374.13671875, 37.798263549805, -12125.30859375)
        elseif MyLevel <= 2249 then
            Mon, LevelQuest, NameQuest, NameMon = "Cake Guard", 2, "CakeQuest1", "Cake Guard"
            CFrameQuest = CFrame.new(-2021.32007, 37.7982254, -12028.7295)
            CFrameMon = CFrame.new(-1598.3070068359, 43.773197174072, -12244.581054688)
        elseif MyLevel <= 2274 then
            Mon, LevelQuest, NameQuest, NameMon = "Baking Staff", 1, "CakeQuest2", "Baking Staff"
            CFrameQuest = CFrame.new(-1927.91602, 37.7981339, -12842.5391)
            CFrameMon = CFrame.new(-1887.8099365234, 77.618507385254, -12998.350585938)
        elseif MyLevel <= 2299 then
            Mon, LevelQuest, NameQuest, NameMon = "Head Baker", 2, "CakeQuest2", "Head Baker"
            CFrameQuest = CFrame.new(-1927.91602, 37.7981339, -12842.5391)
            CFrameMon = CFrame.new(-2216.1882324219, 82.884521484375, -12869.293945312)
        elseif MyLevel <= 2324 then
            Mon, LevelQuest, NameQuest, NameMon = "Cocoa Warrior", 1, "ChocQuest1", "Cocoa Warrior"
            CFrameQuest = CFrame.new(233.22836303711, 29.876001358032, -12201.233398438)
            CFrameMon = CFrame.new(-21.553283691406, 80.574996948242, -12352.387695312)
        elseif MyLevel <= 2349 then
            Mon, LevelQuest, NameQuest, NameMon = "Chocolate Bar Battler", 2, "ChocQuest1", "Chocolate Bar Battler"
            CFrameQuest = CFrame.new(233.22836303711, 29.876001358032, -12201.233398438)
            CFrameMon = CFrame.new(582.59057617188, 77.188095092773, -12463.162109375)
        elseif MyLevel <= 2374 then
            Mon, LevelQuest, NameQuest, NameMon = "Sweet Thief", 1, "ChocQuest2", "Sweet Thief"
            CFrameQuest = CFrame.new(150.50663757324, 30.693693161011, -12774.502929688)
            CFrameMon = CFrame.new(165.1884765625, 76.058853149414, -12600.836914062)
        elseif MyLevel <= 2399 then
            Mon, LevelQuest, NameQuest, NameMon = "Candy Rebel", 2, "ChocQuest2", "Candy Rebel"
            CFrameQuest = CFrame.new(150.50663757324, 30.693693161011, -12774.502929688)
            CFrameMon = CFrame.new(134.86563110352, 77.247680664062, -12876.547851562)
        elseif MyLevel <= 2424 then
            Mon, LevelQuest, NameQuest, NameMon = "Candy Pirate", 1, "CandyQuest1", "Candy Pirate"
            CFrameQuest = CFrame.new(-1150.0400390625, 20.378934860229, -14446.334960938)
            CFrameMon = CFrame.new(-1310.5003662109, 26.016523361206, -14562.404296875)
        elseif MyLevel <= 2449 then
            Mon, LevelQuest, NameQuest, NameMon = "Snow Demon", 2, "CandyQuest1", "Snow Demon"
            CFrameQuest = CFrame.new(-1150.0400390625, 20.378934860229, -14446.334960938)
            CFrameMon = CFrame.new(-880.20062255859, 71.247764587402, -14538.609375)
        elseif MyLevel <= 2474 then
            Mon, LevelQuest, NameQuest, NameMon = "Isle Outlaw", 1, "TikiQuest1", "Isle Outlaw"
            CFrameQuest = CFrame.new(-16547.748046875, 61.135334014893, -173.41360473633)
            CFrameMon = CFrame.new(-16442.814453125, 116.13899993896, -264.46377563477)
        elseif MyLevel <= 2524 then
            Mon, LevelQuest, NameQuest, NameMon = "Island Boy", 2, "TikiQuest1", "Island Boy"
            CFrameQuest = CFrame.new(-16547.748046875, 61.135334014893, -173.41360473633)
            CFrameMon = CFrame.new(-16901.26171875, 84.067565917969, -192.88906860352)
        elseif MyLevel <= 2550 then
            Mon, LevelQuest, NameQuest, NameMon = "Isle Champion", 2, "TikiQuest2", "Isle Champion"
            CFrameQuest = CFrame.new(-16539.078125, 55.686328887939, 1051.5738525391)
            CFrameMon = CFrame.new(-16641.6796875, 235.78254699707, 1031.2829589844)
        elseif MyLevel <= 2574 then
            Mon, LevelQuest, NameQuest, NameMon = "Serpent Hunter", 1, "TikiQuest3", "Serpent Hunter"
            CFrameQuest = CFrame.new(-16665.1914, 104.596405, 1579.69434)
            CFrameMon = CFrame.new(-16521.0625, 106.09285, 1488.78467)
        elseif MyLevel <= 2599 then
            Mon, LevelQuest, NameQuest, NameMon = "Skull Slayer", 2, "TikiQuest3", "Skull Slayer"
            CFrameQuest = CFrame.new(-16665.1914, 104.596405, 1579.69434)
            CFrameMon = CFrame.new(-16855.043, 122.457253, 1478.15308)
        elseif MyLevel <= 2624 then
            Mon, LevelQuest, NameQuest, NameMon = "Reef Bandit", 1, "SubmergedQuest1", "Reef Bandits"
            CFrameQuest = CFrame.new(10778.875, -2087.72437, 9265.18359)
            CFrameMon = CFrame.new(11019.1318, -2146.06812, 9342.3916)
        elseif MyLevel <= 2649 then
            Mon, LevelQuest, NameQuest, NameMon = "Coral Pirate", 2, "SubmergedQuest1", "Coral Pirates"
            CFrameQuest = CFrame.new(10778.875, -2087.72437, 9265.18359)
            CFrameMon = CFrame.new(10808.6006, -2030.36145, 9364.2334)
        elseif MyLevel <= 2674 then
            Mon, LevelQuest, NameQuest, NameMon = "Sea Chanter", 1, "SubmergedQuest2", "Sea Chanters"
            CFrameQuest = CFrame.new(10880.6855, -2086.20044, 10032.624)
            CFrameMon = CFrame.new(10671.2715, -2057.59155, 10047.2588)
        elseif MyLevel <= 2750 then
            Mon, LevelQuest, NameQuest, NameMon = "Ocean Prophet", 2, "SubmergedQuest2", "Ocean Prophets"
            CFrameQuest = CFrame.new(10880.6855, -2086.20044, 10032.624)
            CFrameMon = CFrame.new(11008.5195, -2007.72839, 10223.0791)
        else
            Mon, LevelQuest, NameQuest, NameMon = "Ocean Prophet", 2, "SubmergedQuest2", "Ocean Prophets"
            CFrameQuest = CFrame.new(10880.6855, -2086.20044, 10032.624)
            CFrameMon = CFrame.new(11008.5195, -2007.72839, 10223.0791)
        end
    end
end

-- ============ HELPERS ============
local function getRoot()
    local c = plr.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function dist(a, b)
    b = b or (getRoot() and getRoot().Position)
    if not a or not b then return 9e9 end
    if typeof(a) == "CFrame" then a = a.Position end
    if typeof(b) == "CFrame" then b = b.Position end
    return (a - b).Magnitude
end

-- ============ FLY SYSTEM (module: portals + float + movement, engine v3 + teleport portal) ============
local FlySys = (function()
    local function restoreFloat()
        pcall(function()
            local c = game.Players.LocalPlayer.Character
            if not c then return end
            local hum = c:FindFirstChildOfClass("Humanoid")
            if hum then
                if hum.PlatformStand then hum.PlatformStand = false end
                if hum.JumpPower == 0 then
                    hum.JumpPower = _G.AutoFarmSavedJP or 50
                    _G.AutoFarmSavedJP = nil
                end
            end
            local head = c:FindFirstChild("Head")
            if head then
                for _, n in ipairs({ "BodyClip", "eltrul" }) do
                    local b = head:FindFirstChild(n)
                    if b then b:Destroy() end
                end
            end
            local r = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")
            local f = r and r:FindFirstChild("FloatForce")
            if f then f:Destroy() end
            for _, v in ipairs(c:GetDescendants()) do
                if v:IsA("BasePart") then v.CanCollide = true end
            end
        end)
    end
local function getPortals()
    if World3 then
        return {
            Vector3.new(-12471, 374, -7551), Vector3.new(5659, 610, -253.9),
            Vector3.new(-5058.7, 314.5, -3155.8), Vector3.new(-5060.4116, 318.502, -3193.2249), Vector3.new(-12463.8, 374.9, -7523.7),
            Vector3.new(5314.5, 25.4, -125.9), Vector3.new(28282.5, 14896.8, 105.1),
            Vector3.new(-11993.5, 334.7, -8844.1), Vector3.new(5756.8, 610.4, -253.9),
            Vector3.new(5659, 1013, -341), Vector3.new(-16814, 58, 304),
        }
    elseif World2 then
        return {
            Vector3.new(-288.46, 306.13, 597.99), Vector3.new(2284.91, 15.15, 905.48),
            Vector3.new(923.21, 126.97, 32852.83), Vector3.new(-6508.55, 89.03, -132.83),
        }
    else
        return {
            Vector3.new(-4652, 873, -1754), Vector3.new(-7895, 5547, -380),
            Vector3.new(61164, 5, 1820), Vector3.new(3865, 5, -1926),
            Vector3.new(61163.85, 11.76, 1819.78), Vector3.new(3876.28, 35.1, -1939.32),
        }
    end
end

local lastEntrance, entranceBrokenUntil = 0, 0
local function requestEntrance(pos)
    local now = tick()
    -- cooldown 4s + khoa 30s khi server tu choi
    if now - lastEntrance < 4 or now < entranceBrokenUntil then return false end
    lastEntrance = now
    local root = getRoot()
    if not root then return false end
    root.AssemblyLinearVelocity = Vector3.new() -- AnimateEntrance: zero velocity truoc khi goi
    dbg("entrance -> " .. tostring(pos))
    pcall(function() CommF:InvokeServer("GetUnlockables") end) -- AnimateEntrance cung goi truoc khi qua cong
    local okI, ret = pcall(function() return CommF:InvokeServer("requestEntrance", pos) end)
    dbg("entrance ret=" .. tostring(okI and ret) .. " type=" .. type(ret))
    -- AnimateEntrance that: server TRA VECTOR3 -> client set CFrame = teleport that
    if okI and typeof(ret) == "Vector3" and root and root.Parent then
        root.CFrame = CFrame.new(ret)
        return true
    end
    -- test live 10/10/2026: server LUON tra nil (goi tu xa / dung dung portal deu nil)
    dbg("entrance FAIL -> bỏ portal 30s, bay thẳng")
    entranceBrokenUntil = tick() + 30
    return false
end

local function CheckNearestTeleporter(targetPos)
    -- DISABLED (test live 10/10/2026): server LUON tra nil cho requestEntrance
    -- goi tu xa (Manson/Hydra/89 studs/0 studs deu nil). Chi AnimateEntrance cua
    -- game (Touched that vao portal) moi duoc server chap nhan -> hub goi tu xa vo nghia.
    return nil
end

-- Submerged
local DOCK = Vector3.new(-16269.4082, 23.9799957, 1371.66235)
local SUB_LEAVE_NPC = Vector3.new(11427.9189, -2156.36401, 9726.24023)

local function isSubmergedPos(pos)
    if typeof(pos) == "CFrame" then pos = pos.Position end
    return pos.Y < -1500 and pos.X > 9000 and pos.X < 13000
end

local function playerAtSubmerged()
    local attr = plr:GetAttribute("CurrentLocation")
    if attr == "SubmergedIsland" or attr == "Submerged Island" then return true end
    local root = getRoot()
    return root and isSubmergedPos(root.Position) or false
end

local function netRF(name)
    local net = RS:WaitForChild("Modules"):WaitForChild("Net")
    return net:FindFirstChild("RF/" .. name) or require(net):RemoteFunction(name)
end

local function travelToSubmerged()
    dbg("NPC: TravelToSubmergedIsland")
    pcall(function()
        netRF("SubmarineWorkerSpeak"):InvokeServer("TravelToSubmergedIsland")
        CommF:InvokeServer("SetLastSpawnPoint", "SubmergedIsland")
    end)
    task.wait(4)
end

local function leaveSubmerged()
    dbg("NPC: leave Submerged -> Tiki Outpost")
    pcall(function()
        local rf = netRF("SubmarineTransportation")
        rf:InvokeServer("GetAvailableLocations")
        rf:InvokeServer("InitiateTeleport", "Tiki Outpost")
    end)
    task.wait(4)
end

local function ensureFloat()
    local char = plr.Character
    if not char then return end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BasePart") then v.CanCollide = false end
    end
    local head = char:FindFirstChild("Head")
    -- BodyClip: giữ ZERO velocity toàn trục (VxezeHub_Fixed (1).lua:287)
    -- thiếu residual velocity + gravity bị tween giằng -> giật/nhảy, không tới quái
    if head and not head:FindFirstChild("BodyClip") then
        local bv = Instance.new("BodyVelocity")
        bv.Name = "BodyClip"
        bv.Velocity = Vector3.zero
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bv.P = 15000
        bv.Parent = head
    end
    if head and not head:FindFirstChild("eltrul") then
        local bv = Instance.new("BodyVelocity")
        bv.Name = "eltrul"
        bv.MaxForce = Vector3.new(0, math.huge, 0)
        bv.Velocity = Vector3.zero
        bv.Parent = head
    end
    -- khoá nhảy trong lúc farm (message10:3304 JumpPower=0, restore ở Stop)
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and hum.JumpPower ~= 0 then
        _G.AutoFarmSavedJP = _G.AutoFarmSavedJP or hum.JumpPower
        hum.JumpPower = 0
    end
end

-- ============ MOVEMENT: copy TweenService logic từ VxezeHub/kaitun ============
-- 3nn-style: di chuyen per-frame (khong TweenService) + zero velocity + chong keo lai
-- + snap Y trước (root.CFrame = CFrame.new(h.X, target.Y, h.Z)) + no-collide + eltrul
local TS = game:GetService("TweenService")

local MoveGoal = nil
local MoveSt = { lastDist = math.huge, lastImprove = 0, cap = 1000, nextRaise = 0, lastTick = nil }
local function cancelMove()
    MoveGoal = nil
    MoveSt.u, MoveSt.uGoal, MoveSt.prevCur, MoveSt.phase = nil, nil, nil, nil
    pcall(function()
        local c = game.Players.LocalPlayer.Character
        if not c then return end
        local h = c:FindFirstChildOfClass("Humanoid")
        if h and h.PlatformStand then h.PlatformStand = false end
        local r = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")
        local f = r and r:FindFirstChild("FloatForce")
        if f then f:Destroy() end
    end)
    if not AutoFarm.Enabled then restoreFloat() end
end

local function setMoveGoal(target)
    if not target then cancelMove() return end
    local root = (type(getRoot) == "function" and getRoot())
        or (plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"))
        or (game.Players.LocalPlayer.Character
            and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
    if not root then return end
    local cf = typeof(target) == "CFrame" and target or CFrame.new(target)
    cf = CFrame.new(cf.Position)
    local W = (cf.Position - root.Position).Magnitude
    if ensureFloat then ensureFloat() end
    -- 3nn toTarget: <150 studs -> snap ngay (het git o cu ly gan)
    if W < 150 then
        cancelMove()
        root.CFrame = cf
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        return
    end
    -- chi cap nhat dich moi; giu trang thai bam de stepMove phat hien ket
    if not MoveGoal or (MoveGoal.Position - cf.Position).Magnitude > 5 then
        MoveGoal = cf
        MoveSt.lastDist, MoveSt.lastImprove = W, tick()
    end
end

local function stepMove(dt)
    if _G.HubAFKPause then return end -- anti-kick: nghi ngau nhien
    if not MoveGoal then return end
    local root = (type(getRoot) == "function" and getRoot())
        or (plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"))
        or (game.Players.LocalPlayer.Character
            and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
    if not root then cancelMove() return end
    local hum = root.Parent and root.Parent:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then cancelMove() return end
    if hum.Sit then hum.Sit = false end
    if ensureFloat then ensureFloat() end

    pcall(sethiddenproperty, plr, "SimulationRadius", math.huge)

    if not hum.PlatformStand then hum.PlatformStand = true end
    if not root:FindFirstChild("FloatForce") then
        local fv = Instance.new("BodyVelocity")
        fv.Name = "FloatForce"
        fv.Velocity = Vector3.zero
        fv.MaxForce = Vector3.new(100000, 100000, 100000)
        fv.P = 10000
        fv.Parent = root
    end

    local now = tick()
    local dtx = dt or (now - (MoveSt.lastTick or now))
    MoveSt.lastTick = now
    dtx = math.min(math.max(dtx, 0), 0.1)
    if dtx <= 0 then return end

    local goalPos = MoveGoal.Position
    local cur = root.Position
    -- cruise: bay duong thang qua bien dai tai y~50 -> cancelMove -> roi xuong bien -> chet
    -- nen bay cao 250, ha canh khi con 600 studs (mat phang) la dich
    if MoveSt.phase == "cruise" then
        local dxz = Vector3.new(goalPos.X - cur.X, 0, goalPos.Z - cur.Z).Magnitude
        if dxz < 600 then MoveSt.phase = nil end
    elseif (goalPos - cur).Magnitude >= 2000 and goalPos.Y < 150 and cur.Y < 150 then
        MoveSt.phase = "cruise"
    end
    local flyGoal = MoveSt.phase == "cruise" and Vector3.new(goalPos.X, 250, goalPos.Z) or goalPos
    local d = (flyGoal - cur).Magnitude
    if d < 5 then
        if MoveSt.phase == "cruise" then
            MoveSt.phase = nil
            MoveSt.u, MoveSt.uGoal = nil, nil -- giu boi canh, phase tiep theo = ha canh
        else
            root.CFrame = MoveGoal
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            cancelMove()
            return
        end
    end
    if not MoveSt.u or not MoveSt.uGoal or (MoveSt.uGoal - flyGoal).Magnitude > 5 then
        MoveSt.u, MoveSt.uGoal = cur, flyGoal
        MoveSt.lastDist, MoveSt.lastImprove = d, now
        MoveSt.prevCur = nil
    end

    local spd = AutoFarm.Config.Speed
    if d > MoveSt.lastDist + 40 or (MoveSt.prevCur and (cur - MoveSt.prevCur).Magnitude > 40) then
        MoveSt.cap = math.max(math.min(MoveSt.cap, spd) * 0.7, 120)
        MoveSt.u = cur
        MoveSt.lastDist, MoveSt.lastImprove = d, now
    elseif d < MoveSt.lastDist - 5 then
        MoveSt.lastDist, MoveSt.lastImprove = d, now
    elseif now - MoveSt.lastImprove > 2.5 then
        cancelMove()
        return
    end
    MoveSt.prevCur = cur

    if now >= MoveSt.nextRaise then
        MoveSt.cap = math.min(MoveSt.cap * 1.08, spd)
        MoveSt.nextRaise = now + 1.5
    end
    local step = math.min(spd, MoveSt.cap) * dtx
    step = math.min(step, 18)
    local j = goalPos - MoveSt.u
    local jm = j.Magnitude
    if jm <= 0.05 or step >= jm then
        MoveSt.u = goalPos
    else
        MoveSt.u = MoveSt.u + j * (step / jm)
    end
    root.CFrame = CFrame.new(MoveSt.u)
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
end

local function tweenTo(target)
    if not target then return end
    local root = getRoot()
    if not root then return end
    local cf = typeof(target) == "CFrame" and target or CFrame.new(target)
    local d = dist(cf.Position)
    if d < 3 then
        cancelMove()
        root.CFrame = cf
        return
    end

    -- Rời Underwater
    if World1 and plr:GetAttribute("CurrentLocation") == "Underwater City" and d >= 3000 then
        requestEntrance(Vector3.new(3864, 6, -1926))
        return
    end

    -- Submerged 2 chiều
    if SeaIndex == 3 then
        local atSub = playerAtSubmerged()
        local toSub = isSubmergedPos(cf.Position)
        if toSub and not atSub then
            if dist(DOCK) > 60 then return tweenTo(CFrame.new(DOCK)) end
            cancelMove()
            travelToSubmerged()
            return
        elseif atSub and not toSub then
            if dist(SUB_LEAVE_NPC) > 30 then return tweenTo(CFrame.new(SUB_LEAVE_NPC)) end
            cancelMove()
            leaveSubmerged()
            return
        end
    end

    -- Portal nhanh (server teleport) - CHỈ return khi teleport THẬT SỰ xảy ra
    -- cost model: entrance chi duoc chon khi tiet kiem > T_ENTER (xem CheckNearestTeleporter)
    if tick() > entranceBrokenUntil and d >= 1500 then
        local portal = CheckNearestTeleporter(cf.Position)
        if portal and requestEntrance(portal) then return end
    end

    setMoveGoal(cf)  -- tween nhanh kiểu source (Speed studs/s)
end

    -- ==== fly API (cac feature "require" chung instance nay) ====
    local conn = nil
    local function ensureConn()
        if conn and conn.Connected then return end
        conn = RunService.Heartbeat:Connect(function(dt)
            pcall(stepMove, dt)
        end)
    end

    return {
        To = function(target)
            if target then ensureConn() end
            return tweenTo(target)
        end,
        Move = function(target)
            if not target then return cancelMove() end
            ensureConn()
            return setMoveGoal(target)
        end,
        Cancel = cancelMove,
        Stop = function()
            cancelMove()
            restoreFloat()
            if conn then conn:Disconnect() conn = nil end
        end,
        SetSpeed = function(v)
            AutoFarm.Config.Speed = v
        end,
        IsFlying = function()
            return MoveGoal ~= nil
        end,
    }
end)()
_G.FlySystem = FlySys
print("[HUB] ck2: flysys module OK")

-- ============ QUEST GUI ============
local function getClaimQuest()
    local ok, ret = pcall(function()
        local q = plr.PlayerGui and plr.PlayerGui:FindFirstChild("Main")
            and plr.PlayerGui.Main:FindFirstChild("Quest")
        if not (q and q.Visible) then return nil end
        local title = q.Container.QuestTitle.Title.Text
        local mob = title:gsub("%s*Defeat%s*(%d*)%s*(.-)%s*%b()", "%2")
        if type(mob) == "string" then mob = mob:gsub("Military ", "Mil. ") end
        return mob, title
    end)
    if ok then return ret end
    return nil
end

local function questMatch(claim)
    if not claim or not Mon then return false end
    local c, m, n = tostring(claim):lower(), tostring(Mon):lower(), tostring(NameMon or Mon):lower()
    if c == m or c == n or c == m .. "s" or c == n .. "s" then return true end
    if m ~= "" and (string.find(c, m, 1, true) or string.find(m, c, 1, true)) then return true end
    if n ~= "" and (string.find(c, n, 1, true) or string.find(n, c, 1, true)) then return true end
    return false
end

local function equipWeapon()
    -- chon DUNG loai do theo Settings (khong chon ngau nhien Sword nua - kiem thieu stat se khong dam)
    local want = AutoFarm.Config.Weapon or "Melee"
    if AutoFarm.Mode == "Mastery" and AutoFarm.Config.Method == "Gun" then
        want = "Gun"  -- Mastery Gun: can sung cho M1 + skill Z/X
    end
    local tip = want == "Fruit" and "Blox Fruit" or want
    local c = plr.Character
    if not c then return end
    local tool = c:FindFirstChildOfClass("Tool")
    if tool and tool.ToolTip == tip then return end
    local bp = plr:FindFirstChild("Backpack")
    if not bp then return end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip == tip then
            local hum = c:FindFirstChildOfClass("Humanoid")
            if hum then hum:EquipTool(t) end
            return
        end
    end
end

local function getMonSorted()
    local list = {}
    for _, src in ipairs({ RS, workspace.Enemies }) do
        for _, m in ipairs(src:GetChildren()) do
            if m:FindFirstChild("Humanoid") and m:FindFirstChild("HumanoidRootPart") and m.Humanoid.Health > 0 then
                table.insert(list, m)
            end
        end
    end
    local seaBeasts = workspace:FindFirstChild("SeaBeasts")
    if seaBeasts then
        for _, m in ipairs(seaBeasts:GetChildren()) do
            if m:FindFirstChild("Humanoid") and m:FindFirstChild("HumanoidRootPart") and m.Humanoid.Health > 0 then
                table.insert(list, m)
            end
        end
    end
    table.sort(list, function(a, b)
        return dist(a.HumanoidRootPart.CFrame) < dist(b.HumanoidRootPart.CFrame)
    end)
    return list
end

local function findMob(name)
    if not name then return nil end
    for _, m in ipairs(getMonSorted()) do
        if (m:GetAttribute("FailureCount") or 0) < 10
            and (m.Name == name or m.Name == name .. "s" or string.find(m.Name, name, 1, true)) then
            return m
        end
    end
    return nil
end

-- ============ MOB FLY (copy từ VxezeHub/kaitun) ============
-- Vxeze CaculateCircreDirection: điểm quay quanh quái (radius 40, +20°/lần), +35Y
local circleAngle = 0
local function circleTarget(mobCFrame)
    circleAngle = (circleAngle + 20) % 360
    local r = math.rad(circleAngle)
    local h = mobCFrame.Position + Vector3.new(math.cos(r) * 40, 0, math.sin(r) * 40)
    local p = Vector3.new(math.floor(h.X / 10) * 10, math.floor(h.Y / 10) * 10, math.floor(h.Z / 10) * 10)
    return CFrame.new(p) + Vector3.new(0, 35, 0)
end

-- kaitun MobRegions: vùng spawn của quái (FortBuilderReplicatedSpawnPositionsFolder)
local MobRegions = {}
pcall(function()
    local folder = RS:FindFirstChild("FortBuilderReplicatedSpawnPositionsFolder")
    if folder then
        for _, v in ipairs(folder:GetChildren()) do
            MobRegions[v.Name] = MobRegions[v.Name] or {}
            pcall(function() table.insert(MobRegions[v.Name], v:GetModelCFrame()) end)
        end
    end
end)
local SpawnIdx = 0

-- ============ QUEST ACTIVE (message.txt): remote QuestUpdate, không phụ thuộc GUI ============
local ActiveQuestMob, ActiveQuestName = "", ""
pcall(function()
    RS.Remotes.QuestUpdate.OnClientEvent:Connect(function(data)
        if data and type(data) == "table" then
            ActiveQuestMob = ""
            if data.Progress then
                for k in pairs(data.Progress) do
                    ActiveQuestMob = tostring(k)
                    break
                end
            end
            ActiveQuestName = tostring(data.InternalQuestName or ActiveQuestName)
        else
            ActiveQuestMob, ActiveQuestName = "", ""
        end
        dbg("QuestUpdate -> " .. (ActiveQuestMob ~= "" and (ActiveQuestMob .. " (" .. ActiveQuestName .. ")") or "none"))
    end)
end)

local function getActiveClaim()
    if ActiveQuestMob ~= "" then return ActiveQuestMob end
    return getClaimQuest()
end

-- gom quái kiểu message.txt: stack tối đa 3 con trong 180 studs (isnetworkowner)
local function bringMob(name)
    local root = getRoot()
    if not root then return end
    local targets = {}
    for _, x in ipairs(workspace.Enemies:GetChildren()) do
        local h = x:FindFirstChildOfClass("Humanoid")
        if x.PrimaryPart and h and h.Health > 0
            and (not name or x.Name == name)
            and (x.PrimaryPart.Position - root.Position).Magnitude <= 180 then
            targets[#targets + 1] = x
            if #targets == 3 then break end
        end
    end
    if #targets == 0 then return end
    local t = targets[1].PrimaryPart.CFrame
    for _, x in ipairs(targets) do
        pcall(function()
            if isnetworkowner(x.PrimaryPart) then x.PrimaryPart.CFrame = t end
        end)
    end
end

-- vùng spawn: FortBuilderReplicatedSpawnPositionsFolder + workspace._WorldOrigin.EnemySpawns
local function getSpawnCFrames(name)
    local out = {}
    local regions = MobRegions[name]
    if regions then
        for _, c in ipairs(regions) do out[#out + 1] = c end
    end
    pcall(function()
        local es = workspace._WorldOrigin:FindFirstChild("EnemySpawns")
        if es then
            for _, v in ipairs(es:GetChildren()) do
                if v.Name == name then out[#out + 1] = v:GetPivot() end
            end
        end
    end)
    return out
end

local function seaTravel()
    if not AutoFarm.Config.AutoSeaTravel then return end
    if os.time() - LastTravel < 60 then return end
    local lv = plr.Data.Level.Value
    if World1 and lv >= 700 then
        LastTravel = os.time()
        dbg("sea travel: TravelDressrosa (lv " .. lv .. ")")
        pcall(function() CommF:InvokeServer("TravelDressrosa") end)
        task.wait(3)
    elseif World2 and lv >= 1500 then
        LastTravel = os.time()
        pcall(function()
            if not workspace.Map.IceCastle.Hall.LibraryDoor:FindFirstChild("PhoeyuDoor") then
                dbg("sea travel: TravelZou (lv " .. lv .. ")")
                CommF:InvokeServer("TravelZou")
            end
        end)
        task.wait(3)
    end
end

-- ============ AUTO M1 ============
local _atkOnly = nil
local _lastAtk = 0

local function getEnemiesIn(range, only)
    local root = getRoot()
    if not root then return {} end
    local targets = {}
    local function scan(container)
        for _, v in ipairs(container:GetChildren()) do
            if only then
                if v == only and v:FindFirstChild("Humanoid") and v:FindFirstChild("HumanoidRootPart")
                    and v.Humanoid.Health > 0 then
                    table.insert(targets, v)
                end
            else
                local hrp, hum = v:FindFirstChild("HumanoidRootPart"), v:FindFirstChild("Humanoid")
                if v ~= plr.Character and hrp and hum and hum.Health > 0
                    and (hrp.Position - root.Position).Magnitude <= range then
                    table.insert(targets, v)
                end
            end
        end
    end
    scan(workspace.Enemies)
    if not only then
        for _, folder in ipairs(workspace.Enemies:GetChildren()) do
            if folder:IsA("Folder") then scan(folder) end
        end
    end
    return targets
end

local function grabMobs(monName)
    if not monName then return end
    pcall(sethiddenproperty, plr, "SimulationRadius", math.huge)
    local root = getRoot()
    if not root then return end
    local sum, count, list = Vector3.zero, 0, {}
    for _, y in ipairs(workspace.Enemies:GetChildren()) do
        if y.Name == monName or string.find(y.Name, tostring(monName), 1, true) then
            local hum, hrp = y:FindFirstChild("Humanoid"), y:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and hrp and not y:GetAttribute("IgnoreGrab")
                and (y:GetAttribute("FailureCount") or 0) <= 12
                and (hrp.Position - root.Position).Magnitude <= 350 then
                sum = sum + hrp.Position
                count = count + 1
                table.insert(list, y)
            end
        end
    end
    if count == 0 then return end
    local mid = CFrame.new(sum / count)
    for _, y in ipairs(list) do
        local hrp = y:FindFirstChild("HumanoidRootPart")
        if hrp then
            local bv = hrp:FindFirstChild("FarmingVelocity")
                or Instance.new("BodyVelocity")
            bv.Name = "FarmingVelocity"
            bv.MaxForce = Vector3.new(4000, 4000, 4000)
            bv.Velocity = Vector3.zero
            bv.Parent = hrp
            local bp = hrp:FindFirstChild("FarmingPosition")
                or Instance.new("BodyPosition")
            bp.Name = "FarmingPosition"
            bp.MaxForce = Vector3.new(4000, 4000, 4000)
            bp.P, bp.D = 4.12, 1000
            bp.Position = mid.Position
            bp.Parent = hrp
            pcall(function() y.HumanoidRootPart.CFrame = mid end)
        end
    end
end

local function buildHitTable(targets)
    local y = { [1] = nil, [2] = {}, [4] = "078da5141" }
    for _, L in pairs(targets) do
        pcall(function()
            if not y[1] then y[1] = L.Head or L.HumanoidRootPart end
            table.insert(y[2], { [1] = L, [2] = L.HumanoidRootPart })
            table.insert(y[2], L)
        end)
    end
    return y
end

-- ============ NEAREST MODE (message 10.txt:2890) ============
local function getNearest()
    local root = getRoot()
    if not root then return nil end
    local range = AutoFarm.Config.NearestRange or 3000
    local best, bestD = nil, range
    local function scan(container)
        for _, v in ipairs(container:GetChildren()) do
            local hrp, hum = v:FindFirstChild("HumanoidRootPart"), v:FindFirstChild("Humanoid")
            if hrp and hum and hum.Health > 0 and v ~= plr.Character then
                local d = (hrp.Position - root.Position).Magnitude
                if d <= bestD then best, bestD = v, d end
            end
        end
    end
    scan(workspace.Enemies)
    for _, folder in ipairs(workspace.Enemies:GetChildren()) do
        if folder:IsA("Folder") then scan(folder) end
    end
    pcall(function()
        local seaBeasts = workspace:FindFirstChild("SeaBeasts")
        if seaBeasts then scan(seaBeasts) end
    end)
    return best, bestD
end

local lastNearestNone = 0
local function nearestStep()
    local mob, d = getNearest()
    if mob and mob.Parent and mob:FindFirstChild("HumanoidRootPart") then
        _atkOnly = mob
        local goal = mob.HumanoidRootPart.Position + (AutoFarm.Config.Weapon == "Fruit" and Vector3.new(0, 5, 5) or Vector3.new(0, 20, 5))
        grabMobs(mob.Name)
        if dist(goal) < 8 then
            FlySys.Cancel()
            bringMob(mob.Name)
            dbg(string.format("nearest: gom + đánh %s (%.0f studs)", mob.Name, d))
        else
            if d > 160 then
                dbg(string.format("nearest: bay tới %s (%.0f studs)", mob.Name, d))
            end
            FlySys.Move(goal)
        end
    else
        _atkOnly = nil
        local now = tick()
        if now - lastNearestNone > 5 then
            lastNearestNone = now
            dbg("nearest: không có quái trong " .. tostring(AutoFarm.Config.NearestRange) .. " studs")
        end
    end
end

print("[HUB] ck3: quest+helpers OK")
-- ============ MATERIAL (3nn NameMaterials:211 + message:2330) ============
local MaterialData = {
    ["Angel Wings"] = {
        mobs = { "God's Guard", "Shanda", "Royal Squad", "Royal Soldier", "Wysper", "Thunder God" },
        spawn = { [1] = Vector3.new(-4698, 845, -1912) },
    },
    ["Leather"] = {
        mobs = { "Brute", "Pirate", "Jungle Pirate", "Musketeer Pirate", "Forest Pirate", "Marine Captain" },
        spawn = {
            [1] = Vector3.new(-1145, 15, 4350),
            [2] = Vector3.new(-2010, 73, -3327),
            [3] = Vector3.new(-11976, 332, -10620),
        },
    },
    ["Scrap Metal"] = {
        mobs = { "Brute", "Pirate", "Jungle Pirate", "Marine Captain" },
        spawn = {
            [1] = Vector3.new(-1145, 15, 4350),
            [2] = Vector3.new(-2010, 73, -3327),
            [3] = Vector3.new(-11976, 332, -10620),
        },
    },
    ["Magma Ore"] = {
        mobs = { "Military Soldier", "Military Spy", "Magma Admiral", "Magma Ninja", "Lava Pirate" },
        spawn = {
            [1] = Vector3.new(-5815, 84, 8820),
            [2] = Vector3.new(-5428, 78, -5959),
        },
    },
    ["Fish Tail"] = {
        mobs = { "Fishman Warrior", "Fishman Commando", "Fishman Lord", "Fishman Raider", "Fishman Captain" },
        spawn = {
            [1] = Vector3.new(61123, 19, 1569),
            [3] = Vector3.new(-10993, 332, -8940),
        },
    },
    ["Ectoplasm"] = {
        mobs = { "Ship Deckhand", "Ship Engineer", "Ship Steward", "Ship Officer", "Cursed Captain" },
        spawn = { [2] = Vector3.new(911, 126, 33160) },
    },
    ["Mystic Droplet"] = {
        mobs = { "Sea Soldier", "Water Fighter" },
        spawn = { [2] = Vector3.new(-3385, 239, -10542) },
    },
    ["Radioactive Material"] = {
        mobs = { "Factory Staff" },
        spawn = { [2] = Vector3.new(295, 73, -56) },
    },
    ["Vampire Fang"] = {
        mobs = { "Vampire" },
        spawn = { [2] = Vector3.new(-6033, 7, -1317) },
    },
    ["Conjured Cocoa"] = {
        mobs = { "Cocoa Warrior", "Chocolate Bar Battler" },
        spawn = { [3] = Vector3.new(620, 78, -12581) },
    },
    ["Dragon Scale"] = {
        mobs = { "Dragon Crew Warrior", "Dragon Crew Archer" },
        spawn = { [3] = Vector3.new(6594, 383, 139) },
    },
    ["Gunpowder"] = {
        mobs = { "Pistol Billionaire" },
        spawn = { [3] = Vector3.new(-469, 74, 5904) },
    },
    ["Mini Tusk"] = {
        mobs = { "Mythological Pirate" },
        spawn = { [3] = Vector3.new(-13545, 470, -6917) },
    },
    ["Bones"] = {
        mobs = { "Reborn Skeleton", "Demonic Soul", "Living Zombie", "Posessed Mummy" },
        spawn = { [3] = Vector3.new(-9515, 142, 5535) },
    },
    ["Demonic Wisp"] = {
        mobs = { "Demonic Soul" },
        spawn = { [3] = Vector3.new(-9515, 142, 5535) },
    },
}

local matLastNone = 0
local function materialStep()
    local mat = AutoFarm.Config.SelectedMaterial
    if not mat or mat == "" then
        if tick() - matLastNone > 5 then
            matLastNone = tick()
            dbg("material: chua chon material trong dropdown")
        end
        return
    end
    local data = MaterialData[mat]
    if not data then
        dbg("material: khong co du lieu " .. tostring(mat))
        return
    end
    local mobSet = {}
    for _, n in ipairs(data.mobs) do mobSet[n] = true end

    local root = getRoot()
    local best, bestD = nil, 9e9
    if root then
        local function scan(container)
            for _, v in ipairs(container:GetChildren()) do
                if mobSet[v.Name] and v ~= plr.Character then
                    local hrp, hum = v:FindFirstChild("HumanoidRootPart"), v:FindFirstChild("Humanoid")
                    if hrp and hum and hum.Health > 0 then
                        local d = (hrp.Position - root.Position).Magnitude
                        if d < bestD then best, bestD = v, d end
                    end
                end
            end
        end
        scan(workspace.Enemies)
        for _, folder in ipairs(workspace.Enemies:GetChildren()) do
            if folder:IsA("Folder") then scan(folder) end
        end
    end

    if best then
        _atkOnly = best
        local goal = best.HumanoidRootPart.Position + (AutoFarm.Config.Weapon == "Fruit" and Vector3.new(0, 5, 5) or Vector3.new(0, 20, 5))
        grabMobs(best.Name)
        if dist(goal) < 8 then
            FlySys.Cancel()
            bringMob(best.Name)
            dbg(string.format("material: gom + danh %s (%.0f studs)", best.Name, bestD))
        else
            if bestD > 160 then
                dbg(string.format("material: bay toi %s (%.0f studs)", best.Name, bestD))
            end
            FlySys.Move(goal)
        end
    else
        _atkOnly = nil
        local sp = data.spawn[SeaIndex]
        local now = tick()
        if not sp then
            if now - matLastNone > 5 then
                matLastNone = now
                dbg("material: " .. mat .. " khong co o Sea" .. SeaIndex)
            end
            return
        end
        if now - matLastNone > 5 then
            matLastNone = now
            dbg("material: khong thay quai -> bay vung spawn " .. mat)
        end
        FlySys.To(CFrame.new(sp + Vector3.new(0, 25, 0)))
    end
end

print("[HUB] ck4: material data OK")
-- ============ AUTO MASTERY (Mode = "Mastery"): skill qua VIM + aimbot (message 10:4047) ============
local SkillAimTarget = nil
local castingSkill = false

local function equipFruit()
    local c = plr.Character
    if not c then return end
    local tool = c:FindFirstChildOfClass("Tool")
    if tool and tool.ToolTip == "Blox Fruit" then return end
    local bp = plr:FindFirstChild("Backpack")
    if not bp then return end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip == "Blox Fruit" then
            local hum = c:FindFirstChildOfClass("Humanoid")
            if hum then hum:EquipTool(t) end
            return
        end
        end
    end

-- Mastery: tim quai trong dam da gom co HP thap nhat (danh cho gate + skill)
local function masteryLowTarget()
    local root = getRoot()
    if not root then return nil end
    local range = AutoFarm.Config.AttackRange or 300
    local best, bestPct = nil, math.huge
    local function scan(c)
        for _, v in ipairs(c:GetChildren()) do
            local hrp, hum = v:FindFirstChild("HumanoidRootPart"), v:FindFirstChild("Humanoid")
            if v ~= plr.Character and hrp and hum and hum.Health > 0
                and (hrp.Position - root.Position).Magnitude <= range then
                local pct = hum.Health / math.max(1, hum.MaxHealth)
                if pct < bestPct then best, bestPct = v, pct end
            end
        end
    end
    scan(workspace.Enemies)
    for _, f in ipairs(workspace.Enemies:GetChildren()) do
        if f:IsA("Folder") then scan(f) end
    end
    return best, bestPct
end

-- Neu dam quai gom duoc co con <= KillAt% -> chan toan bo M1 (mele + fruit), chi dung skill danh con do
local function masteryMeleeBlocked()
    if AutoFarm.Mode ~= "Mastery" then return false end
    local _, pct = masteryLowTarget()
    return pct ~= nil and pct <= AutoFarm.Config.KillAt / 100
end

-- dao farm mastery (ca 2 o Sea 3) - khong quest: bay toi dao -> farm quai quanh do
local MASTERY_ISLANDS = {
    ["Haunted Castle"] = Vector3.new(-9515, 142, 5535), -- lau dai bong toi
    ["Chocolate Land"] = Vector3.new(379, 130, -12721),  -- doi socola
}
local lastMasteryWarn = 0
local function warnMastery(msg)
    local now = tick()
    if now - lastMasteryWarn > 5 then
        lastMasteryWarn = now
        dbg(msg)
    end
end

local function masteryStep()
    -- chi farm o Sea 3 (neu dang o Sea 1/2 -> seaTravel tu dong len neu du level)
    if SeaIndex ~= 3 then
        seaTravel()
        warnMastery("mastery: can Sea3 (hien Sea" .. tostring(SeaIndex) .. ")")
        return
    end
    local islandPos = MASTERY_ISLANDS[AutoFarm.Config.Island]
    if not islandPos then
        warnMastery("mastery: sai ten dao " .. tostring(AutoFarm.Config.Island))
        return
    end
    local root = getRoot()
    if not root then return end

    -- (1) CHUA TOI DAO -> bay toi truoc (copy kieu "bay toi NPC quest" - AutoMastery:1308)
    -- leash 2500 > ban kinh tim quai 1500 -> khong bao gi bi keo lai trong luc dang farm
    if dist(islandPos) > 2500 then
        _atkOnly = nil
        dbg(string.format("mastery: bay toi %s", AutoFarm.Config.Island))
        FlySys.To(CFrame.new(islandPos + Vector3.new(0, 80, 0)))
        return
    end

    -- (2) tim quai gan nhat quanh dao (copy getNearest, them cap vi tri dao)
    local best, bestD = nil, math.huge
    local function scan(container)
        for _, v in ipairs(container:GetChildren()) do
            local hrp, hum = v:FindFirstChild("HumanoidRootPart"), v:FindFirstChild("Humanoid")
            if hrp and hum and hum.Health > 0 and v ~= plr.Character
                and (hrp.Position - islandPos).Magnitude <= 1500 then
                local d = (hrp.Position - root.Position).Magnitude
                if d < bestD then best, bestD = v, d end
            end
        end
    end
    scan(workspace.Enemies)
    for _, folder in ipairs(workspace.Enemies:GetChildren()) do
        if folder:IsA("Folder") then scan(folder) end
    end

    if best and best.Parent then
        -- copy NGUYEN block FARM QUAI (AutoMastery farmStep:1268 / message.txt)
        local part = best.PrimaryPart or best:FindFirstChild("HumanoidRootPart")
        _atkOnly = best
        local pos = part.Position
        local goal = pos + (AutoFarm.Config.Weapon == "Fruit" and Vector3.new(0, 5, 5) or Vector3.new(0, 20, 5))
        local d = dist(pos)
        grabMobs(best.Name)  -- gom tu 350 studs (BodyPosition)
        if dist(goal) < 8 then
            FlySys.Cancel()
            bringMob(best.Name)  -- stack 3 con (isnetworkowner)
            dbg("gom + dau " .. best.Name)
        else
            if d > 160 then
                dbg(string.format("bay toi quai %s (%.0f studs)", best.Name, d))
            end
            FlySys.To(goal)
        end
        return
    end

    -- (3) copy source: chua thay quai -> bay vong vung spawn (MobRegions + EnemySpawns),
    -- loc vung gan dao (AutoMastery farmStep:1289-1303)
    _atkOnly = nil
    local spawns = {}
    local function addSpawn(c)
        if c and (c.Position - islandPos).Magnitude <= 1500 then
            spawns[#spawns + 1] = c
        end
    end
    for _, regions in pairs(MobRegions) do
        for _, c in ipairs(regions) do addSpawn(c) end
    end
    pcall(function()
        local es = workspace._WorldOrigin:FindFirstChild("EnemySpawns")
        if es then
            for _, v in ipairs(es:GetChildren()) do addSpawn(v:GetPivot()) end
        end
    end)
    if #spawns == 0 then
        warnMastery("mastery: khong co quai quanh " .. AutoFarm.Config.Island)
        return
    end
    SpawnIdx = SpawnIdx + 1
    if SpawnIdx > #spawns then SpawnIdx = 1 end
    local spawnGoal = spawns[SpawnIdx].Position + Vector3.new(0, 25, 0)
    dbg("mastery: vung spawn quanh " .. AutoFarm.Config.Island)
    FlySys.To(CFrame.new(spawnGoal))
    if #spawns > 1 and dist(spawnGoal) < 15 then
        SpawnIdx = SpawnIdx + 1  -- toi roi chua thay quai -> vung tiep
    end
end

local function masterySkillStep()
    pcall(function()
        if AutoFarm.Mode ~= "Mastery" then return end
        local t = masteryLowTarget()
        if not (t and t.Parent and t:FindFirstChild("Humanoid")
            and t:FindFirstChild("HumanoidRootPart")) then return end
        if t.Humanoid.Health <= 0 then return end
        if t.Humanoid.Health > t.Humanoid.MaxHealth * AutoFarm.Config.KillAt / 100 then return end
        -- chi xay dung khi gan quai (3nn: <400) - tranh xay dung khi dang bay
        if dist(t.HumanoidRootPart.Position) > 300 then return end
        local keys = {}
        for _, k in ipairs({ "Z", "X", "C", "V", "F" }) do
            if AutoFarm.Config.Skills[k]
                and (AutoFarm.Config.Method ~= "Gun" or k == "Z" or k == "X") then
                keys[#keys + 1] = k
            end
        end
        if #keys == 0 then return end
        castingSkill = true
        if AutoFarm.Config.Method == "Fruit" and AutoFarm.Config.AutoEquipFruit then
            equipFruit()
            task.wait(0.2)
        end
        for _, key in ipairs(keys) do
            if not (t.Parent and t:FindFirstChild("Humanoid") and t.Humanoid.Health > 0) then break end
            SkillAimTarget = (t:FindFirstChild("Head") or t.HumanoidRootPart).Position
            pcall(function()
                VIM:SendKeyEvent(true, key, false, game)
                task.wait(AutoFarm.Config.Hold)
                VIM:SendKeyEvent(false, key, false, game)
            end)
            task.wait(0.1)
        end
        SkillAimTarget = nil
        castingSkill = false
        task.wait(0.3)
    end)
    castingSkill = false
    SkillAimTarget = nil
end

-- aim skill vao dau quai (3nn:19533; chi doi args cua remote aim 1 tham so: #args == 1)
pcall(function()
    if not AutoFarm.Config.SkillAimbot then return end
    local gg = getrawmetatable(game)
    local old = gg.__namecall
    setreadonly(gg, false)
    gg.__namecall = newcclosure(function(self, ...)
        local args = { ... }
        if tostring(getnamecallmethod()) == "FireServer"
            and tostring(self) == "RemoteEvent"
            and #args == 1
            and (typeof(args[1]) == "Vector3" or typeof(args[1]) == "CFrame")
            and SkillAimTarget then
            args[1] = SkillAimTarget
            return old(self, unpack(args))
        end
        return old(self, ...)
    end)
    setreadonly(gg, true)
end)

-- ============ THREADS ============
local connAtk, thrFarm, thrBypass, thrSkill
local lastQuestDebug = ""

local function attackStep()
    if not AutoFarm.Enabled then return end
    local now = tick()
    if now - _lastAtk < 0.05 then return end
    pcall(function()
        if castingSkill then return end
        if masteryMeleeBlocked() then return end
        equipWeapon()
        local only = _atkOnly
        if only and (not only.Parent or not only:FindFirstChild("Humanoid")
            or only.Humanoid.Health <= 0) then
            only, _atkOnly = nil, nil
        end
        local targets = {}
        if only then
            -- source: chỉ attack target quest khi < 150 (mob+35Y)
            local d35 = dist(only.HumanoidRootPart.Position + Vector3.new(0, 35, 0))
            if d35 < 150 then
                targets = getEnemiesIn(AutoFarm.Config.AttackRange, only)
            end
        end
        if #targets == 0 then return end
        local y = buildHitTable(targets)
        if not y[1] then return end
        for _ = 1, 5 do
            RegisterAttack:FireServer(0.1)
            RegisterHit:FireServer(unpack(y))
        end
        _lastAtk = now
        if now % 5 < 0.1 then
            dbg(string.format("attack x5 (%d mob)", #targets))
        end
    end)
end

local function farmStep()
    pcall(function()
        if not getRoot() or not plr.Data then return end
        if AutoFarm.Mode == "Nearest" then
            nearestStep()
            return
        end
        if AutoFarm.Mode == "Material" then
            materialStep()
            return
        end
        if AutoFarm.Mode == "Mastery" then
            masteryStep()
            return
        end
        seaTravel()
        CheckQuest()
        if not NameQuest then return end

        local questKey = tostring(NameQuest) .. ":" .. tostring(Mon)
        if questKey ~= lastQuestDebug then
            lastQuestDebug = questKey
            QuestNPCName = findQuestNPCName(NameQuest)
            dbg(string.format("quest: %s | quái: %s (lv %s)", NameQuest, NameMon, LevelQuest))
        end

        local claimMob = getActiveClaim()

        if claimMob and not questMatch(claimMob) then
            -- đang nhận nhầm quest khác -> hủy (message.txt: AbandonQuest)
            _atkOnly = nil
            dbg("sai quest (" .. tostring(claimMob) .. ") -> abandon")
            pcall(function() CommF:InvokeServer("AbandonQuest") end)
            task.wait(0.5)
        elseif claimMob then
            -- ==== FARM QUÁI (message.txt): bay pivot+(0,20,5); tới nơi gom + đánh ====
            local mob = findMob(claimMob) or findMob(Mon) or findMob(NameMon)
            local part = mob and (mob.PrimaryPart or mob:FindFirstChild("HumanoidRootPart"))
            if mob and part and mob:FindFirstChildOfClass("Humanoid")
                and mob.Humanoid.Health > 0 then
                _atkOnly = mob
                local pos = part.Position
                local goal = pos + (AutoFarm.Config.Weapon == "Fruit" and Vector3.new(0, 5, 5) or Vector3.new(0, 20, 5))
                local d = dist(pos)
                grabMobs(claimMob)  -- gom từ 350 studs (BodyPosition)
                if dist(goal) < 8 then
                    FlySys.Cancel()
                    bringMob(claimMob)  -- stack 3 con (isnetworkowner)
                    dbg("gom + đánh " .. mob.Name)
                else
                    if d > 160 then
                        dbg("bay tới quái " .. mob.Name)
                    end
                    FlySys.To(goal)
                end
            else
                -- chưa thấy quái -> bay vòng vùng spawn (FortBuilder + EnemySpawns)
                _atkOnly = nil
                local spawns = getSpawnCFrames(claimMob)
                if #spawns == 0 then spawns = getSpawnCFrames(Mon) end
                if #spawns == 0 and CFrameMon then spawns = { CFrameMon } end
                if #spawns > 0 then
                    SpawnIdx = SpawnIdx + 1
                    if SpawnIdx > #spawns then SpawnIdx = 1 end
                    local goal = spawns[SpawnIdx].Position + Vector3.new(0, 25, 0)
                    dbg("chưa thấy quái -> vùng spawn " .. tostring(claimMob))
                    FlySys.To(CFrame.new(goal))
                    if #spawns > 1 and dist(goal) < 15 then
                        SpawnIdx = SpawnIdx + 1  -- tới nơi chưa có quái -> vùng tiếp
                    end
                end
            end
        else
            -- chưa nhận quest -> bay NPC nhận
            _atkOnly = nil
            local dQuest = dist(CFrameQuest.Position)
            if dQuest > AutoFarm.Config.QuestRange then
                dbg(string.format("bay tới NPC quest (%.0f studs)", dQuest))
                FlySys.To(CFrameQuest * CFrame.new(0, 5, 3))
            else
                task.wait(1)
                dbg("StartQuest " .. tostring(NameQuest))
                pcall(function() CommF:InvokeServer("StartQuest", NameQuest, LevelQuest) end)
                task.wait(0.5)
            end
        end
    end)
end

-- ============ API ============
function AutoFarm.Start()
    if AutoFarm.Enabled then
        dbg("already running")
        return
    end
    AutoFarm.Enabled = true
    CheckQuest()
    dbg(string.format("START | mode=%s | Sea%d | Lv.%d | %s | speed=%d",
        AutoFarm.Mode, SeaIndex, plr.Data.Level.Value, tostring(NameMon), AutoFarm.Config.Speed))

    thrBypass = task.spawn(function()
        while AutoFarm.Enabled and task.wait(0.1) do
            pcall(function()
                _G.tapCooldown = 0
                if getRoot() then sethiddenproperty(plr, "SimulationRadius", math.huge) end
            end)
        end
    end)

    connAtk = RunService.Heartbeat:Connect(attackStep)

    thrSkill = task.spawn(function()
        while AutoFarm.Enabled and task.wait(0.2) do
            if AutoFarm.Mode == "Mastery" then masterySkillStep() end
        end
    end)

    thrFarm = task.spawn(function()
        while AutoFarm.Enabled and task.wait(0.2) do
            farmStep()
        end
    end)
end

function AutoFarm.Stop()
    if not AutoFarm.Enabled then
        dbg("not running")
        return
    end
    AutoFarm.Enabled = false
    FlySys.Stop()
    _atkOnly = nil
    if connAtk then connAtk:Disconnect() connAtk = nil end
    if thrFarm then task.cancel(thrFarm) thrFarm = nil end
    if thrBypass then task.cancel(thrBypass) thrBypass = nil end
    if thrSkill then task.cancel(thrSkill) thrSkill = nil end
    castingSkill = false
    SkillAimTarget = nil
    -- trả lại JumpPower + gỡ BodyClip/eltrul (message10:3356 restore 50)
    pcall(function()
        local char = plr.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum and hum.JumpPower == 0 then
                hum.JumpPower = _G.AutoFarmSavedJP or 50
            end
            for _, n in ipairs({ "BodyClip", "eltrul" }) do
                local h = char:FindFirstChild("Head")
                if h then local b = h:FindFirstChild(n) if b then b:Destroy() end end
            end
        end
        _G.AutoFarmSavedJP = nil
    end)
    dbg("STOP")
end

-- (khong auto-start: UI toggle se goi AutoFarm.Start())

-- ==== AUTO HAKI (copy message 10:1974 AutoHaki + kaitun:622): join/respawn -> bat Aura ====
task.spawn(function()
    local lastHakiDbg = 0
    while task.wait(1) do
        pcall(function()
            if not AutoFarm.Config.AutoHaki then return end
            local c = plr.Character
            if c and c:FindFirstChild("HumanoidRootPart") and not c:FindFirstChild("HasBuso") then
                CommF:InvokeServer("Buso")
                local now = tick()
                if now - lastHakiDbg > 10 then
                    lastHakiDbg = now
                    dbg("haki: goi bat Aura (Buso)")
                end
            end
        end)
    end
end)
-- ==== AUTO M1: fruit -> LeftClickRemote, con lai register; dich = quai + player trong 60 studs ====
task.spawn(function()
    local lastM1Dbg = 0
    while task.wait(0.1) do
        pcall(function()
            if not AutoFarm.Config.AutoM1 then return end
            if castingSkill then return end
            if masteryMeleeBlocked() then return end
            local c = plr.Character
            if not (c and c:FindFirstChild("HumanoidRootPart")) then return end
            local hum = c:FindFirstChildOfClass("Humanoid")
            if not hum or hum.Health <= 0 then return end
            local enemies = getEnemiesIn(60)
            -- M1 vs player: quet ca workspace.Characters (khong loc team/pvp - user request)
            local targets = enemies
            local chars = workspace:FindFirstChild("Characters")
            if chars then
                local rootPos = c.HumanoidRootPart.Position
                for _, m in ipairs(chars:GetChildren()) do
                    if m ~= c and m:IsA("Model") then
                        local hrp2 = m:FindFirstChild("HumanoidRootPart")
                        local hum2 = m:FindFirstChild("Humanoid")
                        if hrp2 and hum2 and hum2.Health > 0
                            and (hrp2.Position - rootPos).Magnitude <= 60 then
                            table.insert(targets, m)
                        end
                    end
                end
            end
            if #targets == 0 then return end
            local tool = c:FindFirstChildOfClass("Tool")
            local lcr = tool and tool:FindFirstChild("LeftClickRemote")
            if lcr then
                -- message31:633-641: direction = (dich - pivot).Unit, combo = chi so trong volley
                local attackCount = 1
                for _, e in ipairs(targets) do
                    local hrp = e:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        if tool.Name == "Mammoth-Mammoth" then
                            -- 3nn:3961: Mammoth nhan vi tri (1 tham so)
                            lcr:FireServer(hrp.Position)
                        else
                            lcr:FireServer((hrp.Position - c:GetPivot().Position).Unit, attackCount)
                        end
                        attackCount = attackCount + 1
                    end
                end
                local nowL = tick()
                if nowL - lastM1Dbg > 10 then
                    lastM1Dbg = nowL
                    dbg("m1: LCR x" .. (attackCount - 1))
                end
            else
                -- khong co LCR (Melee/Sword...): register nhu truoc (message31 else-branch)
                local ht = buildHitTable(targets)
                if ht[1] then
                    RegisterAttack:FireServer(0.1)
                    RegisterHit:FireServer(unpack(ht))
                end
                local nowR = tick()
                if nowR - lastM1Dbg > 10 then
                    lastM1Dbg = nowR
                    dbg("m1: register x" .. #targets)
                end
            end
        end)
    end
end)
-- ==== ANTI-AFK: chong kick Roblox (~20p idle) + chong handler kick cua Blox Fruits ====
-- source: VxezeKaitun:196 + Xeno Safe Chest Farm BF (disable TAT CA Idled cu, lap 45s) + ccc.lua:5811
-- BF ket noi LocalPlayer.Idled rieng de kick -> phai Disable handler cua game truoc, khong chi dap lai
local vu = game:GetService("VirtualUser")
local function antiAfkTick()
    pcall(function()
        vu:CaptureController()
        vu:ClickButton2(Vector2.new())
    end)
end
pcall(function()
    -- handler cua minh: Idled co xay ra thi dap lai ngay (khong bi khoi phia game kick truoc)
    local myConn = plr.Idled:Connect(function() antiAfkTick() end)
    -- disable handler Idled cua game/BF (tru cua minh); game co the ket noi lai sau respawn -> tiep tuc tat
    task.spawn(function()
        while true do
            task.wait(45)
            pcall(function()
                for _, conn in ipairs(getconnections(plr.Idled)) do
                    if conn ~= myConn then conn:Disable() end
                end
            end)
            antiAfkTick() -- van gui input dinh ky de Roblox khong kick sau ~20p idle
        end
    end)
end)
_G.HubAntiAfkTick = antiAfkTick
print("[HUB] Anti-AFK: disable game Idled + periodic VirtualUser OK")
print("[HUB] ck5: farm/nearest/material steps OK")
-- ===== SERVER HOP API (3nn ServerHopFewest) =====
-- _G.HubHop("ly do", maxPlayers) -> true = da nhan lenh hop (chay ngam), false = cooldown
-- quet API cong khai -> chay server con cho trong, it nguoi nhat, bo server da ghe (reset moi gio)
-- teleport bang __ServerBrowser cua Blox Fruits, fallback TeleportService
do
    local HOP_FILE = "ServerHopVisited.json"
    local hopLastAt = 0
    local hopFired = false       -- chong goi 2 lan khi hop dang chay (BF kick 267)
    local hopLoadedAt = tick()   -- grace: khong hop ngay sau khi vao/execute (du lieu chua day du)
    local hopVisited = {}
    pcall(function()
        hopVisited = game:GetService("HttpService"):JSONDecode(readfile(HOP_FILE))
    end)
    if type(hopVisited) ~= "table" then hopVisited = {} end

    local function hopSaveVisited()
        pcall(function()
            writefile(HOP_FILE, game:GetService("HttpService"):JSONEncode(hopVisited))
        end)
    end

    local function hopFetchServers(maxPages)
        local HttpService = game:GetService("HttpService")
        local servers, cursor = {}, ""
        for page = 1, maxPages do
            local url = "https://games.roblox.com/v1/games/" .. game.PlaceId ..
                "/servers/Public?sortOrder=Asc&limit=100&excludeFullGames=true"
            if cursor ~= "" then url = url .. "&cursor=" .. cursor end
            local ok, res = pcall(function()
                return HttpService:JSONDecode(game:HttpGet(url))
            end)
            if not ok or type(res) ~= "table" or type(res.data) ~= "table" then
                warn("[Hop] loi lay API trang " .. page)
                break
            end
            for _, s in pairs(res.data) do servers[#servers + 1] = s end
            cursor = res.nextPageCursor
            if not cursor or cursor == "null" then break end
        end
        return servers
    end

    local function hopPick(servers, cap)
        local best, bestN = nil, math.huge
        for _, s in pairs(servers) do
            local id = tostring(s.id)
            local n = tonumber(s.playing) or 0
            local mx = tonumber(s.maxPlayers) or 0
            if n < mx and n <= cap and n < bestN
                and hopVisited[id] ~= true and id ~= game.JobId then
                best, bestN = s, n
            end
        end
        return best
    end

    _G.HubHop = function(reason, maxPlayers)
        reason = tostring(reason or "hop")
        maxPlayers = tonumber(maxPlayers) or 3
        local now = tick()
        if now - hopLastAt < 10 then
            print("[HUB] hop: " .. reason .. " - cooldown 10s, bo qua")
            return false
        end
        if hopFired then
            print("[HUB] hop: " .. reason .. " - da gui hop roi, cho lan sau")
            return false
        end
        if not game:IsLoaded() then
            print("[HUB] hop: " .. reason .. " - game chua load xong, bo qua (tran kick)")
            return false
        end
        if now - hopLoadedAt < 10 then
            print("[HUB] hop: " .. reason .. " - vua vao server, cho them 10s (tran kick)")
            return false
        end
        hopLastAt = now
        local hour = os.date("!*t").hour
        if hopVisited._hour ~= hour then
            hopVisited = { _hour = hour }
        end
        print("[HUB] hop: " .. reason .. " - dang tim server it nguoi nhat...")
        task.spawn(function()
            -- kiem tra trang thai truoc khi teleport (BF kick khi chet/o ghe)
            local c = game:GetService("Players").LocalPlayer.Character
            local hum = c and c:FindFirstChildOfClass("Humanoid")
            if hum then
                if hum.Health <= 0 then
                    print("[HUB] hop: " .. reason .. " - dang chet, huy hop (tran kick)")
                    return
                end
                if hum.Sit then
                    hum.Sit = false -- di xuong ghe/thuyen truoc khi hop (tran kick)
                    task.wait(0.6)
                end
            end
            local servers = hopFetchServers(5)
            local target = hopPick(servers, maxPlayers)
            if not target then target = hopPick(servers, math.huge) end
            if not target and #servers > 0 then
                hopVisited = { _hour = hour }
                hopSaveVisited()
                target = hopPick(servers, math.huge)
            end
            if not target then
                warn("[Hop] " .. reason .. " - khong tim thay server moi -> teleport ngau nhien")
                hopFired = true
                local okR = pcall(function() game:GetService("TeleportService"):Teleport(game.PlaceId) end)
                if not okR then hopFired = false end
                return
            end
            local id = tostring(target.id)
            hopVisited[id] = true
            hopSaveVisited()
            print(string.format("[HUB] hop: %s -> server %s (%s nguoi)", reason, id, tostring(target.playing)))
            hopFired = true
            local ok = pcall(function()
                local btn = game:GetService("ReplicatedStorage"):FindFirstChild("__ServerBrowser")
                assert(btn, "no __ServerBrowser")
                btn:InvokeServer("teleport", id)
            end)
            if not ok then
                local ok2 = pcall(function()
                    game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, id)
                end)
                if not ok2 then hopFired = false end
            end
        end)
        return true
    end
    print("[HUB] ckhop: server-hop API (fewest) OK")
end
-- ===== ANTI-KICK AFK =====
-- moi 7-12 phut dung di chuyen 6-15s (random) -> gianh mach; luc nghi van gui input Anti-AFK
_G.HubAFKPause = false
task.spawn(function()
    while true do
        task.wait(math.random(420, 720))
        _G.HubAFKPause = true
        local pauseEnd = tick() + math.random(6, 15)
        while tick() < pauseEnd do
            if _G.HubAntiAfkTick then pcall(_G.HubAntiAfkTick) end
            task.wait(3)
        end
        _G.HubAFKPause = false
    end
end)
print("[HUB] ckafk: anti-kick pause OK")
-- ==== BananaCat farming modules: auto-start stripped, UI drives Start/Stop ====
-- [stripped] Auto Kill Mob.txt -> _G.KillMob
do local okM, errM = pcall(function()
-- Auto Kill Mob - Banana Cat "Auto Kill Mob" (3nn_main:8478) - execute là chạy
-- Copy từ 3nn: TableMob (8479 - list quái từ Quests + EnemySpawns) + FarmSelectMob (8524)
-- API: _G.KillMob { Config.Mobs = {name,...}, Config.UseSkill=false, Start(), Stop(), Refresh() }

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local TS = game:GetService("TweenService")
local VIM = game:GetService("VirtualInputManager")

local plr = Players.LocalPlayer
local Net = require(RS:WaitForChild("Modules"):WaitForChild("Net"))
local RegisterAttack = Net:RemoteEvent("RegisterAttack", true)
local RegisterHit = Net:RemoteEvent("RegisterHit", true)

local KillMob = {
    Enabled = false,
    Status = "idle",
    Config = {
        Mobs = {},          -- { "Monkey", "Banana Guard", ... } (để rỗng = list gợi ý từ Quests)
        Speed = 350,
        UseSkill = false,
        Skills = { "Z", "X", "C" },
        Hold = 0.4,
        Debug = true,
    },
}
_G.KillMob = KillMob

local lastDbg = 0
local function dbg(msg)
    if not KillMob.Config.Debug then return end
    local now = tick()
    if now - lastDbg < 2 then return end
    lastDbg = now
    print(string.format("[KillMob] %s | %s", os.date("%H:%M:%S"), msg))
end

local function getRoot()
    local c = plr.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function dist(a, b)
    b = b or (getRoot() and getRoot().Position)
    if not a or not b then return 9e9 end
    if typeof(a) == "CFrame" then a = a.Position end
    if typeof(b) == "CFrame" then b = b.Position end
    return (a - b).Magnitude
end

local function ensureFloat()
    local char = plr.Character
    if not char then return end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BasePart") then v.CanCollide = false end
    end
    local head = char:FindFirstChild("Head")
    if head and not head:FindFirstChild("eltrul") then
        local bv = Instance.new("BodyVelocity")
        bv.Name = "eltrul"
        bv.MaxForce = Vector3.new(0, math.huge, 0)
        bv.Velocity = Vector3.zero
        bv.Parent = head
    end
end

-- ============ MOVEMENT ============

local MoveGoal = nil
local MoveSt = { lastDist = math.huge, lastImprove = 0, cap = 1000, nextRaise = 0, lastTick = nil }
local function cancelMove()
    MoveGoal = nil
    MoveSt.u, MoveSt.uGoal, MoveSt.prevCur = nil, nil, nil
    pcall(function()
        local c = game.Players.LocalPlayer.Character
        if not c then return end
        local h = c:FindFirstChildOfClass("Humanoid")
        if h and h.PlatformStand then h.PlatformStand = false end
        local r = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")
        local f = r and r:FindFirstChild("FloatForce")
        if f then f:Destroy() end
    end)
end

local function toTarget(target)
    if not target then cancelMove() return end
    local root = (type(getRoot) == "function" and getRoot())
        or (plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"))
        or (game.Players.LocalPlayer.Character
            and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
    if not root then return end
    local cf = typeof(target) == "CFrame" and target or CFrame.new(target)
    cf = CFrame.new(cf.Position)
    local W = (cf.Position - root.Position).Magnitude
    if ensureFloat then ensureFloat() end
    -- 3nn toTarget: <150 studs -> snap ngay (het git o cu ly gan)
    if W < 150 then
        cancelMove()
        root.CFrame = cf
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        return
    end
    -- chi cap nhat dich moi; giu trang thai bam de stepMove phat hien ket
    if not MoveGoal or (MoveGoal.Position - cf.Position).Magnitude > 5 then
        MoveGoal = cf
        MoveSt.lastDist, MoveSt.lastImprove = W, tick()
    end
end

local function stepMove()
    if _G.HubAFKPause then return end -- anti-kick: nghi ngau nhien
    if not MoveGoal then return end
    local root = (type(getRoot) == "function" and getRoot())
        or (plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"))
        or (game.Players.LocalPlayer.Character
            and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
    if not root then cancelMove() return end
    local hum = root.Parent and root.Parent:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then cancelMove() return end
    if hum.Sit then hum.Sit = false end
    if ensureFloat then ensureFloat() end

    pcall(sethiddenproperty, plr, "SimulationRadius", math.huge)

    if not hum.PlatformStand then hum.PlatformStand = true end
    if not root:FindFirstChild("FloatForce") then
        local fv = Instance.new("BodyVelocity")
        fv.Name = "FloatForce"
        fv.Velocity = Vector3.zero
        fv.MaxForce = Vector3.new(100000, 100000, 100000)
        fv.P = 10000
        fv.Parent = root
    end

    local now = tick()
    local dtx = dt or (now - (MoveSt.lastTick or now))
    MoveSt.lastTick = now
    dtx = math.min(math.max(dtx, 0), 0.1)
    if dtx <= 0 then return end

    local goalPos = MoveGoal.Position
    local cur = root.Position
    local d = (goalPos - cur).Magnitude
    if d < 5 then
        root.CFrame = MoveGoal
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        cancelMove()
        return
    end

    if not MoveSt.u or not MoveSt.uGoal or (MoveSt.uGoal - goalPos).Magnitude > 5 then
        MoveSt.u, MoveSt.uGoal = cur, goalPos
        MoveSt.lastDist, MoveSt.lastImprove = d, now
        MoveSt.prevCur = nil
    end

    local spd = KillMob.Config.Speed
    if d > MoveSt.lastDist + 40 or (MoveSt.prevCur and (cur - MoveSt.prevCur).Magnitude > 40) then
        MoveSt.cap = math.max(math.min(MoveSt.cap, spd) * 0.7, 120)
        MoveSt.u = cur
        MoveSt.lastDist, MoveSt.lastImprove = d, now
    elseif d < MoveSt.lastDist - 5 then
        MoveSt.lastDist, MoveSt.lastImprove = d, now
    elseif now - MoveSt.lastImprove > 2.5 then
        cancelMove()
        return
    end
    MoveSt.prevCur = cur

    if now >= MoveSt.nextRaise then
        MoveSt.cap = math.min(MoveSt.cap * 1.08, spd)
        MoveSt.nextRaise = now + 1.5
    end
    local step = math.min(spd, MoveSt.cap) * dtx
    step = math.min(step, 18)
    local j = goalPos - MoveSt.u
    local jm = j.Magnitude
    if jm <= 0.05 or step >= jm then
        MoveSt.u = goalPos
    else
        MoveSt.u = MoveSt.u + j * (step / jm)
    end
    root.CFrame = CFrame.new(MoveSt.u)
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
end

-- ============ LIST QUÁI (3nn TableMob:8479) ============
function KillMob.Refresh()
    local list, seen = {}, {}
    pcall(function()
        local Quests = require(RS.Quests)
        for _, a in pairs(Quests) do
            for _, b in pairs(a) do
                if b.Task then
                    for name, count in pairs(b.Task) do
                        if count > 1 and not seen[name] then
                            seen[name] = true
                            list[#list + 1] = name
                        end
                    end
                end
            end
        end
    end)
    pcall(function()
        local spawns = workspace._WorldOrigin.EnemySpawns
        for _, v in ipairs(spawns:GetChildren()) do
            if v:IsA("BasePart") and not string.find(v.Name, "Boss") and not seen[v.Name] then
                seen[v.Name] = true
                list[#list + 1] = v.Name
            end
        end
    end)
    if #KillMob.Config.Mobs == 0 then
        KillMob.Config.Mobs = { list[1] or "Monkey" }
    end
    dbg("refresh: " .. tostring(#list) .. " tên quái | đang chọn: " .. table.concat(KillMob.Config.Mobs, ", "))
    return list
end

-- ============ TÌM QUÁI / VÙNG SPAWN ============
local function findMob(name)
    local best, bestD = nil, 9e9
    local root = getRoot()
    if not root then return nil end
    local function scan(container)
        for _, v in ipairs(container:GetChildren()) do
            if v:IsA("Model") and (v.Name == name or string.find(v.Name, name, 1, true)) then
                local hrp, hum = v:FindFirstChild("HumanoidRootPart"), v:FindFirstChildOfClass("Humanoid")
                if hrp and hum and hum.Health > 0 and v ~= plr.Character then
                    local d = (hrp.Position - root.Position).Magnitude
                    if d < bestD then best, bestD = v, d end
                end
            end
        end
    end
    scan(workspace.Enemies)
    for _, folder in ipairs(workspace.Enemies:GetChildren()) do
        if folder:IsA("Folder") then scan(folder) end
    end
    return best, bestD
end

local function getSpawnParts(name)
    local out = {}
    pcall(function()
        for _, v in ipairs(workspace._WorldOrigin.EnemySpawns:GetChildren()) do
            if v:IsA("BasePart") and (v.Name == name or string.find(v.Name, name, 1, true)) then
                table.insert(out, v)
            end
        end
    end)
    return out
end

local function detectParts(name)
    local parts = getSpawnParts(name)
    if #parts == 0 then
        pcall(function()
            for _, v in ipairs(workspace:GetDescendants()) do
                if v:IsA("BasePart") and v.Name == name and not v:GetAttribute("Ignored") then
                    table.insert(parts, v)
                end
            end
        end)
    end
    return parts
end

-- ============ GOM + ĐÁNH (3nn FarmSelectMob:8524) ============
local function grabMobs(monName)
    if not monName then return end
    pcall(sethiddenproperty, plr, "SimulationRadius", math.huge)
    local root = getRoot()
    if not root then return end
    local sum, count, list = Vector3.zero, 0, {}
    for _, y in ipairs(workspace.Enemies:GetChildren()) do
        if y.Name == monName or string.find(y.Name, tostring(monName), 1, true) then
            local hum, hrp = y:FindFirstChild("Humanoid"), y:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and hrp and (hrp.Position - root.Position).Magnitude <= 350 then
                sum = sum + hrp.Position
                count = count + 1
                list[#list + 1] = y
            end
        end
    end
    if count == 0 then return end
    local mid = CFrame.new(sum / count)
    for _, y in ipairs(list) do
        local hrp = y:FindFirstChild("HumanoidRootPart")
        if hrp then
            local bp = hrp:FindFirstChild("FarmingPosition") or Instance.new("BodyPosition")
            bp.Name = "FarmingPosition"
            bp.MaxForce = Vector3.new(4000, 4000, 4000)
            bp.P, bp.D = 4.12, 1000
            bp.Position = mid.Position
            bp.Parent = hrp
            pcall(function() y.HumanoidRootPart.CFrame = mid end)
        end
    end
end

local _atkOnly = nil
local _lastAtk = 0

local function getEnemiesIn(range, only)
    local root = getRoot()
    if not root then return {} end
    local targets = {}
    local function scan(container)
        for _, v in ipairs(container:GetChildren()) do
            if only then
                if v == only and v:FindFirstChild("Humanoid") and v:FindFirstChild("HumanoidRootPart")
                    and v.Humanoid.Health > 0 then
                    targets[#targets + 1] = v
                end
            else
                local hrp, hum = v:FindFirstChild("HumanoidRootPart"), v:FindFirstChild("Humanoid")
                if v ~= plr.Character and hrp and hum and hum.Health > 0
                    and (hrp.Position - root.Position).Magnitude <= range then
                    targets[#targets + 1] = v
                end
            end
        end
    end
    scan(workspace.Enemies)
    if not only then
        for _, folder in ipairs(workspace.Enemies:GetChildren()) do
            if folder:IsA("Folder") then scan(folder) end
        end
    end
    return targets
end

local function equipWeapon()
    -- chon do theo Settings > Select Weapon (Melee/Sword/Gun/Fruit)
    local want = "Melee"
    pcall(function()
        local af = _G.AutoFarmNM
        if af and af.Config then want = af.Config.Weapon or "Melee" end
    end)
    local tip = want == "Fruit" and "Blox Fruit" or want
    local c = plr.Character
    if not c then return end
    local tool = c:FindFirstChildOfClass("Tool")
    if tool and tool.ToolTip == tip then return end
    local bp = plr:FindFirstChild("Backpack")
    if not bp then return end
    local hum = c:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip == tip then
            hum:EquipTool(t)
            return
        end
    end
end

local function buildHitTable(targets)
    local y = { [1] = nil, [2] = {}, [4] = "078da5141" }
    for _, L in pairs(targets) do
        pcall(function()
            if not y[1] then y[1] = L.Head or L.HumanoidRootPart end
            table.insert(y[2], { [1] = L, [2] = L.HumanoidRootPart })
            table.insert(y[2], L)
        end)
    end
    return y
end

local _casting = false

local function attackStep()
    if not KillMob.Enabled then return end
    local now = tick()
    if now - _lastAtk < 0.05 then return end
    pcall(function()
        if _casting then return end
        equipWeapon()
        local only = _atkOnly
        if only and (not only.Parent or not only:FindFirstChild("Humanoid")
            or only.Humanoid.Health <= 0) then
            only, _atkOnly = nil, nil
        end
        local targets = {}
        if only then
            local d35 = dist(only.HumanoidRootPart.Position + Vector3.new(0, 35, 0))
            if d35 < 150 then
                targets = getEnemiesIn(300, only)
            end
        end
        if #targets == 0 then return end
        local y = buildHitTable(targets)
        if not y[1] then return end
        for _ = 1, 5 do
            RegisterAttack:FireServer(0.1)
            RegisterHit:FireServer(unpack(y))
        end
        _lastAtk = now
    end)
end

local function skillStep()
    if not KillMob.Config.UseSkill then return end
    pcall(function()
        local t = _atkOnly
        if not (t and t.Parent and t:FindFirstChild("Humanoid")
            and t.Humanoid.Health > 0 and t:FindFirstChild("HumanoidRootPart")) then return end
        if dist(t.HumanoidRootPart.Position) > 300 then return end
        _casting = true
        for _, key in ipairs(KillMob.Config.Skills) do
            if not (t.Parent and t:FindFirstChild("Humanoid") and t.Humanoid.Health > 0) then break end
            pcall(function()
                VIM:SendKeyEvent(true, key, false, game)
                task.wait(KillMob.Config.Hold)
                VIM:SendKeyEvent(false, key, false, game)
            end)
            task.wait(0.1)
        end
        _casting = false
        task.wait(0.3)
    end)
    _casting = false
end

-- ============ FARM LOOP (3nn FarmSelectMob:8524) ============
local SpawnIdx = 0

local function farmOne(name)
    local mob, d = findMob(name)
    if mob then
        _atkOnly = mob
        local goal = mob.HumanoidRootPart.Position + ((_G.AutoFarmNM and _G.AutoFarmNM.Config.Weapon == "Fruit") and Vector3.new(0, 5, 5) or Vector3.new(0, 20, 5))
        grabMobs(name)
        if dist(goal) < 8 then
            cancelMove()
            dbg(string.format("gom + đánh %s (%.0f studs)", mob.Name, d))
        else
            if d > 160 then dbg("bay tới " .. mob.Name) end
            toTarget(goal)
        end
        return true
    end
    _atkOnly = nil
    local parts = detectParts(name)
    if #parts > 0 then
        SpawnIdx = SpawnIdx + 1
        if SpawnIdx > #parts then SpawnIdx = 1 end
        local part = parts[SpawnIdx]
        dbg("chưa thấy -> vùng spawn " .. name)
        toTarget(part.CFrame * CFrame.new(0, 60, 0))
        if dist(part.Position) <= 100 then task.wait(1) end
    else
        dbg("không thấy quái/spawn: " .. name)
        task.wait(2)
    end
    return false
end

local function step()
    pcall(function()
        if not getRoot() then return end
        local mobs = KillMob.Config.Mobs
        if #mobs == 0 then
            dbg("Config.Mobs rỗng -> lấy list gợi ý")
            KillMob.Refresh()
            return
        end
        for _, name in ipairs(mobs) do
            if not KillMob.Enabled then return end
            local mob = findMob(name)
            if mob then
                farmOne(name)
                return
            end
        end
        farmOne(mobs[1])
    end)
end

-- ============ API ============
local connMove, connAtk, thrLoop, thrSkill

function KillMob.Start()
    if KillMob.Enabled then
        dbg("already running")
        return
    end
    KillMob.Enabled = true
    KillMob.Status = "running"
    if #KillMob.Config.Mobs == 0 then KillMob.Refresh() end
    dbg("START | mobs: " .. table.concat(KillMob.Config.Mobs, ", "))
    connMove = RunService.Heartbeat:Connect(function()
        if not KillMob.Enabled then return end
        pcall(stepMove)
    end)
    connAtk = RunService.Heartbeat:Connect(attackStep)
    thrLoop = task.spawn(function()
        while KillMob.Enabled and task.wait(0.2) do
            pcall(step)
        end
    end)
    thrSkill = task.spawn(function()
        while KillMob.Enabled and task.wait(0.4) do
            pcall(skillStep)
        end
    end)
end

function KillMob.Stop()
    if not KillMob.Enabled then
        dbg("not running")
        return
    end
    KillMob.Enabled = false
    KillMob.Status = "idle"
    cancelMove()
    _atkOnly = nil
    if connMove then connMove:Disconnect() connMove = nil end
    if connAtk then connAtk:Disconnect() connAtk = nil end
    if thrLoop then task.cancel(thrLoop) thrLoop = nil end
    if thrSkill then task.cancel(thrSkill) thrSkill = nil end
    _casting = false
    dbg("STOP")
end
end)
if not okM then warn("[HUB] module KillMob load failed: " .. tostring(errM)) end
end
pcall(function() _G.KillMob.Config.Debug = false end)
-- [stripped] Auto Kill Boss.txt -> _G.KillBoss
do local okM, errM = pcall(function()
-- Auto Kill Boss - Banana Cat "Auto Boss" (3nn_main:8596) - execute là chạy
-- Copy từ 3nn: danh sách boss (8597) + TableBoss (8639) + AutoKillBoss (8674) + Hop Server Find Boss
-- API: _G.KillBoss { Config.Boss="Dough King", Config.KillAll=false, Config.HopIfNotFound=false,
--                    Start(), Stop(), Refresh() -> {tên boss đang có} }

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local TS = game:GetService("TweenService")

local plr = Players.LocalPlayer
local Net = require(RS:WaitForChild("Modules"):WaitForChild("Net"))
local RegisterAttack = Net:RemoteEvent("RegisterAttack", true)
local RegisterHit = Net:RemoteEvent("RegisterHit", true)
local CommF = RS.Remotes.CommF_

-- danh sách boss chuẩn (3nn:8597)
local BOSS_LIST = {
    "Gorilla King", "Bobby", "The Saw", "Yeti", "Mob Leader", "Vice Admiral",
    "Saber Expert", "Warden", "Chief Warden", "Swan", "Magma Admiral",
    "Fishman Lord", "Wysper", "Thunder God", "Cyborg", "Ice Admiral",
    "Diamond", "Jeremy", "Orbitus", "Don Swan", "Smoke Admiral",
    "Awakened Ice Admiral", "Tide Keeper", "Stone", "Island Empress",
    "Kilo Admiral", "Captain Elephant", "Beautiful Pirate", "Longma",
    "Cake Queen", "GreyBeard", "Order", "Cursed Captain", "Darkbeard",
    "Soul Reaper", "rip_indra True Form", "Mihawk", "Cake Prince", "Dough King",
}

local KillBoss = {
    Enabled = false,
    Status = "idle",
    Config = {
        Boss = "Dough King",   -- tên trong BOSS_LIST
        KillAll = false,       -- đánh boss bất kỳ đang có
        HopIfNotFound = false, -- không thấy boss -> hop server
        Speed = 350,
        Debug = true,
    },
}
_G.KillBoss = KillBoss

local lastDbg = 0
local function dbg(msg)
    if not KillBoss.Config.Debug then return end
    local now = tick()
    if now - lastDbg < 2 then return end
    lastDbg = now
    print(string.format("[KillBoss] %s | %s", os.date("%H:%M:%S"), msg))
end

local function getRoot()
    local c = plr.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function dist(a, b)
    b = b or (getRoot() and getRoot().Position)
    if not a or not b then return 9e9 end
    if typeof(a) == "CFrame" then a = a.Position end
    if typeof(b) == "CFrame" then b = b.Position end
    return (a - b).Magnitude
end

local function ensureFloat()
    local char = plr.Character
    if not char then return end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BasePart") then v.CanCollide = false end
    end
    local head = char:FindFirstChild("Head")
    if head and not head:FindFirstChild("eltrul") then
        local bv = Instance.new("BodyVelocity")
        bv.Name = "eltrul"
        bv.MaxForce = Vector3.new(0, math.huge, 0)
        bv.Velocity = Vector3.zero
        bv.Parent = head
    end
end

-- ============ MOVEMENT ============

local MoveGoal = nil
local MoveSt = { lastDist = math.huge, lastImprove = 0, cap = 1000, nextRaise = 0, lastTick = nil }
local function cancelMove()
    MoveGoal = nil
    MoveSt.u, MoveSt.uGoal, MoveSt.prevCur = nil, nil, nil
    pcall(function()
        local c = game.Players.LocalPlayer.Character
        if not c then return end
        local h = c:FindFirstChildOfClass("Humanoid")
        if h and h.PlatformStand then h.PlatformStand = false end
        local r = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")
        local f = r and r:FindFirstChild("FloatForce")
        if f then f:Destroy() end
    end)
end

local function toTarget(target)
    if not target then cancelMove() return end
    local root = (type(getRoot) == "function" and getRoot())
        or (plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"))
        or (game.Players.LocalPlayer.Character
            and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
    if not root then return end
    local cf = typeof(target) == "CFrame" and target or CFrame.new(target)
    cf = CFrame.new(cf.Position)
    local W = (cf.Position - root.Position).Magnitude
    if ensureFloat then ensureFloat() end
    -- 3nn toTarget: <150 studs -> snap ngay (het git o cu ly gan)
    if W < 150 then
        cancelMove()
        root.CFrame = cf
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        return
    end
    -- chi cap nhat dich moi; giu trang thai bam de stepMove phat hien ket
    if not MoveGoal or (MoveGoal.Position - cf.Position).Magnitude > 5 then
        MoveGoal = cf
        MoveSt.lastDist, MoveSt.lastImprove = W, tick()
    end
end

local function stepMove()
    if _G.HubAFKPause then return end -- anti-kick: nghi ngau nhien
    if not MoveGoal then return end
    local root = (type(getRoot) == "function" and getRoot())
        or (plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"))
        or (game.Players.LocalPlayer.Character
            and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
    if not root then cancelMove() return end
    local hum = root.Parent and root.Parent:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then cancelMove() return end
    if hum.Sit then hum.Sit = false end
    if ensureFloat then ensureFloat() end

    pcall(sethiddenproperty, plr, "SimulationRadius", math.huge)

    if not hum.PlatformStand then hum.PlatformStand = true end
    if not root:FindFirstChild("FloatForce") then
        local fv = Instance.new("BodyVelocity")
        fv.Name = "FloatForce"
        fv.Velocity = Vector3.zero
        fv.MaxForce = Vector3.new(100000, 100000, 100000)
        fv.P = 10000
        fv.Parent = root
    end

    local now = tick()
    local dtx = dt or (now - (MoveSt.lastTick or now))
    MoveSt.lastTick = now
    dtx = math.min(math.max(dtx, 0), 0.1)
    if dtx <= 0 then return end

    local goalPos = MoveGoal.Position
    local cur = root.Position
    local d = (goalPos - cur).Magnitude
    if d < 5 then
        root.CFrame = MoveGoal
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        cancelMove()
        return
    end

    if not MoveSt.u or not MoveSt.uGoal or (MoveSt.uGoal - goalPos).Magnitude > 5 then
        MoveSt.u, MoveSt.uGoal = cur, goalPos
        MoveSt.lastDist, MoveSt.lastImprove = d, now
        MoveSt.prevCur = nil
    end

    local spd = KillBoss.Config.Speed
    if d > MoveSt.lastDist + 40 or (MoveSt.prevCur and (cur - MoveSt.prevCur).Magnitude > 40) then
        MoveSt.cap = math.max(math.min(MoveSt.cap, spd) * 0.7, 120)
        MoveSt.u = cur
        MoveSt.lastDist, MoveSt.lastImprove = d, now
    elseif d < MoveSt.lastDist - 5 then
        MoveSt.lastDist, MoveSt.lastImprove = d, now
    elseif now - MoveSt.lastImprove > 2.5 then
        cancelMove()
        return
    end
    MoveSt.prevCur = cur

    if now >= MoveSt.nextRaise then
        MoveSt.cap = math.min(MoveSt.cap * 1.08, spd)
        MoveSt.nextRaise = now + 1.5
    end
    local step = math.min(spd, MoveSt.cap) * dtx
    step = math.min(step, 18)
    local j = goalPos - MoveSt.u
    local jm = j.Magnitude
    if jm <= 0.05 or step >= jm then
        MoveSt.u = goalPos
    else
        MoveSt.u = MoveSt.u + j * (step / jm)
    end
    root.CFrame = CFrame.new(MoveSt.u)
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
end

-- ============ TÌM BOSS (3nn TableBoss:8639 - Enemies + ReplicatedStorage) ============
local function findBossIn(container, name)
    for _, v in ipairs(container:GetChildren()) do
        if v:IsA("Model") and (name == nil or v.Name == name) then
            local hrp, hum = v:FindFirstChild("HumanoidRootPart"), v:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 and v ~= plr.Character then
                return v
            end
        end
    end
    return nil
end

function KillBoss.Refresh()
    local present = {}
    local seen = {}
    local function scan(container)
        for _, v in ipairs(container:GetChildren()) do
            if v:IsA("Model") and not seen[v.Name] then
                local hum = v:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 and table.find(BOSS_LIST, v.Name) then
                    seen[v.Name] = true
                    present[#present + 1] = v.Name
                end
            end
        end
    end
    scan(workspace.Enemies)
    scan(RS)
    dbg("boss hiện có: " .. (#present > 0 and table.concat(present, ", ") or "không có"))
    return present
end

local function getTargetBoss()
    if KillBoss.Config.KillAll then
        local list = KillBoss.Refresh()
        if #list > 0 then return list[1] end
        return nil
    end
    local b = KillBoss.Config.Boss
    local m = findBossIn(workspace.Enemies, b) or findBossIn(RS, b)
    return m and m.Name or nil
end

-- ============ ĐÁNH ============
local _atkOnly = nil
local _lastAtk = 0
local _casting = false

local function getEnemiesIn(range, only)
    local root = getRoot()
    if not root then return {} end
    local targets = {}
    local function scan(container)
        for _, v in ipairs(container:GetChildren()) do
            if only then
                if v == only and v:FindFirstChild("Humanoid") and v:FindFirstChild("HumanoidRootPart")
                    and v.Humanoid.Health > 0 then
                    targets[#targets + 1] = v
                end
            else
                local hrp, hum = v:FindFirstChild("HumanoidRootPart"), v:FindFirstChild("Humanoid")
                if v ~= plr.Character and hrp and hum and hum.Health > 0
                    and (hrp.Position - root.Position).Magnitude <= range then
                    targets[#targets + 1] = v
                end
            end
        end
    end
    scan(workspace.Enemies)
    if not only then
        for _, folder in ipairs(workspace.Enemies:GetChildren()) do
            if folder:IsA("Folder") then scan(folder) end
        end
    end
    return targets
end

local function equipWeapon()
    -- chon do theo Settings > Select Weapon (Melee/Sword/Gun/Fruit)
    local want = "Melee"
    pcall(function()
        local af = _G.AutoFarmNM
        if af and af.Config then want = af.Config.Weapon or "Melee" end
    end)
    local tip = want == "Fruit" and "Blox Fruit" or want
    local c = plr.Character
    if not c then return end
    local tool = c:FindFirstChildOfClass("Tool")
    if tool and tool.ToolTip == tip then return end
    local bp = plr:FindFirstChild("Backpack")
    if not bp then return end
    local hum = c:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip == tip then
            hum:EquipTool(t)
            return
        end
    end
end

local function buildHitTable(targets)
    local y = { [1] = nil, [2] = {}, [4] = "078da5141" }
    for _, L in pairs(targets) do
        pcall(function()
            if not y[1] then y[1] = L.Head or L.HumanoidRootPart end
            table.insert(y[2], { [1] = L, [2] = L.HumanoidRootPart })
            table.insert(y[2], L)
        end)
    end
    return y
end

local function attackStep()
    if not KillBoss.Enabled then return end
    local now = tick()
    if now - _lastAtk < 0.05 then return end
    pcall(function()
        if _casting then return end
        equipWeapon()
        local only = _atkOnly
        if only and (not only.Parent or not only:FindFirstChild("Humanoid")
            or only.Humanoid.Health <= 0) then
            only, _atkOnly = nil, nil
        end
        local targets = {}
        if only then
            local d35 = dist(only.HumanoidRootPart.Position + Vector3.new(0, 35, 0))
            if d35 < 150 then
                targets = getEnemiesIn(350, only)
            end
        end
        if #targets == 0 then return end
        local y = buildHitTable(targets)
        if not y[1] then return end
        for _ = 1, 5 do
            RegisterAttack:FireServer(0.1)
            RegisterHit:FireServer(unpack(y))
        end
        _lastAtk = now
    end)
end

local lastHop = 0

local function step()
    pcall(function()
        if not getRoot() then return end
        local name = getTargetBoss()
        if name then
            local m = findBossIn(workspace.Enemies, name) or findBossIn(RS, name)
            if m and m:FindFirstChild("HumanoidRootPart") then
                _atkOnly = m
                local goal = m.HumanoidRootPart.Position + ((_G.AutoFarmNM and _G.AutoFarmNM.Config.Weapon == "Fruit") and Vector3.new(0, 5, 5) or Vector3.new(0, 20, 7))
                -- gom boss về (3nn sizepart/BringMob) nếu ở gần
                if dist(m.HumanoidRootPart.Position) < 350 then
                    pcall(function()
                        local bp = m.HumanoidRootPart:FindFirstChild("FarmingPosition")
                            or Instance.new("BodyPosition")
                        bp.Name = "FarmingPosition"
                        bp.MaxForce = Vector3.new(4000, 4000, 4000)
                        bp.P, bp.D = 4.12, 1000
                        bp.Position = getRoot().Position
                        bp.Parent = m.HumanoidRootPart
                    end)
                end
                if dist(goal) < 8 then
                    cancelMove()
                    dbg("đánh boss " .. name)
                else
                    toTarget(goal)
                end
                return
            end
        end
        _atkOnly = nil
        if KillBoss.Config.HopIfNotFound and tick() - lastHop > 10 then
            lastHop = tick()
            dbg("không thấy boss -> hop server")
            if _G.HubHop then _G.HubHop("boss", 3) end
        else
            dbg("chưa thấy " .. (KillBoss.Config.KillAll and "boss nào" or KillBoss.Config.Boss))
            task.wait(3)
        end
    end)
end

-- ============ API ============
local connMove, connAtk, thrLoop

function KillBoss.Start()
    if KillBoss.Enabled then
        dbg("already running")
        return
    end
    KillBoss.Enabled = true
    KillBoss.Status = "running"
    dbg("START | boss: " .. (KillBoss.Config.KillAll and "ALL" or KillBoss.Config.Boss))
    connMove = RunService.Heartbeat:Connect(function()
        if not KillBoss.Enabled then return end
        pcall(stepMove)
    end)
    connAtk = RunService.Heartbeat:Connect(attackStep)
    thrLoop = task.spawn(function()
        while KillBoss.Enabled and task.wait(0.2) do
            pcall(step)
        end
    end)
end

function KillBoss.Stop()
    if not KillBoss.Enabled then
        dbg("not running")
        return
    end
    KillBoss.Enabled = false
    KillBoss.Status = "idle"
    cancelMove()
    _atkOnly = nil
    if connMove then connMove:Disconnect() connMove = nil end
    if connAtk then connAtk:Disconnect() connAtk = nil end
    if thrLoop then task.cancel(thrLoop) thrLoop = nil end
    dbg("STOP")
end
KillBoss.BossList = BOSS_LIST
end)
if not okM then warn("[HUB] module KillBoss load failed: " .. tostring(errM)) end
end
pcall(function() _G.KillBoss.Config.Debug = false end)
-- [stripped] AutoKillBoss.txt -> _G.AutoKillBoss
do local okM, errM = pcall(function()
-- AutoKillBoss - Banana Cat "Boss Rip Indra / Soul Reaper / Dough King / Darkbeard" (3nn:5749-5854)
-- Copy từ: VxezeHub_Fixed.lua:1907 (SpawnDarkbeard) + :3384 (SpawnSoulReaper)
--          message.txt:4348-4360 (Summon Rip Indra) + :4404 (Elite) + message 10:3515 (Dough)
-- API: _G.AutoKillBoss.Start() / .Stop() / .Config { EliteHunter, SoulReaper, DoughKing, Darkbeard, RipIndra, Attack }
-- Chạy nền: summon theo cờ + attack boss xuất hiện trong workspace.Enemies

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local TS = game:GetService("TweenService")

local plr = Players.LocalPlayer
local CommF = RS:WaitForChild("Remotes"):WaitForChild("CommF_")
local Net = require(RS:WaitForChild("Modules"):WaitForChild("Net"))
local RegisterAttack = Net:RemoteEvent("RegisterAttack", true)
local RegisterHit = Net:RemoteEvent("RegisterHit", true)

local AutoKillBoss = {
    Enabled = false,
    Status = "idle",
    Config = {
        EliteHunter = false,   -- Auto Elite Hunter (Sea 3)
        SoulReaper = false,    -- Summon Soul Reaper (Hallow Essence -> bàn thờ)
        DoughKing = false,     -- Summon Dough King (Sweet Chalice -> CakePrinceSpawner)
        Darkbeard = false,     -- Summon Darkbeard (Fist of Darkness -> Dark Arena)
        RipIndra = false,      -- Summon Rip Indra (3 pad Haki + God's Chalice)
        Attack = true,         -- đánh boss khi xuất hiện
        Speed = 350,
        Debug = true,
    },
}
_G.AutoKillBoss = AutoKillBoss

local ELITES = { "Tyrant of the Skies", "Diablo", "Urban", "Deandre" }
local BOSSES = { "Soul Reaper", "Dough King", "Darkbeard", "Rip Indra" }

local lastDbg = 0
local function dbg(msg)
    if not AutoKillBoss.Config.Debug then return end
    local now = tick()
    if now - lastDbg < 2 then return end
    lastDbg = now
    print(string.format("[AutoKillBoss] %s | %s", os.date("%H:%M:%S"), msg))
end

local function seaIndex()
    local id = game.PlaceId
    if id == 2753915549 or id == 85211729168715 then return 1 end
    if id == 4442272183 or id == 79091703265657 then return 2 end
    return 3
end
local Sea = seaIndex()

-- ============ HELPERS ============
local function getRoot()
    local c = plr.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function dist(a, b)
    b = b or (getRoot() and getRoot().Position)
    if not a or not b then return 9e9 end
    if typeof(a) == "CFrame" then a = a.Position end
    if typeof(b) == "CFrame" then b = b.Position end
    return (a - b).Magnitude
end

local function hasTool(name)
    local c = plr.Character
    if c and c:FindFirstChild(name) then return true end
    local bp = plr:FindFirstChild("Backpack")
    return bp and bp:FindFirstChild(name) or false
end

local function equipToolName(name)
    local c = plr.Character
    if not c then return end
    local tool = c:FindFirstChild(name)
    if tool then return end
    local bp = plr:FindFirstChild("Backpack")
    if not bp then return end
    local t = bp:FindFirstChild(name)
    if t and t:IsA("Tool") then
        local hum = c:FindFirstChildOfClass("Humanoid")
        if hum then hum:EquipTool(t) end
    end
end

local function ensureFloat()
    local char = plr.Character
    if not char then return end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BasePart") then v.CanCollide = false end
    end
    local head = char:FindFirstChild("Head")
    if head and not head:FindFirstChild("eltrul") then
        local bv = Instance.new("BodyVelocity")
        bv.Name = "eltrul"
        bv.MaxForce = Vector3.new(0, math.huge, 0)
        bv.Velocity = Vector3.zero
        bv.Parent = head
    end
end

-- ============ MOVEMENT ============

local MoveGoal = nil
local MoveSt = { lastDist = math.huge, lastImprove = 0, cap = 1000, nextRaise = 0, lastTick = nil }
local function cancelMove()
    MoveGoal = nil
    MoveSt.u, MoveSt.uGoal, MoveSt.prevCur = nil, nil, nil
    pcall(function()
        local c = game.Players.LocalPlayer.Character
        if not c then return end
        local h = c:FindFirstChildOfClass("Humanoid")
        if h and h.PlatformStand then h.PlatformStand = false end
        local r = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")
        local f = r and r:FindFirstChild("FloatForce")
        if f then f:Destroy() end
    end)
end

local function setMoveGoal(target)
    if not target then cancelMove() return end
    local root = (type(getRoot) == "function" and getRoot())
        or (plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"))
        or (game.Players.LocalPlayer.Character
            and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
    if not root then return end
    local cf = typeof(target) == "CFrame" and target or CFrame.new(target)
    cf = CFrame.new(cf.Position)
    local W = (cf.Position - root.Position).Magnitude
    if ensureFloat then ensureFloat() end
    -- 3nn toTarget: <150 studs -> snap ngay (het git o cu ly gan)
    if W < 150 then
        cancelMove()
        root.CFrame = cf
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        return
    end
    -- chi cap nhat dich moi; giu trang thai bam de stepMove phat hien ket
    if not MoveGoal or (MoveGoal.Position - cf.Position).Magnitude > 5 then
        MoveGoal = cf
        MoveSt.lastDist, MoveSt.lastImprove = W, tick()
    end
end

local function stepMove()
    if _G.HubAFKPause then return end -- anti-kick: nghi ngau nhien
    if not MoveGoal then return end
    local root = (type(getRoot) == "function" and getRoot())
        or (plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"))
        or (game.Players.LocalPlayer.Character
            and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
    if not root then cancelMove() return end
    local hum = root.Parent and root.Parent:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then cancelMove() return end
    if hum.Sit then hum.Sit = false end
    if ensureFloat then ensureFloat() end

    pcall(sethiddenproperty, plr, "SimulationRadius", math.huge)

    if not hum.PlatformStand then hum.PlatformStand = true end
    if not root:FindFirstChild("FloatForce") then
        local fv = Instance.new("BodyVelocity")
        fv.Name = "FloatForce"
        fv.Velocity = Vector3.zero
        fv.MaxForce = Vector3.new(100000, 100000, 100000)
        fv.P = 10000
        fv.Parent = root
    end

    local now = tick()
    local dtx = dt or (now - (MoveSt.lastTick or now))
    MoveSt.lastTick = now
    dtx = math.min(math.max(dtx, 0), 0.1)
    if dtx <= 0 then return end

    local goalPos = MoveGoal.Position
    local cur = root.Position
    local d = (goalPos - cur).Magnitude
    if d < 5 then
        root.CFrame = MoveGoal
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        cancelMove()
        return
    end

    if not MoveSt.u or not MoveSt.uGoal or (MoveSt.uGoal - goalPos).Magnitude > 5 then
        MoveSt.u, MoveSt.uGoal = cur, goalPos
        MoveSt.lastDist, MoveSt.lastImprove = d, now
        MoveSt.prevCur = nil
    end

    local spd = AutoKillBoss.Config.Speed
    if d > MoveSt.lastDist + 40 or (MoveSt.prevCur and (cur - MoveSt.prevCur).Magnitude > 40) then
        MoveSt.cap = math.max(math.min(MoveSt.cap, spd) * 0.7, 120)
        MoveSt.u = cur
        MoveSt.lastDist, MoveSt.lastImprove = d, now
    elseif d < MoveSt.lastDist - 5 then
        MoveSt.lastDist, MoveSt.lastImprove = d, now
    elseif now - MoveSt.lastImprove > 2.5 then
        cancelMove()
        return
    end
    MoveSt.prevCur = cur

    if now >= MoveSt.nextRaise then
        MoveSt.cap = math.min(MoveSt.cap * 1.08, spd)
        MoveSt.nextRaise = now + 1.5
    end
    local step = math.min(spd, MoveSt.cap) * dtx
    step = math.min(step, 18)
    local j = goalPos - MoveSt.u
    local jm = j.Magnitude
    if jm <= 0.05 or step >= jm then
        MoveSt.u = goalPos
    else
        MoveSt.u = MoveSt.u + j * (step / jm)
    end
    root.CFrame = CFrame.new(MoveSt.u)
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
end

-- ============ FIND BOSS ============
local function findTarget()
    local root = getRoot()
    if not root then return nil end
    local best, bestD = nil, 9e9
    local function consider(m)
        if m:FindFirstChild("Humanoid") and m:FindFirstChild("HumanoidRootPart")
            and m.Humanoid.Health > 0 then
            local d = (m.HumanoidRootPart.Position - root.Position).Magnitude
            if d < bestD then best, bestD = m, d end
        end
    end
    for _, m in ipairs(workspace.Enemies:GetChildren()) do
        if m:IsA("Model") and m:GetAttribute("Level") and table.find(ELITES, m.Name) then
            consider(m)  -- elite (message.txt:4411)
        elseif table.find(BOSSES, m.Name) then
            consider(m)
        end
    end
    return best, bestD
end

-- ============ ATTACK (M1 FireServer) ============
local _atkOnly, _lastAtk = nil, 0

local function equipWeapon()
    -- chon do theo Settings > Select Weapon (Melee/Sword/Gun/Fruit)
    local want = "Melee"
    pcall(function()
        local af = _G.AutoFarmNM
        if af and af.Config then want = af.Config.Weapon or "Melee" end
    end)
    local tip = want == "Fruit" and "Blox Fruit" or want
    local c = plr.Character
    if not c then return end
    local tool = c:FindFirstChildOfClass("Tool")
    if tool and tool.ToolTip == tip then return end
    local bp = plr:FindFirstChild("Backpack")
    if not bp then return end
    local hum = c:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip == tip then
            hum:EquipTool(t)
            return
        end
    end
end

local function buildHitTable(targets)
    local y = { [1] = nil, [2] = {}, [4] = "078da5141" }
    for _, L in pairs(targets) do
        pcall(function()
            if not y[1] then y[1] = L.Head or L.HumanoidRootPart end
            table.insert(y[2], { [1] = L, [2] = L.HumanoidRootPart })
            table.insert(y[2], L)
        end)
    end
    return y
end

local function attackStep()
    if not AutoKillBoss.Enabled or not AutoKillBoss.Config.Attack then return end
    local now = tick()
    if now - _lastAtk < 0.05 then return end
    pcall(function()
        equipWeapon()
        local only = _atkOnly
        if only and (not only.Parent or not only:FindFirstChild("Humanoid")
            or only.Humanoid.Health <= 0) then
            only, _atkOnly = nil, nil
        end
        if not only then return end
        local d35 = dist(only.HumanoidRootPart.Position + Vector3.new(0, 35, 0))
        if d35 >= 150 then return end
        local y = buildHitTable({ only })
        if not y[1] then return end
        for _ = 1, 5 do
            RegisterAttack:FireServer(0.1)
            RegisterHit:FireServer(unpack(y))
        end
        _lastAtk = now
        if now % 5 < 0.1 then
            dbg("attack " .. only.Name)
        end
    end)
end

-- ============ SUMMON (copy source) ============
local lastSummon = {}

local function throttle(key, sec)
    if lastSummon[key] and tick() - lastSummon[key] < sec then return false end
    lastSummon[key] = tick()
    return true
end

-- Soul Reaper: Hallow Essence -> bàn thờ Haunted Castle (Vxeze:3384)
local ALTAR_SOUL = Vector3.new(-8932.32, 146.83, 6062.55)
local function summonSoulReaper()
    if Sea ~= 3 or not throttle("soul", 5) then return end
    if workspace.Enemies:FindFirstChild("Soul Reaper") then return end
    if hasTool("Hallow Essence") then
        if dist(ALTAR_SOUL) > 8 then
            setMoveGoal(CFrame.new(ALTAR_SOUL))
            return
        end
        cancelMove()
        equipToolName("Hallow Essence")
        task.wait(0.5)
        pcall(function()
            local t = plr.Character and plr.Character:FindFirstChild("Hallow Essence")
            if t and t:FindFirstChild("Handle") then t.Activated:Fire() end
        end)
        dbg("summon Soul Reaper (Hallow Essence)")
        task.wait(1)
    else
        dbg("cần Hallow Essence (farm xương Haunted Castle trước)")
    end
end

-- Dough King: Sweet Chalice -> CakePrinceSpawner (Vxeze:2377 + message10:3515)
local function summonDoughKing()
    if Sea ~= 3 or not throttle("dough", 5) then return end
    if workspace.Enemies:FindFirstChild("Dough King") then return end
    if hasTool("Sweet Chalice") then
        pcall(function() CommF:InvokeServer("CakePrinceSpawner") end)
        dbg("summon Dough King (CakePrinceSpawner)")
    elseif hasTool("God's Chalice") then
        pcall(function() CommF:InvokeServer("SweetChaliceNpc") end)  -- đổi chalice -> Sweet (cần 10 Conjured Cocoa)
        dbg("đổi God's Chalice -> Sweet Chalice (cần 10 Conjured Cocoa)")
    else
        dbg("cần Sweet Chalice (10 Conjured Cocoa + God's Chalice)")
    end
end

-- Darkbeard: Fist of Darkness -> Dark Arena (3777.63, 14.97, -3499.05) (Vxeze:1907)
local ALTAR_DARK = Vector3.new(3777.63, 14.97, -3499.05)
local function summonDarkbeard()
    if Sea ~= 2 or not throttle("dark", 5) then return end
    if workspace.Enemies:FindFirstChild("Darkbeard") then return end
    if hasTool("Fist of Darkness") then
        if dist(ALTAR_DARK) > 20 then
            setMoveGoal(CFrame.new(ALTAR_DARK))
            return
        end
        cancelMove()
        equipToolName("Fist of Darkness")
        task.wait(0.5)
        pcall(function()
            local arena = workspace.Map:FindFirstChild("Dark Arena")
                or workspace.Map:FindFirstChild("Boat Castle")
            local det = arena and arena:FindFirstChild("Detection")
            local root = getRoot()
            if det and root then
                firetouchinterest(det, root, 0)
                firetouchinterest(det, root, 1)
            end
        end)
        dbg("summon Darkbeard (Fist of Darkness)")
        task.wait(1)
    else
        dbg("cần Fist of Darkness (farm rương -> AutoChest)")
    end
end

-- Rip Indra: 3 pad Haki (color ~= 99,95,98) + God's Chalice -> Summoner.Detection (message:4348)
local function summonRipIndra()
    if Sea ~= 3 or not throttle("rip", 5) then return end
    if workspace.Enemies:FindFirstChild("Rip Indra") then return end
    if not hasTool("God's Chalice") then
        dbg("cần God's Chalice")
        return
    end
    local ok, summoner = pcall(function()
        return workspace.Map:FindFirstChild("Boat Castle") and workspace.Map["Boat Castle"]:FindFirstChild("Summoner")
    end)
    if not ok or not summoner then return end
    -- đếm pad đã kích (message.txt:4351: màu khác 99,95,98)
    local lit = 0
    for _, v in ipairs(summoner:GetChildren()) do
        if v:IsA("BasePart") and v.Name == "Part" then
            if v.Color ~= Color3.fromRGB(99, 95, 98) then lit = lit + 1 end
            if v:FindFirstChild("ProximityPrompt") then
                pcall(function() fireproximityprompt(v.ProximityPrompt) end)
            end
        end
    end
    if lit < 3 then
        dbg("pad Haki " .. lit .. "/3 -> kích ProximityPrompt (cần bật Buso)")
        return
    end
    equipToolName("God's Chalice")
    task.wait(0.5)
    pcall(function()
        local det = summoner:FindFirstChild("Detection")
        local root = getRoot()
        if det and root then
            firetouchinterest(det, root, 0)
            firetouchinterest(det, root, 1)
        end
    end)
    dbg("summon Rip Indra (God's Chalice)")
    task.wait(1)
end

-- Elite Hunter: có elite -> đánh; chưa có -> Invoke("EliteHunter") (message.txt:4404)
local function eliteStep()
    if Sea ~= 3 then return end
    if _G.AutoElite and _G.AutoElite.Enabled then return end -- Auto Elite dang so sanh -> khong tranh quest
    if not throttle("elite", 5) then return end
    local hasElite = false
    for _, m in ipairs(workspace.Enemies:GetChildren()) do
        if m:IsA("Model") and table.find(ELITES, m.Name) and m:FindFirstChild("Humanoid")
            and m.Humanoid.Health > 0 then
            hasElite = true
            break
        end
    end
    if hasElite then return end
    pcall(function() CommF:InvokeServer("EliteHunter") end)
    dbg("EliteHunter: check/reroll")
end

-- ============ LOOP ============
local function bossStep()
    if AutoKillBoss.Config.SoulReaper then summonSoulReaper() end
    if AutoKillBoss.Config.DoughKing then summonDoughKing() end
    if AutoKillBoss.Config.Darkbeard then summonDarkbeard() end
    if AutoKillBoss.Config.RipIndra then summonRipIndra() end
    if AutoKillBoss.Config.EliteHunter then eliteStep() end

    local mob, d = findTarget()
    if mob and AutoKillBoss.Config.Attack then
        _atkOnly = mob
        local goal = mob.HumanoidRootPart.Position + ((_G.AutoFarmNM and _G.AutoFarmNM.Config.Weapon == "Fruit") and Vector3.new(0, 5, 5) or Vector3.new(0, 20, 5))
        if dist(goal) < 8 then
            cancelMove()
            dbg(string.format("đánh %s (%.0f studs)", mob.Name, d))
        else
            if d > 160 then dbg(string.format("bay tới %s (%.0f)", mob.Name, d)) end
            setMoveGoal(goal)
        end
    else
        _atkOnly = nil
    end
end

-- ============ API ============
local connAtk, connMove, thrLoop, thrBypass

function AutoKillBoss.Start()
    if AutoKillBoss.Enabled then
        dbg("already running")
        return
    end
    AutoKillBoss.Enabled = true
    AutoKillBoss.Status = "running"
    dbg(string.format("START | Sea%d", Sea))

    thrBypass = task.spawn(function()
        while AutoKillBoss.Enabled and task.wait(0.1) do
            pcall(function()
                _G.tapCooldown = 0
                if getRoot() then sethiddenproperty(plr, "SimulationRadius", math.huge) end
            end)
        end
    end)

    connMove = RunService.Heartbeat:Connect(function()
        if not AutoKillBoss.Enabled then return end
        pcall(stepMove)
    end)
    connAtk = RunService.Heartbeat:Connect(attackStep)

    thrLoop = task.spawn(function()
        while AutoKillBoss.Enabled and task.wait(1) do
            pcall(bossStep)
        end
    end)
end

function AutoKillBoss.Stop()
    if not AutoKillBoss.Enabled then
        dbg("not running")
        return
    end
    AutoKillBoss.Enabled = false
    AutoKillBoss.Status = "idle"
    cancelMove()
    _atkOnly = nil
    if connAtk then connAtk:Disconnect() connAtk = nil end
    if connMove then connMove:Disconnect() connMove = nil end
    if thrLoop then task.cancel(thrLoop) thrLoop = nil end
    if thrBypass then task.cancel(thrBypass) thrBypass = nil end
    dbg("STOP")
end
end)
if not okM then warn("[HUB] module AutoKillBoss load failed: " .. tostring(errM)) end
end
pcall(function() _G.AutoKillBoss.Config.Debug = false end)
-- [stripped] Auto Elite.txt -> _G.AutoElite
do local okM, errM = pcall(function()
-- Auto Elite - standalone Elite Hunter (Sea 3) - rieng voi AutoKillBoss
-- Scan ca ReplicatedStorage + workspace.Enemies (message.txt:4384 / getElite:1178)
-- Progress: CommF:InvokeServer("EliteHunter","Progress") = tong so elite da giet /30 (ddddd:4298)
-- Quest gate: khong co quest -> goi EliteHunter = tu nhan quest (message 10:3757)
-- Quest khac khong ten elite -> AbandonQuest + nhan lai (3nn:16843) - chi danh khi co elite quest
-- Hop khi khong co quest (message 10:3758) - co toggle rieng
-- API: _G.AutoElite.Start() / .Stop() / .Config { Hop, Attack, Speed, Debug }
-- Elite: Tyrant of the Skies / Diablo / Urban / Deandre (message.txt:4381)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local TS = game:GetService("TeleportService")

local plr = Players.LocalPlayer
local CommF = RS:WaitForChild("Remotes"):WaitForChild("CommF_")
local Net = require(RS:WaitForChild("Modules"):WaitForChild("Net"))
local RegisterAttack = Net:RemoteEvent("RegisterAttack", true)
local RegisterHit = Net:RemoteEvent("RegisterHit", true)

local AutoElite = {
    Enabled = false,
    Status = "idle",
    Config = {
        Hop = false,       -- hop server khi khong co quest (toggle rieng)
        Attack = true,
        Speed = 350,
        Debug = true,
    },
}
_G.AutoElite = AutoElite

local ELITES = { "Tyrant of the Skies", "Diablo", "Urban", "Deandre" }

local lastDbg = 0
local function dbg(msg, force)
    if not AutoElite.Config.Debug then return end
    local now = tick()
    if not force and now - lastDbg < 2 then return end
    lastDbg = now
    print(string.format("[AutoElite] %s | %s", os.date("%H:%M:%S"), msg))
end

local function seaIndex()
    local id = game.PlaceId
    if id == 2753915549 or id == 85211729168715 then return 1 end
    if id == 4442272183 or id == 79091703265657 then return 2 end
    return 3
end
local Sea = seaIndex()

-- ===== HELPERS =====
local function getRoot()
    local c = plr.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function dist(a, b)
    b = b or (getRoot() and getRoot().Position)
    if not a or not b then return 9e9 end
    if typeof(a) == "CFrame" then a = a.Position end
    if typeof(b) == "CFrame" then b = b.Position end
    return (a - b).Magnitude
end

local function ensureFloat()
    local char = plr.Character
    if not char then return end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BasePart") then v.CanCollide = false end
    end
    local head = char:FindFirstChild("Head")
    if head and not head:FindFirstChild("eltrul") then
        local bv = Instance.new("BodyVelocity")
        bv.Name = "eltrul"
        bv.MaxForce = Vector3.new(0, math.huge, 0)
        bv.Velocity = Vector3.zero
        bv.Parent = head
    end
end

-- ===== MOVEMENT (copy AutoKillBoss) =====
local MoveGoal = nil
local MoveSt = { lastDist = math.huge, lastImprove = 0, cap = 1000, nextRaise = 0, lastTick = nil }

local function cancelMove()
    MoveGoal = nil
    MoveSt.u, MoveSt.uGoal, MoveSt.prevCur = nil, nil, nil
    pcall(function()
        local c = plr.Character
        if not c then return end
        local h = c:FindFirstChildOfClass("Humanoid")
        if h and h.PlatformStand then h.PlatformStand = false end
        local r = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")
        local f = r and r:FindFirstChild("FloatForce")
        if f then f:Destroy() end
    end)
end

local function setMoveGoal(target)
    if not target then cancelMove() return end
    local root = getRoot()
    if not root then return end
    local cf = typeof(target) == "CFrame" and target or CFrame.new(target)
    cf = CFrame.new(cf.Position)
    local W = (cf.Position - root.Position).Magnitude
    ensureFloat()
    if W < 150 then
        cancelMove()
        root.CFrame = cf
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        return
    end
    if not MoveGoal or (MoveGoal.Position - cf.Position).Magnitude > 5 then
        MoveGoal = cf
        MoveSt.lastDist, MoveSt.lastImprove = W, tick()
    end
end

local function stepMove()
    if _G.HubAFKPause then return end -- anti-kick: nghi ngau nhien
    if not MoveGoal then return end
    local root = getRoot()
    if not root then cancelMove() return end
    local hum = root.Parent and root.Parent:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then cancelMove() return end
    if hum.Sit then hum.Sit = false end
    ensureFloat()
    pcall(sethiddenproperty, plr, "SimulationRadius", math.huge)
    if not hum.PlatformStand then hum.PlatformStand = true end
    if not root:FindFirstChild("FloatForce") then
        local fv = Instance.new("BodyVelocity")
        fv.Name = "FloatForce"
        fv.Velocity = Vector3.zero
        fv.MaxForce = Vector3.new(100000, 100000, 100000)
        fv.P = 10000
        fv.Parent = root
    end
    local now = tick()
    local dtx = now - (MoveSt.lastTick or now)
    MoveSt.lastTick = now
    dtx = math.min(math.max(dtx, 0), 0.1)
    if dtx <= 0 then return end
    local goalPos = MoveGoal.Position
    local cur = root.Position
    local d = (goalPos - cur).Magnitude
    if d < 5 then
        root.CFrame = MoveGoal
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        cancelMove()
        return
    end
    if not MoveSt.u or not MoveSt.uGoal or (MoveSt.uGoal - goalPos).Magnitude > 5 then
        MoveSt.u, MoveSt.uGoal = cur, goalPos
        MoveSt.lastDist, MoveSt.lastImprove = d, now
        MoveSt.prevCur = nil
    end
    local spd = AutoElite.Config.Speed
    if d > MoveSt.lastDist + 40 or (MoveSt.prevCur and (cur - MoveSt.prevCur).Magnitude > 40) then
        MoveSt.cap = math.max(math.min(MoveSt.cap, spd) * 0.7, 120)
        MoveSt.u = cur
        MoveSt.lastDist, MoveSt.lastImprove = d, now
    elseif d < MoveSt.lastDist - 5 then
        MoveSt.lastDist, MoveSt.lastImprove = d, now
    elseif now - MoveSt.lastImprove > 2.5 then
        cancelMove()
        return
    end
    MoveSt.prevCur = cur
    if now >= MoveSt.nextRaise then
        MoveSt.cap = math.min(MoveSt.cap * 1.08, spd)
        MoveSt.nextRaise = now + 1.5
    end
    local step = math.min(spd, MoveSt.cap) * dtx
    step = math.min(step, 18)
    local j = goalPos - MoveSt.u
    local jm = j.Magnitude
    if jm <= 0.05 or step >= jm then
        MoveSt.u = goalPos
    else
        MoveSt.u = MoveSt.u + j * (step / jm)
    end
    root.CFrame = CFrame.new(MoveSt.u)
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
end

-- ===== FIND ELITE (ReplicatedStorage + workspace) =====
local function stripLv(n)
    return string.match(n, "^(.-)%s*%[") or n -- "Deandre [Lv. 2100]" -> "Deandre" (ddddd:2073)
end
local function matchElite(n)
    return table.find(ELITES, stripLv(n)) ~= nil
end
local rsSignal = false -- RS chi la tin hieu template (message:1180), khong phai muc tieu bay
local rsPos, rsName = nil, nil -- vi tri that tu RS pivot (server set, replicate ca khi world chua stream)
local function findElite(want)
    local root = getRoot()
    if not root then return nil end
    local best, bestD, fb, fbD = nil, 9e9, nil, 9e9
    local function consider(m)
        if m:FindFirstChild("Humanoid") and m:FindFirstChild("HumanoidRootPart")
            and m.Humanoid.Health > 0 then
            local base = stripLv(m.Name)
            local d = (m.HumanoidRootPart.Position - root.Position).Magnitude
            if not want then
                if d < bestD then best, bestD = m, d end
            elseif base == want then
                if d < bestD then best, bestD = m, d end
            elseif d < fbD then
                fb, fbD = m, d
            end
        end
    end
    local function scan(container)
        for _, m in ipairs(container:GetChildren()) do
            if m:IsA("Model") and matchElite(m.Name) then
                consider(m)
            end
        end
    end
    scan(workspace.Enemies)
    for _, f in ipairs(workspace.Enemies:GetChildren()) do
        if f:IsA("Folder") then scan(f) end
    end
    rsSignal = false
    rsPos, rsName = nil, nil
    pcall(function()
        for _, m in ipairs(RS:GetChildren()) do
            if m:IsA("Model") and matchElite(m.Name) then
                rsSignal = true
                if (not want or stripLv(m.Name) == want)
                    and m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0
                    and m:FindFirstChild("HumanoidRootPart") then
                    local p = m.HumanoidRootPart.Position
                    if p.Magnitude > 10 and p.Magnitude < 100000 then
                        rsPos, rsName = p, stripLv(m.Name)
                    end
                end
            end
        end
    end)
    if best then return best, bestD end
    if want then return nil end -- khong dung fb khi co quest (tranh abandon nham)
    return fb, fbD
end

-- diem spawn cua quai (Auto Kill Mob:250) - cho dung cho tai do, elite ra la danh ngay
local function getEliteSpawnPos(name)
    if not name then return nil end
    local pos = nil
    pcall(function()
        for _, v in ipairs(workspace._WorldOrigin.EnemySpawns:GetChildren()) do
            if v:IsA("BasePart") and string.find(v.Name, name, 1, true) then
                pos = v.Position
                break
            end
        end
    end)
    return pos
end

-- keu client tai vung quanh vi tri (BF StreamingEnabled: khoang xa thi model khong replicate vao workspace)
local lastStream = 0
local function streamAround(pos)
    if not pos then return end
    if tick() - lastStream < 4 then return end
    lastStream = tick()
    task.spawn(function()
        pcall(function()
            plr:RequestStreamAroundAsync(pos, 8)
        end)
    end)
end

-- ===== ATTACK (register M1) =====
local _atkOnly, _lastAtk = nil, 0

local function equipWeapon()
    -- chon do theo Settings > Select Weapon (Melee/Sword/Gun/Fruit)
    local want = "Melee"
    pcall(function()
        local af = _G.AutoFarmNM
        if af and af.Config then want = af.Config.Weapon or "Melee" end
    end)
    local tip = want == "Fruit" and "Blox Fruit" or want
    local c = plr.Character
    if not c then return end
    local tool = c:FindFirstChildOfClass("Tool")
    if tool and tool.ToolTip == tip then return end
    local bp = plr:FindFirstChild("Backpack")
    if not bp then return end
    local hum = c:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip == tip then
            hum:EquipTool(t)
            return
        end
    end
end

local function buildHitTable(targets)
    local y = { [1] = nil, [2] = {}, [4] = "078da5141" }
    for _, L in pairs(targets) do
        pcall(function()
            if not y[1] then y[1] = L.Head or L.HumanoidRootPart end
            table.insert(y[2], { [1] = L, [2] = L.HumanoidRootPart })
            table.insert(y[2], L)
        end)
    end
    return y
end

local function attackStep()
    if not AutoElite.Enabled or not AutoElite.Config.Attack then return end
    local now = tick()
    if now - _lastAtk < 0.05 then return end
    pcall(function()
        equipWeapon()
        local only = _atkOnly
        if only and (not only.Parent or not only:FindFirstChild("Humanoid")
            or only.Humanoid.Health <= 0) then
            only, _atkOnly = nil, nil
        end
        if not only then return end
        local d35 = dist(only.HumanoidRootPart.Position + Vector3.new(0, 35, 0))
        if d35 >= 150 then return end
        local y = buildHitTable({ only })
        if not y[1] then return end
        for _ = 1, 5 do
            RegisterAttack:FireServer(0.1)
            RegisterHit:FireServer(unpack(y))
        end
        _lastAtk = now
        if now % 5 < 0.1 then
            dbg("attack " .. only.Name)
        end
    end)
end

-- ===== STATUS + PROGRESS + HOP =====
local lastStatus = ""
local function setStatus(txt)
    if txt == lastStatus then return end
    lastStatus = txt
    if _G.StatusLabel then _G.StatusLabel.Text = txt end
end

local lastProg = 0
local function updateProgress()
    local now = tick()
    if now - lastProg < 5 then return end
    lastProg = now
    pcall(function()
        local p = CommF:InvokeServer("EliteHunter", "Progress")
        setStatus("Elite: " .. tostring(p or "?") .. "/30")
    end)
end

local lastHop, noHopUntil = 0, 0
local function hopElite()
    if not AutoElite.Config.Hop then return end
    if tick() < noHopUntil then return end -- server moi abandon -> cho "come back later"
    if tick() - lastHop < 30 then return end
    lastHop = tick()
    setStatus("Elite: hop server (no quest)")
    dbg("hop server - khong co quest elite")
    if _G.HubHop then _G.HubHop("elite", 3) end
end

-- ===== QUEST GATE (3nn:16832 / message 10:3717) =====
-- Remote QuestUpdate: doc quest truc tiep tu server -> nhan/tim elite tu xa,
-- khong phu thuoc vao PlayerGui.Main.Quest.Visible (AF:1067 cung doc cai nay)
local curQuestMob = ""
pcall(function()
    RS.Remotes.QuestUpdate.OnClientEvent:Connect(function(data)
        if type(data) == "table" and data.Progress then
            local k = next(data.Progress)
            curQuestMob = k and tostring(k) or ""
        else
            curQuestMob = ""
        end
    end)
end)

local function questInfo()
    -- (1) remote: co quest = dung, ten mob = ten elite (vd "Deandre")
    if curQuestMob ~= "" then return true, curQuestMob end
    -- (2) fallback GUI neu event chua ve
    local vis = false
    pcall(function()
        local main = plr:FindFirstChild("PlayerGui") and plr.PlayerGui:FindFirstChild("Main")
        local q = main and main:FindFirstChild("Quest")
        vis = (q and q.Visible) == true
    end)
    if not vis then return false, "" end
    local title = ""
    pcall(function()
        local q = plr.PlayerGui.Main.Quest
        title = tostring(q.Container.QuestTitle.Title.Text or "")
    end)
    if title == "" then
        dbg("quest vis nhung doc title that bai")
    end
    return true, title
end

local function titleElite(title)
    if title == "" then return nil end
    for _, n in ipairs(ELITES) do
        if string.find(title, n, 1, true) then return n end
    end
    return nil
end

-- ===== STEP =====
local lastTurn, lastReroll = 0, 0
local waitSince = nil
local function eliteStep()
    if Sea ~= 3 then
        setStatus("Elite: need Sea 3")
        return
    end
    local vis, title = questInfo()
    if not vis then
        -- Chua co quest -> tu nhan/turn-in (message 10:3757)
        _atkOnly = nil
        if tick() - lastTurn >= 2 then
            lastTurn = tick()
            local resp
            pcall(function() resp = CommF:InvokeServer("EliteHunter") end)
            updateProgress()
            if type(resp) == "string" and string.find(resp, "I don't have anything", 1, true) then
                hopElite()  -- chi hop khi Config.Hop (toggle rieng)
            else
                dbg("nhan quest elite resp=" .. tostring(resp))
            end
        end
        return
    end
    local want = titleElite(title)
    if want == nil and title ~= "" then
        -- Quest doc duoc nhung khong phai elite quest -> huy + nhan lai (3nn:16843)
        _atkOnly = nil
        cancelMove()
        if tick() - lastReroll >= 3 then
            lastReroll = tick()
            pcall(function() CommF:InvokeServer("AbandonQuest") end)
            noHopUntil = tick() + 12 -- server tra "come back later" -> hop sau
            local resp
            pcall(function() resp = CommF:InvokeServer("EliteHunter") end)
            setStatus("Elite: re-roll quest")
            dbg("quest \"" .. title .. "\" khong phai elite -> nhan lai resp=" .. tostring(resp))
            if type(resp) == "string" and string.find(resp, "I don't have anything", 1, true) then
                hopElite()
            end
        end
        return
    end
    if want == nil then
        dbg("quest vis nhung title rong -> danh elite gan nhat")
    end
    local elite, d = findElite(want)
    if not elite then
        -- Co quest nhung elite chua xuat hien trong world -> bay toi vi tri (RS pivot/EnemySpawns) + keu stream
        _atkOnly = nil
        setStatus("Elite: waiting spawn")
        if want then
            waitSince = waitSince or tick()
            if tick() - waitSince > 60 and tick() - waitSince < 63 then
                dbg("cho spawn qua 60s: " .. want .. " van khong xuat hien trong world")
            end
            local sp = nil
            if rsPos and rsName == want then
                sp = rsPos -- vi tri that tu RS pivot - server set, khong phai template
            else
                sp = getEliteSpawnPos(want)
            end
            streamAround(sp) -- ep load vung quanh elite de model replicate vao workspace
            if sp then
                if dist(sp) > 15 then
                    setMoveGoal(sp + Vector3.new(0, 20, 5))
                    dbg(string.format("cho spawn: %s -> bay vung spawn (%.0f)", want, dist(sp)))
                else
                    cancelMove()
                    dbg("cho spawn: " .. want .. " (dang tai vung spawn)")
                end
            else
                cancelMove()
                dbg("cho spawn: " .. want .. (rsSignal and " (RS co template, world chua co)" or ""))
            end
        end
        return
    end
    waitSince = nil
    if want and stripLv(elite.Name) ~= want then
        -- khong xay ra nua (findElite chi tra ve elite khop want) - giu lam cham phong
        _atkOnly = nil
        cancelMove()
        dbg("mismatch " .. tostring(want) .. " vs " .. elite.Name)
        return
    end
    _atkOnly = elite
    setStatus("Elite: " .. elite.Name)
    local goal = elite.HumanoidRootPart.Position + ((_G.AutoFarmNM and _G.AutoFarmNM.Config.Weapon == "Fruit") and Vector3.new(0, 5, 5) or Vector3.new(0, 20, 5))
    if dist(goal) < 8 then
        cancelMove()
        dbg(string.format("danh %s (%.0f studs)", elite.Name, d))
    else
        if d > 160 then dbg(string.format("bay toi %s (%.0f)", elite.Name, d)) end
        setMoveGoal(goal)
    end
end

-- ===== API =====
local connAtk, connMove, thrLoop, thrBypass, eliteThread

function AutoElite.Start()
    if AutoElite.Enabled then
        dbg("already running", true)
        return
    end
    AutoElite.Enabled = true
    AutoElite.Status = "running"
    dbg(string.format("START | Sea%d", Sea), true)

    thrBypass = task.spawn(function()
        while AutoElite.Enabled and task.wait(0.1) do
            pcall(function()
                if getRoot() then sethiddenproperty(plr, "SimulationRadius", math.huge) end
            end)
        end
    end)

    connMove = RunService.Heartbeat:Connect(function()
        if not AutoElite.Enabled then return end
        pcall(stepMove)
    end)
    connAtk = RunService.Heartbeat:Connect(attackStep)

    thrLoop = task.spawn(function()
        local stuckN = 0
        while AutoElite.Enabled and task.wait(1) do
            if eliteThread and coroutine.status(eliteThread) ~= "dead" then
                stuckN = stuckN + 1
                if stuckN >= 5 then
                    -- eliteStep kec o InvokeServer (remote khong tra loi) -> huy, chay lai
                    dbg("eliteStep stuck remote -> cancel", true)
                    pcall(task.cancel, eliteThread)
                    eliteThread, stuckN = nil, 0
                end
            else
                stuckN = 0
                eliteThread = task.spawn(function() pcall(eliteStep) end)
            end
        end
        if eliteThread then pcall(task.cancel, eliteThread) eliteThread = nil end
    end)
end

function AutoElite.Stop()
    -- restore luon: eltrul tren Head + CanCollide=false ma ensureFloat dat
    -- neu khong g -> char treo lo lung tren khong, reset moi di chuyen duoc
    pcall(function()
        local c = plr.Character
        if c then
            local head = c:FindFirstChild("Head")
            local e = head and head:FindFirstChild("eltrul")
            if e then e:Destroy() end
            local r = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")
            local f = r and r:FindFirstChild("FloatForce")
            if f then f:Destroy() end
            local h = c:FindFirstChildOfClass("Humanoid")
            if h and h.PlatformStand then h.PlatformStand = false end
            for _, v in ipairs(c:GetDescendants()) do
                if v:IsA("BasePart") then
                    v.CanCollide = true
                end
            end
        end
    end)
    if not AutoElite.Enabled then
        dbg("not running", true)
        return
    end
    AutoElite.Enabled = false
    AutoElite.Status = "idle"
    cancelMove()
    _atkOnly = nil
    if connAtk then connAtk:Disconnect() connAtk = nil end
    if connMove then connMove:Disconnect() connMove = nil end
    if thrLoop then task.cancel(thrLoop) thrLoop = nil end
    if thrBypass then task.cancel(thrBypass) thrBypass = nil end
    if eliteThread then pcall(task.cancel, eliteThread) eliteThread = nil end
    dbg("STOP", true)
end
end)
if not okM then warn("[HUB] module AutoElite load failed: " .. tostring(errM)) end
end
pcall(function() _G.AutoElite.Config.Debug = true end)
-- [stripped] AutoFishing.txt -> _G.AutoFishing
do local okM, errM = pcall(function()
-- AutoFishing - Banana Cat "Fishing" (3nn_main:6893) - execute là chạy
-- Copy từ 3nn: fishStep (7057) + computeCast (7015) + DetectRod (7040)
--              + Change Size Reel (6898) + FishingRemote auto Catch (7100)
-- Flow: equipt rod -> StartCasting -> CastLineAtLocation -> SpawnFishOnBob -> Catch -> ReeledIn
-- API: _G.AutoFishing.Start() / .Stop() / .Config { ChangeReel, AutoSpot, Power, Debug }
-- Chưa có: Select Bait (cần equip bait riêng), Save Position Fishing

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local TS = game:GetService("TweenService")
local CS = game:GetService("CollectionService")

local plr = Players.LocalPlayer
local Net = require(RS:WaitForChild("Modules"):WaitForChild("Net"))

local AutoFishing = {
    Enabled = false,
    Status = "idle",
    Config = {
        ChangeReel = true,   -- ReelZone size 0.98 (3nn Change Size Reel)
        AutoSpot = false,    -- bay tới GoldenVortex gần nhất
        Power = 98,          -- lực casting (3nn dùng 98)
        Speed = 350,
        Debug = true,
    },
}
_G.AutoFishing = AutoFishing

local lastDbg = 0
local function dbg(msg)
    if not AutoFishing.Config.Debug then return end
    local now = tick()
    if now - lastDbg < 2 then return end
    lastDbg = now
    print(string.format("[AutoFishing] %s | %s", os.date("%H:%M:%S"), msg))
end

-- ============ FISHING DEPS (3nn:7009) ============
local FishingRequest = RS:WaitForChild("FishReplicated"):WaitForChild("FishingRequest")
local FishingRemote = Net:RemoteEvent("FishingRemote", true)
local GetWaterHeight = require(RS.Util:WaitForChild("GetWaterHeightAtLocation"))
local FishConfig = require(RS.FishReplicated.FishingClient.Config)
local WATER_TAG = FishConfig.WATER_BODY_TAG
local ROD_CONFIG = FishConfig.Rod
pcall(function()
    require(RS.FishReplicated.FishingClient.Components)
end)
pcall(function()
    require(RS.FishReplicated.FishingClient.Components.CatchingMinigame)
end)

local function detectRod()
    local char = plr.Character
    if not char then return nil end
    local inChar = char:FindFirstChild("FishingRodData", true)
    if inChar then return inChar.Parent end
    local bp = plr:FindFirstChild("Backpack")
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:FindFirstChild("FishingRodData") then return t end
        end
    end
    return nil
end

local function equiptool(name)
    local char = plr.Character
    if not char then return end
    local tool = char:FindFirstChild(name)
    if tool then return end
    local bp = plr:FindFirstChild("Backpack")
    local t = bp and bp:FindFirstChild(name)
    if t and t:IsA("Tool") then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum:EquipTool(t) end
    end
end

local function equipMelee()
    -- chon do theo Settings > Select Weapon; khong co do da chon -> ve Melee/Sword
    local want = "Melee"
    pcall(function()
        local af = _G.AutoFarmNM
        if af and af.Config then want = af.Config.Weapon or "Melee" end
    end)
    local tip = want == "Fruit" and "Blox Fruit" or want
    local char = plr.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local cur = char:FindFirstChildOfClass("Tool")
    if cur and cur.ToolTip == tip then return end
    local bp = plr:FindFirstChild("Backpack")
    if not bp then return end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip == tip then
            hum:EquipTool(t)
            return
        end
    end
    -- khong co do da chon -> cam Melee/Sword (dam bao thoat can cau)
    for _, pref in ipairs({ "Melee", "Sword" }) do
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and t.ToolTip == pref then
                hum:EquipTool(t)
                return
            end
        end
    end
end

-- tính vị trí thả câu (3nn:7015 C)
local function computeCastPos(hrp, rod, power)
    local waterY = GetWaterHeight(hrp.Position)
    local headPos = hrp.Parent.Head.Position
    local launch = hrp.CFrame.LookVector
        * (rod:GetAttribute("MaxLaunchDistance") or ROD_CONFIG.MaxLaunchDistance)
        * (0.5 + power / 201)
    local _, aimPos = workspace:FindPartOnRayWithIgnoreList(
        Ray.new(headPos, launch),
        { hrp.Parent, workspace.Characters, workspace.Enemies })
    local wPart, wPos = workspace:FindPartOnRayWithIgnoreList(
        Ray.new(aimPos + Vector3.new(0, 3, 0), Vector3.new(0, -500, 0)),
        { hrp.Parent, workspace.Characters, workspace.Enemies })
    if not wPos then return nil end
    local castPos = Vector3.new(aimPos.X, math.max(wPos.Y, waterY), aimPos.Z)
    local inWater = (wPart and CS:HasTag(wPart, WATER_TAG)) or castPos.Y <= waterY
    return castPos, inWater
end

-- auto Catch khi cá cắn (FishingRemote, 3nn:7100)
local remoteHooked = false
local function hookRemote()
    if remoteHooked then return end
    remoteHooked = true
    FishingRemote.OnClientEvent:Connect(function(plrArg, ev, ...)
        if not AutoFishing.Enabled then return end
        if plrArg ~= plr then return end
        if ev == "SpawnFishOnBob" then
            task.wait(0.2)
            pcall(function() FishingRequest:InvokeServer("Catching", true, { fastBite = true }) end)
            task.wait(2)
            pcall(function()
                FishingRequest:InvokeServer("Catch", 1, 1, 1)
                FishingRequest:InvokeServer("Catch", 1, 0, 1)
            end)
            dbg("Catch!")
        end
    end)
end

-- ============ MAIN STEP ============
local bitingSince = nil
local lastStatus = ""

local function fishStep()
    local char = plr.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local rod = detectRod()
    if not hrp or not rod then
        dbg("không có cần câu")
        return
    end
    if rod.Parent == plr:FindFirstChild("Backpack") then
        equiptool(rod.Name)
        task.wait(0.5)
        return
    end
    hookRemote()

    local state = rod:GetAttribute("ServerState")
    if state and state ~= lastStatus then
        lastStatus = state
        dbg("Status Fishing: " .. tostring(state))
    end

    -- sạc skill (3nn:7069)
    local alpha = rod:GetAttribute("SkillChargeAlpha")
    if alpha and alpha >= 1 then
        pcall(function()
            local rf = Net:FindFirstChild("RF/JobToolAbilities")
            if rf then rf:InvokeServer("Z", true) end
        end)
    end

    if not state or state == "ReeledIn" then
        bitingSince = nil
        pcall(function() FishingRequest:InvokeServer("StartCasting") end)
        task.wait(0.7)
        local pos, inWater = computeCastPos(hrp, rod, AutoFishing.Config.Power)
        if not pos then return end
        local ok, success = pcall(function()
            return FishingRequest:InvokeServer("CastLineAtLocation", pos, AutoFishing.Config.Power, inWater)
        end)
        if ok and not success then
            equipMelee()
            return
        end
        dbg("thả câu")
    elseif state == "Biting" then
        if not bitingSince then bitingSince = tick() end
        if tick() - bitingSince >= 5 then
            -- kẹt Biting >5s -> đổi về melee để cast lại (3nn:7124)
            equipMelee()
            task.wait(1)
            bitingSince = nil
        end
    else
        bitingSince = nil
    end
end

-- Change Size Reel (3nn:6898)
local function changeReel()
    if not AutoFishing.Config.ChangeReel then return end
    pcall(function()
        local gui = plr.PlayerGui:FindFirstChild("Fishing_Reeling")
        if gui then
            gui.Minigame.Container.ReelZone.Size = UDim2.new(0.98, 0, 0.13, 0)
        end
    end)
end

-- ============ MOVEMENT (Auto Tween To Event Fishing Spot, 3nn:7160) ============

local MoveGoal = nil
local MoveSt = { lastDist = math.huge, lastImprove = 0, cap = 1000, nextRaise = 0, lastTick = nil }
local connMove = nil
local function cancelMove()
    MoveGoal = nil
    MoveSt.u, MoveSt.uGoal, MoveSt.prevCur = nil, nil, nil
    pcall(function()
        local c = game.Players.LocalPlayer.Character
        if not c then return end
        local h = c:FindFirstChildOfClass("Humanoid")
        if h and h.PlatformStand then h.PlatformStand = false end
        local r = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")
        local f = r and r:FindFirstChild("FloatForce")
        if f then f:Destroy() end
    end)
end

local function toTarget(target)
    if not target then cancelMove() return end
    local root = (type(getRoot) == "function" and getRoot())
        or (plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"))
        or (game.Players.LocalPlayer.Character
            and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
    if not root then return end
    local cf = typeof(target) == "CFrame" and target or CFrame.new(target)
    cf = CFrame.new(cf.Position)
    local W = (cf.Position - root.Position).Magnitude
    if ensureFloat then ensureFloat() end
    -- 3nn toTarget: <150 studs -> snap ngay (het git o cu ly gan)
    if W < 150 then
        cancelMove()
        root.CFrame = cf
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        return
    end
    -- chi cap nhat dich moi; giu trang thai bam de stepMove phat hien ket
    if not MoveGoal or (MoveGoal.Position - cf.Position).Magnitude > 5 then
        MoveGoal = cf
        MoveSt.lastDist, MoveSt.lastImprove = W, tick()
    end
end

local function stepMove(dt)
    if _G.HubAFKPause then return end -- anti-kick: nghi ngau nhien
    if not MoveGoal then return end
    local root = (type(getRoot) == "function" and getRoot())
        or (plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"))
        or (game.Players.LocalPlayer.Character
            and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
    if not root then cancelMove() return end
    local hum = root.Parent and root.Parent:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then cancelMove() return end
    if hum.Sit then hum.Sit = false end
    if ensureFloat then ensureFloat() end

    pcall(sethiddenproperty, plr, "SimulationRadius", math.huge)

    if not hum.PlatformStand then hum.PlatformStand = true end
    if not root:FindFirstChild("FloatForce") then
        local fv = Instance.new("BodyVelocity")
        fv.Name = "FloatForce"
        fv.Velocity = Vector3.zero
        fv.MaxForce = Vector3.new(100000, 100000, 100000)
        fv.P = 10000
        fv.Parent = root
    end

    local now = tick()
    local dtx = dt or (now - (MoveSt.lastTick or now))
    MoveSt.lastTick = now
    dtx = math.min(math.max(dtx, 0), 0.1)
    if dtx <= 0 then return end

    local goalPos = MoveGoal.Position
    local cur = root.Position
    local d = (goalPos - cur).Magnitude
    if d < 5 then
        root.CFrame = MoveGoal
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        cancelMove()
        return
    end

    if not MoveSt.u or not MoveSt.uGoal or (MoveSt.uGoal - goalPos).Magnitude > 5 then
        MoveSt.u, MoveSt.uGoal = cur, goalPos
        MoveSt.lastDist, MoveSt.lastImprove = d, now
        MoveSt.prevCur = nil
    end

    local spd = AutoFishing.Config.Speed
    if d > MoveSt.lastDist + 40 or (MoveSt.prevCur and (cur - MoveSt.prevCur).Magnitude > 40) then
        MoveSt.cap = math.max(math.min(MoveSt.cap, spd) * 0.7, 120)
        MoveSt.u = cur
        MoveSt.lastDist, MoveSt.lastImprove = d, now
    elseif d < MoveSt.lastDist - 5 then
        MoveSt.lastDist, MoveSt.lastImprove = d, now
    elseif now - MoveSt.lastImprove > 2.5 then
        cancelMove()
        return
    end
    MoveSt.prevCur = cur

    if now >= MoveSt.nextRaise then
        MoveSt.cap = math.min(MoveSt.cap * 1.08, spd)
        MoveSt.nextRaise = now + 1.5
    end
    local step = math.min(spd, MoveSt.cap) * dtx
    step = math.min(step, 18)
    local j = goalPos - MoveSt.u
    local jm = j.Magnitude
    if jm <= 0.05 or step >= jm then
        MoveSt.u = goalPos
    else
        MoveSt.u = MoveSt.u + j * (step / jm)
    end
    root.CFrame = CFrame.new(MoveSt.u)
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
end

local function nearestVortex()
    local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
    local spots = workspace:FindFirstChild("ActiveFishingSpots")
    if not root or not spots then return nil end
    local best, bestD = nil, 9e9
    for _, s in ipairs(spots:GetChildren()) do
        if s.Name == "GoldenVortex" then
            local d = (s.Position - root.Position).Magnitude
            if d < bestD then best, bestD = s, d end
        end
    end
    return best
end

local function spotStep()
    if not AutoFishing.Config.AutoSpot then return end
    local v = nearestVortex()
    if v then
        toTarget(v.CFrame)
        dbg("bay tới GoldenVortex")
    end
end

-- ============ API ============
local thrLoop, thrReel, thrSpot

function AutoFishing.Start()
    if AutoFishing.Enabled then
        dbg("already running")
        return
    end
    AutoFishing.Enabled = true
    connMove = game:GetService("RunService").Heartbeat:Connect(function()
        if AutoFishing.Enabled then pcall(stepMove) end
    end)
    AutoFishing.Status = "running"
    dbg("START")
    thrLoop = task.spawn(function()
        while AutoFishing.Enabled and task.wait(0.3) do
            pcall(fishStep)
        end
    end)
    thrReel = task.spawn(function()
        while AutoFishing.Enabled and task.wait(0.2) do
            pcall(changeReel)
        end
    end)
    thrSpot = task.spawn(function()
        while AutoFishing.Enabled and task.wait(1) do
            pcall(spotStep)
        end
    end)
end

function AutoFishing.Stop()
    if not AutoFishing.Enabled then
        dbg("not running")
        return
    end
    AutoFishing.Enabled = false
    cancelMove()
    if connMove then connMove:Disconnect() connMove = nil end
    AutoFishing.Status = "idle"
    cancelMove()
    if thrLoop then task.cancel(thrLoop) thrLoop = nil end
    if thrReel then task.cancel(thrReel) thrReel = nil end
    if thrSpot then task.cancel(thrSpot) thrSpot = nil end
    dbg("STOP")
end
end)
if not okM then warn("[HUB] module AutoFishing load failed: " .. tostring(errM)) end
end
pcall(function() _G.AutoFishing.Config.Debug = false end)
-- [stripped] AutoChest.txt -> _G.AutoChest
do local okM, errM = pcall(function()
-- AutoChest - Banana Cat "Farm Chest" (3nn_main:8094) - execute là chạy
-- Copy từ message.txt:1250 (GetNearestChests) + message.txt:4021 (AutoChest)
-- Bay tới rương bằng _G.FlySystem (cách của main), tới nơi mới dính lên rương -> Touched + nhận tiền
-- API: _G.AutoChest.Start() / .Stop() / .Config { Interval, StopIfHasItem, Debug }

local Players = game:GetService("Players")
local plr = Players.LocalPlayer

local AutoChest = {
    Enabled = false,
    Status = "idle",
    Config = {
        Interval = 0.2,        -- delay mỗi lượt (source: task.wait 0.2)
        StopIfHasItem = true,  -- dừng nếu đang cầm God's Chalice / Fist of Darkness / Sweet Chalice
        Debug = true,
    },
}
_G.AutoChest = AutoChest

local lastDbg = 0
local function dbg(msg)
    if not AutoChest.Config.Debug then return end
    local now = tick()
    if now - lastDbg < 2 then return end
    lastDbg = now
    print(string.format("[AutoChest] %s | %s", os.date("%H:%M:%S"), msg))
end

local function getRoot()
    local c = plr.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function getFly()
    local f = _G.FlySystem
    if f and f.To and f.IsFlying and f.Cancel then return f end
    return nil
end

local skipChests = {}   -- rương không mở được -> bỏ qua 15s
local currentChest = nil
local flyPhase = false          -- true = đang bay tới rương, false = đang đứng trên rương chờ nhặt
local arriveT, flyT, lastIssue = 0, 0, 0

-- cache danh sach ruong - GetDescendants moi loop gay FPS drop (map BF hang nghin instance)
local chestCache, chestCacheT = {}, 0
local CHEST_CACHE_INTERVAL = 3.0  -- rescan moi 3s, giua 2 lan scan chi doc property tren cache

local function scanChests()
    local list = {}
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("BasePart")
            and v.Name:find("Chest", 1, true)
            and (v.Name:match("%d+") or v.Name:find("Frag", 1, true))
            and v.CanTouch
            and not skipChests[v] then
            table.insert(list, v)
        end
    end
    return list
end

-- rương hợp lệ: ten co Chest + (so hoac Frag) + CanTouch (message.txt:1250)
local function getNearestChest()
    local root = getRoot()
    if not root then return nil end
    -- dang bay/thu ruong hien tai -> giu, khong rescan (tranh FPS drop giua 2 ruong)
    if currentChest and currentChest.Parent and currentChest.CanTouch
        and not skipChests[currentChest] then
        local d = (currentChest:GetPivot().Position - root.Position).Magnitude
        return currentChest, d
    end
    -- chi rescan khi can (moi 3s hoac cache rong)
    local now = tick()
    if now - chestCacheT > CHEST_CACHE_INTERVAL or #chestCache == 0 then
        chestCache = scanChests()
        chestCacheT = now
    end
    local best, bestD = nil, 9e9
    local rootPos = root.Position
    for _, v in ipairs(chestCache) do
        if v.Parent and v.CanTouch and not skipChests[v] then
            local d = (v:GetPivot().Position - rootPos).Magnitude
            if d < bestD then
                best, bestD = v, d
            end
        end
    end
    return best, bestD
end

-- ==== fallback: diem spawn ruong (3nn PathFindChest:6248 + vxeze:10409) ====
-- _WorldOrigin luon replicate ca khi cac dao ruong o rat xa (BF StreamingEnabled)
local marker, markerPos, markerSince, lastStream = nil, nil, 0, 0
-- vi tri ruong cuoi cung con thay: ruong mat do streaming van bay toi cho no tai lai
local ghostPos, ghostSeen = nil, 0
local function streamAround(pos)
    if not pos then return end
    if tick() - lastStream < 4 then return end
    lastStream = tick()
    task.spawn(function()
        pcall(function() plr:RequestStreamAroundAsync(pos, 8) end)
    end)
end
-- chon diem spawn gan nhat chua tham (co Part, chua bi danh Ignored)
local function getSpawnMarker()
    local root = getRoot()
    if not root then return nil, nil, 9e9 end
    local bestM, bestP, bestD = nil, nil, 9e9
    pcall(function()
        for _, m in ipairs(workspace._WorldOrigin.PlayerSpawns.Pirates:GetChildren()) do
            if m:IsA("Model") and m:FindFirstChild("Part") and not m:FindFirstChild("Ignored") then
                local d = (m.Part.Position - root.Position).Magnitude
                if d < bestD then bestM, bestP, bestD = m, m.Part.Position, d end
            end
        end
    end)
    return bestM, bestP, bestD
end
local function markMarker(m)
    pcall(function()
        if m and m.Parent and not m:FindFirstChild("Ignored") then
            Instance.new("IntValue", m).Name = "Ignored"
        end
    end)
end
local function resetMarkers()
    pcall(function()
        for _, m in ipairs(workspace._WorldOrigin.PlayerSpawns.Pirates:GetChildren()) do
            local ig = m:FindFirstChild("Ignored")
            if ig then ig:Destroy() end
        end
    end)
end

-- check vật phẩm đặc biệt (message.txt:4021)
local function hasSpecialItem()
    for _, container in ipairs({ plr.Character, plr:FindFirstChild("Backpack") }) do
        if container then
            for _, it in ipairs(container:GetChildren()) do
                if it.Name == "God's Chalice" or it.Name == "Fist of Darkness"
                    or it.Name == "Sweet Chalice" then
                    return true
                end
            end
        end
    end
    return false
end

local function skipChest(chest, reason)
    skipChests[chest] = true
    currentChest = nil
    flyPhase = false
    ghostPos = nil -- da bo qua ruong nay -> khong bay tiep vi tri cu
    dbg(string.format("%s (%s) -> bỏ qua 15s", chest.Name, reason))
    task.spawn(function()
        task.wait(15)
        skipChests[chest] = nil
    end)
end

local function chestStep()
    if AutoChest.Config.StopIfHasItem and hasSpecialItem() then
        dbg("đang cầm God's Chalice/Fist of Darkness -> STOP")
        AutoChest.Stop()
        return
    end
    local chest, d = getNearestChest()
    local root = getRoot()
    if not root then
        return
    end
    if not chest then
        local nowM = tick()
        -- (1) ruong vua mat do streaming -> bay tiep vi tri cuoi cung con thay (khong dao nguoc)
        if ghostPos and nowM - ghostSeen < 6 then
            streamAround(ghostPos)
            if (ghostPos - root.Position).Magnitude > 15 then
                local fly = getFly()
                if fly then
                    if not fly.IsFlying() and nowM - lastIssue > 1.0 then
                        lastIssue = nowM
                        fly.To(CFrame.new(ghostPos))
                    end
                else
                    pcall(function() root.CFrame = CFrame.new(ghostPos) end)
                end
                task.wait(AutoChest.Config.Interval)
                return
            end
            ghostPos = nil -- den ma van khong thay ruong -> chon diem spawn
        end
        -- (2) diem spawn: CHON 1 LAN khi marker == nil (khong chon lai moi loop -> khong con uon dau A/B)
        if not marker then
            local m, mpos, md = getSpawnMarker()
            if not m then
                resetMarkers()
                dbg("khong co ruong, khong thay diem spawn")
                task.wait(0.5)
                return
            end
            marker, markerPos, markerSince = m, mpos, tick()
            dbg(string.format("khong co ruong trong map -> bay diem spawn (%.0f studs)", md or 0))
        end
        if tick() - markerSince > 25 then
            --25s van khong toi -> diem nay kho di/tai sao do, bo qua chon diem khac
            dbg("diem spawn khong den duoc sau 25s -> bo qua")
            markMarker(marker)
            marker = nil
            return
        end
        streamAround(markerPos) -- keu client tai vung de ruong replicate vao workspace
        if (markerPos - root.Position).Magnitude > 15 then
            local fly = getFly()
            if fly then
                if not fly.IsFlying() and tick() - lastIssue > 1.0 then
                    lastIssue = tick()
                    fly.To(CFrame.new(markerPos))
                end
            else
                pcall(function() root.CFrame = CFrame.new(markerPos) end)
            end
            task.wait(AutoChest.Config.Interval)
            return
        end
        -- toi diem: cho stream ruong toi 2s, khong co -> danh dau bo qua diem nay
        if tick() - markerSince < 2 then
            task.wait(AutoChest.Config.Interval)
            return
        end
        markMarker(marker)
        marker = nil
        return
    end
    marker = nil
    local now = tick()
    if chest ~= currentChest then
        currentChest = chest
        flyPhase = true
        arriveT, flyT, lastIssue = now, now, 0
        dbg(string.format("bay tới rương %s (%.0f studs)", chest.Name, d or 0))
    end
    local pos = chest:GetPivot().Position
    ghostPos, ghostSeen = pos, now -- ruong dang thay -> luu vi tri de bay tiep neu mat streaming

    -- PHASE 1: bay tới bằng FlySys (tween từng frame kiểu main, KHÔNG CFrame teleport thẳng)
    if flyPhase then
        local fly = getFly()
        local dr = (pos - root.Position).Magnitude
        if dr > 6 then
            if now - flyT > 8 then
                if fly then pcall(fly.Cancel) end
                skipChest(chest, "không tới được")
                return
            end
            if fly then
                -- bắn lại goal nếu engine vừa auto-arrive/stuck-cancel/portal
                if not fly.IsFlying() and now - lastIssue > 1.0 then
                    lastIssue = now
                    fly.To(CFrame.new(pos))
                end
            else
                -- fallback: FlySys chưa nạp -> CFrame như cũ (không lý tưởng)
                pcall(function() root.CFrame = CFrame.new(pos) end)
                flyPhase = false
            end
            task.wait(AutoChest.Config.Interval)
            return
        end
        -- tới nơi: dừng bay + dính thẳng lên tâm rương để Touched kích hoạt
        if fly then pcall(fly.Cancel) end
        pcall(function() root.CFrame = CFrame.new(pos) end)
        flyPhase = false
        arriveT = now
        dbg(string.format("đứng trên rương %s -> chờ nhặt", chest.Name))
    end

    -- PHASE 2: đứng yên chờ server cộng tiền
    if not chest.Parent or not chest.CanTouch then
        dbg(string.format("đã nhặt rương %s", chest.Name))
        currentChest = nil
        return
    end
    -- rương vẫn còn sau 1.5s -> không nhặt được, bỏ qua 15s rồi chọn rương khác
    if now - arriveT > 1.5 then
        skipChest(chest, "không mở được")
        return
    end
    task.wait(AutoChest.Config.Interval)
end

-- ============ API ============
local thrLoop

function AutoChest.Start()
    if AutoChest.Enabled then
        dbg("already running")
        return
    end
    AutoChest.Enabled = true
    AutoChest.Status = "running"
    chestCache, chestCacheT = {}, 0  -- reset cache khi start lai
    dbg("START")
    thrLoop = task.spawn(function()
        while AutoChest.Enabled do
            pcall(chestStep)
            task.wait(0.25)
        end
    end)
end

function AutoChest.Stop()
    if not AutoChest.Enabled then
        dbg("not running")
        return
    end
    AutoChest.Enabled = false
    AutoChest.Status = "idle"
    if thrLoop then task.cancel(thrLoop) thrLoop = nil end
    -- dang bay do -> dung luon goal tren FlySys (ruong, diem spawn hoac ghost)
    if flyPhase or marker or ghostPos then pcall(function() local f = getFly() if f then f.Cancel() end end) end
    flyPhase = false
    currentChest = nil
    marker = nil
    ghostPos = nil
    chestCache, chestCacheT = {}, 0
    dbg("STOP")
end
end)
if not okM then warn("[HUB] module AutoChest load failed: " .. tostring(errM)) end
end
pcall(function() _G.AutoChest.Config.Debug = false end)
-- [stripped] AutoBerry.txt -> _G.AutoBerry
do local okM, errM = pcall(function()
-- AutoBerry - Banana Cat "Berry" (3nn_main:8054) - execute là chạy
-- Copy từ 3nn: DetectBerry (8023) + Auto Collect Berry loop (8061) + Hop Find Berry (8055)
-- Quét CollectionService tag "BerryBush" -> bay tới -> fireproximityprompt
-- API: _G.AutoBerry.Start() / .Stop() / .Config { Hop, Speed, Debug }

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local TS = game:GetService("TweenService")
local CS = game:GetService("CollectionService")

local plr = Players.LocalPlayer

local AutoBerry = {
    Enabled = false,
    Status = "idle",
    Config = {
        Hop = false,   -- hết berry -> hop server tìm berry khác
        Speed = 350,
        Debug = true,
    },
}
_G.AutoBerry = AutoBerry

local lastDbg = 0
local function dbg(msg)
    if not AutoBerry.Config.Debug then return end
    local now = tick()
    if now - lastDbg < 2 then return end
    lastDbg = now
    print(string.format("[AutoBerry] %s | %s", os.date("%H:%M:%S"), msg))
end

local function getRoot()
    local c = plr.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function dist(a, b)
    b = b or (getRoot() and getRoot().Position)
    if not a or not b then return 9e9 end
    if typeof(a) == "CFrame" then a = a.Position end
    if typeof(b) == "CFrame" then b = b.Position end
    return (a - b).Magnitude
end

local function ensureFloat()
    local char = plr.Character
    if not char then return end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BasePart") then v.CanCollide = false end
    end
    local head = char:FindFirstChild("Head")
    if head and not head:FindFirstChild("eltrul") then
        local bv = Instance.new("BodyVelocity")
        bv.Name = "eltrul"
        bv.MaxForce = Vector3.new(0, math.huge, 0)
        bv.Velocity = Vector3.zero
        bv.Parent = head
    end
end

-- ============ MOVEMENT ============

local MoveGoal = nil
local MoveSt = { lastDist = math.huge, lastImprove = 0, cap = 1000, nextRaise = 0, lastTick = nil }
local function cancelMove()
    MoveGoal = nil
    MoveSt.u, MoveSt.uGoal, MoveSt.prevCur = nil, nil, nil
    pcall(function()
        local c = game.Players.LocalPlayer.Character
        if not c then return end
        local h = c:FindFirstChildOfClass("Humanoid")
        if h and h.PlatformStand then h.PlatformStand = false end
        local r = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")
        local f = r and r:FindFirstChild("FloatForce")
        if f then f:Destroy() end
    end)
end

local function toTarget(target)
    if not target then cancelMove() return end
    local root = (type(getRoot) == "function" and getRoot())
        or (plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"))
        or (game.Players.LocalPlayer.Character
            and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
    if not root then return end
    local cf = typeof(target) == "CFrame" and target or CFrame.new(target)
    cf = CFrame.new(cf.Position)
    local W = (cf.Position - root.Position).Magnitude
    if ensureFloat then ensureFloat() end
    -- 3nn toTarget: <150 studs -> snap ngay (het git o cu ly gan)
    if W < 150 then
        cancelMove()
        root.CFrame = cf
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        return
    end
    -- chi cap nhat dich moi; giu trang thai bam de stepMove phat hien ket
    if not MoveGoal or (MoveGoal.Position - cf.Position).Magnitude > 5 then
        MoveGoal = cf
        MoveSt.lastDist, MoveSt.lastImprove = W, tick()
    end
end

local function stepMove()
    if _G.HubAFKPause then return end -- anti-kick: nghi ngau nhien
    if not MoveGoal then return end
    local root = (type(getRoot) == "function" and getRoot())
        or (plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"))
        or (game.Players.LocalPlayer.Character
            and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
    if not root then cancelMove() return end
    local hum = root.Parent and root.Parent:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then cancelMove() return end
    if hum.Sit then hum.Sit = false end
    if ensureFloat then ensureFloat() end

    pcall(sethiddenproperty, plr, "SimulationRadius", math.huge)

    if not hum.PlatformStand then hum.PlatformStand = true end
    if not root:FindFirstChild("FloatForce") then
        local fv = Instance.new("BodyVelocity")
        fv.Name = "FloatForce"
        fv.Velocity = Vector3.zero
        fv.MaxForce = Vector3.new(100000, 100000, 100000)
        fv.P = 10000
        fv.Parent = root
    end

    local now = tick()
    local dtx = dt or (now - (MoveSt.lastTick or now))
    MoveSt.lastTick = now
    dtx = math.min(math.max(dtx, 0), 0.1)
    if dtx <= 0 then return end

    local goalPos = MoveGoal.Position
    local cur = root.Position
    local d = (goalPos - cur).Magnitude
    if d < 5 then
        root.CFrame = MoveGoal
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        cancelMove()
        return
    end

    if not MoveSt.u or not MoveSt.uGoal or (MoveSt.uGoal - goalPos).Magnitude > 5 then
        MoveSt.u, MoveSt.uGoal = cur, goalPos
        MoveSt.lastDist, MoveSt.lastImprove = d, now
        MoveSt.prevCur = nil
    end

    local spd = AutoBerry.Config.Speed
    if d > MoveSt.lastDist + 40 or (MoveSt.prevCur and (cur - MoveSt.prevCur).Magnitude > 40) then
        MoveSt.cap = math.max(math.min(MoveSt.cap, spd) * 0.7, 120)
        MoveSt.u = cur
        MoveSt.lastDist, MoveSt.lastImprove = d, now
    elseif d < MoveSt.lastDist - 5 then
        MoveSt.lastDist, MoveSt.lastImprove = d, now
    elseif now - MoveSt.lastImprove > 2.5 then
        cancelMove()
        return
    end
    MoveSt.prevCur = cur

    if now >= MoveSt.nextRaise then
        MoveSt.cap = math.min(MoveSt.cap * 1.08, spd)
        MoveSt.nextRaise = now + 1.5
    end
    local step = math.min(spd, MoveSt.cap) * dtx
    step = math.min(step, 18)
    local j = goalPos - MoveSt.u
    local jm = j.Magnitude
    if jm <= 0.05 or step >= jm then
        MoveSt.u = goalPos
    else
        MoveSt.u = MoveSt.u + j * (step / jm)
    end
    root.CFrame = CFrame.new(MoveSt.u)
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
end

-- ============ BERRY (3nn:8023) ============
local function detectBerry()
    for _, bush in ipairs(CS:GetTagged("BerryBush")) do
        if bush.Parent then return bush end
    end
    return nil
end

local function detectModelBerry(bush)
    -- model con chứa berry + prompt (3nn DetectModelBerry)
    if bush:IsA("Model") then
        local child = bush:FindFirstChildOfClass("Model")
            or bush:FindFirstChildWhichIsA("BasePart", true)
        if child then return child end
        return bush
    end
    return bush
end

local function collectBerry()
    local bush = detectBerry()
    if not bush then
        dbg("Waiting Berry spawn")
        if AutoBerry.Config.Hop then _G.HubHop("berry", 3) end
        task.wait(5)
        return
    end
    local target = detectModelBerry(bush)
    local pos = (target.WorldPivot and target:IsA("Model")) and target.WorldPivot
        or (target:IsA("BasePart") and target.CFrame)
        or (bush:IsA("Model") and bush:GetPivot())
        or nil
    if not pos then return end
    if dist(pos) > 8 then
        toTarget(pos)
        dbg("bay tới berry")
    else
        cancelMove()
        local prompt = bush:FindFirstChild("ProximityPrompt", true)
            or target:FindFirstChild("ProximityPrompt", true)
        if prompt then
            fireproximityprompt(prompt)
            dbg("collect berry")
        else
            -- không có prompt -> chạm trực tiếp
            local root = getRoot()
            if root then root.CFrame = CFrame.new(pos.Position + Vector3.new(0, 3, 0)) end
            dbg("chạm berry")
        end
        task.wait(0.5)
    end
end

-- hop server (neu bat Hop Find Berry) -> dung API chung _G.HubHop

-- ============ API ============
local connMove, thrLoop

function AutoBerry.Start()
    if AutoBerry.Enabled then
        dbg("already running")
        return
    end
    AutoBerry.Enabled = true
    AutoBerry.Status = "running"
    dbg("START")
    connMove = RunService.Heartbeat:Connect(function()
        if not AutoBerry.Enabled then return end
        pcall(stepMove)
    end)
    thrLoop = task.spawn(function()
        while AutoBerry.Enabled and task.wait(0.1) do
            pcall(collectBerry)
        end
    end)
end

function AutoBerry.Stop()
    if not AutoBerry.Enabled then
        dbg("not running")
        return
    end
    AutoBerry.Enabled = false
    AutoBerry.Status = "idle"
    cancelMove()
    if connMove then connMove:Disconnect() connMove = nil end
    if thrLoop then task.cancel(thrLoop) thrLoop = nil end
    dbg("STOP")
end
end)
if not okM then warn("[HUB] module AutoBerry load failed: " .. tostring(errM)) end
end
pcall(function() _G.AutoBerry.Config.Debug = false end)
-- [stripped] FarmObservation.txt -> _G.FarmObservation
do local okM, errM = pcall(function()
-- FarmObservation - Banana Cat "Farm Observation" (3nn_main:8252) - execute là chạy
-- Copy từ 3nn FarmObservation() + message.txt hop server (__ServerBrowser)
-- Logic:Blur OFF -> bấm E kích observation + bay ra chỗ Marine Captain/Commodore;
--       Blur ON (đang train) -> đứng gần quái cho tới khi xong
-- API: _G.FarmObservation.Start() / .Stop() / .Config { Hop, Speed, Debug }
-- Chưa có: "Auto UP Observation V2" (CitizenQuest/Captain Elephant) - batch sau

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local TS = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local VIM = game:GetService("VirtualInputManager")

local plr = Players.LocalPlayer
local CommF = RS:WaitForChild("Remotes"):WaitForChild("CommF_")

local FarmObservation = {
    Enabled = false,
    Status = "idle",
    Config = {
        Hop = true,        -- không kích được observation -> hop server (3nn Hop Server)
        Speed = 350,
        Debug = true,
    },
}
_G.FarmObservation = FarmObservation

local lastDbg = 0
local function dbg(msg)
    if not FarmObservation.Config.Debug then return end
    local now = tick()
    if now - lastDbg < 2 then return end
    lastDbg = now
    print(string.format("[FarmObservation] %s | %s", os.date("%H:%M:%S"), msg))
end

local function getRoot()
    local c = plr.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function dist(a, b)
    b = b or (getRoot() and getRoot().Position)
    if not a or not b then return 9e9 end
    if typeof(a) == "CFrame" then a = a.Position end
    if typeof(b) == "CFrame" then b = b.Position end
    return (a - b).Magnitude
end

local function isBlurOn()
    local blur = Lighting:FindFirstChild("Blur")
    return blur and blur.Enabled or false
end

local function ensureFloat()
    local char = plr.Character
    if not char then return end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BasePart") then v.CanCollide = false end
    end
    local head = char:FindFirstChild("Head")
    if head and not head:FindFirstChild("eltrul") then
        local bv = Instance.new("BodyVelocity")
        bv.Name = "eltrul"
        bv.MaxForce = Vector3.new(0, math.huge, 0)
        bv.Velocity = Vector3.zero
        bv.Parent = head
    end
end

-- ============ MOVEMENT ============

local MoveGoal = nil
local MoveSt = { lastDist = math.huge, lastImprove = 0, cap = 1000, nextRaise = 0, lastTick = nil }
local function cancelMove()
    MoveGoal = nil
    MoveSt.u, MoveSt.uGoal, MoveSt.prevCur = nil, nil, nil
    pcall(function()
        local c = game.Players.LocalPlayer.Character
        if not c then return end
        local h = c:FindFirstChildOfClass("Humanoid")
        if h and h.PlatformStand then h.PlatformStand = false end
        local r = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")
        local f = r and r:FindFirstChild("FloatForce")
        if f then f:Destroy() end
    end)
end

local function setMoveGoal(target)
    if not target then cancelMove() return end
    local root = (type(getRoot) == "function" and getRoot())
        or (plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"))
        or (game.Players.LocalPlayer.Character
            and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
    if not root then return end
    local cf = typeof(target) == "CFrame" and target or CFrame.new(target)
    cf = CFrame.new(cf.Position)
    local W = (cf.Position - root.Position).Magnitude
    if ensureFloat then ensureFloat() end
    -- 3nn toTarget: <150 studs -> snap ngay (het git o cu ly gan)
    if W < 150 then
        cancelMove()
        root.CFrame = cf
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        return
    end
    -- chi cap nhat dich moi; giu trang thai bam de stepMove phat hien ket
    if not MoveGoal or (MoveGoal.Position - cf.Position).Magnitude > 5 then
        MoveGoal = cf
        MoveSt.lastDist, MoveSt.lastImprove = W, tick()
    end
end

local function stepMove()
    if _G.HubAFKPause then return end -- anti-kick: nghi ngau nhien
    if not MoveGoal then return end
    local root = (type(getRoot) == "function" and getRoot())
        or (plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"))
        or (game.Players.LocalPlayer.Character
            and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
    if not root then cancelMove() return end
    local hum = root.Parent and root.Parent:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then cancelMove() return end
    if hum.Sit then hum.Sit = false end
    if ensureFloat then ensureFloat() end

    pcall(sethiddenproperty, plr, "SimulationRadius", math.huge)

    if not hum.PlatformStand then hum.PlatformStand = true end
    if not root:FindFirstChild("FloatForce") then
        local fv = Instance.new("BodyVelocity")
        fv.Name = "FloatForce"
        fv.Velocity = Vector3.zero
        fv.MaxForce = Vector3.new(100000, 100000, 100000)
        fv.P = 10000
        fv.Parent = root
    end

    local now = tick()
    local dtx = dt or (now - (MoveSt.lastTick or now))
    MoveSt.lastTick = now
    dtx = math.min(math.max(dtx, 0), 0.1)
    if dtx <= 0 then return end

    local goalPos = MoveGoal.Position
    local cur = root.Position
    local d = (goalPos - cur).Magnitude
    if d < 5 then
        root.CFrame = MoveGoal
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        cancelMove()
        return
    end

    if not MoveSt.u or not MoveSt.uGoal or (MoveSt.uGoal - goalPos).Magnitude > 5 then
        MoveSt.u, MoveSt.uGoal = cur, goalPos
        MoveSt.lastDist, MoveSt.lastImprove = d, now
        MoveSt.prevCur = nil
    end

    local spd = FarmObservation.Config.Speed
    if d > MoveSt.lastDist + 40 or (MoveSt.prevCur and (cur - MoveSt.prevCur).Magnitude > 40) then
        MoveSt.cap = math.max(math.min(MoveSt.cap, spd) * 0.7, 120)
        MoveSt.u = cur
        MoveSt.lastDist, MoveSt.lastImprove = d, now
    elseif d < MoveSt.lastDist - 5 then
        MoveSt.lastDist, MoveSt.lastImprove = d, now
    elseif now - MoveSt.lastImprove > 2.5 then
        cancelMove()
        return
    end
    MoveSt.prevCur = cur

    if now >= MoveSt.nextRaise then
        MoveSt.cap = math.min(MoveSt.cap * 1.08, spd)
        MoveSt.nextRaise = now + 1.5
    end
    local step = math.min(spd, MoveSt.cap) * dtx
    step = math.min(step, 18)
    local j = goalPos - MoveSt.u
    local jm = j.Magnitude
    if jm <= 0.05 or step >= jm then
        MoveSt.u = goalPos
    else
        MoveSt.u = MoveSt.u + j * (step / jm)
    end
    root.CFrame = CFrame.new(MoveSt.u)
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
end

-- ============ MOB (3nn DetectMob) ============
local MOB_NAMES = { "Marine Captain", "Marine Commodore" }  -- 3nn: PlaceId2 ? Captain : Commodore

local function getMob()
    local root = getRoot()
    if not root then return nil end
    local best, bestD = nil, 9e9
    for _, m in ipairs(workspace.Enemies:GetChildren()) do
        if table.find(MOB_NAMES, m.Name) and m:FindFirstChild("Humanoid")
            and m:FindFirstChild("HumanoidRootPart") and m.Humanoid.Health > 0 then
            local d = (m.HumanoidRootPart.Position - root.Position).Magnitude
            if d < bestD then best, bestD = m, d end
        end
    end
    return best
end

local function getSpawnCFrame(name)
    local out = nil
    pcall(function()
        local es = workspace._WorldOrigin:FindFirstChild("EnemySpawns")
        if es then
            for _, v in ipairs(es:GetChildren()) do
                if v.Name == name then out = v:GetPivot() return end
            end
        end
        local fb = RS:FindFirstChild("FortBuilderReplicatedSpawnPositionsFolder")
        if fb and fb:FindFirstChild(name) then out = fb[name]:GetModelCFrame() end
    end)
    return out
end

-- ============ OBSERVATION (copy 3nn:8254) ============
local lastE = 0
local function pressE()
    local now = tick()
    if now - lastE < 3 then return end
    lastE = now
    pcall(function()
        VIM:SendKeyEvent(true, "E", false, game)
        VIM:SendKeyEvent(false, "E", false, game)
    end)
    dbg("bấm E (kích observation)")
end

local blurOffSince = nil

local function obsStep()
    local mob = getMob()
    if not isBlurOn() then
        -- chưa train: bấm E + bay ra chỗ quái (offset 50) như 3nn
        pressE()
        local goal
        if mob then
            goal = mob.HumanoidRootPart.CFrame * CFrame.new(0, 0, 50)
        else
            local spawn = getSpawnCFrame(MOB_NAMES[1]) or getSpawnCFrame(MOB_NAMES[2])
            goal = spawn and (spawn * CFrame.new(0, 60, 0)) or CFrame.new(0, 60, 0)
            dbg("chưa thấy quái -> bay vùng spawn")
        end
        setMoveGoal(goal)
        -- vẫn chưa Blur sau 15s -> hop server (nếu bật)
        if not blurOffSince then blurOffSince = tick() end
        if FarmObservation.Config.Hop and tick() - blurOffSince > 15 then
            dbg("observation chưa kích được sau 15s -> hop server")
            blurOffSince = nil
            _G.HubHop("observation", 3)
        end
    else
        -- đang train: đứng gần quái (offset 3)
        blurOffSince = nil
        if mob then
            setMoveGoal(mob.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3))
        end
    end
end

-- hop server (message.txt hopLowServer) -> dung API chung _G.HubHop

-- ============ API ============
local connMove, thrLoop

function FarmObservation.Start()
    if FarmObservation.Enabled then
        dbg("already running")
        return
    end
    FarmObservation.Enabled = true
    FarmObservation.Status = "running"
    dbg("START")
    connMove = RunService.Heartbeat:Connect(function()
        if not FarmObservation.Enabled then return end
        pcall(stepMove)
    end)
    thrLoop = task.spawn(function()
        while FarmObservation.Enabled and task.wait(0.5) do
            pcall(obsStep)
        end
    end)
end

function FarmObservation.Stop()
    if not FarmObservation.Enabled then
        dbg("not running")
        return
    end
    FarmObservation.Enabled = false
    FarmObservation.Status = "idle"
    cancelMove()
    if connMove then connMove:Disconnect() connMove = nil end
    if thrLoop then task.cancel(thrLoop) thrLoop = nil end
    dbg("STOP")
end
end)
if not okM then warn("[HUB] module FarmObservation load failed: " .. tostring(errM)) end
end
pcall(function() _G.FarmObservation.Config.Debug = false end)
-- [stripped] Devil Fruit.txt -> _G.DevilFruit
do local okM, errM = pcall(function()
-- Devil Fruit - Banana Cat "Devil Fruit" (3nn_main:8717 + 5709) - execute là chạy
-- Copy từ 3nn: StoreFruit (9266) + DetectFruitShop/BuyFruitShop (9289) + Teleport To Fruit (6823)
-- API: _G.DevilFruit { Config { Store=true, BuySniper=false, Sniper={"Dough Fruit",...},
--                                TeleportFruit=true, HopIfNoFruit=false },
--                       Start(), Stop() }

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local TS = game:GetService("TweenService")
local VIM = game:GetService("VirtualInputManager")

local plr = Players.LocalPlayer
local CommF = RS.Remotes.CommF_

local DevilFruit = {
    Enabled = false,
    Status = "idle",
    Config = {
        Store = true,           -- Auto Store Fruit (8725)
        BuySniper = false,      -- Buy Blox Fruit Sniper Shop (8743)
        Sniper = {},            -- { "Dough Fruit", "Dragon Fruit", ... }
        TeleportFruit = true,   -- Teleport To Fruit (5721)
        HopIfNoFruit = false,   -- Teleport To Fruit [ Hop Server ] (5730)
        Speed = 350,
        Debug = true,
    },
}
_G.DevilFruit = DevilFruit

local lastDbg = 0
local function dbg(msg)
    if not DevilFruit.Config.Debug then return end
    local now = tick()
    if now - lastDbg < 2 then return end
    lastDbg = now
    print(string.format("[DevilFruit] %s | %s", os.date("%H:%M:%S"), msg))
end

local function getRoot()
    local c = plr.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function dist(a, b)
    b = b or (getRoot() and getRoot().Position)
    if not a or not b then return 9e9 end
    if typeof(a) == "CFrame" then a = a.Position end
    if typeof(b) == "CFrame" then b = b.Position end
    return (a - b).Magnitude
end

local function ensureFloat()
    local char = plr.Character
    if not char then return end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BasePart") then v.CanCollide = false end
    end
    local head = char:FindFirstChild("Head")
    if head and not head:FindFirstChild("eltrul") then
        local bv = Instance.new("BodyVelocity")
        bv.Name = "eltrul"
        bv.MaxForce = Vector3.new(0, math.huge, 0)
        bv.Velocity = Vector3.zero
        bv.Parent = head
    end
end

-- ============ MOVEMENT ============

local MoveGoal = nil
local MoveSt = { lastDist = math.huge, lastImprove = 0, cap = 1000, nextRaise = 0, lastTick = nil }
local function cancelMove()
    MoveGoal = nil
    MoveSt.u, MoveSt.uGoal, MoveSt.prevCur = nil, nil, nil
    pcall(function()
        local c = game.Players.LocalPlayer.Character
        if not c then return end
        local h = c:FindFirstChildOfClass("Humanoid")
        if h and h.PlatformStand then h.PlatformStand = false end
        local r = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")
        local f = r and r:FindFirstChild("FloatForce")
        if f then f:Destroy() end
    end)
end

local function toTarget(target)
    if not target then cancelMove() return end
    local root = (type(getRoot) == "function" and getRoot())
        or (plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"))
        or (game.Players.LocalPlayer.Character
            and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
    if not root then return end
    local cf = typeof(target) == "CFrame" and target or CFrame.new(target)
    cf = CFrame.new(cf.Position)
    local W = (cf.Position - root.Position).Magnitude
    if ensureFloat then ensureFloat() end
    -- 3nn toTarget: <150 studs -> snap ngay (het git o cu ly gan)
    if W < 150 then
        cancelMove()
        root.CFrame = cf
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        return
    end
    -- chi cap nhat dich moi; giu trang thai bam de stepMove phat hien ket
    if not MoveGoal or (MoveGoal.Position - cf.Position).Magnitude > 5 then
        MoveGoal = cf
        MoveSt.lastDist, MoveSt.lastImprove = W, tick()
    end
end

local function stepMove()
    if _G.HubAFKPause then return end -- anti-kick: nghi ngau nhien
    if not MoveGoal then return end
    local root = (type(getRoot) == "function" and getRoot())
        or (plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"))
        or (game.Players.LocalPlayer.Character
            and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
    if not root then cancelMove() return end
    local hum = root.Parent and root.Parent:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then cancelMove() return end
    if hum.Sit then hum.Sit = false end
    if ensureFloat then ensureFloat() end

    pcall(sethiddenproperty, plr, "SimulationRadius", math.huge)

    if not hum.PlatformStand then hum.PlatformStand = true end
    if not root:FindFirstChild("FloatForce") then
        local fv = Instance.new("BodyVelocity")
        fv.Name = "FloatForce"
        fv.Velocity = Vector3.zero
        fv.MaxForce = Vector3.new(100000, 100000, 100000)
        fv.P = 10000
        fv.Parent = root
    end

    local now = tick()
    local dtx = dt or (now - (MoveSt.lastTick or now))
    MoveSt.lastTick = now
    dtx = math.min(math.max(dtx, 0), 0.1)
    if dtx <= 0 then return end

    local goalPos = MoveGoal.Position
    local cur = root.Position
    local d = (goalPos - cur).Magnitude
    if d < 5 then
        root.CFrame = MoveGoal
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        cancelMove()
        return
    end

    if not MoveSt.u or not MoveSt.uGoal or (MoveSt.uGoal - goalPos).Magnitude > 5 then
        MoveSt.u, MoveSt.uGoal = cur, goalPos
        MoveSt.lastDist, MoveSt.lastImprove = d, now
        MoveSt.prevCur = nil
    end

    local spd = DevilFruit.Config.Speed
    if d > MoveSt.lastDist + 40 or (MoveSt.prevCur and (cur - MoveSt.prevCur).Magnitude > 40) then
        MoveSt.cap = math.max(math.min(MoveSt.cap, spd) * 0.7, 120)
        MoveSt.u = cur
        MoveSt.lastDist, MoveSt.lastImprove = d, now
    elseif d < MoveSt.lastDist - 5 then
        MoveSt.lastDist, MoveSt.lastImprove = d, now
    elseif now - MoveSt.lastImprove > 2.5 then
        cancelMove()
        return
    end
    MoveSt.prevCur = cur

    if now >= MoveSt.nextRaise then
        MoveSt.cap = math.min(MoveSt.cap * 1.08, spd)
        MoveSt.nextRaise = now + 1.5
    end
    local step = math.min(spd, MoveSt.cap) * dtx
    step = math.min(step, 18)
    local j = goalPos - MoveSt.u
    local jm = j.Magnitude
    if jm <= 0.05 or step >= jm then
        MoveSt.u = goalPos
    else
        MoveSt.u = MoveSt.u + j * (step / jm)
    end
    root.CFrame = CFrame.new(MoveSt.u)
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
end

-- ============ STORE FRUIT (3nn StoreFruit:9266) ============
local function storeFruit(container)
    if not container then return end
    for _, tool in ipairs(container:GetChildren()) do
        if tool:IsA("Tool") and string.find(tool.Name, "Fruit") and not tool:FindFirstChild("Ignored") then
            local base = string.gsub(tool.Name, " Fruit", "")
            local id = tool:GetAttribute("OriginalName") or base .. "-" .. base
            pcall(function()
                CommF:InvokeServer("StoreFruit", id, tool)
            end)
            local mark = Instance.new("IntValue")
            mark.Name = "Ignored"
            mark.Parent = tool
            dbg("store " .. tool.Name)
            task.wait(2)
        end
    end
end

local function storeStep()
    storeFruit(plr:FindFirstChild("Backpack"))
    storeFruit(plr.Character)
end

-- ============ SNIPER BUY (3nn DetectFruitShop/BuyFruitShop:9289) ============
local function detectFruitShop()
    local ok, fruits = pcall(function()
        return CommF:InvokeServer("GetFruits", false)
    end)
    if not ok or type(fruits) ~= "table" then return nil end
    for _, f in pairs(fruits) do
        if table.find(DevilFruit.Config.Sniper, f.Name) and f.OnSale then
            return f.Name
        end
    end
    return nil
end

local lastBuy = 0
local function buyStep()
    if tick() - lastBuy < 3 then return end
    local held = plr.Data and plr.Data.DevilFruit and plr.Data.DevilFruit.Value or ""
    if held ~= "" and table.find(DevilFruit.Config.Sniper, held) then return end
    local want = detectFruitShop()
    if want then
        lastBuy = tick()
        dbg("mua " .. want)
        pcall(function() CommF:InvokeServer("PurchaseRawFruit", want) end)
    end
end

-- ============ TELEPORT TO FRUIT (3nn GetPathFruit:5859 + 6823) ============
local function getPathFruit()
    for _, v in ipairs(workspace:GetChildren()) do
        if (v:IsA("Tool") or v:IsA("Model")) and string.find(v.Name, "Fruit") and v:FindFirstChild("Handle") then
            return v
        end
    end
    return nil
end

local lastHop = 0
local function tpStep()
    local f = getPathFruit()
    if f and f.Handle then
        if dist(f.Handle.Position) <= 5 then
            -- nhảy nhặt (3nn:8623 VIM Space)
            pcall(function()
                VIM:SendKeyEvent(true, "Space", false, game)
                task.wait()
                VIM:SendKeyEvent(false, "Space", false, game)
            end)
            dbg("nhặt " .. f.Name)
        else
            toTarget(f.Handle.CFrame)
        end
        return true
    end
    if DevilFruit.Config.HopIfNoFruit and tick() - lastHop > 8 then
        lastHop = tick()
        dbg("không có fruit -> hop server")
        if _G.HubHop then _G.HubHop("fruit", 3) end
    end
    return false
end

-- ============ API ============
local connMove, thrLoop

function DevilFruit.Start()
    if DevilFruit.Enabled then
        dbg("already running")
        return
    end
    DevilFruit.Enabled = true
    DevilFruit.Status = "running"
    dbg(string.format("START | store=%s sniper=%s tp=%s",
        tostring(DevilFruit.Config.Store), tostring(DevilFruit.Config.BuySniper),
        tostring(DevilFruit.Config.TeleportFruit)))
    connMove = RunService.Heartbeat:Connect(function()
        if not DevilFruit.Enabled then return end
        pcall(stepMove)
    end)
    thrLoop = task.spawn(function()
        while DevilFruit.Enabled and task.wait(0.5) do
            pcall(function()
                if DevilFruit.Config.Store then storeStep() end
                if DevilFruit.Config.BuySniper and #DevilFruit.Config.Sniper > 0 then buyStep() end
                if DevilFruit.Config.TeleportFruit then tpStep() end
            end)
        end
    end)
end

function DevilFruit.Stop()
    if not DevilFruit.Enabled then
        dbg("not running")
        return
    end
    DevilFruit.Enabled = false
    DevilFruit.Status = "idle"
    cancelMove()
    if connMove then connMove:Disconnect() connMove = nil end
    if thrLoop then task.cancel(thrLoop) thrLoop = nil end
    dbg("STOP")
end
end)
if not okM then warn("[HUB] module DevilFruit load failed: " .. tostring(errM)) end
end
pcall(function() _G.DevilFruit.Config.Debug = false end)
-- [stripped] AutoRaid.txt -> _G.AutoRaid
do local okM, errM = pcall(function()
-- AutoRaid - Banana Cat "Auto Raid" (3nn_main:8906) - execute là chạy
-- Copy từ message.txt:3839-3970 (CheckCanDungeon + AutoDungeon) + VxezeHub:3052 (RaidsNpc Select)
-- Flow: mua chip (RaidsNpc Select) -> bay bàn summon (RaidSummon2 ClickDetector)
--       -> join (Raids OnClientEvent StartTimer) -> clear quái + nhảy đảo Island 5..1
-- API: _G.AutoRaid.Start() / .Stop() / .Config { Chip, AutoBuy, Speed, Debug }
-- Lưu ý: cần lv đúng raid (Sea2/Sea3); chip mặc định "Dark" (đổi qua Config.Chip)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local TS = game:GetService("TweenService")

local plr = Players.LocalPlayer
local CommF = RS:WaitForChild("Remotes"):WaitForChild("CommF_")
local Net = require(RS:WaitForChild("Modules"):WaitForChild("Net"))
local RegisterAttack = Net:RemoteEvent("RegisterAttack", true)
local RegisterHit = Net:RemoteEvent("RegisterHit", true)

local AutoRaid = {
    Enabled = false,
    Status = "idle",
    Config = {
        Chip = "Dark",      -- Flame/Ice/Quake/Light/Dark/String/Rubber/Magma/Human/Dragon...
        AutoBuy = true,     -- tự mua chip bằng Beli (>=100k)
        BuyChipWithFruit = false,  -- mua chip bằng trái rẻ trong kho (MoneyPrice < FruitMaxValue)
        FruitMaxValue = 1000000,   -- giới hạn giá trái khi mua chip (tránh phí trái xịn)
        Speed = 350,
        Debug = true,
    },
}
_G.AutoRaid = AutoRaid

local lastDbg = 0
local function dbg(msg)
    if not AutoRaid.Config.Debug then return end
    local now = tick()
    if now - lastDbg < 2 then return end
    lastDbg = now
    print(string.format("[AutoRaid] %s | %s", os.date("%H:%M:%S"), msg))
end

local function seaIndex()
    local id = game.PlaceId
    if id == 2753915549 or id == 85211729168715 then return 1 end
    if id == 4442272183 or id == 79091703265657 then return 2 end
    return 3
end
local Sea = seaIndex()

local function getRoot()
    local c = plr.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function dist(a, b)
    b = b or (getRoot() and getRoot().Position)
    if not a or not b then return 9e9 end
    if typeof(a) == "CFrame" then a = a.Position end
    if typeof(b) == "CFrame" then b = b.Position end
    return (a - b).Magnitude
end

local function ensureFloat()
    local char = plr.Character
    if not char then return end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BasePart") then v.CanCollide = false end
    end
    local head = char:FindFirstChild("Head")
    if head and not head:FindFirstChild("eltrul") then
        local bv = Instance.new("BodyVelocity")
        bv.Name = "eltrul"
        bv.MaxForce = Vector3.new(0, math.huge, 0)
        bv.Velocity = Vector3.zero
        bv.Parent = head
    end
end

-- ============ MOVEMENT ============

local MoveGoal = nil
local MoveSt = { lastDist = math.huge, lastImprove = 0, cap = 1000, nextRaise = 0, lastTick = nil }
local function cancelMove()
    MoveGoal = nil
    MoveSt.u, MoveSt.uGoal, MoveSt.prevCur = nil, nil, nil
    pcall(function()
        local c = game.Players.LocalPlayer.Character
        if not c then return end
        local h = c:FindFirstChildOfClass("Humanoid")
        if h and h.PlatformStand then h.PlatformStand = false end
        local r = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")
        local f = r and r:FindFirstChild("FloatForce")
        if f then f:Destroy() end
    end)
end

local function setMoveGoal(target)
    if not target then cancelMove() return end
    local root = (type(getRoot) == "function" and getRoot())
        or (plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"))
        or (game.Players.LocalPlayer.Character
            and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
    if not root then return end
    local cf = typeof(target) == "CFrame" and target or CFrame.new(target)
    cf = CFrame.new(cf.Position)
    local W = (cf.Position - root.Position).Magnitude
    if ensureFloat then ensureFloat() end
    -- 3nn toTarget: <150 studs -> snap ngay (het git o cu ly gan)
    if W < 150 then
        cancelMove()
        root.CFrame = cf
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        return
    end
    -- chi cap nhat dich moi; giu trang thai bam de stepMove phat hien ket
    if not MoveGoal or (MoveGoal.Position - cf.Position).Magnitude > 5 then
        MoveGoal = cf
        MoveSt.lastDist, MoveSt.lastImprove = W, tick()
    end
end

local function stepMove()
    if _G.HubAFKPause then return end -- anti-kick: nghi ngau nhien
    if not MoveGoal then return end
    local root = (type(getRoot) == "function" and getRoot())
        or (plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"))
        or (game.Players.LocalPlayer.Character
            and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
    if not root then cancelMove() return end
    local hum = root.Parent and root.Parent:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then cancelMove() return end
    if hum.Sit then hum.Sit = false end
    if ensureFloat then ensureFloat() end

    pcall(sethiddenproperty, plr, "SimulationRadius", math.huge)

    if not hum.PlatformStand then hum.PlatformStand = true end
    if not root:FindFirstChild("FloatForce") then
        local fv = Instance.new("BodyVelocity")
        fv.Name = "FloatForce"
        fv.Velocity = Vector3.zero
        fv.MaxForce = Vector3.new(100000, 100000, 100000)
        fv.P = 10000
        fv.Parent = root
    end

    local now = tick()
    local dtx = dt or (now - (MoveSt.lastTick or now))
    MoveSt.lastTick = now
    dtx = math.min(math.max(dtx, 0), 0.1)
    if dtx <= 0 then return end

    local goalPos = MoveGoal.Position
    local cur = root.Position
    local d = (goalPos - cur).Magnitude
    if d < 5 then
        root.CFrame = MoveGoal
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        cancelMove()
        return
    end

    if not MoveSt.u or not MoveSt.uGoal or (MoveSt.uGoal - goalPos).Magnitude > 5 then
        MoveSt.u, MoveSt.uGoal = cur, goalPos
        MoveSt.lastDist, MoveSt.lastImprove = d, now
        MoveSt.prevCur = nil
    end

    local spd = AutoRaid.Config.Speed
    if d > MoveSt.lastDist + 40 or (MoveSt.prevCur and (cur - MoveSt.prevCur).Magnitude > 40) then
        MoveSt.cap = math.max(math.min(MoveSt.cap, spd) * 0.7, 120)
        MoveSt.u = cur
        MoveSt.lastDist, MoveSt.lastImprove = d, now
    elseif d < MoveSt.lastDist - 5 then
        MoveSt.lastDist, MoveSt.lastImprove = d, now
    elseif now - MoveSt.lastImprove > 2.5 then
        cancelMove()
        return
    end
    MoveSt.prevCur = cur

    if now >= MoveSt.nextRaise then
        MoveSt.cap = math.min(MoveSt.cap * 1.08, spd)
        MoveSt.nextRaise = now + 1.5
    end
    local step = math.min(spd, MoveSt.cap) * dtx
    step = math.min(step, 18)
    local j = goalPos - MoveSt.u
    local jm = j.Magnitude
    if jm <= 0.05 or step >= jm then
        MoveSt.u = goalPos
    else
        MoveSt.u = MoveSt.u + j * (step / jm)
    end
    root.CFrame = CFrame.new(MoveSt.u)
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
end

-- ============ RAID STATE (message.txt:3855) ============
local isRaiding = false
pcall(function()
    local remotes = RS:WaitForChild("Remotes")
    if remotes:FindFirstChild("Raids") then
        remotes.Raids.OnClientEvent:Connect(function(a)
            if a == "StartTimer" then
                isRaiding = true
                dbg("raid StartTimer")
            else
                isRaiding = false
                dbg("raid end")
            end
        end)
    end
end)

local function hasChip()
    local c = plr.Character
    return (c and c:FindFirstChild("Special Microchip"))
        or (plr:FindFirstChild("Backpack") and plr.Backpack:FindFirstChild("Special Microchip"))
        or false
end

local function holdingFruit()
    local c = plr.Character
    local bp = plr:FindFirstChild("Backpack")
    for _, src in ipairs({ c, bp }) do
        if src then
            for _, t in ipairs(src:GetChildren()) do
                if t:IsA("Tool") and string.find(t.Name, "Fruit") then
                    return t.Name
                end
            end
        end
    end
    return nil
end

-- message.txt:3813 getUseableFruit: lay trai trong kho co MoneyPrice < FruitMaxValue (dưới 1M -> không phí trái xịn)
local function getUseableFruit()
    local ok, key = pcall(function()
        local KEYS = require(RS:WaitForChild("ItemReplicationService"):WaitForChild("KEYS"))
        local IRS = require(RS:WaitForChild("ItemReplicationService"))
        local MATCH = require(RS:WaitForChild("ItemConfig"):WaitForChild("Storage")).match
        local data = IRS:GetItems(KEYS.QUANTITY)
        for _, v in next, data do
            local item = MATCH(v.ItemId)._ok
            if item.Display.Category == "Blox Fruit"
                and item.Quality.MoneyPrice < (AutoRaid.Config.FruitMaxValue or 1000000) then
                return item.Index.StorageKey
            end
        end
    end)
    if ok then return key end
    return nil
end

local function selectChip()
    local ok, res = pcall(function()
        return CommF:InvokeServer("RaidsNpc", "Select", AutoRaid.Config.Chip)
    end)
    if ok then
        dbg("mua chip " .. tostring(AutoRaid.Config.Chip) .. " -> " .. tostring(res))
    end
    task.wait(0.5)
    return hasChip()
end

-- mua chip: (1) Beli >=100k (message.txt:3879) -> (2) trái rẻ trong kho (message.txt:3884-3888 LoadFruit + Select)
local function ensureChip()
    if hasChip() then return true end
    if AutoRaid.Config.AutoBuy then
        if selectChip() then return true end
    end
    if AutoRaid.Config.BuyChipWithFruit then
        local held = holdingFruit()
        local key = held or getUseableFruit()
        if key then
            local prevStore = nil
            pcall(function()
                if _G.DevilFruit and _G.DevilFruit.Config then
                    prevStore = _G.DevilFruit.Config.Store
                    _G.DevilFruit.Config.Store = false
                end
            end)
            if not held then
                pcall(function() CommF:InvokeServer("LoadFruit", key) end)
                dbg("lay trai tu kho: " .. tostring(key))
                task.wait(0.5)
            end
            local got = selectChip()
            pcall(function()
                if _G.DevilFruit and _G.DevilFruit.Config and prevStore ~= nil then
                    _G.DevilFruit.Config.Store = prevStore
                end
            end)
            if got then return true end
        else
            dbg("khong co trai re trong kho (MoneyPrice < " .. tostring(AutoRaid.Config.FruitMaxValue or 1000000) .. ")")
        end
    end
    if not AutoRaid.Config.AutoBuy and not AutoRaid.Config.BuyChipWithFruit then
        dbg("khong co Special Microchip (bat AutoBuy hoac BuyChipWithFruit de mua)")
    end
    return hasChip()
end

-- ============ ATTACK (M1) ============
local _atkOnly, _lastAtk = nil, 0

local function equipWeapon()
    -- chon do theo Settings > Select Weapon (Melee/Sword/Gun/Fruit)
    local want = "Melee"
    pcall(function()
        local af = _G.AutoFarmNM
        if af and af.Config then want = af.Config.Weapon or "Melee" end
    end)
    local tip = want == "Fruit" and "Blox Fruit" or want
    local c = plr.Character
    if not c then return end
    local tool = c:FindFirstChildOfClass("Tool")
    if tool and tool.ToolTip == tip then return end
    local bp = plr:FindFirstChild("Backpack")
    if not bp then return end
    local hum = c:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip == tip then
            hum:EquipTool(t)
            return
        end
    end
end

local function buildHitTable(targets)
    local y = { [1] = nil, [2] = {}, [4] = "078da5141" }
    for _, L in pairs(targets) do
        pcall(function()
            if not y[1] then y[1] = L.Head or L.HumanoidRootPart end
            table.insert(y[2], { [1] = L, [2] = L.HumanoidRootPart })
            table.insert(y[2], L)
        end)
    end
    return y
end

local function attackStep()
    if not AutoRaid.Enabled then return end
    local now = tick()
    if now - _lastAtk < 0.05 then return end
    pcall(function()
        equipWeapon()
        local only = _atkOnly
        if only and (not only.Parent or not only:FindFirstChild("Humanoid")
            or only.Humanoid.Health <= 0) then
            only, _atkOnly = nil, nil
        end
        if not only then return end
        local d = dist(only.HumanoidRootPart.Position)
        if d >= 150 then return end
        local y = buildHitTable({ only })
        if not y[1] then return end
        for _ = 1, 5 do
            RegisterAttack:FireServer(0.1)
            RegisterHit:FireServer(unpack(y))
        end
        _lastAtk = now
    end)
end

-- ============ RAID LOOP ============
local lastJoinTry = 0
local joinDeadline = 0   -- sau khi bam altar: cho StartTimer toi da 30s (reference StopTween)

-- da bi teleport vao ban do raid chua? (Island 1..5 trong vong 6000 studs)
local function inRaidMap()
    local loc = workspace:FindFirstChild("_WorldOrigin")
        and workspace._WorldOrigin:FindFirstChild("Locations")
    local root = getRoot()
    if not loc or not root then return false end
    for i = 1, 5 do
        local isl = loc:FindFirstChild("Island " .. i)
        if isl and (isl:GetPivot().Position - root.Position).Magnitude <= 6000 then
            return true
        end
    end
    return false
end

local function nearestRaidMob()
    local root = getRoot()
    if not root then return nil end
    local best, bestD = nil, 2000
    for _, v in ipairs(workspace.Enemies:GetChildren()) do
        local hrp, hum = v:FindFirstChild("HumanoidRootPart"), v:FindFirstChild("Humanoid")
        if hrp and hum and hum.Health > 0 then
            local d = (hrp.Position - root.Position).Magnitude
            if d < bestD then best, bestD = v, d end
        end
    end
    return best
end

local function clickAltar()
    -- Sea2: CircleIsland / Sea3: Boat Castle - RaidSummon2 (message.txt:3881-3890)
    local ok, res = pcall(function()
        local map = workspace.Map
        local node = nil
        if Sea == 2 then
            node = map:FindFirstChild("CircleIsland")
            if node and not (plr.Character and node:IsDescendantOf(game)) then node = nil end
        elseif Sea == 3 then
            local root = getRoot()
            if root and dist(Vector3.new(-5018, 315, -2828)) > 100 then
                setMoveGoal(CFrame.new(-5018, 315, -2828))  -- điểm dừng trước Boat Castle
                return false
            end
            node = map:FindFirstChild("Boat Castle")
        end
        if not node then return false end
        local summon = node:FindFirstChild("RaidSummon2")
        local cd = summon and summon:FindFirstChildWhichIsA("ClickDetector", true)
        if cd then
            fireclickdetector(cd)
            dbg("bấm RaidSummon2")
            return true
        end
        return false
    end)
    return ok and res == true
end

local function raidStep()
    if Sea < 2 then
        dbg("raid chỉ có ở Sea 2/3")
        AutoRaid.Stop()
        return
    end
    if isRaiding or (joinDeadline > 0 and inRaidMap()) then
        if isRaiding then joinDeadline = 0 AutoRaid.Status = "running" end
        -- CLEAR RAID: đánh quái trong 2000 studs (message.txt:3917)
        local mob = nearestRaidMob()
        if mob then
            _atkOnly = mob
            local goal = mob.HumanoidRootPart.Position + ((_G.AutoFarmNM and _G.AutoFarmNM.Config.Weapon == "Fruit") and Vector3.new(0, 5, 5) or Vector3.new(0, 28, 15))
            if dist(goal) < 8 then
                cancelMove()
                dbg("đánh " .. mob.Name)
            else
                setMoveGoal(goal)
            end
        else
            _atkOnly = nil
            -- hết quái -> nhảy đảo Island 5..1 (message.txt:3942)
            local loc = workspace:FindFirstChild("_WorldOrigin")
                and workspace._WorldOrigin:FindFirstChild("Locations")
            if loc then
                for i = 5, 1, -1 do
                    local isl = loc:FindFirstChild("Island " .. i)
                    if isl then
                        local p = isl:GetPivot().Position
                        if dist(p) <= 6000 and dist(p) > 300 then
                            setMoveGoal(isl:GetPivot() * CFrame.new(100, 70, 100))
                            dbg("đảo Island " .. i)
                        end
                        break
                    end
                end
            end
        end
    elseif joinDeadline > 0 and tick() < joinDeadline then
        -- DANG JOIN: server teleport ~5s + spawn enemy ~5s -> dung bay, khong mua chip, khong bam altar
        cancelMove()
        _atkOnly = nil
        AutoRaid.Status = "joining"
        dbg("dang join raid - cho StartTimer")
    else
        -- CHUẨN BỊ: chip -> bàn summon -> join
        AutoRaid.Status = "running"
        if not ensureChip() then return end
        if tick() - lastJoinTry > 3 then
            lastJoinTry = tick()
            if clickAltar() then
                joinDeadline = tick() + 30
                dbg("đã bấm altar - chờ join tối đa 30s")
            end
        end
    end
end

-- ============ API ============
local connAtk, connMove, thrLoop, thrBypass

function AutoRaid.Start()
    if AutoRaid.Enabled then
        dbg("already running")
        return
    end
    AutoRaid.Enabled = true
    AutoRaid.Status = "running"
    dbg(string.format("START | chip=%s | Sea%d", AutoRaid.Config.Chip, Sea))

    thrBypass = task.spawn(function()
        while AutoRaid.Enabled and task.wait(0.1) do
            pcall(function()
                _G.tapCooldown = 0
                if getRoot() then sethiddenproperty(plr, "SimulationRadius", math.huge) end
            end)
        end
    end)

    connMove = RunService.Heartbeat:Connect(function()
        if not AutoRaid.Enabled then return end
        pcall(stepMove)
    end)
    connAtk = RunService.Heartbeat:Connect(attackStep)

    thrLoop = task.spawn(function()
        while AutoRaid.Enabled and task.wait(0.5) do
            pcall(raidStep)
        end
    end)
end

function AutoRaid.Stop()
    if not AutoRaid.Enabled then
        dbg("not running")
        return
    end
    AutoRaid.Enabled = false
    AutoRaid.Status = "idle"
    cancelMove()
    _atkOnly = nil
    if connAtk then connAtk:Disconnect() connAtk = nil end
    if connMove then connMove:Disconnect() connMove = nil end
    if thrLoop then task.cancel(thrLoop) thrLoop = nil end
    if thrBypass then task.cancel(thrBypass) thrBypass = nil end
    dbg("STOP")
end
end)
if not okM then warn("[HUB] module AutoRaid load failed: " .. tostring(errM)) end
end
pcall(function() _G.AutoRaid.Config.Debug = false end)
-- [stripped] Race Quest.txt -> _G.RaceQuest
do local okM, errM = pcall(function()
-- Race Quest - Auto Race V2 (Alchemist) + Race V3 (Wenlocktoad/Arowe) - Sea 2
-- Sources: 3nn UpgradeRaceV2AndV3(13707-13830) + CheckRace(13636-13650)
--          message.txt DoRaceV2(2583-2638) + DoRaceV3(2646-2704)
--          SpeedHubX Auto V2/V3(5763-5830), VxezeHub Wenlocktoad(2024-2160)
-- Alchemist "1": -2 = V2 done, 0 = not accepted, 1 = collecting flowers, 2 = turn in
-- Wenlocktoad "1": -2 = V3 done, -1 = need 2,000,000 Beli, 0 = not accepted,
--                  1 = race objective running, 2 = objective done (pay with "3")
-- V2: accept -> Flower 1 + Flower 2 (world parts) + Flower 3 (Zombie / Swan Pirate drop)
--     -> turn in Alchemist "3"
-- V3: accept -> per race: Human = kill Jeremy/Diamond/Orbitus, Rabbit/Mink = open 30 chests,
--     Shark/Fishman = kill wild Sea Beast (manual - can thuyen ra bien), other races = manual
-- V4 (Ancient One trial) - CHUA LAM (research only, theo yeu cau)
-- API: _G.RaceQuest.Start() / .Stop() / .Config { Debug }

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")

local plr = Players.LocalPlayer
local CommF = RS:WaitForChild("Remotes"):WaitForChild("CommF_")
local Net = require(RS:WaitForChild("Modules"):WaitForChild("Net"))
local RegisterAttack = Net:RemoteEvent("RegisterAttack", true)
local RegisterHit = Net:RemoteEvent("RegisterHit", true)

local RaceQuest = {
    Enabled = false,
    Status = "idle",
    Config = { Debug = false },
}
_G.RaceQuest = RaceQuest

local lastDbg = 0
local function dbg(msg, force)
    if not RaceQuest.Config.Debug then return end
    local now = tick()
    if not force and now - lastDbg < 2 then return end
    lastDbg = now
    print(string.format("[RaceQuest] %s | %s", os.date("%H:%M:%S"), msg))
end

local lastSay = ""
local function say(txt)
    if txt == lastSay then return end
    lastSay = txt
    print("[HUB] race: " .. txt)
    if _G.StatusLabel then _G.StatusLabel.Text = txt end
end

local function seaIndex()
    local id = game.PlaceId
    if id == 2753915549 or id == 85211729168715 then return 1 end
    if id == 4442272183 or id == 79091703265657 then return 2 end
    return 3
end

-- ===== HELPERS =====
local function getRoot()
    local c = plr.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function dist(a, b)
    b = b or (getRoot() and getRoot().Position)
    if not a or not b then return 9e9 end
    if typeof(a) == "CFrame" then a = a.Position end
    if typeof(b) == "CFrame" then b = b.Position end
    return (a - b).Magnitude
end

local function hasItem(name)
    local c = plr.Character
    if c and c:FindFirstChild(name) then return true end
    local bp = plr:FindFirstChild("Backpack")
    return bp ~= nil and bp:FindFirstChild(name) ~= nil
end

local function beli()
    local ok, v = pcall(function() return plr.Data.Beli.Value end)
    if ok and type(v) == "number" then return v end
    return 0
end

local function inv(k1, k2)
    local ok, r = pcall(function() return CommF:InvokeServer(k1, k2) end)
    if ok then return r end
    return nil
end

local function ensureFloat()
    local char = plr.Character
    if not char then return end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BasePart") then v.CanCollide = false end
    end
    local head = char:FindFirstChild("Head")
    if head and not head:FindFirstChild("eltrul") then
        local bv = Instance.new("BodyVelocity")
        bv.Name = "eltrul"
        bv.MaxForce = Vector3.new(0, math.huge, 0)
        bv.Velocity = Vector3.zero
        bv.Parent = head
    end
end

-- ===== MOVEMENT (copy Auto Elite) =====
local MoveGoal = nil
local MoveSt = { lastDist = math.huge, lastImprove = 0, cap = 1000, nextRaise = 0, lastTick = nil }

local function cancelMove()
    MoveGoal = nil
    MoveSt.u, MoveSt.uGoal, MoveSt.prevCur = nil, nil, nil
    pcall(function()
        local c = plr.Character
        if not c then return end
        local h = c:FindFirstChildOfClass("Humanoid")
        if h and h.PlatformStand then h.PlatformStand = false end
        local r = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")
        local f = r and r:FindFirstChild("FloatForce")
        if f then f:Destroy() end
    end)
end

local function setMoveGoal(target)
    if not target then cancelMove() return end
    local root = getRoot()
    if not root then return end
    local cf = typeof(target) == "CFrame" and target or CFrame.new(target)
    cf = CFrame.new(cf.Position)
    local W = (cf.Position - root.Position).Magnitude
    ensureFloat()
    if W < 150 then
        cancelMove()
        root.CFrame = cf
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        return
    end
    if not MoveGoal or (MoveGoal.Position - cf.Position).Magnitude > 5 then
        MoveGoal = cf
        MoveSt.lastDist, MoveSt.lastImprove = W, tick()
    end
end

local function stepMove()
    if _G.HubAFKPause then return end -- anti-kick: nghi ngau nhien
    if not MoveGoal then return end
    local root = getRoot()
    if not root then cancelMove() return end
    local hum = root.Parent and root.Parent:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then cancelMove() return end
    if hum.Sit then hum.Sit = false end
    ensureFloat()
    pcall(sethiddenproperty, plr, "SimulationRadius", math.huge)
    if not hum.PlatformStand then hum.PlatformStand = true end
    if not root:FindFirstChild("FloatForce") then
        local fv = Instance.new("BodyVelocity")
        fv.Name = "FloatForce"
        fv.Velocity = Vector3.zero
        fv.MaxForce = Vector3.new(100000, 100000, 100000)
        fv.P = 10000
        fv.Parent = root
    end
    local now = tick()
    local dtx = now - (MoveSt.lastTick or now)
    MoveSt.lastTick = now
    dtx = math.min(math.max(dtx, 0), 0.1)
    if dtx <= 0 then return end
    local goalPos = MoveGoal.Position
    local cur = root.Position
    local d = (goalPos - cur).Magnitude
    if d < 5 then
        root.CFrame = MoveGoal
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        cancelMove()
        return
    end
    if not MoveSt.u or not MoveSt.uGoal or (MoveSt.uGoal - goalPos).Magnitude > 5 then
        MoveSt.u, MoveSt.uGoal = cur, goalPos
        MoveSt.lastDist, MoveSt.lastImprove = d, now
        MoveSt.prevCur = nil
    end
    local spd = 350
    if d > MoveSt.lastDist + 40 or (MoveSt.prevCur and (cur - MoveSt.prevCur).Magnitude > 40) then
        MoveSt.cap = math.max(math.min(MoveSt.cap, spd) * 0.7, 120)
        MoveSt.u = cur
        MoveSt.lastDist, MoveSt.lastImprove = d, now
    elseif d < MoveSt.lastDist - 5 then
        MoveSt.lastDist, MoveSt.lastImprove = d, now
    elseif now - MoveSt.lastImprove > 2.5 then
        cancelMove()
        return
    end
    MoveSt.prevCur = cur
    if now >= MoveSt.nextRaise then
        MoveSt.cap = math.min(MoveSt.cap * 1.08, spd)
        MoveSt.nextRaise = now + 1.5
    end
    local step = math.min(spd, MoveSt.cap) * dtx
    step = math.min(step, 18)
    local j = goalPos - MoveSt.u
    local jm = j.Magnitude
    if jm <= 0.05 or step >= jm then
        MoveSt.u = goalPos
    else
        MoveSt.u = MoveSt.u + j * (step / jm)
    end
    root.CFrame = CFrame.new(MoveSt.u)
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
end

-- ===== ATTACK (register M1 - copy Auto Elite) =====
local _atkOnly, _lastAtk = nil, 0

local function equipWeapon()
    local want = "Melee"
    pcall(function()
        local af = _G.AutoFarmNM
        if af and af.Config then want = af.Config.Weapon or "Melee" end
    end)
    local tip = want == "Fruit" and "Blox Fruit" or want
    local c = plr.Character
    if not c then return end
    local tool = c:FindFirstChildOfClass("Tool")
    if tool and tool.ToolTip == tip then return end
    local bp = plr:FindFirstChild("Backpack")
    if not bp then return end
    local hum = c:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip == tip then
            hum:EquipTool(t)
            return
        end
    end
end

local function buildHitTable(targets)
    local y = { [1] = nil, [2] = {}, [4] = "078da5141" }
    for _, L in pairs(targets) do
        pcall(function()
            if not y[1] then y[1] = L.Head or L.HumanoidRootPart end
            table.insert(y[2], { [1] = L, [2] = L.HumanoidRootPart })
            table.insert(y[2], L)
        end)
    end
    return y
end

local function attackStep()
    if not RaceQuest.Enabled then return end
    local now = tick()
    if now - _lastAtk < 0.05 then return end
    pcall(function()
        equipWeapon()
        local only = _atkOnly
        if only and (not only.Parent or not only:FindFirstChild("Humanoid")
            or only.Humanoid.Health <= 0) then
            only, _atkOnly = nil, nil
        end
        if not only then return end
        local d35 = dist(only.HumanoidRootPart.Position + Vector3.new(0, 35, 0))
        if d35 >= 150 then return end
        local y = buildHitTable({ only })
        if not y[1] then return end
        for _ = 1, 5 do
            RegisterAttack:FireServer(0.1)
            RegisterHit:FireServer(unpack(y))
        end
        _lastAtk = now
    end)
end

-- ===== FIND MOB / FLOWER / SPAWN =====
local function stripLv(n)
    return string.match(n, "^(.-)%s*%[") or n
end

local function findAlive(want)
    local root = getRoot()
    if not root then return nil end
    local best, bestD = nil, 9e9
    local function consider(m)
        if m:IsA("Model") and stripLv(m.Name) == want
            and m:FindFirstChild("Humanoid") and m:FindFirstChild("HumanoidRootPart")
            and m.Humanoid.Health > 0 then
            local d = (m.HumanoidRootPart.Position - root.Position).Magnitude
            if d < bestD then best, bestD = m, d end
        end
    end
    local function scan(folder)
        for _, m in ipairs(folder:GetChildren()) do
            if m:IsA("Model") then
                consider(m)
            elseif m:IsA("Folder") then
                scan(m)
            end
        end
    end
    pcall(function() scan(workspace.Enemies) end)
    return best
end

local function findFlower(k)
    local wf = nil
    pcall(function()
        wf = workspace:FindFirstChild("Flower" .. k) or workspace:FindFirstChild("Flower " .. k)
    end)
    if not wf then return nil end
    local cf = nil
    pcall(function()
        if wf:IsA("BasePart") then
            if wf.Transparency >= 1 then return end -- flower da lay/se bi an
            cf = wf.CFrame
        else
            cf = wf:GetPivot()
        end
    end)
    return cf
end

local function spawnPos(name)
    local pos = nil
    pcall(function()
        for _, v in ipairs(workspace._WorldOrigin.EnemySpawns:GetChildren()) do
            if v:IsA("BasePart") and string.find(v.Name, name, 1, true) then
                pos = v.Position
                break
            end
        end
    end)
    return pos
end

local function engage(m)
    _atkOnly = m
    local goal = m.HumanoidRootPart.Position + ((_G.AutoFarmNM and _G.AutoFarmNM.Config.Weapon == "Fruit") and Vector3.new(0, 5, 5) or Vector3.new(0, 20, 5))
    if dist(goal) < 8 then
        cancelMove()
    else
        setMoveGoal(goal)
    end
end

-- ===== NPC / WAYPOINT =====
local ALCH_NPC = CFrame.new(-2777.6001, 72.9661407, -3571.42285) -- Alchemist (3nn:13783)
local ZOMBIE_SPOT = CFrame.new(-5685.9233, 48.4801, -853.2372)   -- Zombie Island (message:2631)
local HUMAN_SPOTS = {                                             -- spawn Jeremy/Diamond/Orbitus (message:2666-2680)
    CFrame.new(2333.2092, 449.2427, 699.5129),
    CFrame.new(-1713.5590, 198.9955, -104.3158),
    CFrame.new(-2148.7568, 73.2783, -4304.4131),
}
local FLOWER_MOBS = { "Zombie", "Swan Pirate" } -- message:2603 Zombie / kaitun:1879 + 3nn:13732 Swan Pirate

local st = { humanIdx = 1, humanWait = 0, minkN = 0, travelAt = 0 }

-- ===== V2 FLOW =====
local function doV2(a)
    if beli() < 500000 then
        say(string.format("Race V2: can 500,000 Beli (hien %d)", beli()))
        cancelMove()
        return
    end
    if a == 0 then
        local d = dist(ALCH_NPC.Position)
        if d > 12 then
            say("Race V2: toi Alchemist nhan quest...")
            setMoveGoal(ALCH_NPC)
        else
            cancelMove()
            local r = inv("Alchemist", "2")
            dbg("accept -> " .. tostring(r), true)
            say("Race V2: nhan quest Alchemist")
        end
        return
    end
    if a == 1 then
        for k = 1, 3 do
            if not hasItem("Flower " .. k) then
                local cf = findFlower(k)
                if cf then
                    say("Race V2: lay Flower " .. k)
                    setMoveGoal(cf)
                    return
                end
            end
        end
        local mob = nil
        for _, n in ipairs(FLOWER_MOBS) do
            mob = findAlive(n)
            if mob then break end
        end
        if mob then
            say("Race V2: giet " .. mob.Name .. " cho Flower 3")
            engage(mob)
            return
        end
        local pos = nil
        for _, n in ipairs(FLOWER_MOBS) do
            pos = spawnPos(n)
            if pos then break end
        end
        say("Race V2: cho Flower 3 spawn...")
        setMoveGoal(pos and CFrame.new(pos) or ZOMBIE_SPOT)
        return
    end
    if a == 2 then
        cancelMove()
        local r = inv("Alchemist", "3")
        say("Race V2: turn in -> " .. tostring(r))
        return
    end
    say("Race V2: Alchemist status " .. tostring(a) .. " - cho...")
end

-- ===== V3 FLOW =====
local function doV3(w)
    if w == -1 or beli() < 2000000 then
        say(string.format("Race V3: can 2,000,000 Beli (hien %d)", beli()))
        cancelMove()
        return
    end
    if w == 0 then
        local r = inv("Wenlocktoad", "2")
        dbg("V3 accept -> " .. tostring(r), true)
        say("Race V3: nhan quest Wenlocktoad")
        return
    end
    if w == 2 then
        cancelMove()
        local r = inv("Wenlocktoad", "3")
        say("Race V3: hoan thanh -> " .. tostring(r))
        return
    end
    if w ~= 1 then
        say("Race V3: status " .. tostring(w) .. " - cho...")
        return
    end
    local race = ""
    pcall(function() race = tostring(plr.Data.Race.Value) end)
    if race == "Human" then
        local m = findAlive("Jeremy") or findAlive("Diamond") or findAlive("Orbitus")
        if m then
            say("Race V3: giet " .. m.Name)
            engage(m)
            return
        end
        if tick() - st.humanWait > 25 then
            st.humanWait = tick()
            st.humanIdx = st.humanIdx % #HUMAN_SPOTS + 1
        end
        say("Race V3: cho boss Human spawn...")
        setMoveGoal(HUMAN_SPOTS[st.humanIdx])
        return
    elseif race == "Rabbit" or race == "Mink" then
        local chest = nil
        local nCh = 0
        pcall(function()
            local cm = workspace:FindFirstChild("ChestModels")
            if cm then
                local ch = cm:GetChildren()
                nCh = #ch
                if nCh > 0 then chest = ch[(st.minkN % nCh) + 1] end
            end
        end)
        if chest and nCh > 0 then
            local pp = nil
            pcall(function() pp = chest.WorldPivot.Position end)
            if pp and dist(pp) > 12 then
                say(string.format("Race V3: mo ruong %d/30", st.minkN))
                setMoveGoal(pp)
            elseif pp then
                st.minkN = st.minkN + 1
                if st.minkN == 30 or (st.minkN > 30 and st.minkN % 10 == 0) then
                    local r = inv("Wenlocktoad", "3")
                    dbg("30 chests -> " .. tostring(r), true)
                end
            else
                say("Race V3: khong doc duoc WorldPivot ruong")
            end
            return
        end
        say("Race V3: khong tim thay ChestModels - cho...")
        return
    elseif race == "Shark" or race == "Fishman" then
        say("Race V3 Shark/Fishman: giet 1 Sea Beast (tu thuyen ra bien - chua tu dong)")
        cancelMove()
        return
    else
        say("Race V3 " .. race .. ": objective khong ho tro tu dong - xem huong dan")
        cancelMove()
        return
    end
end

-- ===== QUEST STEP =====
local function questStep()
    if seaIndex() ~= 2 then
        if tick() - st.travelAt > 25 then
            st.travelAt = tick()
            say("Race V2/V3 can Sea 2 -> TravelDressrosa (script tai lai sau teleport)")
            pcall(function() CommF:InvokeServer("TravelDressrosa") end)
        end
        return
    end
    local w = inv("Wenlocktoad", "1")
    local a = inv("Alchemist", "1")
    local char = plr.Character
    if char and char:FindFirstChild("RaceTransformed") then
        say("Race: da V4 (trial) - module nay chi ho tro V2/V3")
        cancelMove()
        return
    end
    if w == -2 then
        say("Race: da len V3 xong - tat Auto Neu Muon")
        cancelMove()
        return
    end
    if a == -2 then
        doV3(w)
        return
    end
    doV2(a)
end

-- ===== API =====
local connAtk, connMove, thrLoop, thrBypass, stepThread

function RaceQuest.Start()
    if RaceQuest.Enabled then
        dbg("already running", true)
        return
    end
    RaceQuest.Enabled = true
    RaceQuest.Status = "running"
    lastSay = ""
    dbg(string.format("START | Sea%d", seaIndex()), true)

    thrBypass = task.spawn(function()
        while RaceQuest.Enabled and task.wait(0.1) do
            pcall(function()
                if getRoot() then sethiddenproperty(plr, "SimulationRadius", math.huge) end
            end)
        end
    end)

    connMove = RunService.Heartbeat:Connect(function()
        if not RaceQuest.Enabled then return end
        pcall(stepMove)
    end)
    connAtk = RunService.Heartbeat:Connect(attackStep)

    thrLoop = task.spawn(function()
        local stuckN = 0
        while RaceQuest.Enabled and task.wait(1.5) do
            if stepThread and coroutine.status(stepThread) ~= "dead" then
                stuckN = stuckN + 1
                if stuckN >= 4 then
                    dbg("questStep stuck remote -> cancel", true)
                    pcall(task.cancel, stepThread)
                    stepThread, stuckN = nil, 0
                end
            else
                stuckN = 0
                stepThread = task.spawn(function() pcall(questStep) end)
            end
        end
        if stepThread then pcall(task.cancel, stepThread) stepThread = nil end
    end)
end

function RaceQuest.Stop()
    if not RaceQuest.Enabled then
        dbg("not running", true)
        return
    end
    RaceQuest.Enabled = false
    RaceQuest.Status = "idle"
    cancelMove()
    _atkOnly = nil
    if connAtk then connAtk:Disconnect() connAtk = nil end
    if connMove then connMove:Disconnect() connMove = nil end
    if thrLoop then task.cancel(thrLoop) thrLoop = nil end
    if thrBypass then task.cancel(thrBypass) thrBypass = nil end
    if stepThread then pcall(task.cancel, stepThread) stepThread = nil end
    dbg("STOP", true)
end
end)
if not okM then warn("[HUB] module RaceQuest load failed: " .. tostring(errM)) end
end
pcall(function() _G.RaceQuest.Config.Debug = false end)
pcall(function() _G.FarmObservation.Config.Hop = false end)

-- ============================================================
-- MODULE shared helpers cho AutoYama + AutoTushita (GI_ prefix)
-- Nguon: 3nn_main.lua.txt:16219 GetYama / 16327 GetTushita
--        vxeze2.lua:28363 / 28511, BananaHub Auto_Tushita
-- Movement/attack cop tu AutoElite (move kit state rieng tung module)
-- ============================================================
local function GI_hasTool(name)
    local c = plr.Character
    if c and c:FindFirstChild(name) then return true end
    local bp = plr:FindFirstChild("Backpack")
    return bp and bp:FindFirstChild(name) or false
end

local function GI_equipToolName(name)
    local c = plr.Character
    if not c then return end
    if c:FindFirstChild(name) then return end
    local bp = plr:FindFirstChild("Backpack")
    if not bp then return end
    local t = bp:FindFirstChild(name)
    if t and t:IsA("Tool") then
        local hum = c:FindFirstChildOfClass("Humanoid")
        if hum then hum:EquipTool(t) end
    end
end

local function GI_equipWeapon()
    -- theo Settings > Select Weapon (meo: FarmNM Config.Weapon)
    local want = "Melee"
    pcall(function()
        local af = _G.AutoFarmNM
        if af and af.Config and af.Config.Weapon then want = af.Config.Weapon end
    end)
    local tip = want == "Fruit" and "Blox Fruit" or want
    local c = plr.Character
    if not c then return end
    local tool = c:FindFirstChildOfClass("Tool")
    if tool and tool.ToolTip == tip then return end
    local bp = plr:FindFirstChild("Backpack")
    if not bp then return end
    local hum = c:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip == tip then
            hum:EquipTool(t)
            return
        end
    end
end

local function GI_buildHitTable(targets)
    local y = { [1] = nil, [2] = {}, [4] = "078da5141" }
    for _, L in pairs(targets) do
        pcall(function()
            if not y[1] then y[1] = L.Head or L.HumanoidRootPart end
            table.insert(y[2], { [1] = L, [2] = L.HumanoidRootPart })
            table.insert(y[2], L)
        end)
    end
    return y
end

local function GI_makeMoveKit(mod)
    local kit = {}
    local MoveGoal = nil
    local MoveSt = { lastDist = math.huge, lastImprove = 0, cap = 1000, nextRaise = 0, lastTick = nil }

    function kit.getRoot()
        local c = plr.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end

    function kit.dist(a, b)
        b = b or (kit.getRoot() and kit.getRoot().Position)
        if not a or not b then return 9e9 end
        if typeof(a) == "CFrame" then a = a.Position end
        if typeof(b) == "CFrame" then b = b.Position end
        return (a - b).Magnitude
    end

    function kit.ensureFloat()
        local char = plr.Character
        if not char then return end
        for _, v in ipairs(char:GetDescendants()) do
            if v:IsA("BasePart") then v.CanCollide = false end
        end
        local head = char:FindFirstChild("Head")
        if head and not head:FindFirstChild("eltrul") then
            local bv = Instance.new("BodyVelocity")
            bv.Name = "eltrul"
            bv.MaxForce = Vector3.new(0, math.huge, 0)
            bv.Velocity = Vector3.zero
            bv.Parent = head
        end
    end

    function kit.cancelMove()
        MoveGoal = nil
        MoveSt.u, MoveSt.uGoal, MoveSt.prevCur = nil, nil, nil
        pcall(function()
            local c = plr.Character
            if not c then return end
            local h = c:FindFirstChildOfClass("Humanoid")
            if h and h.PlatformStand then h.PlatformStand = false end
            local r = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")
            local f = r and r:FindFirstChild("FloatForce")
            if f then f:Destroy() end
        end)
    end

    function kit.setMoveGoal(target)
        if not target then kit.cancelMove() return end
        local root = kit.getRoot()
        if not root then return end
        local cf = typeof(target) == "CFrame" and target or CFrame.new(target)
        cf = CFrame.new(cf.Position)
        local W = (cf.Position - root.Position).Magnitude
        kit.ensureFloat()
        if W < 150 then
            kit.cancelMove()
            root.CFrame = cf
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            return
        end
        if not MoveGoal or (MoveGoal.Position - cf.Position).Magnitude > 5 then
            MoveGoal = cf
            MoveSt.lastDist, MoveSt.lastImprove = W, tick()
        end
    end

    function kit.stepMove()
        if _G.HubAFKPause then return end
        if not MoveGoal then return end
        local root = kit.getRoot()
        if not root then kit.cancelMove() return end
        local hum = root.Parent and root.Parent:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then kit.cancelMove() return end
        if hum.Sit then hum.Sit = false end
        kit.ensureFloat()
        pcall(sethiddenproperty, plr, "SimulationRadius", math.huge)
        if not hum.PlatformStand then hum.PlatformStand = true end
        if not root:FindFirstChild("FloatForce") then
            local fv = Instance.new("BodyVelocity")
            fv.Name = "FloatForce"
            fv.Velocity = Vector3.zero
            fv.MaxForce = Vector3.new(100000, 100000, 100000)
            fv.P = 10000
            fv.Parent = root
        end
        local now = tick()
        local dtx = now - (MoveSt.lastTick or now)
        MoveSt.lastTick = now
        dtx = math.min(math.max(dtx, 0), 0.1)
        if dtx <= 0 then return end
        local goalPos = MoveGoal.Position
        local cur = root.Position
        local d = (goalPos - cur).Magnitude
        if d < 5 then
            root.CFrame = MoveGoal
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            kit.cancelMove()
            return
        end
        if not MoveSt.u or not MoveSt.uGoal or (MoveSt.uGoal - goalPos).Magnitude > 5 then
            MoveSt.u, MoveSt.uGoal = cur, goalPos
            MoveSt.lastDist, MoveSt.lastImprove = d, now
            MoveSt.prevCur = nil
        end
        local spd = (mod.Config and mod.Config.Speed) or 350
        if d > MoveSt.lastDist + 40 or (MoveSt.prevCur and (cur - MoveSt.prevCur).Magnitude > 40) then
            MoveSt.cap = math.max(math.min(MoveSt.cap, spd) * 0.7, 120)
            MoveSt.u = cur
            MoveSt.lastDist, MoveSt.lastImprove = d, now
        elseif d < MoveSt.lastDist - 5 then
            MoveSt.lastDist, MoveSt.lastImprove = d, now
        elseif now - MoveSt.lastImprove > 2.5 then
            kit.cancelMove()
            return
        end
        MoveSt.prevCur = cur
        if now >= MoveSt.nextRaise then
            MoveSt.cap = math.min(MoveSt.cap * 1.08, spd)
            MoveSt.nextRaise = now + 1.5
        end
        local step = math.min(spd, MoveSt.cap) * dtx
        step = math.min(step, 18)
        local j = goalPos - MoveSt.u
        local jm = j.Magnitude
        if jm <= 0.05 or step >= jm then
            MoveSt.u = goalPos
        else
            MoveSt.u = MoveSt.u + j * (step / jm)
        end
        root.CFrame = CFrame.new(MoveSt.u)
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end

    return kit
end

local function GI_makeAttack(mod, kit)
    local lastAtk = 0
    return function()
        if not mod.Enabled or not mod.Config.Attack then return end
        local now = tick()
        if now - lastAtk < 0.05 then return end
        pcall(function()
            GI_equipWeapon()
            local only = mod._atkOnly
            if only and (not only.Parent or not only:FindFirstChild("Humanoid")
                or only.Humanoid.Health <= 0) then
                only, mod._atkOnly = nil, nil
            end
            if not only then return end
            local d35 = kit.dist(only.HumanoidRootPart.Position + Vector3.new(0, 35, 0))
            if d35 >= 150 then return end
            local y = GI_buildHitTable({ only })
            if not y[1] then return end
            for _ = 1, 5 do
                RegisterAttack:FireServer(0.1)
                RegisterHit:FireServer(unpack(y))
            end
            lastAtk = now
        end)
    end
end

-- ============================================================
-- MODULE AutoYama - SealedKatana waterfall Hydra Island
-- Flow: progress < 30 -> farm elite inline (nhan quest + kill)
--       progress >= 30 -> bay waterfall -> kill Ghost -> click katana
-- API: _G.AutoYama { Enabled, Status, Config, Start, Stop }
-- ============================================================
do local okM, errM = pcall(function()

local AutoYama = {
    Enabled = false,
    Status = "idle",
    Config = {
        FarmElite = true,   -- progress < 30: tu nhan quest + kill elite (khong hop)
        Attack = true,
        Speed = 350,
        Debug = true,
    },
    _atkOnly = nil,
}
_G.AutoYama = AutoYama

local ELITES = { "Tyrant of the Skies", "Diablo", "Urban", "Deandre" }

local lastDbg = 0
local function dbg(msg, force)
    if not AutoYama.Config.Debug then return end
    local now = tick()
    if not force and now - lastDbg < 2 then return end
    lastDbg = now
    print(string.format("[AutoYama] %s | %s", os.date("%H:%M:%S"), msg))
end

local function seaIndex()
    local id = game.PlaceId
    if id == 2753915549 or id == 85211729168715 then return 1 end
    if id == 4442272183 or id == 79091703265657 then return 2 end
    return 3
end
local Sea = seaIndex()

local lastStatus = ""
local function setStatus(txt)
    if txt == lastStatus then return end
    lastStatus = txt
    if _G.StatusLabel then _G.StatusLabel.Text = txt end
end

local kitA = GI_makeMoveKit(AutoYama)
local attackFn = GI_makeAttack(AutoYama, kitA)

local function getProgress()
    local ok, p = pcall(function() return CommF:InvokeServer("EliteHunter", "Progress") end)
    if ok and type(p) == "number" then return p end
    return 0
end

-- quest event (copy AutoElite: nhan trang thai quest tu server, khong phu thuoc GUI)
local curQuestMob = ""
pcall(function()
    Remotes.QuestUpdate.OnClientEvent:Connect(function(data)
        if type(data) == "table" and data.Progress then
            local k = next(data.Progress)
            curQuestMob = k and tostring(k) or ""
        else
            curQuestMob = ""
        end
    end)
end)

local function questInfo()
    if curQuestMob ~= "" then return true, curQuestMob end
    local vis = false
    pcall(function()
        local main = plr:FindFirstChild("PlayerGui") and plr.PlayerGui:FindFirstChild("Main")
        local q = main and main:FindFirstChild("Quest")
        vis = (q and q.Visible) == true
    end)
    if not vis then return false, "" end
    local title = ""
    pcall(function()
        local q = plr.PlayerGui.Main.Quest
        title = tostring(q.Container.QuestTitle.Title.Text or "")
    end)
    return true, title
end

local function titleElite(title)
    if title == "" then return nil end
    for _, n in ipairs(ELITES) do
        if string.find(title, n, 1, true) then return n end
    end
    return nil
end

local function stripLv(n)
    return string.match(n, "^(.-)%s*%[") or n
end
local function matchElite(n)
    return table.find(ELITES, stripLv(n)) ~= nil
end

local rsPos, rsName = nil, nil
local function findElite(want)
    local root = kitA.getRoot()
    if not root then return nil end
    local best, bestD = nil, 9e9
    local function consider(m)
        if m:FindFirstChild("Humanoid") and m:FindFirstChild("HumanoidRootPart")
            and m.Humanoid.Health > 0 then
            local d = (m.HumanoidRootPart.Position - root.Position).Magnitude
            if (not want or stripLv(m.Name) == want) and d < bestD then
                best, bestD = m, d
            end
        end
    end
    local function scan(container)
        for _, m in ipairs(container:GetChildren()) do
            if m:IsA("Model") and matchElite(m.Name) then
                consider(m)
            end
        end
    end
    scan(workspace.Enemies)
    for _, f in ipairs(workspace.Enemies:GetChildren()) do
        if f:IsA("Folder") then scan(f) end
    end
    rsPos, rsName = nil, nil
    pcall(function()
        for _, m in ipairs(RS:GetChildren()) do
            if m:IsA("Model") and matchElite(m.Name)
                and m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0
                and m:FindFirstChild("HumanoidRootPart") then
                local p = m.HumanoidRootPart.Position
                if p.Magnitude > 10 and p.Magnitude < 100000 then
                    rsPos, rsName = p, stripLv(m.Name)
                end
            end
        end
    end)
    return best, bestD
end

local function getEliteSpawnPos(name)
    if not name then return nil end
    local pos = nil
    pcall(function()
        for _, v in ipairs(workspace._WorldOrigin.EnemySpawns:GetChildren()) do
            if v:IsA("BasePart") and string.find(v.Name, name, 1, true) then
                pos = v.Position
                break
            end
        end
    end)
    return pos
end

local lastStream = 0
local function streamAround(pos)
    if not pos then return end
    if tick() - lastStream < 4 then return end
    lastStream = tick()
    task.spawn(function()
        pcall(function()
            plr:RequestStreamAroundAsync(pos, 8)
        end)
    end)
end

-- elite farm inline (rut gon AutoElite step - khong hop, khong co toggle)
local lastTurn, lastReroll = 0, 0
local function eliteFarmStep()
    local prog = getProgress()
    if prog >= 30 then return end
    local vis, title = questInfo()
    if not vis then
        AutoYama._atkOnly = nil
        kitA.cancelMove()
        if tick() - lastTurn >= 2 then
            lastTurn = tick()
            local resp
            pcall(function() resp = CommF:InvokeServer("EliteHunter") end)
            if type(resp) == "string" and string.find(resp, "I don't have anything", 1, true) then
                dbg("EliteHunter tra 'I don't have anything' -> doi respawn quest")
            else
                dbg("nhan quest elite resp=" .. tostring(resp))
            end
        end
        setStatus(string.format("Yama: elite %d/30 - nhan quest", prog))
        return
    end
    local want = titleElite(title)
    if want == nil and title ~= "" then
        -- quest khac (mob thuong) -> huy + nhan lai cho co quest elite
        AutoYama._atkOnly = nil
        kitA.cancelMove()
        if tick() - lastReroll >= 3 then
            lastReroll = tick()
            pcall(function() CommF:InvokeServer("AbandonQuest") end)
            pcall(function() CommF:InvokeServer("EliteHunter") end)
            dbg("quest \"" .. title .. "\" khong phai elite -> nhan lai")
        end
        setStatus("Yama: re-roll quest")
        return
    end
    local elite, d = findElite(want)
    if not elite then
        AutoYama._atkOnly = nil
        setStatus(string.format("Yama: elite %d/30 - cho spawn %s", prog, want or "~"))
        local sp = nil
        if rsPos and rsName == want then
            sp = rsPos
        else
            sp = getEliteSpawnPos(want)
        end
        streamAround(sp)
        if sp then
            if kitA.dist(sp) > 15 then
                kitA.setMoveGoal(sp + Vector3.new(0, 20, 5))
            else
                kitA.cancelMove()
            end
        else
            kitA.cancelMove()
        end
        return
    end
    AutoYama._atkOnly = elite
    setStatus(string.format("Yama: elite %d/30 - %s", prog, elite.Name))
    local goal = elite.HumanoidRootPart.Position + ((_G.AutoFarmNM and _G.AutoFarmNM.Config.Weapon == "Fruit") and Vector3.new(0, 5, 5) or Vector3.new(0, 20, 5))
    if kitA.dist(goal) < 8 then
        kitA.cancelMove()
        dbg(string.format("danh %s (%.0f studs)", elite.Name, d))
    else
        kitA.setMoveGoal(goal)
    end
end

-- ===== YAMA OBJECTS =====
local function findSealedKatana()
    local map = workspace:FindFirstChild("Map")
    local wf = map and map:FindFirstChild("Waterfall")
    return wf and wf:FindFirstChild("SealedKatana")
end

local function findGhost()
    local en = workspace:FindFirstChild("Enemies")
    if not en then return nil end
    for _, m in ipairs(en:GetChildren()) do
        if m:IsA("Model") and string.find(m.Name, "Ghost", 1, true)
            and m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0
            and m:FindFirstChild("HumanoidRootPart") then
            return m
        end
    end
    return nil
end

local function clickKatana(katana)
    local hb = katana:FindFirstChild("Hitbox")
    if hb then
        local cd = hb:FindFirstChild("ClickDetector")
        if cd then pcall(fireclickdetector, cd) return true end
    end
    local hd = katana:FindFirstChild("Handle")
    if hd then
        local cd2 = hd:FindFirstChild("ClickDetector")
        if cd2 then pcall(fireclickdetector, cd2) return true end
    end
    local cd3 = katana:FindFirstChildWhichIsA("ClickDetector", true)
    if cd3 then pcall(fireclickdetector, cd3) return true end
    return false
end

-- ===== YAMA STEP =====
local lastClick = 0
local function yamaStep()
    if Sea ~= 3 then
        setStatus("Yama: can Sea 3")
        return
    end
    if GI_hasTool("Yama") then
        setStatus("Yama: co Yama - done")
        dbg("has Yama -> done", true)
        AutoYama.Stop()
        return
    end
    local prog = getProgress()
    if prog < 30 then
        if AutoYama.Config.FarmElite then
            eliteFarmStep()
        else
            AutoYama._atkOnly = nil
            kitA.cancelMove()
            setStatus(string.format("Yama: elite %d/30 - bat Auto Elite Hunter hoac bat tay farm", prog))
        end
        return
    end
    -- progress >= 30 -> waterfall
    AutoYama._atkOnly = nil
    local katana = findSealedKatana()
    if not katana then
        setStatus("Yama: bay waterfall")
        kitA.setMoveGoal(CFrame.new(5251.9, 17.18, 453.6))
        return
    end
    local pivot = nil
    pcall(function() pivot = katana.WorldPivot end)
    if not pivot then
        pcall(function() pivot = katana:GetModelCFrame().Position end)
    end
    if pivot and kitA.dist(pivot) > 50 then
        setStatus("Yama: toi katana")
        kitA.setMoveGoal(CFrame.new(pivot))
        return
    end
    local ghost = findGhost()
    if ghost then
        AutoYama._atkOnly = ghost
        setStatus("Yama: kill Ghost")
        local goal = ghost.HumanoidRootPart.Position + Vector3.new(0, 20, 5)
        if kitA.dist(goal) < 8 then
            kitA.cancelMove()
        else
            kitA.setMoveGoal(goal)
        end
        return
    end
    AutoYama._atkOnly = nil
    setStatus("Yama: click katana")
    if tick() - lastClick >= 1 then
        lastClick = tick()
        local okc = clickKatana(katana)
        if not okc then dbg("khong tim thay ClickDetector tren SealedKatana", true) end
    end
end

-- ===== YAMA API =====
local connAtk, connMove, thrLoop, thrBypass, yamaThread

function AutoYama.Start()
    if AutoYama.Enabled then
        dbg("already running", true)
        return
    end
    AutoYama.Enabled = true
    AutoYama.Status = "running"
    dbg(string.format("START | Sea%d", Sea), true)

    thrBypass = task.spawn(function()
        while AutoYama.Enabled and task.wait(0.1) do
            pcall(function()
                if kitA.getRoot() then sethiddenproperty(plr, "SimulationRadius", math.huge) end
            end)
        end
    end)

    connMove = RunService.Heartbeat:Connect(function()
        if not AutoYama.Enabled then return end
        pcall(kitA.stepMove)
    end)
    connAtk = RunService.Heartbeat:Connect(attackFn)

    thrLoop = task.spawn(function()
        local stuckN = 0
        while AutoYama.Enabled and task.wait(1) do
            if yamaThread and coroutine.status(yamaThread) ~= "dead" then
                stuckN = stuckN + 1
                if stuckN >= 5 then
                    dbg("yamaStep stuck remote -> cancel", true)
                    pcall(task.cancel, yamaThread)
                    yamaThread, stuckN = nil, 0
                end
            else
                stuckN = 0
                yamaThread = task.spawn(function() pcall(yamaStep) end)
            end
        end
        if yamaThread then pcall(task.cancel, yamaThread) yamaThread = nil end
    end)
end

function AutoYama.Stop()
    pcall(function()
        local c = plr.Character
        if c then
            local head = c:FindFirstChild("Head")
            local e = head and head:FindFirstChild("eltrul")
            if e then e:Destroy() end
            local r = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")
            local f = r and r:FindFirstChild("FloatForce")
            if f then f:Destroy() end
            local h = c:FindFirstChildOfClass("Humanoid")
            if h and h.PlatformStand then h.PlatformStand = false end
            for _, v in ipairs(c:GetDescendants()) do
                if v:IsA("BasePart") then v.CanCollide = true end
            end
        end
    end)
    if not AutoYama.Enabled then
        dbg("not running", true)
        return
    end
    AutoYama.Enabled = false
    AutoYama.Status = "idle"
    kitA.cancelMove()
    AutoYama._atkOnly = nil
    if connAtk then connAtk:Disconnect() connAtk = nil end
    if connMove then connMove:Disconnect() connMove = nil end
    if thrLoop then task.cancel(thrLoop) thrLoop = nil end
    if thrBypass then task.cancel(thrBypass) thrBypass = nil end
    if yamaThread then pcall(task.cancel, yamaThread) yamaThread = nil end
    dbg("STOP", true)
end

end)
if not okM then warn("[HUB] module AutoYama load failed: " .. tostring(errM)) end
end
pcall(function() _G.AutoYama.Config.Debug = true end)

-- ============================================================
-- MODULE AutoTushita - waterfall gate (rip_indra) + 5 torch + Longma
-- Flow: TushitaProgress.OpenedDoor -> kill Longma
--       chua mo -> hitbox TouchInterest? -> Holy Torch -> light 5 torch
--       hitbox khong touch -> rip_indra chua spawn (hint)
-- API: _G.AutoTushita { Enabled, Status, Config, Start, Stop }
-- ============================================================
do local okM, errM = pcall(function()

local AutoTushita = {
    Enabled = false,
    Status = "idle",
    Config = {
        UseRemoteTorch = true,    -- invoke TushitaProgress "Torch" 1..5 (3nn method)
        UsePhysicalTorch = false, -- bay lan luot Holy Torch path (BananaHub) roi invoke
        HintRipIndra = true,
        Attack = true,
        Speed = 350,
        Debug = true,
    },
    _atkOnly = nil,
}
_G.AutoTushita = AutoTushita

-- BananaHub Holy Torch path (chua verify in-game - chi dung khi UsePhysicalTorch)
local TORCH_PATH = {
    Vector3.new(5148.036, 162.352, 910.548),
    Vector3.new(-10752, 417, -9366),
    Vector3.new(-11672, 334, -9474),
    Vector3.new(-12132, 521, -10655),
    Vector3.new(-13336, 486, -6985),
    Vector3.new(-13489, 332, -7925),
}

local lastDbg = 0
local function dbg(msg, force)
    if not AutoTushita.Config.Debug then return end
    local now = tick()
    if not force and now - lastDbg < 2 then return end
    lastDbg = now
    print(string.format("[AutoTushita] %s | %s", os.date("%H:%M:%S"), msg))
end

local function seaIndex()
    local id = game.PlaceId
    if id == 2753915549 or id == 85211729168715 then return 1 end
    if id == 4442272183 or id == 79091703265657 then return 2 end
    return 3
end
local Sea = seaIndex()

local lastStatus = ""
local function setStatus(txt)
    if txt == lastStatus then return end
    lastStatus = txt
    if _G.StatusLabel then _G.StatusLabel.Text = txt end
end

local kitT = GI_makeMoveKit(AutoTushita)
local attackFn = GI_makeAttack(AutoTushita, kitT)

local function getProgress()
    local ok, r = pcall(function() return CommF:InvokeServer("TushitaProgress") end)
    if ok then return r end
    return nil
end

local function findHitbox()
    local hb = nil
    local map = workspace:FindFirstChild("Map")
    local wf = map and map:FindFirstChild("Waterfall")
    if wf then
        local im = wf:FindFirstChild("IslandModel")
        if im then hb = im:FindFirstChild("Hitbox", true) end
    end
    if hb then return hb end
    -- fallback getnilinstances (model xa chua replicate -> nam o nil)
    pcall(function()
        local pos = Vector3.new(5713.537, 38.383, 255.202)
        for _, v in ipairs(getnilinstances()) do
            if v.Name == "Hitbox" and v:IsA("BasePart") and (v.Position - pos).Magnitude < 5 then
                hb = v
                break
            end
        end
    end)
    return hb
end

local function findUnlitTorch()
    local map = workspace:FindFirstChild("Map")
    local turtle = map and map:FindFirstChild("Turtle")
    local qt = turtle and turtle:FindFirstChild("QuestTorches")
    if not qt then return nil, nil end
    for i = 1, 5 do
        local t = qt:FindFirstChild("Torch" .. i)
        local particles = t and t:FindFirstChild("Particles")
        local main = particles and particles:FindFirstChild("Main")
        if main and not main.Enabled then return t, i end
    end
    return nil, nil
end

local function findLongma()
    local en = workspace:FindFirstChild("Enemies")
    if not en then return nil end
    for _, m in ipairs(en:GetChildren()) do
        if m:IsA("Model") and string.find(m.Name, "Longma", 1, true)
            and m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0
            and m:FindFirstChild("HumanoidRootPart") then
            return m
        end
    end
    return nil
end

local lastStream = 0
local function streamAround(pos)
    if not pos then return end
    if tick() - lastStream < 4 then return end
    lastStream = tick()
    task.spawn(function()
        pcall(function()
            plr:RequestStreamAroundAsync(pos, 8)
        end)
    end)
end

local lightBusy = false
local function startLightSession()
    -- chay rieng khoi tushThread: watchdog 5s chi huy step block, session torch can chay dai
    if lightBusy then return end
    lightBusy = true
    task.spawn(function()
        pcall(function()
            if AutoTushita.Config.UseRemoteTorch then
                for i = 1, 5 do
                    if not AutoTushita.Enabled then break end
                    pcall(function() CommF:InvokeServer("TushitaProgress", "Torch", i) end)
                    task.wait(0.3)
                end
                task.wait(1)
                dbg("light torch remote x5 xong - recheck OpenedDoor")
            elseif AutoTushita.Config.UsePhysicalTorch then
                for _, c in ipairs(TORCH_PATH) do
                    if not AutoTushita.Enabled then break end
                    local tries = 0
                    while kitT.dist(c) > 10 and AutoTushita.Enabled and tries < 150 do
                        tries = tries + 1
                        kitT.setMoveGoal(c)
                        task.wait(0.1)
                    end
                    if not AutoTushita.Enabled then break end
                    kitT.cancelMove()
                    task.wait(0.7)
                    dbg(string.format("den vi tri torch %.0f %.0f %.0f", c.X, c.Y, c.Z))
                end
                if AutoTushita.Enabled then
                    for i = 1, 5 do
                        pcall(function() CommF:InvokeServer("TushitaProgress", "Torch", i) end)
                        task.wait(0.3)
                    end
                    task.wait(1)
                    dbg("physical path xong - recheck OpenedDoor")
                end
            end
        end)
        lightBusy = false
    end)
end

local lastRemoteShot = 0

-- ===== TUSHITA STEP =====
local function tushitaStep()
    if Sea ~= 3 then
        setStatus("Tushita: can Sea 3")
        return
    end
    if GI_hasTool("Tushita") then
        setStatus("Tushita: co Tushita - done")
        dbg("has Tushita -> done", true)
        AutoTushita.Stop()
        return
    end
    local resp = getProgress()
    if resp and resp.OpenedDoor then
        local longma = findLongma()
        if longma then
            AutoTushita._atkOnly = longma
            setStatus("Tushita: kill Longma")
            local goal = longma.HumanoidRootPart.Position + Vector3.new(0, 20, 5)
            if kitT.dist(goal) < 8 then
                kitT.cancelMove()
            else
                kitT.setMoveGoal(goal)
            end
        else
            AutoTushita._atkOnly = nil
            setStatus("Tushita: cho Longma spawn")
            kitT.cancelMove()
            streamAround(Vector3.new(5713.5, 38.4, 255.2))
        end
        return
    end
    -- chua mo cua
    AutoTushita._atkOnly = nil
    local hb = findHitbox()
    if not hb then
        setStatus("Tushita: bay gate entrance")
        kitT.setMoveGoal(CFrame.new(5677.541, 28.533, 357.948))
        return
    end
    if not hb:FindFirstChild("TouchInterest") then
        if AutoTushita.Config.HintRipIndra then
            setStatus("Tushita: can rip_indra (God's Chalice + Summon)")
            dbg("hitbox khong TouchInterest -> rip_indra chua spawn", true)
        end
        task.wait(5)
        return
    end
    -- TouchInterest co = gate mo -> can Holy Torch
    GI_equipToolName("Holy Torch")
    if not GI_hasTool("Holy Torch") then
        setStatus("Tushita: vao gate tim Holy Torch")
        kitT.setMoveGoal(hb.CFrame)
        return
    end
    local unlit, idx = findUnlitTorch()
    if unlit then
        setStatus(string.format("Tushita: light torch %d/5", idx or 0))
        startLightSession()
    elseif not AutoTushita.Config.UseRemoteTorch and not AutoTushita.Config.UsePhysicalTorch then
        setStatus("Tushita: bat Remote Torch hoac Physical Torch")
        task.wait(2)
    else
        local map = workspace:FindFirstChild("Map")
        local turtle = map and map:FindFirstChild("Turtle")
        local qt = turtle and turtle:FindFirstChild("QuestTorches")
        if qt then
            setStatus("Tushita: 5/5 torch - cho OpenedDoor")
            task.wait(2)
        else
            -- QuestTorches chua replicate: bay toi Turtle + fire remote theo chu ky (throttle 6s)
            setStatus("Tushita: bay Floating Turtle (QuestTorches chua load)")
            kitT.setMoveGoal(Vector3.new(-12008, 339, -9179))
            streamAround(Vector3.new(-12008, 339, -9179))
            if AutoTushita.Config.UseRemoteTorch and tick() - lastRemoteShot >= 6 then
                lastRemoteShot = tick()
                dbg("QuestTorches chua load -> fire remote throttle")
                startLightSession()
            end
        end
    end
end

-- ===== TUSHITA API =====
local connAtk, connMove, thrLoop, thrBypass, tushThread

function AutoTushita.Start()
    if AutoTushita.Enabled then
        dbg("already running", true)
        return
    end
    AutoTushita.Enabled = true
    AutoTushita.Status = "running"
    dbg(string.format("START | Sea%d", Sea), true)

    thrBypass = task.spawn(function()
        while AutoTushita.Enabled and task.wait(0.1) do
            pcall(function()
                if kitT.getRoot() then sethiddenproperty(plr, "SimulationRadius", math.huge) end
            end)
        end
    end)

    connMove = RunService.Heartbeat:Connect(function()
        if not AutoTushita.Enabled then return end
        pcall(kitT.stepMove)
    end)
    connAtk = RunService.Heartbeat:Connect(attackFn)

    thrLoop = task.spawn(function()
        local stuckN = 0
        while AutoTushita.Enabled and task.wait(1) do
            if tushThread and coroutine.status(tushThread) ~= "dead" then
                stuckN = stuckN + 1
                if stuckN >= 5 then
                    dbg("tushitaStep stuck remote -> cancel", true)
                    pcall(task.cancel, tushThread)
                    tushThread, stuckN = nil, 0
                end
            else
                stuckN = 0
                tushThread = task.spawn(function() pcall(tushitaStep) end)
            end
        end
        if tushThread then pcall(task.cancel, tushThread) tushThread = nil end
    end)
end

function AutoTushita.Stop()
    pcall(function()
        local c = plr.Character
        if c then
            local head = c:FindFirstChild("Head")
            local e = head and head:FindFirstChild("eltrul")
            if e then e:Destroy() end
            local r = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")
            local f = r and r:FindFirstChild("FloatForce")
            if f then f:Destroy() end
            local h = c:FindFirstChildOfClass("Humanoid")
            if h and h.PlatformStand then h.PlatformStand = false end
            for _, v in ipairs(c:GetDescendants()) do
                if v:IsA("BasePart") then v.CanCollide = true end
            end
        end
    end)
    if not AutoTushita.Enabled then
        dbg("not running", true)
        return
    end
    AutoTushita.Enabled = false
    AutoTushita.Status = "idle"
    kitT.cancelMove()
    AutoTushita._atkOnly = nil
    if connAtk then connAtk:Disconnect() connAtk = nil end
    if connMove then connMove:Disconnect() connMove = nil end
    if thrLoop then task.cancel(thrLoop) thrLoop = nil end
    if thrBypass then task.cancel(thrBypass) thrBypass = nil end
    if tushThread then pcall(task.cancel, tushThread) tushThread = nil end
    dbg("STOP", true)
end

end)
if not okM then warn("[HUB] module AutoTushita load failed: " .. tostring(errM)) end
end
pcall(function() _G.AutoTushita.Config.UseRemoteTorch = true end)
pcall(function() _G.AutoTushita.Config.HintRipIndra = true end)

-- ==== hub: only one movement module runs at a time (Start wrapped) ====
local FARM2_TOGGLES = {}
local hubFarmStopped
local FARM2_MOVEMENT = {
    KillMob = function() pcall(function() _G.KillMob.Stop() end) end,
    KillBoss = function() pcall(function() _G.KillBoss.Stop() end) end,
    AutoKillBoss = function() pcall(function() _G.AutoKillBoss.Stop() end) end,
    AutoElite = function() pcall(function() _G.AutoElite.Stop() end) end,
    AutoFishing = function() pcall(function() _G.AutoFishing.Stop() end) end,
    AutoChest = function() pcall(function() _G.AutoChest.Stop() end) end,
    AutoBerry = function() pcall(function() _G.AutoBerry.Stop() end) end,
    FarmObservation = function() pcall(function() _G.FarmObservation.Stop() end) end,
    DevilFruit = function() pcall(function() _G.DevilFruit.Stop() end) end,
    AutoRaid = function() pcall(function() _G.AutoRaid.Stop() end) end,
    RaceQuest = function() pcall(function() _G.RaceQuest.Stop() end) end,
    AutoYama = function() pcall(function() _G.AutoYama.Stop() end) end,
    AutoTushita = function() pcall(function() _G.AutoTushita.Stop() end) end,
    AutoFarm = function() pcall(function() _G.AutoFarmNM.Stop() end) end,
}
local function hubStopMovement(except)
    print("[HUB] chi chay 1 module di chuyen: " .. tostring(except) .. " -> tu tat cac farm khac")
    for name, stopFn in pairs(FARM2_MOVEMENT) do
        if name ~= except then pcall(stopFn) end
    end
    if except ~= "AutoFarm" and hubFarmStopped then pcall(hubFarmStopped) end
    for name, t in pairs(FARM2_TOGGLES) do
        if name ~= except and t.Set then
            pcall(function() t.Set(false, true) end)
        end
    end
end
local function hubWrapStart(name, mod)
    if type(mod) ~= "table" or type(mod.Start) ~= "function" or mod._hubWrapped then return end
    local orig = mod.Start
    mod.Start = function(...)
        hubStopMovement(name)
        return orig(...)
    end
    mod._hubWrapped = true
end
hubWrapStart("KillMob", _G.KillMob)
hubWrapStart("KillBoss", _G.KillBoss)
hubWrapStart("AutoKillBoss", _G.AutoKillBoss)
hubWrapStart("AutoElite", _G.AutoElite)
hubWrapStart("AutoFishing", _G.AutoFishing)
hubWrapStart("AutoChest", _G.AutoChest)
hubWrapStart("AutoBerry", _G.AutoBerry)
hubWrapStart("FarmObservation", _G.FarmObservation)
hubWrapStart("DevilFruit", _G.DevilFruit)
hubWrapStart("AutoRaid", _G.AutoRaid)
hubWrapStart("RaceQuest", _G.RaceQuest)
hubWrapStart("AutoYama", _G.AutoYama)
hubWrapStart("AutoTushita", _G.AutoTushita)
hubWrapStart("AutoFarm", _G.AutoFarmNM)
-- ========================================================
-- UI MAKE BY N – Liquid Glass + macOS Window Controls + Bubble Minimize
-- ========================================================
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local CoreGui = (function()
	local function usable(inst)
		return inst ~= nil and pcall(function() return inst:FindFirstChild("LiquidGlassUI") end)
	end
	local ok, h = pcall(function() return gethui and gethui() end)
	if ok and usable(h) then return h end
	ok, h = pcall(function() return game:GetService("CoreGui") end)
	if ok and usable(h) then return h end
	return LocalPlayer:WaitForChild("PlayerGui")
end)()

if CoreGui:FindFirstChild("LiquidGlassUI") then
	CoreGui.LiquidGlassUI:Destroy()
end

print("[HUB] ck6: CoreGui resolve OK")
-- ===================== SHARED STATE =====================
_G.Hub = _G.Hub or {}
_G.Hub.UI = "SCRIPT HUB N"
-- ===================== LIQUID GLASS COLORS =====================
local C = {
	Glass = Color3.fromRGB(48, 60, 82),
	GradTop = Color3.fromRGB(218, 234, 255),
	GradMid = Color3.fromRGB(106, 131, 172),
	GradBot = Color3.fromRGB(36, 46, 66),
	Shadow = Color3.fromRGB(4, 8, 18),
	Stroke = Color3.fromRGB(235, 245, 255),
	Text = Color3.fromRGB(248, 251, 255),
	TextMuted = Color3.fromRGB(198, 210, 230),
	RowBG = Color3.fromRGB(255, 255, 255),
	TrackOn = Color3.fromRGB(130, 165, 215),
	TrackOff = Color3.fromRGB(55, 65, 85),
	Knob = Color3.fromRGB(220, 230, 245),
	BtnBG = Color3.fromRGB(200, 226, 255),
	TabFarm = Color3.fromRGB(130, 165, 215),
	TabSettings = Color3.fromRGB(120, 140, 170),
	Scroll = Color3.fromRGB(120, 140, 170),
	TabMisc = Color3.fromRGB(146, 190, 168),
	TabAuto = Color3.fromRGB(226, 170, 90),
	TabRaid = Color3.fromRGB(224, 96, 96),
	TabFruit = Color3.fromRGB(176, 102, 214),
	TabTeleport = Color3.fromRGB(90, 190, 220),
	TabBuy = Color3.fromRGB(240, 170, 95),
	TabRace = Color3.fromRGB(214, 122, 168),
	TabBounty = Color3.fromRGB(230, 130, 70),
	TabItems = Color3.fromRGB(150, 205, 255),
}

local TWEEN = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local SIZE = UDim2.new(0, 620, 0, 380)
local MIN_SIZE = Vector2.new(480, 300)
local CORNER = 28
local BTN_H, GAP = 38, 6

-- ===================== MATERIALS (dropdown Farm Material) =====================
local MaterialNames = {}
for name in pairs(MaterialData) do
	table.insert(MaterialNames, name)
end
table.sort(MaterialNames)

-- ===================== LOADING SCREEN =====================
local LoadGui = Instance.new("ScreenGui")
LoadGui.Name = "LiquidGlassUI_Loading"
LoadGui.ResetOnSpawn = false
LoadGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
LoadGui.DisplayOrder = 999
LoadGui.Parent = CoreGui

local LSize = UDim2.new(0, 380, 0, 90)
local LCorner = 28

local LShadow = Instance.new("Frame")
LShadow.AnchorPoint = Vector2.new(0.5, 0.5)
LShadow.Size = LSize
LShadow.Position = UDim2.new(0.5, 0, 0.5, 4)
LShadow.BackgroundTransparency = 1
LShadow.ZIndex = 0
LShadow.Parent = LoadGui
local LShadowScale = Instance.new("UIScale", LShadow)
LShadowScale.Scale = 0

for i = 1, 6 do
	local layer = Instance.new("Frame")
	layer.AnchorPoint = Vector2.new(0.5, 0.5)
	layer.Position = UDim2.new(0.5, 0, 0.5, 2 + i * 1.4)
	layer.Size = UDim2.new(1, 6 + i * 4, 1, 5 + i * 3)
	layer.BackgroundColor3 = C.Shadow
	layer.BackgroundTransparency = 0.88 + (i * 0.015)
	layer.BorderSizePixel = 0
	layer.ZIndex = -i
	layer.Parent = LShadow
	Instance.new("UICorner", layer).CornerRadius = UDim.new(0, LCorner + i)
end

local LMain = Instance.new("Frame")
LMain.Name = "LoadMain"
LMain.AnchorPoint = Vector2.new(0.5, 0.5)
LMain.Size = LSize
LMain.Position = UDim2.new(0.5, 0, 0.5, 0)
LMain.BackgroundColor3 = C.Glass
LMain.BackgroundTransparency = 0.2
LMain.ClipsDescendants = true
LMain.ZIndex = 1
LMain.Parent = LoadGui
Instance.new("UICorner", LMain).CornerRadius = UDim.new(0, LCorner)

local LGlassGrad = Instance.new("UIGradient", LMain)
LGlassGrad.Rotation = 115
LGlassGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, C.GradTop),
	ColorSequenceKeypoint.new(0.42, C.GradMid),
	ColorSequenceKeypoint.new(1, C.GradBot),
})
LGlassGrad.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.05),
	NumberSequenceKeypoint.new(0.5, 0.3),
	NumberSequenceKeypoint.new(1, 0.1),
})

local LScale = Instance.new("UIScale", LMain)
LScale.Scale = 0

local LStroke = Instance.new("UIStroke", LMain)
LStroke.Thickness = 1
LStroke.Color = C.Stroke
LStroke.Transparency = 0.48

local LTitle = Instance.new("TextLabel")
LTitle.Size = UDim2.new(1, -40, 0, 22)
LTitle.Position = UDim2.new(0, 20, 0, 14)
LTitle.BackgroundTransparency = 1
LTitle.Text = "SCRIPT HUB N"
LTitle.TextColor3 = C.Text
LTitle.Font = Enum.Font.GothamBold
LTitle.TextSize = 15
LTitle.TextXAlignment = Enum.TextXAlignment.Left
LTitle.ZIndex = 10
LTitle.Parent = LMain

local LStatus = Instance.new("TextLabel")
LStatus.Size = UDim2.new(1, -40, 0, 14)
LStatus.Position = UDim2.new(0, 20, 0, 38)
LStatus.BackgroundTransparency = 1
LStatus.Text = "Loading UI..."
LStatus.TextColor3 = C.TextMuted
LStatus.Font = Enum.Font.Gotham
LStatus.TextSize = 12
LStatus.TextXAlignment = Enum.TextXAlignment.Left
LStatus.ZIndex = 10
LStatus.Parent = LMain

local LBarBg = Instance.new("Frame")
LBarBg.Size = UDim2.new(1, -40, 0, 4)
LBarBg.Position = UDim2.new(0, 20, 0, 58)
LBarBg.BackgroundColor3 = C.TrackOff
LBarBg.BackgroundTransparency = 0.4
LBarBg.BorderSizePixel = 0
LBarBg.ZIndex = 10
LBarBg.Parent = LMain
Instance.new("UICorner", LBarBg).CornerRadius = UDim.new(1, 0)

local LBarFill = Instance.new("Frame")
LBarFill.Size = UDim2.new(0, 0, 1, 0)
LBarFill.BackgroundColor3 = C.TrackOn
LBarFill.BorderSizePixel = 0
LBarFill.ZIndex = 11
LBarFill.Parent = LBarBg
Instance.new("UICorner", LBarFill).CornerRadius = UDim.new(1, 0)

TweenService:Create(LScale, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
TweenService:Create(LShadowScale, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()

task.delay(0.1, function()
	TweenService:Create(LBarFill, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.new(0, 30, 1, 0)
	}):Play()
end)

local LOAD_STEPS = {
	{text = "Loading UI...",          pct = 0.3,  wait = 0.2},
	{text = "Loading components...",  pct = 0.6,  wait = 0.2},
	{text = "Almost ready...",        pct = 0.9,  wait = 0},
	{text = "Done!",                  pct = 1.0,  wait = 0.2},
}

for _, step in ipairs(LOAD_STEPS) do
	LStatus.Text = step.text
	TweenService:Create(LBarFill, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.new(step.pct, 0, 1, 0)
	}):Play()
	if step.wait > 0 then task.wait(step.wait) end
end

if LocalPlayer.Character == nil then
	LStatus.Text = "Waiting for character..."
	LocalPlayer.CharacterAdded:Wait()
end
task.wait(0.2)

LBarFill.Size = UDim2.new(1, 0, 1, 0)
LStatus.Text = "Ready!"
task.wait(0.3)

TweenService:Create(LTitle, TweenInfo.new(0.3), {TextTransparency = 1}):Play()
TweenService:Create(LStatus, TweenInfo.new(0.3), {TextTransparency = 1}):Play()
TweenService:Create(LBarFill, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
TweenService:Create(LStroke, TweenInfo.new(0.3), {Transparency = 1}):Play()
task.wait(0.15)

TweenService:Create(LScale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Scale = 0}):Play()
TweenService:Create(LShadowScale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Scale = 0}):Play()
task.wait(0.45)
LoadGui:Destroy()

-- ===================== MAIN SCREEN GUI =====================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LiquidGlassUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = CoreGui

-- ===================== DYNAMIC ISLAND =====================
local DISContainer = Instance.new("Frame")
DISContainer.Name = "DynamicIsland"
DISContainer.AnchorPoint = Vector2.new(0.5, 0)
DISContainer.Position = UDim2.new(0.5, 0, 0, 8)
DISContainer.Size = UDim2.new(0, 140, 0, 36)
DISContainer.BackgroundTransparency = 1
DISContainer.ZIndex = 100
DISContainer.Parent = ScreenGui

local DISPill = Instance.new("Frame")
DISPill.Name = "Pill"
DISPill.AnchorPoint = Vector2.new(0.5, 0.5)
DISPill.Position = UDim2.new(0.5, 0, 0.5, 0)
DISPill.Size = UDim2.new(0, 140, 0, 36)
DISPill.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
DISPill.BorderSizePixel = 0
DISPill.ZIndex = 101
DISPill.Parent = DISContainer
Instance.new("UICorner", DISPill).CornerRadius = UDim.new(1, 0)

local DISPillGrad = Instance.new("UIGradient", DISPill)
DISPillGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 18, 22)),
	ColorSequenceKeypoint.new(0.3, Color3.fromRGB(6, 6, 8)),
	ColorSequenceKeypoint.new(0.7, Color3.fromRGB(8, 8, 10)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 16, 20)),
})
DISPillGrad.Rotation = 90

local DISCamOuter = Instance.new("Frame")
DISCamOuter.AnchorPoint = Vector2.new(0.5, 0.5)
DISCamOuter.Position = UDim2.new(0, 26, 0.5, 0)
DISCamOuter.Size = UDim2.new(0, 22, 0, 22)
DISCamOuter.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
DISCamOuter.BorderSizePixel = 0
DISCamOuter.ZIndex = 102
DISCamOuter.Parent = DISPill
Instance.new("UICorner", DISCamOuter).CornerRadius = UDim.new(1, 0)

local DISCamLens = Instance.new("Frame")
DISCamLens.AnchorPoint = Vector2.new(0.5, 0.5)
DISCamLens.Position = UDim2.new(0.5, 0, 0.5, 0)
DISCamLens.Size = UDim2.new(0, 14, 0, 14)
DISCamLens.BackgroundColor3 = Color3.fromRGB(16, 16, 24)
DISCamLens.BorderSizePixel = 0
DISCamLens.ZIndex = 103
DISCamLens.Parent = DISCamOuter
Instance.new("UICorner", DISCamLens).CornerRadius = UDim.new(1, 0)

local DISLabel = Instance.new("TextLabel")
DISLabel.AnchorPoint = Vector2.new(0.5, 0.5)
DISLabel.Position = UDim2.new(0.52, 0, 0.5, 0)
DISLabel.Size = UDim2.new(0, 60, 0, 16)
DISLabel.BackgroundTransparency = 1
DISLabel.Text = ""
DISLabel.TextColor3 = Color3.new(1, 1, 1)
DISLabel.Font = Enum.Font.GothamMedium
DISLabel.TextSize = 11
DISLabel.ZIndex = 103
DISLabel.TextTransparency = 1
DISLabel.Parent = DISPill

function _G.DISNotify(text, duration)
	duration = duration or 3
	DISLabel.Text = text
	TweenService:Create(DISLabel, TweenInfo.new(0.3), {TextTransparency = 0}):Play()
	TweenService:Create(DISPill, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.new(0, math.clamp(140 + #text * 6, 180, 360), 0, 36)
	}):Play()
	TweenService:Create(DISContainer, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.new(0, math.clamp(140 + #text * 6, 180, 360), 0, 36)
	}):Play()
	task.delay(duration, function()
		TweenService:Create(DISLabel, TweenInfo.new(0.25), {TextTransparency = 1}):Play()
		TweenService:Create(DISPill, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, 140, 0, 36)
		}):Play()
		TweenService:Create(DISContainer, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, 140, 0, 36)
		}):Play()
	end)
end

-- ===================== SHADOW (5 layers) =====================
local ShadowHolder = Instance.new("Frame")
ShadowHolder.Name = "ShadowHolder"
ShadowHolder.AnchorPoint = Vector2.new(0.5, 0.5)
ShadowHolder.Size = SIZE
ShadowHolder.Position = UDim2.new(0.5, 0, 0.5, 0)
ShadowHolder.BackgroundTransparency = 1
ShadowHolder.ZIndex = 0
ShadowHolder.Parent = ScreenGui
local ShadowScale = Instance.new("UIScale", ShadowHolder)
ShadowScale.Scale = 0

for i = 5, 1, -1 do
	local layer = Instance.new("Frame")
	layer.AnchorPoint = Vector2.new(0.5, 0.5)
	layer.Position = UDim2.new(0.5, 0, 0.5, 2 + i * 1.6)
	layer.Size = UDim2.new(1, 8 + i * 6, 1, 6 + i * 5)
	layer.BackgroundColor3 = C.Shadow
	layer.BackgroundTransparency = 0.88 + (i * 0.012)
	layer.BorderSizePixel = 0
	layer.ZIndex = -i
	layer.Parent = ShadowHolder
	Instance.new("UICorner", layer).CornerRadius = UDim.new(0, CORNER + i * 2)
end

-- ===================== MAIN UI =====================
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.Size = SIZE
Main.Position = UDim2.new(0.5, 0, 0.5, 0)
Main.BackgroundColor3 = C.Glass
Main.BackgroundTransparency = 0.2
Main.ClipsDescendants = true
Main.ZIndex = 1
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, CORNER)

local GlassGrad = Instance.new("UIGradient", Main)
GlassGrad.Rotation = 115
GlassGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, C.GradTop),
	ColorSequenceKeypoint.new(0.42, C.GradMid),
	ColorSequenceKeypoint.new(1, C.GradBot),
})
GlassGrad.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.05),
	NumberSequenceKeypoint.new(0.5, 0.3),
	NumberSequenceKeypoint.new(1, 0.1),
})

local MainStroke = Instance.new("UIStroke", Main)
MainStroke.Thickness = 1
MainStroke.Color = C.Stroke
MainStroke.Transparency = 0.48

local MainScale = Instance.new("UIScale", Main)
MainScale.Scale = 0

-- ===================== WATERDROP BUBBLE WIDGET (THU NHỎ) =====================
local BubbleWidget = Instance.new("Frame")
BubbleWidget.Name = "BubbleWidget"
BubbleWidget.AnchorPoint = Vector2.new(0.5, 0.5)
BubbleWidget.Size = UDim2.new(0, 56, 0, 56)
BubbleWidget.Position = UDim2.new(0, 140, 0.32, 0) -- Vị trí bên trái phía trên màn hình theo ảnh khoanh tròn
BubbleWidget.BackgroundColor3 = Color3.fromRGB(45, 120, 230)
BubbleWidget.BackgroundTransparency = 0.15
BubbleWidget.BorderSizePixel = 0
BubbleWidget.Visible = true
BubbleWidget.ZIndex = 200
BubbleWidget.Parent = ScreenGui
Instance.new("UICorner", BubbleWidget).CornerRadius = UDim.new(1, 0)

local BubbleScale = Instance.new("UIScale", BubbleWidget)
BubbleScale.Scale = 1

local BubbleStroke = Instance.new("UIStroke", BubbleWidget)
BubbleStroke.Thickness = 1.5
BubbleStroke.Color = Color3.fromRGB(180, 220, 255)
BubbleStroke.Transparency = 0.2

local BubbleGrad = Instance.new("UIGradient", BubbleWidget)
BubbleGrad.Rotation = 45
BubbleGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(80, 160, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 70, 180))
})

local BubbleShadow = Instance.new("Frame")
BubbleShadow.AnchorPoint = Vector2.new(0.5, 0.5)
BubbleShadow.Size = UDim2.new(1, 8, 1, 8)
BubbleShadow.Position = UDim2.new(0.5, 0, 0.5, 3)
BubbleShadow.BackgroundColor3 = C.Shadow
BubbleShadow.BackgroundTransparency = 0.7
BubbleShadow.BorderSizePixel = 0
BubbleShadow.ZIndex = 199
BubbleShadow.Parent = BubbleWidget
Instance.new("UICorner", BubbleShadow).CornerRadius = UDim.new(1, 0)

-- CHỖ ĐỂ DÁN LOGO (ImageLabel)
local BubbleLogo = Instance.new("ImageLabel")
BubbleLogo.Name = "BubbleLogo"
BubbleLogo.AnchorPoint = Vector2.new(0.5, 0.5)
BubbleLogo.Position = UDim2.new(0.5, 0, 0.5, 0)
BubbleLogo.Size = UDim2.new(0, 32, 0, 32)
BubbleLogo.BackgroundTransparency = 1
BubbleLogo.Image = "" -- <<< DÁN ID LOGO CỦA BẠN VÀO ĐÂY (ví dụ: "rbxassetid://12345678")
BubbleLogo.ZIndex = 201
BubbleLogo.Parent = BubbleWidget

-- Chữ Logo mặc định nếu chưa có ID ảnh
local BubbleTextLogo = Instance.new("TextLabel")
BubbleTextLogo.Name = "BubbleTextLogo"
BubbleTextLogo.Size = UDim2.new(1, 0, 1, 0)
BubbleTextLogo.BackgroundTransparency = 1
BubbleTextLogo.Text = "N"
BubbleTextLogo.TextColor3 = Color3.fromRGB(255, 255, 255)
BubbleTextLogo.Font = Enum.Font.GothamBold
BubbleTextLogo.TextSize = 22
BubbleTextLogo.ZIndex = 202
BubbleTextLogo.Parent = BubbleWidget

BubbleLogo:GetPropertyChangedSignal("Image"):Connect(function()
	if BubbleLogo.Image ~= "" then
		BubbleTextLogo.Visible = false
	else
		BubbleTextLogo.Visible = true
	end
end)

-- Kéo thả logo (start tren BubbleBtn truc tiep + UIS global -> chac tay hon)
local bDragging, bMoved = false, false
local bDragStart, bStartPos
BubbleWidget.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		bDragging, bMoved = true, false
		bDragStart = input.Position
		bStartPos = BubbleWidget.Position
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if not bDragging then return end
	if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
	local delta = input.Position - bDragStart
	if math.abs(delta.X) > 6 or math.abs(delta.Y) > 6 then bMoved = true end
	BubbleWidget.Position = UDim2.new(bStartPos.X.Scale, bStartPos.X.Offset + delta.X, bStartPos.Y.Scale, bStartPos.Y.Offset + delta.Y)
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		bDragging = false
	end
end)

-- ===================== SIDEBAR =====================
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 150, 1, -24)
Sidebar.Position = UDim2.new(0, 12, 0, 12)
Sidebar.BackgroundColor3 = C.RowBG
Sidebar.BackgroundTransparency = 0.88
Sidebar.BorderSizePixel = 0
Sidebar.ClipsDescendants = true
Sidebar.ZIndex = 10
Sidebar.Parent = Main
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 14)

-- 3 NÚT CONTROL MACOS (ĐỎ, VÀNG, XANH)
local MacControls = Instance.new("Frame")
MacControls.Name = "MacControls"
MacControls.Size = UDim2.new(0, 54, 0, 14)
MacControls.Position = UDim2.new(0, 12, 0, 10)
MacControls.BackgroundTransparency = 1
MacControls.ZIndex = 25
MacControls.Parent = Sidebar

local MacList = Instance.new("UIListLayout", MacControls)
MacList.FillDirection = Enum.FillDirection.Horizontal
MacList.Padding = UDim.new(0, 6)
MacList.SortOrder = Enum.SortOrder.LayoutOrder

local BtnClose = Instance.new("TextButton")
BtnClose.Name = "BtnClose"
BtnClose.Size = UDim2.new(0, 12, 0, 12)
BtnClose.BackgroundColor3 = Color3.fromRGB(255, 95, 87)
BtnClose.BorderSizePixel = 0
BtnClose.Text = ""
BtnClose.LayoutOrder = 1
BtnClose.ZIndex = 26
BtnClose.Parent = MacControls
Instance.new("UICorner", BtnClose).CornerRadius = UDim.new(1, 0)

local BtnMinimize = Instance.new("TextButton")
BtnMinimize.Name = "BtnMinimize"
BtnMinimize.Size = UDim2.new(0, 12, 0, 12)
BtnMinimize.BackgroundColor3 = Color3.fromRGB(254, 188, 46)
BtnMinimize.BorderSizePixel = 0
BtnMinimize.Text = ""
BtnMinimize.LayoutOrder = 2
BtnMinimize.ZIndex = 26
BtnMinimize.Parent = MacControls
Instance.new("UICorner", BtnMinimize).CornerRadius = UDim.new(1, 0)

local BtnMaximize = Instance.new("TextButton")
BtnMaximize.Name = "BtnMaximize"
BtnMaximize.Size = UDim2.new(0, 12, 0, 12)
BtnMaximize.BackgroundColor3 = Color3.fromRGB(40, 200, 64)
BtnMaximize.BorderSizePixel = 0
BtnMaximize.Text = ""
BtnMaximize.LayoutOrder = 3
BtnMaximize.ZIndex = 26
BtnMaximize.Parent = MacControls
Instance.new("UICorner", BtnMaximize).CornerRadius = UDim.new(1, 0)

local Logo = Instance.new("TextLabel")
Logo.Size = UDim2.new(1, -16, 0, 28)
Logo.Position = UDim2.new(0, 8, 0, 28)
Logo.BackgroundTransparency = 1
Logo.Text = "SCRIPT HUB N"
Logo.TextColor3 = C.Text
Logo.Font = Enum.Font.GothamBold
Logo.TextSize = 15
Logo.ZIndex = 11
Logo.Parent = Sidebar

local TabsHolder = Instance.new("ScrollingFrame")
TabsHolder.Name = "TabsHolder"
TabsHolder.Size = UDim2.new(1, -16, 1, -68)
TabsHolder.Position = UDim2.new(0, 8, 0, 60)
TabsHolder.BackgroundTransparency = 1
TabsHolder.BorderSizePixel = 0
TabsHolder.ZIndex = 11
TabsHolder.Parent = Sidebar
TabsHolder.CanvasSize = UDim2.new(0, 0, 0, 0)
TabsHolder.AutomaticCanvasSize = Enum.AutomaticSize.Y
TabsHolder.ScrollBarThickness = 4
TabsHolder.ScrollBarImageColor3 = C.Stroke
TabsHolder.ScrollingDirection = Enum.ScrollingDirection.Y

local SideList = Instance.new("UIListLayout", TabsHolder)
SideList.SortOrder = Enum.SortOrder.LayoutOrder
SideList.Padding = UDim.new(0, GAP)

local TabsOverlay = Instance.new("Frame")
TabsOverlay.Name = "TabsOverlay"
TabsOverlay.Size = UDim2.new(1, -16, 1, -68)
TabsOverlay.Position = UDim2.new(0, 8, 0, 60)
TabsOverlay.BackgroundTransparency = 1
TabsOverlay.ZIndex = 20
TabsOverlay.Parent = Sidebar

local TabIndicator = Instance.new("Frame")
TabIndicator.Name = "TabIndicator"
TabIndicator.Size = UDim2.new(0, 3, 0, 22)
TabIndicator.Position = UDim2.new(0, 0, 0, (BTN_H - 22) / 2)
TabIndicator.BackgroundColor3 = C.TabFarm
TabIndicator.BorderSizePixel = 0
TabIndicator.ZIndex = 21
TabIndicator.Parent = TabsOverlay
Instance.new("UICorner", TabIndicator).CornerRadius = UDim.new(1, 0)

local function IndicatorY(index)
	return (index - 1) * (BTN_H + GAP) + (BTN_H - 22) / 2
end

local activeIndicatorTween = nil
local indicatorIndex = 1
local function SyncIndicator()
	if activeIndicatorTween then activeIndicatorTween:Cancel() end
	TabIndicator.Position = UDim2.new(0, 0, 0, IndicatorY(indicatorIndex) - TabsHolder.CanvasPosition.Y)
end
local function MoveIndicatorTo(index, color)
	indicatorIndex = index
	local y = IndicatorY(index) - TabsHolder.CanvasPosition.Y
	if activeIndicatorTween then activeIndicatorTween:Cancel() end
	local stretchTween = TweenService:Create(TabIndicator, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.new(0, 0, 0, y - 3),
		Size = UDim2.new(0, 4, 0, 28),
		BackgroundColor3 = color
	})
	stretchTween:Play()
	task.delay(0.14, function()
		local y2 = IndicatorY(indicatorIndex) - TabsHolder.CanvasPosition.Y
		activeIndicatorTween = TweenService:Create(TabIndicator, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = UDim2.new(0, 0, 0, y2),
			Size = UDim2.new(0, 3, 0, 22)
		})
		activeIndicatorTween:Play()
	end)
end
TabsHolder:GetPropertyChangedSignal("CanvasPosition"):Connect(SyncIndicator)

-- ===================== CONTENT =====================
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -182, 1, -24)
Content.Position = UDim2.new(0, 170, 0, 12)
Content.BackgroundColor3 = C.RowBG
Content.BackgroundTransparency = 0.88
Content.BorderSizePixel = 0
Content.ClipsDescendants = true
Content.ZIndex = 10
Content.Parent = Main
Instance.new("UICorner", Content).CornerRadius = UDim.new(0, 14)

local ContentTitle = Instance.new("TextLabel")
ContentTitle.Size = UDim2.new(0, 124, 0, 28)
ContentTitle.Position = UDim2.new(0, 14, 0, 6)
ContentTitle.BackgroundTransparency = 1
ContentTitle.Text = "Information"
ContentTitle.TextColor3 = C.Text
ContentTitle.Font = Enum.Font.GothamBold
ContentTitle.TextSize = 16
ContentTitle.TextXAlignment = Enum.TextXAlignment.Left
ContentTitle.ZIndex = 11
ContentTitle.Parent = Content

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -28, 0, 18)
StatusLabel.Position = UDim2.new(0, 14, 0, 34)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Idle"
StatusLabel.TextColor3 = C.TextMuted
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 12
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.ZIndex = 11
StatusLabel.Parent = Content

_G.StatusLabel = StatusLabel

print("[HUB] ck7: loading screen + main window OK")

-- ===================== SEARCH BAR (CĂN GIỮA) =====================
local SearchContainer = Instance.new("Frame")
SearchContainer.Name = "SearchContainer"
SearchContainer.AnchorPoint = Vector2.new(0.5, 0)
SearchContainer.Size = UDim2.new(0, 160, 0, 26)
SearchContainer.Position = UDim2.new(0.5, 0, 0, 8) -- Đưa ra chính giữa phía trên
SearchContainer.BackgroundColor3 = C.RowBG
SearchContainer.BackgroundTransparency = 0.85
SearchContainer.BorderSizePixel = 0
SearchContainer.ZIndex = 12
SearchContainer.Parent = Content
Instance.new("UICorner", SearchContainer).CornerRadius = UDim.new(0, 9)

local SearchStroke = Instance.new("UIStroke", SearchContainer)
SearchStroke.Color = C.Stroke
SearchStroke.Thickness = 1
SearchStroke.Transparency = 0.5

local SearchBox = Instance.new("TextBox")
SearchBox.Name = "SearchBox"
SearchBox.Size = UDim2.new(1, -12, 1, 0)
SearchBox.Position = UDim2.new(0, 8, 0, 0)
SearchBox.BackgroundTransparency = 1
SearchBox.Text = ""
SearchBox.PlaceholderText = "Search..."
SearchBox.PlaceholderColor3 = Color3.fromRGB(150, 170, 200)
SearchBox.TextColor3 = C.Text
SearchBox.Font = Enum.Font.GothamMedium
SearchBox.TextSize = 12
SearchBox.TextXAlignment = Enum.TextXAlignment.Left
SearchBox.ClearTextOnFocus = false
SearchBox.ZIndex = 13
SearchBox.Parent = SearchContainer

SearchBox.Focused:Connect(function()
	TweenService:Create(SearchContainer, TWEEN, {BackgroundTransparency = 0.75}):Play()
	TweenService:Create(SearchStroke, TWEEN, {Color = Color3.fromRGB(160, 200, 240), Transparency = 0.2}):Play()
end)

SearchBox.FocusLost:Connect(function()
	TweenService:Create(SearchContainer, TWEEN, {BackgroundTransparency = 0.85}):Play()
	TweenService:Create(SearchStroke, TWEEN, {Color = C.Stroke, Transparency = 0.5}):Play()
end)

-- ===================== ANIMATION LOGIC CHUYỂN BONG BÓNG =====================
local isMinimized = false

local function MinimizeUI()
	if isMinimized then return end
	isMinimized = true

	local animTime = 0.4
	local tweenInfo = TweenInfo.new(animTime, Enum.EasingStyle.Back, Enum.EasingDirection.In)

	TweenService:Create(MainScale, tweenInfo, {Scale = 0}):Play()
	TweenService:Create(ShadowScale, tweenInfo, {Scale = 0}):Play()

	task.wait(animTime - 0.05)
	Main.Visible = false
	ShadowHolder.Visible = false

	BubbleWidget.Visible = true
	TweenService:Create(BubbleScale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
end

local function RestoreUI()
	if not isMinimized then return end
	isMinimized = false

	BubbleWidget.Visible = true
	BubbleScale.Scale = 1
	-- logo luon hien thi, khong an khi restore

	Main.Visible = true
	ShadowHolder.Visible = true
	local tweenInfo = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	TweenService:Create(MainScale, tweenInfo, {Scale = 1}):Play()
	TweenService:Create(ShadowScale, tweenInfo, {Scale = 1}):Play()
end

-- SỰ KIỆN 3 NÚT MACOS & GIỌT NƯỚC
BtnClose.MouseButton1Click:Connect(function()
	if ScreenGui then ScreenGui:Destroy() end
end)

BtnMinimize.MouseButton1Click:Connect(MinimizeUI)

BtnMaximize.MouseButton1Click:Connect(function()
	Main.Size = SIZE
	ShadowHolder.Size = SIZE
	Main.Position = UDim2.new(0.5, 0, 0.5, 0)
	ShadowHolder.Position = UDim2.new(0.5, 0, 0.5, 0)
end)

local BubbleBtn = Instance.new("TextButton")
BubbleBtn.Size = UDim2.new(1, 0, 1, 0)
BubbleBtn.BackgroundTransparency = 1
BubbleBtn.Text = ""
BubbleBtn.ZIndex = 205
BubbleBtn.Parent = BubbleWidget
BubbleBtn.Active = true; BubbleBtn.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then bDragging, bMoved = true, false; bDragStart = i.Position; bStartPos = BubbleWidget.Position end end); BubbleBtn.MouseButton1Click:Connect(function() if bMoved then return end if isMinimized then RestoreUI() elseif Main.Visible then MinimizeUI() end end)

-- ===================== PAGES =====================
local Pages = Instance.new("Folder", Content)
local pageCards = {}

local function FilterCards(page, query)
	local items = pageCards[page]
	if not items then return end
	local q = string.lower(query or "")
	for _, item in ipairs(items) do
		local titleText = string.lower(item.Title.Text)
		local descText = item.Desc and string.lower(item.Desc.Text) or ""
		if q == "" or string.find(titleText, q, 1, true) or string.find(descText, q, 1, true) then
			item.Holder.Visible = true
		else
			item.Holder.Visible = false
		end
	end
end

SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
	local activePage = Pages:FindFirstChild(ContentTitle.Text)
	if activePage then FilterCards(activePage, SearchBox.Text) end
end)

local function CreatePage(name)
	local p = Instance.new("ScrollingFrame")
	p.Name = name
	p.Size = UDim2.new(1, -8, 1, -56)
	p.Position = UDim2.new(0, 4, 0, 54)
	p.BackgroundTransparency = 1
	p.BorderSizePixel = 0
	p.ScrollBarThickness = 3
	p.ScrollBarImageColor3 = C.Scroll
	p.AutomaticCanvasSize = Enum.AutomaticSize.Y
	p.CanvasSize = UDim2.new(0, 0, 0, 0)
	p.Visible = false
	p.ZIndex = 11
	p.Parent = Pages
	local pad = Instance.new("UIPadding", p)
	pad.PaddingTop = UDim.new(0, 4)
	pad.PaddingBottom = UDim.new(0, 10)
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	local list = Instance.new("UIListLayout", p)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 8)
	pageCards[p] = {}
	return p
end

-- ===================== STAGGER ANIMATION =====================
local function PlayPageAnimation(page)
	local items = pageCards[page]
	if not items then return end
	for i, item in ipairs(items) do
		local h = item.Holder
		if h and h.Visible and item.Card then
			item.Card.Position = UDim2.new(0, 0, 0, -28)
			item.CardShadow.Position = UDim2.new(0, 0, 0, -26)
			item.Card.BackgroundTransparency = 1
			item.CardShadow.BackgroundTransparency = 1
			if item.Title then item.Title.TextTransparency = 1 end
			if item.Desc then item.Desc.TextTransparency = 1 end
			if item.Stroke then item.Stroke.Transparency = 1 end
			if item.Track then item.Track.BackgroundTransparency = 1 end
			if item.TrackStroke then item.TrackStroke.Transparency = 1 end
			if item.Knob then item.Knob.BackgroundTransparency = 1 end
			if item.Display then item.Display.BackgroundTransparency = 1 end
			if item.DisplayLabel then item.DisplayLabel.TextTransparency = 1 end
			if item.Arrow then item.Arrow.TextTransparency = 1 end
			if item.ValueLbl then item.ValueLbl.TextTransparency = 1 end
			if item.Btn then item.Btn.BackgroundTransparency = 1 end
			if item.BtnStroke then item.BtnStroke.Transparency = 1 end

			task.delay((i - 1) * 0.045, function()
				local dt = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				TweenService:Create(item.Card, dt, {Position = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 0.95}):Play()
				TweenService:Create(item.CardShadow, dt, {Position = UDim2.new(0, 0, 0, 2), BackgroundTransparency = 0.88}):Play()
				if item.Title then TweenService:Create(item.Title, dt, {TextTransparency = 0}):Play() end
				if item.Desc then TweenService:Create(item.Desc, dt, {TextTransparency = 0}):Play() end
				if item.Stroke then TweenService:Create(item.Stroke, dt, {Transparency = 0.86}):Play() end
				if item.Track then
					TweenService:Create(item.Track, dt, {
						BackgroundTransparency = 0.3,
						BackgroundColor3 = Color3.fromRGB(40, 50, 68),
					}):Play()
				end
				if item.TrackStroke then TweenService:Create(item.TrackStroke, dt, {Transparency = 0.5}):Play() end
				if item.Knob then TweenService:Create(item.Knob, dt, {BackgroundTransparency = 0}):Play() end
				if item.Display then TweenService:Create(item.Display, dt, {BackgroundTransparency = 0.3}):Play() end
				if item.DisplayLabel then TweenService:Create(item.DisplayLabel, dt, {TextTransparency = 0}):Play() end
				if item.Arrow then TweenService:Create(item.Arrow, dt, {TextTransparency = 0}):Play() end
				if item.ValueLbl then TweenService:Create(item.ValueLbl, dt, {TextTransparency = 0}):Play() end
				if item.Btn then TweenService:Create(item.Btn, dt, {BackgroundTransparency = 0.15}):Play() end
				if item.BtnStroke then TweenService:Create(item.BtnStroke, dt, {Transparency = 0.75}):Play() end
			end)
		end
	end
end

local function CreateToggle(parent, title, desc, callback)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, 0, 0, desc and 58 or 48)
	holder.BackgroundTransparency = 1
	holder.BorderSizePixel = 0
	holder.ZIndex = 12
	holder.Parent = parent

	local cardShadow = Instance.new("Frame")
	cardShadow.Size = UDim2.new(1, 0, 1, 0)
	cardShadow.Position = UDim2.new(0, 0, 0, 2)
	cardShadow.BackgroundColor3 = C.Shadow
	cardShadow.BackgroundTransparency = 0.88
	cardShadow.BorderSizePixel = 0
	cardShadow.ZIndex = 11
	cardShadow.Parent = holder
	Instance.new("UICorner", cardShadow).CornerRadius = UDim.new(0, 12)

	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 1, 0)
	card.BackgroundColor3 = C.RowBG
	card.BackgroundTransparency = 0.95
	card.BorderSizePixel = 0
	card.ZIndex = 12
	card.Parent = holder
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)

	local stroke = Instance.new("UIStroke", card)
	stroke.Color = C.Stroke
	stroke.Thickness = 1
	stroke.Transparency = 0.86

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -72, 0, 20)
	titleLbl.Position = UDim2.new(0, 14, 0, desc and 9 or 14)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = title
	titleLbl.TextColor3 = C.Text
	titleLbl.Font = Enum.Font.GothamMedium
	titleLbl.TextSize = 14
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.ZIndex = 13
	titleLbl.Parent = card

	local descLbl = nil
	if desc then
		descLbl = Instance.new("TextLabel")
		descLbl.Size = UDim2.new(1, -72, 0, 16)
		descLbl.Position = UDim2.new(0, 14, 0, 31)
		descLbl.BackgroundTransparency = 1
		descLbl.Text = desc
		descLbl.TextColor3 = C.TextMuted
		descLbl.Font = Enum.Font.Gotham
		descLbl.TextSize = 12
		descLbl.TextXAlignment = Enum.TextXAlignment.Left
		descLbl.ZIndex = 13
		descLbl.Parent = card
	end

	local track = Instance.new("Frame")
	track.Size = UDim2.new(0, 46, 0, 26)
	track.Position = UDim2.new(1, -60, 0.5, -13)
	track.BackgroundColor3 = C.TrackOff
	track.BackgroundTransparency = 0.3
	track.BorderSizePixel = 0
	track.ZIndex = 13
	track.Parent = card
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

	local trackStroke = Instance.new("UIStroke", track)
	trackStroke.Color = Color3.fromRGB(45, 55, 75)
	trackStroke.Thickness = 1
	trackStroke.Transparency = 0.5

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 22, 0, 22)
	knob.Position = UDim2.new(0, 3, 0.5, -11)
	knob.BackgroundColor3 = C.Knob
	knob.BorderSizePixel = 0
	knob.ZIndex = 14
	knob.Parent = track
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local itemData = {
		Holder = holder, Card = card, CardShadow = cardShadow, Stroke = stroke, Title = titleLbl, Desc = descLbl,
		Track = track, TrackStroke = trackStroke, Knob = knob, On = false
	}

	itemData.Set = function(v, silent)
		itemData.On = v and true or false
		local tt = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		TweenService:Create(track, tt, {BackgroundColor3 = itemData.On and C.TrackOn or C.TrackOff}):Play()
		TweenService:Create(trackStroke, tt, {Color = itemData.On and Color3.fromRGB(80, 180, 160) or Color3.fromRGB(45, 55, 75)}):Play()
		TweenService:Create(knob, tt, {Position = itemData.On and UDim2.new(1, -25, 0.5, -11) or UDim2.new(0, 3, 0.5, -11)}):Play()
		if not silent and callback then callback(itemData.On) end
	end
	local hit = Instance.new("TextButton")
	hit.Size = UDim2.new(1, 0, 1, 0)
	hit.BackgroundTransparency = 1
	hit.Text = ""
	hit.ZIndex = 15
	hit.Parent = card

	hit.MouseButton1Click:Connect(function()
		itemData.Set(not itemData.On)
	end)

	hit.MouseEnter:Connect(function()
		TweenService:Create(card, TWEEN, {BackgroundTransparency = 0.90}):Play()
		TweenService:Create(stroke, TWEEN, {Transparency = 0.75}):Play()
	end)
	hit.MouseLeave:Connect(function()
		TweenService:Create(card, TWEEN, {BackgroundTransparency = 0.95}):Play()
		TweenService:Create(stroke, TWEEN, {Transparency = 0.86}):Play()
	end)

	table.insert(pageCards[parent], itemData)
	return itemData
end

-- ===================== MATERIAL DROPDOWN (single select) =====================
local function CreateMaterialDropdown(parent)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, 0, 0, 48)
	holder.BackgroundTransparency = 1
	holder.ClipsDescendants = false
	holder.ZIndex = 12
	holder.Parent = parent

	local cardShadow = Instance.new("Frame")
	cardShadow.Size = UDim2.new(1, 0, 1, 0)
	cardShadow.Position = UDim2.new(0, 0, 0, 2)
	cardShadow.BackgroundColor3 = C.Shadow
	cardShadow.BackgroundTransparency = 0.88
	cardShadow.BorderSizePixel = 0
	cardShadow.ZIndex = 11
	cardShadow.Parent = holder
	Instance.new("UICorner", cardShadow).CornerRadius = UDim.new(0, 12)

	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 1, 0)
	card.BackgroundColor3 = C.RowBG
	card.BackgroundTransparency = 0.95
	card.BorderSizePixel = 0
	card.ZIndex = 12
	card.Parent = holder
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)

	local stroke = Instance.new("UIStroke", card)
	stroke.Color = C.Stroke
	stroke.Thickness = 1
	stroke.Transparency = 0.86

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -20, 0, 18)
	titleLbl.Position = UDim2.new(0, 14, 0, 6)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = "Select Material to Farm"
	titleLbl.TextColor3 = C.Text
	titleLbl.Font = Enum.Font.GothamMedium
	titleLbl.TextSize = 13
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.ZIndex = 13
	titleLbl.Parent = card

	local displayBtn = Instance.new("TextButton")
	displayBtn.Size = UDim2.new(1, -28, 0, 24)
	displayBtn.Position = UDim2.new(0, 14, 0, 26)
	displayBtn.BackgroundColor3 = C.Glass
	displayBtn.BackgroundTransparency = 0.3
	displayBtn.Text = ""
	displayBtn.Font = Enum.Font.Gotham
	displayBtn.TextSize = 12
	displayBtn.TextColor3 = C.Text
	displayBtn.TextXAlignment = Enum.TextXAlignment.Left
	displayBtn.ZIndex = 13
	displayBtn.Parent = card
	Instance.new("UICorner", displayBtn).CornerRadius = UDim.new(0, 6)

	local displayLabel = Instance.new("TextLabel")
	displayLabel.Size = UDim2.new(1, -24, 1, 0)
	displayLabel.Position = UDim2.new(0, 10, 0, 0)
	displayLabel.BackgroundTransparency = 1
	displayLabel.Text = AutoFarm.Config.SelectedMaterial or "None"
	displayLabel.TextColor3 = C.Text
	displayLabel.Font = Enum.Font.Gotham
	displayLabel.TextSize = 12
	displayLabel.TextXAlignment = Enum.TextXAlignment.Left
	displayLabel.TextTruncate = Enum.TextTruncate.AtEnd
	displayLabel.ZIndex = 14
	displayLabel.Parent = displayBtn

	local arrow = Instance.new("TextLabel")
	arrow.Size = UDim2.new(0, 16, 0, 16)
	arrow.Position = UDim2.new(1, -22, 0.5, -8)
	arrow.BackgroundTransparency = 1
	arrow.Text = "v"
	arrow.TextColor3 = C.TextMuted
	arrow.Font = Enum.Font.GothamBold
	arrow.TextSize = 10
	arrow.ZIndex = 14
	arrow.Parent = displayBtn

	local expanded = false
	local ITEM_H = 32
	local MAX_VISIBLE = 5
	local DROP_H = MAX_VISIBLE * ITEM_H + 8

	local dropFrame = Instance.new("Frame")
	dropFrame.Size = UDim2.new(1, -28, 0, DROP_H)
	dropFrame.Position = UDim2.new(0, 14, 0, 54)
	dropFrame.BackgroundColor3 = C.Glass
	dropFrame.BackgroundTransparency = 0.15
	dropFrame.BorderSizePixel = 0
	dropFrame.ClipsDescendants = true
	dropFrame.Visible = false
	dropFrame.ZIndex = 50
	dropFrame.Parent = card
	Instance.new("UICorner", dropFrame).CornerRadius = UDim.new(0, 8)

	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, 0, 1, 0)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 3
	scroll.ScrollBarImageColor3 = C.Scroll
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ZIndex = 51
	scroll.Parent = dropFrame
	Instance.new("UIPadding", scroll).PaddingTop = UDim.new(0, 4)
	Instance.new("UIListLayout", scroll).Padding = UDim.new(0, 2)

	local function updateDisplay()
		displayLabel.Text = AutoFarm.Config.SelectedMaterial or "None"
	end

	local toggleDropdown
	local rows = {}
	local ITEM_BG_ON = Color3.fromRGB(102, 199, 176)
	local ITEM_BG_OFF = Color3.fromRGB(255, 255, 255)

	for i, mat in ipairs(MaterialNames) do
		local on = AutoFarm.Config.SelectedMaterial == mat
		local item = Instance.new("Frame")
		item.Size = UDim2.new(1, 0, 0, ITEM_H)
		item.LayoutOrder = i
		item.BackgroundColor3 = on and ITEM_BG_ON or ITEM_BG_OFF
		item.BackgroundTransparency = on and 0.85 or 0.95
		item.BorderSizePixel = 0
		item.ZIndex = 52
		item.Parent = scroll
		Instance.new("UICorner", item).CornerRadius = UDim.new(0, 6)

		local checkbox = Instance.new("Frame")
		checkbox.Size = UDim2.new(0, 18, 0, 18)
		checkbox.Position = UDim2.new(0, 10, 0.5, -9)
		checkbox.BackgroundColor3 = on and C.TrackOn or C.TrackOff
		checkbox.BorderSizePixel = 0
		checkbox.ZIndex = 53
		checkbox.Parent = item
		Instance.new("UICorner", checkbox).CornerRadius = UDim.new(0, 4)

		local check = Instance.new("TextLabel")
		check.Size = UDim2.new(1, 0, 1, 0)
		check.BackgroundTransparency = 1
		check.Text = on and "+" or ""
		check.TextColor3 = Color3.new(1, 1, 1)
		check.Font = Enum.Font.GothamBold
		check.TextSize = 12
		check.ZIndex = 54
		check.Parent = checkbox

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -40, 1, 0)
		label.Position = UDim2.new(0, 36, 0, 0)
		label.BackgroundTransparency = 1
		label.Text = mat
		label.TextColor3 = C.Text
		label.Font = Enum.Font.GothamMedium
		label.TextSize = 13
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.ZIndex = 53
		label.Parent = item

		local hitBtn = Instance.new("TextButton")
		hitBtn.Size = UDim2.new(1, 0, 1, 0)
		hitBtn.BackgroundTransparency = 1
		hitBtn.Text = ""
		hitBtn.ZIndex = 55
		hitBtn.Parent = item

		hitBtn.MouseButton1Click:Connect(function()
			AutoFarm.Config.SelectedMaterial = mat
			for _, r in ipairs(rows) do
				local sel = r.Name == mat
				r.Item.BackgroundColor3 = sel and ITEM_BG_ON or ITEM_BG_OFF
				r.Item.BackgroundTransparency = sel and 0.85 or 0.95
				r.Checkbox.BackgroundColor3 = sel and C.TrackOn or C.TrackOff
				r.Check.Text = sel and "+" or ""
			end
			updateDisplay()
			if _G.StatusLabel then
				_G.StatusLabel.Text = "Material: " .. mat
			end
			if toggleDropdown then toggleDropdown() end
		end)

		rows[#rows + 1] = { Item = item, Checkbox = checkbox, Check = check, Name = mat }
	end

	toggleDropdown = function()
		expanded = not expanded
		dropFrame.Visible = expanded
		arrow.Text = expanded and "^" or "v"
		if expanded then
			card.Size = UDim2.new(1, 0, 0, 48 + DROP_H + 8)
			holder.Size = UDim2.new(1, 0, 0, 48 + DROP_H + 8)
		else
			card.Size = UDim2.new(1, 0, 1, 0)
			holder.Size = UDim2.new(1, 0, 0, 48)
		end
	end

	displayBtn.MouseButton1Click:Connect(toggleDropdown)

	table.insert(pageCards[parent], {
		Holder = holder, Card = card, CardShadow = cardShadow, Stroke = stroke, Title = titleLbl, Desc = nil,
		Track = nil, TrackStroke = nil, Knob = nil, On = false,
		Display = displayBtn, DisplayLabel = displayLabel, Arrow = arrow
	})
end
-- ===================== SKILL PICKER (multi select Mastery) =====================
local SkillKeys = { "Z", "X", "C", "V", "F" }
local function CreateSkillDropdown(parent)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, 0, 0, 48)
	holder.BackgroundTransparency = 1
	holder.ClipsDescendants = false
	holder.ZIndex = 12
	holder.Parent = parent

	local cardShadow = Instance.new("Frame")
	cardShadow.Size = UDim2.new(1, 0, 1, 0)
	cardShadow.Position = UDim2.new(0, 0, 0, 2)
	cardShadow.BackgroundColor3 = C.Shadow
	cardShadow.BackgroundTransparency = 0.88
	cardShadow.BorderSizePixel = 0
	cardShadow.ZIndex = 11
	cardShadow.Parent = holder
	Instance.new("UICorner", cardShadow).CornerRadius = UDim.new(0, 12)

	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 1, 0)
	card.BackgroundColor3 = C.RowBG
	card.BackgroundTransparency = 0.95
	card.BorderSizePixel = 0
	card.ZIndex = 12
	card.Parent = holder
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)

	local stroke = Instance.new("UIStroke", card)
	stroke.Color = C.Stroke
	stroke.Thickness = 1
	stroke.Transparency = 0.86

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -20, 0, 18)
	titleLbl.Position = UDim2.new(0, 14, 0, 6)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = "Mastery Skills (Gun uses Z/X only)"
	titleLbl.TextColor3 = C.Text
	titleLbl.Font = Enum.Font.GothamMedium
	titleLbl.TextSize = 13
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.ZIndex = 13
	titleLbl.Parent = card

	local displayBtn = Instance.new("TextButton")
	displayBtn.Size = UDim2.new(1, -28, 0, 24)
	displayBtn.Position = UDim2.new(0, 14, 0, 26)
	displayBtn.BackgroundColor3 = C.Glass
	displayBtn.BackgroundTransparency = 0.3
	displayBtn.Text = ""
	displayBtn.Font = Enum.Font.Gotham
	displayBtn.TextSize = 12
	displayBtn.TextColor3 = C.Text
	displayBtn.TextXAlignment = Enum.TextXAlignment.Left
	displayBtn.ZIndex = 13
	displayBtn.Parent = card
	Instance.new("UICorner", displayBtn).CornerRadius = UDim.new(0, 6)

	local displayLabel = Instance.new("TextLabel")
	displayLabel.Size = UDim2.new(1, -24, 1, 0)
	displayLabel.Position = UDim2.new(0, 10, 0, 0)
	displayLabel.BackgroundTransparency = 1
	displayLabel.Text = ""
	displayLabel.TextColor3 = C.Text
	displayLabel.Font = Enum.Font.Gotham
	displayLabel.TextSize = 12
	displayLabel.TextXAlignment = Enum.TextXAlignment.Left
	displayLabel.TextTruncate = Enum.TextTruncate.AtEnd
	displayLabel.ZIndex = 14
	displayLabel.Parent = displayBtn

	local arrow = Instance.new("TextLabel")
	arrow.Size = UDim2.new(0, 16, 0, 16)
	arrow.Position = UDim2.new(1, -22, 0.5, -8)
	arrow.BackgroundTransparency = 1
	arrow.Text = "v"
	arrow.TextColor3 = C.TextMuted
	arrow.Font = Enum.Font.GothamBold
	arrow.TextSize = 10
	arrow.ZIndex = 14
	arrow.Parent = displayBtn

	local expanded = false
	local ITEM_H = 32
	local MAX_VISIBLE = 5
	local DROP_H = MAX_VISIBLE * ITEM_H + 8

	local dropFrame = Instance.new("Frame")
	dropFrame.Size = UDim2.new(1, -28, 0, DROP_H)
	dropFrame.Position = UDim2.new(0, 14, 0, 54)
	dropFrame.BackgroundColor3 = C.Glass
	dropFrame.BackgroundTransparency = 0.15
	dropFrame.BorderSizePixel = 0
	dropFrame.ClipsDescendants = true
	dropFrame.Visible = false
	dropFrame.ZIndex = 50
	dropFrame.Parent = card
	Instance.new("UICorner", dropFrame).CornerRadius = UDim.new(0, 8)

	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, 0, 1, 0)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 3
	scroll.ScrollBarImageColor3 = C.Scroll
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ZIndex = 51
	scroll.Parent = dropFrame
	Instance.new("UIPadding", scroll).PaddingTop = UDim.new(0, 4)
	Instance.new("UIListLayout", scroll).Padding = UDim.new(0, 2)

	local function updateDisplay()
		local sel = {}
		for _, k in ipairs(SkillKeys) do
			if AutoFarm.Config.Skills[k] then sel[#sel + 1] = k end
		end
		local txt = #sel > 0 and table.concat(sel, " ") or "None"
		displayLabel.Text = txt
		return txt
	end
	updateDisplay()

	local toggleDropdown
	local rows = {}
	local ITEM_BG_ON = Color3.fromRGB(102, 199, 176)
	local ITEM_BG_OFF = Color3.fromRGB(255, 255, 255)

	local function refreshRows()
		for _, r in ipairs(rows) do
			local sel = AutoFarm.Config.Skills[r.Key] and true or false
			r.Item.BackgroundColor3 = sel and ITEM_BG_ON or ITEM_BG_OFF
			r.Item.BackgroundTransparency = sel and 0.85 or 0.95
			r.Checkbox.BackgroundColor3 = sel and C.TrackOn or C.TrackOff
			r.Check.Text = sel and "+" or ""
		end
	end

	for i, key in ipairs(SkillKeys) do
		local on = AutoFarm.Config.Skills[key] and true or false
		local item = Instance.new("Frame")
		item.Size = UDim2.new(1, 0, 0, ITEM_H)
		item.LayoutOrder = i
		item.BackgroundColor3 = on and ITEM_BG_ON or ITEM_BG_OFF
		item.BackgroundTransparency = on and 0.85 or 0.95
		item.BorderSizePixel = 0
		item.ZIndex = 52
		item.Parent = scroll
		Instance.new("UICorner", item).CornerRadius = UDim.new(0, 6)

		local checkbox = Instance.new("Frame")
		checkbox.Size = UDim2.new(0, 18, 0, 18)
		checkbox.Position = UDim2.new(0, 10, 0.5, -9)
		checkbox.BackgroundColor3 = on and C.TrackOn or C.TrackOff
		checkbox.BorderSizePixel = 0
		checkbox.ZIndex = 53
		checkbox.Parent = item
		Instance.new("UICorner", checkbox).CornerRadius = UDim.new(0, 4)

		local check = Instance.new("TextLabel")
		check.Size = UDim2.new(1, 0, 1, 0)
		check.BackgroundTransparency = 1
		check.Text = on and "+" or ""
		check.TextColor3 = Color3.new(1, 1, 1)
		check.Font = Enum.Font.GothamBold
		check.TextSize = 12
		check.ZIndex = 54
		check.Parent = checkbox

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -40, 1, 0)
		label.Position = UDim2.new(0, 36, 0, 0)
		label.BackgroundTransparency = 1
		label.Text = "Skill " .. key
		label.TextColor3 = C.Text
		label.Font = Enum.Font.GothamMedium
		label.TextSize = 13
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.ZIndex = 53
		label.Parent = item

		local hitBtn = Instance.new("TextButton")
		hitBtn.Size = UDim2.new(1, 0, 1, 0)
		hitBtn.BackgroundTransparency = 1
		hitBtn.Text = ""
		hitBtn.ZIndex = 55
		hitBtn.Parent = item

		hitBtn.MouseButton1Click:Connect(function()
			AutoFarm.Config.Skills[key] = not AutoFarm.Config.Skills[key]
			refreshRows()
			local txt = updateDisplay()
			if _G.StatusLabel then
				_G.StatusLabel.Text = "Skills: " .. txt
			end
		end)

		rows[#rows + 1] = { Item = item, Checkbox = checkbox, Check = check, Key = key }
	end

	toggleDropdown = function()
		expanded = not expanded
		dropFrame.Visible = expanded
		arrow.Text = expanded and "^" or "v"
		if expanded then
			card.Size = UDim2.new(1, 0, 0, 48 + DROP_H + 8)
			holder.Size = UDim2.new(1, 0, 0, 48 + DROP_H + 8)
		else
			card.Size = UDim2.new(1, 0, 1, 0)
			holder.Size = UDim2.new(1, 0, 0, 48)
		end
	end

	displayBtn.MouseButton1Click:Connect(toggleDropdown)

	table.insert(pageCards[parent], {
		Holder = holder, Card = card, CardShadow = cardShadow, Stroke = stroke, Title = titleLbl, Desc = nil,
		Track = nil, TrackStroke = nil, Knob = nil, On = false,
		Display = displayBtn, DisplayLabel = displayLabel, Arrow = arrow
	})
end
-- ===================== ISLAND PICKER (mastery, single select) =====================
local IslandOptions = {
	{ Key = "Haunted Castle", Label = "Haunted Castle" },
	{ Key = "Chocolate Land", Label = "Chocolate Land" },
}
local function CreateIslandDropdown(parent)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, 0, 0, 48)
	holder.BackgroundTransparency = 1
	holder.ClipsDescendants = false
	holder.ZIndex = 12
	holder.Parent = parent

	local cardShadow = Instance.new("Frame")
	cardShadow.Size = UDim2.new(1, 0, 1, 0)
	cardShadow.Position = UDim2.new(0, 0, 0, 2)
	cardShadow.BackgroundColor3 = C.Shadow
	cardShadow.BackgroundTransparency = 0.88
	cardShadow.BorderSizePixel = 0
	cardShadow.ZIndex = 11
	cardShadow.Parent = holder
	Instance.new("UICorner", cardShadow).CornerRadius = UDim.new(0, 12)

	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 1, 0)
	card.BackgroundColor3 = C.RowBG
	card.BackgroundTransparency = 0.95
	card.BorderSizePixel = 0
	card.ZIndex = 12
	card.Parent = holder
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)

	local stroke = Instance.new("UIStroke", card)
	stroke.Color = C.Stroke
	stroke.Thickness = 1
	stroke.Transparency = 0.86

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -20, 0, 18)
	titleLbl.Position = UDim2.new(0, 14, 0, 6)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = "Mastery Farm Island (Sea 3)"
	titleLbl.TextColor3 = C.Text
	titleLbl.Font = Enum.Font.GothamMedium
	titleLbl.TextSize = 13
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.ZIndex = 13
	titleLbl.Parent = card

	local displayBtn = Instance.new("TextButton")
	displayBtn.Size = UDim2.new(1, -28, 0, 24)
	displayBtn.Position = UDim2.new(0, 14, 0, 26)
	displayBtn.BackgroundColor3 = C.Glass
	displayBtn.BackgroundTransparency = 0.3
	displayBtn.Text = ""
	displayBtn.Font = Enum.Font.Gotham
	displayBtn.TextSize = 12
	displayBtn.TextColor3 = C.Text
	displayBtn.TextXAlignment = Enum.TextXAlignment.Left
	displayBtn.ZIndex = 13
	displayBtn.Parent = card
	Instance.new("UICorner", displayBtn).CornerRadius = UDim.new(0, 6)

	local displayLabel = Instance.new("TextLabel")
	displayLabel.Size = UDim2.new(1, -24, 1, 0)
	displayLabel.Position = UDim2.new(0, 10, 0, 0)
	displayLabel.BackgroundTransparency = 1
	displayLabel.Text = ""
	displayLabel.TextColor3 = C.Text
	displayLabel.Font = Enum.Font.Gotham
	displayLabel.TextSize = 12
	displayLabel.TextXAlignment = Enum.TextXAlignment.Left
	displayLabel.TextTruncate = Enum.TextTruncate.AtEnd
	displayLabel.ZIndex = 14
	displayLabel.Parent = displayBtn

	local arrow = Instance.new("TextLabel")
	arrow.Size = UDim2.new(0, 16, 0, 16)
	arrow.Position = UDim2.new(1, -22, 0.5, -8)
	arrow.BackgroundTransparency = 1
	arrow.Text = "v"
	arrow.TextColor3 = C.TextMuted
	arrow.Font = Enum.Font.GothamBold
	arrow.TextSize = 10
	arrow.ZIndex = 14
	arrow.Parent = displayBtn

	local expanded = false
	local ITEM_H = 32
	local DROP_H = 2 * ITEM_H + 8

	local dropFrame = Instance.new("Frame")
	dropFrame.Size = UDim2.new(1, -28, 0, DROP_H)
	dropFrame.Position = UDim2.new(0, 14, 0, 54)
	dropFrame.BackgroundColor3 = C.Glass
	dropFrame.BackgroundTransparency = 0.15
	dropFrame.BorderSizePixel = 0
	dropFrame.ClipsDescendants = true
	dropFrame.Visible = false
	dropFrame.ZIndex = 50
	dropFrame.Parent = card
	Instance.new("UICorner", dropFrame).CornerRadius = UDim.new(0, 8)

	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, 0, 1, 0)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 3
	scroll.ScrollBarImageColor3 = C.Scroll
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ZIndex = 51
	scroll.Parent = dropFrame
	Instance.new("UIPadding", scroll).PaddingTop = UDim.new(0, 4)
	Instance.new("UIListLayout", scroll).Padding = UDim.new(0, 2)

	local function updateDisplay()
		for _, opt in ipairs(IslandOptions) do
			if opt.Key == AutoFarm.Config.Island then
				displayLabel.Text = opt.Label
				return
			end
		end
		displayLabel.Text = tostring(AutoFarm.Config.Island)
	end
	updateDisplay()

	local toggleDropdown
	local rows = {}
	local ITEM_BG_ON = Color3.fromRGB(102, 199, 176)
	local ITEM_BG_OFF = Color3.fromRGB(255, 255, 255)

	local function refreshRows()
		for _, r in ipairs(rows) do
			local sel = (r.Key == AutoFarm.Config.Island)
			r.Item.BackgroundColor3 = sel and ITEM_BG_ON or ITEM_BG_OFF
			r.Item.BackgroundTransparency = sel and 0.85 or 0.95
			r.Checkbox.BackgroundColor3 = sel and C.TrackOn or C.TrackOff
			r.Check.Text = sel and "+" or ""
		end
	end

	for i, opt in ipairs(IslandOptions) do
		local on = (opt.Key == AutoFarm.Config.Island)
		local item = Instance.new("Frame")
		item.Size = UDim2.new(1, 0, 0, ITEM_H)
		item.LayoutOrder = i
		item.BackgroundColor3 = on and ITEM_BG_ON or ITEM_BG_OFF
		item.BackgroundTransparency = on and 0.85 or 0.95
		item.BorderSizePixel = 0
		item.ZIndex = 52
		item.Parent = scroll
		Instance.new("UICorner", item).CornerRadius = UDim.new(0, 6)

		local checkbox = Instance.new("Frame")
		checkbox.Size = UDim2.new(0, 18, 0, 18)
		checkbox.Position = UDim2.new(0, 10, 0.5, -9)
		checkbox.BackgroundColor3 = on and C.TrackOn or C.TrackOff
		checkbox.BorderSizePixel = 0
		checkbox.ZIndex = 53
		checkbox.Parent = item
		Instance.new("UICorner", checkbox).CornerRadius = UDim.new(0, 4)

		local check = Instance.new("TextLabel")
		check.Size = UDim2.new(1, 0, 1, 0)
		check.BackgroundTransparency = 1
		check.Text = on and "+" or ""
		check.TextColor3 = Color3.new(1, 1, 1)
		check.Font = Enum.Font.GothamBold
		check.TextSize = 12
		check.ZIndex = 54
		check.Parent = checkbox

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -40, 1, 0)
		label.Position = UDim2.new(0, 36, 0, 0)
		label.BackgroundTransparency = 1
		label.Text = opt.Label
		label.TextColor3 = C.Text
		label.Font = Enum.Font.GothamMedium
		label.TextSize = 13
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.ZIndex = 53
		label.Parent = item

		local hitBtn = Instance.new("TextButton")
		hitBtn.Size = UDim2.new(1, 0, 1, 0)
		hitBtn.BackgroundTransparency = 1
		hitBtn.Text = ""
		hitBtn.ZIndex = 55
		hitBtn.Parent = item

		hitBtn.MouseButton1Click:Connect(function()
			AutoFarm.Config.Island = opt.Key
			refreshRows()
			updateDisplay()
			if _G.StatusLabel then _G.StatusLabel.Text = "Island: " .. opt.Label end
			if expanded then toggleDropdown() end
		end)

		rows[#rows + 1] = { Item = item, Checkbox = checkbox, Check = check, Key = opt.Key }
	end

	toggleDropdown = function()
		expanded = not expanded
		dropFrame.Visible = expanded
		arrow.Text = expanded and "^" or "v"
		if expanded then
			card.Size = UDim2.new(1, 0, 0, 48 + DROP_H + 8)
			holder.Size = UDim2.new(1, 0, 0, 48 + DROP_H + 8)
		else
			card.Size = UDim2.new(1, 0, 1, 0)
			holder.Size = UDim2.new(1, 0, 0, 48)
		end
	end

	displayBtn.MouseButton1Click:Connect(toggleDropdown)

	table.insert(pageCards[parent], {
		Holder = holder, Card = card, CardShadow = cardShadow, Stroke = stroke, Title = titleLbl, Desc = nil,
		Track = nil, TrackStroke = nil, Knob = nil, On = false,
		Display = displayBtn, DisplayLabel = displayLabel, Arrow = arrow
	})
end
-- ===================== WEAPON PICKER (single select Settings) =====================
local WeaponOptions = {
	{ Key = "Melee", Label = "Melee" },
	{ Key = "Sword", Label = "Sword" },
	{ Key = "Gun", Label = "Gun" },
	{ Key = "Fruit", Label = "Blox Fruit" },
}
local function CreateWeaponDropdown(parent)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, 0, 0, 48)
	holder.BackgroundTransparency = 1
	holder.ClipsDescendants = false
	holder.ZIndex = 12
	holder.Parent = parent

	local cardShadow = Instance.new("Frame")
	cardShadow.Size = UDim2.new(1, 0, 1, 0)
	cardShadow.Position = UDim2.new(0, 0, 0, 2)
	cardShadow.BackgroundColor3 = C.Shadow
	cardShadow.BackgroundTransparency = 0.88
	cardShadow.BorderSizePixel = 0
	cardShadow.ZIndex = 11
	cardShadow.Parent = holder
	Instance.new("UICorner", cardShadow).CornerRadius = UDim.new(0, 12)

	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 1, 0)
	card.BackgroundColor3 = C.RowBG
	card.BackgroundTransparency = 0.95
	card.BorderSizePixel = 0
	card.ZIndex = 12
	card.Parent = holder
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)

	local stroke = Instance.new("UIStroke", card)
	stroke.Color = C.Stroke
	stroke.Thickness = 1
	stroke.Transparency = 0.86

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -20, 0, 18)
	titleLbl.Position = UDim2.new(0, 14, 0, 6)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = "Select Weapon (auto-equip while farming)"
	titleLbl.TextColor3 = C.Text
	titleLbl.Font = Enum.Font.GothamMedium
	titleLbl.TextSize = 13
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.ZIndex = 13
	titleLbl.Parent = card

	local displayBtn = Instance.new("TextButton")
	displayBtn.Size = UDim2.new(1, -28, 0, 24)
	displayBtn.Position = UDim2.new(0, 14, 0, 26)
	displayBtn.BackgroundColor3 = C.Glass
	displayBtn.BackgroundTransparency = 0.3
	displayBtn.Text = ""
	displayBtn.Font = Enum.Font.Gotham
	displayBtn.TextSize = 12
	displayBtn.TextColor3 = C.Text
	displayBtn.TextXAlignment = Enum.TextXAlignment.Left
	displayBtn.ZIndex = 13
	displayBtn.Parent = card
	Instance.new("UICorner", displayBtn).CornerRadius = UDim.new(0, 6)

	local displayLabel = Instance.new("TextLabel")
	displayLabel.Size = UDim2.new(1, -24, 1, 0)
	displayLabel.Position = UDim2.new(0, 10, 0, 0)
	displayLabel.BackgroundTransparency = 1
	displayLabel.Text = AutoFarm.Config.Weapon or "Melee"
	displayLabel.TextColor3 = C.Text
	displayLabel.Font = Enum.Font.Gotham
	displayLabel.TextSize = 12
	displayLabel.TextXAlignment = Enum.TextXAlignment.Left
	displayLabel.TextTruncate = Enum.TextTruncate.AtEnd
	displayLabel.ZIndex = 14
	displayLabel.Parent = displayBtn

	local arrow = Instance.new("TextLabel")
	arrow.Size = UDim2.new(0, 16, 0, 16)
	arrow.Position = UDim2.new(1, -22, 0.5, -8)
	arrow.BackgroundTransparency = 1
	arrow.Text = "v"
	arrow.TextColor3 = C.TextMuted
	arrow.Font = Enum.Font.GothamBold
	arrow.TextSize = 10
	arrow.ZIndex = 14
	arrow.Parent = displayBtn

	local expanded = false
	local ITEM_H = 32
	local MAX_VISIBLE = 5
	local DROP_H = MAX_VISIBLE * ITEM_H + 8

	local dropFrame = Instance.new("Frame")
	dropFrame.Size = UDim2.new(1, -28, 0, DROP_H)
	dropFrame.Position = UDim2.new(0, 14, 0, 54)
	dropFrame.BackgroundColor3 = C.Glass
	dropFrame.BackgroundTransparency = 0.15
	dropFrame.BorderSizePixel = 0
	dropFrame.ClipsDescendants = true
	dropFrame.Visible = false
	dropFrame.ZIndex = 50
	dropFrame.Parent = card
	Instance.new("UICorner", dropFrame).CornerRadius = UDim.new(0, 8)

	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, 0, 1, 0)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 3
	scroll.ScrollBarImageColor3 = C.Scroll
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ZIndex = 51
	scroll.Parent = dropFrame
	Instance.new("UIPadding", scroll).PaddingTop = UDim.new(0, 4)
	Instance.new("UIListLayout", scroll).Padding = UDim.new(0, 2)

	local function updateDisplay()
		displayLabel.Text = AutoFarm.Config.Weapon or "Melee"
	end

	local toggleDropdown
	local rows = {}
	local ITEM_BG_ON = Color3.fromRGB(102, 199, 176)
	local ITEM_BG_OFF = Color3.fromRGB(255, 255, 255)

	local function refreshRows()
		for _, r in ipairs(rows) do
			local sel = (r.Key == AutoFarm.Config.Weapon)
			r.Item.BackgroundColor3 = sel and ITEM_BG_ON or ITEM_BG_OFF
			r.Item.BackgroundTransparency = sel and 0.85 or 0.95
			r.Checkbox.BackgroundColor3 = sel and C.TrackOn or C.TrackOff
			r.Check.Text = sel and "+" or ""
		end
	end

	for i, opt in ipairs(WeaponOptions) do
		local on = (opt.Key == AutoFarm.Config.Weapon)
		local item = Instance.new("Frame")
		item.Size = UDim2.new(1, 0, 0, ITEM_H)
		item.LayoutOrder = i
		item.BackgroundColor3 = on and ITEM_BG_ON or ITEM_BG_OFF
		item.BackgroundTransparency = on and 0.85 or 0.95
		item.BorderSizePixel = 0
		item.ZIndex = 52
		item.Parent = scroll
		Instance.new("UICorner", item).CornerRadius = UDim.new(0, 6)

		local checkbox = Instance.new("Frame")
		checkbox.Size = UDim2.new(0, 18, 0, 18)
		checkbox.Position = UDim2.new(0, 10, 0.5, -9)
		checkbox.BackgroundColor3 = on and C.TrackOn or C.TrackOff
		checkbox.BorderSizePixel = 0
		checkbox.ZIndex = 53
		checkbox.Parent = item
		Instance.new("UICorner", checkbox).CornerRadius = UDim.new(0, 4)

		local check = Instance.new("TextLabel")
		check.Size = UDim2.new(1, 0, 1, 0)
		check.BackgroundTransparency = 1
		check.Text = on and "+" or ""
		check.TextColor3 = Color3.new(1, 1, 1)
		check.Font = Enum.Font.GothamBold
		check.TextSize = 12
		check.ZIndex = 54
		check.Parent = checkbox

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -40, 1, 0)
		label.Position = UDim2.new(0, 36, 0, 0)
		label.BackgroundTransparency = 1
		label.Text = opt.Label
		label.TextColor3 = C.Text
		label.Font = Enum.Font.GothamMedium
		label.TextSize = 13
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.ZIndex = 53
		label.Parent = item

		local hitBtn = Instance.new("TextButton")
		hitBtn.Size = UDim2.new(1, 0, 1, 0)
		hitBtn.BackgroundTransparency = 1
		hitBtn.Text = ""
		hitBtn.ZIndex = 55
		hitBtn.Parent = item

		hitBtn.MouseButton1Click:Connect(function()
			AutoFarm.Config.Weapon = opt.Key
			refreshRows()
			updateDisplay()
			if _G.StatusLabel then _G.StatusLabel.Text = "Weapon: " .. opt.Key end
			if expanded then toggleDropdown() end
		end)

		rows[#rows + 1] = { Item = item, Checkbox = checkbox, Check = check, Key = opt.Key }
	end

	toggleDropdown = function()
		expanded = not expanded
		dropFrame.Visible = expanded
		arrow.Text = expanded and "^" or "v"
		if expanded then
			card.Size = UDim2.new(1, 0, 0, 48 + DROP_H + 8)
			holder.Size = UDim2.new(1, 0, 0, 48 + DROP_H + 8)
		else
			card.Size = UDim2.new(1, 0, 1, 0)
			holder.Size = UDim2.new(1, 0, 0, 48)
		end
	end

	displayBtn.MouseButton1Click:Connect(toggleDropdown)

	table.insert(pageCards[parent], {
		Holder = holder, Card = card, CardShadow = cardShadow, Stroke = stroke, Title = titleLbl, Desc = nil,
		Track = nil, TrackStroke = nil, Knob = nil, On = false,
		Display = displayBtn, DisplayLabel = displayLabel, Arrow = arrow
	})
end

-- UI_TAIL_IIFE_BEGIN: wrap UI tail so main chunk stays under Luau 200-local limit
(function()
-- ===================== PAGES SETUP =====================
local InfoPage = CreatePage("Information")
local FarmingPage = CreatePage("Farming")
local SettingsPage = CreatePage("Settings")

local function CreateInfoCard(parent, title, getFn)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, 0, 0, 40)
	holder.BackgroundTransparency = 1
	holder.BorderSizePixel = 0
	holder.ZIndex = 12
	holder.Parent = parent

	local cardShadow = Instance.new("Frame")
	cardShadow.Size = UDim2.new(1, 0, 1, 0)
	cardShadow.Position = UDim2.new(0, 0, 0, 2)
	cardShadow.BackgroundColor3 = C.Shadow
	cardShadow.BackgroundTransparency = 0.88
	cardShadow.BorderSizePixel = 0
	cardShadow.ZIndex = 11
	cardShadow.Parent = holder
	Instance.new("UICorner", cardShadow).CornerRadius = UDim.new(0, 12)

	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 1, 0)
	card.BackgroundColor3 = C.RowBG
	card.BackgroundTransparency = 0.95
	card.BorderSizePixel = 0
	card.ZIndex = 12
	card.Parent = holder
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)

	local stroke = Instance.new("UIStroke", card)
	stroke.Color = C.Stroke
	stroke.Thickness = 1
	stroke.Transparency = 0.86

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -170, 0, 20)
	titleLbl.Position = UDim2.new(0, 14, 0, 10)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = title
	titleLbl.TextColor3 = C.TextMuted
	titleLbl.Font = Enum.Font.GothamMedium
	titleLbl.TextSize = 13
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.ZIndex = 13
	titleLbl.Parent = card

	local valueLbl = Instance.new("TextLabel")
	valueLbl.Size = UDim2.new(0, 150, 0, 20)
	valueLbl.Position = UDim2.new(1, -164, 0, 10)
	valueLbl.BackgroundTransparency = 1
	valueLbl.Text = "-"
	valueLbl.TextColor3 = C.Text
	valueLbl.Font = Enum.Font.Gotham
	valueLbl.TextSize = 13
	valueLbl.TextXAlignment = Enum.TextXAlignment.Right
	valueLbl.TextTruncate = Enum.TextTruncate.AtEnd
	valueLbl.ZIndex = 13
	valueLbl.Parent = card

	local item = {
		Holder = holder, Card = card, CardShadow = cardShadow, Stroke = stroke,
		Title = titleLbl, Desc = nil, Track = nil, TrackStroke = nil, Knob = nil, On = false,
		ValueLbl = valueLbl,
	}
	item.Set = function(v)
		valueLbl.Text = (v == nil) and "-" or tostring(v)
	end
	item.Get = getFn
	table.insert(pageCards[parent], item)
	return item
end

local function dataVal(name)
	local ok, v = pcall(function() return plr.Data[name].Value end)
	if ok and v ~= nil then return v end
	return nil
end

local function findIslandByName(names)
	for _, n in ipairs(names) do
		local m = workspace.Map and workspace.Map:FindFirstChild(n)
		if m then return m end
		local loc = workspace:FindFirstChild("_WorldOrigin")
			and workspace._WorldOrigin:FindFirstChild("Locations")
		local l = loc and loc:FindFirstChild(n)
		if l then return l end
	end
	return nil
end

local infoItems = {}
local function addInfo(title, getFn)
	infoItems[#infoItems + 1] = CreateInfoCard(InfoPage, title, getFn)
end

addInfo("Player", function() return plr.Name end)
addInfo("Level", function() return dataVal("Level") or "?" end)
addInfo("Experience", function() return dataVal("Exp") or dataVal("Experience") or "?" end)
addInfo("Beli", function() local v = dataVal("Beli") return v and string.format("%.0f", v) or "?" end)
addInfo("Fragments", function() local v = dataVal("Fragments") return v and string.format("%.0f", v) or "?" end)
addInfo("Stat Points", function() return dataVal("Points") or "?" end)
addInfo("Race", function() return dataVal("Race") or "?" end)
addInfo("Sea", function() return "Sea" .. SeaIndex end)
addInfo("Server Uptime", function()
	-- game-time property cua workspace ben client chi dem thoi gian MINH ket noi (sai) -> khong dung
	-- nguon 1: tick() - min(TimeIn) cua _WorldOrigin.Locations (3nn_main:1816/1834 dung cai nay lam reference server)
	-- nguon 2: time() (docs Roblox goi thay cho game-time property)
	local session = workspace.DistributedGameTime or 0
	local age = 0
	local loc = workspace:FindFirstChild("_WorldOrigin")
	loc = loc and loc:FindFirstChild("Locations")
	if loc then
		local minT = math.huge
		for _, l in ipairs(loc:GetChildren()) do
			local v = l:GetAttribute("TimeIn")
			if type(v) == "number" and v > 1000000000 and v < minT then minT = v end
		end
		if minT < math.huge then
			local a = tick() - minT
			if a >= 0 and a < 2592000 then age = a end -- hop le: < 30 ngay
		end
	end
	local okT, tval = pcall(time)
	tval = (okT and type(tval) == "number") and tval or 0
	if age > 0 and age >= session then
		-- TimeIn truoc khi minh vao -> chinh la server start
	elseif tval >= session + 60 then
		age = tval -- time() lon hon session ro rang -> server uptime
	else
		age = -1 -- khong du du lieu -> hien "?"
	end
	if age < 0 then return "?" end
	return string.format("%.0fh %.0fm %.0fs",
		math.floor(age / 3600), math.floor(age / 60 % 60), math.floor(age % 60))
end)
addInfo("Island", function()
	local root = getRoot()
	return root and getIslandName(root.Position) or "?"
end)
addInfo("Quest", function()
	if NameMon then return tostring(NameMon) .. " (" .. tostring(NameQuest) .. ")" end
	return "not accepted"
end)
addInfo("Equipped Weapon", function()
	local c = plr.Character
	local t = c and c:FindFirstChildOfClass("Tool")
	return t and t.Name or "-"
end)
addInfo("Mirage", function()
	return findIslandByName({ "MysticIsland", "Mirage Island" }) and "SPAWNED" or "not spawned"
end)
addInfo("Kitsune", function()
	return findIslandByName({ "KitsuneIsland", "Kitsune Island" }) and "SPAWNED" or "not spawned"
end)
addInfo("Farm Status", function()
	return tostring(AutoFarm.Status) .. " | mode=" .. tostring(AutoFarm.Mode)
		.. (AutoFarm.Enabled and " | ON" or " | OFF")
end)

task.spawn(function()
	while ScreenGui and ScreenGui.Parent do
		for _, item in ipairs(infoItems) do
			local ok, v = pcall(item.Get)
			if ok then item.Set(v) end
		end
		task.wait(1)
	end
end)

-- ==== FARMING: 3 che do (chi 1 ON cung luc) ====
local modeToggles = {}
local function setMode(mode, v)
	if v then
		for m, t in pairs(modeToggles) do
			if m ~= mode and t.On then t.Set(false, true) end
		end
		AutoFarm.Mode = mode
		if not AutoFarm.Enabled then AutoFarm.Start() end
		if _G.StatusLabel then _G.StatusLabel.Text = "Farm " .. mode .. " ON" end
	else
		if AutoFarm.Enabled and AutoFarm.Mode == mode then
			AutoFarm.Stop()
			if _G.StatusLabel then _G.StatusLabel.Text = "Idle" end
		end
	end
end

modeToggles["Normal"] = CreateToggle(FarmingPage, "Farm Levels", "Farm level quests by level (Normal mode)", function(v)
	setMode("Normal", v)
end)
modeToggles["Nearest"] = CreateToggle(FarmingPage, "Farm Nearest", "Attack nearest monsters (range " .. tostring(AutoFarm.Config.NearestRange) .. " studs)", function(v)
	setMode("Nearest", v)
end)
modeToggles["Material"] = CreateToggle(FarmingPage, "Farm Material", "Farm the material selected in the dropdown", function(v)
	setMode("Material", v)
end)

CreateMaterialDropdown(FarmingPage)

InfoPage.Visible = true
-- ==== AUTO MASTERY (Mode Mastery): bay toi dao + farm mastery (khong quest) ====
	modeToggles["Mastery"] = CreateToggle(FarmingPage, "Auto Mastery", "Fly to selected island + farm mastery (no level quest)", function(v)
	setMode("Mastery", v)
end)

local methodToggles = {}
local function setMethod(m, v)
	if v then
		for mm, t in pairs(methodToggles) do
			if mm ~= m and t.On then t.Set(false, true) end
		end
		AutoFarm.Config.Method = m
		if _G.StatusLabel then _G.StatusLabel.Text = "Mastery: " .. m end
	else
		if AutoFarm.Config.Method == m then methodToggles[m].Set(true, true) end
	end
end
	methodToggles["Fruit"] = CreateToggle(FarmingPage, "Mastery: Fruit", "Build mastery with Blox Fruit (skills Z X C V F)", function(v)
	setMethod("Fruit", v)
end)
	methodToggles["Gun"] = CreateToggle(FarmingPage, "Mastery: Gun", "Shoot + skills (Z/X only)", function(v)
	setMethod("Gun", v)
end)
methodToggles[AutoFarm.Config.Method].Set(true, true)

CreateIslandDropdown(FarmingPage)
CreateSkillDropdown(FarmingPage)
-- ===================== SETTINGS: weapon picker + toggles =====================
CreateWeaponDropdown(SettingsPage)

local hakiToggle = CreateToggle(SettingsPage, "Auto Haki", "Automatically turn on Aura (Buso) on join/respawn", function(v)
	AutoFarm.Config.AutoHaki = v
	if _G.StatusLabel then _G.StatusLabel.Text = v and "Auto Haki ON" or "Auto Haki OFF" end
end)
hakiToggle.Set(AutoFarm.Config.AutoHaki, true)

local m1Toggle = CreateToggle(SettingsPage, "Auto M1", "Auto attack: LeftClickRemote if fruit, register if melee", function(v)
	AutoFarm.Config.AutoM1 = v
	if _G.StatusLabel then _G.StatusLabel.Text = v and "Auto M1 ON" or "Auto M1 OFF" end
end)
m1Toggle.Set(AutoFarm.Config.AutoM1, true)

-- ===================== AUTO TURN ON RACE V3/V4 (remote, khong dung VIM key) =====================
-- source 3nn:4524 -> CommE ActivateAbility (V3 ability, fire moi 3s)
local autoV3 = false
local v3Toggle = CreateToggle(SettingsPage, "Auto Turn On V3", "Fire CommE ActivateAbility every 3s (turn on race V3 ability)", function(v)
	autoV3 = v
	if _G.StatusLabel then _G.StatusLabel.Text = v and "Race V3 ON" or "Race V3 OFF" end
	if v then
		task.spawn(function()
			while autoV3 do
				pcall(function()
					game:GetService("ReplicatedStorage").Remotes.CommE:FireServer("ActivateAbility")
				end)
				task.wait(3)
			end
		end)
	end
end)
v3Toggle.Set(false, true)

-- source 3nn:4500 TurnOnV4 -> tool Awakening awaken remote
local function turnOnV4()
	local c = plr.Character
	local e = c and c:FindFirstChild("RaceEnergy")
	local tr = c and c:FindFirstChild("RaceTransformed")
	if not e or e.Value < 1 or not tr or tr.Value then return end
	local aw = plr.Backpack:FindFirstChild("Awakening") or c:FindFirstChild("Awakening")
	if aw then
		aw.RemoteFunction:InvokeServer(true)
	end
end
local autoV4 = false
local v4Toggle = CreateToggle(SettingsPage, "Auto Turn On V4", "Auto awaken race V4 when RaceEnergy is ready", function(v)
	autoV4 = v
	if _G.StatusLabel then _G.StatusLabel.Text = v and "Race V4 ON" or "Race V4 OFF" end
	if v then
		task.spawn(function()
			while autoV4 do
				pcall(turnOnV4)
				task.wait(1)
			end
		end)
	end
end)
v4Toggle.Set(false, true)

-- ===================== REDEEM ALL CODES =====================
-- source: message31:359 / 3nn:273 -> game.ReplicatedStorage.Remotes.Redeem:InvokeServer(code)
-- list active T10/2026 (wiki codes + dexerto/digitalcitizen/driffle + pcgamesn 09-25). Gom ca 3 code Stat Reset.
local REDEEM_CODES = {
	"EASTEREXP", "SUB2GAMERROBOT_EXP1", "AXIORE", "BLUXXY", "BIGNEWS", "CHANDLER",
	"ENYU_IS_PRO", "FUDD10", "FUDD10_V2", "JCWK", "KITTGAMING", "MAGICBUS",
	"STARCODEHEO", "STRAWHATMAINE", "SUB2CAPTAINMAUI", "SUB2DAIGROCK", "SUB2FER999",
	"SUB2NOOBMASTER123", "SUB2OFFICIALNOOBIE", "TANTAIGAMING", "THEGREATACE",
	"1lostadmin", "PLEASEZAKINEEDTHIS",
	"KITT_RESET", "SUB2GAMERROBOT_RESET1", "Sub2UncleKizaru",
}

local function CreateActionButton(parent, title, desc, onRun, btnLabel)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, 0, 0, 58)
	holder.BackgroundTransparency = 1
	holder.BorderSizePixel = 0
	holder.ZIndex = 12
	holder.Parent = parent

	local cardShadow = Instance.new("Frame")
	cardShadow.Size = UDim2.new(1, 0, 1, 0)
	cardShadow.Position = UDim2.new(0, 0, 0, 2)
	cardShadow.BackgroundColor3 = C.Shadow
	cardShadow.BackgroundTransparency = 0.88
	cardShadow.BorderSizePixel = 0
	cardShadow.ZIndex = 11
	cardShadow.Parent = holder
	Instance.new("UICorner", cardShadow).CornerRadius = UDim.new(0, 12)

	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 1, 0)
	card.BackgroundColor3 = C.RowBG
	card.BackgroundTransparency = 0.95
	card.BorderSizePixel = 0
	card.ZIndex = 12
	card.Parent = holder
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)

	local stroke = Instance.new("UIStroke", card)
	stroke.Color = C.Stroke
	stroke.Thickness = 1
	stroke.Transparency = 0.86

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -132, 0, 20)
	titleLbl.Position = UDim2.new(0, 14, 0, 9)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = title
	titleLbl.TextColor3 = C.Text
	titleLbl.Font = Enum.Font.GothamMedium
	titleLbl.TextSize = 14
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.ZIndex = 13
	titleLbl.Parent = card

	local descLbl = Instance.new("TextLabel")
	descLbl.Size = UDim2.new(1, -132, 0, 16)
	descLbl.Position = UDim2.new(0, 14, 0, 31)
	descLbl.BackgroundTransparency = 1
	descLbl.Text = desc
	descLbl.TextColor3 = C.TextMuted
	descLbl.Font = Enum.Font.Gotham
	descLbl.TextSize = 12
	descLbl.TextXAlignment = Enum.TextXAlignment.Left
	descLbl.ZIndex = 13
	descLbl.Parent = card

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 110, 0, 30)
	btn.Position = UDim2.new(1, -120, 0.5, -15)
	btn.BackgroundColor3 = C.BtnBG
	btn.BackgroundTransparency = 0.15
	btn.BorderSizePixel = 0
	btn.Text = btnLabel or "Redeem All"
	btn.TextColor3 = Color3.fromRGB(28, 40, 62)
	btn.Font = Enum.Font.GothamMedium
	btn.TextSize = 13
	btn.ZIndex = 14
	btn.Parent = card
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
	local btnStroke = Instance.new("UIStroke", btn)
	btnStroke.Color = C.Stroke
	btnStroke.Thickness = 1
	btnStroke.Transparency = 0.75

	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TWEEN, {BackgroundTransparency = 0}):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TWEEN, {BackgroundTransparency = 0.15}):Play()
	end)
	btn.MouseButton1Click:Connect(function()
		if onRun then onRun() end
	end)

	table.insert(pageCards[parent], {
		Holder = holder, Card = card, CardShadow = cardShadow, Stroke = stroke,
		Title = titleLbl, Desc = descLbl, Track = nil, TrackStroke = nil, Knob = nil, On = false,
		Btn = btn, BtnStroke = btnStroke,
	})

	return {
		Btn = btn,
		SetStatus = function(t)
			descLbl.Text = t
		end,
	}
end

local redeemBtn
local redeeming = false
local function runRedeem()
	if redeeming then return end
	redeeming = true
	redeemBtn.Btn.Text = "..."
	task.spawn(function()
		local okN, badN = 0, 0
		for i, code in ipairs(REDEEM_CODES) do
			redeemBtn.SetStatus("Redeeming (" .. i .. "/" .. #REDEEM_CODES .. "): " .. code)
			local ok, res = pcall(function()
				return game.ReplicatedStorage.Remotes.Redeem:InvokeServer(code)
			end)
			local s = ok and tostring(res or "") or ""
			if res == true or (s ~= "" and string.find(string.upper(s), "SUCC")) then
				okN = okN + 1
			else
				badN = badN + 1
			end
			task.wait(0.2)
		end
		redeemBtn.SetStatus("Done: " .. okN .. " success, " .. badN .. " failed/already redeemed")
		redeemBtn.Btn.Text = "Redeem All"
		redeeming = false
	end)
end
redeemBtn = CreateActionButton(SettingsPage, "Redeem All Codes", "Redeem all active codes (2x EXP, Beli, title)", runRedeem)

-- ===================== MAX FPS (strip VFX + anti respawn) =====================
local FPS_VFX = {
	ParticleEmitter = true, Beam = true, Trail = true,
	PointLight = true, SpotLight = true, Fire = true,
	Smoke = true, Sparkles = true,
}

local fpsAnti = false
local fpsConns = {}
local fpsBtn
local fpsAntiToggle

local function fpsIsTarget(d)
	return FPS_VFX[d.ClassName] == true or d:IsA("BillboardGui")
end

local function fpsStrip(root)
	if not root then return end
	for _, d in ipairs(root:GetDescendants()) do
		if fpsIsTarget(d) then
			pcall(function() d:Destroy() end)
		end
	end
end

local function fpsStripChar(char)
	if not char then return end
	task.defer(function()
		pcall(fpsStrip, char)
	end)
end

local function fpsBoostRun()
	local n0 = 0
	pcall(function()
		for _, d in ipairs(workspace:GetDescendants()) do
			if fpsIsTarget(d) then n0 = n0 + 1 end
		end
	end)
	pcall(fpsStrip, workspace)
	local RS = game.ReplicatedStorage
	pcall(fpsStrip, RS:FindFirstChild("Assets"))
	pcall(fpsStrip, RS:FindFirstChild("Controllers"))
	pcall(function()
		for _, c in ipairs(game.Lighting:GetChildren()) do
			if c:IsA("PostEffect") or c:IsA("Atmosphere") then
				pcall(function() c:Destroy() end)
			end
		end
	end)
	pcall(function()
		workspace.WaterWaveSize = 0
		workspace.WaterReflectance = 0
	end)
	return n0
end

local function fpsHookIfFirst()
	if #fpsConns > 0 then return end
	fpsConns[#fpsConns + 1] = workspace.DescendantAdded:Connect(function(d)
		if fpsAnti and fpsIsTarget(d) then
			task.defer(function() pcall(function() d:Destroy() end) end)
		end
	end)
	local function hookPlayer(p)
		p.CharacterAdded:Connect(function(char)
			if fpsAnti then fpsStripChar(char) end
		end)
	end
	for _, p in ipairs(game.Players:GetPlayers()) do
		pcall(hookPlayer, p)
	end
	fpsConns[#fpsConns + 1] = game.Players.PlayerAdded:Connect(hookPlayer)
	pcall(hookPlayer, game.Players.LocalPlayer)
end

fpsBtn = CreateActionButton(SettingsPage, "Max FPS (strip VFX)", "Xoa het VFX/PostFX/billboard + hook chong respawn. Rejoin de hoi", function()
	fpsBtn.Btn.Text = "..."
	fpsBtn.SetStatus("Dang strip VFX ...")
	task.spawn(function()
		local n = fpsBoostRun()
		fpsHookIfFirst()
		fpsAnti = true
		fpsAntiToggle.Set(true, true)
		for _, p in ipairs(game.Players:GetPlayers()) do
			pcall(function() fpsStripChar(p.Character) end)
		end
		fpsBtn.Btn.Text = "Max FPS"
		fpsBtn.SetStatus("Da xoa " .. tostring(n) .. " object + anti-respawn ON (rejoin de hoi)")
	end)
end, "Enable")

fpsAntiToggle = CreateToggle(SettingsPage, "Anti Effect Respawn", "Hook tu xoa VFX/billboard moi sinh ra (bat sau khi nhan Max FPS)", function(v)
	fpsAnti = v
	if v and #fpsConns == 0 then
		fpsBtn.SetStatus("Nhan Max FPS truoc de strip lan dau + setup hook")
	end
end)

-- ===================== MAX FPS PRO (stealth + sweep + flatten) =====================
local fpsStealthOn = false
local fpsUiOff = false

local function fpsStealthModel(model)
	if not model then return end
	pcall(function()
		for _, d in ipairs(model:GetDescendants()) do
			local cn = d.ClassName
			if cn == "Accessory" or d:IsA("Clothing") or d:IsA("ShirtGraphic") or d:IsA("ForceField") then
				pcall(function() d:Destroy() end)
			elseif d:IsA("BasePart") then
				pcall(function()
					d.Transparency = 1
					d.LocalTransparencyModifier = 1
				end)
			elseif d:IsA("Decal") or d:IsA("Texture") or cn == "ParticleEmitter" or cn == "Trail"
				or cn == "Beam" or cn == "Sound" or cn == "Highlight" or d:IsA("BillboardGui")
				or cn == "PointLight" or cn == "SpotLight" then
				pcall(function() d:Destroy() end)
			elseif d:IsA("Animator") then
				pcall(function() d:Destroy() end)
			end
		end
	end)
end

local function fpsStealthAll()
	for _, p in ipairs(game.Players:GetPlayers()) do
		if p ~= plr then
			pcall(fpsStealthModel, p.Character)
		end
	end
	for _, folderName in ipairs({ "Enemies", "NPCs", "SeaEvents", "SeaBeasts", "Boats" }) do
		local f = workspace:FindFirstChild(folderName)
		if f then
			for _, c in ipairs(f:GetChildren()) do
				pcall(fpsStealthModel, c)
			end
		end
	end
end

local function fpsStripExtras()
	pcall(function()
		for _, d in ipairs(workspace:GetDescendants()) do
			local cn = d.ClassName
			if cn == "Sound" or cn == "Highlight" or d:IsA("BillboardGui") or d:IsA("Decal")
				or d:IsA("Texture") or cn == "ParticleEmitter" or cn == "Beam" or cn == "Trail" then
				pcall(function() d:Destroy() end)
			end
		end
	end)
end

local function fpsFlattenMap()
	pcall(function()
		local map = workspace:FindFirstChild("Map")
		if map then
			for _, d in ipairs(map:GetDescendants()) do
				if d:IsA("BasePart") then
					pcall(function() d.Material = Enum.Material.SmoothPlastic end)
				elseif d:IsA("Decal") or d:IsA("Texture") then
					pcall(function() d:Destroy() end)
				end
			end
		end
	end)
	pcall(function()
		game.Lighting.EnvironmentDiffuseScale = 0
		game.Lighting.EnvironmentSpecularScale = 0
		settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
	end)
end

local function fpsHideGameUI()
	pcall(function()
		local main = plr.PlayerGui:FindFirstChild("Main")
		if main and main.Enabled then main.Enabled = false end
	end)
end

-- hooks luon cai, co flag moi chay
local function stealthHookPlayer(p)
	p.CharacterAdded:Connect(function(char)
		if fpsStealthOn then
			task.defer(function()
				task.wait(0.8)
				pcall(fpsStealthModel, char)
			end)
		end
	end)
end
for _, p in ipairs(game.Players:GetPlayers()) do
	pcall(stealthHookPlayer, p)
end
game.Players.PlayerAdded:Connect(stealthHookPlayer)

local function stealthHookFolder(name)
	local f = workspace:FindFirstChild(name)
	if f then
		f.ChildAdded:Connect(function(m)
			if fpsStealthOn then
				task.defer(function()
					task.wait(0.5)
					pcall(fpsStealthModel, m)
				end)
			end
		end)
	end
end
for _, name in ipairs({ "Enemies", "NPCs", "SeaEvents", "SeaBeasts", "Boats" }) do
	pcall(stealthHookFolder, name)
end

local fpsProBtn
fpsProBtn = CreateActionButton(SettingsPage, "Max FPS Pro", "Flatten map + stealth mob/player + env=0. Manh hon Max FPS", function()
	fpsProBtn.Btn.Text = "..."
	fpsProBtn.SetStatus("Dang trien khai ...")
	task.spawn(function()
		pcall(fpsFlattenMap)
		pcall(fpsStealthAll)
		pcall(fpsStripExtras)
		fpsProBtn.Btn.Text = "Max FPS Pro"
		fpsProBtn.SetStatus("Xong. Bat Stealth Loop + Hide Game UI de giu hieu qua")
	end)
end, "Run")

CreateToggle(SettingsPage, "FPS: Stealth Loop", "Moi 5s: an mob/player + xoa VFX/decals/sound/billboard moi", function(v)
	fpsStealthOn = v
	if v then
		task.spawn(function()
			while fpsStealthOn and ScreenGui and ScreenGui.Parent do
				pcall(fpsStealthAll)
				pcall(fpsStripExtras)
				if fpsUiOff then fpsHideGameUI() end
				task.wait(5)
			end
		end)
	end
end)

CreateToggle(SettingsPage, "FPS: Hide Game UI", "Tat UI game (PlayerGui.Main) - chi giu hub. Rejoin de hoi", function(v)
	fpsUiOff = v
	if v then
		fpsHideGameUI()
	else
		pcall(function()
			local main = plr.PlayerGui:FindFirstChild("Main")
			if main then main.Enabled = true end
		end)
	end
end)
-- ===================== AUTO FARM PAGE (BananaCat farming modules) =====================
local Farm2Page = CreatePage("AutoFarm")

local function CreatePickDropdown(parent, title, items, initial, onPick)
	local current = initial or (items and items[1]) or ""
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, 0, 0, 48)
	holder.BackgroundTransparency = 1
	holder.ClipsDescendants = false
	holder.ZIndex = 12
	holder.Parent = parent

	local cardShadow = Instance.new("Frame")
	cardShadow.Size = UDim2.new(1, 0, 1, 0)
	cardShadow.Position = UDim2.new(0, 0, 0, 2)
	cardShadow.BackgroundColor3 = C.Shadow
	cardShadow.BackgroundTransparency = 0.88
	cardShadow.BorderSizePixel = 0
	cardShadow.ZIndex = 11
	cardShadow.Parent = holder
	Instance.new("UICorner", cardShadow).CornerRadius = UDim.new(0, 12)

	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 1, 0)
	card.BackgroundColor3 = C.RowBG
	card.BackgroundTransparency = 0.95
	card.BorderSizePixel = 0
	card.ZIndex = 12
	card.Parent = holder
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)

	local stroke = Instance.new("UIStroke", card)
	stroke.Color = C.Stroke
	stroke.Thickness = 1
	stroke.Transparency = 0.86

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -20, 0, 18)
	titleLbl.Position = UDim2.new(0, 14, 0, 6)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = title
	titleLbl.TextColor3 = C.Text
	titleLbl.Font = Enum.Font.GothamMedium
	titleLbl.TextSize = 13
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.ZIndex = 13
	titleLbl.Parent = card

	local displayBtn = Instance.new("TextButton")
	displayBtn.Size = UDim2.new(1, -28, 0, 24)
	displayBtn.Position = UDim2.new(0, 14, 0, 26)
	displayBtn.BackgroundColor3 = C.Glass
	displayBtn.BackgroundTransparency = 0.3
	displayBtn.Text = ""
	displayBtn.Font = Enum.Font.Gotham
	displayBtn.TextSize = 12
	displayBtn.TextColor3 = C.Text
	displayBtn.TextXAlignment = Enum.TextXAlignment.Left
	displayBtn.ZIndex = 13
	displayBtn.Parent = card
	Instance.new("UICorner", displayBtn).CornerRadius = UDim.new(0, 6)

	local displayLabel = Instance.new("TextLabel")
	displayLabel.Size = UDim2.new(1, -24, 1, 0)
	displayLabel.Position = UDim2.new(0, 10, 0, 0)
	displayLabel.BackgroundTransparency = 1
	displayLabel.Text = current
	displayLabel.TextColor3 = C.Text
	displayLabel.Font = Enum.Font.Gotham
	displayLabel.TextSize = 12
	displayLabel.TextXAlignment = Enum.TextXAlignment.Left
	displayLabel.TextTruncate = Enum.TextTruncate.AtEnd
	displayLabel.ZIndex = 14
	displayLabel.Parent = displayBtn

	local arrow = Instance.new("TextLabel")
	arrow.Size = UDim2.new(0, 16, 0, 16)
	arrow.Position = UDim2.new(1, -22, 0.5, -8)
	arrow.BackgroundTransparency = 1
	arrow.Text = "v"
	arrow.TextColor3 = C.TextMuted
	arrow.Font = Enum.Font.GothamBold
	arrow.TextSize = 10
	arrow.ZIndex = 14
	arrow.Parent = displayBtn

	local expanded = false
	local ITEM_H = 32
	local MAX_VISIBLE = 5
	local DROP_H = MAX_VISIBLE * ITEM_H + 8

	local dropFrame = Instance.new("Frame")
	dropFrame.Size = UDim2.new(1, -28, 0, DROP_H)
	dropFrame.Position = UDim2.new(0, 14, 0, 54)
	dropFrame.BackgroundColor3 = C.Glass
	dropFrame.BackgroundTransparency = 0.15
	dropFrame.BorderSizePixel = 0
	dropFrame.ClipsDescendants = true
	dropFrame.Visible = false
	dropFrame.ZIndex = 50
	dropFrame.Parent = card
	Instance.new("UICorner", dropFrame).CornerRadius = UDim.new(0, 8)

	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, 0, 1, 0)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 3
	scroll.ScrollBarImageColor3 = C.Scroll
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ZIndex = 51
	scroll.Parent = dropFrame
	Instance.new("UIPadding", scroll).PaddingTop = UDim.new(0, 4)
	Instance.new("UIListLayout", scroll).Padding = UDim.new(0, 2)

	local function updateDisplay()
		displayLabel.Text = current
	end

	local toggleDropdown
	local rows = {}
	local ITEM_BG_ON = Color3.fromRGB(102, 199, 176)
	local ITEM_BG_OFF = Color3.fromRGB(255, 255, 255)

	local function refreshRows()
		for _, r in ipairs(rows) do
			local sel = (r.Key == current)
			r.Item.BackgroundColor3 = sel and ITEM_BG_ON or ITEM_BG_OFF
			r.Item.BackgroundTransparency = sel and 0.85 or 0.95
			r.Checkbox.BackgroundColor3 = sel and C.TrackOn or C.TrackOff
			r.Check.Text = sel and "+" or ""
		end
	end

	if #items == 0 then items = { "(none)" } end
	for i, opt in ipairs(items) do
		local on = (opt == current)
		local item = Instance.new("Frame")
		item.Size = UDim2.new(1, 0, 0, ITEM_H)
		item.LayoutOrder = i
		item.BackgroundColor3 = on and ITEM_BG_ON or ITEM_BG_OFF
		item.BackgroundTransparency = on and 0.85 or 0.95
		item.BorderSizePixel = 0
		item.ZIndex = 52
		item.Parent = scroll
		Instance.new("UICorner", item).CornerRadius = UDim.new(0, 6)

		local checkbox = Instance.new("Frame")
		checkbox.Size = UDim2.new(0, 18, 0, 18)
		checkbox.Position = UDim2.new(0, 10, 0.5, -9)
		checkbox.BackgroundColor3 = on and C.TrackOn or C.TrackOff
		checkbox.BorderSizePixel = 0
		checkbox.ZIndex = 53
		checkbox.Parent = item
		Instance.new("UICorner", checkbox).CornerRadius = UDim.new(0, 4)

		local check = Instance.new("TextLabel")
		check.Size = UDim2.new(1, 0, 1, 0)
		check.BackgroundTransparency = 1
		check.Text = on and "+" or ""
		check.TextColor3 = Color3.new(1, 1, 1)
		check.Font = Enum.Font.GothamBold
		check.TextSize = 12
		check.ZIndex = 54
		check.Parent = checkbox

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -40, 1, 0)
		label.Position = UDim2.new(0, 36, 0, 0)
		label.BackgroundTransparency = 1
		label.Text = opt
		label.TextColor3 = C.Text
		label.Font = Enum.Font.GothamMedium
		label.TextSize = 13
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.ZIndex = 53
		label.Parent = item

		local hitBtn = Instance.new("TextButton")
		hitBtn.Size = UDim2.new(1, 0, 1, 0)
		hitBtn.BackgroundTransparency = 1
		hitBtn.Text = ""
		hitBtn.ZIndex = 55
		hitBtn.Parent = item

		hitBtn.MouseButton1Click:Connect(function()
			if opt ~= "(none)" then
				current = opt
				refreshRows()
				updateDisplay()
				pcall(function() onPick(opt) end)
				if _G.StatusLabel then _G.StatusLabel.Text = title .. ": " .. opt end
			end
			if expanded then toggleDropdown() end
		end)

		rows[#rows + 1] = { Item = item, Checkbox = checkbox, Check = check, Key = opt }
	end

	toggleDropdown = function()
		expanded = not expanded
		dropFrame.Visible = expanded
		arrow.Text = expanded and "^" or "v"
		if expanded then
			card.Size = UDim2.new(1, 0, 0, 48 + DROP_H + 8)
			holder.Size = UDim2.new(1, 0, 0, 48 + DROP_H + 8)
		else
			card.Size = UDim2.new(1, 0, 1, 0)
			holder.Size = UDim2.new(1, 0, 0, 48)
		end
	end

	displayBtn.MouseButton1Click:Connect(toggleDropdown)

	if pageCards[parent] then
		table.insert(pageCards[parent], {
			Holder = holder, Card = card, CardShadow = cardShadow, Stroke = stroke, Title = titleLbl, Desc = nil,
			Track = nil, TrackStroke = nil, Knob = nil, On = false,
			Display = displayBtn, DisplayLabel = displayLabel, Arrow = arrow
		})
	end
	return holder
end

local okF2, errF2 = pcall(function()

-- ===== Auto Elite =====
local aeToggle = CreateToggle(Farm2Page, "Auto Elite Hunter", "Find + kill elite (Diablo/Urban/Deandre/Tyrant) in RS + world", function(v)
	if v then _G.AutoElite.Start() else _G.AutoElite.Stop() end
end)
FARM2_TOGGLES["AutoElite"] = aeToggle

CreateToggle(Farm2Page, "Elite: Hop If No Quest", "Server hop when Elite Hunter has no quest for you", function(v)
	_G.AutoElite.Config.Hop = v
end)

-- ===== Fishing =====
local fishToggle = CreateToggle(Farm2Page, "Auto Fishing", "Equip rod, cast, wait and catch automatically", function(v)
	if v then _G.AutoFishing.Start() else _G.AutoFishing.Stop() end
end)
FARM2_TOGGLES["AutoFishing"] = fishToggle

local fishReelToggle = CreateToggle(Farm2Page, "Fishing: Change Reel", "Auto pick the reel size during the minigame", function(v)
	_G.AutoFishing.Config.ChangeReel = v
end)
fishReelToggle.Set(true, true)

CreateToggle(Farm2Page, "Fishing: Auto Spot", "Move to a better spot when the cast misses water", function(v)
	_G.AutoFishing.Config.AutoSpot = v
end)

-- ===== Chest =====
local chestToggle = CreateToggle(Farm2Page, "Auto Chest", "Teleport to the nearest chests", function(v)
	if v then _G.AutoChest.Start() else _G.AutoChest.Stop() end
end)
FARM2_TOGGLES["AutoChest"] = chestToggle

local chestStopToggle = CreateToggle(Farm2Page, "Chest: Stop If Has Item", "Stop after picking a special chest item", function(v)
	_G.AutoChest.Config.StopIfHasItem = v
end)
chestStopToggle.Set(true, true)

-- ===== Observation (Haki V1) =====
local obsToggle = CreateToggle(Farm2Page, "Farm Observation", "Train Observation Haki on Marine mobs", function(v)
	if v then _G.FarmObservation.Start() else _G.FarmObservation.Stop() end
end)
FARM2_TOGGLES["FarmObservation"] = obsToggle

CreateToggle(Farm2Page, "Observation: Hop Server", "Server hop when no Observation targets are found", function(v)
	_G.FarmObservation.Config.Hop = v
end)

hubFarmStopped = function()
	for _, t in pairs(modeToggles) do
		if t.On and t.Set then t.Set(false, true) end
	end
end
end)
if not okF2 then warn("[HUB] Auto Farm page build failed: " .. tostring(errF2)) end
-- ===================== RAID PAGE (BananaCat AutoRaid) =====================
local RaidPage = CreatePage("Raid")
local okR2, errR2 = pcall(function()

local arToggle = CreateToggle(RaidPage, "Auto Raid", "Buy chip, summon the altar and clear raid islands 5..1", function(v)
	if v then _G.AutoRaid.Start() else _G.AutoRaid.Stop() end
end)
FARM2_TOGGLES["AutoRaid"] = arToggle

local arBuyToggle = CreateToggle(RaidPage, "Raid: Auto Buy Chip", "Buy the raid chip with Beli when you do not have one", function(v)
	_G.AutoRaid.Config.AutoBuy = v
end)
arBuyToggle.Set(true, true)

CreateToggle(RaidPage, "Raid: Buy Chip With Fruit", "Pay with a stored fruit under 1M Beli when Beli cannot buy the chip", function(v)
	_G.AutoRaid.Config.BuyChipWithFruit = v
end)

CreatePickDropdown(RaidPage, "Raid: Chip Element", { "Flame", "Ice", "Quake", "Light", "Dark", "String", "Rubber", "Magma", "Human", "Dragon" }, (_G.AutoRaid and _G.AutoRaid.Config.Chip) or "Dark", function(v)
	if _G.AutoRaid then _G.AutoRaid.Config.Chip = v end
end)

end)
if not okR2 then warn("[HUB] Raid page build failed: " .. tostring(errR2)) end
-- ===================== DEVIL FRUIT PAGE (BananaCat DevilFruit + Stock/Gacha/Store) =====================
local FruitPage = CreatePage("Fruit")
local okP2, errP2 = pcall(function()

local dfToggle = CreateToggle(FruitPage, "Auto Devil Fruit", "Store / teleport to spawned devil fruits", function(v)
	if v then _G.DevilFruit.Start() else _G.DevilFruit.Stop() end
end)
FARM2_TOGGLES["DevilFruit"] = dfToggle

local dfStoreToggle = CreateToggle(FruitPage, "Fruit: Auto Store", "Store spawned fruits into inventory", function(v)
	_G.DevilFruit.Config.Store = v
end)
dfStoreToggle.Set(true, true)

local dfTpToggle = CreateToggle(FruitPage, "Fruit: Teleport To Fruit", "Fly to the spawned fruit in the world", function(v)
	_G.DevilFruit.Config.TeleportFruit = v
end)
dfTpToggle.Set(true, true)

CreateToggle(FruitPage, "Fruit: Hop If No Fruit", "Server hop when no fruit is found", function(v)
	_G.DevilFruit.Config.HopIfNoFruit = v
end)

-- ===================== FRUIT DEALER STOCK (nut bam -> UI stock) =====================
local RS = game.ReplicatedStorage
local CommF_ = RS.Remotes.CommF_

local function fmtBeli(n)
	n = tonumber(n) or 0
	if n >= 1000000 then return string.format("%.1fM", n / 1000000) end
	if n >= 1000 then return string.format("%.0fk", n / 1000) end
	return tostring(math.floor(n))
end

local function restockLeft(interval)
	local rem = math.ceil(os.time() / interval) * interval - os.time()
	local h = math.floor(rem / 3600)
	local m = math.floor(rem / 60) % 60
	if h > 0 then return string.format("%dh%02dm", h, m) end
	return string.format("%dm%02ds", m, math.floor(rem % 60))
end

local stockHolder = Instance.new("Frame")
stockHolder.Size = UDim2.new(1, 0, 0, 48)
stockHolder.BackgroundTransparency = 1
stockHolder.BorderSizePixel = 0
stockHolder.ClipsDescendants = false
stockHolder.ZIndex = 12
stockHolder.Parent = FruitPage

local stockShadow = Instance.new("Frame")
stockShadow.Size = UDim2.new(1, 0, 1, 0)
stockShadow.Position = UDim2.new(0, 0, 0, 2)
stockShadow.BackgroundColor3 = C.Shadow
stockShadow.BackgroundTransparency = 0.88
stockShadow.BorderSizePixel = 0
stockShadow.ZIndex = 11
stockShadow.Parent = stockHolder
Instance.new("UICorner", stockShadow).CornerRadius = UDim.new(0, 12)

local stockCard = Instance.new("Frame")
stockCard.Size = UDim2.new(1, 0, 1, 0)
stockCard.BackgroundColor3 = C.RowBG
stockCard.BackgroundTransparency = 0.95
stockCard.BorderSizePixel = 0
stockCard.ZIndex = 12
stockCard.Parent = stockHolder
Instance.new("UICorner", stockCard).CornerRadius = UDim.new(0, 12)

local stockStroke = Instance.new("UIStroke", stockCard)
stockStroke.Color = C.Stroke
stockStroke.Thickness = 1
stockStroke.Transparency = 0.86

local stockTitle = Instance.new("TextLabel")
stockTitle.Size = UDim2.new(1, -20, 0, 18)
stockTitle.Position = UDim2.new(0, 14, 0, 6)
stockTitle.BackgroundTransparency = 1
stockTitle.Text = "Fruit Dealer Stock"
stockTitle.TextColor3 = C.Text
stockTitle.Font = Enum.Font.GothamMedium
stockTitle.TextSize = 13
stockTitle.TextXAlignment = Enum.TextXAlignment.Left
stockTitle.ZIndex = 13
stockTitle.Parent = stockCard

local stockBtn = Instance.new("TextButton")
stockBtn.Size = UDim2.new(1, -28, 0, 24)
stockBtn.Position = UDim2.new(0, 14, 0, 26)
stockBtn.BackgroundColor3 = C.Glass
stockBtn.BackgroundTransparency = 0.3
stockBtn.Text = ""
stockBtn.Font = Enum.Font.Gotham
stockBtn.TextSize = 12
stockBtn.TextColor3 = C.Text
stockBtn.TextXAlignment = Enum.TextXAlignment.Left
stockBtn.ZIndex = 13
stockBtn.Parent = stockCard
Instance.new("UICorner", stockBtn).CornerRadius = UDim.new(0, 6)

local stockBtnLabel = Instance.new("TextLabel")
stockBtnLabel.Size = UDim2.new(1, -24, 1, 0)
stockBtnLabel.Position = UDim2.new(0, 10, 0, 0)
stockBtnLabel.BackgroundTransparency = 1
stockBtnLabel.Text = "  Tap to open stock"
stockBtnLabel.TextColor3 = C.Text
stockBtnLabel.Font = Enum.Font.Gotham
stockBtnLabel.TextSize = 12
stockBtnLabel.TextXAlignment = Enum.TextXAlignment.Left
stockBtnLabel.TextTruncate = Enum.TextTruncate.AtEnd
stockBtnLabel.ZIndex = 14
stockBtnLabel.Parent = stockBtn

local stockArrow = Instance.new("TextLabel")
stockArrow.Size = UDim2.new(0, 16, 0, 16)
stockArrow.Position = UDim2.new(1, -22, 0.5, -8)
stockArrow.BackgroundTransparency = 1
stockArrow.Text = "v"
stockArrow.TextColor3 = C.TextMuted
stockArrow.Font = Enum.Font.GothamBold
stockArrow.TextSize = 10
stockArrow.ZIndex = 14
stockArrow.Parent = stockBtn

local stockDrop = Instance.new("Frame")
stockDrop.Size = UDim2.new(1, -28, 0, 296)
stockDrop.Position = UDim2.new(0, 14, 0, 54)
stockDrop.BackgroundColor3 = C.Glass
stockDrop.BackgroundTransparency = 0.15
stockDrop.BorderSizePixel = 0
stockDrop.ClipsDescendants = true
stockDrop.Visible = false
stockDrop.ZIndex = 50
stockDrop.Parent = stockCard
Instance.new("UICorner", stockDrop).CornerRadius = UDim.new(0, 8)

local stockScroll = Instance.new("ScrollingFrame")
stockScroll.Size = UDim2.new(1, 0, 1, 0)
stockScroll.BackgroundTransparency = 1
stockScroll.BorderSizePixel = 0
stockScroll.ScrollBarThickness = 3
stockScroll.ScrollBarImageColor3 = C.Scroll
stockScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
stockScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
stockScroll.ZIndex = 51
stockScroll.Parent = stockDrop
Instance.new("UIPadding", stockScroll).PaddingTop = UDim.new(0, 4)
local stockLayout = Instance.new("UIListLayout", stockScroll)
stockLayout.Padding = UDim.new(0, 2)
stockLayout.SortOrder = Enum.SortOrder.LayoutOrder

local stockOpen = false
local stockRowOrder = 0

local function addStockRow(text, isHeader)
	stockRowOrder = stockRowOrder + 1
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -8, 0, isHeader and 24 or 20)
	lbl.LayoutOrder = stockRowOrder
	lbl.BackgroundTransparency = 1
	lbl.Text = (isHeader and "  " or "      ") .. text
	lbl.TextColor3 = isHeader and C.Text or C.TextMuted
	lbl.Font = isHeader and Enum.Font.GothamMedium or Enum.Font.Gotham
	lbl.TextSize = isHeader and 13 or 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.ZIndex = 52
	lbl.Parent = stockScroll
end

local function clearStockRows()
	for _, ch in ipairs(stockScroll:GetChildren()) do
		if ch:IsA("TextLabel") then ch:Destroy() end
	end
end

local function refreshStock()
	stockRowOrder = 0
	clearStockRows()
	local okN, stockN = pcall(function() return CommF_:InvokeServer("GetFruits", false) end)
	local okA, stockA = pcall(function() return CommF_:InvokeServer("GetFruits", true) end)
	local function addSection(name, ok, stock, interval)
		if not ok or type(stock) ~= "table" then
			addStockRow(name .. ": loi ket noi server", true)
			return
		end
		local sale = {}
		for _, f in pairs(stock) do
			if type(f) == "table" and f.OnSale then sale[#sale + 1] = f end
		end
		table.sort(sale, function(a, b) return (tonumber(a.Price) or 0) < (tonumber(b.Price) or 0) end)
		addStockRow(string.format("%s - ban %d - restock sau %s", name, #sale, restockLeft(interval)), true)
		if #sale == 0 then
			addStockRow("(khong co fruit nao dang ban)", false)
		else
			for _, f in ipairs(sale) do
				addStockRow(string.format("%s - $%s", tostring(f.Name), fmtBeli(f.Price)), false)
			end
		end
	end
	addSection("NORMAL (4h)", okN, stockN, 14400)
	addSection("ADVANCED (2h)", okA, stockA, 7200)
end

local function setStockOpen(v)
	stockOpen = v
	stockDrop.Visible = v
	stockBtnLabel.Text = v and "  Tap to close" or "  Tap to open stock"
	if v then
		task.spawn(function()
			while stockOpen and ScreenGui and ScreenGui.Parent do
				local ok = pcall(refreshStock)
				if not ok then
					clearStockRows()
					addStockRow("Loi khi load stock", true)
				end
				task.wait(5)
			end
		end)
	end
end

stockBtn.MouseButton1Click:Connect(function()
	setStockOpen(not stockOpen)
end)

table.insert(pageCards[FruitPage], {
	Holder = stockHolder, Card = stockCard, CardShadow = stockShadow, Stroke = stockStroke, Title = stockTitle,
})

-- ===================== GACHA (1 nut goi roll + auto roll) =====================
local GachaBoxName = "GachaData"
local GachaRF = nil
pcall(function()
	GachaRF = require(RS.Modules.Net):RemoteFunction("GachaNetworkRF")
end)

local gachaBusy = false
local gachaAuto = false
local gachaBtn
local gachaAutoToggle = nil

local function gachaStatus(msg)
	if gachaBtn then gachaBtn.SetStatus(msg) end
end

local function gachaInvoke(context)
	if not GachaRF then error("GachaRF khong load duoc") end
	return GachaRF:InvokeServer({ Context = context, BoxName = GachaBoxName })
end

local function gachaRollOnce()
	if not GachaRF then
		gachaStatus("GachaRF khong load duoc")
		return 0
	end
	if gachaBusy then return 2 end
	gachaBusy = true
	local okC, res = pcall(gachaInvoke, "Check")
	if not okC or type(res) ~= "table" then
		gachaStatus("Gacha check loi: " .. tostring(res))
		gachaBusy = false
		return 3
	end
	local isDisabled = res.Status == "GachaDisabled"
		or (type(res.ErrorMessage) == "string" and string.find(string.lower(res.ErrorMessage), "disabled", 1, true) ~= nil)
	if isDisabled then
		gachaStatus("Gacha dang TAT (server chua mo event)")
		gachaAuto = false
		if gachaAutoToggle then gachaAutoToggle.Set(false, true) end
		gachaBusy = false
		return 0
	end
	if type(res.Cooldown) == "table" and res.Cooldown.TimeEnds then
		local waitS = math.max(1, (tonumber(res.Cooldown.TimeEnds) or 0) - os.time())
		gachaStatus("Cooldown, doi " .. waitS .. "s")
		gachaBusy = false
		return math.min(waitS, 120)
	end
	if res.RequirementsMet == false then
		local need, have = "?", "?"
		if type(res.Price) == "table" then
			need = tostring(res.Price.DisplayName or "token") .. " x" .. tostring(res.Price.Value or "?")
			have = tostring(res.Price.Current or 0)
		end
		if type(res.Requirements) == "table" then
			local k, v = next(res.Requirements)
			if k ~= nil then need = tostring(k) .. " x" .. tostring(v) end
		end
		if type(res.CurrentCounts) == "table" then
			local k, v = next(res.CurrentCounts)
			if k ~= nil then have = tostring(k) .. " x" .. tostring(v) end
		end
		gachaStatus("Thieu " .. need .. " (hien co " .. have .. ")")
		gachaAuto = false
		if gachaAutoToggle then gachaAutoToggle.Set(false, true) end
		gachaBusy = false
		return 0
	end
	local okP, res2 = pcall(gachaInvoke, "Purchase")
	if not okP or type(res2) ~= "table" then
		gachaStatus("Gacha purchase loi: " .. tostring(res2))
		gachaBusy = false
		return 3
	end
	if res2.Status == "Success" then
		local itemName = "?"
		if type(res2.Item) == "table" then
			itemName = tostring(res2.Item.Name or res2.Item.Id or "?")
		end
		gachaStatus("ROLL THANH CONG: " .. itemName)
	else
		gachaStatus("Roll loi: " .. tostring(res2.Status))
		if res2.Status == "CannotAfford" or res2.Status == "GachaDisabled" then
			gachaAuto = false
			if gachaAutoToggle then gachaAutoToggle.Set(false, true) end
			gachaBusy = false
			return 0
		end
	end
	gachaBusy = false
	return 2
end

gachaBtn = CreateActionButton(FruitPage, "Gacha x1", "Roll once from box GachaData (nhan khi muon gacha)", function()
	gachaRollOnce()
end, "Roll x1")

gachaAutoToggle = CreateToggle(FruitPage, "Gacha: Auto Roll", "Tu roll lien tuc khi con token, dung khi het/ bi tat", function(v)
	gachaAuto = v
	if v then
		task.spawn(function()
			while gachaAuto and ScreenGui and ScreenGui.Parent do
				local w = gachaRollOnce()
				task.wait(math.max(w, 1))
			end
		end)
	end
end)

-- ===================== STORE FRUIT (gui trai vao kho cho khong bi mat) =====================
local function getHeldFruitTool()
	local c = plr.Character
	local t = c and c:FindFirstChildOfClass("Tool")
	if not t or t.ToolTip ~= "Blox Fruit" then return nil end
	return t
end

local function storeHeldFruit(t)
	local original = t:GetAttribute("OriginalName") or t.Name
	local ok, res = pcall(function()
		return CommF_:InvokeServer("StoreFruit", original, t)
	end)
	if not ok then return false, "Loi ket noi: " .. tostring(res) end
	if res == true then return true, nil end
	if type(res) == "number" then
		return false, "Storage DAY (capacity " .. tostring(res) .. ") - mua +1 Fruit Storage"
	end
	return false, "Store thath bai"
end

local storeBtn = CreateActionButton(FruitPage, "Store Held Fruit", "Gui Blox Fruit dang cam vao inventory (khong bi mat khi chet)", function()
	local t = getHeldFruitTool()
	if not t then
		storeBtn.SetStatus("Dang khong cam Blox Fruit - equip trai ra tay truoc")
		return
	end
	storeBtn.SetStatus("Dang store " .. t.Name .. " ...")
	task.spawn(function()
		local ok, msg = storeHeldFruit(t)
		if ok then
			storeBtn.SetStatus("Da store " .. t.Name .. " vao kho!")
		else
			storeBtn.SetStatus(msg or "Store thath bai")
		end
	end)
end, "Store")

local autoStoreHeld = false
local lastStoreTry = nil
local autoStoreToggle = nil
autoStoreToggle = CreateToggle(FruitPage, "Fruit: Auto Store Held", "Tu store trai dang cam vao kho (1 lan moi trai)", function(v)
	autoStoreHeld = v
	if v then
		task.spawn(function()
			while autoStoreHeld and ScreenGui and ScreenGui.Parent do
				local t = getHeldFruitTool()
				if t and t ~= lastStoreTry then
					local ok, msg = storeHeldFruit(t)
					if ok or (msg and string.find(msg, "DAY", 1, true)) then
						lastStoreTry = t
					end
					if not ok and msg and string.find(msg, "DAY", 1, true) then
						autoStoreHeld = false
						autoStoreToggle.Set(false, true)
						storeBtn.SetStatus(msg)
					end
				end
				task.wait(1.5)
			end
		end)
	end
end)

end)
if not okP2 then warn("[HUB] Devil Fruit page build failed: " .. tostring(errP2)) end
-- ===================== TELEPORT PAGE (bypass respawn TP + FlySys) =====================
local TeleportPage = CreatePage("Teleport")
local okT2, errT2 = pcall(function()

local tpCfg = { Bypass = false, MinBypassDist = 100 }
local tpDest = nil
-- portal fallback (message 10:2043 CheckNearestTeleporter) khi Locations trong game rong
local TP_PORTALS = {
	[1] = {
		["Sky Island 1"] = Vector3.new(-4652, 873, -1754),
		["Sky Island 2"] = Vector3.new(-7895, 5547, -380),
		["Under Water Island"] = Vector3.new(61164, 5, 1820),
		["Under Water Island Entrance"] = Vector3.new(3865, 5, -1926),
	},
	[2] = {
		["Flamingo Mansion"] = Vector3.new(-317, 331, 597),
		["Flamingo Room"] = Vector3.new(2283, 15, 867),
		["Cursed Ship"] = Vector3.new(923, 125, 32853),
		["Zombie Island"] = Vector3.new(-6509, 83, -133),
	},
	[3] = {
		["Mansion"] = Vector3.new(-12471, 374, -7551),
		["Hydra"] = Vector3.new(5659, 1013, -341),
		["Castle On The Sea"] = Vector3.new(-5092, 315, -3130),
		["Floating Turtle"] = Vector3.new(-12001, 332, -8861),
		["Beautiful Pirate"] = Vector3.new(5319, 23, -93),
		["Temple Of Time"] = Vector3.new(28286, 14897, 103),
	},
}

-- DATABASE DAO (islands_db.txt - wiki + source + dex dump 02/10/2026)
-- dien ten dao Locations chua co; KHONG gom Trial/event khong co toa do
local TP_ISLANDS = {
	[1] = {
		["Start Island"] = Vector3.new(1071.3, 16.3, 1426.9),
		["Marine Start"] = Vector3.new(-2573.3, 6.9, 2047),
		["Middle Town"] = Vector3.new(-655.8, 7.9, 1436.7),
		["Jungle"] = Vector3.new(-1249.8, 11.9, 341.4),
		["Pirate Village"] = Vector3.new(-1122.3, 4.8, 3855.9),
		["Desert"] = Vector3.new(1094.1, 6.5, 4192.9),
		["Frozen Village"] = Vector3.new(1198, 27, -1211.7),
		["Marine Fortress"] = Vector3.new(-4505.4, 20.7, 4260.6),
		["Sky Island 1"] = Vector3.new(-4970.2, 717.7, -2622.4),
		["Sky Island 2"] = Vector3.new(-4813, 903.7, -1912.7),
		["Upper Skylands"] = Vector3.new(-7952.3, 5545.5, -320.7),
		["Prison"] = Vector3.new(4854.2, 5.7, 740.2),
		["Colosseum"] = Vector3.new(-1428.4, 7.4, -3014.4),
		["Magma Village"] = Vector3.new(-5231.8, 8.6, 8467.9),
		["Underwater City"] = Vector3.new(61163.9, 11.8, 1819.8),
		["Fountain City"] = Vector3.new(5132.7, 4.5, 4037.9),
		["Mob Island"] = Vector3.new(-2850.2, 7.4, 5355),
		["Cyborg House"] = Vector3.new(6262.7, 71.3, 3998.2),
		["Shank's Room"] = Vector3.new(-1442.2, 29.9, -28.4),
	},
	[2] = {
		["First Spot"] = Vector3.new(82.9, 18.1, 2835),
		["Cafe"] = Vector3.new(-385.3, 73, 297.4),
		["Don Swan's Mansion"] = Vector3.new(-494, 339, 593),
		["Green Zone"] = Vector3.new(-2372.1, 73, -3166.5),
		["Factory"] = Vector3.new(430.4, 210, -432.5),
		["Colosseum"] = Vector3.new(-1836.6, 44.6, 1360.3),
		["Graveyard Island"] = Vector3.new(-5571.8, 195.2, -795.4),
		["Graveyard Shore"] = Vector3.new(-5931.8, 5.2, -1189.7),
		["Snow Mountain"] = Vector3.new(1384.7, 453.6, -4990.1),
		["Hot and Cold"] = Vector3.new(-6027, 14.7, -5072),
		["Magma Side"] = Vector3.new(-5478.4, 16, -5246.9),
		["Cursed Ship"] = Vector3.new(902.1, 124.8, 33071.8),
		["Ice Castle"] = Vector3.new(5400.4, 28.2, -6237),
		["Forgotten Island"] = Vector3.new(-3043.3, 238.9, -10191.6),
		["Dark Arena"] = Vector3.new(3948, 13, -3479),
		["Remote Island"] = Vector3.new(4748.8, 8.4, 2849.6),
		["Mini Sky"] = Vector3.new(-260.4, 49325.7, -35259.3),
	},
	[3] = {
		["Chocolate Land"] = Vector3.new(379.1, 130.2, -12720.8),
		["Ice Cream Land"] = Vector3.new(-917.5, 63.4, -10858.7),
		["Peanut Land"] = Vector3.new(-2037.8, 13.7, -9948.2),
		["Cake Land"] = Vector3.new(-2098.97, 76.4, -12128.4),
		["Candy Cane"] = Vector3.new(-1007.3, 25.8, -14179),
		["Pineapple Town"] = Vector3.new(-11352.4, 333.4, -10369.3),
		["Turtle Center"] = Vector3.new(-12008, 339.2, -9178.6),
		["Turtle Entrance"] = Vector3.new(-10164, 340.3, -8320.8),
		["Turtle Mountain"] = Vector3.new(-12856.6, 852.8, -10715.2),
		["Hydra Town"] = Vector3.new(5288.6, 1011.7, 392.4),
		["Hydra Arena"] = Vector3.new(5020.9, 174.1, -2011.2),
	},
}

local function tpWorldOrigin()
	return workspace:FindFirstChild("_WorldOrigin")
end

local function tpCollect()
	local map = {}
	local origin = tpWorldOrigin()
	local loc = origin and origin:FindFirstChild("Locations")
	if loc then
		for _, v in ipairs(loc:GetChildren()) do
			local okP, pos = pcall(function()
				if v:IsA("Model") then return v:GetModelCFrame().Position end
				return v.Position
			end)
			if okP and pos and not map[v.Name] then map[v.Name] = pos end
		end
	end
	-- bo dia diem khong teleport duoc: Trial (chi vao qua Ancient Clock) + "Sea" (muc nuoc)
	for k in pairs(map) do
		if k == "Sea" or string.find(k, "Trial", 1, true) then map[k] = nil end
	end
	-- them database dao cua sea hien tai (dien ten Locations chua co)
	local db = TP_ISLANDS[SeaIndex]
	if db then
		for k, v in pairs(db) do
			if not map[k] then map[k] = v end
		end
	end
	if not next(map) then
		local fb = TP_PORTALS[SeaIndex] or TP_PORTALS[1]
		for k, v in pairs(fb) do map[k] = v end
	end
	local names = {}
	for k in pairs(map) do names[#names + 1] = k end
	table.sort(names)
	return names, map
end

-- ===== Bypass phap: doc Data.SpawnPoint, chet de server dat char (test 02/10/2026) =====
local function tpSpawnFolder()
	local origin = tpWorldOrigin()
	return origin and origin:FindFirstChild("PlayerSpawns")
end

local function tpFindSpawnCF(name)
	local folder = tpSpawnFolder()
	if not folder or not name then return nil end
	for _, v in ipairs(folder:GetDescendants()) do
		if v:IsA("Model") and v.Name == name then
			local okC, cf = pcall(function() return v:GetModelCFrame() end)
			if okC and cf then return cf end
		end
	end
	return nil
end

local function tpGetHome()
	local okS, sv = pcall(function() return plr.Data.SpawnPoint.Value end)
	if okS and sv and sv ~= "" then return sv end
	local okL, lv = pcall(function() return plr.Data.LastSpawnPoint.Value end)
	if okL and lv and lv ~= "" then return lv end
	return nil
end

local function tpField(field)
	local ok, v = pcall(function()
		local f = plr.Data:FindFirstChild(field)
		return f and f.Value
	end)
	if ok then return v end
	return nil
end

local function tpNearestSpawnName(pos)
	local folder = tpSpawnFolder()
	if not folder then return nil end
	local best, bestD = nil, math.huge
	for _, v in ipairs(folder:GetDescendants()) do
		if v:IsA("Model") then
			local okC, cf = pcall(function() return v:GetModelCFrame() end)
			if okC and cf then
				local d = (cf.Position - pos).Magnitude
				if d < bestD then best, bestD = v.Name, d end
			end
		end
	end
	return best, bestD
end

local function tpRegisterSpawn()
	local rem = game:GetService("ReplicatedStorage"):WaitForChild("Remotes", 10)
	local rf = rem and rem:WaitForChild("CommF_", 10)
	if not rf then
		print("[HUB] teleport: CommF_ not found")
		return false
	end
	local root = getRoot()
	if not root then return false end
	local want, wantD = tpNearestSpawnName(root.Position)
	if not want or wantD > 300 then
		print("[HUB] teleport: no spawn point found near char")
		return false
	end
	local s0 = tpField("SpawnPoint")
	local l0 = tpField("LastSpawnPoint")
	if s0 == want and l0 == want then
		print("[HUB] teleport: spawn already " .. want)
		return true
	end
	local lastRet
	for i = 1, 5 do
		local okI, ret = pcall(function() return rf:InvokeServer("SetSpawnPoint") end)
		if okI then lastRet = ret end
		task.wait(0.5)
		local s1 = tpField("SpawnPoint")
		local l1 = tpField("LastSpawnPoint")
		if s1 == want or l1 == want then
			print(string.format("[HUB] teleport: spawn set ok %s S=%s L=%s (ret=%s, lan %d)", tostring(want), tostring(s1), tostring(l1), tostring(ret), i))
			return true
		end
		task.wait(1.5)
	end
	print(string.format("[HUB] teleport: server rejected spawn %s, ret=%s S=%s L=%s", tostring(want), tostring(lastRet), tostring(s0), tostring(l0)))
	dbg(string.format("teleport: server rejected spawn %s (S=%s L=%s)", tostring(want), tostring(s0), tostring(l0)))
	return false
end

local tpArriveGen = 0
local function tpWatchArrive(targetPos)
	if not tpCfg.Bypass then return end
	tpArriveGen = tpArriveGen + 1
	local myGen = tpArriveGen
	task.spawn(function()
		local t = 0
		while t < 300 do
			task.wait(1)
			t = t + 1
			if tpArriveGen ~= myGen then return end
			local r = getRoot()
			if r and (r.Position - targetPos).Magnitude <= 200 then
				task.wait(2)
				if tpArriveGen ~= myGen then return end
				dbg("teleport: toi dich, dang ky spawn tai day cho lan sau")
				tpRegisterSpawn()
				return
			end
		end
	end)
end

local function tpStatus(txt)
	if _G.StatusLabel then _G.StatusLabel.Text = txt end
end

local function tpBypass(targetPos)
	local root = getRoot()
	if not root then return false end
	local curD = (root.Position - targetPos).Magnitude
	if curD < tpCfg.MinBypassDist then return false end
	local home = tpGetHome()
	local spawnCF = home and tpFindSpawnCF(home)
	if not spawnCF then
		print("[HUB] teleport: no spawn point found (home=" .. tostring(home) .. ")")
		dbg("teleport: khong co home spawn -> bay thang")
		return false
	end
	local spawnD = (spawnCF.Position - targetPos).Magnitude
	if spawnD >= curD - 300 then
		print(string.format("[HUB] teleport: home %s (%.0f) khong gan dich hon (%.0f) -> bay", tostring(home), spawnD, curD))
		dbg(string.format("teleport: home %s (%.0f) khong gan dich hon -> bay", tostring(home), spawnD))
		return false
	end
	local c = plr.Character
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	if not hum then return false end
	local oldChar = c
	tpStatus("Teleport: respawning at " .. tostring(home))
	local sv0 = tpField("SpawnPoint")
	local lv0 = tpField("LastSpawnPoint")
	pcall(function()
		local rem = game:GetService("ReplicatedStorage"):WaitForChild("Remotes", 10)
		local rf = rem and rem:WaitForChild("CommF_", 10)
		if rf then rf:InvokeServer("SetLastSpawnPoint", home) end
	end)
	task.wait(0.3)
	print(string.format("[HUB] teleport: pre-die S=%s L=%s L1=%s", tostring(sv0), tostring(lv0), tostring(tpField("LastSpawnPoint"))))
	pcall(function() hum.Health = 0 end)
	local t, died = 0, false
	while t < 15 do
		task.wait(0.25)
		t = t + 0.25
		if plr.Character and plr.Character ~= oldChar then died = true break end
	end
	if not died then
		dbg("teleport: respawn timeout, goi LoadCharacter")
		pcall(function() plr:LoadCharacter() end)
		t = 0
		while t < 10 do
			task.wait(0.25)
			t = t + 0.25
			if plr.Character and plr.Character ~= oldChar then died = true break end
		end
	end
	if not died then
		print("[HUB] teleport: respawn timeout -> bay")
		dbg("teleport: respawn timeout -> bay tu vi tri cu")
		return false
	end
	-- test 03/10: KHONG tat LS - do vi tri 8s sau respawn (placement co the cham T+2-4s)
	local nr = getRoot()
	if not nr then return false end
	local firstL, minL, lastL, newD
	for i = 1, 16 do
		nr = getRoot()
		if nr then
			local l = (nr.Position - spawnCF.Position).Magnitude
			if not firstL then firstL = l end
			if not minL or l < minL then minL = l end
			lastL = l
			newD = (nr.Position - targetPos).Magnitude
		end
		task.wait(0.5)
	end
	if not lastL then return false end
	local okS, sv = pcall(function() return plr.Data.SpawnPoint.Value end)
	local okL, lv = pcall(function()
		local f = plr.Data:FindFirstChild("LastSpawnPoint")
		return f and f.Value
	end)
	print(string.format("[HUB] teleport: die-hop S=%s L=%s spawnD=%.0f first=%.0f min=%.0f final=%.0f after=%.0f",
		tostring(sv), tostring(lv), spawnD, firstL, minL, lastL, newD))
	if minL > 300 then
		print("[HUB] teleport: khong ve duoc home spawn (min " .. math.floor(minL) .. ") -> bay")
		dbg(string.format("teleport: respawn khong tai home (min %.0f) -> bay", minL))
		return false
	end
	if newD <= 150 then
		tpStatus("Teleport: arrived - " .. tpDest)
		return true
	end
	dbg(string.format("teleport: die-hop xong (%.0f studs), bay tiep", newD))
	tpStatus("Flying: " .. tpDest)
	FlySys.Cancel()
	FlySys.To(CFrame.new(targetPos + Vector3.new(0, 40, 0)))
	return true
end

local function tpRun()
	if not tpDest then
		dbg("teleport: chua chon dia diem")
		return
	end
	local names, map = tpCollect()
	local pos = map[tpDest]
	if not pos then
		dbg("teleport: khong co toa do " .. tostring(tpDest))
		return
	end
	local root = getRoot()
	if not root then return end
	local d = (root.Position - pos).Magnitude
	if d < 10 then
		tpStatus("Teleport: already close")
		return
	end
	pcall(hubStopMovement)
	dbg(string.format("teleport: %s (%.0f studs, bypass=%s)", tpDest, d, tostring(tpCfg.Bypass)))
	print(string.format("[HUB] teleport: start S=%s L=%s", tostring(tpField("SpawnPoint")), tostring(tpField("LastSpawnPoint"))))
	tpStatus("Teleporting: " .. tpDest)
	local wentBypass = false
	if tpCfg.Bypass and d > tpCfg.MinBypassDist then
		pcall(FlySys.Cancel)
		local okB, res = pcall(tpBypass, pos)
		wentBypass = okB and res
		if not wentBypass then
			local why = okB and "false" or tostring(res)
			dbg("teleport: bypass that bai (" .. why .. ") -> bay thang")
			print("[HUB] teleport: bypass failed (" .. why .. ") -> flying")
		end
	end
	if not wentBypass then
		FlySys.Cancel()
		FlySys.To(CFrame.new(pos + Vector3.new(0, 40, 0)))
		tpStatus("Flying: " .. tpDest)
	end
	tpWatchArrive(pos)
end

CreateToggle(TeleportPage, "Teleport: Bypass", "Over 100 studs: die and respawn at your home spawn (no force), fly the rest; auto-sets spawn at arrival", function(v)
	tpCfg.Bypass = v
end)

local tpNames0 = tpCollect()
tpDest = tpNames0[1]
CreatePickDropdown(TeleportPage, "Teleport: Destination", tpNames0, tpNames0[1], function(v)
	tpDest = v
end)

CreateActionButton(TeleportPage, "Teleport", "Fly or respawn-teleport to the selected place", tpRun, "Teleport")

CreateActionButton(TeleportPage, "Hop Server Low Player", "Hop to the fewest-player server (3nn ServerHopFewest API)", function()
	if _G.HubHop then
		_G.HubHop("lowplayer", 3)
	else
		warn("[Hop] _G.HubHop khong ton tai")
	end
end, "Hop")

end)
if not okT2 then warn("[HUB] Teleport page build failed: " .. tostring(errT2)) end
-- ===================== BUY PAGE (frag shop: BlackbeardReward) =====================
local BuyPage = CreatePage("Buy")
local okB2, errB2 = pcall(function()

-- source: 3nn SectionShopMisc Reset Stats/Reroll Race/Cyborg/Ghoul + AAAAAA prices (2500/3000 Frag)
local function buySay(txt)
	print("[HUB] buy: " .. txt)
end

CreateActionButton(BuyPage, "Buy Reset Stats (2500 Frag)", "Refund ALL stat points back - costs 2500 fragments", function()
	buySay("reset stats: calling Refund...")
	local ok1, r1 = pcall(function() return game.ReplicatedStorage.Remotes.CommF_:InvokeServer("BlackbeardReward", "Refund", "1") end)
	buySay("refund 1: " .. (ok1 and tostring(r1) or tostring(r1)))
	local ok2, r2 = pcall(function() return game.ReplicatedStorage.Remotes.CommF_:InvokeServer("BlackbeardReward", "Refund", "2") end)
	buySay("refund 2: " .. (ok2 and tostring(r2) or tostring(r2)))
end, "Buy")

CreateActionButton(BuyPage, "Buy Reroll Race (3000 Frag)", "Randomize your race - costs 3000 fragments", function()
	buySay("reroll race: calling Reroll...")
	local ok1, r1 = pcall(function() return game.ReplicatedStorage.Remotes.CommF_:InvokeServer("BlackbeardReward", "Reroll", "2") end)
	buySay("reroll: " .. (ok1 and tostring(r1) or tostring(r1)))
end, "Buy")

CreateActionButton(BuyPage, "Buy Race Cyborg", "Cyborg trainer (Sea 2) - server response printed in console", function()
	local ok1, r1 = pcall(function() return game.ReplicatedStorage.Remotes.CommF_:InvokeServer("CyborgTrainer", "Buy") end)
	buySay("cyborg: " .. (ok1 and tostring(r1) or tostring(r1)))
end, "Buy")

CreateActionButton(BuyPage, "Buy Race Ghoul", "Ectoplasm shop BuyCheck + Change (Sea 2) - response in console", function()
	pcall(function() game.ReplicatedStorage.Remotes.CommF_:InvokeServer("Ectoplasm", "BuyCheck", 4) end)
	local ok2, r2 = pcall(function() return game.ReplicatedStorage.Remotes.CommF_:InvokeServer("Ectoplasm", "Change", 4) end)
	buySay("ghoul: " .. (ok2 and tostring(r2) or tostring(r2)))
end, "Buy")

end)
if not okB2 then warn("[HUB] Buy page build failed: " .. tostring(errB2)) end
-- ===================== RACE PAGE (Auto Race V2 -> V3; V4 research only) =====================
local RacePage = CreatePage("Race")
local okR2, errR2 = pcall(function()

local rv2Toggle = CreateToggle(RacePage, "Auto Race V2 + V3", "Auto accept + complete quest: V2 Alchemist (flowers) -> V3 Wenlocktoad (Sea 2, needs 500k / 2M Beli)", function(v)
	if v then _G.RaceQuest.Start() else _G.RaceQuest.Stop() end
end)
FARM2_TOGGLES["RaceQuest"] = rv2Toggle

CreateActionButton(RacePage, "Check Race Status", "Print race + stage V1/V2/V3/V4 to console (V4 trial not automated yet)", function()
	pcall(function()
		local plr = game.Players.LocalPlayer
		local CommF = game.ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_")
		local a, w = nil, nil
		pcall(function() a = CommF:InvokeServer("Alchemist", "1") end)
		pcall(function() w = CommF:InvokeServer("Wenlocktoad", "1") end)
		local stage = "V1"
		if plr.Character and plr.Character:FindFirstChild("RaceTransformed") then stage = "V4"
		elseif w == -2 then stage = "V3"
		elseif a == -2 then stage = "V2" end
		local race, beli = "?", 0
		pcall(function() race = tostring(plr.Data.Race.Value) end)
		pcall(function() beli = plr.Data.Beli.Value end)
		local msg = string.format("race=%s stage=%s Alchemist=%s Wenlocktoad=%s beli=%d", race, stage, tostring(a), tostring(w), beli)
		print("[HUB] race: " .. msg)
		if _G.StatusLabel then _G.StatusLabel.Text = "Race: " .. stage .. " " .. race end
	end)
end, "Check")

end)
if not okR2 then warn("[HUB] Race page build failed: " .. tostring(errR2)) end
print("[HUB] ck9: banana autofarm page OK")

-- ===================== BOUNTY PAGE =====================
local BountyPage = CreatePage("Bounty")
local okB2, errB2 = pcall(function()

local BPlayers = game:GetService("Players")
local BRunService = game:GetService("RunService")
local BPlr = BPlayers.LocalPlayer

local bountyCfg = {
	TargetName = "Random",  -- "Random" | "Nearest" | ten player
	MinDist = 10,
	MaxDist = 20,
	Height = 5,
	OrbitSpeed = 2.0,
	RetreatHP = 0.35,       -- duoi 35% mau -> bay len + xa
	RetreatHeight = 40,     -- do cao thot
	WaterSafeY = 3,         -- Y toi thieu (duoi moi = nuoc -> chet duoi)
	AutoAim = false,        -- aim skill: luon nhin target
	Debug = false,
}

local bountyActive = false
local bountyAngle = 0
local bountyTarget = nil
local bountyConn = nil
local bountyHuntToggle = nil
local bountyAimToggle = nil
local orbitStep -- forward declare (dung trong startBounty)

local function bountyRoot()
	local c = BPlr.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end

local function bountyHum()
	local c = BPlr.Character
	return c and c:FindFirstChildOfClass("Humanoid")
end

local function targetRoot()
	local t = bountyTarget
	if not t then return nil end
	local c = t.Character
	if not c then return nil end
	local h = c:FindFirstChildOfClass("Humanoid")
	if h and h.Health <= 0 then return nil end
	return c:FindFirstChild("HumanoidRootPart")
end

local function bountyDbg(msg)
	if not bountyCfg.Debug then return end
	print(string.format("[Bounty] %s | %s", os.date("%H:%M:%S"), msg))
end

local function bountyStatus(txt)
	if _G.StatusLabel then _G.StatusLabel.Text = "Bounty: " .. txt end
end

local function getPlayerNames()
	local names = { "Random", "Nearest" }
	for _, p in ipairs(BPlayers:GetPlayers()) do
		if p ~= BPlr then
			table.insert(names, p.Name)
		end
	end
	return names
end

-- lay player gan nhat co character
local function nearestPlayer()
	local myRoot = bountyRoot()
	if not myRoot then return nil end
	local best, bestD = nil, 9e9
	for _, p in ipairs(BPlayers:GetPlayers()) do
		if p ~= BPlr and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
			local h = p.Character:FindFirstChildOfClass("Humanoid")
			if not h or h.Health > 0 then
				local d = (p.Character.HumanoidRootPart.Position - myRoot.Position).Magnitude
				if d < bestD then best, bestD = p, d end
			end
		end
	end
	return best
end

local function resolveTarget()
	local mode = bountyCfg.TargetName
	if mode == "Nearest" then
		return nearestPlayer()
	elseif mode == "Random" or mode == "" or mode == "(none)" then
		local pool = {}
		for _, p in ipairs(BPlayers:GetPlayers()) do
			if p ~= BPlr and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
				table.insert(pool, p)
			end
		end
		if #pool == 0 then return nil end
		return pool[math.random(1, #pool)]
	end
	local p = BPlayers:FindFirstChild(mode)
	if p and p ~= BPlr then return p end
	return nil
end

local function stopBounty()
	bountyActive = false
	if bountyConn then bountyConn:Disconnect() bountyConn = nil end
	bountyTarget = nil
	pcall(function()
		local f = _G.FlySystem
		-- Stop() vi du: Cancel() chi restoreFloat khi AutoFarm.Enabled=false
		-- -> AutoFarm dang bat thi BodyClip/eltrul/con troi, Stop() luon restore
		if f and f.Stop then f.Stop() elseif f and f.Cancel then f.Cancel() end
	end)
	-- cleanup explicit: zero velocity + PlatformStand + xoa BodyVelocity con sot
	pcall(function()
		local c = BPlr.Character
		if not c then return end
		local r = c:FindFirstChild("HumanoidRootPart")
		if r then
			r.AssemblyLinearVelocity = Vector3.zero
			r.AssemblyAngularVelocity = Vector3.zero
			for _, n in ipairs({ "FloatForce", "BodyVelocity", "BodyPosition", "BodyGyro" }) do
				local b = r:FindFirstChild(n)
				if b then b:Destroy() end
			end
		end
		local h = c:FindFirstChildOfClass("Humanoid")
		if h then
			if h.PlatformStand then h.PlatformStand = false end
			if h.JumpPower == 0 then
				h.JumpPower = _G.AutoFarmSavedJP or 50
				_G.AutoFarmSavedJP = nil
			end
		end
		local head = c:FindFirstChild("Head")
		if head then
			for _, n in ipairs({ "BodyClip", "eltrul" }) do
				local b = head:FindFirstChild(n)
				if b then b:Destroy() end
			end
		end
	end)
	if bountyHuntToggle then bountyHuntToggle.Set(false, true) end
	bountyStatus("idle")
	bountyDbg("STOP")
end

local function startBounty()
	if bountyActive then return end
	local target = resolveTarget()
	if not target then
		bountyStatus("khong co player")
		if bountyHuntToggle then bountyHuntToggle.Set(false, true) end
		return
	end
	bountyTarget = target
	bountyActive = true
	bountyAngle = 0
	bountyStatus("hunt: " .. target.Name)
	bountyDbg("START -> " .. target.Name)

	-- bay gan truoc neu qua xa
	local tRoot = targetRoot()
	local myRoot = bountyRoot()
	if tRoot and myRoot then
		local tPos = tRoot.Position
		local myPos = myRoot.Position
		if (tPos - myPos).Magnitude > 80 and _G.FlySystem then
			local off = myPos - tPos
			if off.Magnitude < 1 then off = Vector3.new(0, 0, 1) end
			off = off.Unit
			local approach = tPos + off * 16 + Vector3.new(0, bountyCfg.Height, 0)
			_G.FlySystem.To(CFrame.new(approach, tPos))
		end
	end

	bountyConn = BRunService.Heartbeat:Connect(function(dt)
		pcall(orbitStep, dt)
	end)
end

-- Orbit + retreat + aim
orbitStep = function(dt)
	if not bountyActive then return end
	local myRoot = bountyRoot()
	local tRoot = targetRoot()
	if not myRoot then return end
	if not tRoot then
		-- target mat: Random/Nearest -> re-pick, ten cu -> stop
		local mode = bountyCfg.TargetName
		if mode == "Random" or mode == "Nearest" then
			local nt = resolveTarget()
			if nt then
				bountyTarget = nt
				bountyAngle = 0
				bountyStatus("hunt: " .. nt.Name)
				bountyDbg("re-target -> " .. nt.Name)
				return
			end
		end
		stopBounty()
		bountyStatus("target lost")
		return
	end

	local tPos = tRoot.Position
	local myPos = myRoot.Position
	local dist = (tPos - myPos).Magnitude
	local hum = bountyHum()

	-- ===== RETREAT: mau thap -> bay LEN + XA, luon Y duong =====
	if hum and hum.MaxHealth > 0 and hum.Health / hum.MaxHealth < bountyCfg.RetreatHP then
		local away = myPos - tPos
		if away.Magnitude < 1 then away = Vector3.new(0, 0, 1) end
		away = away.Unit
		-- retreat: XA horizontal + LEN Y (Y duong, tranh nuoc)
		local retreatPos = myPos + away * 50 + Vector3.new(0, bountyCfg.RetreatHeight, 0)
		-- dam bao Y retreat > WaterSafeY (khong buoc nuoc)
		if retreatPos.Y < bountyCfg.WaterSafeY then
			retreatPos = Vector3.new(retreatPos.X, bountyCfg.WaterSafeY + 20, retreatPos.Z)
		end
		if _G.FlySystem then
			_G.FlySystem.To(CFrame.new(retreatPos, tPos)) -- van nhin target de aim
		end
		bountyStatus(string.format("RETREAT %.0f%% HP", hum.Health / hum.MaxHealth * 100))
		bountyDbg("retreat - low hp")
		return
	end

	-- ===== ORBIT 10-20 studs =====
	local midR = (bountyCfg.MinDist + bountyCfg.MaxDist) / 2
	local ampR = (bountyCfg.MaxDist - bountyCfg.MinDist) / 2

	bountyAngle = bountyAngle + bountyCfg.OrbitSpeed * dt
	local desiredR = midR + math.sin(bountyAngle * 0.5) * ampR * 0.6

	local flat = Vector3.new(myPos.X - tPos.X, 0, myPos.Z - tPos.Z)
	local dir
	if flat.Magnitude > 0.5 then
		dir = flat.Unit
	else
		dir = Vector3.new(math.cos(bountyAngle), 0, math.sin(bountyAngle))
	end

	local a = bountyCfg.OrbitSpeed * dt
	local cosA, sinA = math.cos(a), math.sin(a)
	local newDir = Vector3.new(
		dir.X * cosA - dir.Z * sinA,
		0,
		dir.X * sinA + dir.Z * cosA
	)

	-- Y goal: luon max(Height, WaterSafeY) de khong buoc nuoc
	local goalY = math.max(bountyCfg.Height, bountyCfg.WaterSafeY)
	local goalPos = tPos + newDir * desiredR + Vector3.new(0, goalY, 0)
	-- neu target duoi nuoc (Y am) -> van giu minh tren Y duong
	if goalPos.Y < bountyCfg.WaterSafeY then
		goalPos = Vector3.new(goalPos.X, bountyCfg.WaterSafeY, goalPos.Z)
	end

	-- ===== AUTO AIM: luon CFrame look target =====
	local lookCF = CFrame.new(goalPos, tPos) -- mac dinh da nhin target

	if dist > 45 then
		if _G.FlySystem then
			_G.FlySystem.To(lookCF)
		end
		bountyDbg(string.format("far %.0f -> approach", dist))
		return
	end

	pcall(function()
		local f = _G.FlySystem
		if f and f.IsFlying and f.IsFlying() then f.Cancel() end
	end)

	local alpha = math.min(dt * 14, 1)
	if bountyCfg.AutoAim then
		-- aim: nhanh hon, dung LookVector day du
		myRoot.CFrame = myRoot.CFrame:Lerp(lookCF, math.min(dt * 20, 1))
	else
		myRoot.CFrame = myRoot.CFrame:Lerp(lookCF, alpha)
	end
	myRoot.AssemblyLinearVelocity = Vector3.zero
	myRoot.AssemblyAngularVelocity = Vector3.zero
end

-- dropdown attach truc tiep page (khong dung container fixed height)
local playerDropHolder = nil

local function rebuildPlayerDropdown()
	if playerDropHolder then
		pcall(function() playerDropHolder:Destroy() end)
		playerDropHolder = nil
	end
	playerDropHolder = CreatePickDropdown(BountyPage, "Target Player (Random / Nearest / ten)", getPlayerNames(), bountyCfg.TargetName, function(v)
		bountyCfg.TargetName = v
	end)
end
rebuildPlayerDropdown()

-- Teleport to Player = TOGGLE (bat = hunt, tat = stop ngay)
bountyHuntToggle = CreateToggle(BountyPage, "Teleport to Player", "Bat: bay den target + orbit 10-20 studs. Tat: dung ngay.", function(v)
	if v then
		startBounty()
	else
		stopBounty()
	end
end)

-- Auto Aim Skill = TOGGLE
bountyAimToggle = CreateToggle(BountyPage, "Auto Aim Skill", "Luon CFrame look target de skill trung. Tat: bo aim.", function(v)
	bountyCfg.AutoAim = v
end)

CreateActionButton(BountyPage, "Refresh Player List", "Cap nhat lai danh sach player trong server", function()
	rebuildPlayerDropdown()
end, "Refresh")

CreateToggle(BountyPage, "Bounty: Debug", "Log chi tiet orbit/retreat len console", function(v)
	bountyCfg.Debug = v
end)

end)
if not okB2 then warn("[HUB] Bounty page build failed: " .. tostring(errB2)) end

-- ===================== GET ITEM PAGE (Yama + Tushita) =====================
local GetItemPage = CreatePage("Get Item")
local okGI, errGI = pcall(function()

-- ===== Yama =====
local yamaToggle = CreateToggle(GetItemPage, "Auto Yama", "Farm elite to 30/30, fly to Hydra waterfall, kill Ghost then click Sealed Katana", function(v)
	if v then _G.AutoYama.Start() else _G.AutoYama.Stop() end
end)
FARM2_TOGGLES["AutoYama"] = yamaToggle

local yamaFarmToggle = CreateToggle(GetItemPage, "Yama: Farm Elite Inline", "Auto accept quest + kill elite when progress < 30 (no need to turn on Auto Elite Hunter)", function(v)
	_G.AutoYama.Config.FarmElite = v
end)
yamaFarmToggle.Set(true, true)

CreateToggle(GetItemPage, "Yama: Debug", "Print detailed Yama steps to console", function(v)
	_G.AutoYama.Config.Debug = v
end)

-- ===== Tushita =====
local tushToggle = CreateToggle(GetItemPage, "Auto Tushita", "Enter the waterfall gate (need rip_indra alive), light 5 torches and kill Longma", function(v)
	if v then _G.AutoTushita.Start() else _G.AutoTushita.Stop() end
end)
FARM2_TOGGLES["AutoTushita"] = tushToggle

local tushRemoteToggle = CreateToggle(GetItemPage, "Tushita: Remote Torch", "Light torches via remote (fast, method 3nn/vxeze)", function(v)
	_G.AutoTushita.Config.UseRemoteTorch = v
end)
tushRemoteToggle.Set(true, true)

CreateToggle(GetItemPage, "Tushita: Physical Torch", "Fly through the Holy Torch path first, then fire the remote (slow, mimics real walk)", function(v)
	_G.AutoTushita.Config.UsePhysicalTorch = v
end)

local tushHintToggle = CreateToggle(GetItemPage, "Tushita: Hint Rip Indra", "Warn when rip_indra is not spawned (need God's Chalice + Summon Rip Indra)", function(v)
	_G.AutoTushita.Config.HintRipIndra = v
end)
tushHintToggle.Set(true, true)

CreateToggle(GetItemPage, "Tushita: Debug", "Print detailed Tushita steps to console", function(v)
	_G.AutoTushita.Config.Debug = v
end)

end)
if not okGI then warn("[HUB] Get Item page build failed: " .. tostring(errGI)) end

-- ===================== TABS =====================
local tabs = {
{Name = "Information", Page = InfoPage, Color = C.TabFarm},
{Name = "Farming", Page = FarmingPage, Color = C.TabSettings},
{Name = "Auto Farm", Page = Farm2Page, Color = C.TabAuto},
{Name = "Raid", Page = RaidPage, Color = C.TabRaid},
{Name = "Devil Fruit", Page = FruitPage, Color = C.TabFruit},
{Name = "Teleport", Page = TeleportPage, Color = C.TabTeleport},
{Name = "Buy", Page = BuyPage, Color = C.TabBuy},
{Name = "Race", Page = RacePage, Color = C.TabRace},
{Name = "Bounty", Page = BountyPage, Color = C.TabBounty},
{Name = "Get Item", Page = GetItemPage, Color = C.TabItems},
{Name = "Settings", Page = SettingsPage, Color = C.TabMisc},
}
print("[HUB] ck8: tabs OK")

local tabBtns = {}
local currentTabIndex = 1

for i, tab in ipairs(tabs) do
	local btnHolder = Instance.new("Frame")
	btnHolder.Size = UDim2.new(1, 0, 0, BTN_H)
	btnHolder.BackgroundTransparency = 1
	btnHolder.LayoutOrder = i
	btnHolder.Parent = TabsHolder

	local btnShadow = Instance.new("Frame")
	btnShadow.Size = UDim2.new(1, 0, 1, 0)
	btnShadow.Position = UDim2.new(0, 0, 0, 2)
	btnShadow.BackgroundColor3 = C.Shadow
	btnShadow.BackgroundTransparency = 0.88
	btnShadow.BorderSizePixel = 0
	btnShadow.ZIndex = 11
	btnShadow.Parent = btnHolder
	Instance.new("UICorner", btnShadow).CornerRadius = UDim.new(0, 10)

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 1, 0)
	btn.BackgroundColor3 = C.RowBG
	btn.BackgroundTransparency = i == 1 and 0.86 or 0.95
	btn.Text = ""
	btn.ZIndex = 12
	btn.Parent = btnHolder
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

	local btnStroke = Instance.new("UIStroke", btn)
	btnStroke.Color = C.Stroke
	btnStroke.Thickness = 1
	btnStroke.Transparency = i == 1 and 0.7 or 0.9

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -18, 1, 0)
	lbl.Position = UDim2.new(0, 14, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = tab.Name
	lbl.TextColor3 = C.Text
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 14
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 13
	lbl.Parent = btn

	tabBtns[i] = {Btn = btn, Stroke = btnStroke, Tab = tab}

	btn.MouseButton1Click:Connect(function()
		if currentTabIndex == i then return end
		currentTabIndex = i
		for _, p in ipairs(Pages:GetChildren()) do p.Visible = false end
		tab.Page.Visible = true
		ContentTitle.Text = tab.Name
		SearchBox.Text = ""
		FilterCards(tab.Page, "")
		for _, t in ipairs(tabBtns) do
			TweenService:Create(t.Btn, TWEEN, {BackgroundTransparency = 0.95}):Play()
			TweenService:Create(t.Stroke, TWEEN, {Transparency = 0.9}):Play()
		end
		TweenService:Create(btn, TWEEN, {BackgroundTransparency = 0.86}):Play()
		TweenService:Create(btnStroke, TWEEN, {Transparency = 0.7}):Play()
		MoveIndicatorTo(i, tab.Color)
		PlayPageAnimation(tab.Page)
	end)

	btn.MouseEnter:Connect(function()
		if currentTabIndex ~= i then TweenService:Create(btn, TWEEN, {BackgroundTransparency = 0.88}):Play() end
	end)
	btn.MouseLeave:Connect(function()
		if currentTabIndex ~= i then TweenService:Create(btn, TWEEN, {BackgroundTransparency = 0.95}):Play() end
	end)
end

TabIndicator.Position = UDim2.new(0, 0, 0, IndicatorY(1))
TabIndicator.BackgroundColor3 = tabs[1].Color

-- ===================== EXECUTE ANIMATION =====================
local executeTween = TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
TweenService:Create(MainScale, executeTween, {Scale = 1}):Play()
TweenService:Create(ShadowScale, executeTween, {Scale = 1}):Play()

task.delay(0.12, function()
	PlayPageAnimation(InfoPage)
end)

-- ===================== DRAG SYSTEM =====================
local dragging = false
local dragStart, startMain, startShadow, dragInput

local function EnableDragOn(guiObject)
	guiObject.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			local mouseObj = UserInputService:GetMouseLocation()
			local guiObjects = {}
			pcall(function() guiObjects = CoreGui:GetGuiObjectsAtPosition(mouseObj.X, mouseObj.Y) end)
			if #guiObjects == 0 then
				pcall(function() guiObjects = LocalPlayer:WaitForChild("PlayerGui"):GetGuiObjectsAtPosition(mouseObj.X, mouseObj.Y) end)
			end
			
			for _, obj in ipairs(guiObjects) do
				if obj:IsA("TextButton") or obj:IsA("TextBox") or obj.Name == "Card" or obj.Name == "Holder" then
					return
				end
			end

			dragging = true
			dragStart = input.Position
			startMain = Main.Position
			startShadow = ShadowHolder.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)

	guiObject.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
	end)
end

EnableDragOn(Main)
EnableDragOn(Sidebar)
EnableDragOn(Logo)
EnableDragOn(Content)
EnableDragOn(ContentTitle)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local d = input.Position - dragStart
		Main.Position = UDim2.new(startMain.X.Scale, startMain.X.Offset + d.X, startMain.Y.Scale, startMain.Y.Offset + d.Y)
		ShadowHolder.Position = UDim2.new(startShadow.X.Scale, startShadow.X.Offset + d.X, startShadow.Y.Scale, startShadow.Y.Offset + d.Y)
	end
end)

-- ===================== RESIZE SYSTEM =====================
local BORDER = 8
local resizeHandles = {
	Right = {Anchor = Vector2.new(1, 0.5), Pos = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0, BORDER, 1, -BORDER*2), Dir = Vector2.new(1, 0)},
	Left = {Anchor = Vector2.new(0, 0.5), Pos = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(0, BORDER, 1, -BORDER*2), Dir = Vector2.new(-1, 0)},
	Bottom = {Anchor = Vector2.new(0.5, 1), Pos = UDim2.new(0.5, 0, 1, 0), Size = UDim2.new(1, -BORDER*2, 0, BORDER), Dir = Vector2.new(0, 1)},
	Top = {Anchor = Vector2.new(0.5, 0), Pos = UDim2.new(0.5, 0, 0, 0), Size = UDim2.new(1, -BORDER*2, 0, BORDER), Dir = Vector2.new(0, -1)},
	BottomRight = {Anchor = Vector2.new(1, 1), Pos = UDim2.new(1, 0, 1, 0), Size = UDim2.new(0, BORDER, 0, BORDER), Dir = Vector2.new(1, 1)},
	BottomLeft = {Anchor = Vector2.new(0, 1), Pos = UDim2.new(0, 0, 1, 0), Size = UDim2.new(0, BORDER, 0, BORDER), Dir = Vector2.new(-1, 1)},
	TopRight = {Anchor = Vector2.new(1, 0), Pos = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, BORDER, 0, BORDER), Dir = Vector2.new(1, -1)},
	TopLeft = {Anchor = Vector2.new(0, 0), Pos = UDim2.new(0, 0, 0, 0), Size = UDim2.new(0, BORDER, 0, BORDER), Dir = Vector2.new(-1, -1)},
}

for name, info in pairs(resizeHandles) do
	local handle = Instance.new("Frame")
	handle.Name = "Resize_" .. name
	handle.AnchorPoint = info.Anchor
	handle.Position = info.Pos
	handle.Size = info.Size
	handle.BackgroundTransparency = 1
	handle.ZIndex = 100
	handle.Parent = Main

	local resizing = false
	local rStartMouse, rStartSize, rStartPos, rInput

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizing = true
			rStartMouse = input.Position
			rStartSize = Main.Size
			rStartPos = Main.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then resizing = false end
			end)
		end
	end)
	handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then rInput = input end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if resizing and (input == rInput or input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - rStartMouse
			local newW, newH = rStartSize.X.Offset, rStartSize.Y.Offset
			local posX, posY = rStartPos.X.Offset, rStartPos.Y.Offset
			if info.Dir.X ~= 0 then
				newW = math.max(MIN_SIZE.X, rStartSize.X.Offset + (delta.X * info.Dir.X))
				posX = rStartPos.X.Offset + ((newW - rStartSize.X.Offset) / 2 * info.Dir.X)
			end
			if info.Dir.Y ~= 0 then
				newH = math.max(MIN_SIZE.Y, rStartSize.Y.Offset + (delta.Y * info.Dir.Y))
				posY = rStartPos.Y.Offset + ((newH - rStartSize.Y.Offset) / 2 * info.Dir.Y)
			end
			Main.Size = UDim2.new(0, newW, 0, newH)
			Main.Position = UDim2.new(rStartPos.X.Scale, posX, rStartPos.Y.Scale, posY)
			ShadowHolder.Size = Main.Size
			ShadowHolder.Position = Main.Position
		end
	end)
end

end)()
-- UI_TAIL_IIFE_END
print("[SCRIPT HUB N] Loaded | tabs: Information + Farming + Auto Farm + Raid + Devil Fruit + Teleport + Buy + Race + Bounty + Get Item + Settings | _G.AutoFarmNM / _G.FlySystem / BananaCat x11")
