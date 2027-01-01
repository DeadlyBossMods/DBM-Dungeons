local mod	= DBM:NewMod(451, "DBM-Party-Vanilla", DBM:IsPostCata() and 10 or 16, 236)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(10436)
mod:SetEncounterID(479)
mod:SetModelID(10698)
mod:SetZone(329)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
	--	"SPELL_CAST_SUCCESS 17244",
		"SPELL_AURA_APPLIED 17244 16867 18327"
	)

	--Regular Warnings
	local warningBansheeCurse		= mod:Warning({type = "target", spellId = 16867, color = 1, optionDefault = "RemoveCurse", noFilter = true, legacyOption = "announce16867target"})
	local warningSilence			= mod:Warning({type = "target", spellId = 18327, color = 1, optionDefault = "RemoveMagic", noFilter = true, legacyOption = "announce18327target"})

	--Special Warnings
	local warnPossess			= mod:Warning({type = "targetchange", spellId = 17244, color = 1, special = true, voiceVersion = 2, voice = "targetchange", legacyOption = "SpecWarn17244targetchange"})

	--local timerPossessCD			= mod:NewAITimer(180, 17244, nil, nil, nil, 3, nil, DBM_COMMON_L.DAMAGE_ICON)

	--function mod:OnCombatStart(delay)
	--	timerPossessCD:Start(1-delay)
	--end

	--[[
	function mod:SPELL_CAST_SUCCESS(args)
		if args.spellId == 17244 then
	--		timerPossessCD:Start()
		end
	end
	--]]

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(17244) then
			warnPossess:Show(args.destName)
			warnPossess:Play("targetchange")
		elseif args:IsSpell(16867) then
			warningBansheeCurse:CombinedShow(0.5, args.destName)
		elseif args:IsSpell(18327) then
			warningSilence:CombinedShow(0.5, args.destName)
		end
	end
end
