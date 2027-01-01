local mod	= DBM:NewMod(1906, "DBM-Party-Legion", 12, 900)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(117194)
mod:SetEncounterID(2057)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 238484 237726",
	"SPELL_CAST_START 237276",
	"SPELL_CAST_SUCCESS 243124"
)

--TODO, see if book local is ok in non english
--TODO, add http://ptr.wowhead.com/spell=238678/stifling-satire?
--Regular Warnings
local warnScornfulGaze				= mod:Warning({type = "target", spellId = 237726, color = 3, optionVersion = 2, legacyOption = "announce237726target2"})
local warnHeaveCrud					= mod:Warning({type = "spell", spellId = 243124, color = 1, legacyOption = "announce243124spell"})

--Special Warnings
local warnPulvCrudgel			= mod:Warning({type = "run", spellId = 237276, color = 4, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn237276run"})
local warnMindControl				= mod:Warning({type = "switch", spellId = 238484, color = 1, special = true, optionName = DBM_CORE_L.AUTO_SPEC_WARN_OPTIONS.switch:format(238484), voiceVersion = 2, voice = "findmc"})
local warnScornfulGazeMoveTo			= mod:Warning({type = "moveto", spellId = 237726, color = 3, special = true, voiceVersion = 2, voice = "findshelter", legacyOption = "SpecWarn237726moveto"})
local yellScornfulGaze				= mod:NewYell(237726)

local timerPulvCrudgelCD			= mod:NewCDTimer(34.2, 237276, nil, nil, nil, 2, nil, DBM_COMMON_L.TANK_ICON)--Might be shorter if not stunned by gaze/books
local timerScornfulGazeCD			= mod:NewCDTimer(36.5, 237726, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)
local timerHeaveCrudCD				= mod:NewCDTimer(36.5, 243124, nil, nil, nil, 3)

function mod:OnCombatStart(delay)
	timerPulvCrudgelCD:Start(6-delay)
	timerHeaveCrudCD:Start(15.5-delay)
	timerScornfulGazeCD:Start(26.7-delay)
end

function mod:OnCombatEnd()

end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 238484 then
		warnMindControl:Show()
		if args:IsPlayer() then
			--Add a yell?
			warnMindControl:Play("targetyou")
		else
			warnMindControl:Play("findmc")
		end
	elseif spellId == 237726 then
		timerScornfulGazeCD:Start()
		if args:IsPlayer() then
			warnScornfulGazeMoveTo:Show(L.bookCase)
			yellScornfulGaze:Yell()
			warnScornfulGazeMoveTo:Play("findshelter")
		else
			warnScornfulGaze:Show(args.destName)
		end
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 237276 then
		warnPulvCrudgel:Show()
		warnPulvCrudgel:Play("runout")
		timerPulvCrudgelCD:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 243124 then
		warnHeaveCrud:Show()
		timerHeaveCrudCD:Start()
	end
end

--[[
function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
	if spellId == 188494 and destGUID == UnitGUID("player") and self:AntiSpam(3, 2) then
		specWarnRancidMaw:Show()
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE

function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 199817 then

	end
end
--]]
