local mod	= DBM:NewMod(2587, "DBM-Party-WarWithin", 7, 1272)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(210267)
mod:SetEncounterID(2929)
mod:SetHotfixNoticeRev(20240425000000)
--mod:SetMinSyncRevision(20211203000000)
mod:SetZone(2661)
--mod.respawnTime = 29
mod.sendMainBossGUID = true

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 439365 439202 439031",
	"SPELL_CAST_SUCCESS 440082",
	"SPELL_AURA_APPLIED 440147 442122 439325",
	"SPELL_AURA_REMOVED 440147 442122",
	"SPELL_PERIODIC_DAMAGE 441179 440087",
	"SPELL_PERIODIC_MISSED 441179 440087"
--	"UNIT_DIED"
--	"UNIT_SPELLCAST_SUCCEEDED boss1"
)

--TODO, Fill Er Up shield tracker infoframe?
--[[
(ability.id = 439365 or ability.id = 439202 or ability.id = 439031) and type = "begincast"
or ability.id = 440082 and type = "cast"
or ability.id = 440147 and (type = "applybuff" or type = "removebuff")
or type = "dungeonencounterstart" or type = "dungeonencounterend"
--]]
--Regular Warnings
local warnFillerUp							= mod:Warning({type = "target", spellId = 440147, color = 3, noFilter = true, legacyOption = "announce440147target"})
local warnFillerUpFaded						= mod:Warning({type = "fades", spellId = 440147, color = 0, legacyOption = "announce440147fades"})
local warnBurningFermentation				= mod:Warning({type = "count", spellId = 439202, color = 1, legacyOption = "announce439202count"})

--Special Warnings
local warnSpoutingStout					= mod:Warning({type = "count", spellId = 439365, color = 1, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn439365count"})
--local yellSomeAbility						= mod:NewYell(372107)
local warnBurningFermentationYou			= mod:Warning({type = "you", spellId = 439202, color = 1, special = true, optionDefault = false, voiceVersion = 17, voice = "debuffyou", legacyOption = "SpecWarn439202you"})
local warnBottomsUppercut				= mod:Warning({type = "defensive", spellId = 439031, color = 1, special = true, voiceVersion = 2, voice = "carefly", legacyOption = "SpecWarn439031defensive"})
local warnGTFO							= mod:Warning({type = "gtfo", spellId = 441179, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn441179gtfo"})

local timerSpoutingStoutCD					= mod:NewNextCountTimer(47.3, 439365, nil, nil, nil, 1)
local timerRelocationForm					= mod:NewCastTimer(20, 448718, nil, nil, nil, 1)
local timerBurningFermentationCD			= mod:NewNextCountTimer(47.3, 439202, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON..DBM_COMMON_L.MAGIC_ICON)
local timerBottomsUppercutCD				= mod:NewNextCountTimer(47.3, 439031, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)

mod:AddNamePlateOption("NPOnFrothy", 442122)

mod.vb.stoutCount = 0
mod.vb.fermCount = 0
mod.vb.uppercutCount = 0

function mod:OnCombatStart(delay)
	self.vb.stoutCount = 0
	self.vb.fermCount = 0
	self.vb.uppercutCount = 0
	timerSpoutingStoutCD:Start(10, 1)
	timerBottomsUppercutCD:Start(26.3, 1)
	timerBurningFermentationCD:Start(35.1, 1)
	if self.Options.NPOnFrothy then
		DBM:FireEvent("BossMod_EnableHostileNameplates")
	end
end

function mod:OnCombatEnd()
	if self.Options.NPOnFrothy then
		DBM.Nameplate:Hide(true, nil, nil, nil, true, true)
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 439365 then
		self.vb.stoutCount = self.vb.stoutCount + 1
		warnSpoutingStout:Show(self.vb.stoutCount)
		warnSpoutingStout:Play("watchstep")
		warnSpoutingStout:ScheduleVoice(2, "killmob")
		timerSpoutingStoutCD:Start(nil, self.vb.stoutCount+1)
	elseif spellId == 439202 then
		self.vb.fermCount = self.vb.fermCount + 1
		warnBurningFermentation:Show(self.vb.fermCount)
		timerBurningFermentationCD:Start(nil, self.vb.fermCount+1)
	elseif spellId == 439031 then
		self.vb.uppercutCount = self.vb.uppercutCount + 1
		timerBottomsUppercutCD:Start(nil, self.vb.uppercutCount+1)
		if self:IsTanking("player", "boss1", nil, true) then
			warnBottomsUppercut:Show()
			warnBottomsUppercut:Play("carefly")
		end
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 440082 then--If Unreliable, switch to UNIT_DIED+2
		timerRelocationForm:Start(20, args.sourceGUID)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 440147 then
		warnFillerUp:Show(args.destName)
	elseif spellId == 442122 then
		if self.Options.NPOnFrothy then
			DBM.Nameplate:Show(true, args.destGUID, spellId)
		end
	elseif spellId == 439325 and args:IsPlayer() then
		warnBurningFermentationYou:Show()
		warnBurningFermentationYou:Play("debuffyou")
	end
end
--mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 440147 then
		warnFillerUpFaded:Show()
	elseif spellId == 442122 then
		if self.Options.NPOnFrothy then
			DBM.Nameplate:Hide(true, args.destGUID, spellId)
		end
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if (spellId == 441179 or spellId == 440087) and destGUID == UnitGUID("player") and self:AntiSpam(3, 2) then
		warnGTFO:Show(spellName)
		warnGTFO:Play("watchfeet")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE

--[[
function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 223562 or cid == 210270 or cid == 219301 then--Brew Drop (219301 confirmed on normal)

	end
end
--]]

--[[
function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 74859 then

	end
end
--]]
