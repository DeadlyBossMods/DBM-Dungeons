local mod	= DBM:NewMod(2154, "DBM-Party-BfA", 4, 1036)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(134063, 134058)
mod:SetEncounterID(2131)
mod:SetBossHPInfoToHighest()
mod:SetZone(1864)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 267830",
	"SPELL_AURA_REMOVED 267830",
	"SPELL_CAST_START 267818 267905 267891 267899",
	"SPELL_CAST_SUCCESS 267901",
	"UNIT_DIED"
)

--Galecaller Faye
mod:AddTimerLine(DBM:EJ_GetSectionInfo(17970))
--Regular Warnings
local warnBlessingofTempest			= mod:Warning({type = "target", spellId = 267830, color = 3, noFilter = true, legacyOption = "announce267830target"})

--Special Warnings
local warnSwiftnessWardT		= mod:Warning({type = "move", spellId = 267891, color = 1, special = true, voiceVersion = 2, voice = "bossout", legacyOption = "SpecWarn267891move"})
local warnSwiftnessWard			= mod:Warning({type = "moveto", spellId = 267891, color = 1, special = true, voiceVersion = 2, voice = "findshield", legacyOption = "SpecWarn267891moveto"})
local warnSlicingBlast			= mod:Warning({type = "interrupt", spellId = 267818, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 4, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn267818interrupt4"})

local timerSwiftnessWardCD			= mod:NewCDTimer(36.4, 267891, nil, nil, nil, 5)--More data needed
--Brother Ironhull
mod:AddTimerLine(DBM:EJ_GetSectionInfo(18154))
local warnReinforcingWardT		= mod:Warning({type = "move", spellId = 267905, color = 1, special = true, voiceVersion = 2, voice = "bossout", legacyOption = "SpecWarn267905move"})
local warnReinforcingWard		= mod:Warning({type = "moveto", spellId = 267905, color = 1, special = true, voiceVersion = 2, voice = "findshield", legacyOption = "SpecWarn267905moveto"})

local warnBlessingofIronsides	= mod:Warning({type = "run", spellId = 267901, color = 4, special = true, optionDefault = "Tank", optionVersion = 2, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn267901run2"})
local warnHinderingCleave		= mod:Warning({type = "defensive", spellId = 267899, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn267899defensive"})

local timerReinforcingWardCD		= mod:NewCDTimer(30.2, 267905, nil, nil, nil, 5, nil, DBM_COMMON_L.IMPORTANT_ICON)
local timerBlessingofIronsidesCD	= mod:NewCDTimer(32.4, 267901, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerHinderingCleaveCD		= mod:NewCDTimer(17.6, 267899, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)

mod.vb.bossTempest = false

function mod:OnCombatStart(delay)
	self.vb.bossTempest = false
	if not self:IsNormal() then
		timerBlessingofIronsidesCD:Start(5-delay)
	end
	timerHinderingCleaveCD:Start(5.4-delay)
	timerSwiftnessWardCD:Start(10.9-delay)
	timerReinforcingWardCD:Start(21.3-delay)--21-30
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 267830 then
		self.vb.bossTempest = true
		warnBlessingofTempest:Show(args.destName)
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 267830 then
		self.vb.bossTempest = false
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 267905 then
		timerReinforcingWardCD:Start()
		if self:IsTank() then
			warnReinforcingWardT:Show()
			warnReinforcingWardT:Play("bossout")
		else
			warnReinforcingWard:Show(args.spellName)
			warnReinforcingWard:Play("findshield")
		end
	elseif spellId == 267891 then
		timerSwiftnessWardCD:Start()
		if self:IsTank() then
			warnSwiftnessWardT:Show()
			warnSwiftnessWardT:Play("bossout")
		else
			warnSwiftnessWard:Show(args.spellName)
			warnSwiftnessWard:Play("findshield")
		end
	elseif spellId == 267818 and not self.vb.bossTempest and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnSlicingBlast:Show(args.sourceName)
		warnSlicingBlast:Play("kickcast")
	elseif spellId == 267899 then
		if self:IsTanking("player", "boss1", nil, true) then
			warnHinderingCleave:Show()
			warnHinderingCleave:Play("defensive")
		end
		timerHinderingCleaveCD:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 267901 then
		warnBlessingofIronsides:Show()
		warnBlessingofIronsides:Play("justrun")
		timerBlessingofIronsidesCD:Start()
	end
end

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 134063 then
		timerReinforcingWardCD:Stop()
		timerHinderingCleaveCD:Stop()
	elseif cid == 134058 then
		timerSwiftnessWardCD:Stop()
	end
end
