local mod	= DBM:NewMod(180, "DBM-Party-Cataclysm", 11, 76, 1)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(52286)
mod:SetZone(859)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 96697 96698",
	"SPELL_AURA_APPLIED 96710"
)

--Regular Warnings
local warnRush			= mod:Warning({type = "target", spellId = 96697, color = 2, noFilter = true, legacyOption = "announce96697target"})
local warnRod			= mod:Warning({type = "cast", spellId = 96698, color = 3, legacyOption = "announce96698cast"})

--Special Warnings
local warnRushYou		= mod:Warning({type = "you", spellId = 96697, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn96697you"})--Assumed target scanning even works here, if it doesn't mod will be broken.
local warnCloud		= mod:Warning({type = "move", spellId = 96710, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn96710move"})

local timerRushCD		= mod:NewNextTimer(25, 96697, nil, nil, nil, 3)

function mod:OnCombatStart(delay)
	timerRushCD:Start(15.5-delay)--Consistent?
end

function mod:LightingRushTarget()
	local targetname = self:GetBossTarget(52286)
	if not targetname then return end
	if targetname == UnitName("player") then
		warnRushYou:Show()
		warnRushYou:Play("targetyou")
	else
		warnRush:Show(targetname)
	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 96697 then
		self:ScheduleMethod(0.2, "LightingRushTarget")
		timerRushCD:Start()
	elseif args.spellId == 96698 then
		warnRod:Show()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 96710 and args:IsPlayer() then
		warnCloud:Show()
		warnCloud:Play("watchfeet")
	end
end
