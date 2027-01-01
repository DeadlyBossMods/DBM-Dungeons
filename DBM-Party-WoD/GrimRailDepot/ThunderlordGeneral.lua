local mod	= DBM:NewMod(1133, "DBM-Party-WoD", 3, 536)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"
mod.upgradedMPlus = true

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(80005)
mod:SetEncounterID(1736)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 162066 162058",
	"SPELL_AURA_APPLIED 163447 161588 181089",
	"SPELL_AURA_APPLIED_DOSE 161588",
	"SPELL_AURA_REMOVED 163447"
)

--[[
(ability.id = 162066 or ability.id = 162058) and type = "begincast"
 or (ability.id = 171900 or ability.id = 163447) and (type = "applybuff" or type = "applydebuff")
 or ability.id = 181089 and type = "applybuff"
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
--]]
--Regular Warnings
local warnFreezingSnare			= mod:Warning({type = "target", spellId = 162066, color = 2, legacyOption = "announce162066target"})
local warnMark					= mod:Warning({type = "target", spellId = 163447, color = 2, noFilter = true, legacyOption = "announce163447target"})

--Special Warnings
local warnFreezingSnareYou		= mod:Warning({type = "you", spellId = 162066, color = 1, special = true, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn162066you"})
local yellFreezingSnare			= mod:NewYell(162066)
local warnDiffusedEnergy	= mod:Warning({type = "move", spellId = 161588, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn161588move"})
local warnSpinningSpear		= mod:Warning({type = "dodge", spellId = 162058, color = 2, special = true, optionVersion = 3, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn162058dodge3"})
local warnMarkMoveAway				= mod:Warning({type = "moveaway", spellId = 163447, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn163447moveaway"})
local yellMark					= mod:NewYell(163447)
local warnThunderousBreath	= mod:Warning({type = "dodge", spellId = 171900, color = 2, special = true, voiceVersion = 2, voice = "breathsoon", legacyOption = "SpecWarn171900dodge"})

local timerFreezingSnareCD		= mod:NewCDTimer(16.6, 162066, nil, nil, nil, 3)
local timerSpinningSpearCD		= mod:NewCDTimer(17, 162058, nil, "Tank", 2, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerMark					= mod:NewTargetTimer(5, 163447, nil, nil, nil, 5)
local timerMarkCD				= mod:NewCDTimer(20, 163447, nil, nil, nil, 3)
local timerThunderousBreathCD	= mod:NewCDTimer(17.4, 171900, nil, nil, nil, 3)


local debuffCheck = DBM:GetSpellName(163447)

function mod:FreezingSnareTarget(targetname, uId)
	if not targetname then return end
	if targetname == UnitName("player") then
		warnFreezingSnareYou:Show()
		yellFreezingSnare:Yell()
		warnFreezingSnareYou:Play("runaway")
	else
		warnFreezingSnare:Show(targetname)
	end
end

function mod:OnCombatStart(delay)
	timerFreezingSnareCD:Start(5.8)
	timerThunderousBreathCD:Start(7.8)
	timerSpinningSpearCD:Start(14.3)
end


function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 162066 then
		self:BossTargetScanner(80005, "FreezingSnareTarget", 0.04, 15)
		timerFreezingSnareCD:Start()
	elseif spellId == 162058 then
		warnSpinningSpear:Show()
		warnSpinningSpear:Play("shockwave")
		timerSpinningSpearCD:Start()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 163447 then
		timerMark:Start(args.destName)
		timerMarkCD:Start()
		if args:IsPlayer() then
			warnMarkMoveAway:Show()
			warnMarkMoveAway:Play("runout")
			yellMark:Yell()
		else
			warnMark:Show(args.destName)
		end
	elseif args.spellId == 161588 and args:IsPlayer() and self:AntiSpam() then
		warnDiffusedEnergy:Show()
		warnDiffusedEnergy:Play("watchfeet")
	elseif args.spellId == 181089 then--Encounter Event
		warnThunderousBreath:Show()
		warnThunderousBreath:Play("breathsoon")
		timerThunderousBreathCD:Start()
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 163447 then
		timerMark:Cancel(args.destName)
	end
end
