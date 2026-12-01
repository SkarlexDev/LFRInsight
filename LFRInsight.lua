local LFRInsight = LibStub("AceAddon-3.0"):NewAddon("LFRInsight", "AceConsole-3.0", "AceEvent-3.0")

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

    self:InitDB()
    self:InitSettings()
end

function LFRInsight:OnEnable()
    self:InitLfrGossip()
    self:InitLFRWindow()
end

function LFRInsight:InitSettings()
    if type(lfrCollected) ~= "table" then
        lfrCollected = {}
    end
    if not self.db or not self.db.lfrData then
        return
    end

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
                    end
                end
            end
        end
    end
end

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
