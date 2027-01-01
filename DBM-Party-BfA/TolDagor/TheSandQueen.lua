local mod	= DBM:NewMod(2097, "DBM-Party-BfA", 9, 1002)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(127479)
mod:SetEncounterID(2101)
mod:SetZone(1771)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 257092 257608 257495",
	"CHAT_MSG_RAID_BOSS_EMOTE"
)

--TODO, figure out why cast time for upheavel isn't honoring 5 second pre coded
--Regular Warnings
local warnUpheavel					= mod:Warning({type = "target", spellId = 257617, color = 1, noFilter = true, legacyOption = "announce257617target"})
local warnUpheavelCast				= mod:Warning({type = "cast", spellId = 257617, color = 1, castTime = 5, legacyOption = "announce257617cast"})--Cast time until we have a target

--Special Warnings
local warnSandTrap				= mod:Warning({type = "dodge", spellId = 257092, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn257092dodge"})
local warnUpheavelYou				= mod:Warning({type = "you", spellId = 257617, color = 2, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn257617you"})
local yellUpheavel					= mod:NewYell(257617)
local warnSandstorm				= mod:Warning({type = "spell", spellId = 257495, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn257495spell"})

--local timerReapSoulCD				= mod:NewNextTimer(13, 194956, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON..DBM_COMMON_L.DEADLY_ICON)
local timerSandTrapCD				= mod:NewCDTimer(13.2, 257092, nil, nil, nil, 3)--14.2-18.6
local timerUpheavelCD				= mod:NewCDTimer(38.5, 257617, nil, nil, nil, 3)
local timerSandstormCD				= mod:NewCDTimer(34, 257495, nil, nil, nil, 2)--Health based?

function mod:OnCombatStart(delay)
	timerSandTrapCD:Start(8.1-delay)
	timerUpheavelCD:Start(20.2-delay)
	timerSandstormCD:Start(30.3-delay)
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 257092 then
		warnSandTrap:Show()
		warnSandTrap:Play("watchstep")
		timerSandTrapCD:Start()
	elseif spellId == 257608 then
		warnUpheavelCast:Show()
		timerUpheavelCD:Start()
	elseif spellId == 257495 then
		warnSandstorm:Show()
		warnSandstorm:Play("aesoon")
		timerSandstormCD:Start()
	end
end

function mod:CHAT_MSG_RAID_BOSS_EMOTE(msg, _, _, _, targetname)
	if msg:find("spell:257617") then
		if targetname then--Normal, only one person affected, name in emote
			if targetname == UnitName("player") then
				warnUpheavelYou:Show()
				warnUpheavelYou:Play("targetyou")
				yellUpheavel:Yell()
			else
				warnUpheavel:Show(targetname)
			end
		end
	end
end
