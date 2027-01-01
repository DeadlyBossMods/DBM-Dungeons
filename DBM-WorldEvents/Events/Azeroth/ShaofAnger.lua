local mod	= DBM:NewMod("ShaofAngerEvent", "DBM-WorldEvents", 4)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(226646)
--mod:SetModelID(21435)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 456281 456112",
	"SPELL_AURA_APPLIED 456291 456112"
)
--Regular Warnings
local warnGrowingAnger			= mod:Warning({type = "target", spellId = 456112, color = 3, noFilter = true, legacyOption = "announce456112target"})--Mind control trigger
local warnAggressiveBehavior	= mod:Warning({type = "target", spellId = 456291, color = 3, legacyOption = "announce456291target"})--Actual mind control targets
local warnUnleashedWrath		= mod:Warning({type = "spell", spellId = 456281, color = 2, legacyOption = "announce456281spell"})

--Special Warnings
local warnGrowingAngerYou		= mod:Warning({type = "you", spellId = 456112, color = 1, special = true, voiceVersion = 2, voice = "findmc", legacyOption = "SpecWarn456112you"})
--local warnGTFO			= mod:Warning({type = "gtfo", spellId = 119610, color = 1, special = true, voiceVersion = 8})

local timerGrowingAngerCD		= mod:NewAITimer(32, 456112, nil, nil, nil, 3)
local timerUnleashedWrathCD	    = mod:NewAITimer(53, 456281, nil, nil, nil, 2)
--local timerUnleashedWrath		= mod:NewBuffActiveTimer(24, 119488, nil, "Tank|Healer", nil, 5)

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 456281 then
		warnUnleashedWrath:Show()
		timerUnleashedWrathCD:Start()
	elseif spellId == 456112 then
		timerGrowingAngerCD:Start()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 456112 then
		warnGrowingAnger:CombinedShow(1.2, args.destName)
		if args:IsPlayer() then
			warnGrowingAngerYou:Show()
			warnGrowingAngerYou:Play("findmc")
		end
	elseif spellId == 456291 then
		warnAggressiveBehavior:CombinedShow(2.5, args.destName)
	end
end
