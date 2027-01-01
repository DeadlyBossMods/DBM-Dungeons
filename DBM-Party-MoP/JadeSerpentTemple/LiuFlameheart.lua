local mod	= DBM:NewMod(658, "DBM-Party-MoP", 1, 313)
local L		= mod:GetLocalizedStrings()

if DBM:IsRetail() then
	mod.statTypes = "normal,heroic,challenge,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(56732)
mod:SetEncounterID(1416)
mod:SetHotfixNoticeRev(20221127000000)
mod.sendMainBossGUID = true

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 106797 106823 106841 106856 106864 396907",
	"SPELL_AURA_REMOVED 106797",
	"SPELL_DAMAGE 107110",
	"SPELL_MISSED 107110",
	"SPELL_PERIODIC_DAMAGE 118540",
	"SPELL_PERIODIC_MISSED 118540"
--	"UNIT_DIED"
)

--[[
(ability.id = 106797 or ability.id = 107045 or ability.id = 106823 or ability.id = 106841 or ability.id = 396907) and type = "begincast"
 or ability.id = 106797
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
--]]
--Regular Warnings
local warnDragonStrike			= mod:Warning({type = "spell", spellId = 106823, color = 1, legacyOption = "announce106823spell"})
local warnPhase2				= mod:Warning({type = "stage", spellId = 2, color = 1, legacyOption = "announce2stage"})
local warnJadeDragonStrike		= mod:Warning({type = "spell", spellId = 106841, color = 2, legacyOption = "announce106841spell"})
local warnPhase3				= mod:Warning({type = "stage", spellId = 3, color = 1, legacyOption = "announce3stage"})

--Special Warnings
local warnDragonStrikeDefensive		= mod:Warning({type = "defensive", spellId = 106823, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn106823defensive"})
local warnDragonKick		= mod:Warning({type = "dodge", spellId = 106856, color = 2, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn106856dodge"})
local warnJadeDragonStrikeDefensive	= mod:Warning({type = "defensive", spellId = 106841, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn106841defensive"})
local warnJadeDragonKick	= mod:Warning({type = "dodge", spellId = 106864, color = 2, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn106864dodge"})
local warnJadeBreath
if mod:IsRetail() then
	warnJadeBreath			= mod:Warning({type = "dodge", spellId = 396907, color = 2, special = true, voiceVersion = 2, voice = "breathsoon", legacyOption = "SpecWarn396907dodge"})--Retail only
end
local warnGTFO				= mod:Warning({type = "gtfo", spellId = 118540, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn118540gtfo"})

local timerDragonStrikeCD		= mod:NewNextTimer(15.7, 106823, nil, nil, 2, 5, nil, DBM_COMMON_L.TANK_ICON..DBM_COMMON_L.HEALER_ICON)--Kicks affect entire group as well (which are part of tank combo)
local timerJadeDragonStrikeCD	= mod:NewNextTimer(15.7, 106841, nil, nil, 2, 5, nil, DBM_COMMON_L.TANK_ICON..DBM_COMMON_L.HEALER_ICON)--Kicks affect entire group as well (which are part of tank combo)

function mod:OnCombatStart(delay)
	timerDragonStrikeCD:Start(self:IsMythicPlus() and 11.6 or 8.2-delay)
end

 function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 106797 then--Jade Essence (Phase 2 trigger)
		warnPhase2:Show()
		timerDragonStrikeCD:Cancel()
		timerJadeDragonStrikeCD:Start(2.7)
	elseif args.spellId == 106823 then--Phase 1 dragonstrike
		if self:IsTanking("player", "boss1", nil, true) then
			warnDragonStrikeDefensive:Show()
			warnDragonStrikeDefensive:Play("defensive")
		else
			warnDragonStrike:Show()
		end
		timerDragonStrikeCD:Start(self:IsMythicPlus() and 15.7 or 12.2)
	elseif spellId == 106841 then--phase 2 dragonstrike
		if self:IsTanking("player", "boss1", nil, true) then
			warnJadeDragonStrikeDefensive:Show()
			warnJadeDragonStrikeDefensive:Play("defensive")
		else
			warnJadeDragonStrike:Show()
		end
		timerJadeDragonStrikeCD:Start()
	elseif spellId == 106856 then
		warnDragonKick:Show()
		if self:IsMelee() then
			warnDragonKick:Play("runout")
		end
		warnDragonKick:ScheduleVoice(1, "watchwave")
	elseif spellId == 106864 then
		warnJadeDragonKick:Show()
		if self:IsMelee() then
			warnJadeDragonKick:Play("runout")
		end
		warnJadeDragonKick:ScheduleVoice(1, "watchwave")
	elseif spellId == 396907 then
		warnJadeBreath:Show()
		warnJadeBreath:Play("breathsoon")
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 106797 then--Jade Essence removed, (Phase 3 trigger)
		warnPhase3:Show()
		timerJadeDragonStrikeCD:Cancel()
	end
end

function mod:SPELL_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if spellId == 107110 and destGUID == UnitGUID("player") and self:AntiSpam() then
		warnGTFO:Show(spellName)
		warnGTFO:Play("watchfeet")
	end
end
mod.SPELL_MISSED = mod.SPELL_DAMAGE

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if spellId == 118540 and destGUID == UnitGUID("player") and self:AntiSpam() then
		warnGTFO:Show(spellName)
		warnGTFO:Play("watchfeet")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE

--[[
--12/18 19:35:56.323  UNIT_DIED,0000000000000000,nil,0x80000000,0x80000000,Creature-0-4218-960-7065-56732-00001FAC81,"Liu Flameheart",0xa48,0x0,0
--12/18 19:35:56.323  ENCOUNTER_END,1416,"Liu Flameheart",8,5,1,93650
function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 56762 then--Fight ends when Yu'lon dies.
		DBM:EndCombat(self)
	end
end
--]]
