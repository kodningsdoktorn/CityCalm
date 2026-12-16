-- CityCalm: lower effect settings and hide NPC yells in capital cities,
-- restore everything outside.

-- Settings used inside cities. Edit these values to taste.
-- Only settings your client actually has are touched; the rest are skipped.
local CITY_SETTINGS = {
  weatherDensity          = "0", -- weather (rain, storms, lightning-style weather)
  graphicsSpellDensity    = "0", -- Spell Density: lowest ("Essential")
  graphicsParticleDensity = "1", -- Particle Density: lowest
  graphicsProjectedTextures = "1", -- Projected Textures: lowest/off
}

-- Classic/TBC map IDs of capital cities.
local CITY_MAP_IDS = {
  [1453] = true, -- Stormwind City
  [1455] = true, -- Ironforge
  [1457] = true, -- Darnassus
  [1454] = true, -- Orgrimmar
  [1456] = true, -- Thunder Bluff
  [1458] = true, -- Undercity
  [1947] = true, -- The Exodar
  [1954] = true, -- Silvermoon City
  [1955] = true, -- Shattrath City
}

-- Fallback for clients without C_Map (English zone names).
local CITY_NAMES = {
  ["Stormwind City"] = true, ["Ironforge"] = true, ["Darnassus"] = true,
  ["Orgrimmar"] = true, ["Thunder Bluff"] = true, ["Undercity"] = true,
  ["The Exodar"] = true, ["Silvermoon City"] = true, ["Shattrath City"] = true,
}

local function Print(msg)
  DEFAULT_CHAT_FRAME:AddMessage("|cff66ccffCityCalm:|r " .. msg)
end

local function SafeGetCVar(name)
  local ok, value = pcall(GetCVar, name)
  if ok then return value end
end

local function InCity()
  if C_Map and C_Map.GetBestMapForUnit then
    local mapID = C_Map.GetBestMapForUnit("player")
    if mapID and CITY_MAP_IDS[mapID] then return true end
  end
  return CITY_NAMES[GetRealZoneText() or ""] == true
end

-- Lower settings, remembering the originals in saved variables so they
-- survive a logout or crash while inside a city.
local function Lower()
  if CityCalmDB.saved then return end -- already lowered
  local saved = {}
  for name, value in pairs(CITY_SETTINGS) do
    local current = SafeGetCVar(name)
    if current ~= nil then
      saved[name] = current
      pcall(SetCVar, name, value)
    end
  end
  CityCalmDB.saved = saved
  Print("capital city - effects turned down.")
end

local function Restore()
  if not CityCalmDB.saved then return end
  for name, value in pairs(CityCalmDB.saved) do
    pcall(SetCVar, name, value)
  end
  CityCalmDB.saved = nil
  Print("left the city - your settings are restored.")
end

local calmHere = false -- true while we are in a capital with the addon on

local function Update()
  calmHere = CityCalmDB.enabled and InCity()
  if calmHere then Lower() else Restore() end
end

-- Hide NPC yells (the world buff callouts) from chat while in a capital.
local function YellFilter()
  return calmHere and CityCalmDB.hideYells
end
ChatFrame_AddMessageEventFilter("CHAT_MSG_MONSTER_YELL", YellFilter)

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
frame:SetScript("OnEvent", function(_, event, arg1)
  if event == "ADDON_LOADED" then
    if arg1 ~= "CityCalm" then return end
    CityCalmDB = CityCalmDB or {}
    if CityCalmDB.enabled == nil then CityCalmDB.enabled = true end
    if CityCalmDB.hideYells == nil then CityCalmDB.hideYells = true end
    return
  end
  -- Zone info can lag a moment behind the event, so check again shortly after.
  Update()
  if C_Timer then C_Timer.After(1, Update) end
end)

SLASH_CITYCALM1 = "/citycalm"
SlashCmdList.CITYCALM = function(arg)
  if arg and arg:lower():match("^%s*yells") then
    CityCalmDB.hideYells = not CityCalmDB.hideYells
    Print(CityCalmDB.hideYells and "NPC yells hidden in capitals." or "NPC yells shown again.")
    return
  end
  CityCalmDB.enabled = not CityCalmDB.enabled
  Print(CityCalmDB.enabled and "enabled." or "disabled.")
  Update()
end
