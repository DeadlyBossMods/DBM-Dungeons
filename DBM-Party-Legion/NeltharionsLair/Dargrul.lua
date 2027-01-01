local mod	= DBM:NewMod(1687, "DBM-Party-Legion", 5, 767)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(91007)
mod:SetEncounterID(1793)
mod.sendMainBossGUID = true

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 200732 200551 200637 200700 200404",
	"SPELL_AURA_APPLIED 200154",
	"CHAT_MSG_RAID_BOSS_EMOTE"
)

--[[
(ability.id = 200732 or ability.id = 200551 or ability.id = 200637 or ability.id = 200700 or ability.id = 200404) and type = "begincast"
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
--]]
--Regular Warnings
local warnCrystalSpikes				= mod:Warning({type = "spell", spellId = 200551, color = 1, legacyOption = "announce200551spell"})
local warnBurningHatred				= mod:Warning({type = "target", spellId = 200154, color = 1, legacyOption = "announce200154target"})

--Special Warnings
local warnMoltenCrash			= mod:Warning({type = "defensive", spellId = 200732, color = 3, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn200732defensive"})
local warnLandSlide				= mod:Warning({type = "spell", spellId = 200700, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn200700spell"})
local warnMagmaSculptor			= mod:Warning({type = "switchcount", spellId = 200637, color = 1, special = true, optionDefault = "Dps", voiceVersion = 2, voice = "killbigmob", legacyOption = "SpecWarn200637switchcount"})
local warnMagmaWave				= mod:Warning({type = "moveto", spellId = 200404, color = 2, special = true, voiceVersion = 2, voice = "findshelter", legacyOption = "SpecWarn200404moveto"})
local warnBurningHatredYou			= mod:Warning({type = "you", spellId = 200154, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn200154you"})

local timerMoltenCrashCD			= mod:NewCDCountTimer(16.5, 200732, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON, nil, 2, 3)--16.5-23
local timerLandSlideCD				= mod:NewCDTimer(16.5, 200700, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)--16.5-27
local timerCrystalSpikesCD			= mod:NewCDTimer(21.4, 200551, nil, nil, nil, 3)
local timerMagmaSculptorCD			= mod:NewCDCountTimer(71, 200637, nil, nil, nil, 1)--Everyone?
local timerMagmaWaveCD				= mod:NewCDCountTimer(60, 200404, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON, nil, 1, 4)

local shelterName = DBM:GetSpellName(200551)

mod.vb.waveCount = 0
mod.vb.crashCount = 0
mod.vb.addCount = 0

function mod:OnCombatStart(delay)
	self.vb.waveCount = 0
	self.vb.crashCount = 0
	self.vb.addCount = 0
	timerCrystalSpikesCD:Start(5.8-delay)
	timerMagmaSculptorCD:Start(7.3-delay, 1)
	timerLandSlideCD:Start(15.5-delay)
	timerMoltenCrashCD:Start(18.7-delay, 1)
	timerMagmaWaveCD:Start(60.7-delay, 1)
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 200732 then
		self.vb.crashCount = self.vb.crashCount + 1
		if self:IsTanking("player", "boss1", nil, true) then
			warnMoltenCrash:Show()
			warnMoltenCrash:Play("defensive")
		end
		timerMoltenCrashCD:Start(nil, self.vb.crashCount+1)
	elseif spellId == 200551 then
		warnCrystalSpikes:Show()
		timerCrystalSpikesCD:Start()
	elseif spellId == 200637 then
		self.vb.addCount = self.vb.addCount + 1
		warnMagmaSculptor:Show(self.vb.addCount)
		warnMagmaSculptor:Play("killbigmob")
		timerMagmaSculptorCD:Start(nil, self.vb.addCount+1)
	elseif spellId == 200700 then
		warnLandSlide:Show()
		warnLandSlide:Play("shockwave")
		timerLandSlideCD:Start()
	elseif spellId == 200404 and self:AntiSpam(8, 1) then
		self.vb.waveCount = self.vb.waveCount + 1
		warnMagmaWave:Show(shelterName)
		warnMagmaWave:Play("findshelter")
		timerMagmaWaveCD:Start(nil, self.vb.waveCount+1)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 200154 then
		if args:IsPlayer() then
			warnBurningHatredYou:Show()
			warnBurningHatredYou:Play("targetyou")
		else
			warnBurningHatred:Show(args.destName)
		end
	end
end

--1 second faster than combat log. 1 second slower than Unit event callout but that's no longer reliable.
function mod:CHAT_MSG_RAID_BOSS_EMOTE(msg)
	if msg:find("spell:200404") and self:AntiSpam(8, 1) then
		self.vb.waveCount = self.vb.waveCount + 1
		warnMagmaWave:Show(shelterName)
		warnMagmaWave:Play("findshelter")
		timerMagmaWaveCD:Start(nil, self.vb.waveCount+1)
	end
end
