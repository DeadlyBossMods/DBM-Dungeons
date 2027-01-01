local mod	= DBM:NewMod(2413, "DBM-Party-Shadowlands", 4, 1185)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(164218)
mod:SetEncounterID(2381)
mod:SetHotfixNoticeRev(20250808000000)
--mod:SetMinSyncRevision(20211203000000)
mod:SetZone(2287)

mod:RegisterCombat("combat")

--Custom Sounds on cast/cooldown expiring
mod:AddCustomAlertSoundOption(323142, true, 2)--Telekinetic Toss
mod:AddCustomAlertSoundOption(323236, true, 2)--Unleashed Suffering
mod:AddCustomAlertSoundOption(1236973, true, 2)--Erupting Torment
mod:AddCustomAlertSoundOption(328791, true, 2)--Ritual of Woe
--Custom timer colors, countdowns, and disables
mod:AddCustomTimerOptions(323142, true, 3, 0)
mod:AddCustomTimerOptions(323236, true, 3, 0)
mod:AddCustomTimerOptions(1236973, true, 3, 0)
mod:AddCustomTimerOptions(328791, true, 5, 0)
function mod:OnLimitedCombatStart()
	self:EnableAlertOptions(323142, 511, "farfromline", 2)
	self:EnableAlertOptions(323236, 512, "frontal", 15)
	self:EnableAlertOptions(1236973, 514, "justrun", 3)
	self:EnableAlertOptions(328791, 516, "helpsoak", 7)

	self:EnableTimelineOptions(323142, 511)
	self:EnableTimelineOptions(323236, 512)
	self:EnableTimelineOptions(1236973, 514)
	self:EnableTimelineOptions(328791, 516)
end

--[[
mod:RegisterEventsInCombat(
	"SPELL_CAST_START 323393 323236 328791 327885 1236973 329104",
	"SPELL_CAST_SUCCESS 329113 323142"--323437
)
--]]

--[[
(ability.id = 323393 or ability.id = 328791 or ability.id = 323236 or ability.id = 327885 or ability.id = 1236973 or ability.id = 329104) and type = "begincast"
 or (ability.id = 329113 or ability.id = 323437) and type = "cast"
 or ability.id = 323143 and type = "applybuff"
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
--]]
--[[
local warnTelekineticToss			= mod:Warning({type = "count", spellId = 323142, color = 1, legacyOption = "announce323142count"})
--local warnStigmaofPride			= mod:Warning({type = "target", spellId = 323437, color = 3, noFilter = true, legacyOption = "announce323437target"})

local warnUnleashedSuffering	= mod:Warning({type = "dodgecount", spellId = 323236, color = 2, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn323236dodgecount"})
local warnTelekineticOnslaught	= mod:Warning({type = "dodge", spellId = 329113, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn329113dodge"})
local warnEruptingTorment		= mod:Warning({type = "runcount", spellId = 1236973, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn1236973runcount"})--327885
local warnRitualofWoe			= mod:Warning({type = "soakcount", spellId = 328791, color = 1, special = true, voiceVersion = 7, voice = "helpsoak", legacyOption = "SpecWarn328791soakcount"})
--local warnGTFO				= mod:Warning({type = "gtfo", spellId = 257274, color = 1, special = true, voiceVersion = 8})

local timerTelekineticTossCD		= mod:NewVarCountTimer("v9.7-12.5", 323142, nil, nil, nil, 3)
local timerUnleashedSufferingCD		= mod:NewVarCountTimer("v21.8-24.3", 323236, nil, nil, nil, 3)
--local timerStigmaofPrideCD		= mod:NewCDTimer(27.8, 323437, nil, nil, nil, 5, nil, DBM_COMMON_L.HEALER_ICON)
local timerEruptingTormentCD		= mod:NewVarCountTimer("v23-24.3", 1236973, nil, nil, nil, 3)
--Other phasae
local timerRitualofWoeCD			= mod:NewVarCountTimer(8.2, 328791, nil, nil, nil, 2)

mod.vb.tossCount = 0
mod.vb.sufferingCount = 0
mod.vb.tormentCount = 0
mod.vb.woeCount = 0

function mod:OnCombatStart(delay)
	self.vb.tossCount = 0
	self.vb.sufferingCount = 0
	self.vb.tormentCount = 0
	self.vb.woeCount = 0
	--timerStigmaofPrideCD:Start(6.5-delay)--SUCCESS
	timerTelekineticTossCD:Start(8-delay, 1)
	timerUnleashedSufferingCD:Start(14.5-delay, 1)--But sometimes never cast and boss goes into more tosses instead
	timerEruptingTormentCD:Start(25.4-delay, 1)
end

function mod:OnCombatEnd()
	if self.Options.InfoFrame then
		DBM.InfoFrame:Hide()
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 323393 or spellId == 328791 then--328791 is challenge (all statues), 323393 is non challenge (1 statue)
		self.vb.woeCount = self.vb.woeCount + 1
		warnRitualofWoe:Show(self.vb.woeCount)
		warnRitualofWoe:Play("helpsoak")
		timerRitualofWoeCD:Stop()--Avoid false debug in debugmode
	elseif spellId == 323236 then--event fires multiple times
		self.vb.sufferingCount = self.vb.sufferingCount + 1
		warnUnleashedSuffering:Show(self.vb.sufferingCount)
		warnUnleashedSuffering:Play("shockwave")
		timerUnleashedSufferingCD:Start(21.8, self.vb.sufferingCount+1)
	elseif spellId == 327885 or spellId == 1236973 then
		self.vb.tormentCount = self.vb.tormentCount + 1
		warnEruptingTorment:Show(self.vb.tormentCount)
		warnEruptingTorment:Play("justrun")
		timerEruptingTormentCD:Stop()--Avoid false debug in debugmode
	elseif spellId == 329104 then--Door of Shadows (cast before Telekinetic Onslaught but slightly less accurate)
		timerTelekineticTossCD:Stop()
		--timerStigmaofPrideCD:Stop()
		timerUnleashedSufferingCD:Stop()
		timerRitualofWoeCD:Start("v9.7-11", self.vb.woeCount+1)
--		timerStigmaofPrideCD:Start(17.6)--Never recast?
		timerEruptingTormentCD:Start("v23-24.3", self.vb.tormentCount+1)
		timerTelekineticTossCD:Start("v29.1-30.4", self.vb.tossCount+1)
		timerUnleashedSufferingCD:Start("v35.1-36.4", self.vb.sufferingCount+1)
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 329113 then
		warnTelekineticOnslaught:Show()
		warnTelekineticOnslaught:Play("watchstep")
	elseif spellId == 323142 then
		self.vb.tossCount = self.vb.tossCount + 1
		warnTelekineticToss:Show(self.vb.tossCount)
		timerTelekineticTossCD:Start(nil, self.vb.tossCount+1)
	end
end
--]]
