local mod	= DBM:NewMod("Nuuminuuru", "DBM-Challenges", 1)
--L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(172410)
mod.soloChallenge = true

mod:RegisterCombat("combat")
mod:SetReCombatTime(7, 5)
mod:SetWipeTime(30)

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 345680",
	"SPELL_CAST_SUCCESS 345441",
	"UNIT_SPELLCAST_SUCCEEDED_UNFILTERED",
	"CRITERIA_COMPLETE"
)

local warnSymbioticShield			= mod:Warning({type = "switch", spellId = 345441, color = 1, special = true, voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn345441switch"})
local warnVolatileBurst				= mod:Warning({type = "switch", spellId = 345680, color = 1, special = true, voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn345680switch"})

local timerSymbioticShieldCD			= mod:NewCDTimer(41.4, 345441, nil, nil, nil, 1)
local timerNewFaerieCD					= mod:NewCDTimer(30.3, 345685, nil, nil, nil, 1)--Bursting Faerie, basically volatile burst CD
local berserkTimer						= mod:NewBerserkTimer(480)

function mod:OnCombatStart(delay)
	timerNewFaerieCD:Start(20.3-delay)
	timerSymbioticShieldCD:Start(40.9-delay)
	if self:IsHard() then
		berserkTimer:Start(100-delay)
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 345680 then
		warnVolatileBurst:Show()
		warnVolatileBurst:Play("killmob")
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 345441 then
		warnSymbioticShield:Show()
		warnSymbioticShield:Play("killmob")
		timerSymbioticShieldCD:Start()
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED_UNFILTERED(uId, _, spellId)
	if spellId == 333198 or spellId == 348955 then--[DNT] Set World State: Win Encounter-/Kill Credit to Player Only
		DBM:EndCombat(self)
	elseif spellId == 345685 and self:AntiSpam(3, 1) then
		timerNewFaerieCD:Start()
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

