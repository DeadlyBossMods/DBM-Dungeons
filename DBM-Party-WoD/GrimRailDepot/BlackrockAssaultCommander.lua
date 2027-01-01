local mod	= DBM:NewMod(1163, "DBM-Party-WoD", 3, 536)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"
mod.upgradedMPlus = true

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(79545)
mod:SetEncounterID(1732)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 160681 166570",
	"SPELL_AURA_APPLIED_DOSE 160681 166570",
	"SPELL_CAST_START 163550 160680 160943",
	"UNIT_TARGETABLE_CHANGED"
)

--[[
(ability.id = 163550 or ability.id = 160680 or ability.id = 160943) and type = "begincast"
 or ability.id = 181089 and type = "applybuff"
--]]
local warnMortar				= mod:Warning({type = "spell", spellId = 163550, color = 2, legacyOption = "announce163550spell"})
local warnPhase2				= mod:Warning({type = "stage", spellId = 2, color = 1, voiceVersion = 2, legacyOption = "announce2stage"})
local warnSupressiveFire		= mod:Warning({type = "target", spellId = 160681, color = 1, noFilter = true, legacyOption = "announce160681target"})--In a repeating loop
--local warnGrenadeDown			= mod:Warning({type = "text", text = "warnGrenadeDown", color = 0, icon = -9711, optionName = DBM_CORE_L.AUTO_ANNOUNCE_OPTIONS.spell:format(-9711)})--Boss is killed by looting using these positive items on him.
--local warnMortarDown			= mod:Warning({type = "text", text = "warnMortarDown", color = 3, icon = -9712, optionName = DBM_CORE_L.AUTO_ANNOUNCE_OPTIONS.spell:format(-9712)})--So warn when adds that drop them die
--Regular Warnings
local warnPhase3				= mod:Warning({type = "stage", spellId = 3, color = 1, voiceVersion = 2, legacyOption = "announce3stage"})

--Special Warnings
local warnSupressiveFireYou	= mod:Warning({type = "you", spellId = 160681, color = 1, special = true, voiceVersion = 2, voice = "findshelter", legacyOption = "SpecWarn160681you"})
local yellSupressiveFire		= mod:NewYell(160681)
local warnShrapnelblast		= mod:Warning({type = "dodge", spellId = 160943, color = 3, special = true, optionVersion = 2, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn160943dodge2"})--160943 boss version, 166675 trash version.
local warnSlagBlast			= mod:Warning({type = "move", spellId = 166570, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn166570move"})

local timerSupressiveFire		= mod:NewTargetTimer(10, 160681, nil, nil, nil, 5)

local grenade = DBM:EJ_GetSectionInfo(9711)
local mortar = DBM:EJ_GetSectionInfo(9712)

function mod:SupressiveFireTarget(targetname, uId)
	if not targetname then return end
	if targetname == UnitName("player") then
		warnSupressiveFireYou:Show()
		warnSupressiveFireYou:Play("findshelter")
		yellSupressiveFire:Yell()
	else
		warnSupressiveFire:Show(targetname)
	end
end

function mod:OnCombatStart(delay)
	self:SetStage(1)
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 160681 and args:IsDestTypePlayer() then
		timerSupressiveFire:Start(args.destName)
	elseif spellId == 166570 and args.destGUID == UnitGUID("player") and self:AntiSpam() then
		warnSlagBlast:Show()
		warnSlagBlast:Play("watchfeet")
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 163550 then
		warnMortar:Show()
	elseif spellId == 160680 then
		self:BossTargetScanner(79548, "SupressiveFireTarget", 0.2, 15)
	elseif spellId == 160943 and self:AntiSpam(2, 1) then
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) then
			warnShrapnelblast:Show()
			warnShrapnelblast:Play("shockwave")
		end
	end
end

function mod:UNIT_TARGETABLE_CHANGED()
	self:SetStage(0)
	if self:GetStage(2) then
		warnPhase2:Show()
		warnPhase2:Play("ptwo")
	elseif self:GetStage(3) then
		warnPhase3:Show()
		warnPhase3:Play("pthree")
	end
end
