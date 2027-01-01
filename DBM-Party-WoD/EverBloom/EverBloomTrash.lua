if DBM:IsRestricted() then return end
if (DBM:GetTOC() < 100200) then return end--DO NOT DELETE DO NOT DELETE DO NOT DELETE. We don't want this module loading in wod classic (if that happens heh)
local mod	= DBM:NewMod("EverBloomTrash", "DBM-Party-WoD", 5)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)
mod:SetZone(1279)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 164965 165213 169657 169445 164887 169494 169839 426845 169840 426974",
	"SPELL_CAST_SUCCESS 165213 172578 165123 426500 427223",
	"SPELL_INTERRUPT",
	"SPELL_AURA_APPLIED 164965 169658 165123 169495 426500",
	"UNIT_DIED"
)

--[[
(ability.id = 164965 or ability.id = 165213 or ability.id = 169657 or ability.id = 169445 or ability.id = 164887 or ability.id = 169494 or ability.id = 169839 or ability.id = 426845 or ability.id = 169840 or ability.id = 426974) and type = "begincast"
 or (ability.id = 165213 or ability.id = 172578 or ability.id = 165123 or ability.id = 426500 or ability.id = 427223) and type = "cast"
--]]
local warnPoisonousClaws						= mod:Warning({type = "spell", spellId = 169657, color = 2, optionDefault = "Tank", legacyOption = "announce169657spell"})
local warnSpatialDisruption						= mod:Warning({type = "spell", spellId = 426974, color = 1, legacyOption = "announce426974spell"})
--Regular Warnings
local warnEnragedGrowth							= mod:Warning({type = "cast", spellId = 165213, color = 3, legacyOption = "announce165213cast"})
local warnChokingVines							= mod:Warning({type = "cast", spellId = 164965, color = 2, legacyOption = "announce164965cast"})
local warnNoxiousEruption						= mod:Warning({type = "cast", spellId = 169445, color = 2, legacyOption = "announce169445cast"})
local warnHealingWaters							= mod:Warning({type = "cast", spellId = 164887, color = 2, legacyOption = "announce164887cast"})
local warnVenomBurst							= mod:Warning({type = "target", spellId = 165123, color = 3, noFilter = true, legacyOption = "announce165123target"})
local warnGnarledroots							= mod:Warning({type = "target", spellId = 426500, color = 2, noFilter = true, legacyOption = "announce426500target"})

--Special Warnings
local warnBoundingWhirl						= mod:Warning({type = "spell", spellId = 172578, color = 4, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn172578spell"})
local warnCinderboltSalvo					= mod:Warning({type = "spell", spellId = 427223, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn427223spell"})
--local warnSpatialDisruptionSpecial				= mod:Warning({type = "spell", spellId = 426974, color = 2, special = true, voiceVersion = 13, legacyOption = "SpecWarn426974spell"})--Option collision requires review
local warnColdFusion						= mod:Warning({type = "dodge", spellId = 426845, color = 2, special = true, voiceVersion = 2, voice = "watchorb", legacyOption = "SpecWarn426845dodge"})
local warnVenomBurstMoveAway						= mod:Warning({type = "moveaway", spellId = 165123, color = 1, special = true, voiceVersion = 2, voice = "range5", legacyOption = "SpecWarn165123moveaway"})
local yellnVenomBurst							= mod:NewYell(165123)
local warnEnragedGrowthInterrupt						= mod:Warning({type = "interrupt", spellId = 165213, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn165213interrupt"})
local warnChokingVinesInterrupt						= mod:Warning({type = "interrupt", spellId = 164965, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn164965interrupt"})
local warnHealingWatersInterrupt						= mod:Warning({type = "interrupt", spellId = 164887, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn164887interrupt"})
local warnPyroblast							= mod:Warning({type = "interrupt", spellId = 169839, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn169839interrupt"})
local warnFrostbolt							= mod:Warning({type = "interrupt", spellId = 169840, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn169840interrupt"})
local warnChokingVinesDispel				= mod:Warning({type = "dispel", spellId = 164965, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn164965dispel"})
local warnVenomBurstDispel					= mod:Warning({type = "dispel", spellId = 165123, color = 1, special = true, optionDefault = "RemovePoison", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn165123dispel"})
--local warnDreadpetalToxinDispel				= mod:Warning({type = "dispel", spellId = 164886, color = 1, special = true, optionDefault = "RemovePoison", voiceVersion = 2, legacyOption = "SpecWarn164886dispel"})
local warnPoisonClawsDispel					= mod:Warning({type = "dispel", spellId = 169658, color = 1, special = true, optionDefault = "RemovePoison", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn169658dispel"})
local warnGTFO								= mod:Warning({type = "gtfo", spellId = 169495, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn169495gtfo"})

local timerRP									= mod:NewRPTimer(68)
local timerEnragedGrowthCD						= mod:NewCDNPTimer(12.8, 165213, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--CD from success or interrupt
local timerChokingVinesCD						= mod:NewCDNPTimer(20.6, 164965, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerBoundingWhirlCD						= mod:NewCDNPTimer(16.5, 172578, nil, nil, nil, 3)
local timerPoisonousClawsCD						= mod:NewCDNPTimer(16.5, 169657, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerVenomBurstCD							= mod:NewCDNPTimer(10.6, 165123, nil, nil, nil, 3)
local timerHealingWatersCD						= mod:NewCDNPTimer(19.4, 164887, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerLivingLeavesCD						= mod:NewCDNPTimer(18.1, 169494, nil, nil, nil, 3)
local timerGnarledRootsCD						= mod:NewCDNPTimer(18.1, 426500, nil, nil, nil, 3)
local timerPyroblastCD							= mod:NewCDNPTimer(8, 169839, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--8-13 window, quite large
local timerCinderboltSalvoCD					= mod:NewCDNPTimer(18.2, 427223, nil, nil, nil, 2)
local timerFrostboltCD							= mod:NewCDNPTimer(6, 169840, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerColdfusionCD							= mod:NewCDNPTimer(21.8, 426845, nil, nil, nil, 3)--21.8-25, maybe shorter
local timerSpatialDisruptionCD					= mod:NewCDNPTimer(19.5, 426974, nil, nil, nil, 3)

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc, 7 off interrupt, 8 GTFO

--"<6.63 00:47:46> [BOSS_KILL] 1751#Archmage Sol", -- [39]
--"<8.41 00:47:48> [CHAT_MSG_MONSTER_SAY] You! Maybe there is still time. The portal atop this outpost is a direct link to our world-- to Stormwind! The genesaur...#Undermage Kesalon###Omegal##0#0##0#381#nil#0#false#false#false#false", -- [49]
--"<21.76 00:48:01> [UNIT_SPELLCAST_SUCCEEDED] Yalnu(100.0%-0.0%){Target:??} -Teleport Out- [[target:Cast-3-4210-1279-28404-142193-000103D191:142193]]", -- [51]
--"<33.92 00:48:13> [CLEU] SPELL_CAST_START#Creature-0-4210-1279-28404-85496-000003D0DD#Undermage Kesalon##nil#170738#Pyroblast#nil#nil", -- [52]
--"<37.41 00:48:17> [CLEU] SPELL_CAST_SUCCESS#Creature-0-4210-1279-28404-85496-000003D0DD#Undermage Kesalon##nil#170738#Pyroblast#nil#nil", -- [53]
--"<38.77 00:48:18> [CLEU] SPELL_CAST_SUCCESS#Creature-0-4210-1279-28404-85496-000003D0DD#Undermage Kesalon##nil#170741#Pyroblast#nil#nil", -- [56]
--"<40.01 00:48:19> [CHAT_MSG_MONSTER_SAY] If that beast crosses through, the unchecked growth will choke the whole of Azeroth! Hurry!#Undermage Kesalon###Omegal##0#0##0#382#nil#0#false#false#false#false", -- [58]
function mod:PortalRP()
	timerRP:Start(34.3)--Approx, just using yell + 1
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if not self:IsValidWarning(args.sourceGUID) then return end
	if spellId == 164965 then
		timerChokingVinesCD:Start(nil, args.sourceGUID)
		if (warnChokingVinesInterrupt.option and self.Options[warnChokingVinesInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnChokingVinesInterrupt:Show(args.sourceName)
			warnChokingVinesInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnChokingVines:Show()
		end
	elseif spellId == 165213 then
		--Timer not started here, we only start CD if successfully kicked or successfully cast because otherwise it doesn't go on cooldown
		if (warnEnragedGrowthInterrupt.option and self.Options[warnEnragedGrowthInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnEnragedGrowthInterrupt:Show(args.sourceName)
			warnEnragedGrowthInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnEnragedGrowth:Show()
		end
	elseif spellId == 164887 then
		timerHealingWatersCD:Start(nil, args.sourceGUID)
		if (warnHealingWatersInterrupt.option and self.Options[warnHealingWatersInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnHealingWatersInterrupt:Show(args.sourceName)
			warnHealingWatersInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnHealingWaters:Show()
		end
	elseif spellId == 169657 then
		timerPoisonousClawsCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnPoisonousClaws:Show()
		end
	elseif spellId == 169445 then
		if self:AntiSpam(3, 6) then
			warnNoxiousEruption:Show()
		end
	elseif spellId == 169494 then
		timerLivingLeavesCD:Start(nil, args.sourceGUID)
	elseif spellId == 169839 then
		timerPyroblastCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnPyroblast:Show(args.sourceName)
			warnPyroblast:Play("kickcast")
		end
	elseif spellId == 426845 then
		timerColdfusionCD:Start(nil, args.sourceGUID)
		warnColdFusion:Show()
		warnColdFusion:Play("watchorb")
	elseif spellId == 169840 then
		timerFrostboltCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnFrostbolt:Show(args.sourceName)
			warnFrostbolt:Play("kickcast")
		end
	elseif spellId == 426974 then
		timerSpatialDisruptionCD:Start(nil, args.sourceGUID)
		--Not antispammed on purpose, it's too unique of a mechanic to bundle with any other mechanic
		warnSpatialDisruption:Show()
		--warnSpatialDisruptionSpecial:Play("pullin")
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 165213 then
		timerEnragedGrowthCD:Start(nil, args.sourceGUID)
	elseif spellId == 172578 then
		timerBoundingWhirlCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnBoundingWhirl:Show()
			warnBoundingWhirl:Play("justrun")
		end
	elseif spellId == 165123 then
		timerVenomBurstCD:Start(nil, args.sourceGUID)
	elseif spellId == 426500 then
		timerGnarledRootsCD:Start(nil, args.sourceGUID)
	elseif spellId == 427223 then
		timerCinderboltSalvoCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 4) then
			warnCinderboltSalvo:Show()
			warnCinderboltSalvo:Play("aesoon")
		end
	end
end

function mod:SPELL_INTERRUPT(args)
	if type(args.extraSpellId) == "number" and args.extraSpellId == 165213 then
		timerEnragedGrowthCD:Start(nil, args.destGUID)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 164965 and args:IsDestTypePlayer() and self:CheckDispelFilter("magic") and self:AntiSpam(3, 3) then
		warnChokingVinesDispel:Show(args.destName)
		warnChokingVinesDispel:Play("helpdispel")
--	elseif spellId == 164886 and args:IsDestTypePlayer() then
--		local amount = args.amount or 1
--		if amount >= 6 and self:CheckDispelFilter("poison") and self:AntiSpam(3, 3) then
--			warnDreadpetalToxinDispel:Show(args.destName)
--			warnDreadpetalToxinDispel:Play("helpdispel")
--		end
	elseif spellId == 169658 and args:IsDestTypePlayer() and self:CheckDispelFilter("poison") and self:AntiSpam(3, 3) then
		warnPoisonClawsDispel:Show(args.destName)
		warnPoisonClawsDispel:Play("helpdispel")
	elseif spellId == 165123 and args:IsDestTypePlayer() and self:CheckDispelFilter("poison") and self:AntiSpam(3, 3) then
		warnVenomBurstDispel:Show(args.destName)
		warnVenomBurstDispel:Play("helpdispel")
	elseif spellId == 165123 then
		if args:IsPlayer() then
			if self:AntiSpam(4, 5) then
				warnVenomBurstMoveAway:Show()
				warnVenomBurstMoveAway:Play("range5")
				yellnVenomBurst:Yell()
			end
		else
			warnVenomBurst:Show(args.destName)
		end
	elseif spellId == 169495 and args:IsPlayer() and self:AntiSpam(3, 8) then--Living Leaves
		warnGTFO:Show(args.spellName)
		warnGTFO:Play("watchfeet")
	elseif spellId == 426500 then
		warnGnarledroots:CombinedShow(0.5, args.destName)
	end
end

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 81819 then--Everbloom Naturalist
		timerChokingVinesCD:Stop(args.destGUID)
	elseif cid == 81985 then--Everbloom Tender/Everbloom Cultivator
		timerEnragedGrowthCD:Stop(args.destGUID)
	elseif cid == 86372 then--Melded Berserker
		timerBoundingWhirlCD:Stop(args.destGUID)
	elseif cid == 84767 then--Twisted Abomination
		timerPoisonousClawsCD:Stop(args.destGUID)
	elseif cid == 82039 then--Rockspine Stinger
		timerVenomBurstCD:Stop(args.destGUID)
	elseif cid == 81820 then--Everbloom Mender
		timerHealingWatersCD:Stop(args.destGUID)
	elseif cid == 81984 then--Gnarlroot
		timerLivingLeavesCD:Stop(args.destGUID)
		timerGnarledRootsCD:Stop(args.destGUID)
	elseif cid == 84957 then--Putrid Pyromancer
		timerPyroblastCD:Stop(args.destGUID)
		timerCinderboltSalvoCD:Stop(args.destGUID)
	elseif cid == 84989 then--Infested Icecaller
		timerFrostboltCD:Stop(args.destGUID)
		timerColdfusionCD:Stop(args.destGUID)
	elseif cid == 84990 then--Addled Acanomancer
		timerSpatialDisruptionCD:Stop(args.destGUID)
	end
end

--[[
function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if spellId == 340324 and destGUID == UnitGUID("player") and self:AntiSpam(2, 8) then
		warnGTFO:Show(spellName)
		warnGTFO:Play("watchfeet")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE
--]]
