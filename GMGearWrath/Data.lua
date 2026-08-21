GMGW = GMGW or {}

-- GM Gear Wrath V3
-- WoW 3.3.5a / Interface 30300
-- Usa CLASS TOKENS oficiais do cliente (WARRIOR, PALADIN, etc.), nunca IDs numericos de classe.
-- A tabela foi separada em: set principal, off-pieces/acessorios e armas/relics.

local function I(id, name, slot, qty)
    return { id = id, name = name, slot = slot, qty = qty or 1 }
end

GMGW.Sets = {
    DK_DREAD = { class="DEATHKNIGHT", label="Dreadplate", items={
        I(51413,"Wrathful Gladiator's Dreadplate Chestpiece","Peito"),
        I(51414,"Wrathful Gladiator's Dreadplate Gauntlets","Luvas"),
        I(51415,"Wrathful Gladiator's Dreadplate Helm","Cabeca"),
        I(51416,"Wrathful Gladiator's Dreadplate Legguards","Pernas"),
        I(51418,"Wrathful Gladiator's Dreadplate Shoulders","Ombros"),
    }},
    DRUID_KODO = { class="DRUID", label="Kodohide (Restoration)", items={
        I(51419,"Wrathful Gladiator's Kodohide Robes","Peito"), I(51420,"Wrathful Gladiator's Kodohide Gloves","Luvas"),
        I(51421,"Wrathful Gladiator's Kodohide Helm","Cabeca"), I(51422,"Wrathful Gladiator's Kodohide Legguards","Pernas"),
        I(51424,"Wrathful Gladiator's Kodohide Spaulders","Ombros"),
    }},
    DRUID_DRAGON = { class="DRUID", label="Dragonhide (Feral)", items={
        I(51425,"Wrathful Gladiator's Dragonhide Robes","Peito"), I(51426,"Wrathful Gladiator's Dragonhide Gloves","Luvas"),
        I(51427,"Wrathful Gladiator's Dragonhide Helm","Cabeca"), I(51428,"Wrathful Gladiator's Dragonhide Legguards","Pernas"),
        I(51430,"Wrathful Gladiator's Dragonhide Spaulders","Ombros"),
    }},
    DRUID_WYRM = { class="DRUID", label="Wyrmhide (Balance)", items={
        I(51433,"Wrathful Gladiator's Wyrmhide Robes","Peito"), I(51434,"Wrathful Gladiator's Wyrmhide Gloves","Luvas"),
        I(51435,"Wrathful Gladiator's Wyrmhide Helm","Cabeca"), I(51436,"Wrathful Gladiator's Wyrmhide Legguards","Pernas"),
        I(51438,"Wrathful Gladiator's Wyrmhide Spaulders","Ombros"),
    }},
    HUNTER_CHAIN = { class="HUNTER", label="Chain", items={
        I(51458,"Wrathful Gladiator's Chain Armor","Peito"), I(51459,"Wrathful Gladiator's Chain Gauntlets","Luvas"),
        I(51460,"Wrathful Gladiator's Chain Helm","Cabeca"), I(51461,"Wrathful Gladiator's Chain Leggings","Pernas"),
        I(51462,"Wrathful Gladiator's Chain Spaulders","Ombros"),
    }},
    MAGE_SILK = { class="MAGE", label="Silk", items={
        I(51463,"Wrathful Gladiator's Silk Raiment","Peito"), I(51464,"Wrathful Gladiator's Silk Handguards","Luvas"),
        I(51465,"Wrathful Gladiator's Silk Cowl","Cabeca"), I(51466,"Wrathful Gladiator's Silk Trousers","Pernas"),
        I(51467,"Wrathful Gladiator's Silk Amice","Ombros"),
    }},
    PAL_HOLY = { class="PALADIN", label="Ornamented (Holy)", items={
        I(51468,"Wrathful Gladiator's Ornamented Chestguard","Peito"), I(51469,"Wrathful Gladiator's Ornamented Gloves","Luvas"),
        I(51470,"Wrathful Gladiator's Ornamented Headcover","Cabeca"), I(51471,"Wrathful Gladiator's Ornamented Legplates","Pernas"),
        I(51473,"Wrathful Gladiator's Ornamented Spaulders","Ombros"),
    }},
    PAL_SCALED = { class="PALADIN", label="Scaled (Ret/Prot)", items={
        I(51474,"Wrathful Gladiator's Scaled Chestpiece","Peito"), I(51475,"Wrathful Gladiator's Scaled Gauntlets","Luvas"),
        I(51476,"Wrathful Gladiator's Scaled Helm","Cabeca"), I(51477,"Wrathful Gladiator's Scaled Legguards","Pernas"),
        I(51479,"Wrathful Gladiator's Scaled Shoulders","Ombros"),
    }},
    PRIEST_MOON = { class="PRIEST", label="Mooncloth (Disc/Holy)", items={
        I(51482,"Wrathful Gladiator's Mooncloth Robe","Peito"), I(51483,"Wrathful Gladiator's Mooncloth Gloves","Luvas"),
        I(51484,"Wrathful Gladiator's Mooncloth Hood","Cabeca"), I(51485,"Wrathful Gladiator's Mooncloth Leggings","Pernas"),
        I(51486,"Wrathful Gladiator's Mooncloth Mantle","Ombros"),
    }},
    PRIEST_SATIN = { class="PRIEST", label="Satin (Shadow)", items={
        I(51487,"Wrathful Gladiator's Satin Robe","Peito"), I(51488,"Wrathful Gladiator's Satin Gloves","Luvas"),
        I(51489,"Wrathful Gladiator's Satin Hood","Cabeca"), I(51490,"Wrathful Gladiator's Satin Leggings","Pernas"),
        I(51491,"Wrathful Gladiator's Satin Mantle","Ombros"),
    }},
    ROGUE_LEATHER = { class="ROGUE", label="Leather", items={
        I(51492,"Wrathful Gladiator's Leather Tunic","Peito"), I(51493,"Wrathful Gladiator's Leather Gloves","Luvas"),
        I(51494,"Wrathful Gladiator's Leather Helm","Cabeca"), I(51495,"Wrathful Gladiator's Leather Legguards","Pernas"),
        I(51496,"Wrathful Gladiator's Leather Spaulders","Ombros"),
    }},
    SHAMAN_RING = { class="SHAMAN", label="Ringmail (Restoration)", items={
        I(51497,"Wrathful Gladiator's Ringmail Armor","Peito"), I(51498,"Wrathful Gladiator's Ringmail Gauntlets","Luvas"),
        I(51499,"Wrathful Gladiator's Ringmail Helm","Cabeca"), I(51500,"Wrathful Gladiator's Ringmail Leggings","Pernas"),
        I(51502,"Wrathful Gladiator's Ringmail Spaulders","Ombros"),
    }},
    SHAMAN_LINKED = { class="SHAMAN", label="Linked (Enhancement)", items={
        I(51503,"Wrathful Gladiator's Linked Armor","Peito"), I(51504,"Wrathful Gladiator's Linked Gauntlets","Luvas"),
        I(51505,"Wrathful Gladiator's Linked Helm","Cabeca"), I(51506,"Wrathful Gladiator's Linked Leggings","Pernas"),
        I(51508,"Wrathful Gladiator's Linked Spaulders","Ombros"),
    }},
    SHAMAN_MAIL = { class="SHAMAN", label="Mail (Elemental)", items={
        I(51509,"Wrathful Gladiator's Mail Armor","Peito"), I(51510,"Wrathful Gladiator's Mail Gauntlets","Luvas"),
        I(51511,"Wrathful Gladiator's Mail Helm","Cabeca"), I(51512,"Wrathful Gladiator's Mail Leggings","Pernas"),
        I(51514,"Wrathful Gladiator's Mail Spaulders","Ombros"),
    }},
    WARLOCK_FEL = { class="WARLOCK", label="Felweave", items={
        I(51536,"Wrathful Gladiator's Felweave Raiment","Peito"), I(51537,"Wrathful Gladiator's Felweave Handguards","Luvas"),
        I(51538,"Wrathful Gladiator's Felweave Cowl","Cabeca"), I(51539,"Wrathful Gladiator's Felweave Trousers","Pernas"),
        I(51540,"Wrathful Gladiator's Felweave Amice","Ombros"),
    }},
    WARRIOR_PLATE = { class="WARRIOR", label="Plate", items={
        I(51541,"Wrathful Gladiator's Plate Chestpiece","Peito"), I(51542,"Wrathful Gladiator's Plate Gauntlets","Luvas"),
        I(51543,"Wrathful Gladiator's Plate Helm","Cabeca"), I(51544,"Wrathful Gladiator's Plate Legguards","Pernas"),
        I(51545,"Wrathful Gladiator's Plate Shoulders","Ombros"),
    }},
}

-- OFF-PIECES / ACESSORIOS
GMGW.AccessoryProfiles = {
    PLATE_MELEE = { label="Plate fisico / Triumph", items={
        I(51364,"Wrathful Gladiator's Bracers of Triumph","Bracelete"), I(51362,"Wrathful Gladiator's Girdle of Triumph","Cinto"),
        I(51363,"Wrathful Gladiator's Greaves of Triumph","Botas"), I(51355,"Wrathful Gladiator's Pendant of Triumph","Colar"),
        I(51354,"Wrathful Gladiator's Cloak of Triumph","Capa"), I(51358,"Wrathful Gladiator's Band of Triumph","Anel"),
    }},
    PLATE_MELEE_HIT = { label="Plate fisico / Hit", items={
        I(51364,"Wrathful Gladiator's Bracers of Triumph","Bracelete"), I(51362,"Wrathful Gladiator's Girdle of Triumph","Cinto"),
        I(51363,"Wrathful Gladiator's Greaves of Triumph","Botas"), I(51357,"Wrathful Gladiator's Pendant of Victory","Colar"),
        I(51356,"Wrathful Gladiator's Cloak of Victory","Capa"), I(51358,"Wrathful Gladiator's Band of Triumph","Anel"),
    }},
    PLATE_HOLY = { label="Plate healer / Salvation", items={
        I(51361,"Wrathful Gladiator's Bracers of Salvation","Bracelete"), I(51359,"Wrathful Gladiator's Girdle of Salvation","Cinto"),
        I(51360,"Wrathful Gladiator's Greaves of Salvation","Botas"), I(51347,"Wrathful Gladiator's Pendant of Salvation","Colar"),
        I(51346,"Wrathful Gladiator's Cloak of Salvation","Capa"), I(51336,"Wrathful Gladiator's Band of Dominance","Anel"),
    }},
    MAIL_MELEE = { label="Mail fisico / Triumph", items={
        I(51352,"Wrathful Gladiator's Wristguards of Triumph","Bracelete"), I(51350,"Wrathful Gladiator's Waistguard of Triumph","Cinto"),
        I(51351,"Wrathful Gladiator's Sabatons of Triumph","Botas"), I(51357,"Wrathful Gladiator's Pendant of Victory","Colar"),
        I(51356,"Wrathful Gladiator's Cloak of Victory","Capa"), I(51358,"Wrathful Gladiator's Band of Triumph","Anel"),
    }},
    MAIL_CASTER = { label="Mail caster / Dominance", items={
        I(51376,"Wrathful Gladiator's Wristguards of Dominance","Bracelete"), I(51374,"Wrathful Gladiator's Waistguard of Dominance","Cinto"),
        I(51375,"Wrathful Gladiator's Sabatons of Dominance","Botas"), I(51333,"Wrathful Gladiator's Pendant of Subjugation","Colar"),
        I(51332,"Wrathful Gladiator's Cloak of Subjugation","Capa"), I(51336,"Wrathful Gladiator's Band of Dominance","Anel"),
    }},
    MAIL_HEAL = { label="Mail healer / Salvation", items={
        I(51373,"Wrathful Gladiator's Wristguards of Salvation","Bracelete"), I(51371,"Wrathful Gladiator's Waistguard of Salvation","Cinto"),
        I(51372,"Wrathful Gladiator's Sabatons of Salvation","Botas"), I(51347,"Wrathful Gladiator's Pendant of Salvation","Colar"),
        I(51346,"Wrathful Gladiator's Cloak of Salvation","Capa"), I(51336,"Wrathful Gladiator's Band of Dominance","Anel"),
    }},
    LEATHER_MELEE = { label="Leather fisico / Triumph", items={
        I(51370,"Wrathful Gladiator's Armwraps of Triumph","Bracelete"), I(51368,"Wrathful Gladiator's Belt of Triumph","Cinto"),
        I(51369,"Wrathful Gladiator's Boots of Triumph","Botas"), I(51355,"Wrathful Gladiator's Pendant of Triumph","Colar"),
        I(51354,"Wrathful Gladiator's Cloak of Triumph","Capa"), I(51358,"Wrathful Gladiator's Band of Triumph","Anel"),
    }},
    LEATHER_CASTER = { label="Leather caster / Dominance", items={
        I(51345,"Wrathful Gladiator's Armwraps of Dominance","Bracelete"), I(51343,"Wrathful Gladiator's Belt of Dominance","Cinto"),
        I(51344,"Wrathful Gladiator's Boots of Dominance","Botas"), I(51333,"Wrathful Gladiator's Pendant of Subjugation","Colar"),
        I(51332,"Wrathful Gladiator's Cloak of Subjugation","Capa"), I(51336,"Wrathful Gladiator's Band of Dominance","Anel"),
    }},
    LEATHER_HEAL = { label="Leather healer / Salvation", items={
        I(51342,"Wrathful Gladiator's Armwraps of Salvation","Bracelete"), I(51340,"Wrathful Gladiator's Belt of Salvation","Cinto"),
        I(51341,"Wrathful Gladiator's Boots of Salvation","Botas"), I(51349,"Wrathful Gladiator's Pendant of Deliverance","Colar"),
        I(51348,"Wrathful Gladiator's Cloak of Deliverance","Capa"), I(51336,"Wrathful Gladiator's Band of Dominance","Anel"),
    }},
    CLOTH_HASTE = { label="Cloth caster / Alacrity", items={
        I(51339,"Wrathful Gladiator's Cuffs of Alacrity","Bracelete"), I(51337,"Wrathful Gladiator's Cord of Alacrity","Cinto"),
        I(51338,"Wrathful Gladiator's Treads of Alacrity","Botas"), I(51333,"Wrathful Gladiator's Pendant of Subjugation","Colar"),
        I(51332,"Wrathful Gladiator's Cloak of Subjugation","Capa"), I(51336,"Wrathful Gladiator's Band of Dominance","Anel"),
    }},
    CLOTH_CRIT = { label="Cloth caster / Dominance", items={
        I(51329,"Wrathful Gladiator's Cuffs of Dominance","Bracelete"), I(51327,"Wrathful Gladiator's Cord of Dominance","Cinto"),
        I(51328,"Wrathful Gladiator's Treads of Dominance","Botas"), I(51331,"Wrathful Gladiator's Pendant of Dominance","Colar"),
        I(51330,"Wrathful Gladiator's Cloak of Dominance","Capa"), I(51336,"Wrathful Gladiator's Band of Dominance","Anel"),
    }},
    CLOTH_HEAL = { label="Cloth healer / Salvation", items={
        I(51367,"Wrathful Gladiator's Cuffs of Salvation","Bracelete"), I(51365,"Wrathful Gladiator's Cord of Salvation","Cinto"),
        I(51366,"Wrathful Gladiator's Treads of Salvation","Botas"), I(51349,"Wrathful Gladiator's Pendant of Deliverance","Colar"),
        I(51348,"Wrathful Gladiator's Cloak of Deliverance","Capa"), I(51336,"Wrathful Gladiator's Band of Dominance","Anel"),
    }},
}

-- ARMAS / RELICS. Sao escolhas padrao e seguras para a classe/spec; nao sao declaradas como BiS universal.
GMGW.WeaponProfiles = {
    DK_2H = { label="2H + Sigil", items={ I(51392,"Wrathful Gladiator's Greatsword","Arma 2M"), I(51417,"Wrathful Gladiator's Sigil of Strife","Relic") }},
    DK_DW = { label="Dual Wield + Sigil", items={ I(51515,"Wrathful Gladiator's Cleaver","Mao principal"), I(51525,"Wrathful Gladiator's Chopper","Mao secundaria"), I(51417,"Wrathful Gladiator's Sigil of Strife","Relic") }},
    DRUID_FERAL = { label="Feral Staff + Idol", items={ I(51431,"Wrathful Gladiator's Staff","Cajado"), I(51429,"Wrathful Gladiator's Idol of Resolve","Relic") }},
    DRUID_BALANCE = { label="Caster + Idol", items={ I(51406,"Wrathful Gladiator's Blade of Alacrity","Mao principal"), I(51407,"Wrathful Gladiator's Compendium","Mao secundaria"), I(51437,"Wrathful Gladiator's Idol of Steadfastness","Relic") }},
    DRUID_RESTO = { label="Healer + Idol", items={ I(51453,"Wrathful Gladiator's Gavel","Mao principal"), I(51407,"Wrathful Gladiator's Compendium","Mao secundaria"), I(51423,"Wrathful Gladiator's Idol of Tenacity","Relic") }},
    HUNTER = { label="Pike + Longbow", items={ I(51480,"Wrathful Gladiator's Pike","Arma 2M"), I(51394,"Wrathful Gladiator's Longbow","Distancia") }},
    CASTER_HASTE = { label="Caster haste", items={ I(51406,"Wrathful Gladiator's Blade of Alacrity","Mao principal"), I(51407,"Wrathful Gladiator's Compendium","Mao secundaria"), I(51451,"Wrathful Gladiator's Wand of Alacrity","Varinha") }},
    CASTER_CRIT = { label="Caster crit", items={ I(51397,"Wrathful Gladiator's Spellblade","Mao principal"), I(51396,"Wrathful Gladiator's Endgame","Mao secundaria"), I(51410,"Wrathful Gladiator's Touch of Defeat","Varinha") }},
    PRIEST_HEAL = { label="Priest healer", items={ I(51453,"Wrathful Gladiator's Gavel","Mao principal"), I(51407,"Wrathful Gladiator's Compendium","Mao secundaria"), I(51532,"Wrathful Gladiator's Baton of Light","Varinha") }},
    PAL_HOLY = { label="Holy mace + shield + libram", items={ I(51453,"Wrathful Gladiator's Gavel","Mao principal"), I(51455,"Wrathful Gladiator's Redoubt","Escudo"), I(51472,"Wrathful Gladiator's Libram of Justice","Relic") }},
    PAL_RET = { label="2H + Libram", items={ I(51392,"Wrathful Gladiator's Greatsword","Arma 2M"), I(51478,"Wrathful Gladiator's Libram of Fortitude","Relic") }},
    PAL_PROT = { label="1H + Shield Wall", items={ I(51515,"Wrathful Gladiator's Cleaver","Mao principal"), I(51533,"Wrathful Gladiator's Shield Wall","Escudo") }},
    ROGUE_ASSA = { label="Daggers + Thrown", items={ I(51517,"Wrathful Gladiator's Shanker","Mao principal"), I(51527,"Wrathful Gladiator's Mutilator","Mao secundaria"), I(51535,"Wrathful Gladiator's War Edge","Arremesso") }},
    ROGUE_COMBAT = { label="Swords + Thrown", items={ I(51521,"Wrathful Gladiator's Slicer","Mao principal"), I(51447,"Wrathful Gladiator's Quickblade","Mao secundaria"), I(51535,"Wrathful Gladiator's War Edge","Arremesso") }},
    ROGUE_SUB = { label="Daggers + Thrown", items={ I(51517,"Wrathful Gladiator's Shanker","Mao principal"), I(51441,"Wrathful Gladiator's Shiv","Mao secundaria"), I(51535,"Wrathful Gladiator's War Edge","Arremesso") }},
    SHAMAN_ELE = { label="Caster + Shield + Totem", items={ I(51406,"Wrathful Gladiator's Blade of Alacrity","Mao principal"), I(51452,"Wrathful Gladiator's Barrier","Escudo"), I(51513,"Wrathful Gladiator's Totem of Survival","Relic") }},
    SHAMAN_ENH = { label="Dual wield + Totem", items={ I(51523,"Wrathful Gladiator's Right Ripper","Mao principal"), I(51530,"Wrathful Gladiator's Left Render","Mao secundaria"), I(51507,"Wrathful Gladiator's Totem of Indomitability","Relic") }},
    SHAMAN_RESTO = { label="Healer + Shield + Totem", items={ I(51453,"Wrathful Gladiator's Gavel","Mao principal"), I(51455,"Wrathful Gladiator's Redoubt","Escudo"), I(51501,"Wrathful Gladiator's Totem of the Third Wind","Relic") }},
    WARRIOR_ARMS = { label="2H + Thrown", items={ I(51392,"Wrathful Gladiator's Greatsword","Arma 2M"), I(51535,"Wrathful Gladiator's War Edge","Arremesso") }},
    WARRIOR_FURY = { label="Titan's Grip + Thrown", items={ I(51392,"Wrathful Gladiator's Greatsword","Arma 2M #1"), I(51392,"Wrathful Gladiator's Greatsword","Arma 2M #2"), I(51535,"Wrathful Gladiator's War Edge","Arremesso") }},
    WARRIOR_PROT = { label="1H + Shield Wall + Thrown", items={ I(51515,"Wrathful Gladiator's Cleaver","Mao principal"), I(51533,"Wrathful Gladiator's Shield Wall","Escudo"), I(51535,"Wrathful Gladiator's War Edge","Arremesso") }},
}

GMGW.Classes = {
    { token="DEATHKNIGHT", name="Death Knight", specs={
        {name="Blood", set="DK_DREAD", accessories="PLATE_MELEE", weapons="DK_2H", support="STR_DK"},
        {name="Frost", set="DK_DREAD", accessories="PLATE_MELEE_HIT", weapons="DK_DW", support="STR_DK"},
        {name="Unholy", set="DK_DREAD", accessories="PLATE_MELEE", weapons="DK_2H", support="STR_DK"},
    }},
    { token="DRUID", name="Druid", specs={
        {name="Balance", set="DRUID_WYRM", accessories="LEATHER_CASTER", weapons="DRUID_BALANCE", support="CASTER"},
        {name="Feral", set="DRUID_DRAGON", accessories="LEATHER_MELEE", weapons="DRUID_FERAL", support="AGI_1"},
        {name="Restoration", set="DRUID_KODO", accessories="LEATHER_HEAL", weapons="DRUID_RESTO", support="HEALER"},
    }},
    { token="HUNTER", name="Hunter", specs={
        {name="Beast Mastery", set="HUNTER_CHAIN", accessories="MAIL_MELEE", weapons="HUNTER", support="AGI_HUNTER"},
        {name="Marksmanship", set="HUNTER_CHAIN", accessories="MAIL_MELEE", weapons="HUNTER", support="AGI_HUNTER"},
        {name="Survival", set="HUNTER_CHAIN", accessories="MAIL_MELEE", weapons="HUNTER", support="AGI_HUNTER"},
    }},
    { token="MAGE", name="Mage", specs={
        {name="Arcane", set="MAGE_SILK", accessories="CLOTH_HASTE", weapons="CASTER_HASTE", support="CASTER"},
        {name="Fire", set="MAGE_SILK", accessories="CLOTH_CRIT", weapons="CASTER_CRIT", support="CASTER"},
        {name="Frost", set="MAGE_SILK", accessories="CLOTH_HASTE", weapons="CASTER_HASTE", support="CASTER"},
    }},
    { token="PALADIN", name="Paladin", specs={
        {name="Holy", set="PAL_HOLY", accessories="PLATE_HOLY", weapons="PAL_HOLY", support="HEALER"},
        {name="Protection", set="PAL_SCALED", accessories="PLATE_MELEE_HIT", weapons="PAL_PROT", support="STR_1"},
        {name="Retribution", set="PAL_SCALED", accessories="PLATE_MELEE_HIT", weapons="PAL_RET", support="STR_1"},
    }},
    { token="PRIEST", name="Priest", specs={
        {name="Discipline", set="PRIEST_MOON", accessories="CLOTH_HEAL", weapons="PRIEST_HEAL", support="HEALER"},
        {name="Holy", set="PRIEST_MOON", accessories="CLOTH_HEAL", weapons="PRIEST_HEAL", support="HEALER"},
        {name="Shadow", set="PRIEST_SATIN", accessories="CLOTH_HASTE", weapons="CASTER_HASTE", support="CASTER"},
    }},
    { token="ROGUE", name="Rogue", specs={
        {name="Assassination", set="ROGUE_LEATHER", accessories="LEATHER_MELEE", weapons="ROGUE_ASSA", support="AGI_DW"},
        {name="Combat", set="ROGUE_LEATHER", accessories="LEATHER_MELEE", weapons="ROGUE_COMBAT", support="AGI_DW"},
        {name="Subtlety", set="ROGUE_LEATHER", accessories="LEATHER_MELEE", weapons="ROGUE_SUB", support="AGI_DW"},
    }},
    { token="SHAMAN", name="Shaman", specs={
        {name="Elemental", set="SHAMAN_MAIL", accessories="MAIL_CASTER", weapons="SHAMAN_ELE", support="CASTER"},
        {name="Enhancement", set="SHAMAN_LINKED", accessories="MAIL_MELEE", weapons="SHAMAN_ENH", support="AGI_DW"},
        {name="Restoration", set="SHAMAN_RING", accessories="MAIL_HEAL", weapons="SHAMAN_RESTO", support="HEALER"},
    }},
    { token="WARLOCK", name="Warlock", specs={
        {name="Affliction", set="WARLOCK_FEL", accessories="CLOTH_HASTE", weapons="CASTER_HASTE", support="CASTER"},
        {name="Demonology", set="WARLOCK_FEL", accessories="CLOTH_CRIT", weapons="CASTER_CRIT", support="CASTER"},
        {name="Destruction", set="WARLOCK_FEL", accessories="CLOTH_HASTE", weapons="CASTER_HASTE", support="CASTER"},
    }},
    { token="WARRIOR", name="Warrior", specs={
        {name="Arms", set="WARRIOR_PLATE", accessories="PLATE_MELEE", weapons="WARRIOR_ARMS", support="STR_1"},
        {name="Fury", set="WARRIOR_PLATE", accessories="PLATE_MELEE", weapons="WARRIOR_FURY", support="STR_DW"},
        {name="Protection", set="WARRIOR_PLATE", accessories="PLATE_MELEE_HIT", weapons="WARRIOR_PROT", support="STR_1"},
    }},
}

GMGW.FactionTrinkets = {
    Alliance = I(51377,"Medallion of the Alliance","Trinket PvP"),
    Horde = I(51378,"Medallion of the Horde","Trinket PvP"),
}


-- Pacotes opcionais de preparacao PvP.
-- NAO entram no Kit Completo: aparecem apenas na aba Gemas/Encantos.
-- Sao pacotes-base para facilitar o trabalho do GM; o jogador ainda escolhe onde aplicar/socketar.
GMGW.SupportProfiles = {
    STR_1 = { label="Forca / 1 arma", items={
        I(41398,"Relentless Earthsiege Diamond","Meta",1),
        I(40111,"Bold Cardinal Ruby","Gema Forca",10),
        I(40127,"Mystic King's Amber","Gema Resiliencia",4),
        I(49110,"Nightmare Tear","Gema Prismatica",1),
        I(44465,"Scroll of Enchant Chest - Powerful Stats","Encanto Peito",1),
        I(44815,"Scroll of Enchant Bracers - Greater Assault","Encanto Bracelete",1),
        I(44458,"Scroll of Enchant Gloves - Crusher","Encanto Luvas",1),
        I(39006,"Scroll of Enchant Boots - Tuskarr's Vitality","Encanto Botas",1),
        I(44493,"Scroll of Enchant Weapon - Berserking","Encanto Arma",1),
    }},
    STR_DW = { label="Forca / duas armas", items={
        I(41398,"Relentless Earthsiege Diamond","Meta",1),
        I(40111,"Bold Cardinal Ruby","Gema Forca",10),
        I(40127,"Mystic King's Amber","Gema Resiliencia",4),
        I(49110,"Nightmare Tear","Gema Prismatica",1),
        I(44465,"Scroll of Enchant Chest - Powerful Stats","Encanto Peito",1),
        I(44815,"Scroll of Enchant Bracers - Greater Assault","Encanto Bracelete",1),
        I(44458,"Scroll of Enchant Gloves - Crusher","Encanto Luvas",1),
        I(39006,"Scroll of Enchant Boots - Tuskarr's Vitality","Encanto Botas",1),
        I(44493,"Scroll of Enchant Weapon - Berserking","Encanto Arma",2),
    }},
    STR_DK = { label="Death Knight / Runeforging", items={
        I(41398,"Relentless Earthsiege Diamond","Meta",1),
        I(40111,"Bold Cardinal Ruby","Gema Forca",10),
        I(40127,"Mystic King's Amber","Gema Resiliencia",4),
        I(49110,"Nightmare Tear","Gema Prismatica",1),
        I(44465,"Scroll of Enchant Chest - Powerful Stats","Encanto Peito",1),
        I(44815,"Scroll of Enchant Bracers - Greater Assault","Encanto Bracelete",1),
        I(44458,"Scroll of Enchant Gloves - Crusher","Encanto Luvas",1),
        I(39006,"Scroll of Enchant Boots - Tuskarr's Vitality","Encanto Botas",1),
    }},
    AGI_1 = { label="Agilidade / uma arma", items={
        I(41398,"Relentless Earthsiege Diamond","Meta",1),
        I(40112,"Delicate Cardinal Ruby","Gema Agilidade",10),
        I(40127,"Mystic King's Amber","Gema Resiliencia",4),
        I(49110,"Nightmare Tear","Gema Prismatica",1),
        I(44457,"Scroll of Enchant Cloak - Major Agility","Encanto Capa",1),
        I(44465,"Scroll of Enchant Chest - Powerful Stats","Encanto Peito",1),
        I(44815,"Scroll of Enchant Bracers - Greater Assault","Encanto Bracelete",1),
        I(38967,"Scroll of Enchant Gloves - Major Agility","Encanto Luvas",1),
        I(39006,"Scroll of Enchant Boots - Tuskarr's Vitality","Encanto Botas",1),
        I(44493,"Scroll of Enchant Weapon - Berserking","Encanto Arma",1),
    }},
    AGI_DW = { label="Agilidade / duas armas", items={
        I(41398,"Relentless Earthsiege Diamond","Meta",1),
        I(40112,"Delicate Cardinal Ruby","Gema Agilidade",10),
        I(40127,"Mystic King's Amber","Gema Resiliencia",4),
        I(49110,"Nightmare Tear","Gema Prismatica",1),
        I(44457,"Scroll of Enchant Cloak - Major Agility","Encanto Capa",1),
        I(44465,"Scroll of Enchant Chest - Powerful Stats","Encanto Peito",1),
        I(44815,"Scroll of Enchant Bracers - Greater Assault","Encanto Bracelete",1),
        I(38967,"Scroll of Enchant Gloves - Major Agility","Encanto Luvas",1),
        I(39006,"Scroll of Enchant Boots - Tuskarr's Vitality","Encanto Botas",1),
        I(44493,"Scroll of Enchant Weapon - Berserking","Encanto Arma",2),
    }},
    AGI_HUNTER = { label="Hunter / Agilidade", items={
        I(41398,"Relentless Earthsiege Diamond","Meta",1),
        I(40112,"Delicate Cardinal Ruby","Gema Agilidade",10),
        I(40127,"Mystic King's Amber","Gema Resiliencia",4),
        I(49110,"Nightmare Tear","Gema Prismatica",1),
        I(44457,"Scroll of Enchant Cloak - Major Agility","Encanto Capa",1),
        I(44465,"Scroll of Enchant Chest - Powerful Stats","Encanto Peito",1),
        I(44815,"Scroll of Enchant Bracers - Greater Assault","Encanto Bracelete",1),
        I(38967,"Scroll of Enchant Gloves - Major Agility","Encanto Luvas",1),
        I(39006,"Scroll of Enchant Boots - Tuskarr's Vitality","Encanto Botas",1),
    }},
    CASTER = { label="Caster PvP", items={
        I(41285,"Chaotic Skyflare Diamond","Meta",1),
        I(40113,"Runed Cardinal Ruby","Gema Spell Power",10),
        I(40127,"Mystic King's Amber","Gema Resiliencia",4),
        I(40122,"Stormy Majestic Zircon","Gema Spell Penetration",4),
        I(49110,"Nightmare Tear","Gema Prismatica",1),
        I(38973,"Scroll of Enchant Cloak - Spell Piercing","Encanto Capa",1),
        I(44465,"Scroll of Enchant Chest - Powerful Stats","Encanto Peito",1),
        I(44470,"Scroll of Enchant Bracer - Superior Spellpower","Encanto Bracelete",1),
        I(38979,"Scroll of Enchant Gloves - Exceptional Spellpower","Encanto Luvas",1),
        I(39006,"Scroll of Enchant Boots - Tuskarr's Vitality","Encanto Botas",1),
        I(43987,"Scroll of Enchant Weapon - Black Magic","Encanto Arma",1),
    }},
    HEALER = { label="Healer PvP", items={
        I(41401,"Insightful Earthsiege Diamond","Meta",1),
        I(40113,"Runed Cardinal Ruby","Gema Spell Power",8),
        I(40127,"Mystic King's Amber","Gema Resiliencia",6),
        I(49110,"Nightmare Tear","Gema Prismatica",1),
        I(44465,"Scroll of Enchant Chest - Powerful Stats","Encanto Peito",1),
        I(44470,"Scroll of Enchant Bracer - Superior Spellpower","Encanto Bracelete",1),
        I(38979,"Scroll of Enchant Gloves - Exceptional Spellpower","Encanto Luvas",1),
        I(39006,"Scroll of Enchant Boots - Tuskarr's Vitality","Encanto Botas",1),
        I(44467,"Scroll of Enchant Weapon - Mighty Spellpower","Encanto Arma",1),
    }},
}
