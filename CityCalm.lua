-- CityCalm: lower effect settings and hide NPC yells in capital cities,
-- restore everything outside. Options: Esc > Options > AddOns > CityCalm,
-- or type /citycalm.

-- Graphics settings CityCalm can turn down. Each one can be switched
-- on or off in the options panel.
local EFFECTS = {
  { key = "spells",    cvar = "graphicsSpellDensity",      value = "0",
    label = "Spell Density to lowest (most likely to hide the lightning)" },
  { key = "weather",   cvar = "weatherDensity",            value = "0",
    label = "Weather off" },
  { key = "particles", cvar = "graphicsParticleDensity",   value = "1",
    label = "Particle Density to lowest" },
  { key = "textures",  cvar = "graphicsProjectedTextures", value = "1",
    label = "Projected Textures to lowest" },
}

-- Capital cities: map ID, English zone name (fallback), options column.
local CITIES = {
  { id = 1453, name = "Stormwind City",  col = 1 },
  { id = 1455, name = "Ironforge",       col = 1 },
  { id = 1457, name = "Darnassus",       col = 1 },
  { id = 1947, name = "The Exodar",      col = 1 },
  { id = 1955, name = "Shattrath City",  col = 1 },
  { id = 1454, name = "Orgrimmar",       col = 2 },
  { id = 1456, name = "Thunder Bluff",   col = 2 },
  { id = 1458, name = "Undercity",       col = 2 },
  { id = 1954, name = "Silvermoon City", col = 2 },
}

local CITY_BY_ID, CITY_BY_NAME = {}, {}
for _, city in ipairs(CITIES) do
  CITY_BY_ID[city.id] = city
  CITY_BY_NAME[city.name] = city
end

local DEFAULTS = {
  enabled = true,      -- addon on/off
  hideYells = true,    -- hide NPC yells in chat while in a chosen city
  chatMessages = true, -- print a line when settings are lowered/restored
  effects = { spells = true, weather = true, particles = true, textures = true },
  cities = {},         -- filled below: every city on
}
for _, city in ipairs(CITIES) do DEFAULTS.cities[city.name] = true end

local db -- CityCalmDB once loaded

local function ApplyDefaults(target, defaults)
  for k, v in pairs(defaults) do
    if type(v) == "table" then
      if type(target[k]) ~= "table" then target[k] = {} end
      ApplyDefaults(target[k], v)
    elseif target[k] == nil then
      target[k] = v
    end
  end
end

local function Print(msg)
  DEFAULT_CHAT_FRAME:AddMessage("|cff66ccffCityCalm:|r " .. msg)
end

local function SafeGetCVar(name)
  local ok, value = pcall(GetCVar, name)
  if ok then return value end
end

-- Returns the city the player is in, or nil.
local function CurrentCity()
  if C_Map and C_Map.GetBestMapForUnit then
    local mapID = C_Map.GetBestMapForUnit("player")
    if mapID and CITY_BY_ID[mapID] then return CITY_BY_ID[mapID] end
  end
  return CITY_BY_NAME[GetRealZoneText() or ""]
end

-- Lower settings, remembering the originals in saved variables so they
-- survive a logout or crash while inside a city.
local function Lower(silent)
  if db.saved then return end
  local saved = {}
  for _, effect in ipairs(EFFECTS) do
    if db.effects[effect.key] then
      local current = SafeGetCVar(effect.cvar)
      if current ~= nil then
        saved[effect.cvar] = current
        pcall(SetCVar, effect.cvar, effect.value)
      end
    end
  end
  db.saved = saved
  if not silent and db.chatMessages then Print("capital city - effects turned down.") end
end

local function Restore(silent)
  if not db.saved then return end
  for cvar, value in pairs(db.saved) do
    pcall(SetCVar, cvar, value)
  end
  db.saved = nil
  if not silent and db.chatMessages then Print("left the city - your settings are restored.") end
end

local calmHere = false -- true while in a chosen city with the addon on

-- reapply: options changed, so redo the lowering with the new choices.
local function Update(reapply)
  if not db then return end
  local city = CurrentCity()
  calmHere = db.enabled and city ~= nil and db.cities[city.name] == true
  if calmHere then
    if reapply then Restore(true) end
    Lower(reapply)
  else
    Restore(reapply)
  end
end

-- Hide NPC yells (the world buff callouts) from chat while calm.
ChatFrame_AddMessageEventFilter("CHAT_MSG_MONSTER_YELL", function()
  return calmHere and db.hideYells
end)

---------------------------------------------------------------------------
-- Options panel
---------------------------------------------------------------------------

local panel = CreateFrame("Frame")
panel.name = "CityCalm"
local checks = {}

local function AddHeader(text, y, font)
  local fs = panel:CreateFontString(nil, "ARTWORK", font or "GameFontNormal")
  fs:SetPoint("TOPLEFT", 16, y)
  fs:SetText(text)
  return fs
end

local function AddCheck(x, y, label, get, set)
  local cb = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
  cb:SetPoint("TOPLEFT", x, y)
  local text = cb:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  text:SetPoint("LEFT", cb, "RIGHT", 2, 1)
  text:SetText(label)
  cb.get = get
  cb:SetScript("OnClick", function(self)
    set(self:GetChecked() and true or false)
    Update(true)
  end)
  table.insert(checks, cb)
  return cb
end

AddHeader("CityCalm", -16, "GameFontNormalLarge")
local intro = AddHeader("Turns down effects and hides NPC callouts in the cities you choose. Your own settings come back when you leave.", -40, "GameFontHighlightSmall")
intro:SetWidth(560)
intro:SetJustifyH("LEFT")

local y = -66
AddCheck(16, y, "Enable CityCalm",
  function() return db.enabled end, function(v) db.enabled = v end)
y = y - 26
AddCheck(16, y, "Hide NPC yells in chat (world buff callouts)",
  function() return db.hideYells end, function(v) db.hideYells = v end)
y = y - 26
AddCheck(16, y, "Show a chat message when settings change",
  function() return db.chatMessages end, function(v) db.chatMessages = v end)

y = y - 40
AddHeader("In these cities, turn down:", y)
y = y - 20
for _, effect in ipairs(EFFECTS) do
  local key = effect.key
  AddCheck(16, y, effect.label,
    function() return db.effects[key] end, function(v) db.effects[key] = v end)
  y = y - 26
end

y = y - 14
AddHeader("Cities:", y)
y = y - 20
local rows = { 0, 0 }
for _, city in ipairs(CITIES) do
  local name = city.name
  local x = city.col == 1 and 16 or 240
  AddCheck(x, y - rows[city.col] * 26, name,
    function() return db.cities[name] end, function(v) db.cities[name] = v end)
  rows[city.col] = rows[city.col] + 1
end

panel:SetScript("OnShow", function()
  if not db then return end
  for _, cb in ipairs(checks) do cb:SetChecked(cb.get()) end
end)

local category
if Settings and Settings.RegisterCanvasLayoutCategory then
  category = Settings.RegisterCanvasLayoutCategory(panel, "CityCalm")
  Settings.RegisterAddOnCategory(category)
elseif InterfaceOptions_AddCategory then
  InterfaceOptions_AddCategory(panel)
end

local function OpenOptions()
  if category and Settings and Settings.OpenToCategory then
    Settings.OpenToCategory(category:GetID())
  elseif InterfaceOptionsFrame_OpenToCategory then
    -- Called twice: the old options frame often ignores the first call.
    InterfaceOptionsFrame_OpenToCategory(panel)
    InterfaceOptionsFrame_OpenToCategory(panel)
  end
end

---------------------------------------------------------------------------
-- Events and slash command
---------------------------------------------------------------------------

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
frame:SetScript("OnEvent", function(_, event, arg1)
  if event == "ADDON_LOADED" then
    if arg1 ~= "CityCalm" then return end
    CityCalmDB = CityCalmDB or {}
    ApplyDefaults(CityCalmDB, DEFAULTS)
    db = CityCalmDB
    return
  end
  -- Zone info can lag a moment behind the event, so check again shortly after.
  Update()
  if C_Timer then C_Timer.After(1, function() Update() end) end
end)

SLASH_CITYCALM1 = "/citycalm"
SlashCmdList.CITYCALM = function(arg)
  arg = (arg or ""):lower():match("^%s*(%S*)")
  if arg == "toggle" then
    db.enabled = not db.enabled
    Print(db.enabled and "enabled." or "disabled.")
    Update(true)
  elseif arg == "yells" then
    db.hideYells = not db.hideYells
    Print(db.hideYells and "NPC yells hidden in capitals." or "NPC yells shown again.")
  elseif arg == "help" then
    Print("/citycalm - open options")
    Print("/citycalm toggle - turn CityCalm on or off")
    Print("/citycalm yells - turn yell hiding on or off")
  else
    OpenOptions()
  end
end
