local LFRInsight = LibStub("AceAddon-3.0"):NewAddon("LFRInsight", "AceConsole-3.0", "AceEvent-3.0")
local SKLib = assert(_G.SKLib, "LFRInsight requires SKLib")

LFRInsight.COLORS = SKLib.Theme.textColors
LFRInsight.DASHBOARD_COLORS = SKLib.Theme.colors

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
    return SKLib.Util.ColorText(color, text)
end

_G.LFRInsight = LFRInsight
_G.OpenLFRInsightWindow = function()
    LFRInsight:ToggleLFRWindow()
end
