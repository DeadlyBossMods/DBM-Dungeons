local mod	= DBM:NewMod("Herod", "DBM-Party-Vanilla", DBM:IsPostCata() and 17 or 12)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(3975)
mod:SetEncounterID(448)
mod:SetModelID(2041)
mod:SetZone(189)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 8989 8269"
	)

	--Regular Warnings
	local warningEnrage					= mod:Warning({type = "target", spellId = 8269, color = 1, noFilter = true, legacyOption = "announce8269target"})
	local warningWhirlwind				= mod:Warning({type = "spell", spellId = 8989, color = 1, legacyOption = "announce8989spell"})

	--Special Warnings
	local warnWhirlwind				= mod:Warning({type = "run", spellId = 8989, color = 4, special = true, optionDefault = false, optionVersion = 2, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn8989run2"})

	local timerWhirlwindCD				= mod:NewCDTimer(18, 8989, nil, nil, nil, 4, nil, DBM_COMMON_L.DEADLY_ICON)

	function mod:OnCombatStart(delay)
		timerWhirlwindCD:Start(10.5-delay)
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(8989) and args:IsDestTypeHostile() and self:AntiSpam(3, 1) then
			if warnWhirlwind.option and self.Options[warnWhirlwind.option] then
				warnWhirlwind:Show()
				warnWhirlwind:Play("justrun")
			else
				warningWhirlwind:Show()
			end
			timerWhirlwindCD:Start()
		elseif args:IsSpell(8269) and args:IsDestTypeHostile() then
			warningEnrage:Show(args.destName)
		end
	end
end
