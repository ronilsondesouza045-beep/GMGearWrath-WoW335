local ADDON_FOLDER = "GMGearWrath"
local ADDON_LABEL = "GM Gear Wrath"
local VERSION = "7.0.0"

local selectedClassIndex, selectedSpecIndex, selectedSpec = nil, nil, nil
local currentView = "ALL"
local validation = nil
local dataHealthy = false
local dataErrors = {}

local queue, queueIndex, elapsed = {}, 1, 0
local sending = false
local lockedTargetName, lockedTargetGUID, lockedTargetClass = nil, nil, nil
local sentCount, queueTotal = 0, 0
local activeHistory = nil

local undoQueue, undoIndex, undoElapsed = {}, 1, 0
local undoing = false
local activeUndoEntry = nil

local frame, sendBtn, validateBtn, cancelBtn, skipCheck
local targetText, protectionText, validationText, selectedText
local progressBar, progressText, targetIcon
local content, historyFrame, historyContent
local historyStatusText
local historyPage=1
local HISTORY_PAGE_SIZE=50
local itemRows, historyRows = {}, {}
local classButtons, specButtons, tabs = {}, {}, {}

-- Integracao nativa com Interface -> AddOns (WoW 3.3.5a).
local optionsPanel, optionsSettingsPanel, optionsHistoryPanel
local nativeSkipCheck, nativeRootStatus, nativeRootTarget, nativeRootHistory
local nativeHistorySummary, nativeSettingsStatus
local optionsRegistered=false

local CLASS_ICON_TCOORDS_V3 = {
    WARRIOR={0,0.25,0,0.25}, MAGE={0.25,0.49609375,0,0.25}, ROGUE={0.49609375,0.7421875,0,0.25}, DRUID={0.7421875,0.98828125,0,0.25},
    HUNTER={0,0.25,0.25,0.5}, SHAMAN={0.25,0.49609375,0.25,0.5}, PRIEST={0.49609375,0.7421875,0.25,0.5}, WARLOCK={0.7421875,0.98828125,0.25,0.5},
    PALADIN={0,0.25,0.5,0.75}, DEATHKNIGHT={0.25,0.49609375,0.5,0.75},
}
local CLASS_ICON_TEXTURE = "Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes"

local VIEW_LABELS = {
    ALL="Kit completo", SET="Set 5", EXTRA="Extras", WEAPON="Armas", SUPPORT="Gemas/Encantos"
}

local function Msg(text)
    if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("|cff00d5ff[GMGear]|r " .. tostring(text)) end
end

local function TrimText(s, maxLen)
    s=tostring(s or "")
    if string.len(s)<=maxLen then return s end
    return string.sub(s,1,maxLen-3).."..."
end

local function GetTargetInfo()
    if not UnitExists("target") or not UnitIsPlayer("target") then return nil,nil,nil,nil,nil end
    local name=UnitName("target")
    local _,classToken=UnitClass("target")
    local level=UnitLevel("target")
    local faction=UnitFactionGroup("target")
    local guid=UnitGUID and UnitGUID("target") or name
    return name,classToken,level,faction,guid
end

local function CopyItems(src,dst,group)
    if not src then return end
    for _,item in ipairs(src) do
        local qty=tonumber(item.qty) or 1
        if qty<1 then qty=1 end
        for n=1,qty do
            table.insert(dst,{id=item.id,name=item.name,slot=item.slot,group=group,copy=n,qty=qty})
        end
    end
end

local function BuildItems(spec,faction,view)
    local result={}
    if not spec then return result end
    if view=="SUPPORT" then
        local support=GMGW.SupportProfiles and GMGW.SupportProfiles[spec.support]
        CopyItems(support and support.items,result,"SUPPORT")
        return result
    end
    local setData=GMGW.Sets and GMGW.Sets[spec.set]
    local accData=GMGW.AccessoryProfiles and GMGW.AccessoryProfiles[spec.accessories]
    local weaponData=GMGW.WeaponProfiles and GMGW.WeaponProfiles[spec.weapons]
    if view=="ALL" or view=="SET" then CopyItems(setData and setData.items,result,"SET") end
    if view=="ALL" or view=="EXTRA" then
        CopyItems(accData and accData.items,result,"EXTRA")
        local trinket=GMGW.FactionTrinkets and GMGW.FactionTrinkets[faction]
        if trinket then CopyItems({trinket},result,"EXTRA") end
    end
    if view=="ALL" or view=="WEAPON" then CopyItems(weaponData and weaponData.items,result,"WEAPON") end
    return result
end

local function ExtractItemID(link)
    if not link then return nil end
    return tonumber(string.match(link,"item:(%d+)"))
end

local function GetEquippedCounts()
    local counts={}
    local found=0
    if not UnitExists("target") or not UnitIsPlayer("target") then return counts,found end
    for slot=1,19 do
        local link=GetInventoryItemLink("target",slot)
        local id=ExtractItemID(link)
        if id then counts[id]=(counts[id] or 0)+1; found=found+1 end
    end
    return counts,found
end

local function SameCharacter(e,name,guid)
    if not e or not name then return false end
    -- GUID e a identidade permanente usada para o anti-duplicacao. Isso permite
    -- que um personagem apagado e recriado com o mesmo nome seja tratado como NOVO.
    if guid then
        if not e.targetGUID then return false end
        return tostring(e.targetGUID)==tostring(guid)
    end
    if e.targetGUID then return false end
    return string.lower(tostring(e.target or ""))==string.lower(tostring(name or ""))
end

local function GetHistoryDeliveryState(name,guid)
    local counts={}
    local historyCount=0
    local fullKitComplete=false
    if type(GMGearWrathDB)~="table" or type(GMGearWrathDB.history)~="table" then return counts,historyCount,fullKitComplete end
    for _,e in ipairs(GMGearWrathDB.history) do
        if SameCharacter(e,name,guid) then
            historyCount=historyCount+1
            if e.view=="Kit completo" and e.status=="CONCLUIDO" and tonumber(e.total or 0)>0 and tonumber(e.sent or 0)>=tonumber(e.total or 0) then
                fullKitComplete=true
            end
            if type(e.items)=="table" then
                for _,it in ipairs(e.items) do
                    local id=tonumber(it.id)
                    if id and id>0 and id==math.floor(id) then counts[id]=(counts[id] or 0)+1 end
                end
            end
        end
    end
    return counts,historyCount,fullKitComplete
end

local function BuildSendPlan(items,skipEquipped,name,guid,view)
    local plan,statuses={},{}
    local equipped,found=GetEquippedCounts()
    local historical,historyCount,fullKitComplete=GetHistoryDeliveryState(name,guid)
    local historicalRemaining={}
    for id,count in pairs(historical) do historicalRemaining[id]=count end
    local historySkipped=0
    for i,item in ipairs(items) do
        local isGear=(item.group~="SUPPORT")
        if fullKitComplete and view~="SUPPORT" then
            statuses[i]="FULL_LOCK"
            historySkipped=historySkipped+1
        elseif (historicalRemaining[item.id] or 0)>0 then
            historicalRemaining[item.id]=historicalRemaining[item.id]-1
            statuses[i]="HISTORY"
            historySkipped=historySkipped+1
        elseif skipEquipped and isGear and (equipped[item.id] or 0)>0 then
            equipped[item.id]=equipped[item.id]-1
            statuses[i]="EQUIPPED"
        else
            table.insert(plan,item)
            statuses[i]="SEND"
        end
    end
    return plan,statuses,found,historyCount,fullKitComplete,historySkipped
end

local function PlanSignature(plan)
    local t={}
    for i,item in ipairs(plan) do t[i]=tostring(item.id) end
    return table.concat(t,",")
end

local function AddError(errors,text)
    table.insert(errors,tostring(text))
end

local function ValidateOneItem(item,where,errors)
    if type(item)~="table" then AddError(errors,where..": item nao e tabela"); return end
    local id=tonumber(item.id)
    local qty=tonumber(item.qty or 1)
    if not id or id<=0 or id~=math.floor(id) then AddError(errors,where..": ID invalido") end
    if type(item.name)~="string" or item.name=="" then AddError(errors,where..": nome vazio") end
    if type(item.slot)~="string" or item.slot=="" then AddError(errors,where..": slot vazio") end
    if not qty or qty<1 or qty~=math.floor(qty) or qty>50 then AddError(errors,where..": quantidade invalida") end
end

local function ValidateProfileTable(tbl,label,errors,exactCount,uniqueRequired)
    if type(tbl)~="table" then AddError(errors,label.." ausente"); return end
    for key,profile in pairs(tbl) do
        if type(profile)~="table" or type(profile.items)~="table" then
            AddError(errors,label.."."..tostring(key).." sem items")
        else
            if exactCount and #profile.items~=exactCount then AddError(errors,label.."."..tostring(key).." precisa ter "..exactCount.." entradas") end
            local seen={}
            for i,item in ipairs(profile.items) do
                ValidateOneItem(item,label.."."..tostring(key).."["..i.."]",errors)
                if uniqueRequired and item and item.id then
                    if seen[item.id] then AddError(errors,label.."."..tostring(key).." tem ID duplicado "..tostring(item.id)) end
                    seen[item.id]=true
                end
            end
        end
    end
end

local function ValidateDataTables()
    local errors={}
    if type(GMGW)~="table" then AddError(errors,"GMGW nao carregou"); return false,errors end
    ValidateProfileTable(GMGW.Sets,"Sets",errors,5,true)
    ValidateProfileTable(GMGW.AccessoryProfiles,"AccessoryProfiles",errors,6,true)
    ValidateProfileTable(GMGW.WeaponProfiles,"WeaponProfiles",errors,nil,false)
    ValidateProfileTable(GMGW.SupportProfiles,"SupportProfiles",errors,nil,true)

    if type(GMGW.Classes)~="table" or #GMGW.Classes~=10 then AddError(errors,"Classes: esperado 10 classes") end
    local classSeen={}
    for ci,classData in ipairs(GMGW.Classes or {}) do
        if type(classData.token)~="string" or classData.token=="" then AddError(errors,"Classe "..ci.." sem token") end
        if classSeen[classData.token] then AddError(errors,"Token de classe duplicado: "..tostring(classData.token)) end
        classSeen[classData.token]=true
        if type(classData.specs)~="table" or #classData.specs~=3 then AddError(errors,tostring(classData.name)..": esperado 3 specs") end
        for si,spec in ipairs(classData.specs or {}) do
            local where=tostring(classData.name).."/"..tostring(spec.name or si)
            local setData=GMGW.Sets and GMGW.Sets[spec.set]
            if not setData then AddError(errors,where..": set inexistente "..tostring(spec.set))
            elseif setData.class~=classData.token then AddError(errors,where..": set pertence a "..tostring(setData.class)..", nao "..tostring(classData.token)) end
            if not (GMGW.AccessoryProfiles and GMGW.AccessoryProfiles[spec.accessories]) then AddError(errors,where..": acessorios inexistentes") end
            if not (GMGW.WeaponProfiles and GMGW.WeaponProfiles[spec.weapons]) then AddError(errors,where..": armas inexistentes") end
            if not (GMGW.SupportProfiles and GMGW.SupportProfiles[spec.support]) then AddError(errors,where..": suporte inexistente") end
        end
    end
    if not (GMGW.FactionTrinkets and GMGW.FactionTrinkets.Alliance) then AddError(errors,"Medallion Alliance ausente") end
    if not (GMGW.FactionTrinkets and GMGW.FactionTrinkets.Horde) then AddError(errors,"Medallion Horde ausente") end
    if GMGW.FactionTrinkets then
        if GMGW.FactionTrinkets.Alliance then ValidateOneItem(GMGW.FactionTrinkets.Alliance,"FactionTrinkets.Alliance",errors) end
        if GMGW.FactionTrinkets.Horde then ValidateOneItem(GMGW.FactionTrinkets.Horde,"FactionTrinkets.Horde",errors) end
    end
    return #errors==0,errors
end

local function EnsureDB()
    if type(GMGearWrathDB)~="table" then GMGearWrathDB={} end
    if type(GMGearWrathDB.history)~="table" then GMGearWrathDB.history={} end
    if type(GMGearWrathDB.settings)~="table" then GMGearWrathDB.settings={} end
    if GMGearWrathDB.settings.skipEquipped==nil then GMGearWrathDB.settings.skipEquipped=true end
    local previousSchema=tonumber(GMGearWrathDB.schemaVersion) or 0
    local maxId=0
    for _,e in ipairs(GMGearWrathDB.history) do
        if type(e.id)=="number" and e.id>maxId then maxId=e.id end
    end
    if type(GMGearWrathDB.nextHistoryId)~="number" or GMGearWrathDB.nextHistoryId<=maxId then GMGearWrathDB.nextHistoryId=maxId+1 end

    -- V4 tentou desfazer usando .additem <nome> <ID> -1. Alguns repacks 3.3.5
    -- interpretam o nome como ItemID 0. Ao migrar, reabrimos esses registros para
    -- o modo seguro V5, que exige o MESMO personagem selecionado e usa .additem <ID> -1.
    if previousSchema<5 then
        for _,e in ipairs(GMGearWrathDB.history) do
            if tonumber(e.undoAttempts or 0)>0 and type(e.items)=="table" and #e.items>0 then
                e.undoStatus="V4_REFAZER_SELECIONANDO"
                e.undoRemoved=0
                e.undoCursor=0
                e.undoMigrationNote="Tentativa V4 por nome reaberta pela V5"
            end
        end
    end
    GMGearWrathDB.schemaVersion=6
end

local function NextHistoryId()
    EnsureDB()
    local id=GMGearWrathDB.nextHistoryId
    GMGearWrathDB.nextHistoryId=id+1
    return id
end

local function SafeStoredPlayerName(name)
    name=tostring(name or "")
    if name=="" or string.len(name)>48 then return nil end
    if string.find(name,"[%s%c;\"`]") then return nil end
    return name
end

local function CopyHistoryItem(item)
    return {id=tonumber(item.id),name=tostring(item.name or "?"),slot=tostring(item.slot or "?"),group=tostring(item.group or "?")}
end

local function FormatTime()
    if date then return date("%d/%m/%Y %H:%M:%S") end
    return ""
end

local function RecordHistory(status)
    EnsureDB()
    if not activeHistory then return end
    activeHistory.status=status
    activeHistory.sent=sentCount
    activeHistory.total=queueTotal
    activeHistory.finished=FormatTime()
    activeHistory.undoStatus=activeHistory.undoStatus or "DISPONIVEL"
    if not activeHistory.persisted then
        table.insert(GMGearWrathDB.history,1,activeHistory)
        activeHistory.persisted=true
    end
    activeHistory=nil
end

local function InvalidateValidation(reason)
    validation=nil
    if sendBtn then sendBtn:Disable() end
    if validationText then
        if reason and reason~="" then validationText:SetText("|cffffb347NAO VALIDADO|r - "..reason)
        else validationText:SetText("|cffffb347NAO VALIDADO|r - clique em VALIDAR ABA antes de enviar.") end
    end
end

local function CreatePreflight()
    local errors={}
    if sending then AddError(errors,"Ja existe um envio em andamento.") end
    if undoing then AddError(errors,"Existe um DESFAZER em andamento; aguarde a fila terminar.") end
    if not dataHealthy then AddError(errors,"Banco interno do addon nao passou na validacao.") end
    if not selectedSpec or not selectedClassIndex or not selectedSpecIndex then AddError(errors,"Escolha classe e especializacao.") end

    local name,targetClass,level,faction,guid=GetTargetInfo()
    if not name then AddError(errors,"Selecione um jogador como alvo.") end
    if name and level~=80 then AddError(errors,"O alvo precisa estar no nivel 80.") end

    local classData=selectedClassIndex and GMGW.Classes[selectedClassIndex] or nil
    if name and classData and targetClass~=classData.token then
        AddError(errors,"Classe do alvo e "..tostring(targetClass).."; kit selecionado e "..tostring(classData.token)..".")
    end
    if selectedSpec and (currentView=="ALL" or currentView=="EXTRA") and not (GMGW.FactionTrinkets and GMGW.FactionTrinkets[faction]) then
        AddError(errors,"Faccao do alvo nao reconhecida para o Medallion PvP.")
    end

    local items={}
    if #errors==0 then items=BuildItems(selectedSpec,faction,currentView) end
    if #errors==0 and #items==0 then AddError(errors,"A aba selecionada nao possui itens.") end
    if #errors==0 then
        for i,item in ipairs(items) do ValidateOneItem(item,"Runtime item "..i,errors) end
    end

    if #errors>0 then return nil,errors end
    local skip=skipCheck and skipCheck:GetChecked() and currentView~="SUPPORT"
    local plan,statuses,detected,historyCount,fullKitComplete,historySkipped=BuildSendPlan(items,skip,name,guid,currentView)
    if fullKitComplete and currentView~="SUPPORT" then
        AddError(errors,"Este personagem ja recebeu um KIT COMPLETO anteriormente. A V6 bloqueia novo gear para o mesmo GUID; outro personagem possui outro GUID.")
        return nil,errors
    end
    local pf={
        target=name, targetClass=targetClass, level=level, faction=faction, guid=guid,
        classIndex=selectedClassIndex, specIndex=selectedSpecIndex, specName=selectedSpec.name,
        view=currentView, skipEquipped=skip and true or false,
        items=items, plan=plan, statuses=statuses, detectedEquipped=detected,
        historyCount=historyCount, historySkipped=historySkipped, fullKitComplete=fullKitComplete,
    }
    pf.signature=PlanSignature(plan)
    return pf,errors
end

local function ValidationMatches(a,b)
    if not a or not b then return false end
    return a.guid==b.guid and a.target==b.target and a.targetClass==b.targetClass and a.level==b.level and
           a.faction==b.faction and a.classIndex==b.classIndex and a.specIndex==b.specIndex and
           a.view==b.view and a.skipEquipped==b.skipEquipped and a.signature==b.signature
end

local function GetGroupColor(group)
    if group=="SET" then return "|cffffd100"
    elseif group=="EXTRA" then return "|cff55c8ff"
    elseif group=="WEAPON" then return "|cffa98cff"
    else return "|cff6dff9a" end
end

local function SetClassIcon(texture,classToken)
    if not texture then return end
    local c=CLASS_ICON_TCOORDS_V3[classToken]
    texture:SetTexture(CLASS_ICON_TEXTURE)
    if c then texture:SetTexCoord(c[1],c[2],c[3],c[4]); texture:Show()
    else texture:SetTexCoord(0,1,0,1); texture:Hide() end
end

local function EnsureRows(n)
    for i=#itemRows+1,n do
        local row=CreateFrame("Frame",nil,content)
        row:SetWidth(395); row:SetHeight(39)
        if i==1 then row:SetPoint("TOPLEFT",0,0) else row:SetPoint("TOPLEFT",itemRows[i-1],"BOTTOMLEFT",0,-3) end
        local bg=row:CreateTexture(nil,"BACKGROUND"); bg:SetAllPoints(row); bg:SetTexture(0.08,0.08,0.10); bg:SetAlpha(0.48); row.bg=bg
        local icon=row:CreateTexture(nil,"ARTWORK"); icon:SetWidth(32); icon:SetHeight(32); icon:SetPoint("LEFT",3,0); icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark"); row.icon=icon
        local text=row:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); text:SetPoint("LEFT",42,0); text:SetWidth(270); text:SetJustifyH("LEFT"); row.text=text
        local status=row:CreateFontString(nil,"OVERLAY","GameFontNormalSmall"); status:SetPoint("RIGHT",-5,0); status:SetWidth(78); status:SetJustifyH("RIGHT"); row.status=status
        row:EnableMouse(true)
        row:SetScript("OnEnter",function(self)
            if self.itemID then GameTooltip:SetOwner(self,"ANCHOR_RIGHT"); GameTooltip:SetHyperlink("item:"..self.itemID..":0:0:0:0:0:0:0") end
        end)
        row:SetScript("OnLeave",function() GameTooltip:Hide() end)
        itemRows[i]=row
    end
end

local function RefreshItems()
    if not content then return end
    local _,_,_,faction=GetTargetInfo()
    local items=BuildItems(selectedSpec,faction,currentView)
    local skip=skipCheck and skipCheck:GetChecked() and currentView~="SUPPORT"
    local name,_,_,_,guid=GetTargetInfo()
    local _,statuses=BuildSendPlan(items,skip,name,guid,currentView)
    EnsureRows(math.max(#items,1))
    for i,row in ipairs(itemRows) do
        local item=items[i]
        if item then
            row.itemID=item.id
            row.icon:SetTexture(GetItemIcon(item.id) or "Interface\\Icons\\INV_Misc_QuestionMark")
            local qtySuffix=(item.qty and item.qty>1) and (" ("..item.copy.."/"..item.qty..")") or ""
            row.text:SetText(GetGroupColor(item.group).."["..item.group.."]|r |cffffffff"..tostring(item.slot)..qtySuffix.."|r\n|cffb8b8b8"..tostring(item.id).." - "..tostring(item.name).."|r")
            if statuses[i]=="EQUIPPED" then row.status:SetText("|cff63ff63EQUIPADO|r")
            elseif statuses[i]=="HISTORY" then row.status:SetText("|cff55c8ffJA ENVIADO|r")
            elseif statuses[i]=="FULL_LOCK" then row.status:SetText("|cffff8c69KIT JA DADO|r")
            else row.status:SetText("|cffffffffENVIAR|r") end
            row:Show()
        else row.itemID=nil; row:Hide() end
    end
    content:SetHeight(math.max(1,#items)*42)
end

local function SetTabState()
    for i,t in ipairs(tabs) do
        if t.key==currentView then t.button:Disable() else t.button:Enable() end
    end
end

local function RefreshClassButtonStates()
    for i,b in ipairs(classButtons) do if i==selectedClassIndex then b:Disable() else b:Enable() end end
    for i,b in ipairs(specButtons) do if selectedSpecIndex and i==selectedSpecIndex then b:Disable() else b:Enable() end end
end

local function RefreshTarget()
    if not targetText then return end
    local name,classToken,level,faction=GetTargetInfo()
    if not name then
        targetText:SetText("Alvo: |cffff5050nenhum jogador selecionado|r")
        if protectionText then protectionText:SetText("Protecao V7: historico permanente + bloqueio por GUID + sem reenvio de ItemID ja registrado.") end
        if targetIcon then targetIcon:Hide() end
    else
        local color=(level==80) and "|cff63ff63" or "|cffffa34d"
        targetText:SetText("|cffffd100"..name.."|r   |cffcfcfcfClasse:|r "..tostring(classToken).."   |cffcfcfcfNivel:|r "..color..tostring(level).."|r   |cffcfcfcfFaccao:|r "..tostring(faction or "?"))
        local _,historyCount,fullKitComplete=GetHistoryDeliveryState(name,UnitGUID and UnitGUID("target") or name)
        if protectionText then
            local lock=fullKitComplete and " |cffff6060KIT COMPLETO JA ENTREGUE - gear bloqueado|r" or " |cff63ff63pode receber apenas itens ainda nao registrados|r"
            protectionText:SetText("Historico deste personagem: "..historyCount.." envio(s)."..lock)
        end
        SetClassIcon(targetIcon,classToken)
    end
    RefreshItems()
end

local function ShowSpec(classIndex,specIndex)
    if sending then Msg("Cancele o envio atual antes de trocar a especializacao."); return end
    local classData=GMGW.Classes[classIndex]; if not classData then return end
    local spec=classData.specs[specIndex]; if not spec then return end
    selectedClassIndex=classIndex; selectedSpecIndex=specIndex; selectedSpec=spec
    local setData=GMGW.Sets[spec.set]; local acc=GMGW.AccessoryProfiles[spec.accessories]; local wp=GMGW.WeaponProfiles[spec.weapons]; local sup=GMGW.SupportProfiles[spec.support]
    selectedText:SetText("|cffffd100"..classData.name.." / "..spec.name.."|r\n|cffcfcfcf"..(setData and setData.label or "?").." | "..(acc and acc.label or "?").." | "..(wp and wp.label or "?").."|r\n|cff73e69dPreparacao: "..(sup and sup.label or "?").."|r")
    InvalidateValidation("especializacao alterada")
    RefreshClassButtonStates(); RefreshItems()
end

local function SelectClass(index)
    if sending then Msg("Cancele o envio atual antes de trocar a classe."); return end
    local classData=GMGW.Classes[index]; if not classData then return end
    selectedClassIndex=index; selectedSpecIndex=nil; selectedSpec=nil
    selectedText:SetText("|cffffd100"..classData.name.."|r - escolha a especializacao.")
    for i=1,3 do
        local spec=classData.specs[i]; local b=specButtons[i]
        if spec then local si=i; b:SetText(spec.name); b:SetScript("OnClick",function() ShowSpec(index,si) end); b:Show() else b:Hide() end
    end
    InvalidateValidation("classe alterada")
    RefreshClassButtonStates(); RefreshItems()
end

local function UpdateProgress(sent,total,label)
    if not progressBar or not progressText then return end
    if total and total>0 then progressBar:SetMinMaxValues(0,total); progressBar:SetValue(sent or 0) else progressBar:SetMinMaxValues(0,1); progressBar:SetValue(0) end
    progressText:SetText(label or ((sent or 0).." / "..(total or 0)))
end

local function FinishSend(status,message)
    sending=false
    queue={}; queueIndex=1; elapsed=0
    RecordHistory(status)
    if sendBtn then sendBtn:Disable() end
    if validateBtn then validateBtn:Enable() end
    if message then Msg(message) end
    InvalidateValidation("envio finalizado; valide novamente para outro envio")
    if status=="CONCLUIDO" then UpdateProgress(queueTotal,queueTotal,"Fila concluida: "..sentCount.."/"..queueTotal)
    else UpdateProgress(sentCount,queueTotal,"Cancelado: "..sentCount.."/"..queueTotal) end
end

local sendFrame=CreateFrame("Frame")
sendFrame:Hide()
sendFrame:SetScript("OnUpdate",function(self,dt)
    if not sending then self:Hide(); return end
    elapsed=elapsed+dt
    if elapsed<0.35 then return end
    elapsed=0
    local currentName,currentClass,currentLevel,_,currentGUID=GetTargetInfo()
    if not currentName or currentGUID~=lockedTargetGUID or currentName~=lockedTargetName or currentClass~=lockedTargetClass or currentLevel~=80 then
        self:Hide(); FinishSend("CANCELADO","ENVIO CANCELADO: alvo mudou ou deixou de ser valido durante a fila."); return
    end
    local item=queue[queueIndex]
    if not item then
        self:Hide(); FinishSend("CONCLUIDO","Fila de comandos concluida para "..tostring(lockedTargetName)..". Confira a bolsa do jogador."); return
    end
    SendChatMessage(".additem "..tostring(item.id).." 1","SAY")
    if activeHistory and type(activeHistory.items)=="table" then
        table.insert(activeHistory.items,CopyHistoryItem(item))
        activeHistory.sent=#activeHistory.items
    end
    sentCount=sentCount+1; queueIndex=queueIndex+1
    UpdateProgress(sentCount,queueTotal,"Enviando: "..sentCount.."/"..queueTotal)
end)

local function ValidateCurrent()
    if sending then Msg("Ja existe um envio em andamento."); return end
    if undoing then Msg("Existe um DESFAZER em andamento; nao e permitido validar/enviar outra fila ao mesmo tempo."); return end
    local pf,errors=CreatePreflight()
    if not pf then
        InvalidateValidation(errors[1] or "falha de validacao")
        Msg("VALIDACAO BLOQUEADA: "..tostring(errors[1] or "erro desconhecido"))
        return
    end
    validation=pf
    if #pf.plan==0 then
        sendBtn:Disable()
        validationText:SetText("|cff63ff63VALIDADO|r - nenhum item NOVO. Historico bloqueou "..tostring(pf.historySkipped or 0).." item(ns).")
        Msg("Validado: nao ha item novo para este personagem. Itens ja registrados no historico nao sao reenviados.")
    else
        sendBtn:Enable()
        local skipped=#pf.items-#pf.plan
        local detector=(pf.detectedEquipped>0) and ("equipados detectados: "..pf.detectedEquipped) or "equipamento do alvo nao retornou links"
        validationText:SetText("|cff63ff63VALIDADO|r - enviar "..#pf.plan.." / "..#pf.items.." | historico: "..tostring(pf.historySkipped or 0).." bloqueado(s) | "..detector)
        Msg("Kit validado: "..#pf.plan.." item(ns) NOVOS serao enviados. O historico impede duplicatas para este GUID.")
    end
    RefreshItems()
end

local function StartValidatedSend()
    if sending then Msg("Ja existe um envio em andamento."); return end
    if undoing then Msg("Existe um DESFAZER em andamento; aguarde terminar antes de enviar outro kit."); return end
    if not validation then Msg("Primeiro clique em VALIDAR ABA."); return end
    local fresh,errors=CreatePreflight()
    if not fresh or not ValidationMatches(validation,fresh) then
        InvalidateValidation("o alvo, equipamento ou selecao mudou; valide novamente")
        Msg("ENVIO BLOQUEADO: algo mudou depois da validacao. Valide novamente.")
        return
    end
    if #fresh.plan==0 then Msg("Nao ha itens para enviar."); return end

    queue={}
    for _,item in ipairs(fresh.plan) do table.insert(queue,item) end
    queueIndex=1; elapsed=0; sentCount=0; queueTotal=#queue
    lockedTargetName=fresh.target; lockedTargetGUID=fresh.guid; lockedTargetClass=fresh.targetClass
    sending=true; sendBtn:Disable(); validateBtn:Disable(); sendFrame:Show()
    activeHistory={id=NextHistoryId(),schema=6,time=FormatTime(),target=fresh.target,targetGUID=fresh.guid,class=fresh.targetClass,spec=fresh.specName,view=VIEW_LABELS[fresh.view] or fresh.view,total=queueTotal,sent=0,status="EM ANDAMENTO",items={},undoStatus="DISPONIVEL",persisted=true}
    EnsureDB(); table.insert(GMGearWrathDB.history,1,activeHistory)
    UpdateProgress(0,queueTotal,"Preparado: 0/"..queueTotal)
    Msg("Envio iniciado para "..fresh.target..". O alvo ficou travado por GUID ate o fim da fila.")
end

local function CancelCurrentSend()
    if not sending then Msg("Nao ha envio em andamento."); return end
    sendFrame:Hide(); FinishSend("CANCELADO","Envio cancelado manualmente.")
end

-- UI principal: apenas texturas e templates existentes no cliente 3.3.5a.
frame=CreateFrame("Frame","GMGearWrathFrame",UIParent)
frame:SetWidth(920); frame:SetHeight(660); frame:SetPoint("CENTER",0,5)
frame:SetFrameStrata("DIALOG"); frame:SetMovable(true); frame:EnableMouse(true); frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart",function(self) self:StartMoving() end)
frame:SetScript("OnDragStop",function(self) self:StopMovingOrSizing() end)
frame:Hide()
frame:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background-Dark",edgeFile="Interface\\DialogFrame\\UI-DialogBox-Gold-Border",tile=true,tileSize=32,edgeSize=32,insets={left=11,right=11,top=11,bottom=11}})

local header=frame:CreateTexture(nil,"ARTWORK"); header:SetTexture("Interface\\DialogFrame\\UI-DialogBox-Header"); header:SetWidth(470); header:SetHeight(64); header:SetPoint("TOP",0,12)
local title=frame:CreateFontString(nil,"OVERLAY","GameFontNormalLarge"); title:SetPoint("TOP",0,-13); title:SetText("GM GEAR WRATH")
local subtitle=frame:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); subtitle:SetPoint("TOP",title,"BOTTOM",0,-3); subtitle:SetText("Wrathful Gladiator | Level 80 | V"..VERSION.." | integrado ao painel AddOns")
local close=CreateFrame("Button",nil,frame,"UIPanelCloseButton"); close:SetPoint("TOPRIGHT",-7,-7)

local historyBtn=CreateFrame("Button",nil,frame,"UIPanelButtonTemplate"); historyBtn:SetWidth(92); historyBtn:SetHeight(24); historyBtn:SetPoint("TOPRIGHT",-42,-17); historyBtn:SetText("Historico")
local optionsBtn=CreateFrame("Button",nil,frame,"UIPanelButtonTemplate"); optionsBtn:SetWidth(92); optionsBtn:SetHeight(24); optionsBtn:SetPoint("RIGHT",historyBtn,"LEFT",-6,0); optionsBtn:SetText("Opcoes")

local targetBox=CreateFrame("Frame",nil,frame); targetBox:SetPoint("TOPLEFT",20,-57); targetBox:SetPoint("TOPRIGHT",-20,-57); targetBox:SetHeight(62)
targetBox:SetBackdrop({bgFile="Interface\\Tooltips\\UI-Tooltip-Background",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",tile=true,tileSize=16,edgeSize=12,insets={left=3,right=3,top=3,bottom=3}}); targetBox:SetBackdropColor(0.025,0.025,0.045,0.97); targetBox:SetBackdropBorderColor(0.63,0.50,0.16,1)
targetIcon=targetBox:CreateTexture(nil,"ARTWORK"); targetIcon:SetWidth(38); targetIcon:SetHeight(38); targetIcon:SetPoint("LEFT",10,0); targetIcon:Hide()
targetText=targetBox:CreateFontString(nil,"OVERLAY","GameFontNormal"); targetText:SetPoint("TOPLEFT",58,-10); targetText:SetWidth(660); targetText:SetJustifyH("LEFT")
protectionText=targetBox:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); protectionText:SetPoint("TOPLEFT",58,-33); protectionText:SetWidth(670); protectionText:SetJustifyH("LEFT"); protectionText:SetText("Protecao V7: historico permanente + bloqueio por GUID + sem reenvio de ItemID ja registrado.")
local detectBtn=CreateFrame("Button",nil,targetBox,"UIPanelButtonTemplate"); detectBtn:SetWidth(128); detectBtn:SetHeight(28); detectBtn:SetPoint("RIGHT",-10,0); detectBtn:SetText("Detectar classe")

local left=CreateFrame("Frame",nil,frame); left:SetPoint("TOPLEFT",20,-130); left:SetWidth(210); left:SetHeight(420)
left:SetBackdrop({bgFile="Interface\\Tooltips\\UI-Tooltip-Background",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",tile=true,tileSize=16,edgeSize=10,insets={left=2,right=2,top=2,bottom=2}}); left:SetBackdropColor(0.02,0.02,0.03,0.88)
local classTitle=left:CreateFontString(nil,"OVERLAY","GameFontNormal"); classTitle:SetPoint("TOPLEFT",12,-10); classTitle:SetText("CLASSES")

local center=CreateFrame("Frame",nil,frame); center:SetPoint("TOPLEFT",238,-130); center:SetWidth(185); center:SetHeight(420)
center:SetBackdrop({bgFile="Interface\\Tooltips\\UI-Tooltip-Background",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",tile=true,tileSize=16,edgeSize=10,insets={left=2,right=2,top=2,bottom=2}}); center:SetBackdropColor(0.02,0.02,0.03,0.88)
local specTitle=center:CreateFontString(nil,"OVERLAY","GameFontNormal"); specTitle:SetPoint("TOPLEFT",12,-10); specTitle:SetText("ESPECIALIZACAO")

local right=CreateFrame("Frame",nil,frame); right:SetPoint("TOPLEFT",431,-130); right:SetPoint("BOTTOMRIGHT",-20,110)
right:SetBackdrop({bgFile="Interface\\Tooltips\\UI-Tooltip-Background",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",tile=true,tileSize=16,edgeSize=10,insets={left=2,right=2,top=2,bottom=2}}); right:SetBackdropColor(0.02,0.02,0.03,0.90)
local kitTitle=right:CreateFontString(nil,"OVERLAY","GameFontNormal"); kitTitle:SetPoint("TOPLEFT",12,-10); kitTitle:SetText("KIT / PREVIEW")
selectedText=right:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); selectedText:SetPoint("TOPLEFT",12,-29); selectedText:SetWidth(420); selectedText:SetJustifyH("LEFT"); selectedText:SetText("Escolha uma classe e especializacao.")

local tabDefs={{"ALL","Completo"},{"SET","Set 5"},{"EXTRA","Extras"},{"WEAPON","Armas"},{"SUPPORT","Gemas/Enc"}}
for i,t in ipairs(tabDefs) do
    local b=CreateFrame("Button",nil,right,"UIPanelButtonTemplate"); b:SetWidth(i==5 and 88 or 79); b:SetHeight(23); b:SetPoint("TOPLEFT",10+(i-1)*82,-73); b:SetText(t[2])
    local key=t[1]; b:SetScript("OnClick",function()
        if sending then Msg("Cancele o envio antes de mudar de aba."); return end
        currentView=key; InvalidateValidation("aba alterada"); SetTabState(); RefreshItems()
    end)
    tabs[i]={button=b,key=t[1]}
end

local scroll=CreateFrame("ScrollFrame","GMGearWrathScrollV3",right,"UIPanelScrollFrameTemplate"); scroll:SetPoint("TOPLEFT",10,-103); scroll:SetPoint("BOTTOMRIGHT",-30,10)
content=CreateFrame("Frame",nil,scroll); content:SetWidth(395); content:SetHeight(1); scroll:SetScrollChild(content)

for i=1,10 do
    local b=CreateFrame("Button",nil,left,"UIPanelButtonTemplate"); b:SetWidth(184); b:SetHeight(32); b:SetPoint("TOPLEFT",12,-34-(i-1)*36)
    local icon=b:CreateTexture(nil,"ARTWORK"); icon:SetWidth(24); icon:SetHeight(24); icon:SetPoint("LEFT",5,0); b.classIcon=icon
    local fs=b:GetFontString(); if fs then fs:ClearAllPoints(); fs:SetPoint("LEFT",34,0) end
    classButtons[i]=b
end
for i=1,3 do
    local b=CreateFrame("Button",nil,center,"UIPanelButtonTemplate"); b:SetWidth(159); b:SetHeight(42); b:SetPoint("TOPLEFT",12,-43-(i-1)*51); b:Hide(); specButtons[i]=b
end
for i,classData in ipairs(GMGW.Classes or {}) do
    local idx=i; local b=classButtons[i]; b:SetText(classData.name); SetClassIcon(b.classIcon,classData.token); b:SetScript("OnClick",function() SelectClass(idx) end)
end

validationText=frame:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); validationText:SetPoint("BOTTOMLEFT",20,86); validationText:SetWidth(875); validationText:SetJustifyH("LEFT"); validationText:SetText("|cffffb347NAO VALIDADO|r - clique em VALIDAR ABA antes de enviar.")

skipCheck=CreateFrame("CheckButton","GMGearWrathSkipEquipped",frame,"UICheckButtonTemplate"); skipCheck:SetWidth(24); skipCheck:SetHeight(24); skipCheck:SetPoint("BOTTOMLEFT",18,54); skipCheck:SetChecked(true)
local skipLabel=frame:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); skipLabel:SetPoint("LEFT",skipCheck,"RIGHT",2,0); skipLabel:SetText("Pular apenas itens que ja estao EQUIPADOS no alvo")
skipCheck:SetScript("OnClick",function()
    if sending then skipCheck:SetChecked(not skipCheck:GetChecked()); Msg("Nao altere esta opcao durante o envio."); return end
    EnsureDB(); GMGearWrathDB.settings.skipEquipped=skipCheck:GetChecked() and true or false
    if nativeSkipCheck then nativeSkipCheck:SetChecked(GMGearWrathDB.settings.skipEquipped) end
    InvalidateValidation("opcao de itens equipados alterada"); RefreshItems()
end)

cancelBtn=CreateFrame("Button",nil,frame,"UIPanelButtonTemplate"); cancelBtn:SetWidth(130); cancelBtn:SetHeight(32); cancelBtn:SetPoint("BOTTOMLEFT",20,19); cancelBtn:SetText("Cancelar envio"); cancelBtn:SetScript("OnClick",CancelCurrentSend)
validateBtn=CreateFrame("Button",nil,frame,"UIPanelButtonTemplate"); validateBtn:SetWidth(150); validateBtn:SetHeight(32); validateBtn:SetPoint("BOTTOMRIGHT",-205,19); validateBtn:SetText("VALIDAR ABA"); validateBtn:SetScript("OnClick",ValidateCurrent)
sendBtn=CreateFrame("Button",nil,frame,"UIPanelButtonTemplate"); sendBtn:SetWidth(177); sendBtn:SetHeight(32); sendBtn:SetPoint("BOTTOMRIGHT",-20,19); sendBtn:SetText("ENVIAR VALIDADO"); sendBtn:SetScript("OnClick",StartValidatedSend); sendBtn:Disable()

progressBar=CreateFrame("StatusBar",nil,frame); progressBar:SetWidth(280); progressBar:SetHeight(16); progressBar:SetPoint("BOTTOM",0,27); progressBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar"); progressBar:SetMinMaxValues(0,1); progressBar:SetValue(0)
local pbg=progressBar:CreateTexture(nil,"BACKGROUND"); pbg:SetAllPoints(progressBar); pbg:SetTexture(0.12,0.12,0.12); pbg:SetAlpha(0.9)
progressText=progressBar:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); progressText:SetPoint("CENTER",0,0); progressText:SetText("Pronto")

local footer=frame:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); footer:SetPoint("BOTTOMLEFT",160,5); footer:SetWidth(600); footer:SetJustifyH("CENTER"); footer:SetText("Gemas/Encantos sao opcionais. V7 usa o painel nativo Interface > AddOns como interface principal.")

-- Historico permanente em janela separada. V5 nao oferece botao para limpar o historico.
historyFrame=CreateFrame("Frame","GMGearWrathHistoryFrame",UIParent); historyFrame:SetWidth(760); historyFrame:SetHeight(520); historyFrame:SetPoint("CENTER",frame,"CENTER",0,0); historyFrame:SetFrameStrata("TOOLTIP"); historyFrame:Hide(); historyFrame:EnableMouse(true); historyFrame:SetMovable(true); historyFrame:RegisterForDrag("LeftButton"); historyFrame:SetScript("OnDragStart",function(self) self:StartMoving() end); historyFrame:SetScript("OnDragStop",function(self) self:StopMovingOrSizing() end)
historyFrame:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background-Dark",edgeFile="Interface\\DialogFrame\\UI-DialogBox-Gold-Border",tile=true,tileSize=32,edgeSize=32,insets={left=11,right=11,top=11,bottom=11}})
local hh=historyFrame:CreateTexture(nil,"ARTWORK"); hh:SetTexture("Interface\\DialogFrame\\UI-DialogBox-Header"); hh:SetWidth(390); hh:SetHeight(64); hh:SetPoint("TOP",0,12)
local ht=historyFrame:CreateFontString(nil,"OVERLAY","GameFontNormalLarge"); ht:SetPoint("TOP",0,-13); ht:SetText("HISTORICO PERMANENTE DE ENVIOS")
local hc=CreateFrame("Button",nil,historyFrame,"UIPanelCloseButton"); hc:SetPoint("TOPRIGHT",-7,-7)
local hi=historyFrame:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); hi:SetPoint("TOPLEFT",24,-52); hi:SetWidth(700); hi:SetJustifyH("LEFT"); hi:SetText("V6: historico nunca e limpo. Para DESFAZER neste repack, selecione o MESMO personagem do registro; o addon usa .additem <ID> -1.")
historyStatusText=historyFrame:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); historyStatusText:SetPoint("BOTTOMLEFT",24,20); historyStatusText:SetWidth(700); historyStatusText:SetJustifyH("LEFT"); historyStatusText:SetText("|cff63ff63Historico permanente ativo.|r Registros V3 antigos sao preservados, mas nao possuem lista de IDs para desfazer com seguranca.")
local pageText=historyFrame:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); pageText:SetPoint("BOTTOMRIGHT",-120,21); pageText:SetWidth(110); pageText:SetJustifyH("CENTER"); pageText:SetText("Pagina 1/1")
local prevPage=CreateFrame("Button",nil,historyFrame,"UIPanelButtonTemplate"); prevPage:SetWidth(78); prevPage:SetHeight(24); prevPage:SetPoint("BOTTOMRIGHT",-230,16); prevPage:SetText("< Anterior")
local nextPage=CreateFrame("Button",nil,historyFrame,"UIPanelButtonTemplate"); nextPage:SetWidth(78); nextPage:SetHeight(24); nextPage:SetPoint("BOTTOMRIGHT",-24,16); nextPage:SetText("Proxima >")
historyStatusText:SetWidth(430)
local hscroll=CreateFrame("ScrollFrame","GMGearWrathHistoryScrollV6",historyFrame,"UIPanelScrollFrameTemplate"); hscroll:SetPoint("TOPLEFT",22,-82); hscroll:SetPoint("BOTTOMRIGHT",-42,52)
historyContent=CreateFrame("Frame",nil,hscroll); historyContent:SetWidth(680); historyContent:SetHeight(1); hscroll:SetScrollChild(historyContent)

local function FindHistoryEntryById(id)
    EnsureDB()
    for _,e in ipairs(GMGearWrathDB.history) do if e.id==id then return e end end
    return nil
end

local function RefreshHistory() end

local undoFrame=CreateFrame("Frame")
undoFrame:Hide()

local function CurrentTargetMatchesEntry(e)
    local name,_,_,_,guid=GetTargetInfo()
    if not name then return false,"Selecione o personagem |cffffd100"..tostring(e and e.target or "?").."|r antes de desfazer." end
    if e and e.targetGUID then
        if not guid or tostring(e.targetGUID)~=tostring(guid) then
            return false,"Alvo errado. Selecione exatamente |cffffd100"..tostring(e.target or "?").."|r (GUID do registro)."
        end
    elseif e and string.lower(tostring(e.target or ""))~=string.lower(tostring(name or "")) then
        return false,"Alvo errado. Selecione exatamente |cffffd100"..tostring(e.target or "?").."|r."
    end
    return true,name,guid
end

local function FinishUndo(success,message)
    undoing=false; undoFrame:Hide()
    if activeUndoEntry then
        activeUndoEntry.undoFinished=FormatTime()
        if success then
            activeUndoEntry.undoStatus="DESFAZER_ENVIADO_V5"
            activeUndoEntry.undoRemoved=activeUndoEntry.undoTotal or 0
            activeUndoEntry.undoCursor=activeUndoEntry.undoTotal or 0
        else
            activeUndoEntry.undoStatus="INTERROMPIDO_DESFAZER_V5"
        end
    end
    undoQueue={}; undoIndex=1; undoElapsed=0
    if historyStatusText then historyStatusText:SetText(message or "Desfazer finalizado.") end
    activeUndoEntry=nil
    RefreshHistory()
end

undoFrame:SetScript("OnUpdate",function(self,dt)
    if not undoing then self:Hide(); return end
    undoElapsed=undoElapsed+dt
    if undoElapsed<0.45 then return end
    undoElapsed=0

    local ok,reason=CurrentTargetMatchesEntry(activeUndoEntry)
    if not ok then
        self:Hide(); FinishUndo(false,"|cffff6060DESFAZER PAUSADO.|r "..tostring(reason).." Nenhum comando restante foi enviado para outro alvo."); return
    end

    local op=undoQueue[undoIndex]
    if not op then
        FinishUndo(true,"|cff63ff63DESFAZER ENVIADO.|r Foi usado somente .additem <ID> -1 no personagem correto selecionado.")
        return
    end
    local iid=tonumber(op.id)
    if not iid or iid<=0 or iid~=math.floor(iid) then
        self:Hide(); FinishUndo(false,"|cffff6060DESFAZER BLOQUEADO.|r O historico continha um ItemID invalido; nenhum ID 0 foi enviado."); return
    end

    -- Compatibilidade com o repack do usuario: a sintaxe por nome da V4 era lida como ItemID 0.
    -- Com o personagem correto selecionado, o formato antigo/seguro e .additem <ID> -1.
    SendChatMessage(".additem "..tostring(iid).." -1","SAY")
    activeUndoEntry.undoCursor=(tonumber(activeUndoEntry.undoCursor) or 0)+1
    activeUndoEntry.undoRemoved=activeUndoEntry.undoCursor
    undoIndex=undoIndex+1
    if historyStatusText then historyStatusText:SetText("Desfazendo de |cffffd100"..tostring(activeUndoEntry.target or "?").."|r: "..tostring(activeUndoEntry.undoCursor).."/"..tostring(activeUndoEntry.undoTotal or #activeUndoEntry.items)) end
end)

local function StartUndoById(id)
    if sending then Msg("Cancele o envio atual antes de desfazer um registro."); return end
    if undoing then Msg("Ja existe um desfazer em andamento."); return end
    local e=FindHistoryEntryById(id)
    if not e then Msg("Registro de historico nao encontrado."); return end
    if e.undoStatus=="DESFAZER_ENVIADO_V5" then Msg("Este registro ja teve o DESFAZER enviado. Repeticao bloqueada para nao remover itens em dobro."); return end
    if type(e.items)~="table" or #e.items==0 then
        Msg("Registro antigo/sem IDs: nao e seguro desfazer automaticamente.")
        if historyStatusText then historyStatusText:SetText("|cffffb347Registro legado.|r Sem lista individual de ItemIDs; V6 nao inventa itens.") end
        return
    end

    local ok,reason=CurrentTargetMatchesEntry(e)
    if not ok then
        e.undoStatus="AGUARDANDO_ALVO_V5"
        if historyStatusText then historyStatusText:SetText("|cffffb347AGUARDANDO ALVO.|r "..tostring(reason).." Se ele estiver offline, o registro fica salvo e voce pode desfazer quando ele voltar.") end
        Msg("DESFAZER nao enviou nada: selecione "..tostring(e.target or "o personagem").." e clique novamente.")
        RefreshHistory()
        return
    end

    undoQueue={}
    local already=tonumber(e.undoCursor or e.undoRemoved) or 0
    if e.undoStatus=="V4_REFAZER_SELECIONANDO" then already=0 end
    if already<0 then already=0 end
    if already>#e.items then already=#e.items end
    for idx=already+1,#e.items do
        local it=e.items[idx]
        local iid=tonumber(it.id)
        if iid and iid>0 and iid==math.floor(iid) then
            table.insert(undoQueue,{id=iid,name=it.name,sourceIndex=idx})
        else
            Msg("DESFAZER bloqueado: ItemID invalido no historico na posicao "..idx..".")
            if historyStatusText then historyStatusText:SetText("|cffff6060ItemID invalido no historico.|r Nenhum comando foi iniciado.") end
            return
        end
    end
    if #undoQueue==0 then
        if already>=#e.items then e.undoStatus="DESFAZER_ENVIADO_V5"; RefreshHistory(); Msg("Este registro ja teve todos os comandos de desfazer emitidos.")
        else Msg("O restante do registro nao possui IDs validos para remover.") end
        return
    end

    e.undoAttempts=(tonumber(e.undoAttempts) or 0)+1
    e.undoStarted=FormatTime(); e.undoStatus="EM_ANDAMENTO_V5"; e.undoCursor=already; e.undoRemoved=already; e.undoTotal=#e.items
    activeUndoEntry=e; undoIndex=1; undoElapsed=0; undoing=true; undoFrame:Show()
    if historyStatusText then historyStatusText:SetText("Desfazendo "..#undoQueue.." item(ns) restantes de |cffffd100"..tostring(e.target or "?").."|r. Alvo travado pelo GUID do historico.") end
    Msg("DESFAZER iniciado para "..tostring(e.target or "?")..": "..#undoQueue.." item(ns). Nao troque de alvo ate concluir.")
    RefreshHistory()
end

local function EnsureHistoryRows(n)
    for i=#historyRows+1,n do
        local row=CreateFrame("Button",nil,historyContent); row:SetWidth(675); row:SetHeight(56)
        if i==1 then row:SetPoint("TOPLEFT",0,0) else row:SetPoint("TOPLEFT",historyRows[i-1],"BOTTOMLEFT",0,-4) end
        local bg=row:CreateTexture(nil,"BACKGROUND"); bg:SetAllPoints(row); bg:SetTexture(0.08,0.08,0.10); bg:SetAlpha(0.60)
        local text=row:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); text:SetPoint("LEFT",8,0); text:SetWidth(535); text:SetJustifyH("LEFT"); row.text=text
        local undo=CreateFrame("Button",nil,row,"UIPanelButtonTemplate"); undo:SetWidth(118); undo:SetHeight(30); undo:SetPoint("RIGHT",-8,0); undo:SetText("DESFAZER"); row.undo=undo
        row:SetScript("OnEnter",function(self)
            local e=self.entry
            if not e then return end
            GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
            GameTooltip:SetText("Envio #"..tostring(e.id or "V3"),1,0.82,0)
            GameTooltip:AddLine("Jogador: "..tostring(e.target or "?"),1,1,1)
            GameTooltip:AddLine("Classe/Spec: "..tostring(e.class or "?").." / "..tostring(e.spec or "?"),0.85,0.85,0.85)
            GameTooltip:AddLine("Data: "..tostring(e.time or "?"),0.7,0.7,0.7)
            if type(e.items)=="table" and #e.items>0 then
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine("IDs registrados: "..#e.items,0.4,1,0.6)
                for n=1,math.min(#e.items,12) do
                    local it=e.items[n]
                    GameTooltip:AddLine(tostring(it.name or "Item").."  ["..tostring(it.id or "?").."]",0.9,0.9,0.9)
                end
                if #e.items>12 then GameTooltip:AddLine("+ "..(#e.items-12).." item(ns)...",0.65,0.65,0.65) end
            else
                GameTooltip:AddLine("Registro V3 sem lista individual de IDs.",1,0.6,0.2)
            end
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave",function() GameTooltip:Hide() end)
        historyRows[i]=row
    end
end

RefreshHistory=function()
    EnsureDB(); local h=GMGearWrathDB.history
    local total=#h
    local pages=math.max(1,math.ceil(total/HISTORY_PAGE_SIZE))
    if historyPage<1 then historyPage=1 end
    if historyPage>pages then historyPage=pages end
    local first=(historyPage-1)*HISTORY_PAGE_SIZE+1
    local pageCount=math.min(HISTORY_PAGE_SIZE,math.max(0,total-first+1))
    EnsureHistoryRows(math.max(pageCount,1))
    for i,row in ipairs(historyRows) do
        local e=(i<=pageCount) and h[first+i-1] or nil
        if e then
            local status=e.status or "LEGADO"
            local col=(status=="CONCLUIDO") and "|cff63ff63" or ((status=="CANCELADO" or status=="INTERROMPIDO") and "|cffff8c69" or "|cffb8b8b8")
            local itemCount=(type(e.items)=="table") and #e.items or 0
            local undoLabel=""
            if e.undoStatus=="DESFAZER_ENVIADO_V5" then undoLabel=" | |cff63ff63DESFAZER ENVIADO|r"
            elseif e.undoStatus=="EM_ANDAMENTO_V5" then undoLabel=" | |cffffd100DESFAZENDO|r"
            elseif e.undoStatus=="AGUARDANDO_ALVO_V5" then undoLabel=" | |cffffb347AGUARDANDO ALVO|r"
            elseif e.undoStatus=="INTERROMPIDO_DESFAZER_V5" then undoLabel=" | |cffff8c69PAUSADO|r"
            elseif e.undoStatus=="V4_REFAZER_SELECIONANDO" then undoLabel=" | |cffff8c69CORRIGIR V4|r" end
            row.text:SetText(col..tostring(status).."|r  |cffffd100"..TrimText(e.target,20).."|r  "..tostring(e.class or "?").."/"..tostring(e.spec or "?").."\n|cffb8b8b8"..tostring(e.time or "?").." | "..tostring(e.view or "?").." | enviados "..tostring(e.sent or 0).."/"..tostring(e.total or 0).." | IDs salvos: "..itemCount.."|r"..undoLabel)
            row.entry=e
            local entryId=e.id
            if entryId and itemCount>0 and e.undoStatus~="DESFAZER_ENVIADO_V5" and not undoing then
                row.undo:Enable()
                if e.undoStatus=="V4_REFAZER_SELECIONANDO" then row.undo:SetText("CORRIGIR V4")
                elseif e.undoStatus=="AGUARDANDO_ALVO_V5" then row.undo:SetText("DESFAZER")
                else row.undo:SetText("DESFAZER") end
                row.undo:SetScript("OnClick",function() StartUndoById(entryId) end)
            elseif e.undoStatus=="DESFAZER_ENVIADO_V5" then
                row.undo:Disable(); row.undo:SetText("ENVIADO"); row.undo:SetScript("OnClick",nil)
            elseif undoing and activeUndoEntry==e then
                row.undo:Disable(); row.undo:SetText("REMOVENDO..."); row.undo:SetScript("OnClick",nil)
            else
                row.undo:Disable(); row.undo:SetText("SEM IDs V3"); row.undo:SetScript("OnClick",nil)
            end
            row:Show()
        else row.entry=nil; row:Hide() end
    end
    historyContent:SetHeight(math.max(1,pageCount)*60)
    pageText:SetText("Pagina "..historyPage.."/"..pages)
    if historyPage>1 and not undoing then prevPage:Enable() else prevPage:Disable() end
    if historyPage<pages and not undoing then nextPage:Enable() else nextPage:Disable() end
end

prevPage:SetScript("OnClick",function() if undoing then return end historyPage=math.max(1,historyPage-1); RefreshHistory() end)
nextPage:SetScript("OnClick",function() if undoing then return end historyPage=historyPage+1; RefreshHistory() end)

historyBtn:SetScript("OnClick",function() if historyFrame:IsShown() then historyFrame:Hide() else RefreshHistory(); historyFrame:Show() end end)

local function GetNativeHistoryStats()
    EnsureDB()
    local total,completed,undoSent=0,0,0
    local chars={}
    for _,e in ipairs(GMGearWrathDB.history or {}) do
        total=total+1
        if e.status=="CONCLUIDO" then completed=completed+1 end
        if e.undoStatus=="DESFAZER_ENVIADO_V5" or e.undoStatus=="DESFAZER_ENVIADO_V6" then undoSent=undoSent+1 end
        local key=e.targetGUID or (e.target and string.lower(tostring(e.target)))
        if key then chars[tostring(key)]=true end
    end
    local unique=0
    for _ in pairs(chars) do unique=unique+1 end
    return total,completed,undoSent,unique
end

local function OpenMainFromOptions(showHistory)
    -- Compatibilidade interna: a V7 usa Interface > AddOns como UI principal.
    if type(GMGearWrathNative_Open)=="function" then
        GMGearWrathNative_Open(showHistory and "history" or "gear")
        return
    end
    frame:Show()
    if showHistory then RefreshHistory(); historyFrame:Show() end
end

local function OpenNativeOptions(panel)
    if type(GMGearWrathNative_Open)=="function" then
        GMGearWrathNative_Open("config")
        return
    end
    Msg("Interface nativa V7 ainda nao terminou de carregar.")
end

local function RefreshNativeOptions()
    if type(GMGearWrathNative_Refresh)=="function" then GMGearWrathNative_Refresh() end
end

local function RegisterNativeOptions()
    -- A V7 registra os paineis em NativeUI.lua/XML depois que o Core terminou de carregar.
    -- Mantemos esta funcao para nao alterar o fluxo seguro de inicializacao da V6.
end

optionsBtn:SetScript("OnClick",function() if type(GMGearWrathNative_Open)=="function" then GMGearWrathNative_Open("config") else OpenNativeOptions() end end)

detectBtn:SetScript("OnClick",function()
    if sending then Msg("Cancele o envio atual antes de detectar outra classe."); return end
    local name,classToken=GetTargetInfo(); if not name then Msg("Selecione um jogador como alvo."); return end
    for i,c in ipairs(GMGW.Classes or {}) do if c.token==classToken then SelectClass(i); Msg("Classe detectada: "..c.name..". Escolha a especializacao."); return end end
    Msg("Classe do alvo nao encontrada no banco interno.")
end)


-- API interna usada exclusivamente pela interface nativa V7 (NativeUI.lua).
-- A logica de envio/desfazer continua neste Core para nao duplicar rotinas perigosas.
GMGearWrathNativeAPI = {
    version = VERSION,
    GetState = function()
        EnsureDB()
        local name,classToken,level,faction,guid=GetTargetInfo()
        local classData=selectedClassIndex and GMGW.Classes[selectedClassIndex] or nil
        local specData=(classData and selectedSpecIndex) and classData.specs[selectedSpecIndex] or nil
        local total,completed,undoSent,unique=GetNativeHistoryStats()
        return {
            target=name, targetClass=classToken, level=level, faction=faction, guid=guid,
            classIndex=selectedClassIndex, className=classData and classData.name or nil,
            specIndex=selectedSpecIndex, specName=specData and specData.name or nil,
            view=currentView, viewLabel=VIEW_LABELS[currentView] or currentView,
            sending=sending, undoing=undoing, dataHealthy=dataHealthy, dataErrors=dataErrors,
            skipEquipped=GMGearWrathDB.settings.skipEquipped and true or false,
            validated=validation~=nil, canSend=(validation and validation.plan and #validation.plan>0 and not sending and not undoing) and true or false,
            validationText=(validationText and validationText:GetText()) or "Nao validado",
            progressText=(progressText and progressText:GetText()) or "Pronto",
            historyTotal=total, historyCompleted=completed, historyUndoSent=undoSent, historyCharacters=unique,
            historyStatus=(historyStatusText and historyStatusText:GetText()) or ""
        }
    end,
    GetClasses = function() return GMGW.Classes or {} end,
    SelectClass = function(index)
        SelectClass(tonumber(index))
    end,
    SelectSpec = function(index)
        if selectedClassIndex then ShowSpec(selectedClassIndex,tonumber(index)) end
    end,
    DetectClass = function()
        if sending then Msg("Cancele o envio atual antes de detectar outra classe."); return false end
        local name,classToken=GetTargetInfo(); if not name then Msg("Selecione um jogador como alvo."); return false end
        for i,c in ipairs(GMGW.Classes or {}) do
            if c.token==classToken then SelectClass(i); Msg("Classe detectada: "..c.name..". Escolha a especializacao."); return true end
        end
        Msg("Classe do alvo nao encontrada no banco interno."); return false
    end,
    SetView = function(key)
        if sending then Msg("Cancele o envio antes de mudar de aba."); return false end
        if key~="ALL" and key~="SET" and key~="EXTRA" and key~="WEAPON" and key~="SUPPORT" then return false end
        currentView=key; InvalidateValidation("aba alterada"); SetTabState(); RefreshItems(); return true
    end,
    SetSkipEquipped = function(value)
        if sending then Msg("Nao altere esta opcao durante o envio."); return false end
        EnsureDB(); GMGearWrathDB.settings.skipEquipped=value and true or false
        if skipCheck then skipCheck:SetChecked(GMGearWrathDB.settings.skipEquipped) end
        InvalidateValidation("opcao nativa alterada"); RefreshItems(); return true
    end,
    GetItems = function()
        EnsureDB()
        local name,_,_,faction,guid=GetTargetInfo()
        local items=BuildItems(selectedSpec,faction,currentView)
        local skip=(GMGearWrathDB.settings.skipEquipped and currentView~="SUPPORT") and true or false
        local _,statuses=BuildSendPlan(items,skip,name,guid,currentView)
        local out={}
        for i,item in ipairs(items) do
            out[i]={id=item.id,name=item.name,slot=item.slot,group=item.group,qty=item.qty,copy=item.copy,status=statuses[i] or "SEND",icon=GetItemIcon(item.id)}
        end
        return out
    end,
    Validate = function() ValidateCurrent() end,
    Send = function() StartValidatedSend() end,
    Cancel = function() CancelCurrentSend() end,
    GetHistory = function(page,pageSize)
        EnsureDB(); page=math.max(1,tonumber(page) or 1); pageSize=math.max(1,math.min(20,tonumber(pageSize) or 7))
        local h=GMGearWrathDB.history or {}; local total=#h; local pages=math.max(1,math.ceil(total/pageSize))
        if page>pages then page=pages end
        local first=(page-1)*pageSize+1; local entries={}
        for i=first,math.min(total,first+pageSize-1) do entries[#entries+1]=h[i] end
        return entries,total,pages,page
    end,
    StartUndo = function(id) StartUndoById(id) end,
    CanUndoEntry = function(e)
        if not e or not e.id or type(e.items)~="table" or #e.items==0 then return false,"SEM IDS" end
        if e.undoStatus=="DESFAZER_ENVIADO_V5" then return false,"ENVIADO" end
        if undoing then return false,"AGUARDE" end
        local ok=CurrentTargetMatchesEntry(e)
        if not ok then return false,"SELECIONE ALVO" end
        return true,"DESFAZER"
    end,
    GetItemTooltipLink = function(id) return "item:"..tostring(id)..":0:0:0:0:0:0:0" end,
}

frame:SetScript("OnShow",function() RefreshTarget(); RefreshClassButtonStates(); SetTabState(); RefreshItems() end)

local eventFrame=CreateFrame("Frame"); eventFrame:RegisterEvent("ADDON_LOADED"); eventFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
eventFrame:SetScript("OnEvent",function(self,event,arg1)
    if event=="ADDON_LOADED" and arg1==ADDON_FOLDER then
        EnsureDB()
        if skipCheck then skipCheck:SetChecked(GMGearWrathDB.settings.skipEquipped and true or false) end
        for _,e in ipairs(GMGearWrathDB.history) do
            if e.status=="EM ANDAMENTO" and type(e.items)=="table" then
                e.status="INTERROMPIDO"
                e.sent=#e.items
            end
            if e.undoStatus=="EM_ANDAMENTO_V5" then
                e.undoStatus="INTERROMPIDO_DESFAZER_V5"
            end
        end
        dataHealthy,dataErrors=ValidateDataTables()
        RegisterNativeOptions()
        RefreshNativeOptions()
        if dataHealthy then Msg("V"..VERSION.." carregado. Banco interno validado. Interface > AddOns > GM Gear Wrath disponivel.")
        else
            Msg("ERRO: banco interno reprovado; envios foram bloqueados. Total: "..#dataErrors)
            for i=1,math.min(#dataErrors,8) do Msg(" - "..dataErrors[i]) end
        end
    elseif event=="PLAYER_TARGET_CHANGED" then
        if not sending then InvalidateValidation("alvo alterado") end
        if frame:IsShown() then RefreshTarget() end
        if optionsPanel and optionsPanel:IsShown() then RefreshNativeOptions() end
    end
end)

SLASH_GMGEARWRATH1="/gmgear"; SLASH_GMGEARWRATH2="/wrathgear"
SlashCmdList["GMGEARWRATH"]=function(msg)
    local cmd=string.lower(TrimText(msg or "",64))
    cmd=string.gsub(cmd,"^%s+",""); cmd=string.gsub(cmd,"%s+$","")
    if type(GMGearWrathNative_Open)=="function" then
        if cmd=="history" or cmd=="historico" then GMGearWrathNative_Open("history")
        elseif cmd=="options" or cmd=="option" or cmd=="config" or cmd=="configuracoes" then GMGearWrathNative_Open("config")
        else GMGearWrathNative_Open("gear") end
        return
    end
    -- fallback apenas se a UI nativa nao carregou por algum motivo
    if cmd=="history" or cmd=="historico" then OpenMainFromOptions(true)
    else if frame:IsShown() then frame:Hide() else frame:Show() end end
end

