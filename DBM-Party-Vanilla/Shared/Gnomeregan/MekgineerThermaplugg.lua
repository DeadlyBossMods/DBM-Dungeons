local isRetail = DBM:IsRetail()
local isClassic = DBM:IsVanilla()--This mod needs retesting to see if forever uses the vanilla classic era changes or not
local isBCC = DBM:IsTBC()
--local isCata = DBM:IsCata()--NYI in Cata beta
local tempTOC = DBM:GetTOC()
local isCata = (tempTOC >= 40400) and (tempTOC < 50000)
local mod	= DBM:NewMod(422, "DBM-Party-Vanilla", (isCata or isRetail) and 4 or 7, 231)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(7800)
mod:SetEncounterID(mod:IsClassic() and 2772 or 382)
mod:SetModelID(6980)
mod:SetZone(90)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	if isRetail then
		mod:RegisterEventsInCombat(
			"SPELL_CAST_START 93655",
			"SPELL_CAST_SUCCESS 74720",
			"SPELL_AURA_APPLIED 74720"
		)
	elseif isClassic or isBCC then
		mod:RegisterEventsInCombat(
			"SPELL_CAST_SUCCESS 10101 11130 11518 11521 11798 11524 11526 11527"
		)
	else
		mod:RegisterEventsInCombat(
			"SPELL_CAST_SUCCESS 10101 11130"
		)
	end

	--Only retail, he was reworked in cataclysm, so it'll likely also apply to cataclysm classic
	local warningPound, warnSteamBlast, timerSteamBlastCD, timerPoundCD
	local warningKnockAway, timerKnockAwayCD
	if isRetail or isCata then
		--Regular Warnings
		warningPound				= mod:Warning({type = "target", spellId = 32346, color = 1, noFilter = true, legacyOption = "announce32346target"})

		--Special Warnings
		warnSteamBlast			= mod:Warning({type = "interrupt", spellId = 93655, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn93655interrupt"})

		timerSteamBlastCD			= mod:NewAITimer(180, 93655, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
		timerPoundCD				= mod:NewAITimer(180, 74720, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	else--All Classic Flavors have this (including wrath and maybe cata?
		warningKnockAway			= mod:Warning({type = "spell", spellId = 10101, color = 1, legacyOption = "announce10101spell"})

		timerKnockAwayCD			= mod:NewAITimer(180, 10101, nil, nil, nil, 2)
	end

	--Only vanilla and tbc have this
	local warningActivateBomb
	if isClassic or isBCC then
		warningActivateBomb			= mod:Warning({type = "spell", spellId = 11518, color = 1, icon = "133709", legacyOption = "announce11518spell"})
	end

	function mod:OnCombatStart(delay)
		if isRetail or isCata then
			timerSteamBlastCD:Start(1-delay)
			timerPoundCD:Start(1-delay)
		else
			timerKnockAwayCD:Start(1-delay)
		end
	end

	function mod:SPELL_CAST_START(args)
		if args.spellId == 93655 then--Doesn't need IsSpell, its only registered on retail
			timerSteamBlastCD:Start()
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnSteamBlast:Show(args.sourceName)
				warnSteamBlast:Play("kickcast")
			end
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(10101, 11130) then
			warningKnockAway:Show()
			timerKnockAwayCD:Start()
		elseif args:IsSpell(11518, 11521, 11798, 11524, 11526, 11527) and self:AntiSpam(3, 1) then
			warningActivateBomb:Show()
		elseif args:IsSpell(74720) then
			timerSteamBlastCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(74720) then
			warningPound:Show(args.destName)
			timerPoundCD:Start()
		end
	end

end
