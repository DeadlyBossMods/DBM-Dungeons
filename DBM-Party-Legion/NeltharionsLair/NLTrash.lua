if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("NLTrash", "DBM-Party-Legion", 5)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 183088 226296 202108 193505 226287 183548 193585 226406 202181 193941 226347 183539",
	"SPELL_CAST_SUCCESS 183433 183526 183088",
	"SPELL_AURA_APPLIED 200154 183407 186576 193803 201983 226388 186616",
	"UNIT_DIED"
)

--[[
(ability.id = 183088 or ability.id = 226296 or ability.id = 202108 or ability.id = 193505 or ability.id = 226287 or ability.id = 183548 or ability.id = 193585 or ability.id = 226406 or ability.id = 202181 or ability.id = 193941 or ability.id = 226347 or ability.id = 183539 or ability.id = 201983 or ability.id = 200154) and type = "begincast"
 or (ability.id = 183433 or ability.id = 183526) and type = "cast"
--]]
--TODO, HIGH chance most nameplate timers are wrong in Legion Remix, if so they'll be disabled in remix with "not self:IsRemix()" checks
local warnSubmerge						= mod:Warning({type = "spell", spellId = 183433, color = 2, legacyOption = "announce183433spell"})
local warnWarDrums						= mod:Warning({type = "spell", spellId = 183526, color = 3, legacyOption = "announce183526spell"})
local warnBurningHatred					= mod:Warning({type = "target", spellId = 200154, color = 2, legacyOption = "announce200154target"})
local warnMetamorphosis					= mod:Warning({type = "target", spellId = 193803, color = 2, optionDefault = false, noFilter = true, legacyOption = "announce193803target"})
local warnPetrifed						= mod:Warning({type = "target", spellId = 186616, color = 3, noFilter = true, legacyOption = "announce186616target"})
local warnCallWorm						= mod:Warning({type = "cast", spellId = 183548, color = 2, legacyOption = "announce183548cast"})
local warnCrush							= mod:Warning({type = "cast", spellId = 226287, color = 2, legacyOption = "announce226287cast"})
local warnPiercingShards				= mod:Warning({type = "cast", spellId = 226296, color = 3, optionDefault = "Tank|Healer", legacyOption = "announce226296cast"})
local warnFracture						= mod:Warning({type = "cast", spellId = 193505, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce193505cast"})
local warnEmberSwipe					= mod:Warning({type = "cast", spellId = 226406, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce226406cast"})
local warnImpalingShard					= mod:Warning({type = "cast", spellId = 193941, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce193941cast"})
--local warnPetrifyingTotem				= mod:Warning({type = "cast", spellId = 202108, color = 2, legacyOption = "announce202108cast"})
--Regular Warnings
local warnBound							= mod:Warning({type = "cast", spellId = 193585, color = 2, legacyOption = "announce193585cast"})
local warnStoneShatter					= mod:Warning({type = "cast", spellId = 226347, color = 2, legacyOption = "announce226347cast"})
local warnBarbedTongue					= mod:Warning({type = "cast", spellId = 183539, color = 2, legacyOption = "announce183539cast"})

--Special Warnings
local warnBurningHatredRun				= mod:Warning({type = "run", spellId = 200154, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn200154run"})
local warnCrushRun						= mod:Warning({type = "run", spellId = 226287, color = 1, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn226287run"})
local warnAvalanche					= mod:Warning({type = "dodge", spellId = 183088, color = 1, special = true, optionVersion = 3, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn183088dodge3"})
local warnPetrifyingTotemDodge			= mod:Warning({type = "dodge", spellId = 202108, color = 2, special = true, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn202108dodge"})
local warnPetrifyingCloud			= mod:Warning({type = "dispel", spellId = 186576, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn186576dispel"})
local warnFrenzy					= mod:Warning({type = "dispel", spellId = 201983, color = 1, special = true, optionDefault = "RemoveEnrage", voiceVersion = 2, voice = "enrage", legacyOption = "SpecWarn201983dispel"})
local warnStoneGaze					= mod:Warning({type = "interrupt", spellId = 202181, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn202181interrupt"})
local warnGTFO						= mod:Warning({type = "gtfo", spellId = 186576, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn186576gtfo"})

local timerSubmergeCD					= mod:NewCDNPTimer(22.7, 183433, nil, nil, nil, 5)
local timerStoneShatterCD				= mod:NewCDNPTimer(12.1, 226347, nil, nil, nil, 3)
local timerImpalingShardCD				= mod:NewCDNPTimer(15.7, 193941, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerCrushCD						= mod:NewCDNPTimer(18.2, 226287, nil, nil, nil, 3)
local timerFractureCD					= mod:NewCDNPTimer(15.7, 193505, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)--Also acts as piercing shards timer, piercing is awlays used immediately after fracture
local timerStoneGazeCD					= mod:NewCDNPTimer(20.6, 202181, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerAvalancheCD					= mod:NewCDNPTimer(19.4, 183088, nil, nil, nil, 3)
local timerPetrifyingTotemCD			= mod:NewCDNPTimer(35.1, 202108, nil, nil, nil, 3)
local timerEmberSwipeCD					= mod:NewCDNPTimer(10.9, 226406, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerFrenzyCD						= mod:NewCDNPTimer(20.6, 201983, nil, "RemoveEnrage|Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerBoundCD						= mod:NewCDNPTimer(20.6, 193585, nil, nil, nil, 5)

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc, 7 GTFO

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 183088 then
		if self:AntiSpam(3, 2) then
			warnAvalanche:Show()
			warnAvalanche:Play("watchstep")
		end
	elseif spellId == 226296 and self:AntiSpam(3, 5) then
		warnPiercingShards:Show()
	elseif spellId == 202108 then
		timerPetrifyingTotemCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnPetrifyingTotemDodge:Show()
			warnPetrifyingTotemDodge:Play("runaway")
		end
	elseif spellId == 193505 then
		timerFractureCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnFracture:Show()
		end
	elseif spellId == 226287 then
		timerCrushCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 4) then
			if (warnCrushRun.option and self.Options[warnCrushRun.option]) then
				warnCrushRun:Show()
				warnCrushRun:Play("justrun")
			else
				warnCrush:Show()
			end
		end
	elseif spellId == 183548 and self:AntiSpam(3, 5) then
		warnCallWorm:Show()
	elseif spellId == 193585 then
		timerBoundCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 6) then
			warnBound:Show()
		end
	elseif spellId == 226406 then
		timerEmberSwipeCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnEmberSwipe:Show()
		end
	elseif spellId == 193941 then
		timerImpalingShardCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnImpalingShard:Show()
		end
	elseif spellId == 202181 then
		if args:GetSrcCreatureID() == 91332 then--Stoneclaw Hunter
			timerStoneGazeCD:Start(12.1, args.sourceGUID)
		else--Stoneclaw Grubmaster
			timerStoneGazeCD:Start(13.8, args.sourceGUID)
		end
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnStoneGaze:Show(args.sourceName)
			warnStoneGaze:Play("kickcast")
		end
	elseif spellId == 226347 then
		timerStoneShatterCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnStoneShatter:Show()
		end
	elseif spellId == 183539 and self:AntiSpam(3, 5) then
		warnBarbedTongue:Show()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 183433 then
		timerSubmergeCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnSubmerge:Show()
		end
	elseif spellId == 183526 and self:AntiSpam(3, 5) then
		warnWarDrums:Show()
	elseif spellId == 183088 then
		timerAvalancheCD:Start(18.3, args.sourceGUID)--19.4 - 1.1
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 200154 then
		if args:IsPlayer() then
			warnBurningHatredRun:Show()
			warnBurningHatredRun:Play("justrun")
		else
			warnBurningHatred:Show(args.destName)
		end
	elseif (spellId == 183407 or spellId == 226388) and args:IsPlayer() and self:AntiSpam(3, 7) then
		warnGTFO:Show(args.spellName)
		warnGTFO:Play("watchfeet")
	elseif spellId == 186576 then
		if args:IsPlayer() then
			warnGTFO:Show(args.spellName)
			warnGTFO:Play("watchfeet")
		elseif self:CheckDispelFilter("magic") then
			warnPetrifyingCloud:Show(args.destName)
			warnPetrifyingCloud:Play("helpdispel")
		end
	elseif spellId == 193803 and self:AntiSpam(3, 6) then
		warnMetamorphosis:Show(args.destName)
	elseif spellId == 201983 then
		timerFrenzyCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 3) then
			warnFrenzy:Show(args.destName)
			warnFrenzy:Play("enrage")
		end
	elseif spellId == 186616 then
		warnPetrifed:Show(args.destName)
	end
end

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 91001 then--Tarspitter Lurker
		timerSubmergeCD:Stop(args.destGUID)
	elseif cid == 91332 then--Stoneclaw Hunter
		timerStoneShatterCD:Stop(args.destGUID)
	elseif cid == 98406 then--Embershard Scorpion
		timerImpalingShardCD:Stop(args.destGUID)
	elseif cid == 101438 then--Vileshard Chunk
		timerCrushCD:Stop(args.destGUID)
	elseif cid == 91000 then--Vileshard Hulk
		timerFractureCD:Stop(args.destGUID)
	elseif cid == 91006 then--Rockback Gnasher
		timerStoneGazeCD:Stop(args.destGUID)
	elseif cid == 102404 then--Stoneclaw Grubmaster
		timerStoneShatterCD:Stop(args.destGUID)
	elseif cid == 90997 then--Mightstone breaker
		timerAvalancheCD:Stop(args.destGUID)
	elseif cid == 90998 then--Blightshard Shaper
		timerPetrifyingTotemCD:Stop(args.destGUID)
	elseif cid == 102295 or cid == 102287 or cid == 113536 or cid == 113537 then--Emberhusk Dominator
		timerEmberSwipeCD:Stop(args.destGUID)
		timerFrenzyCD:Stop(args.destGUID)
	elseif cid == 102232 then--Rockbound Trapper
		timerBoundCD:Stop(args.destGUID)
	end
end
