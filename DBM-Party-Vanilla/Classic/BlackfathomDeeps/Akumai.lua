local mod	= DBM:NewMod("Akumai", "DBM-Party-Vanilla", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(4829)
mod:SetEncounterID(2767, 2910)--2910 is Forever
mod:SetModelID(2837)
mod:SetZone(48)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else
	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 3815",
		"SPELL_CAST_SUCCESS 3490"
	)

	local warningPoisonCloud		= mod:Warning({type = "spell", spellId = 3815, color = 3, legacyOption = "announce3815spell"})
	local warningFrenziedRage		= mod:Warning({type = "spell", spellId = 3490, color = 3, legacyOption = "announce3490spell"})

	local timerPoisonCloudCD		= mod:NewAITimer(180, 3815, nil, nil, nil, 3)
	local timerFrenziedRageCD		= mod:NewAITimer(180, 3490, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)

	function mod:OnCombatStart(delay)
		timerPoisonCloudCD:Start(1-delay)
		timerFrenziedRageCD:Start(1-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(3815) then
			warningPoisonCloud:Show()
			timerPoisonCloudCD:Start()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(3490) then
			warningFrenziedRage:Show()
			timerFrenziedRageCD:Start()
		end
	end
end
