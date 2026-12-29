-- core.lua for ForeverNPCAssistant (WoW Forever 1.6 / Interface 16001)
local addonName, FNPA = ...
_G.ForeverNPCAssistant = FNPA

FNPA.Events = FNPA.Events or {}

FNPA.THEME = {
    bg          = { 0.17, 0.13, 0.09, 0.96 },
    headerBg    = { 0.24, 0.16, 0.09, 1.00 },
    footerBg    = { 0.21, 0.14, 0.08, 1.00 },
    rowEven     = { 0.27, 0.21, 0.14, 0.74 },
    rowOdd      = { 0.21, 0.16, 0.11, 0.62 },
    rowHover    = { 0.36, 0.27, 0.17, 0.88 },
    border      = { 0.46, 0.34, 0.20, 1.00 },
    rowBorder   = { 0.38, 0.28, 0.17, 0.75 },
    accent      = { 0.90, 0.70, 0.22, 1.00 },
    redBtn      = { 0.54, 0.10, 0.10, 0.95 },
    redBtnHover = { 0.72, 0.15, 0.15, 1.00 },
    greenBtn    = { 0.13, 0.40, 0.18, 0.95 },
    greenBtnHover = { 0.18, 0.54, 0.25, 1.00 },
    btnBg       = { 0.24, 0.18, 0.12, 0.95 },
    btnHover    = { 0.36, 0.27, 0.17, 1.00 },
    muted       = { 0.78, 0.70, 0.56, 1.00 },
}

function FNPA:ApplyBackdrop(f, bgColor, borderColor)
    if not f or not f.SetBackdrop then return end
    f:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        tile = false,
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    local bg = bgColor or self.THEME.bg
    local bd = borderColor or self.THEME.border
    f:SetBackdropColor(bg[1], bg[2], bg[3], bg[4] or 1)
    f:SetBackdropBorderColor(bd[1], bd[2], bd[3], bd[4] or 1)
end

function FNPA:StyleWindow(frame, titleText, iconTexture)
    local THEME = self.THEME
    self:ApplyBackdrop(frame, THEME.bg, THEME.border)

    frame.header = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    frame.header:SetHeight(34)
    frame.header:SetPoint("TOPLEFT", 1, -1)
    frame.header:SetPoint("TOPRIGHT", -1, -1)
    self:ApplyBackdrop(frame.header, THEME.headerBg, THEME.border)

    frame.headerIcon = frame.header:CreateTexture(nil, "ARTWORK")
    frame.headerIcon:SetSize(18, 18)
    frame.headerIcon:SetPoint("LEFT", 12, 0)
    frame.headerIcon:SetTexture(iconTexture or "Interface\\Icons\\INV_Misc_QuestionMark")
    frame.headerIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    frame.title = frame.header:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    frame.title:SetPoint("LEFT", frame.headerIcon, "RIGHT", 8, 0)
    frame.title:SetText(titleText or "Forever NPC Assistant")
    frame.title:SetTextColor(0.98, 0.86, 0.52)

    frame.closeBtn = CreateFrame("Button", nil, frame.header, "BackdropTemplate")
    frame.closeBtn:SetSize(22, 22)
    frame.closeBtn:SetPoint("RIGHT", -8, 0)
    self:ApplyBackdrop(frame.closeBtn, THEME.redBtn, THEME.border)
    frame.closeBtn.text = frame.closeBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.closeBtn.text:SetPoint("CENTER", 0, 1)
    frame.closeBtn.text:SetText("×")
    frame.closeBtn.text:SetTextColor(1, 0.92, 0.75)
    frame.closeBtn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(THEME.redBtnHover[1], THEME.redBtnHover[2], THEME.redBtnHover[3], 1)
        self.text:SetTextColor(1, 1, 1)
    end)
    frame.closeBtn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(THEME.redBtn[1], THEME.redBtn[2], THEME.redBtn[3], THEME.redBtn[4])
        self.text:SetTextColor(1, 0.92, 0.75)
    end)
    frame.closeBtn:SetScript("OnClick", function() frame:Hide() end)

    local frameName = frame.GetName and frame:GetName()
    if frameName and UISpecialFrames then
        tinsert(UISpecialFrames, frameName)
    end
end

function FNPA:CreateStyledButton(parent, name, width, height, text, style)
    local THEME = self.THEME
    local baseBg = THEME.btnBg
    local hoverBg = THEME.btnHover
    if style == true or style == "danger" then
        baseBg = THEME.redBtn
        hoverBg = THEME.redBtnHover
    elseif style == "success" then
        baseBg = THEME.greenBtn
        hoverBg = THEME.greenBtnHover
    end

    local btn = CreateFrame("Button", name, parent, "BackdropTemplate")
    btn:SetSize(width, height)
    self:ApplyBackdrop(btn, baseBg, THEME.border)

    btn.label = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    btn.label:SetPoint("CENTER", 0, 0)
    btn.label:SetText(text)
    btn.label:SetTextColor(1, 0.92, 0.75)

    btn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(hoverBg[1], hoverBg[2], hoverBg[3], 1)
        self.label:SetTextColor(1, 1, 1)
    end)
    btn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(baseBg[1], baseBg[2], baseBg[3], baseBg[4] or 1)
        self.label:SetTextColor(1, 0.92, 0.75)
    end)
    return btn
end

-- Silent debug logger (enabled via options or /npcassist debug)
function FNPA:DebugLog(msg)
    if self.settings and self.settings.debugUI then
        DEFAULT_CHAT_FRAME:AddMessage("|cFF00FF00[FNPA Debug]|r " .. tostring(msg))
    end
end

-- Legacy alias used by submodules
FNPA.debug = function(msg)
    FNPA:DebugLog(msg)
end

-- Centralized Event Frame
local eventFrame = CreateFrame("Frame", "ForeverNPCAssistantEventFrame")
eventFrame:SetScript("OnEvent", function(self, event, ...)
    if FNPA.Events and FNPA.Events[event] then
        FNPA.Events[event](FNPA, ...)
    end
end)

function FNPA:RegisterEventSafe(event)
    pcall(function()
        eventFrame:RegisterEvent(event)
    end)
end

FNPA:RegisterEventSafe("ADDON_LOADED")
FNPA:RegisterEventSafe("PLAYER_LOGIN")
FNPA:RegisterEventSafe("GOSSIP_SHOW")
FNPA:RegisterEventSafe("QUEST_GREETING")
FNPA:RegisterEventSafe("QUEST_DETAIL")
FNPA:RegisterEventSafe("QUEST_PROGRESS")
FNPA:RegisterEventSafe("QUEST_COMPLETE")
FNPA:RegisterEventSafe("QUEST_ACCEPT_CONFIRM")
FNPA:RegisterEventSafe("QUEST_ACCEPTED")
FNPA:RegisterEventSafe("QUEST_TURNED_IN")
FNPA:RegisterEventSafe("GET_ITEM_INFO_RECEIVED")
FNPA:RegisterEventSafe("BAG_UPDATE_DELAYED")
FNPA:RegisterEventSafe("PLAYER_REGEN_ENABLED")

-- Safe UI Panel Debug Hooks (only hooks ShowUIPanel/HideUIPanel once when requested)
local debugHooksInstalled = false
function FNPA:SetupDebugHooks()
    if debugHooksInstalled then return end
    if not self.settings or not self.settings.debugUI then return end
    debugHooksInstalled = true

    if hooksecurefunc then
        hooksecurefunc("ShowUIPanel", function(frame)
            if not FNPA.settings or not FNPA.settings.debugUI then return end
            local name = frame and frame.GetName and frame:GetName() or "<unnamed>"
            DEFAULT_CHAT_FRAME:AddMessage("|cFFFFD100[FNPA Debug] ShowUIPanel:|r " .. tostring(name))
        end)
        hooksecurefunc("HideUIPanel", function(frame)
            if not FNPA.settings or not FNPA.settings.debugUI then return end
            local name = frame and frame.GetName and frame:GetName() or "<unnamed>"
            DEFAULT_CHAT_FRAME:AddMessage("|cFFFFD100[FNPA Debug] HideUIPanel:|r " .. tostring(name))
        end)
    end
end
