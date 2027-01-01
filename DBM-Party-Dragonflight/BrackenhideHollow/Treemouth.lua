local mod	= DBM:NewMod(2473, "DBM-Party-Dragonflight", 1, 1196)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(186120)
mod:SetEncounterID(2568)
mod:SetUsedIcons(8, 7, 6, 5)
mod:SetHotfixNoticeRev(20230516000000)
--mod:SetMinSyncRevision(20211203000000)
--mod.respawnTime = 29
mod.sendMainBossGUID = true

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 376811 381770 377559 376934",
	"SPELL_CAST_SUCCESS 376811",
	"SPELL_SUMMON 376797",
	"SPELL_AURA_APPLIED 377222 378022",--377864
	"SPELL_AURA_REMOVED 377222 378022",
	"SPELL_PERIODIC_DAMAGE 378054",
	"SPELL_PERIODIC_MISSED 378054"
)

--TODO, proper phasing and timer updates
--TODO, better stack alert handling, maybe dispel special warning for RemoveDisease?
--[[
(ability.id = 376811 or ability.id = 377559 or ability.id = 376934) and type = "begincast"
 or ability.id = 377859 and type = "cast"
 or ability.id = 378022 and (type = "removebuff" or type = "applybuff")
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
 or ability.id = 381770 and type = "begincast"
--]]
local warnGraspingVines							= mod:Warning({type = "spell", spellId = 376933, color = 1, legacyOption = "announce376933spell"})
local warnConsume								= mod:Warning({type = "target", spellId = 377222, color = 3, noFilter = true, legacyOption = "announce377222target"})
local warnDecaySpray							= mod:Warning({type = "spell", spellId = 376811, color = 1, legacyOption = "announce376811spell"})
--local warnInfectiousSpit						= mod:Warning({type = "stack", spellId = 377864, color = 1, optionDefault = "Healer|RemoveDisease", legacyOption = "announce377864stack"})

--local yellInfusedStrikes						= mod:NewShortFadesYell(361966)
local warnGraspingVinesRun						= mod:Warning({type = "run", spellId = 376933, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn376933run"})
local warnGushingOoze						= mod:Warning({type = "interrupt", spellId = 381770, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn381770interrupt"})
local warnGTFO								= mod:Warning({type = "gtfo", spellId = 378054, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn378054gtfo"})
local warnVineWhip							= mod:Warning({type = "defensive", spellId = 377559, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn377559defensive"})

local timerGraspingVinesCD						= mod:NewCDTimer(47.3, 376933, nil, nil, nil, 6)
local timerConsume								= mod:NewTargetTimer(10, 377222, nil, false, 2, 3, nil, DBM_COMMON_L.DAMAGE_ICON)
local timerDecaySprayCD							= mod:NewCDTimer(40, 376811, nil, nil, nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON)
--local timerInfectiousSpitCD					= mod:NewCDTimer(20.1, 377864, nil, nil, nil, 3, nil, DBM_COMMON_L.DISEASE_ICON)
local timerVineWhipCD							= mod:NewCDTimer(16.9, 377559, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)

mod:AddInfoFrameOption(378022, true)
mod:AddSetIconOption("SetIconOnDecaySpray", 376811, true, 5, {8, 7, 6, 5})

--mod:GroupSpells(377222, 378022)--Consume with Consuming

mod.vb.addIcon = 8

function mod:OnCombatStart(delay)
	timerVineWhipCD:Start(5.1-delay)
	timerDecaySprayCD:Start(12.5-delay)
	timerGraspingVinesCD:Start(23.2-delay)
--	timerInfectiousSpitCD:Start(25.9-delay)--Restarted by vines anyways
end

function mod:OnCombatEnd()
	if self.Options.InfoFrame then
		DBM.InfoFrame:Hide()
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 376811 then
		self.vb.addIcon = 8
	elseif spellId == 381770 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnGushingOoze:Show(args.sourceName)
		warnGushingOoze:Play("kickcast")
	elseif spellId == 377559 then
		if self:IsTanking("player", "boss1", nil, true) then
			warnVineWhip:Show()
			warnVineWhip:Play("defensive")
		end
		timerVineWhipCD:Start()--16-24 now thanks to worse spell queue than before
	elseif spellId == 376934 then
		if DBM:UnitDebuff("player", 383875) then--Partially Digested
			warnGraspingVinesRun:Show()
			warnGraspingVinesRun:Play("justrun")
		else
			warnGraspingVines:Show()
		end
		timerGraspingVinesCD:Start(54.6)
		--Timer restarts
--		timerInfectiousSpitCD:Stop()
--		timerInfectiousSpitCD:Start(10.2)--No longer exists at all?
		timerVineWhipCD:Stop()
		timerVineWhipCD:Start(9)--9 second timer is started here, but will queue up if consume happens and be used near immediately when consume fades
--		timerDecaySprayCD:Stop()
--		timerDecaySprayCD:Start(33.2)--No longer restarts here
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 376811 then
		timerDecaySprayCD:Start()--40-44
	end
end

function mod:SPELL_SUMMON(args)
	local spellId = args.spellId
	if spellId == 376797 then
		if self.Options.SetIconOnDecaySpray then
			self:ScanForMobs(args.destGUID, 2, self.vb.addIcon, 1, nil, 12, "SetIconOnDecaySpray")
		end
		self.vb.addIcon = self.vb.addIcon - 1
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 377222 then--On Player
		warnConsume:CombinedShow(0.3, args.destName)
		timerConsume:Start(args.destName)
	elseif spellId == 378022 then--On Boss
		if self.Options.InfoFrame then
			DBM.InfoFrame:SetHeader(args.spellName)
			DBM.InfoFrame:Show(2, "enemyabsorb", nil, args.amount, "boss1")
		end
--	elseif spellId == 377864 then
--		local amount = args.amount or 1
--		if amount % 2 == 0 then
--			warnInfectiousSpit:Show(args.destName, amount)
--		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 377222 then
		timerConsume:Stop(args.destName)
	elseif spellId == 378022 then--On Boss
		if self.Options.InfoFrame then
			DBM.InfoFrame:Hide()
		end
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if spellId == 378054 and destGUID == UnitGUID("player") and self:AntiSpam(2, 2) then
		warnGTFO:Show(spellName)
		warnGTFO:Play("watchfeet")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE
