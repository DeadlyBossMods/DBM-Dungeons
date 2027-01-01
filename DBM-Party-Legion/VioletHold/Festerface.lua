local mod	= DBM:NewMod(1693, "DBM-Party-Legion", 9, 777)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(101995)
mod:SetEncounterID(1848)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 201598 201729",
	"SPELL_PERIODIC_DAMAGE 202266",
	"SPELL_PERIODIC_MISSED 202266"
)

--TODO, maybe an infoframe for oozes remaining, similar to Iron Reaver in HFC
local warnOozes					= mod:Warning({type = "switch", spellId = -12646, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "mobsoon", legacyOption = "SpecWarn-12646switch"})
local warnBlackBile				= mod:Warning({type = "switch", spellId = -12651, color = 3, special = true, voiceVersion = 2, voice = "mobsoon", legacyOption = "SpecWarn-12651switch"})
local warnOozeGTFO				= mod:Warning({type = "move", spellId = 202266, color = 1, special = true, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn202266move"})

local timerOozesCD					= mod:NewNextTimer(51, 201598, nil, nil, nil, 1, nil, nil, nil, 1, 4)

function mod:OnCombatStart(delay)
--	timerOozesCD:Start(3.7-delay)--Too variable on pull, 3-6, pretty much right away anyways so no need for timer
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 201598 then
		warnOozes:Show()
		warnOozes:Play("mobsoon")
		timerOozesCD:Start()
	elseif spellId == 201729 then
		warnBlackBile:Show()
		warnBlackBile:Play("mobsoon")
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
	if spellId == 202266 and destGUID == UnitGUID("player") and self:AntiSpam(2, 1) then
		warnOozeGTFO:Show()
		warnOozeGTFO:Play("runaway")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE
