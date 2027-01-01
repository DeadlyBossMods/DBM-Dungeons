local mod	= DBM:NewMod(2355, "DBM-Party-BfA", 11, 1178)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(150190)
mod:SetEncounterID(2291)
mod:SetZone(2097)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 295536 295939",
	"SPELL_CAST_SUCCESS 302274 303885 301351 303553 301177 302279",
	"SPELL_AURA_APPLIED 296080 302274 303885 303252",
	"SPELL_AURA_REMOVED 296080 303885",
	"UNIT_DIED"
)

--TODO, can tank dodge wreck?
--TODO, additional warnings/timers for platform stuff?
--TODO, Verify/update non hard mode timers
--TODO, need log that lets HK lift off and MK1 or MK2 to start a new cycle of all abilities at least once
--[[
(ability.id = 295536 or ability.id = 295939) and type = "begincast"
 or (ability.id = 302274 or ability.id = 303885 or ability.id = 301351 or ability.id = 302279 or ability.id = 301177) and type = "cast"
 or (target.id = 150295 or target.id = 155760) and type = "death"
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
 --]]
 --Stage 1
 mod:AddTimerLine(DBM:EJ_GetSectionInfo(20037))
--Regular Warnings
local warnReinforcementRelay		= mod:Warning({type = "count", spellId = 301351, color = 1, legacyOption = "announce301351count"})
local warnFulminatingZap			= mod:Warning({type = "target", spellId = 302274, color = 1, optionDefault = "Healer", noFilter = true, legacyOption = "announce302274target"})

--Special Warnings
local warnCannonBlast			= mod:Warning({type = "dodge", spellId = 295536, color = 2, special = true, voiceVersion = 2, voice = "farfromline", legacyOption = "SpecWarn295536dodge"})
local warnWreck					= mod:Warning({type = "defensive", spellId = 302279, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn302279defensive"})
local warnFulminatingBurst		= mod:Warning({type = "moveto", spellId = 303885, color = 1, special = true, voiceVersion = 2, voice = "gathershare", legacyOption = "SpecWarn303885moveto"})
local yellFulminatingBurst			= mod:NewYell(303885, nil, nil, nil, "YELL")
local yellFulminatingBurstFades		= mod:NewShortFadesYell(303885, nil, nil, nil, "YELL")

--local timerCannonBlastCD			= mod:NewCDTimer(7.7, 295536, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)--7.7-13.4 variation, useless timer
local timerReinforcementRelayCD		= mod:NewCDCountTimer(32.8, 301351, nil, nil, nil, 1)
local timerWreckCD					= mod:NewCDCountTimer(24.3, 302279, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
--local timerFulminatingZapCD		= mod:NewCDCountTimer(17.0, 302274, nil, nil, nil, 3, nil, DBM_COMMON_L.HEALER_ICON)--Assumed
local timerFulminatingBurstCD		= mod:NewCDCountTimer(17.0, 303885, nil, nil, nil, 3, nil, DBM_COMMON_L.HEALER_ICON)--Hard Mode
--Stage 2
 mod:AddTimerLine(DBM:EJ_GetSectionInfo(20039))
--Regular Warnings
local warnHaywire					= mod:Warning({type = "target", spellId = 296080, color = 0, noFilter = true, legacyOption = "announce296080target"})

--Special Warnings
local warnAnnihilationRay		= mod:Warning({type = "spell", spellId = 295939, color = 2, special = true, voiceVersion = 2, voice = "phasechange", legacyOption = "SpecWarn295939spell"})
local warnAntiTresField			= mod:Warning({type = "moveto", spellId = 303252, color = 1, special = true, voiceVersion = 2, voice = "gathershare", legacyOption = "SpecWarn303252moveto"})
local yellAntiTresField				= mod:NewYell(303252)

local timerHaywire					= mod:NewBuffActiveTimer(30, 296080, nil, nil, nil, 6)
--local timerHowlingFearCD			= mod:NewCDTimer(13.4, 257791, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)

mod:AddNamePlateOption("NPAuraOnWalkieShockie", 296522, false)

mod.vb.hard = false
mod.vb.relayCount = 0
mod.vb.wreckCount = 0
--mod.vb.zapCount = 0
mod.vb.burstCount = 0
local unitTracked = {}

--[[
local function checkHardMode(self)
	local found = false
	for i = 1, 5 do
		local unitID = "boss"..i
		if UnitExists(unitID) then
			local cid = self:GetUnitCreatureId(unitID)
			if cid == 150295 then--MK1
				found = true
				timerFulminatingZapCD:Start(7.4)--SUCCESS--Assumed
				timerWreckCD:Start(14.7)--Assumed
				timerReinforcementRelayCD:Start(18.8)--Assumed
			elseif cid == 155760 then--MK2 (hard mode)
				found = true
				self.vb.hard = true
				timerFulminatingBurstCD:Start(7.4)--SUCCESS--VERIFIED
				timerWreckCD:Start(14.7)--VERIFIED
				timerReinforcementRelayCD:Start(18.8)--VERIFIED
			end
		end
	end
	if not found then
		DBM:AddMsg("checkHardMode failed, tell DBM author")
	end
end
--]]

function mod:OnCombatStart(delay)
	self.vb.hard = false
--	self:Schedule(2-delay, checkHardMode, self)
--	timerFulminatingZapCD:Start(9.2)--SUCCESS
	timerWreckCD:Start(15, 1)
	timerReinforcementRelayCD:Start(20.8, 1)
	table.wipe(unitTracked)
	if self.Options.NPAuraOnWalkieShockie then
		DBM:FireEvent("BossMod_EnableHostileNameplates")
		self:RegisterOnUpdateHandler(function()
			for i = 1, 40 do
				local UnitID = "nameplate"..i
				local GUID = UnitGUID(UnitID)
				if GUID then
					local cid = self:GetCIDFromGUID(GUID) or 0
					if cid == 155645 or cid == 152703 then--Walkie Shockie X1 and X2
						local unitPower = UnitPower(UnitID) or 0
						if not unitTracked[GUID] then unitTracked[GUID] = "None" end
						if (unitPower > 90) then
							if unitTracked[GUID] ~= "Green" then
								unitTracked[GUID] = "Green"
								DBM.Nameplate:Show(true, GUID, 276299, 463281)
							end
						elseif (unitPower > 60) then
							if unitTracked[GUID] ~= "Yellow" then
								unitTracked[GUID] = "Yellow"
								DBM.Nameplate:Hide(true, GUID, 276299, 463281)
								DBM.Nameplate:Show(true, GUID, 276299, 460954)
							end
						elseif (unitPower > 30) then
							if unitTracked[GUID] ~= "Red" then
								unitTracked[GUID] = "Red"
								DBM.Nameplate:Hide(true, GUID, 276299, 460954)
								DBM.Nameplate:Show(true, GUID, 276299, 463282)
							end
						elseif (unitPower > 10) then
							if unitTracked[GUID] ~= "Critical" then
								unitTracked[GUID] = "Critical"
								DBM.Nameplate:Hide(true, GUID, 276299, 463282)
								DBM.Nameplate:Show(true, GUID, 276299, 237521)
							end
						end
					end
				end
			end
		end, 1)
	end
end

function mod:OnCombatEnd()
	table.wipe(unitTracked)
	if self.Options.NPAuraOnWalkieShockie then
		DBM.Nameplate:Hide(true, nil, nil, nil, true, true)
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 295536 then
		warnCannonBlast:Show()
		warnCannonBlast:Play("farfromline")
	elseif spellId == 295939 then
		warnAnnihilationRay:Show()
		warnAnnihilationRay:Play("phasechange")
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 302274 then
--		self.vb.zapCount = self.vb.zapCount + 1
--		timerFulminatingZapCD:Start()
	elseif spellId == 303885 then
		self.vb.burstCount = self.vb.burstCount + 1
		timerFulminatingBurstCD:Start(nil, self.vb.burstCount+1)
	elseif spellId == 301351 or spellId == 303553 then--Regular, Hard
		self.vb.relayCount = self.vb.relayCount + 1
		warnReinforcementRelay:Show(self.vb.relayCount)
		timerReinforcementRelayCD:Start(nil, self.vb.relayCount+1)
	elseif spellId == 302279 then
		self.vb.wreckCount = self.vb.wreckCount + 1
		if self:IsTanking("player", "boss1", nil, true) then
			warnWreck:Show()
			warnWreck:Play("defensive")
		end
		timerWreckCD:Start(nil, self.vb.wreckCount+1)
	elseif spellId == 301177 then--Lift Off (haywire ended, return to stage 1)
		--TODO, need a log that didn't one phase him, might be harder to come by these days
		--[[if self.vb.hard  then
			timerFulminatingBurstCD:Start(8.4)--SUCCESS--Assumed
			timerWreckCD:Start(15.7)--Assumed
			timerReinforcementRelayCD:Start(19.8)--Assumed
		else
			timerFulminatingZapCD:Start(8.4)--SUCCESS--Assumed
			timerWreckCD:Start(15.7)--Assumed
			timerReinforcementRelayCD:Start(19.8)--Assumed
		end--]]
--		timerFulminatingZapCD:Start(16.7)--SUCCESS
		timerWreckCD:Start(22.5, self.vb.wreckCount+1)--Assumed
		timerReinforcementRelayCD:Start(29.1, self.vb.relayCount+1)--Assumed
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 296080 then
		warnHaywire:Show(args.destName)
		timerHaywire:Start()
	elseif spellId == 302274 then
		warnFulminatingZap:Show(args.destName)
	elseif spellId == 303885 then
		if args:IsPlayer() then
			warnFulminatingBurst:Show(DBM_COMMON_L.ALLY)
			yellFulminatingBurst:Yell()
			yellFulminatingBurstFades:Countdown(spellId)
		else
			warnFulminatingBurst:Show(args.destName)
		end
		warnFulminatingBurst:Play("gathershare")
	elseif spellId == 303252 then
		if args:IsPlayer() then
			warnAntiTresField:Show(DBM_COMMON_L.ALLY)
			yellAntiTresField:Yell()
		else
			warnAntiTresField:Show(args.destName)
		end
		warnAntiTresField:Play("gathershare")
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 296080 then--Haywire
		timerHaywire:Stop()
	elseif spellId == 303885 then
		if args:IsPlayer() then
			yellFulminatingBurstFades:Cancel()
		end
	end
end

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 150295 or cid == 155760 then--tank-buster-mk1/tank-buster-mk2
		timerWreckCD:Stop()
		timerReinforcementRelayCD:Stop()
--		timerFulminatingZapCD:Stop()
		timerFulminatingBurstCD:Stop()
	end
end
