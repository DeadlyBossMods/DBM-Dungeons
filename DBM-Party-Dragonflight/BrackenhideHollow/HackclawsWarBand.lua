local mod	= DBM:NewMod(2471, "DBM-Party-Dragonflight", 1, 1196)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(186122, 186124, 186125)
mod:SetEncounterID(2570)
mod:SetBossHPInfoToHighest()
mod:SetHotfixNoticeRev(20221205000000)
--mod:SetMinSyncRevision(20211203000000)
--mod.respawnTime = 29

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 381694 378029 381470 377950 378208",
	"SPELL_CAST_SUCCESS 377965",
	"SPELL_AURA_APPLIED 381461 381835 381835 377844 381387 381379 378229 381466",
	"UNIT_DIED"
)

--TODO, two version of decayed senses, which used? Both?
--TODO, add https://www.wowhead.com/beta/spell=378155/earth-bolt ?
--TODO, Target scan mark of butchery? no debuff
--[[
(ability.id = 381694 or ability.id = 378029 or ability.id = 381470 or ability.id = 377950 or ability.id = 378208) and type = "begincast"
 or ability.id = 377965 and type = "cast"
 or (ability.id = 381461 or ability.id = 381835) and type = "applydebuff"
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
--]]
--Rira Hackclaw
mod:AddTimerLine(DBM:EJ_GetSectionInfo(24732))
local warnSavageCharge							= mod:Warning({type = "target", spellId = 381461, color = 3, noFilter = true, legacyOption = "announce381461target"})
--Regular Warnings
local warnBladestorm							= mod:Warning({type = "target", spellId = 377827, color = 2, noFilter = true, legacyOption = "announce377827target"})

--Special Warnings
local warnSavageChargeYou						= mod:Warning({type = "you", spellId = 381461, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn381461you"})
local yellSavageCharge							= mod:NewYell(381461)
local warnSavageChargeSoak						= mod:Warning({type = "soak", spellId = 381461, color = 1, special = true, voiceVersion = 2, voice = "helpsoak", legacyOption = "SpecWarn381461target"})
local warnBladestormYou						= mod:Warning({type = "you", spellId = 377827, color = 1, special = true, voiceVersion = 2, voice = "whirlwind", legacyOption = "SpecWarn377827you"})

local timerSavageChargeCD						= mod:NewCDTimer(59.4, 381461, nil, nil, nil, 3, nil, DBM_COMMON_L.TANK_ICON)
local timerBladestormCD							= mod:NewCDTimer(59.4, 377827, nil, nil, nil, 3)
--Gashtooth
mod:AddTimerLine(DBM:EJ_GetSectionInfo(24733))
--Regular Warnings
local warnMarkedforButchery						= mod:Warning({type = "targetcount", spellId = 378229, color = 3, optionDefault = "Healer", noFilter = true, legacyOption = "announce378229targetcount"})

--Special Warnings
local warnDecayedSenses						= mod:Warning({type = "dispel", spellId = 381379, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn381379dispel"})
local warnGashFrenzy						= mod:Warning({type = "count", spellId = 378029, color = 2, special = true, optionDefault = "Healer", voiceVersion = 2, voice = "healfull", legacyOption = "SpecWarn378029count"})
local warnMarkedforButcheryDefensive					= mod:Warning({type = "defensive", spellId = 378229, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn378229defensive"})

local timerDecayedSensesCD						= mod:NewCDTimer(59.4, 381379, nil, nil, nil, 3)
local timerGashFrenzyCD							= mod:NewCDCountTimer(59.4, 378029, nil, nil, nil, 5, nil, DBM_COMMON_L.HEALER_ICON..DBM_COMMON_L.BLEED_ICON)
local timerMarkedforButcheryCD					= mod:NewCDCountTimer(59.5, 378229, nil, nil, nil, 3, nil, DBM_COMMON_L.HEALER_ICON)
--Tricktotem
mod:AddTimerLine(DBM:EJ_GetSectionInfo(24734))
--Regular Warnings
local warnHextrick								= mod:Warning({type = "target", spellId = 381466, color = 2, noFilter = true, legacyOption = "announce381466target"})
local warnBloodlust								= mod:Warning({type = "spell", spellId = 377965, color = 2, legacyOption = "announce377965spell"})

--Special Warnings
local warnHextrickTotem						= mod:Warning({type = "switch", spellId = 381470, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "attacktotem", legacyOption = "SpecWarn381470switch"})
local warnGreaterHealingRapids				= mod:Warning({type = "interrupt", spellId = 377950, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn377950interrupt"})

local timerHexrickTotemCD						= mod:NewCDTimer(59.4, 381470, nil, nil, nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON)
local timerGreaterHealingRapidsCD				= mod:NewCDCountTimer(15.7, 377950, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)

mod.vb.healingRapidsCount = 0
mod.vb.frenzyCount = 0
mod.vb.markedCount = 0

local function scanBosses(self, delay)
	for i = 1, 3 do
		local unitID = "boss"..i
		if UnitExists(unitID) then
			local cid = self:GetUnitCreatureId(unitID)
			local bossGUID = UnitGUID(unitID)
			if cid == 186122 then--Rira Hackclaw
				timerBladestormCD:Start(19.2-delay, bossGUID)
				timerSavageChargeCD:Start(48.3-delay, bossGUID)
			elseif cid == 186124 then--Gashtooth
				timerGashFrenzyCD:Start(2.4-delay, 1, bossGUID)
				timerDecayedSensesCD:Start(45.8-delay, bossGUID)
				if self:IsMythic() then
					timerMarkedforButcheryCD:Start(12.1-delay, 1, bossGUID)
				end
			else--Tricktotem
				timerGreaterHealingRapidsCD:Start(10.7-delay, 1, bossGUID)
				timerHexrickTotemCD:Start(44.8-delay, bossGUID)
			end
		end
	end
end

function mod:MarkedTarget(targetname, uId)
	if not targetname then return end
	if targetname == UnitName("player") then
		warnMarkedforButcheryDefensive:Show()
		warnMarkedforButcheryDefensive:Play("defensive")
	else
		warnMarkedforButchery:Show(self.vb.markedCount, targetname)
	end
end

function mod:OnCombatStart(delay)
	self.vb.healingRapidsCount = 0
	self.vb.frenzyCount = 0
	self.vb.markedCount = 0
	self:Schedule(1, scanBosses, self, delay)--1 second delay to give IEEU time to populate boss guids
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 381694 then
		timerDecayedSensesCD:Start(nil, args.sourceGUID)
	elseif spellId == 378029 then
		self.vb.frenzyCount = self.vb.frenzyCount + 1
		warnGashFrenzy:Show(self.vb.frenzyCount)
		warnGashFrenzy:Play("healfull")
		timerGashFrenzyCD:Start(nil, self.vb.frenzyCount+1, args.sourceGUID)
	elseif spellId == 381470 then
		warnHextrickTotem:Show()
		warnHextrickTotem:Play("attacktotem")
		timerHexrickTotemCD:Start(nil, args.sourceGUID)
	elseif spellId == 377950 then
		self.vb.healingRapidsCount = self.vb.healingRapidsCount + 1
		--12, 23, 20.6, 15.7
		--12, 21.8, 21.8, 15.8, 21.8, 21.8
		--12, 21.8, 21.8, 15.8, 21.8, 21.8, 15.8
		if self.vb.healingRapidsCount % 3 == 0 then
			timerGreaterHealingRapidsCD:Start(15.8, self.vb.healingRapidsCount+1, args.sourceGUID)
		else
			timerGreaterHealingRapidsCD:Start(19.4, self.vb.healingRapidsCount+1, args.sourceGUID)
		end
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnGreaterHealingRapids:Show(args.sourceName)
			warnGreaterHealingRapids:Play("kickcast")
		end
	elseif spellId == 378208 then
		self.vb.markedCount = self.vb.markedCount + 1
		timerMarkedforButcheryCD:Start(nil, self.vb.markedCount+1, args.sourceGUID)
		self:BossTargetScanner(args.sourceGUID, "MarkedTarget", 0.2, 8, true, nil, nil, nil, true)
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 377965 then
		warnBloodlust:Show()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 381461 then
		if args:IsPlayer() then
			warnSavageChargeYou:Show()
			warnSavageChargeYou:Play("targetyou")
			yellSavageCharge:Yell()
		elseif self:IsTank() then
			warnSavageChargeSoak:Show()
			warnSavageChargeSoak:Play("helpsoak")
		else
			warnSavageCharge:Show(args.destName)
		end
--		timerSavageChargeCD:Start()
	elseif args:IsSpellID(381835, 377844) then--381835 initial, 377844 target swaps
		if spellId == 381835 then
			timerBladestormCD:Start(nil, args.sourceGUID)
		end
		if args:IsPlayer() and not self:IsTank() and self:AntiSpam(3, 1) then
			warnBladestormYou:Show()
			warnBladestormYou:Play("whirlwind")
		else
			warnBladestorm:Show(args.destName)
		end
	elseif args:IsSpellID(381387, 381379) and args:IsDestTypePlayer() and self:CheckDispelFilter("magic") then
		warnDecayedSenses:Show(args.destName)
		warnDecayedSenses:Play("helpdispel")
--	elseif spellId == 378229 then
--		if args:IsPlayer() then
--			warnMarkedforButcheryDefensive:Show()
--			warnMarkedforButcheryDefensive:Play("defensive")
--		else
--			warnMarkedforButchery:Show(args.destName)
--		end
	elseif spellId == 381466 then
		warnHextrick:Show(args.destName)
	end
end

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 186122 then--Rira Hackclaw
		timerSavageChargeCD:Stop(args.destGUID)
		timerBladestormCD:Stop(args.destGUID)
	elseif cid == 186124 then--Gashtooth
		timerDecayedSensesCD:Stop(args.destGUID)
		timerGashFrenzyCD:HardStop(args.destGUID)
		timerMarkedforButcheryCD:HardStop(args.destGUID)
	elseif cid == 186125 then--Tricktotem
		timerHexrickTotemCD:Stop(args.destGUID)
		timerGreaterHealingRapidsCD:HardStop(args.destGUID)
	end
end
