local mod	= DBM:NewMod(2586, "DBM-Party-WarWithin", 7, 1272)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(210271)
mod:SetEncounterID(2900)
mod:SetHotfixNoticeRev(20240425000000)
--mod:SetMinSyncRevision(20211203000000)
mod:SetZone(2661)
--mod.respawnTime = 29
mod.sendMainBossGUID = true

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 442525 432198 432179 432229",
--	"SPELL_CAST_SUCCESS",
	"SPELL_AURA_APPLIED 431896 432182",
	"SPELL_AURA_REMOVED 442525 431896",
	"SPELL_PERIODIC_DAMAGE 432196",
	"SPELL_PERIODIC_MISSED 432196"
--	"UNIT_SPELLCAST_SUCCEEDED"--All units since we need to find adds casting it (unless boss does)
)

--TODO, or use 442611 removed (Disregard) if happy hour removed doesn't work
--TODO, upgrade brawl to higher prio warning?, assuming detection even valid
--[[
(ability.id = 442525 or ability.id = 432198 or ability.id = 432179 or ability.id = 432229) and type = "begincast"
 or ability.id = 442525
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
--]]
--Regular Warnings
local warnHappyHour							= mod:Warning({type = "spell", spellId = 442525, color = 2, legacyOption = "announce442525spell"})
local warnHappyHourOver						= mod:Warning({type = "ends", spellId = 442525, color = 1, legacyOption = "announce442525ends"})
local warnThrowCinderbrew					= mod:Warning({type = "count", spellId = 432179, color = 1, legacyOption = "announce432179count"})

--Special Warnings
local warnThrowCinderBrew				= mod:Warning({type = "you", spellId = 432179, color = 1, special = true, voiceVersion = 17, voice = "debuffyou", legacyOption = "SpecWarn432179you"})
local warnBlazingBelch					= mod:Warning({type = "dodgecount", spellId = 432198, color = 2, special = true, voiceVersion = 2, voice = "breathsoon", legacyOption = "SpecWarn432198dodgecount"})
local warnKegSmash						= mod:Warning({type = "count", spellId = 432229, color = 1, special = true, voiceVersion = 2, voice = "carefly", legacyOption = "SpecWarn432229count"})
local warnBrawl							= mod:Warning({type = "dodge", spellId = 445180, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn445180dodge"})
local warnGTFO							= mod:Warning({type = "gtfo", spellId = 432196, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn432196gtfo"})

local timerBlazingBelchCD					= mod:NewCDCountTimer(23, 432198, nil, nil, nil, 3)
local timerThrowCinderbrewCD				= mod:NewCDCountTimer(17.8, 432179, nil, nil, nil, 3)
local timerKegSmashCD						= mod:NewVarCountTimer("v13.7-14.5", 432229, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)

mod:AddNamePlateOption("NPAuraOnThirsty", 431896)

mod.vb.happyHourCount = 0
mod.vb.belchCount = 0
mod.vb.cinderbrewCount = 0
mod.vb.kegCount = 0

function mod:OnCombatStart(delay)
	self.vb.happyHourCount = 0
	self.vb.belchCount = 0
	self.vb.cinderbrewCount = 0
	self.vb.kegCount = 0
	timerKegSmashCD:Start(5.2, 1)
	timerThrowCinderbrewCD:Start(10.1, 1)
	timerBlazingBelchCD:Start(14.3, 1)
	if self.Options.NPAuraOnThirsty then
		DBM:FireEvent("BossMod_EnableHostileNameplates")
	end
end

function mod:OnCombatEnd()
	if self.Options.NPAuraOnThirsty then
		DBM.Nameplate:Hide(true, nil, nil, nil, true, true)
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 442525 then
		self.vb.happyHourCount = self.vb.happyHourCount + 1
		warnHappyHour:Show()
		timerBlazingBelchCD:Stop()
		timerThrowCinderbrewCD:Stop()
		timerKegSmashCD:Stop()
	elseif spellId == 432198 then
		self.vb.belchCount = self.vb.belchCount + 1
		warnBlazingBelch:Show(self.vb.belchCount)
		warnBlazingBelch:Play("breathsoon")
		timerBlazingBelchCD:Start(nil, self.vb.belchCount+1)
	elseif spellId == 432179 then
		self.vb.cinderbrewCount = self.vb.cinderbrewCount + 1
		warnThrowCinderbrew:Show(self.vb.cinderbrewCount)
		timerThrowCinderbrewCD:Start(nil, self.vb.cinderbrewCount+1)
	elseif spellId == 432229 then
		self.vb.kegCount  = self.vb.kegCount + 1
		if self:IsTanking("player", "boss1", nil, true) then
			warnKegSmash:Show(self.vb.kegCount)
			warnKegSmash:Play("carefly")
		end
		timerKegSmashCD:Start(nil, self.vb.kegCount+1)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 431896 then
		if self.Options.NPAuraOnThirsty then
			DBM.Nameplate:Show(true, args.destGUID, spellId)
		end
	elseif spellId == 432182 and args:IsPlayer() then
		warnThrowCinderBrew:Show()
		warnThrowCinderBrew:Play("debuffyou")
	end
end
--mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 442525 then--Happy Hour
		self.vb.belchCount = 0
		self.vb.cinderbrewCount = 0
		self.vb.kegCount = 0
		warnHappyHourOver:Show()
		if self:IsMythic() then
			warnBrawl:Show()
			warnBrawl:Play("watchstep")
		end
		timerKegSmashCD:Start(8.4, 1)
		timerThrowCinderbrewCD:Start(13.2, 1)
		timerBlazingBelchCD:Start(16.7, 1)
	elseif spellId == 431896 then
		if self.Options.NPAuraOnThirsty then
			DBM.Nameplate:Hide(true, args.destGUID, spellId)
		end
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if spellId == 432196 and destGUID == UnitGUID("player") and self:AntiSpam(3, 2) then
		warnGTFO:Show(spellName)
		warnGTFO:Play("watchfeet")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE

--[[
function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 193435 then

	end
end
--]]
