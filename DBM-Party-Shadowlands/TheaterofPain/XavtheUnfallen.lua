local mod	= DBM:NewMod(2390, "DBM-Party-Shadowlands", 6, 1187)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(162329)
mod:SetEncounterID(2366)
mod:SetZone(2293)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 320644 317231 320729 339415",
	"SPELL_CAST_SUCCESS 320050 320114 331618",
	"SPELL_AURA_APPLIED 320102"
--	"SPELL_PERIODIC_DAMAGE",
--	"SPELL_PERIODIC_MISSED",
--	"UNIT_SPELLCAST_SUCCEEDED boss1"
)

--[[
ability.id = 320644 and type = "begincast"
 or (ability.id = 320050 or ability.id = 320114 or ability.id = 331618) and type = "cast"
 or (ability.id = 317231 or ability.id = 320729 or ability.id = 339415) and type = "begincast"
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
--]]
--Regular Warnings
local warnCrushingSlam				= mod:Warning({type = "count", spellId = 317231, color = 3, legacyOption = "announce317231count"})
local warnMassiveCleave				= mod:Warning({type = "count", spellId = 320729, color = 3, legacyOption = "announce320729count"})
local warnDeafeningCrash			= mod:Warning({type = "count", spellId = 339415, color = 3, legacyOption = "announce339415count"})
local warnBloodandGlory				= mod:Warning({type = "target", spellId = 320102, color = 1, noFilter = true, legacyOption = "announce320102target"})

--Special Warnings
local warnBrutalCombo			= mod:Warning({type = "defensive", spellId = 320644, color = 2, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn320644defensive"})
local warnMightofMaldraxxus		= mod:Warning({type = "dodge", spellId = 320050, color = 3, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn320050dodge"})
local warnDeafeningCrashCast		= mod:Warning({type = "stopcast", spellId = 339415, color = 1, special = true, optionDefault = false, voiceVersion = 2, difficulty = 4, voice = "stopcast", legacyOption = "SpecWarn339415cast"})
local warnBloodandGloryYou			= mod:Warning({type = "you", spellId = 320102, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn320102you"})
local warnOppressiveBanner		= mod:Warning({type = "switch", spellId = 331618, color = 1, special = true, voiceVersion = 2, voice = "attacktotem", legacyOption = "SpecWarn331618switch"})
--local warnGTFO					= mod:Warning({type = "gtfo", spellId = 257274, color = 1, special = true, voiceVersion = 8, legacyOption = "SpecWarn257274gtfo"})

local timerBrutalComboCD			= mod:NewVarCountTimer(15.8, 320644, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)--Sequenced timer
local timerMightofMaldraxxusCD		= mod:NewVarCountTimer(15.8, 320050, nil, nil, nil, 6, nil, DBM_COMMON_L.DEADLY_ICON)
local timerBloodandGloryCD			= mod:NewVarCountTimer(65.6, 320102, nil, nil, nil, 3, nil, DBM_COMMON_L.DAMAGE_ICON)
local timerOppressiveBannerCD		= mod:NewVarCountTimer(30.3, 331618, nil, nil, nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON)

mod.vb.MightCount = 0
mod.vb.MightCastCount = 0
mod.vb.brutalComboCount = 0
mod.vb.bloodCount = 0
mod.vb.bannerCount = 0

function mod:OnCombatStart(delay)
	self.vb.MightCount = 0
	self.vb.MightCastCount = 0
	self.vb.brutalComboCount = 0
	self.vb.bloodCount = 0
	self.vb.bannerCount = 0
	timerBrutalComboCD:Start(5.8-delay, 1)
	timerOppressiveBannerCD:Start(10.7-delay, 1)
	timerMightofMaldraxxusCD:Start(16.7-delay, 1)
	timerBloodandGloryCD:Start(33.9-delay, 1)--SUCCESS
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 320644 then
		self.vb.brutalComboCount = self.vb.brutalComboCount + 1
		if self:IsTanking("player", "boss1", nil, true) then
			warnBrutalCombo:Show()
			warnBrutalCombo:Play("defensive")
		end
		timerBrutalComboCD:Start("v15.8-35.2", self.vb.brutalComboCount+1)
	elseif spellId == 317231 then
		self.vb.MightCount = self.vb.MightCount + 1
		warnCrushingSlam:Show(self.vb.MightCount)
	elseif spellId == 320729 then
		self.vb.MightCount = self.vb.MightCount + 1
		warnMassiveCleave:Show(self.vb.MightCount)
	elseif spellId == 339415 then
		self.vb.MightCount = self.vb.MightCount + 1
		if (warnDeafeningCrashCast.option and self.Options[warnDeafeningCrashCast.option]) then
			warnDeafeningCrashCast:Show()
			warnDeafeningCrashCast:Play("stopcast")
		else
			warnDeafeningCrash:Show(self.vb.MightCount)
		end
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 320050 then
		self.vb.MightCount = 0
		self.vb.MightCastCount = self.vb.MightCastCount + 1
		warnMightofMaldraxxus:Show()
		warnMightofMaldraxxus:Play("watchstep")
		--"Might of Maldraxxus-320050-npc:162329-000074872F = pull:17.0, 35.1, 30.4, 35.2",
		--"Might of Maldraxxus-320050-npc:162329-0000734A7E = pull:16.9, 40.1, 30.3, 35.3",
		timerMightofMaldraxxusCD:Start("v30.4-40.1", self.vb.MightCastCount+1)--maybe also change to "v30.4-35.2"
	elseif spellId == 320114 and self:AntiSpam(5, 1) then
		self.vb.bloodCount = self.vb.bloodCount + 1
		--34.1, 70.4, 65.6
		timerBloodandGloryCD:Start("v65.6-70.4", self.vb.bloodCount+1)
	elseif spellId == 331618 then
		self.vb.bannerCount = self.vb.bannerCount + 1
		warnOppressiveBanner:Show()
		warnOppressiveBanner:Play("attacktotem")--Technically banner, but better than "kill mob"
		--"Oppressive Banner-331618-npc:162329-000074872F = pull:10.9, 30.3, 30.3, 30.4, 35.2",
		--"Oppressive Banner-331618-npc:162329-0000734A7E = pull:10.8, 30.4, 35.2, 30.4, 35.2",
		timerOppressiveBannerCD:Start("v30.4-35.2", self.vb.bannerCount+1)
		--if self.vb.bannerCount % 2 == 0 then
		--	timerOppressiveBannerCD:Start(35, self.vb.bannerCount+1)
		--else
		--	timerOppressiveBannerCD:Start(30, self.vb.bannerCount+1)
		--end
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 320102 then
		warnBloodandGlory:CombinedShow(0.3, args.destName)
		if args:IsPlayer() then
			warnBloodandGloryYou:Show()
			warnBloodandGloryYou:Play("targetyou")
		end
	end
end

--[[
function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if spellId == 309991 and destGUID == UnitGUID("player") and self:AntiSpam(2, 2) then
		warnGTFO:Show(spellName)
		warnGTFO:Play("watchfeet")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE

function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 325863 and self:AntiSpam(10, 1) then--Might of Maldraxxus

	end
end
--]]
