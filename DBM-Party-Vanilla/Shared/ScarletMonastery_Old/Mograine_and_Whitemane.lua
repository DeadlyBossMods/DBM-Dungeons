local mod	= DBM:NewMod("Mograine_and_Whitemane", "DBM-Party-Vanilla", DBM:IsPostCata() and 17 or 12)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(3977, 3976, 99999)--Whitemane, Mograine
mod:SetEncounterID(450)
mod:SetModelID(2043)
mod:SetZone(189)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 12039",
		"SPELL_CAST_SUCCESS 9256",
		"UNIT_DIED"
	)

	--Regular Warnings
	local warnDeepSleep				= mod:Warning({type = "spell", spellId = 9256, color = 1, legacyOption = "announce9256spell"})

	--Special Warnings
	local warnHeal				= mod:Warning({type = "interrupt", spellId = 12039, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn12039interrupt"})

	local timerDeepSleep			= mod:NewBuffFadesTimer(10, 9256, nil, nil, nil, 6)

	function mod:OnCombatStart(delay)
		self:SetStage(1)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(12039) and args:IsSrcTypeHostile() and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnHeal:Show(args.sourceName)
			warnHeal:Play("kickcast")
		end
	end

	--3/28 16:22:43.810  SPELL_CAST_SUCCESS,0xF1300F8900000065,"High Inquisitor Whitemane",0xa48,0x0,0x0000000000000000,nil,0x80000000,0x80000000,9256,"Deep Sleep",0x20
	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(9256) then--Phase 3
			self:SetStage(3)
			warnDeepSleep:Show()
			timerDeepSleep:Start()
		end
	end

	function mod:UNIT_DIED(args)
		if self:GetCIDFromGUID(args.destGUID) == 3976 then
			if self.vb.phase == 3 then--Fight is over on 2nd death
				DBM:EndCombat(self)
			else--it's first death, he's down and whiteman is taking over
				self:SetStage(2)
			end
		end
	end
end
