local mod	= DBM:NewMod("Ironhand", "DBM-Party-BC", 13)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(19710)
mod:SetEncounterID(1934)
mod:SetZone(554)

if not mod:IsRetail() then
	mod:SetModelID(21191)
end

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 39193 35322",
	"SPELL_AURA_REMOVED 39193 35322",
	"SPELL_CAST_SUCCESS 39194 35327",
	"RAID_BOSS_EMOTE"
)

--Regular Warnings
local warnShadowpower       = mod:Warning({type = "target", spellId = 35322, color = 2, noFilter = true, legacyOption = "announce35322target"})
local WarnJackHammer		= mod:Warning({type = "spell", spellId = 39194, color = 3, legacyOption = "announce39194spell"})

--Special Warnings
local warnJackHammer	= mod:Warning({type = "run", spellId = 39194, color = 4, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn39194run"})
local warnShadowpowerDispel = mod:Warning({type = "dispel", spellId = 35322, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "dispelboss", legacyOption = "SpecWarn35322dispel"})

local timerShadowpower      = mod:NewBuffActiveTimer(15, 35322, nil, "Tank|MagicDispeller", 2, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerJackhammer       = mod:NewBuffActiveTimer(8, 39194, nil, nil, nil, 2)

function mod:SPELL_AURA_APPLIED(args)
	if args:IsSpellID(39193, 35322) and not args:IsDestTypePlayer() then     --Shadow Power
		timerShadowpower:Start(args.destName)
		if warnShadowpowerDispel.option and self.Options[warnShadowpowerDispel.option] then
			warnShadowpowerDispel:Show(args.destName)
			warnShadowpowerDispel:Play("dispelboss")
		else
			warnShadowpower:Show(args.destName)
		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args:IsSpellID(39193, 35322) and not args:IsDestTypePlayer() then     --Shadow Power
		timerShadowpower:Stop(args.destName)
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args:IsSpellID(39194, 35327) then     --Jackhammer
		timerJackhammer:Start()
	end
end

function mod:RAID_BOSS_EMOTE(msg)
	if msg == L.JackHammer then
		if (warnJackHammer.option and self.Options[warnJackHammer.option]) then
			warnJackHammer:Show()
			warnJackHammer:Play("justrun")
		else
			WarnJackHammer:Show()
		end
	end
end
