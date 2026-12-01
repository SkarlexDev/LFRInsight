local LFRInsight = LibStub("AceAddon-3.0"):NewAddon("LFRInsight", "AceConsole-3.0", "AceEvent-3.0")

<<<<<<< HEAD
LFRInsight.COLORS = {
    green = "PURE_GREEN_COLOR",
    red = "RED_FONT_COLOR",
    yellow = "YELLOW_FONT_COLOR",
    white = "WHITE_FONT_COLOR",
}

LFRInsight.DASHBOARD_COLORS = {
    background = { 0.035, 0.047, 0.071, 0.99 },
    panel = { 0.067, 0.086, 0.125, 0.98 },
    panelHover = { 0.102, 0.133, 0.184, 1 },
    panelRaised = { 0.086, 0.114, 0.161, 1 },
    accent = { 0.33, 0.78, 0.72, 1 },
    accentSoft = { 0.20, 0.45, 0.45, 1 },
    text = { 0.92, 0.95, 0.98, 1 },
    muted = { 0.61, 0.68, 0.77, 1 },
    border = { 0.16, 0.21, 0.29, 1 },
    green = { 0.26, 0.66, 0.51, 1 },
}

function LFRInsight:OnInitialize()
    self.db = LibStub("AceDB-3.0"):New("LFRInsightDB", nil, true)
    self:RegisterChatCommand("lfrinsight", "ToggleLFRWindow")
    self:RegisterChatCommand("lfri", "ToggleLFRWindow")

=======
local COLORS = {
    green = "PURE_GREEN_COLOR",  -- Bright green
    red = "RED_FONT_COLOR",      -- Standard red
    yellow = "YELLOW_FONT_COLOR",-- Standard yellow
    white = "WHITE_FONT_COLOR"   -- Standard white
}

-- ============================================================================
-- Addon Lifecycle: OnInitialize
-- ============================================================================
function LFRInsight:OnInitialize()
    self.db = LibStub("AceDB-3.0"):New("LFRInsightDB", defaults, true)
    
>>>>>>> f84619d674d5181708e4b6723fd47bf99f623929
    self:InitDB()
    self:InitSettings()
end

<<<<<<< HEAD
function LFRInsight:OnEnable()
    self:InitLfrGossip()
    self:InitLFRWindow()
end

function LFRInsight:InitSettings()
    if type(lfrCollected) ~= "table" then
        lfrCollected = {}
    end
=======
-- ============================================================================
-- Addon Lifecycle: OnEnable
-- ============================================================================
function LFRInsight:OnEnable()
    -- self:Print("OnEnable fired. Welcome! Version: " .. self.db.version)
    self:InitLfrGossip()
end

-- ========================================================================
-- Initialize LFR Collected Data
-- ========================================================================
--- Initializes the structure for Looking For Raid collected data.
function LFRInsight:InitSettings()
    lfrCollected = lfrCollected or {}

>>>>>>> f84619d674d5181708e4b6723fd47bf99f623929
    if not self.db or not self.db.lfrData then
        return
    end

<<<<<<< HEAD
    for _, raids in pairs(self.db.lfrData) do
        for raidID, raid in pairs(raids) do
            if raid.wings then
                if type(lfrCollected[raidID]) ~= "table" then
                    lfrCollected[raidID] = { wings = {} }
                elseif type(lfrCollected[raidID].wings) ~= "table" then
                    lfrCollected[raidID].wings = {}
                end

                for wingID in pairs(raid.wings) do
                    if lfrCollected[raidID].wings[wingID] == nil then
                        lfrCollected[raidID].wings[wingID] = false
=======
    for raidId, raidData in pairs(self.db.lfrData) do
        lfrCollected[raidId] = lfrCollected[raidId] or { wings = {} }

        for wingId in pairs(raidData.wings or {}) do
            if lfrCollected[raidId].wings[wingId] == nil then
                lfrCollected[raidId].wings[wingId] = false
            end
        end
    end
end


-- ============================================================================
-- Hook into LFR-related gossip NPCs for automatic logic
-- ============================================================================
function LFRInsight:InitLfrGossip()
    GossipFrame:HookScript("OnShow", function()
        C_Timer.After(0.25, function() self:GossipLfr() end)
    end)

    GossipFrame:HookScript("OnHide", function()
        self.db.lockDownData = {}
        self.gossipUpdate = false
    end)
end

-- ============================================================================
-- Check npc gossipID
-- ============================================================================
function LFRInsight:GossipLfr()
    self.db.lockDownData = {}
    self:GenerateLockDownData()

    local info = UnitGUID("target")
    if not info then return end

    local _, _, _, _, _, npc_id, _ = strsplit("-", info)
    local lfrNpc = self.db.gossipData[npc_id]
    if not lfrNpc then
        local children = { GossipFrame.GreetingPanel.ScrollBox.ScrollTarget:GetChildren() }
        for _, child in ipairs(children) do
            if child.CH then
                child.CH:Hide()
            end
        end
        return
    end
    self:UpdateLfrGossip(lfrNpc)
end

-- ============================================================================
-- Update gossipData
-- ============================================================================
function LFRInsight:UpdateLfrGossip(lfrNpc)
    local children = { GossipFrame.GreetingPanel.ScrollBox.ScrollTarget:GetChildren() }
    local yOffsetAdjustment = -19 -- Height adjustment for each child
    local firstY = nil
    local currentYOffset = 0

    for _, child in ipairs(children) do
        local data = child.GetData and child:GetData()
        if data and data.info and data.info.gossipOptionID then
            local gossipRef = lfrNpc[data.info.gossipOptionID]
            if gossipRef then
                local lfrG = self.db.lfrData[gossipRef.raidID]
                if lfrG then
                    local wing = lfrG.wings[gossipRef.wingID]
                    if wing then
                        self.gossipUpdate = true
                        local lockDownInstance = self.db.lockDownData[gossipRef.raidID]

                        local totalBosses = #wing.bosses
                        local killed = 0
                        local bossTooltipLines = {}
                        for _, bossInfo in ipairs(wing.bosses) do
                            local killedState = lockDownInstance and lockDownInstance[bossInfo.index]
                            if killedState then
                                killed = killed + 1
                                table.insert(bossTooltipLines, self:TextCFormat(COLORS.red, bossInfo.bossName))
                            else
                                table.insert(bossTooltipLines, bossInfo.bossName)
                            end
                        end

                        local prefix = "[" .. killed .. "/" .. totalBosses .. "]"
                        local displayText = prefix .. " " .. wing.name

                        local stateCol = false;
                        local collectedRefState = lfrCollected[gossipRef.raidID]
                        if collectedRefState then
                            stateCol = collectedRefState["wings"][gossipRef.wingID]
                        end

                        if killed > 0 and totalBosses > killed and stateCol == false then
                            displayText = self:TextCFormat(COLORS.yellow, displayText)
                        end

                        if child.Icon and totalBosses == killed then
                            child.Icon:SetTexture(130751)
                            if stateCol == false then
                                displayText = self:TextCFormat(COLORS.green, displayText)
                            end
                        end
                        if stateCol == true then
                            displayText = self:TextCFormat(COLORS.red, displayText)
                        end
                        child:SetText(displayText)
                        child:SetHeight(16)

                        if child.CH == nil then
                            local mActionFrame = self:FrameBuilder({
                                frameName = nil,
                                parent = child,
                                width = 50,
                                height = 16,
                                point = {
                                    pos = "BOTTOMRIGHT",
                                    x = 0,
                                    y = 0,
                                }
                            })
                            mActionFrame:SetBackdropColor(0, 0, 0, 0)
                            mActionFrame:SetBackdropBorderColor(0, 0, 0, 0)
                            local aBtn = self:ButtonBuilder({
                                buttonName = nil,
                                parent = mActionFrame,
                                text = "TC/UW",
                                width = 45,
                                height = 16,
                                point = {
                                    pos = "BOTTOMLEFT",
                                    x = 0,
                                    y = 0,
                                }
                            })

                            aBtn:SetScript("OnEnter", function()
                                if self.gossipUpdate then
                                    GameTooltip:SetOwner(GossipFrame, "ANCHOR_RIGHT", 0, -34)
                                    GameTooltip:SetText("Toggle Completed/Unmark Wing", 1, 1, 1)
                                    GameTooltip:AddLine(
                                        "This allows you to mark a raid wing as completed or unmark it, providing better visual tracking of your collection",
                                        nil, nil, nil, true)
                                    GameTooltip:AddLine(
                                        self:TextCFormat(COLORS.red, "Red") ..
                                        " option text color will mark the completed state", nil, nil, nil, true)
                                    GameTooltip:Show()
                                end
                            end)
                            aBtn:SetScript("OnLeave", function()
                                if self.gossipUpdate then
                                    GameTooltip:Hide()
                                end
                            end)
                            child.CH = mActionFrame;
                            child.Btn = aBtn;
                        else
                            child.CH:Show()
                        end

                        -- change btn refs for new gossip
                        child.Btn:SetScript("OnClick", function(_, button)
                            if button == "LeftButton" then
                                local collectedRef = lfrCollected[gossipRef.raidID]
                                if collectedRef then
                                    local state = collectedRef["wings"][gossipRef.wingID]
                                    collectedRef["wings"][gossipRef.wingID] = not state
                                    LFRInsight:UpdateLfrGossip(lfrNpc)
                                end
                            end
                        end)

                        -- Adjust yOffset based on the first element with gossipOptionID
                        if not firstY then
                            firstY = select(5, child:GetPoint(1))
                        else
                            local currentX = select(4, child:GetPoint(1))
                            currentYOffset = currentYOffset + yOffsetAdjustment
                            child:SetPoint("TOPLEFT", currentX, firstY + currentYOffset)
                        end


                        child:SetScript("OnEnter", function()
                            if self.gossipUpdate then
                                GameTooltip:SetOwner(GossipFrame, "ANCHOR_RIGHT", 0, -34)
                                GameTooltip:SetText("Wing State", 1, 1, 1)
                                for _, line in ipairs(bossTooltipLines) do
                                    GameTooltip:AddLine(line, nil, nil, nil, true)
                                end
                                GameTooltip:Show()
                            end
                        end)
                        child:SetScript("OnLeave", function()
                            if self.gossipUpdate then
                                GameTooltip:Hide()
                            end
                        end)
>>>>>>> f84619d674d5181708e4b6723fd47bf99f623929
                    end
                end
            end
        end
    end
end

<<<<<<< HEAD
function LFRInsight:InitLfrGossip()
    GossipFrame:HookScript("OnShow", function()
        C_Timer.After(0.25, function()
            if GossipFrame:IsShown() then
                self:GossipLfr()
            end
        end)
    end)

    GossipFrame:HookScript("OnHide", function()
        self.db.lockDownData = {}
        self.gossipUpdate = false
        self.activeLfrNpc = nil
        GameTooltip:Hide()
    end)
end

function LFRInsight:TextCFormat(color, text)
    return "|cn" .. color .. ":" .. text .. "|r"
end

_G.LFRInsight = LFRInsight
_G.OpenLFRInsightWindow = function()
    LFRInsight:ToggleLFRWindow()
end
=======
-- ============================================================================
-- Set lockdown data
-- ============================================================================
function LFRInsight:GenerateLockDownData()
    for i = 1, GetNumSavedInstances() do
        local _, _, _, difficultyId, locked, _, _, isRaid, _, _, numEncounters, _, _, instanceId = GetSavedInstanceInfo(
            i)
        if (isRaid and (difficultyId == 7 or difficultyId == 17) and locked) then
            self.db.lockDownData[instanceId] = {}
            for j = 1, numEncounters do
                local _, _, killed = GetSavedInstanceEncounterInfo(i, j)
                self.db.lockDownData[instanceId][j] = killed
            end
        end
    end
end

-- ============================================================================
-- UI builders
-- ============================================================================
function LFRInsight:ConfigureFrame(obj, params)
    if params.width then obj:SetWidth(params.width) end
    if params.height then obj:SetHeight(params.height) end

    local p = params.point
    if p then
        obj:SetPoint(p.pos or "CENTER", p.x or 0, p.y or 0)
    else
        obj:SetPoint("CENTER", 0, 0)
    end
end

function LFRInsight:FontBuilder(params)
    local fs = params.parent:CreateFontString(nil, "OVERLAY", "GameTooltipText")
    self:ConfigureFrame(fs, params)
    fs:SetText(params.text or "")
    return fs
end

function LFRInsight:FrameBuilder(params)
    local f = CreateFrame("Frame", params.frameName, params.parent, "BackdropTemplate")
    self:ConfigureFrame(f, params)

    f:SetBackdrop({
        bgFile = params.bgFile or "Interface\\Buttons\\WHITE8x8",
        edgeFile = params.edgeFile or "Interface\\Buttons\\WHITE8x8",
        tileEdge = false,
        edgeSize = params.edgeSize or 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    f:SetBackdropColor(params.bgColorR or 0.05, params.bgColorG or 0.05, params.bgColorB or 0.05, params.bgAlpha or 0.95)
    f:SetBackdropBorderColor(0, 0, 0, 1)

    if params.titleBuilder then
        self:FontBuilder({
            parent = f,
            text = params.titleBuilder.text,
            point = params.titleBuilder.point,
        })
    end

    return f
end

function LFRInsight:ApplyElvUISkin(button)
    if not ElvUI or type(ElvUI) ~= "table" or not ElvUI[1] then return end
    pcall(function()
        local E, S = ElvUI[1], ElvUI[1]:GetModule("Skins")
        if E.private and E.private.skins and E.private.skins.blizzard and E.private.skins.blizzard.enable and E.private.skins.blizzard.merchant then
            S:HandleButton(button)
        end
    end)
end

function LFRInsight:ButtonBuilder(params)
    local b = CreateFrame("Button", params.buttonName, params.parent, "UIPanelButtonTemplate")
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:SetText(params.text or "")

    self:ConfigureFrame(b, params)
    self:ApplyElvUISkin(b)

    if params.onClickScript then
        b:HookScript("OnClick", params.onClickScript)
    end

    return b
end

function LFRInsight:TextCFormat(color, text)
    return "|cn" .. color .. ":" .. text .. "|r"
end
>>>>>>> f84619d674d5181708e4b6723fd47bf99f623929
