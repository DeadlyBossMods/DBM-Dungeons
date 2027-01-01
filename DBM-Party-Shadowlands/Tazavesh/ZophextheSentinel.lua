local mod	= DBM:NewMod(2437, "DBM-Party-Shadowlands", 9, 1194)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(175616)
mod:SetEncounterID(2425)
mod:SetHotfixNoticeRev(20250916000000)
mod:SetZone(2441)

mod:RegisterCombat("combat")

--TODO, add 345990/566 if it's needed for a bar color
--Custom Sounds on cast/cooldown expiring
mod:AddCustomAlertSoundOption(1236348, true, 2)--Charged Slash
--Custom timer colors, countdowns, and disables
mod:AddCustomTimerOptions(1236348, true, 3, 0)
mod:AddCustomTimerOptions(348350, true, 3, 0)--Interrogation
mod:AddCustomTimerOptions(346006, true, 3, 0)--Impound Contraband
mod:AddCustomTimerOptions(346204, true, 5, 0)--Armed Security
--Custom Aura Sounds
--Recheck https://www.wowhead.com/beta/spell=347949/interrogation when this dungeon returns
mod:AddAuraSoundOption(348366, true, 348366, 1, 2, "watchfeet", 8)--GTFO
mod:AddAuraSoundOption(345990, true, 348350, 1, 1, "debuffyou", 17)--Containment Cell
mod:AddAuraSoundOption(345770, true, 346006, 1, 1, "targetyou", 2)--Impound Contraband

function mod:OnLimitedCombatStart()
	self:EnableAlertOptions(1236348, 562, "frontal", 15)

	self:EnableTimelineOptions(1236348, 562)
	self:EnableTimelineOptions(348350, 563)
	self:EnableTimelineOptions(346006, 564)
	self:EnableTimelineOptions(346204, 565)

end

--[[
mod:RegisterEventsInCombat(
	"SPELL_CAST_START 346204 1236348",
	"SPELL_CAST_SUCCESS 346006 348350",
	"SPELL_AURA_APPLIED 347949 348128 345770 345990",
	"SPELL_AURA_REMOVED 345770 345990",
	"SPELL_PERIODIC_DAMAGE 348366",
	"SPELL_PERIODIC_MISSED 348366"
)
--]]

--Improve/add timers for armed/disarmed phases because it'll probably alternate a buffactive timer instead of CD
--TODO, what do with https://ptr.wowhead.com/spell=347964/rotary-body-armor ?
--[[
(ability.id = 348350 or ability.id = 346204 or ability.id = 1236348) and type = "begincast"
 or ability.id = 346006 and type = "cast"
 or ability.id = 345990 and (type = "applydebuff" or type = "removedebuff")
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
--]]
--[[
local warnArmedSecurity				= mod:Warning({type = "spell", spellId = 346204, color = 1, legacyOption = "announce346204spell"})
local warnFullyArmed				= mod:Warning({type = "spell", spellId = 348128, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce348128spell"})
local warnContainmentCell			= mod:Warning({type = "target", spellId = 345990, color = 2, noFilter = true, legacyOption = "announce345990target"})--When cell forms
local warnInpoundContraband			= mod:Warning({type = "target", spellId = 345770, color = 1, noFilter = true, legacyOption = "announce345770target"})--Not filtered, because if it's on a tank or healer its kinda important
local warnInpoundContrabandEnded	= mod:Warning({type = "ends", spellId = 345770, color = 0, legacyOption = "announce345770ends"})

local warnInterrogation			= mod:Warning({type = "run", spellId = 348350, color = 4, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn348350run"})
local yellInterrogation				= mod:NewYell(348350)
local warnInterrogationOther	= mod:Warning({type = "switchcustom", spellId = 348350, color = 1, special = true, optionDefault = "Dps", voiceVersion = 2, voice = "targetchange", legacyOption = "SpecWarn348350switchcustom"})
local warnContainmentCellYou		= mod:Warning({type = "you", spellId = 345990, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn345990you"})--Optional, but probably don't need, you already know it's you from targetting debuff
local warnInpoundContrabandYou		= mod:Warning({type = "you", spellId = 345770, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn345770you"})
local warnChargedSlash			= mod:Warning({type = "dodge", spellId = 1236348, color = 2, special = true, voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn1236348dodge"})
local warnGTFO					= mod:Warning({type = "gtfo", spellId = 348366, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn348366gtfo"})

local timerInterrogationCD			= mod:NewCDTimer(40.1, 348350, nil, nil, nil, 3)
local timerArmedSecurityCD			= mod:NewVarTimer("v34.4-53", 346204, nil, nil, nil, 6)
local timerImpoundContrabandCD		= mod:NewVarTimer("v26.7-35.8", 345770, nil, nil, nil, 3)--Can't be cast if containment is still active
local timerChargedSlashCD			= mod:NewVarTimer("v17-24.4", 1236348, nil, nil, nil, 3)
--local timerStichNeedleCD			= mod:NewAITimer(15.8, 320200, nil, nil, nil, 5, nil, DBM_COMMON_L.HEALER_ICON)--Basically spammed

function mod:OnCombatStart(delay)
	timerArmedSecurityCD:Start(7.2-delay)
	timerChargedSlashCD:Start(12.1-delay)
	timerImpoundContrabandCD:Start(18.1-delay)
	timerInterrogationCD:Start(39.8-delay)
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 346204 then
		warnArmedSecurity:Show()
		timerArmedSecurityCD:Start()
	elseif spellId == 1236348 then
		warnChargedSlash:Show()
		warnChargedSlash:Play("frontal")
		timerChargedSlashCD:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 346006 then
		timerImpoundContrabandCD:Start()
	elseif spellId == 348350 then
		timerInterrogationCD:Start(38.6)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 347949 and args:IsDestTypePlayer() then
		if args:IsPlayer() then
			warnInterrogation:Show()
			warnInterrogation:Play("targetyou")
			yellInterrogation:Yell()
		else
			warnInterrogationOther:Show(args.destName)
			warnInterrogationOther:Play("targetchange")
		end
	elseif spellId == 348128 then
		warnFullyArmed:Show()
	elseif spellId == 345770 then
		warnInpoundContraband:CombinedShow(0.3, args.destName)
		if args:IsPlayer() then
			warnInpoundContrabandYou:Show()
			warnInpoundContrabandYou:Play("targetyou")
		end
	elseif spellId == 345990 then
		timerInterrogationCD:Stop()
		timerImpoundContrabandCD:Stop()
		timerArmedSecurityCD:Stop()
		timerChargedSlashCD:Stop()
		--Timers resume on removal
		if args:IsPlayer() then
			warnContainmentCellYou:Show()
			warnContainmentCellYou:Play("targetyou")
		else
			warnContainmentCell:Show(args.destName)
		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 345770 then
		if args:IsPlayer() then
			warnInpoundContrabandEnded:Show()
		end
	elseif spellId == 345990 then--Containment Cell
		timerArmedSecurityCD:Start(7)
		timerChargedSlashCD:Start(12.7)
		timerImpoundContrabandCD:Start(21)
		timerInterrogationCD:Start(32.5)
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if spellId == 348366 and destGUID == UnitGUID("player") and self:AntiSpam(2, 1) then
		warnGTFO:Show(spellName)
		warnGTFO:Play("watchfeet")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE
--]]
