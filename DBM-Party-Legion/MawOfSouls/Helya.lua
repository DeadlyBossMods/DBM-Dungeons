local mod	= DBM:NewMod(1663, "DBM-Party-Legion", 8, 727)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(96759)
mod:SetEncounterID(1824)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 227233 202088 198495",
	"SPELL_AURA_APPLIED 196947 197262",
	"SPELL_AURA_REMOVED 196947",
	"CHAT_MSG_RAID_BOSS_EMOTE",
	"UNIT_SPELLCAST_SUCCEEDED boss1"
)

--Regular Warnings
local warnTaintofSea					= mod:Warning({type = "target", spellId = 197262, color = 1, optionDefault = false, legacyOption = "announce197262target"})
local warnSubmerged						= mod:Warning({type = "target", spellId = 196947, color = 1, legacyOption = "announce196947target"})

--Special Warnings
local warnDestructorTentacle		= mod:Warning({type = "switch", spellId = -12364, color = 1, special = true, optionDefault = "Tank", legacyOption = "SpecWarn-12364switch"})
local warnBrackwaterBarrage			= mod:Warning({type = "dodge", spellId = 202088, color = 2, special = true, optionDefault = "-Tank", voiceVersion = 2, voice = "breathsoon", legacyOption = "SpecWarn202088dodge"})--Tank stays with destructor tentacle no matter what
local warnSubmergedOver				= mod:Warning({type = "ends", spellId = 196947, color = 1, special = true, legacyOption = "SpecWarn196947ends"})
local warnBreath					= mod:Warning({type = "dodge", spellId = 227233, color = 2, special = true, voiceVersion = 2, voice = "breathsoon", legacyOption = "SpecWarn227233dodge"})
local warnTorrent					= mod:Warning({type = "interrupt", spellId = 198495, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn198495interrupt"})

local timerTaintofSeaCD					= mod:NewCDTimer(12, 197262, nil, false, nil, 3)
local timerPiercingTentacleCD			= mod:NewNextTimer(9, 197596, nil, nil, nil, 3)
--local timerDestructorTentacleCD		= mod:NewCDTimer(26, -12364, nil, nil, nil, 1)--More data
local timerSubmerged					= mod:NewBuffFadesTimer(15, 196947, nil, nil, nil, 6)
local timerBreathCD						= mod:NewNextTimer(22, 227233, nil, nil, nil, 3, nil, nil, nil, 1, 4)
local timerTorrentCD					= mod:NewCDTimer(9.7, 198495, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--often delayed and after breath so often will see 12-14

function mod:OnCombatStart(delay)
	self:SetStage(1)
	timerPiercingTentacleCD:Start(8.5)
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 227233 then
		warnBreath:Show()
		warnBreath:Play("breathsoon")
		timerBreathCD:Start()
	elseif spellId == 202088 then
		warnBrackwaterBarrage:Show()
		warnBrackwaterBarrage:Play("breathsoon")
		--timerBreathCD:Start()
	elseif spellId == 198495 then
		timerTorrentCD:Start()
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnTorrent:Show(args.sourceName)
			warnTorrent:Play("kickcast")
		end
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 196947 then
		timerPiercingTentacleCD:Stop()
		timerTaintofSeaCD:Stop()
		timerBreathCD:Stop()
		timerTorrentCD:Stop()
		warnSubmerged:Show(args.destName)
		timerSubmerged:Start()
		if self:GetStage(1) then
			self:SetStage(2)
		end
	elseif spellId == 197262 then
		warnTaintofSea:Show(args.destName)
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 196947 then
		timerTorrentCD:Start(5)
		warnSubmergedOver:Show()
		timerBreathCD:Start(15)
	end
end

--"<50.03 00:13:36> [CHAT_MSG_RAID_BOSS_EMOTE] |TInterface\\Icons\\inv_misc_monsterhorn_03.blp:20|t A %s emerges!#Destructor Tentacle###Destructor Tentacle##0#0##0#257#nil#0#false#false#false#false"
function mod:CHAT_MSG_RAID_BOSS_EMOTE(msg)
	if msg:find("inv_misc_monsterhorn_03") then
		warnDestructorTentacle:Show()
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 197596 then--Piercing Tentacle
		if self:GetStage(1) then
			timerPiercingTentacleCD:Start()
		else
			timerPiercingTentacleCD:Start(6)
		end
	end
end
