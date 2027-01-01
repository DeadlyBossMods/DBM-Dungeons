local mod	= DBM:NewMod(698, "DBM-Party-MoP", 5, 321)
local L		= mod:GetLocalizedStrings()

if DBM:IsRetail() then
	mod.statTypes = "normal,heroic,challenge,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(61398)
mod:SetEncounterID(1441)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 119684",
	"SPELL_CAST_SUCCESS 122959",
	"UNIT_SPELLCAST_SUCCEEDED boss1"
)


local warnGroundSlam		= mod:Warning({type = "cast", spellId = 119684, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce119684cast"})
local warnStaff				= mod:Warning({type = "spell", spellId = -5973, color = 1, legacyOption = "announce-5973spell"})
local warnRoar				= mod:Warning({type = "spell", spellId = 122959, color = 2, optionDefault = "Healer|Tank", legacyOption = "announce122959spell"})
local warnWhirlwindingAxe	= mod:Warning({type = "spell", spellId = 119374, color = 3, legacyOption = "announce119374spell"})
local warnStreamBlades		= mod:Warning({type = "spell", spellId = -5972, color = 3, legacyOption = "announce-5972spell"})
local warnCrossbowTrap		= mod:Warning({type = "spell", spellId = -5974, color = 3, legacyOption = "announce-5974spell"})

local timerSlamCD			= mod:NewCDTimer(18.2, 119684, nil, nil, nil, 5)
local timerStaffCD			= mod:NewCDTimer(20.6, -5973, nil, nil, nil, 3)--20.6~25 sec.
local timerWhirlwindingAxe	= mod:NewNextTimer(15, 119374, nil, nil, nil, 3)
--local timerRoarCD			= mod:NewCDTimer(48, 122959)--Need to confirm, i crashed during log and only got 2 casts, so only one CD, not enough confirmation for me.

function mod:OnCombatStart(delay)
	timerStaffCD:Start(8-delay)
	timerSlamCD:Start(9.5-delay)
	timerWhirlwindingAxe:Start(-delay)
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 119684 then
		warnGroundSlam:Show()
		timerSlamCD:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 122959 then
		warnRoar:Show()
--		timerRoarCD:Start()
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 120109 then
		warnStaff:Show()
		timerStaffCD:Start()
	elseif spellId == 120083 then
		warnWhirlwindingAxe:Show()
	elseif spellId == 120094 then
		warnStreamBlades:Show()
	elseif spellId == 120139 then
		warnCrossbowTrap:Show()
	end
end
