local mod	= DBM:NewMod("Bazzalan", "DBM-Party-Vanilla", 9)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(11519)
mod:SetEncounterID(2735)
mod:SetModelID(2007)
mod:SetZone(389)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 744",
		"SPELL_AURA_APPLIED 744"
	)

	local warningDeadlyPoison			= mod:Warning({type = "target", spellId = 744, color = 1, optionDefault = "RemovePoison", noFilter = true, legacyOption = "announce744target"})

	local timerDeadlyPoisonCD			= mod:NewAITimer(180, 744, nil, "RemovePoison", nil, 5, nil, DBM_COMMON_L.POISON_ICON)

	function mod:OnCombatStart(delay)
		timerDeadlyPoisonCD:Start(1-delay)
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(744) and args:IsSrcTypeHostile() then
			timerDeadlyPoisonCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(744) and args:IsDestTypePlayer() and self:CheckDispelFilter("poison") then
			warningDeadlyPoison:Show(args.destName)
		end
	end
end
