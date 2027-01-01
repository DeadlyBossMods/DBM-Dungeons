local mod	= DBM:NewMod(1467, "DBM-Party-Legion", 10, 707)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(95885)
mod:SetEncounterID(1815)
mod:DisableESCombatDetection()--Remove if blizz fixes trash firing ENCOUNTER_START

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 191941",
	"SPELL_AURA_REMOVED 191941",
	"SPELL_CAST_START 204151 191823 191941 202913",
	"SPELL_DAMAGE 202919",
	"SPELL_MISSED 202919"
)

--TODO, timers possibly. Right now it's up in hair and possibly all health based. No timer matched between multiple pulls
--[[
			["SPELL_CAST_START"] = {
				["191941-Darkstrikes"] = "pull:21.6",
				["204151-Darkstrikes"] = "pull:47.0, 23.2",
			},
--]]
local warnDarkStrikes			= mod:Warning({type = "defensive", spellId = 204151, color = 3, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn204151defensive"})
local warnFuriousBlast			= mod:Warning({type = "interrupt", spellId = 191823, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn191823interrupt"})
local warnFelMortar				= mod:Warning({type = "dodge", spellId = 202913, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn202913dodge"})
local warnFelMortarGTFO			= mod:Warning({type = "gtfo", spellId = 202919, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn202919gtfo"})

local timerDarkStrikes				= mod:NewBuffActiveTimer(11, 191941, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)--tooltip says 15 but every log was 10-11

--function mod:OnCombatStart(delay)

--end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 191941 then
		timerDarkStrikes:Start()
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 191941 then
		timerDarkStrikes:Cancel()
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if (spellId == 204151 or spellId == 191941) and self:AntiSpam(3, 1) then--Why two Ids?
		if self:IsTanking("player", "boss1", nil, true) then
			warnDarkStrikes:Show()
			warnDarkStrikes:Play("defensive")
		end
	elseif spellId == 191823 then
		warnFuriousBlast:Show(args.sourceName)
		warnFuriousBlast:Play("kickcast")
	elseif spellId == 202913 then
		warnFelMortar:Show()
		warnFelMortar:Play("watchstep")
	end
end

do
	local playerGUID = UnitGUID("player")
	function mod:SPELL_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
		if spellId == 202919 and destGUID == playerGUID and self:AntiSpam(2, 2) then
			warnFelMortarGTFO:Show()
			warnFelMortarGTFO:Play("watchfeet")
		end
	end
	mod.SPELL_MISSED = mod.SPELL_DAMAGE
end
