local mod	= DBM:NewMod(1470, "DBM-Party-Legion", 10, 707)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(95888)
mod:SetEncounterID(1818)

mod:RegisterCombat("combat")

mod:RegisterEvents(
	"CHAT_MSG_MONSTER_SAY"
)

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 213576 213583 197251 213685 197422",
	"SPELL_AURA_APPLIED 205004",
	"SPELL_AURA_REMOVED 206567 197422",
	"UNIT_SPELLCAST_SUCCEEDED boss1"
)

--Regular Warnings
local warnDeepeningShadows			= mod:Warning({type = "spell", spellId = 213583, color = 3, legacyOption = "announce213583spell"})
local warnVengeance					= mod:Warning({type = "spell", spellId = 205004, color = 3, legacyOption = "announce205004spell"})

--Special Warnings
local warnKick					= mod:Warning({type = "spell", spellId = 197251, color = 3, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "carefly", legacyOption = "SpecWarn197251spell"})
local warnDeepeningShadowsMoveTo		= mod:Warning({type = "moveto", spellId = 213583, color = 3, special = true, voiceVersion = 12, voice = "bringlighttoshadow", legacyOption = "SpecWarn213583moveto"})
local warnHiddenStarted			= mod:Warning({type = "spell", spellId = 192750, color = 2, special = true, voiceVersion = 2, voice = "phasechange", legacyOption = "SpecWarn192750spell"})
local warnHiddenOver			= mod:Warning({type = "ends", spellId = 192750, color = 1, special = true, voiceVersion = 2, voice = "phasechange", legacyOption = "SpecWarn192750ends"})
local warnCreepingDoom			= mod:Warning({type = "dodge", spellId = 197422, color = 2, special = true, voiceVersion = 2, voice = "stilldanger", legacyOption = "SpecWarn197422dodge"})
local warnVengeanceMoveTo				= mod:Warning({type = "moveto", spellId = 205004, color = 3, special = true, voiceVersion = 12, voice = "bringlighttomob", legacyOption = "SpecWarn205004moveto"})

local timerKickCD					= mod:NewCDTimer(16, 197251, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)--16-42
local timerDeepeningShadowsCD		= mod:NewCDTimer(30.5, 213583, nil, nil, nil, 3)
local timerCreepingDoom				= mod:NewBuffActiveTimer(35, 197422, nil, nil, nil, 6)--35-40
local timerVengeanceCD				= mod:NewCDTimer(35, 205004, nil, nil, nil, 1)--35-40
local timerRP						= mod:NewRPTimer(24.5)

function mod:OnCombatStart(delay)
	timerKickCD:Start(8.3-delay)
	--timerDeepeningShadowsCD:Start(10.5-delay)
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 213576 or spellId == 213583 then
		if ExtraActionBarFrame:IsShown() then--Has light
			warnDeepeningShadowsMoveTo:Show(args.spellName)
			warnDeepeningShadowsMoveTo:Play("bringlighttoshadow")
		else
			warnDeepeningShadows:Show()
		end
		timerDeepeningShadowsCD:Start()
	elseif spellId == 197251 then
		warnKick:Show()
		warnKick:Play("carefly")
		timerKickCD:Start()
	elseif spellId == 197422 then--First creeping doom
		warnCreepingDoom:Show()
		warnCreepingDoom:Play("stilldanger")
		warnCreepingDoom:ScheduleVoice(2, "keepmove")
		timerKickCD:Stop()
		timerDeepeningShadowsCD:Stop()
		timerCreepingDoom:Start()
	elseif spellId == 213685 then--Second creeping doom
		warnCreepingDoom:Show()
		warnCreepingDoom:Play("stilldanger")
		warnCreepingDoom:ScheduleVoice(2, "keepmove")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 205004 then
		if ExtraActionBarFrame:IsShown() then--Has light
			warnVengeanceMoveTo:Show(args.spellName)
			warnVengeanceMoveTo:Play("bringlighttomob")
		else
			warnVengeance:Show()
		end
		timerVengeanceCD:Start()
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 206567 then
		warnHiddenOver:Show()
		warnHiddenOver:Play("phasechange")
		--timerVengeanceCD:Start(14)
		timerKickCD:Start(15.5)--15-20
		timerDeepeningShadowsCD:Start(20)--20-25
	elseif spellId == 197422 then
		timerVengeanceCD:Start(10)
		timerKickCD:Start(20)--Small sample
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 203416 then--Shadowstep. Faster than 206567 applied
		timerDeepeningShadowsCD:Stop()
		timerKickCD:Stop()
		warnHiddenStarted:Show()
		warnHiddenStarted:Play("phasechange")
	end
end

function mod:CHAT_MSG_MONSTER_SAY(msg)
	if (msg == L.RolePlay or msg:find(L.RolePlay)) and self:LatencyCheck() then
		self:SendSync("Roleplay")
	end
end

function mod:OnSync(msg)
	if msg == "Roleplay" and self:AntiSpam(10, 3) then
		timerRP:Start()
	end
end
