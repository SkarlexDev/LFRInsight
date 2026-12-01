local LFRInsight = LibStub("AceAddon-3.0"):GetAddon("LFRInsight")
local LFRGossipLib = assert(_G.LFRGossipLib, "LFRInsight requires the LFRGossipLib addon")

function LFRInsight:InitDB()
    self.db.lockDownData = {}
    self.gossipUpdate = false
    LFRGossipLib:InitLFRData(self)
    LFRGossipLib:InitLFRGossipData(self)
end

function LFRInsight:GetLFRRaid(raidID)
    return LFRGossipLib:GetLFRRaid(self, raidID)
end