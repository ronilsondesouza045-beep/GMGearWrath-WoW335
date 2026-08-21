-- GM Gear Wrath V9 - Interface nativa compacta para WoW 3.3.5a
-- O painel Interface > AddOns do cliente 3.3.5 possui aproximadamente 413x428 UI units.
-- Toda a logica sensivel continua em Core.lua; este arquivo cuida somente da apresentacao.

local API = GMGearWrathNativeAPI
if not API or not InterfaceOptions_AddCategory then return end

local UI_VERSION = "9.0.0"
local ROOT_NAME = "GM Gear Wrath"
local PAGE_GEAR = "Equipamentos"
local PAGE_HISTORY = "Historico"
local PAGE_CONFIG = "Configuracoes"
local PAGE_CONTACT = "Contatos do Criador"

-- Medidas seguras dentro de InterfaceOptionsFramePanelContainer (413x428 no FrameXML 3.3.5).
local PANEL_W = 413
local PANEL_H = 428
local MARGIN = 12
local INNER_W = PANEL_W - (MARGIN * 2) -- 389

local rootPanel, gearPanel, historyPanel, configPanel, contactPanel
local rootStatus, rootTarget, rootHistory
local gearTarget, gearProtection, gearValidation, gearProgress, gearSkip
local classDrop, specDrop, gearScrollChild
local gearRows, gearTabs = {}, {}
local historySummary, historyStatus, historyPageText
local historyRows = {}
local historyPage = 1
local HISTORY_PAGE_SIZE = 5
local configSkip, configStatus
local lastGearSignature, lastHistorySignature

local function SafeText(v)
    if v==nil or v=="" then return "-" end
    return tostring(v)
end

local function HideLegacyWindows()
    -- Evita a UI antiga ficar por tras/por cima do painel nativo.
    local oldMain = _G and _G["GMGearWrathFrame"] or nil
    local oldHistory = _G and _G["GMGearWrathHistoryFrame"] or nil
    if oldMain and oldMain.Hide then oldMain:Hide() end
    if oldHistory and oldHistory.Hide then oldHistory:Hide() end
end

local function PreparePanel(panel)
    if not panel then return end
    -- O proprio InterfaceOptionsFrame vai reancorar o painel ao container.
    -- O tamanho abaixo serve como referencia para todos os filhos e evita overflow.
    panel:SetWidth(PANEL_W)
    panel:SetHeight(PANEL_H)
end

local function AddHeader(panel, title, subtitle)
    local t=panel:CreateFontString(nil,"ARTWORK","GameFontNormalLarge")
    t:SetPoint("TOPLEFT",MARGIN,-12)
    t:SetWidth(INNER_W)
    t:SetJustifyH("LEFT")
    t:SetText(title)

    local s=panel:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
    s:SetPoint("TOPLEFT",MARGIN,-36)
    s:SetWidth(INNER_W)
    s:SetHeight(22)
    s:SetJustifyH("LEFT")
    s:SetJustifyV("TOP")
    s:SetText(subtitle or "")

    local line=panel:CreateTexture(nil,"ARTWORK")
    line:SetTexture(1,0.82,0,0.32)
    line:SetHeight(1)
    line:SetPoint("TOPLEFT",MARGIN,-61)
    line:SetPoint("TOPRIGHT",-MARGIN,-61)
    return t,s
end

local function MakeButton(parent,text,w,h,x,y)
    local b=CreateFrame("Button",nil,parent,"UIPanelButtonTemplate")
    b:SetWidth(w)
    b:SetHeight(h)
    b:SetPoint("TOPLEFT",x,y)
    b:SetText(text)
    return b
end

local function MakeInfoBox(parent,x,y,w,h)
    local f=CreateFrame("Frame",nil,parent)
    f:SetPoint("TOPLEFT",x,y)
    f:SetWidth(w)
    f:SetHeight(h)
    f:SetBackdrop({
        bgFile="Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
        tile=true,tileSize=16,edgeSize=10,
        insets={left=3,right=3,top=3,bottom=3}
    })
    f:SetBackdropColor(0.02,0.02,0.035,0.55)
    f:SetBackdropBorderColor(0.50,0.42,0.18,0.75)
    return f
end

local function SetButtonEnabled(button,enabled)
    if not button then return end
    if enabled then button:Enable() else button:Disable() end
end

local function GetStatusLabel(status)
    if status=="EQUIPPED" then return "|cff63ff63EQUIPADO|r"
    elseif status=="HISTORY" then return "|cff55c8ffJA ENVIADO|r"
    elseif status=="FULL_LOCK" then return "|cffff8c69KIT JA DADO|r"
    else return "|cffffffffENVIAR|r" end
end

local function GetGroupColor(group)
    if group=="SET" then return "|cffffd100"
    elseif group=="EXTRA" then return "|cff55c8ff"
    elseif group=="WEAPON" then return "|cffa98cff"
    else return "|cff6dff9a" end
end

local function RefreshRoot()
    if not rootPanel then return end
    HideLegacyWindows()
    local s=API.GetState()
    if rootStatus then
        if s.dataHealthy then
            rootStatus:SetText("|cff63ff63BANCO VALIDADO|r   UI V"..UI_VERSION.."   Core V"..SafeText(API.version))
        else
            rootStatus:SetText("|cffff6060BANCO COM ERRO - ENVIOS BLOQUEADOS|r")
        end
    end
    if rootTarget then
        if s.target then
            rootTarget:SetText("Alvo: |cffffd100"..SafeText(s.target).."|r  "..SafeText(s.targetClass).."  Nv."..SafeText(s.level).."  "..SafeText(s.faction))
        else
            rootTarget:SetText("Alvo: |cffff8c69nenhum jogador selecionado|r")
        end
    end
    if rootHistory then
        rootHistory:SetText("Historico: |cffffd100"..SafeText(s.historyTotal).."|r registro(s)   "..SafeText(s.historyCharacters).." personagem(ns)")
    end
end

local function RefreshDropDowns()
    if not classDrop or not specDrop then return end
    local s=API.GetState()
    UIDropDownMenu_SetText(classDrop,s.className or "Escolha a classe")
    UIDropDownMenu_SetText(specDrop,s.specName or "Escolha a spec")
    if s.classIndex then
        if UIDropDownMenu_EnableDropDown then UIDropDownMenu_EnableDropDown(specDrop) end
    else
        if UIDropDownMenu_DisableDropDown then UIDropDownMenu_DisableDropDown(specDrop) end
    end
end

local function EnsureGearRows(n)
    for i=#gearRows+1,n do
        local row=CreateFrame("Frame",nil,gearScrollChild)
        row:SetWidth(348)
        row:SetHeight(31)
        if i==1 then
            row:SetPoint("TOPLEFT",0,0)
        else
            row:SetPoint("TOPLEFT",gearRows[i-1],"BOTTOMLEFT",0,-2)
        end

        local bg=row:CreateTexture(nil,"BACKGROUND")
        bg:SetAllPoints(row)
        bg:SetTexture(0.08,0.08,0.10)
        bg:SetAlpha(0.42)

        local icon=row:CreateTexture(nil,"ARTWORK")
        icon:SetWidth(25)
        icon:SetHeight(25)
        icon:SetPoint("LEFT",3,0)
        icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
        row.icon=icon

        local text=row:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
        text:SetPoint("LEFT",32,0)
        text:SetWidth(232)
        text:SetHeight(29)
        text:SetJustifyH("LEFT")
        text:SetJustifyV("MIDDLE")
        row.text=text

        local status=row:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
        status:SetPoint("RIGHT",-4,0)
        status:SetWidth(78)
        status:SetJustifyH("RIGHT")
        row.status=status

        row:EnableMouse(true)
        row:SetScript("OnEnter",function(self)
            if self.itemID then
                GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
                GameTooltip:SetHyperlink(API.GetItemTooltipLink(self.itemID))
                GameTooltip:Show()
            end
        end)
        row:SetScript("OnLeave",function() GameTooltip:Hide() end)
        gearRows[i]=row
    end
end

local function RefreshGear(force)
    if not gearPanel then return end
    HideLegacyWindows()
    local s=API.GetState()
    local signature=table.concat({
        SafeText(s.target),SafeText(s.guid),SafeText(s.level),SafeText(s.classIndex),SafeText(s.specIndex),
        SafeText(s.view),SafeText(s.validated),SafeText(s.sending),SafeText(s.undoing),SafeText(s.skipEquipped),
        SafeText(s.progressText),SafeText(s.validationText)
    },"|")
    if not force and signature==lastGearSignature then return end
    lastGearSignature=signature

    if gearTarget then
        if s.target then
            local levelColor=(tonumber(s.level)==80) and "|cff63ff63" or "|cffff8c69"
            gearTarget:SetText("|cffffd100"..SafeText(s.target).."|r   "..SafeText(s.targetClass).."   Nv."..levelColor..SafeText(s.level).."|r   "..SafeText(s.faction))
        else
            gearTarget:SetText("|cffff8c69Selecione um jogador como alvo.|r")
        end
    end
    if gearProtection then
        gearProtection:SetText("Protecao: GUID + historico + anti-duplicacao")
    end
    if gearSkip then gearSkip:SetChecked(s.skipEquipped and true or false) end
    if gearValidation then gearValidation:SetText(s.validationText or "Nao validado") end
    if gearProgress then gearProgress:SetText("Fila: "..SafeText(s.progressText)) end

    RefreshDropDowns()
    for _,t in ipairs(gearTabs) do
        SetButtonEnabled(t.button,t.key~=s.view and not s.sending)
    end

    local items=API.GetItems() or {}
    EnsureGearRows(math.max(1,#items))
    for i,row in ipairs(gearRows) do
        local item=items[i]
        if item then
            row.itemID=item.id
            row.icon:SetTexture(item.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
            local qty=""
            if item.qty and tonumber(item.qty)>1 then qty=" ("..SafeText(item.copy).."/"..SafeText(item.qty)..")" end
            row.text:SetText(GetGroupColor(item.group).."["..SafeText(item.group).."]|r |cffffffff"..SafeText(item.slot)..qty.."|r\n|cffb8b8b8"..SafeText(item.id).." - "..SafeText(item.name).."|r")
            row.status:SetText(GetStatusLabel(item.status))
            row:Show()
        else
            row.itemID=nil
            row:Hide()
        end
    end
    if gearScrollChild then gearScrollChild:SetHeight(math.max(1,#items)*33) end

    if gearPanel.validateButton then SetButtonEnabled(gearPanel.validateButton,not s.sending and not s.undoing and s.dataHealthy) end
    if gearPanel.sendButton then SetButtonEnabled(gearPanel.sendButton,s.canSend and s.dataHealthy) end
    if gearPanel.cancelButton then SetButtonEnabled(gearPanel.cancelButton,s.sending) end
end

local function HistoryStatusLabel(e)
    if e.undoStatus=="DESFAZER_ENVIADO_V5" then return "|cff63ff63DESFEITO|r"
    elseif e.undoStatus=="EM_ANDAMENTO_V5" then return "|cffffd100DESFAZENDO|r"
    elseif e.undoStatus=="AGUARDANDO_ALVO_V5" then return "|cffffb347AGUARDA ALVO|r"
    elseif e.undoStatus=="INTERROMPIDO_DESFAZER_V5" then return "|cffff8c69PAUSADO|r"
    elseif e.undoStatus=="V4_REFAZER_SELECIONANDO" then return "|cffff8c69CORRIGIR V4|r" end
    return ""
end

local function EnsureHistoryRows(n)
    for i=#historyRows+1,n do
        local row=CreateFrame("Frame",nil,historyPanel)
        row:SetWidth(INNER_W)
        row:SetHeight(47)
        if i==1 then
            row:SetPoint("TOPLEFT",MARGIN,-127)
        else
            row:SetPoint("TOPLEFT",historyRows[i-1],"BOTTOMLEFT",0,-3)
        end

        local bg=row:CreateTexture(nil,"BACKGROUND")
        bg:SetAllPoints(row)
        bg:SetTexture(0.08,0.08,0.10)
        bg:SetAlpha(0.42)

        local txt=row:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
        txt:SetPoint("LEFT",6,0)
        txt:SetWidth(287)
        txt:SetHeight(43)
        txt:SetJustifyH("LEFT")
        txt:SetJustifyV("MIDDLE")
        row.text=txt

        local undo=CreateFrame("Button",nil,row,"UIPanelButtonTemplate")
        undo:SetWidth(88)
        undo:SetHeight(24)
        undo:SetPoint("RIGHT",-4,0)
        row.undo=undo

        row:EnableMouse(true)
        row:SetScript("OnEnter",function(self)
            local e=self.entry
            if not e then return end
            GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
            GameTooltip:SetText("Envio #"..SafeText(e.id),1,0.82,0)
            GameTooltip:AddLine("Jogador: "..SafeText(e.target),1,1,1)
            GameTooltip:AddLine("Classe/Spec: "..SafeText(e.class).." / "..SafeText(e.spec),0.9,0.9,0.9)
            GameTooltip:AddLine("Data: "..SafeText(e.time),0.72,0.72,0.72)
            if type(e.items)=="table" then
                GameTooltip:AddLine("IDs registrados: "..#e.items,0.4,1,0.6)
                for n=1,math.min(10,#e.items) do
                    local it=e.items[n]
                    GameTooltip:AddLine(SafeText(it.name).." ["..SafeText(it.id).."]",0.88,0.88,0.88)
                end
                if #e.items>10 then GameTooltip:AddLine("+ "..(#e.items-10).." item(ns)",0.65,0.65,0.65) end
            end
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave",function() GameTooltip:Hide() end)
        historyRows[i]=row
    end
end

local function RefreshHistoryNative(force)
    if not historyPanel then return end
    HideLegacyWindows()
    local state=API.GetState()
    local entries,total,pages,current=API.GetHistory(historyPage,HISTORY_PAGE_SIZE)
    historyPage=current
    local sig=SafeText(total).."|"..SafeText(current).."|"..SafeText(state.target).."|"..SafeText(state.guid).."|"..SafeText(state.undoing).."|"..SafeText(state.historyStatus)
    if not force and sig==lastHistorySignature then return end
    lastHistorySignature=sig

    if historySummary then
        historySummary:SetText("Registros: |cffffd100"..SafeText(total).."|r   Personagens: "..SafeText(state.historyCharacters).."   Concluidos: "..SafeText(state.historyCompleted))
    end
    if historyStatus then
        local target=state.target and ("Alvo: |cffffd100"..SafeText(state.target).."|r") or "Alvo: |cffff8c69nenhum|r"
        historyStatus:SetText(target.."  - selecione o mesmo personagem para desfazer")
    end

    EnsureHistoryRows(HISTORY_PAGE_SIZE)
    for i,row in ipairs(historyRows) do
        local e=entries[i]
        if e then
            local color=(e.status=="CONCLUIDO") and "|cff63ff63" or ((e.status=="CANCELADO" or e.status=="INTERROMPIDO") and "|cffff8c69" or "|cffb8b8b8")
            local ids=(type(e.items)=="table") and #e.items or 0
            row.text:SetText(color..SafeText(e.status).."|r  |cffffd100"..SafeText(e.target).."|r\n|cffb8b8b8"..SafeText(e.class).."/"..SafeText(e.spec).."  IDs:"..ids.."  "..HistoryStatusLabel(e).."|r")
            row.entry=e
            local ok,label=API.CanUndoEntry(e)
            row.undo:SetText(label or "DESFAZER")
            SetButtonEnabled(row.undo,ok)
            if ok then
                local id=e.id
                row.undo:SetScript("OnClick",function()
                    API.StartUndo(id)
                    RefreshHistoryNative(true)
                    RefreshGear(true)
                end)
            else
                row.undo:SetScript("OnClick",nil)
            end
            row:Show()
        else
            row.entry=nil
            row:Hide()
        end
    end

    if historyPageText then historyPageText:SetText("Pagina "..SafeText(current).." / "..SafeText(pages)) end
    if historyPanel.prevButton then SetButtonEnabled(historyPanel.prevButton,current>1 and not state.undoing) end
    if historyPanel.nextButton then SetButtonEnabled(historyPanel.nextButton,current<pages and not state.undoing) end
end

local function RefreshConfig()
    if not configPanel then return end
    HideLegacyWindows()
    local s=API.GetState()
    if configSkip then configSkip:SetChecked(s.skipEquipped and true or false) end
    if configStatus then
        configStatus:SetText(
            "Anti-duplicacao por GUID: |cff63ff63ATIVO|r\n"..
            "Historico permanente: |cff63ff63ATIVO|r\n"..
            "Pular equipado: "..(s.skipEquipped and "|cff63ff63ATIVO|r" or "|cffff8c69DESATIVADO|r").."\n"..
            "Banco de itens: "..(s.dataHealthy and "|cff63ff63VALIDADO|r" or "|cffff6060COM ERRO|r")
        )
    end
end

local function RefreshAll()
    RefreshRoot()
    RefreshGear(true)
    RefreshHistoryNative(true)
    RefreshConfig()
end
GMGearWrathNative_Refresh=RefreshAll

-- PAINEL RAIZ -----------------------------------------------------------------
rootPanel=CreateFrame("Frame","GMGearWrathNativeRootPanel",UIParent)
rootPanel.name=ROOT_NAME
PreparePanel(rootPanel)
AddHeader(rootPanel,"GM Gear Wrath","Gerenciador Wrathful nivel 80 integrado ao painel nativo do WoW 3.3.5.")

local icon=rootPanel:CreateTexture(nil,"ARTWORK")
icon:SetTexture("Interface\\Icons\\INV_Shield_06")
icon:SetWidth(40)
icon:SetHeight(40)
icon:SetPoint("TOPRIGHT",-16,-12)

local rootBox=MakeInfoBox(rootPanel,MARGIN,-79,INNER_W,96)
rootStatus=rootBox:CreateFontString(nil,"OVERLAY","GameFontNormal")
rootStatus:SetPoint("TOPLEFT",10,-11)
rootStatus:SetWidth(INNER_W-20)
rootStatus:SetJustifyH("LEFT")
rootTarget=rootBox:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
rootTarget:SetPoint("TOPLEFT",10,-40)
rootTarget:SetWidth(INNER_W-20)
rootTarget:SetJustifyH("LEFT")
rootHistory=rootBox:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
rootHistory:SetPoint("TOPLEFT",10,-65)
rootHistory:SetWidth(INNER_W-20)
rootHistory:SetJustifyH("LEFT")

local rootHelp=rootPanel:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
rootHelp:SetPoint("TOPLEFT",MARGIN,-195)
rootHelp:SetWidth(INNER_W)
rootHelp:SetHeight(102)
rootHelp:SetJustifyH("LEFT")
rootHelp:SetJustifyV("TOP")
rootHelp:SetText(
    "|cffffd100Equipamentos|r  Classe/spec, itens, validacao e envio.\n"..
    "|cffffd100Historico|r  Todos os envios permanentes e Desfazer.\n"..
    "|cffffd100Configuracoes|r  Preferencias locais do addon.\n\n"..
    "A janela antiga fica escondida enquanto a interface nativa estiver aberta."
)

local rootGear=MakeButton(rootPanel,"Abrir Equipamentos",174,26,MARGIN,-319)
rootGear:SetScript("OnClick",function() GMGearWrathNative_Open("gear") end)
local rootHist=MakeButton(rootPanel,"Abrir Historico",174,26,227,-319)
rootHist:SetScript("OnClick",function() GMGearWrathNative_Open("history") end)
rootPanel:SetScript("OnShow",function() HideLegacyWindows(); RefreshRoot() end)
InterfaceOptions_AddCategory(rootPanel)

-- EQUIPAMENTOS ----------------------------------------------------------------
gearPanel=CreateFrame("Frame","GMGearWrathNativeGearPanel",UIParent)
gearPanel.name=PAGE_GEAR
gearPanel.parent=ROOT_NAME
PreparePanel(gearPanel)
AddHeader(gearPanel,"GM Gear Wrath - Equipamentos","Selecione alvo, classe e especializacao. Valide antes de enviar.")

local targetBox=MakeInfoBox(gearPanel,MARGIN,-72,INNER_W,48)
gearTarget=targetBox:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
gearTarget:SetPoint("TOPLEFT",9,-8)
gearTarget:SetWidth(265)
gearTarget:SetJustifyH("LEFT")
gearProtection=targetBox:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
gearProtection:SetPoint("TOPLEFT",9,-27)
gearProtection:SetWidth(265)
gearProtection:SetJustifyH("LEFT")
local detect=CreateFrame("Button",nil,targetBox,"UIPanelButtonTemplate")
detect:SetWidth(104)
detect:SetHeight(24)
detect:SetPoint("RIGHT",-7,0)
detect:SetText("Detectar classe")
detect:SetScript("OnClick",function() API.DetectClass(); RefreshGear(true) end)

local classLabel=gearPanel:CreateFontString(nil,"ARTWORK","GameFontNormalSmall")
classLabel:SetPoint("TOPLEFT",MARGIN,-128)
classLabel:SetText("CLASSE")
classDrop=CreateFrame("Frame","GMGearWrathNativeClassDropDown",gearPanel,"UIDropDownMenuTemplate")
classDrop:SetPoint("TOPLEFT",-4,-136)
UIDropDownMenu_SetWidth(classDrop,158)
UIDropDownMenu_Initialize(classDrop,function()
    local classes=API.GetClasses()
    local state=API.GetState()
    for i,c in ipairs(classes) do
        local idx=i
        local info=UIDropDownMenu_CreateInfo()
        info.text=c.name
        info.value=idx
        info.checked=(state.classIndex==idx)
        info.func=function() API.SelectClass(idx); RefreshGear(true) end
        UIDropDownMenu_AddButton(info)
    end
end)

local specLabel=gearPanel:CreateFontString(nil,"ARTWORK","GameFontNormalSmall")
specLabel:SetPoint("TOPLEFT",205,-128)
specLabel:SetText("ESPECIALIZACAO")
specDrop=CreateFrame("Frame","GMGearWrathNativeSpecDropDown",gearPanel,"UIDropDownMenuTemplate")
specDrop:SetPoint("TOPLEFT",188,-136)
UIDropDownMenu_SetWidth(specDrop,158)
UIDropDownMenu_Initialize(specDrop,function()
    local classes=API.GetClasses()
    local state=API.GetState()
    local c=state.classIndex and classes[state.classIndex] or nil
    if not c then return end
    for i,spec in ipairs(c.specs or {}) do
        local idx=i
        local info=UIDropDownMenu_CreateInfo()
        info.text=spec.name
        info.value=idx
        info.checked=(state.specIndex==idx)
        info.func=function() API.SelectSpec(idx); RefreshGear(true) end
        UIDropDownMenu_AddButton(info)
    end
end)

gearSkip=CreateFrame("CheckButton","GMGearWrathNativeGearSkip",gearPanel,"UICheckButtonTemplate")
gearSkip:SetWidth(20)
gearSkip:SetHeight(20)
gearSkip:SetPoint("TOPLEFT",MARGIN,-177)
local skipLabel=gearPanel:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
skipLabel:SetPoint("LEFT",gearSkip,"RIGHT",2,0)
skipLabel:SetText("Pular itens ja equipados no alvo")
gearSkip:SetScript("OnClick",function(self)
    if not API.SetSkipEquipped(self:GetChecked() and true or false) then
        self:SetChecked(API.GetState().skipEquipped)
    end
    RefreshGear(true)
    RefreshConfig()
end)

local viewDefs={{"ALL","Completo"},{"SET","Set 5"},{"EXTRA","Extras"},{"WEAPON","Armas"},{"SUPPORT","Gemas"}}
local tabWidths={73,70,70,70,86}
local tabX=MARGIN
for i,v in ipairs(viewDefs) do
    local b=MakeButton(gearPanel,v[2],tabWidths[i],22,tabX,-202)
    local key=v[1]
    b:SetScript("OnClick",function() API.SetView(key); RefreshGear(true) end)
    gearTabs[#gearTabs+1]={button=b,key=key}
    tabX=tabX+tabWidths[i]+4
end

local listBox=MakeInfoBox(gearPanel,MARGIN,-231,INNER_W,111)
local scroll=CreateFrame("ScrollFrame","GMGearWrathNativeItemScroll",listBox,"UIPanelScrollFrameTemplate")
scroll:SetPoint("TOPLEFT",7,-7)
scroll:SetPoint("BOTTOMRIGHT",-27,7)
gearScrollChild=CreateFrame("Frame",nil,scroll)
gearScrollChild:SetWidth(348)
gearScrollChild:SetHeight(1)
scroll:SetScrollChild(gearScrollChild)

gearValidation=gearPanel:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
gearValidation:SetPoint("TOPLEFT",MARGIN,-350)
gearValidation:SetWidth(INNER_W)
gearValidation:SetHeight(18)
gearValidation:SetJustifyH("LEFT")
gearValidation:SetText("NAO VALIDADO")

gearProgress=gearPanel:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
gearProgress:SetPoint("TOPLEFT",MARGIN,-369)
gearProgress:SetWidth(INNER_W)
gearProgress:SetHeight(16)
gearProgress:SetJustifyH("LEFT")
gearProgress:SetText("Fila: Pronto")

gearPanel.cancelButton=MakeButton(gearPanel,"Cancelar",91,24,107,-395)
gearPanel.cancelButton:SetScript("OnClick",function() API.Cancel(); RefreshGear(true) end)
gearPanel.validateButton=MakeButton(gearPanel,"VALIDAR",91,24,204,-395)
gearPanel.validateButton:SetScript("OnClick",function() API.Validate(); RefreshGear(true) end)
gearPanel.sendButton=MakeButton(gearPanel,"ENVIAR",91,24,301,-395)
gearPanel.sendButton:SetScript("OnClick",function() API.Send(); RefreshGear(true); RefreshHistoryNative(true) end)

gearPanel:SetScript("OnShow",function() HideLegacyWindows(); RefreshGear(true) end)
gearPanel:SetScript("OnUpdate",function(self,dt)
    local e=(rawget(self,"_elapsed") or 0)+dt
    rawset(self,"_elapsed",e)
    if e>=0.25 then
        rawset(self,"_elapsed",0)
        RefreshGear(false)
    end
end)
InterfaceOptions_AddCategory(gearPanel)

-- HISTORICO -------------------------------------------------------------------
historyPanel=CreateFrame("Frame","GMGearWrathNativeHistoryPanel",UIParent)
historyPanel.name=PAGE_HISTORY
historyPanel.parent=ROOT_NAME
PreparePanel(historyPanel)
AddHeader(historyPanel,"GM Gear Wrath - Historico","Registro permanente. Nenhum botao de limpeza e criado.")

historySummary=historyPanel:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
historySummary:SetPoint("TOPLEFT",MARGIN,-76)
historySummary:SetWidth(INNER_W)
historySummary:SetHeight(17)
historySummary:SetJustifyH("LEFT")

historyStatus=historyPanel:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
historyStatus:SetPoint("TOPLEFT",MARGIN,-99)
historyStatus:SetWidth(INNER_W)
historyStatus:SetHeight(20)
historyStatus:SetJustifyH("LEFT")

EnsureHistoryRows(HISTORY_PAGE_SIZE)
historyPanel.prevButton=MakeButton(historyPanel,"< Anterior",92,23,MARGIN,-394)
historyPanel.prevButton:SetScript("OnClick",function()
    historyPage=math.max(1,historyPage-1)
    RefreshHistoryNative(true)
end)
historyPageText=historyPanel:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
historyPageText:SetPoint("TOP",historyPanel,"TOP",0,-400)
historyPageText:SetText("Pagina 1 / 1")
historyPanel.nextButton=MakeButton(historyPanel,"Proxima >",92,23,309,-394)
historyPanel.nextButton:SetScript("OnClick",function()
    historyPage=historyPage+1
    RefreshHistoryNative(true)
end)
historyPanel:SetScript("OnShow",function() HideLegacyWindows(); RefreshHistoryNative(true) end)
historyPanel:SetScript("OnUpdate",function(self,dt)
    local e=(rawget(self,"_elapsed") or 0)+dt
    rawset(self,"_elapsed",e)
    if e>=0.35 then
        rawset(self,"_elapsed",0)
        RefreshHistoryNative(false)
    end
end)
InterfaceOptions_AddCategory(historyPanel)

-- CONFIGURACOES ---------------------------------------------------------------
configPanel=CreateFrame("Frame","GMGearWrathNativeConfigPanel",UIParent)
configPanel.name=PAGE_CONFIG
configPanel.parent=ROOT_NAME
PreparePanel(configPanel)
AddHeader(configPanel,"GM Gear Wrath - Configuracoes","Preferencias locais. IDs e historico nao sao alterados aqui.")

configSkip=CreateFrame("CheckButton","GMGearWrathNativeConfigSkip",configPanel,"UICheckButtonTemplate")
configSkip:SetWidth(22)
configSkip:SetHeight(22)
configSkip:SetPoint("TOPLEFT",MARGIN,-82)
local configSkipLabel=configPanel:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
configSkipLabel:SetPoint("LEFT",configSkip,"RIGHT",3,0)
configSkipLabel:SetText("Pular itens que ja estao EQUIPADOS no alvo")
configSkip:SetScript("OnClick",function(self)
    if not API.SetSkipEquipped(self:GetChecked() and true or false) then
        self:SetChecked(API.GetState().skipEquipped)
    end
    RefreshConfig()
    RefreshGear(true)
end)

local cfgBox=MakeInfoBox(configPanel,MARGIN,-125,INNER_W,102)
configStatus=cfgBox:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
configStatus:SetPoint("TOPLEFT",11,-11)
configStatus:SetWidth(INNER_W-22)
configStatus:SetHeight(80)
configStatus:SetJustifyH("LEFT")
configStatus:SetJustifyV("TOP")

local cfgInfo=configPanel:CreateFontString(nil,"ARTWORK","GameFontHighlightSmall")
cfgInfo:SetPoint("TOPLEFT",MARGIN,-247)
cfgInfo:SetWidth(INNER_W)
cfgInfo:SetHeight(126)
cfgInfo:SetJustifyH("LEFT")
cfgInfo:SetJustifyV("TOP")
cfgInfo:SetText(
    "|cffffd100Seguranca|r\n"..
    "- O mesmo GUID nao recebe novamente IDs ja registrados.\n"..
    "- Outro personagem possui outro GUID e pode receber normalmente.\n"..
    "- Desfazer exige o mesmo personagem selecionado.\n"..
    "- Defaults altera somente preferencias; nunca apaga historico."
)
configPanel.default=function()
    API.SetSkipEquipped(true)
    RefreshConfig()
    RefreshGear(true)
end
configPanel.refresh=RefreshConfig
configPanel:SetScript("OnShow",function() HideLegacyWindows(); RefreshConfig() end)
InterfaceOptions_AddCategory(configPanel)

-- CONTATOS DO CRIADOR ----------------------------------------------------------
contactPanel=CreateFrame("Frame","GMGearWrathNativeContactPanel",UIParent)
contactPanel.name=PAGE_CONTACT
contactPanel.parent=ROOT_NAME
PreparePanel(contactPanel)
AddHeader(contactPanel,"GM Gear Wrath - Contatos do Criador","Informacoes oficiais do criador e contato do addon.")

local contactBox=MakeInfoBox(contactPanel,MARGIN,-82,INNER_W,150)
local contactTitle=contactBox:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
contactTitle:SetPoint("TOPLEFT",14,-16)
contactTitle:SetWidth(INNER_W-28)
contactTitle:SetJustifyH("LEFT")
contactTitle:SetText("|cffffd100GM Gear Wrath|r")

local contactText=contactBox:CreateFontString(nil,"OVERLAY","GameFontHighlight")
contactText:SetPoint("TOPLEFT",14,-50)
contactText:SetWidth(INNER_W-28)
contactText:SetHeight(84)
contactText:SetJustifyH("LEFT")
contactText:SetJustifyV("TOP")
contactText:SetText(
    "Criador: |cffffd100@GMderken|r\n"..
    "Facebook: |cff55c8ff@ronisouza|r\n"..
    "WhatsApp: |cff63ff6321989024806|r"
)

contactPanel:SetScript("OnShow",function() HideLegacyWindows() end)
InterfaceOptions_AddCategory(contactPanel)

function GMGearWrathNative_Open(which)
    HideLegacyWindows()
    local panel=gearPanel
    if which=="history" then panel=historyPanel
    elseif which=="config" then panel=configPanel
    elseif which=="contact" then panel=contactPanel
    elseif which=="root" then panel=rootPanel end
    if InterfaceOptionsFrame_OpenToCategory then
        -- Duas chamadas sao usadas no 3.3.5 para garantir expansao/seleção da subcategoria.
        InterfaceOptionsFrame_OpenToCategory(panel)
        InterfaceOptionsFrame_OpenToCategory(panel)
    end
end

RefreshAll()
