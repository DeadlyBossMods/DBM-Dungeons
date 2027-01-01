local mod	= DBM:NewMod("PlantsVsZombies", "DBM-WorldEvents", 2)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetZone(DBM_DISABLE_ZONE_DETECTION)

mod:RegisterEvents(
	"UNIT_SPELLCAST_SUCCEEDED player",
	"RAID_BOSS_WHISPER"
)
mod.noStatistics = true

--Note, mod writen and tested in ENdless mode only. The actual quests are unverified
--Endless mode is only unlockable via unofficial means.
--Regular Warnings
local warnZombie				= mod:Warning({type = "spell", spellId = 91739, color = 1, optionDefault = false, legacyOption = "announce91739spell"})--Likely Spammy
local warnGhoul					= mod:Warning({type = "spell", spellId = 91834, color = 1, optionDefault = false, legacyOption = "announce91834spell"})--Possibly Spammy
local warnAberration			= mod:Warning({type = "spell", spellId = 92228, color = 2, legacyOption = "announce92228spell"})
local warnAbomination			= mod:Warning({type = "spell", spellId = 92606, color = 3, legacyOption = "announce92606spell"})
local warnTotalAdds				= mod:Warning({type = "text", text = "warnTotalAdds", color = 1})

--Special Warnings
local warnWave					= mod:Warning({type = "text", text = "specWarnWave", color = 2, special = true, voiceVersion = 2, voice = "mobsoon"})

local wave = 0
local addCount = 0

function mod:UNIT_SPELLCAST_SUCCEEDED(_, _, spellId)
	if spellId == 92816 then--Create Battery (Game Start)
		wave = 0
		addCount = 0
	elseif spellId == 91739 then--Zombie
		addCount = addCount + 1
		warnZombie:Show()
	elseif spellId == 91834 then--Ghoul
		addCount = addCount + 1
		warnGhoul:Show()
	elseif spellId == 92228 then--Aberration
		addCount = addCount + 1
		warnAberration:Show()
	elseif spellId == 92606 then--Abomination
		addCount = addCount + 1
		warnAbomination:Show()
	end
end

function mod:RAID_BOSS_WHISPER(msg)
	if msg == L.MassiveWave or msg:find(L.MassiveWave) then
		wave = wave + 1
		warnTotalAdds:Show(addCount)
		addCount = 0
		warnWave:Show()
		warnWave:Play("mobsoon")
	end
end
