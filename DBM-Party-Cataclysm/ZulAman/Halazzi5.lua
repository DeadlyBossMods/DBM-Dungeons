local mod	= DBM:NewMod(189, "DBM-Party-Cataclysm", 10, 77)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(23577)
mod:SetEncounterID(1192)
mod:SetZone(568)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 43303 43139",
	"SPELL_AURA_REMOVED 43303",
	"SPELL_CAST_START 43302 97499",
	"CHAT_MSG_MONSTER_YELL"
)

--Regular Warnings
local warnShock			= mod:Warning({type = "target", spellId = 43303, color = 2, optionDefault = "Healer", optionVersion = 2, noFilter = true, legacyOption = "announce43303target2"})
local warnEnrage		= mod:Warning({type = "target", spellId = 43139, color = 2, legacyOption = "announce43139target"})
local warnSpirit		= mod:Warning({type = "text", text = "WarnSpirit", color = 3, icon = 39414})
local warnNormal		= mod:Warning({type = "text", text = "WarnNormal", color = 3, icon = 39414})

--Special Warnings
local warnTotem		= mod:Warning({type = "switch", spellId = 43302, color = 1, special = true, voiceVersion = 2, voice = "attacktotem", legacyOption = "SpecWarn43302switch"})
local warnTotemWater= mod:Warning({type = "move", spellId = 97499, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "moveboss", legacyOption = "SpecWarn97499move"})
local warnEnrageDispel	= mod:Warning({type = "dispel", spellId = 43139, color = 1, special = true, optionDefault = "RemoveEnrage", voiceVersion = 2, voice = "enrage", legacyOption = "SpecWarn43139dispel"})

local timerShock		= mod:NewTargetTimer(12, 43303, nil, "Healer", 2, 5, nil, DBM_COMMON_L.HEALER_ICON..DBM_COMMON_L.MAGIC_ICON)

local berserkTimer		= mod:NewBerserkTimer(600)

function mod:OnCombatStart(delay)
	berserkTimer:Start(-delay)
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 43303 then
		warnShock:Show(args.destName)
		timerShock:Show(args.destName)
	elseif args.spellId == 43139 then
		if (warnEnrageDispel.option and self.Options[warnEnrageDispel.option]) then
			warnEnrageDispel:Show(args.destName)
			warnEnrageDispel:Play("enrage")
		else
			warnEnrage:Show(args.destName)
		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 43303 then
		timerShock:Cancel(args.destName)
	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 43302 then
		warnTotem:Show()
		warnTotem:Play("attacktotem")
	elseif args.spellId == 97499 then
		warnTotemWater:Show()
		warnTotemWater:Play("moveboss")
	end
end

function mod:CHAT_MSG_MONSTER_YELL(msg)
	if msg == L.YellSpirit or msg:find(L.YellSpirit) then
		warnSpirit:Show()
	elseif msg == L.YellNormal or msg:find(L.YellNormal) then
		warnNormal:Show()
	end
end
