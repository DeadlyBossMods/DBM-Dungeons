local mod	= DBM:NewMod(177, "DBM-Party-Cataclysm", 11, 76, 1)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(52258)
mod:SetZone(859)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_SUCCESS",
	"CHAT_MSG_MONSTER_EMOTE"
)

--Regular Warnings
local warnPursuit				= mod:Warning({type = "target", spellId = 96306, color = 3, noFilter = true, legacyOption = "announce96306target"})
local warnRupture				= mod:Warning({type = "target", spellId = 96619, color = 2, noFilter = true, legacyOption = "announce96619target"})

--Special Warnings
local warnPursuitRun			= mod:Warning({type = "run", spellId = 96306, color = 4, special = true, optionVersion = 2, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn96306run2"})
local warnRuptureYou			= mod:Warning({type = "you", spellId = 96619, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn96619you"})
local warnRuptureNear		= mod:Warning({type = "close", spellId = 96619, color = 1, special = true, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn96619close"})

local timerPursuit				= mod:NewBuffActiveTimer(15, 96306, nil, nil, nil, 5)
local timerPursuitCD			= mod:NewCDTimer(45, 96306, nil, nil, nil, 3)--Assumed, it's a very short fight.

function mod:OnCombatStart(delay)
--	timerPursuitCD:Start(-delay)
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 96619 then
		if args:IsPlayer() then
			warnRuptureYou:Show()
			warnRuptureYou:Play("targetyou")
		elseif self:IsClassic() and self:CheckNearby(10, args.destName) then
			warnRuptureNear:Show(args.destName)
			warnRuptureNear:Play("runaway")
		else
			warnRupture:Show(args.destName)
		end
	end
end

function mod:CHAT_MSG_MONSTER_EMOTE(msg, _, _, _, target)
	if msg:find(L.pursuitEmote) then
		if not target then return end
		target = DBM:GetUnitFullName(target)
		timerPursuit:Start()
		timerPursuitCD:Start()
		if target then
			if target == UnitName("player") then
				warnPursuitRun:Show()
				warnPursuitRun:Play("justrun")
			else
				warnPursuit:Show(target)
			end
		end
	end
end
