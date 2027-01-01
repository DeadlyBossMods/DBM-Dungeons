local mod	= DBM:NewMod(574, "DBM-Party-BC", 6, 261)
local L		= mod:GetLocalizedStrings()

if mod:IsRetail() then
	mod.statTypes = "normal,heroic,duos"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(17796)
mod:SetEncounterID(1943)
mod:SetZone(545, 2849)--Steamvault, Duos

if not mod:IsRetail() then
	mod:SetModelID(18638)
	mod:SetModelOffset(-10, 0, 1)
end

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 35107",
	"SPELL_AURA_REMOVED 35107",
	"CHAT_MSG_MONSTER_YELL"
)

--Regular Warnings
local WarnNet			= mod:Warning({type = "target", spellId = 35107, color = 1, legacyOption = "announce35107target"})

--Special Warnings
local warnSummonSpecial	= mod:Warning({type = "text", text = "warnSummon", color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "killmob"})--(-5999, "killmob")

local timerNet			= mod:NewTargetTimer(6, 35107, nil, nil, nil, 3)

local enrageTimer		= mod:NewBerserkTimer(300)

function mod:OnCombatStart(delay)
	if not self:IsDifficulty("normal5") then
        enrageTimer:Start(-delay)
    end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 35107 then
		WarnNet:Show(args.destName)
		timerNet:Start(args.destName)
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 35107 then
		timerNet:Stop(args.destName)
	end
end

function mod:CHAT_MSG_MONSTER_YELL(msg)
	if msg == L.Mechs then		-- Adds
		warnSummonSpecial:Show()
		warnSummonSpecial:Play("killmob")
	end
end
