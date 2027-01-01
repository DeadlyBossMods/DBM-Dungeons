local mod	= DBM:NewMod(2572, "DBM-Party-WarWithin", 4, 1269)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(210108)
mod:SetEncounterID(2854)
mod:SetHotfixNoticeRev(20240717000000)
--mod:SetMinSyncRevision(20211203000000)
mod:SetZone(2652)
--mod.respawnTime = 29
mod.sendMainBossGUID = true

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 424879 424888 424903",
--	"SPELL_CAST_SUCCESS",
	"SPELL_AURA_APPLIED 424795 424889 424893"
--	"SPELL_AURA_REMOVED"
--	"SPELL_PERIODIC_DAMAGE",
--	"SPELL_PERIODIC_MISSED"
--	"UNIT_SPELLCAST_SUCCEEDED boss1"
)

--[[
(ability.id = 424879 or ability.id = 424888 or ability.id = 424903) and type = "begincast"
or ability.id = 424795 and type = "applydebuff"
or type = "dungeonencounterstart" or type = "dungeonencounterend"
--]]
--NOTE, timers are obsolete, needs new timers as of June 25th beta patch notes
--Regular Warnings
local warnRefractingBeam					= mod:Warning({type = "target", spellId = 424795, color = 2, noFilter = true, legacyOption = "announce424795target"})
local warnSeismicReverberation				= mod:Warning({type = "target", spellId = 424889, color = 2, optionDefault = "RemoveMagic|Tank", noFilter = true, legacyOption = "announce424889target"})
local warnEarthShield						= mod:Warning({type = "target", spellId = 424893, color = 2, optionDefault = false, noFilter = true, legacyOption = "announce424893target"})

--Special Warnings
local warnRefractingBeamYou				= mod:Warning({type = "you", spellId = 424795, color = 1, special = true, voiceVersion = 2, voice = "laserrun", legacyOption = "SpecWarn424795you"})
local yellRefractingBeam					= mod:NewYell(424795)
local warnEarthShatterer				= mod:Warning({type = "count", spellId = 424879, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn424879count"})
local warnSeismicSmash					= mod:Warning({type = "defensive", spellId = 424888, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn424888defensive"})
local warnVolatileSpike					= mod:Warning({type = "count", spellId = 424903, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn424903count"})
--local warnGTFO						= mod:Warning({type = "gtfo", spellId = 372820, color = 1, special = true, voiceVersion = 8, legacyOption = "SpecWarn372820gtfo"})

local timerRefractingBeamCD					= mod:NewCDCountTimer(10.9, 424795, nil, nil, nil, 3)--20 28 alternating
local timerEarthShattererCD					= mod:NewCDCountTimer(48, 424879, nil, nil, nil, 2, nil, DBM_COMMON_L.MYTHIC_ICON)
local timerSeismicSmashCD					= mod:NewCDCountTimer(23, 424888, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON..DBM_COMMON_L.HEALER_ICON)--20 28 alternating
local timerVolatileSpikeCD					= mod:NewCDCountTimer(14.5, 424903, nil, nil, nil, 3)--20 28 alternating

--local castsPerGUID = {}

mod.vb.laserCount = 0
mod.vb.shatterCount = 0
mod.vb.smashCount = 0
mod.vb.spikeCount = 0

function mod:OnCombatStart(delay)
	self.vb.laserCount = 0
	self.vb.shatterCount = 0
	self.vb.smashCount = 0
	self.vb.spikeCount = 0
	if self:IsMythic() then
		timerVolatileSpikeCD:Start(5.9-delay, 1)
		timerRefractingBeamCD:Start(13.9-delay, 1)
		timerSeismicSmashCD:Start(17.9-delay, 1)
		timerEarthShattererCD:Start(42.9-delay, 1)
	else
		timerVolatileSpikeCD:Start(5.9-delay, 1)
		timerRefractingBeamCD:Start(11.7-delay, 1)
		timerSeismicSmashCD:Start(15.4-delay, 1)
	end
end

--function mod:OnCombatEnd()

--end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 424879 then
		self.vb.shatterCount = self.vb.shatterCount + 1
		warnEarthShatterer:Show(self.vb.shatterCount)
		warnEarthShatterer:Play("aesoon")
		timerEarthShattererCD:Start(nil, self.vb.shatterCount+1)
	elseif spellId == 424888 then
		self.vb.smashCount = self.vb.smashCount + 1
		if self.vb.smashCount % 2 == 0 then
			timerSeismicSmashCD:Start(28, self.vb.smashCount+1)
		else
			timerSeismicSmashCD:Start(20, self.vb.smashCount+1)
		end
		if self:IsTanking("player", "boss1", nil, true) then
			warnSeismicSmash:Show()
			warnSeismicSmash:Play("defensive")
		end
	elseif spellId == 424903 then
		self.vb.spikeCount = self.vb.spikeCount + 1
		warnVolatileSpike:Show(self.vb.spikeCount)
		warnVolatileSpike:Play("watchstep")
		if self:IsMythic() then
			if self.vb.spikeCount % 2 == 0 then
				timerVolatileSpikeCD:Start(28, self.vb.spikeCount+1)
			else
				timerVolatileSpikeCD:Start(20, self.vb.spikeCount+1)
			end
		else
			timerVolatileSpikeCD:Start(14.6, self.vb.spikeCount+1)
		end
	end
end

--[[
function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 372858 then

	end
end
--]]

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 424795 then
		if self:AntiSpam(4, 1) then
			self.vb.laserCount = self.vb.laserCount + 1
			if self:IsMythic() then
				--14.0, 20.0, 28.0, 20.0, 28.0, 20.0
				if self.vb.laserCount % 2 == 0 then
					timerRefractingBeamCD:Start(28, self.vb.laserCount+1)
				else
					timerRefractingBeamCD:Start(20, self.vb.laserCount+1)
				end
			else
				timerRefractingBeamCD:Start(10.9, self.vb.laserCount+1)
			end
		end
		if not self:IsMythic() then
			--Mythic goes on everyone, so no need for target warning
			warnRefractingBeam:CombinedShow(0.7, args.destName)
		end
		if args:IsPlayer() then
			warnRefractingBeamYou:Show()
			warnRefractingBeamYou:Play("laserrun")
			yellRefractingBeam:Yell()
		end
	elseif spellId == 424889 then
		warnSeismicReverberation:Show(args.destName)
	elseif spellId == 424893 then
		warnEarthShield:Show(args.destName)
	end
end
--mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

--[[
function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if spellId == 372820 and destGUID == UnitGUID("player") and self:AntiSpam(3, 2) then
		warnGTFO:Show(spellName)
		warnGTFO:Play("watchfeet")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE
--]]

--[[
function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 193435 then

	end
end
--]]

--[[
function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 74859 then

	end
end
--]]
