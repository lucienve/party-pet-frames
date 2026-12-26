-- Simple Party Pet Frames: secure click-to-target; never replaces Blizzard unit frames.
local addon = CreateFrame("Frame")
---@type SimplePartyPetFramesButton[]
local frames = {}
---@type SimplePartyPetFramesActiveDB?
local db
local initialized = false
local pendingInit = false
local moving = false
local pendingLock = false
local elapsed = 0
local PREFIX = "|cff85d7ffSimple Party Pet Frames:|r "
---@type string[]
local PARTY_UNITS = { "party1", "party2", "party3", "party4" }
---@type string[]
local PET_UNITS = { "partypet1", "partypet2", "partypet3", "partypet4" }
---@type PetUnitEvent[]
local PET_EVENTS = {
    "UNIT_HEALTH",
    "UNIT_MAXHEALTH",
    "UNIT_POWER_UPDATE",
    "UNIT_MAXPOWER",
    "UNIT_DISPLAYPOWER",
    "UNIT_NAME_UPDATE",
    "UNIT_PORTRAIT_UPDATE",
    "UNIT_FLAGS",
}
---@param msg string
local function say(msg) print(PREFIX .. msg) end
---@param v any
---@return boolean
local function secret(v)
    return type(issecretvalue) == "function" and issecretvalue(v)
end
---@param v any
---@return boolean
local function publicTrue(v)
    return not secret(v) and not not v
end
---@param parent Frame
---@param x number
---@param y number
---@param width number
---@param height number
---@param r number
---@param g number
---@param b number
---@return StatusBar
local function makeBar(parent, x, y, width, height, r, g, b)
    local bar = CreateFrame("StatusBar", nil, parent)
    bar:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    bar:SetSize(width, height)
    bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    bar:SetStatusBarColor(r, g, b)
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(0)
    local bg = bar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(.06, .08, .12, .95)
    return bar
end
---@param frame Frame?
---@param unit string
---@return boolean
local function matchAnchor(frame, unit)
    if not frame or not frame.IsShown or not frame:IsShown() then return false end
    ---@cast frame PartyAnchorFrame
    local u = frame.unit
    if secret(u) then return false end
    if not u and frame.GetAttribute then u = frame:GetAttribute("unit") end
    return not secret(u) and u == unit
end
---@param unit string
---@param depth integer
---@param ... Frame
---@return Frame?
local function scanChildren(unit, depth, ...)
    local count = select("#", ...)
    for idx = 1, count do
        local child = select(idx, ...)
        if matchAnchor(child, unit) then return child end
        if depth > 0 and child and child.GetChildren then
            local found = scanChildren(unit, depth - 1, child:GetChildren())
            if found then return found end
        end
    end
end
-- Check known frame layouts, then examine immediate children for unit identity.
---@param i integer
---@return Frame?
local function getAnchor(i)
    local unit = PARTY_UNITS[i]
    local party = PartyFrame
    if party then
        ---@type PartyAnchorFrame?
        local direct = party["MemberFrame"..i] or party["PartyMemberFrame"..i]
        if matchAnchor(direct, unit) then return direct end
        if party.GetChildren then
            local found = scanChildren(unit, 1, party:GetChildren())
            if found then return found end
        end
        if direct and direct.IsShown and direct:IsShown() then
            local u = direct.unit
            if not secret(u) and (u == nil or u == unit) then return direct end
        end
    end
    ---@type Frame?
    local old = _G["PartyMemberFrame"..i]
    if old and old:IsShown() then return old end
end
---@param f SimplePartyPetFramesButton
---@param i integer
local function place(f, i)
    if not db or InCombatLockdown() or moving then return end
    local pos = db.positions[i]
    local anchor = (not pos and not IsInRaid() and publicTrue(UnitExists(PARTY_UNITS[i]))) and getAnchor(i) or nil
    local partySize = GetNumSubgroupMembers()
    ---@type "manual" | "side" | "below" | "fallback"
    local mode = pos and "manual" or (anchor and (partySize > 1 and "side" or "below") or "fallback")
    if f.mode == mode and f.anchor == anchor then return end
    f:ClearAllPoints()
    if pos then
        f:SetPoint("CENTER", UIParent, "CENTER", pos.x, pos.y)
    elseif anchor then
        if mode == "below" then
            f:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 16, -4)
        else
            f:SetPoint("LEFT", anchor, "RIGHT", 8, 0)
        end
    else
        f:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 35, -250 - (i - 1) * 48)
    end
    f.anchor = anchor
    f.mode = mode
end
-- Visibility is controlled by the game's secure macro conditional driver,
-- not insecure Show/Hide calls while combat is locked down.
---@param f SimplePartyPetFramesButton
local function configure(f)
    if InCombatLockdown() then return end
    local pet = f.pet
    local condition
    if moving then
        condition = "[combat,group:raid] hide; [combat,@"..pet..",exists] show; [combat] hide; show"
    else
        condition = "[group:raid] hide; [@"..pet..",exists] show; hide"
    end
    if f.visibilityCondition ~= condition then
        if f.visibilityCondition then
            UnregisterStateDriver(f, "visibility")
        end
        RegisterStateDriver(f, "visibility", condition)
        f.visibilityCondition = condition
    end
end
---@param edges Texture[]
---@param flag boolean?
---@param forceVisible boolean
local function applyEdgeAlpha(edges, flag, forceVisible)
    if forceVisible then
        for _, tex in ipairs(edges) do tex:SetAlpha(1) end
        return
    end
    if not secret(flag) then
        local alpha = flag and 1 or 0
        for _, tex in ipairs(edges) do tex:SetAlpha(alpha) end
        return
    end
    -- Apply secret booleans directly to alpha without inspecting their truthiness.
    for _, tex in ipairs(edges) do
        local ok = pcall(tex.SetAlphaFromBoolean, tex, flag, 1, 0)
        if not ok then tex:SetAlpha(0) end
    end
end
---@param f SimplePartyPetFramesButton
---@param pet string?
local function combatEdge(f, pet)
    ---@type boolean?
    local combat = nil
    ---@type boolean?
    local isTarget = nil
    if pet then
        local combatOk, combatVal = pcall(UnitAffectingCombat, pet)
        if combatOk then combat = combatVal end
        local targetOk, targetVal = pcall(UnitIsUnit, pet, "target")
        if targetOk then isTarget = targetVal end
    end
    applyEdgeAlpha(f.combatEdges, combat, false)
    applyEdgeAlpha(f.selectionEdges, isTarget, moving)
    if moving or publicTrue(isTarget) then
        f:SetBackdropBorderColor(.95, .72, .22, 1)
    else
        f:SetBackdropBorderColor(.66, .63, .53, 1)
    end
end
---@param bar StatusBar
---@param maximum number
---@param value number
local function applyBarValues(bar, maximum, value)
    bar:SetMinMaxValues(0, maximum)
    bar:SetValue(value)
end
---@param bar StatusBar
---@param maximum number
---@param value number
---@return boolean
local function setBar(bar, maximum, value)
    -- Pass combat-restricted values directly to native status-bar widgets.
    -- Do not compare, calculate, stringify or use them to select targets.
    if not secret(maximum) and (type(maximum) ~= "number" or maximum <= 0) then
        bar:SetMinMaxValues(0, 1)
        bar:SetValue(0)
        return false
    end
    local ok = pcall(applyBarValues, bar, maximum, value)
    if not ok then
        bar:SetMinMaxValues(0, 1)
        bar:SetValue(0)
    end
    return ok
end
---@param f SimplePartyPetFramesButton
local function updateFrame(f)
    if not db then return end
    local i = f.index
    local owner = PARTY_UNITS[i]
    local pet = f.pet
    local visible = not IsInRaid() and publicTrue(UnitExists(owner)) and publicTrue(UnitExists(pet))
    if visible or moving then
        if visible then
            combatEdge(f, pet)
            local n = UnitName(pet)
            if secret(n) then
                local ok = pcall(f.name.SetText, f.name, n)
                if not ok then f.name:SetText("Party pet") end
            else
                f.name:SetText(n or "Party pet")
            end
            local good = setBar(f.health, UnitHealthMax(pet), UnitHealth(pet))
            f.healthText:SetText(good and "" or "?")
            local pt = UnitPowerType(pet)
            if not secret(pt) and pt == 0 then
                f.power:SetStatusBarColor(.23, .45, .95)
            else
                f.power:SetStatusBarColor(.94, .56, .15)
            end
            setBar(f.power, UnitPowerMax(pet), UnitPower(pet))
            if f.lastPortrait ~= pet or f.refreshPortrait then
                local ok = pcall(SetPortraitTexture, f.portrait, pet)
                if not ok then f.portrait:SetTexture("Interface\\Icons\\Ability_Hunter_BeastCall") end
                f.lastPortrait = pet
                f.refreshPortrait = false
            end
        else
            combatEdge(f, nil)
            f.name:SetText("Pet "..i.." (preview)")
            f.health:SetMinMaxValues(0, 100)
            f.health:SetValue(80)
            f.healthText:SetText("")
            f.power:SetMinMaxValues(0, 100)
            f.power:SetValue(65)
            f.portrait:SetTexture("Interface\\Icons\\Ability_Hunter_BeastCall")
            f.lastPortrait = nil
        end
    else
        combatEdge(f, nil)
        f.lastPortrait = nil
    end
end
local function refresh()
    if not db then return end
    for i, f in ipairs(frames) do
        place(f, i)
        updateFrame(f)
    end
end
---@param self SimplePartyPetFramesButton
---@param event PetUnitEvent
local function onPetEvent(self, event)
    if not initialized then return end
    if event == "UNIT_PORTRAIT_UPDATE" or event == "UNIT_PET" then
        self.refreshPortrait = true
    end
    if event == "UNIT_PET" then
        place(self, self.index)
    end
    updateFrame(self)
end
---@param _ Frame
---@param dt number
local function onUpdate(_, dt)
    elapsed = elapsed + dt
    if elapsed < 0.20 then return end
    elapsed = 0
    if not moving and (IsInRaid() or GetNumSubgroupMembers() == 0) then return end
    refresh()
end
---@param i integer
---@return SimplePartyPetFramesButton
local function create(i)
    local f = CreateFrame("Button", "SimplePartyPetFramesFrame"..i, UIParent,
        "SecureUnitButtonTemplate,BackdropTemplate") --[[@as SimplePartyPetFramesButton]]
    f.index = i
    f.pet = PET_UNITS[i]
    f:SetAttribute("unit", f.pet)
    f:SetAttribute("*type1", "target")
    f:RegisterForClicks("AnyUp")
    f:SetSize(144, 43)
    f:SetFrameStrata("MEDIUM")
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 9,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    f:SetBackdropColor(.045, .055, .085, .94)
    f:SetBackdropBorderColor(.66, .63, .53, 1)
    f.portrait = f:CreateTexture(nil, "ARTWORK")
    f.portrait:SetSize(32, 32)
    f.portrait:SetPoint("LEFT", f, "LEFT", 5, 0)
    f.portrait:SetTexture("Interface\\Icons\\Ability_Hunter_BeastCall")
    if f.CreateMaskTexture then
        local mask = f:CreateMaskTexture(nil, "ARTWORK")
        mask:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetAllPoints(f.portrait)
        f.portrait:AddMaskTexture(mask)
    end
    f.name = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.name:SetPoint("TOPLEFT", f, "TOPLEFT", 42, -4)
    f.name:SetWidth(96)
    f.name:SetJustifyH("LEFT")
    f.name:SetWordWrap(false)
    f.name:SetMaxLines(1)
    f.name:SetText("Pet")
    f.name:SetTextColor(.91, .94, 1)
    f.health = makeBar(f, 42, -17, 96, 10, .16, .72, .25)
    f.power = makeBar(f, 42, -29, 96, 7, .91, .54, .12)
    f.healthText = f.health:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.healthText:SetPoint("CENTER")
    f.healthText:SetText("")
    -- Matching, equally thick outline strips. Combat (layer 7) takes
    -- precedence over the bright yellow selection (layer 6).
    ---@param red number
    ---@param green number
    ---@param blue number
    ---@param layer integer
    ---@return Texture[]
    local function makeEdges(red, green, blue, layer)
        ---@type Texture[]
        local edges = {}
        ---@param a FramePoint
        ---@param b FramePoint
        ---@param c number
        ---@param d number
        ---@param x FramePoint
        ---@param y FramePoint
        ---@param w number
        ---@param h number
        ---@return Texture
        local function edge(a, b, c, d, x, y, w, h)
            local tex = f:CreateTexture(nil, "OVERLAY", nil, layer)
            tex:SetColorTexture(red, green, blue, 1)
            tex:SetPoint(a, f, b, c, d)
            tex:SetPoint(x, f, y, w, h)
            tex:SetAlpha(0)
            edges[#edges + 1] = tex
            return tex
        end
        edge("TOPLEFT", "TOPLEFT", 3, -3, "TOPRIGHT", "TOPRIGHT", -3, -3):SetHeight(2)
        edge("BOTTOMLEFT", "BOTTOMLEFT", 3, 3, "BOTTOMRIGHT", "BOTTOMRIGHT", -3, 3):SetHeight(2)
        edge("TOPLEFT", "TOPLEFT", 3, -3, "BOTTOMLEFT", "BOTTOMLEFT", 3, 3):SetWidth(2)
        edge("TOPRIGHT", "TOPRIGHT", -3, -3, "BOTTOMRIGHT", "BOTTOMRIGHT", -3, 3):SetWidth(2)
        return edges
    end
    f.selectionEdges = makeEdges(1, .94, .05, 6)
    f.combatEdges = makeEdges(1, .12, .12, 7)
    ---@param self SimplePartyPetFramesButton
    f:SetScript("OnDragStart", function(self)
        if moving and not InCombatLockdown() then self.dragging = true; self:StartMoving() end
    end)
    ---@param self SimplePartyPetFramesButton
    f:SetScript("OnDragStop", function(self)
        if not self.dragging or InCombatLockdown() then return end
        self.dragging = false
        self:StopMovingOrSizing()
        if self.SetUserPlaced then self:SetUserPlaced(false) end
        if not db then return end
        local x, y = self:GetCenter()
        local ux, uy = UIParent:GetCenter()
        if x and y and ux and uy then
            db.positions[i] = { x = x - ux, y = y - uy }
            self:ClearAllPoints()
            self:SetPoint("CENTER", UIParent, "CENTER", x - ux, y - uy)
        end
        self.anchor = nil
        self.mode = "manual"
    end)
    ---@param self SimplePartyPetFramesButton
    f:SetScript("OnHide", function(self)
        if self.dragging and not InCombatLockdown() then
            self.dragging = false
            self:StopMovingOrSizing()
            if self.SetUserPlaced then self:SetUserPlaced(false) end
        end
    end)
    for _, eventName in ipairs(PET_EVENTS) do
        f:RegisterUnitEvent(eventName, f.pet)
    end
    f:RegisterUnitEvent("UNIT_PET", PARTY_UNITS[i])
    f:SetScript("OnEvent", onPetEvent)
    f:Hide()
    return f
end
local function initFrames()
    if initialized then return end
    if InCombatLockdown() then
        pendingInit = true
        return
    end
    for i = 1, 4 do
        local f = create(i)
        frames[i] = f
        place(f, i)
        configure(f)
    end
    addon:SetScript("OnUpdate", onUpdate)
    initialized = true
    pendingInit = false
    refresh()
end
---@param on boolean
local function moveMode(on)
    if InCombatLockdown() then say("Leave combat before moving frames."); return end
    if on then
        for i, f in ipairs(frames) do place(f, i) end
    end
    moving = on
    for _, f in ipairs(frames) do
        if on then
            f:RegisterForDrag("LeftButton")
        else
            if f.dragging then
                f.dragging = false
                f:StopMovingOrSizing()
                if f.SetUserPlaced then f:SetUserPlaced(false) end
            end
            f:RegisterForDrag()
        end
        configure(f)
    end
    refresh()
    if on then
        say("Drag the gold-bordered frames. Type /sppf lock when finished.")
    else
        say("Frames locked. Left-click a pet to target it.")
    end
end
addon:RegisterEvent("PLAYER_LOGIN")
addon:RegisterEvent("PLAYER_ENTERING_WORLD")
addon:RegisterEvent("GROUP_ROSTER_UPDATE")
addon:RegisterEvent("PLAYER_REGEN_ENABLED")
addon:RegisterEvent("PLAYER_REGEN_DISABLED")
addon:RegisterEvent("PLAYER_TARGET_CHANGED")
---@param _ Frame
---@param event AddonEvent
addon:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        local saved = SimplePartyPetFramesDB or {}
        saved.positions = saved.positions or {}
        SimplePartyPetFramesDB = saved
        ---@cast saved SimplePartyPetFramesActiveDB
        db = saved
        SLASH_SIMPLEPARTYPETFRAMES1 = "/sppf"
        ---@param msg string?
        SlashCmdList.SIMPLEPARTYPETFRAMES = function(msg)
            msg = (msg or ""):lower():match("^%s*(.-)%s*$")
            if msg == "move" or msg == "lock" or msg == "reset" then
                if not initialized then
                    say("Leave combat before configuring frames.")
                    return
                end
            end
            if msg == "move" then
                moveMode(true)
            elseif msg == "lock" then
                moveMode(false)
            elseif msg == "reset" then
                if InCombatLockdown() then say("Leave combat before resetting."); return end
                if not db then return end
                db.positions = {}
                for _, f in ipairs(frames) do f.mode = nil; f.anchor = nil end
                moveMode(false)
                say("Default positions restored.")
            else
                say("/sppf move | /sppf lock | /sppf reset")
            end
        end
        initFrames()
        return
    end
    if event == "PLAYER_REGEN_DISABLED" and moving then
        if not InCombatLockdown() then
            moveMode(false)
        else
            moving = false
            pendingLock = true
        end
    elseif event == "PLAYER_REGEN_ENABLED" then
        if pendingInit then
            initFrames()
        end
        if pendingLock then
            pendingLock = false
            moveMode(false)
        end
    end
    if not initialized then return end
    if event == "PLAYER_ENTERING_WORLD" or event == "GROUP_ROSTER_UPDATE" then
        for _, f in ipairs(frames) do f.refreshPortrait = true end
    end
    refresh()
end)
