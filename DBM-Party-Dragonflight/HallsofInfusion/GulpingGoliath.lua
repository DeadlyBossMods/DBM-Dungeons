local mod	= DBM:NewMod(2507, "DBM-Party-Dragonflight", 8, 1204)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(189722)
mod:SetEncounterID(2616)
mod:SetHotfixNoticeRev(20230507000000)
--mod:SetMinSyncRevision(20211203000000)
--mod.respawnTime = 29
mod.sendMainBossGUID = true

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 385551 385181 385531 385442",
	"SPELL_AURA_APPLIED 385743 374389",
	"SPELL_AURA_APPLIED_DOSE 385743 374389",
	"SPELL_AURA_REMOVED 374389",
	"SPELL_AURA_REMOVED_DOSE 374389"
)

--[[
(ability.id = 385551 or ability.id = 385181 or ability.id = 385531 or ability.id = 385442) and type = "begincast"
 or ability.id = 385743
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
 or (source.type = "NPC" and source.firstSeen = timestamp) or (target.type = "NPC" and target.firstSeen = timestamp)
--]]
--TODO, actually detect gulp target or is it no one specific?
--Regular Warnings
local warnHangry								= mod:Warning({type = "spell", spellId = 385743, color = 1, optionDefault = "Tank|Healer", legacyOption = "announce385743spell"})
local warnBodySlam								= mod:Warning({type = "target", spellId = 385531, color = 2, noFilter = true, legacyOption = "announce385531target"})
local warnToxicEff								= mod:Warning({type = "count", spellId = 385442, color = 2, legacyOption = "announce385442count"})

--Special Warnings
local warnGulpSwogToxin						= mod:Warning({type = "stackyou", spellId = 374389, color = 1, special = true, stacks = 8, voiceVersion = 6, voice = "stackhigh", legacyOption = "SpecWarn374389stack"})
local warnGulp								= mod:Warning({type = "runcount", spellId = 385551, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn385551runcount"})
local warnHangryDispel							= mod:Warning({type = "dispel", spellId = 385743, color = 1, special = true, optionDefault = "RemoveEnrage", voiceVersion = 2, voice = "enrage", legacyOption = "SpecWarn385743dispel"})
local warnOverpoweringCroak					= mod:Warning({type = "dodgecount", spellId = 385187, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn385187dodgecount"})--385181 is cast but lacks tooltip, so damage Id used for tooltip/option
local warnBodySlamMoveAway							= mod:Warning({type = "moveaway", spellId = 385531, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn385531moveaway"})
local yellBodySlam								= mod:NewYell(385531)

local timerGulpCD								= mod:NewCDCountTimer(38.8, 385551, nil, nil, nil, 3)
local timerOverpoweringCroakCD					= mod:NewCDCountTimer(37.7, 385187, nil, nil, nil, 2)--Tough to classify, it's aoe, it's targeted dodge, and it's adds
local timerBellySlamCD							= mod:NewCDTimer(37.7, 385531, nil, nil, nil, 3)
local timerToxicEffluviaaCD						= mod:NewCDCountTimer(26.7, 385442, nil, nil, nil, 5, nil, DBM_COMMON_L.HEALER_ICON)

mod:AddInfoFrameOption(374389, "RemovePoison")

local toxinStacks = {}

mod.vb.gulpCount = 0
mod.vb.croakCount = 0
mod.vb.toxicCount = 0

function mod:BodySlamTarget(targetname)
	if not targetname then return end
	if targetname == UnitName("player") then
		warnBodySlamMoveAway:Show()
		warnBodySlamMoveAway:Play("runout")
		yellBodySlam:Yell()
	else
		warnBodySlam:Show(targetname)
	end
end

function mod:OnCombatStart(delay)
	table.wipe(toxinStacks)
	self.vb.gulpCount = 0
	self.vb.croakCount = 0
	self.vb.toxicCount = 0
	timerOverpoweringCroakCD:Start(8-delay, 1)
	timerGulpCD:Start(17.8-delay, 1)
	timerToxicEffluviaaCD:Start(29.9-delay, 1)
	timerBellySlamCD:Start(38.4-delay)
	if self.Options.InfoFrame then
		DBM.InfoFrame:SetHeader(DBM:GetSpellName(374389))
		DBM.InfoFrame:Show(5, "table", toxinStacks, 1)
	end
end

function mod:OnCombatEnd()
	if self.Options.InfoFrame then
		DBM.InfoFrame:Hide()
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 385551 then
		self.vb.gulpCount = self.vb.gulpCount + 1
		warnGulp:Show(self.vb.gulpCount)
		warnGulp:Play("justrun")
		timerGulpCD:Start(self.vb.gulpCount == 1 and 47.3 or 37.6, self.vb.gulpCount+1)
	elseif spellId == 385181 then
		self.vb.croakCount = self.vb.croakCount + 1
		warnOverpoweringCroak:Show(self.vb.croakCount)
		warnOverpoweringCroak:Play("aesoon")
		warnOverpoweringCroak:ScheduleVoice(2, "watchstep")
		timerOverpoweringCroakCD:Start(nil, self.vb.croakCount+1)
	elseif spellId == 385531 then
		self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "BodySlamTarget", 0.1, 6, true)
		timerBellySlamCD:Start()
	elseif spellId == 385442 then
		self.vb.toxicCount = self.vb.toxicCount + 1
		warnToxicEff:Show(self.vb.toxicCount)
		timerToxicEffluviaaCD:Start(nil, self.vb.toxicCount+1)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 385743 then
		if (warnHangryDispel.option and self.Options[warnHangryDispel.option]) then
			warnHangryDispel:Show(args.destName)
			warnHangryDispel:Play("enrage")
		else
			warnHangry:Show()
		end
	elseif spellId == 374389 then
		local amount = args.amount or 1
		toxinStacks[args.destName] = amount
		if self.Options.InfoFrame then
			DBM.InfoFrame:UpdateTable(toxinStacks)
		end
		if args:IsPlayer() and amount >= 8 then
			warnGulpSwogToxin:Show(amount)
			warnGulpSwogToxin:Play("stackhigh")
		end
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 374389 then
		toxinStacks[args.destName] = nil
		if self.Options.InfoFrame then
			DBM.InfoFrame:UpdateTable(toxinStacks)
		end
	end
end

function mod:SPELL_AURA_REMOVED_DOSE(args)
	local spellId = args.spellId
	if spellId == 374389 then
		toxinStacks[args.destName] = args.amount or 1
		if self.Options.InfoFrame then
			DBM.InfoFrame:UpdateTable(toxinStacks)
		end
	end
end
