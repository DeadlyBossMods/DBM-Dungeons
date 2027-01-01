local mod	= DBM:NewMod("Echthra", "DBM-Challenges", 1)
--local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(172177)
mod.soloChallenge = true

mod:RegisterCombat("combat")
mod:SetReCombatTime(7, 5)
mod:SetWipeTime(30)

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 336096 336715 336709",
	"UNIT_SPELLCAST_SUCCEEDED_UNFILTERED",
	"CRITERIA_COMPLETE"
)

--TODO, collect more pulls for "Foul Waste-336715-npc:172177 = pull:169.1, 21.4, 12.2, 16.3, 21.8, 21.5", -- [2]
--Regular Warnings
local warnFoulWaste							= mod:Warning({type = "spell", spellId = 336715, color = 1, legacyOption = "announce336715spell"})
local warnSummonCrawlers					= mod:Warning({type = "spell", spellId = 336709, color = 1, legacyOption = "announce336709spell"})

--Special Warnings
local warnBefuddlingFumes				= mod:Warning({type = "dodge", spellId = 336096, color = 2, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn336096dodge"})

local timerBefuddlingFumesCD				= mod:NewCDTimer(23.1, 336096, nil, nil, nil, 3)
--local timerFoulWasteCD					= mod:NewCDTimer(12.2, 336715, nil, nil, nil, 3)--12.2-21.8
local timerSummonCrawlersCD					= mod:NewCDTimer(15.7, 336709, nil, nil, nil, 1)

local berserkTimer							= mod:NewBerserkTimer(480)

function mod:OnCombatStart(delay)
	timerSummonCrawlersCD:Start(5-delay)
	--timerFoulWasteCD:Start(9.7-delay)
	timerBefuddlingFumesCD:Start(23.1-delay)
	if self:IsHard() then
		berserkTimer:Start(100-delay)
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 336096 then
		warnBefuddlingFumes:Show()
		warnBefuddlingFumes:Play("shockwave")
		timerBefuddlingFumesCD:Start()
	elseif spellId == 336715 then
		warnFoulWaste:Show()
--		timerFoulWasteCD:Start()
	elseif spellId == 336709 then
		warnSummonCrawlers:Show()
		timerSummonCrawlersCD:Start()
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED_UNFILTERED(uId, _, spellId)
	if spellId == 333198 then--[DNT] Set World State: Win Encounter-
		DBM:EndCombat(self)
	end
end

do
	local function checkForWipe(self)
		if UnitInVehicle("player") then--success
			DBM:EndCombat(self)
		else--fail
			DBM:EndCombat(self, true)
		end
	end

	function mod:CRITERIA_COMPLETE(criteriaID)
		if criteriaID == 48408 then
			self:Unschedule(checkForWipe)
			self:Schedule(3, checkForWipe, self)
		end
	end
end

