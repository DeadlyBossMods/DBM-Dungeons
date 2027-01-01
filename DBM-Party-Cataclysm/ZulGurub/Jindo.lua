local mod	= DBM:NewMod(185, "DBM-Party-Cataclysm", 11, 76)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(52148)
mod:SetEncounterID(1182)
mod:SetUsedIcons(8)
mod:SetZone(859)

mod:RegisterCombat("combat")
mod:RegisterKill("yell", L.Kill)

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 97172 97320 97597",
	"SPELL_AURA_REMOVED 97417",
	"SPELL_AURA_REMOVED_DOSE 97417",
	"SPELL_CAST_START 97172 97158",
	"SPELL_CAST_SUCCESS 97170"
)

--Regular Warnings
local warnDeadzone				= mod:Warning({type = "spell", spellId = 97170, color = 2, legacyOption = "announce97170spell"})
local warnShadowsOfHakkar		= mod:Warning({type = "cast", spellId = 97172, color = 3, legacyOption = "announce97172cast"})
local warnPhase2				= mod:Warning({type = "stage", spellId = 2, color = 1, legacyOption = "announce2stage"})
local warnBarrierDown			= mod:Warning({type = "text", text = "WarnBarrierDown", color = 1})
local warnBodySlam				= mod:Warning({type = "target", spellId = 97198, color = 1, noFilter = true, legacyOption = "announce97198target"})

--Special Warnings
local warnShadow			= mod:Warning({type = "moveto", spellId = 97172, color = 2, special = true, voiceVersion = 2, voice = "findshelter", legacyOption = "SpecWarn97172moveto"})
local warnBodySlamYou			= mod:Warning({type = "you", spellId = 97198, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn97198you"})
local warnSunderRift		= mod:Warning({type = "move", spellId = 97320, color = 1, special = true, voiceVersion = 2, voice = "watchfeet", legacyOption = "SpecWarn97320move"})

local timerDeadzone				= mod:NewNextTimer(21, 97170, nil, nil, nil, 3)
local timerShadowsOfHakkar		= mod:NewBuffActiveTimer(10, 97172, nil, nil, nil, 2)
local timerShadowsOfHakkarNext	= mod:NewNextTimer(21, 97172, nil, nil, nil, 2)

mod:AddSetIconOption("BodySlamIcon", 97597, true, 0, {8})

mod.vb.barrier = 3
local zoneName = DBM:GetSpellName(97170)

function mod:OnCombatStart(delay)
	self:SetStage(1)
	self.vb.barrier = 3
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 97172 then
		warnShadow:Show(zoneName)
		warnShadow:Play("findshelter")
		timerShadowsOfHakkar:Start()
		timerShadowsOfHakkarNext:Start()
	elseif args.spellId == 97320 and args:IsPlayer() then
		warnSunderRift:Show()
		warnSunderRift:Play("watchfeet")
	elseif args.spellId == 97597 then
		if args:IsPlayer() then
			warnBodySlamYou:Show()
			warnBodySlamYou:Play("targetyou")
		else
			warnBodySlam:Show(args.destName)
		end
		if self.Options.BodySlamIcon then
			self:SetIcon(args.destName, 8, 2)
		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 97417 then
		self.vb.barrier = self.vb.barrier - 1
		warnBarrierDown:Show(self.vb.barrier)
	end
end
mod.SPELL_AURA_REMOVED_DOSE = mod.SPELL_AURA_REMOVED

function mod:SPELL_CAST_START(args)
	if args.spellId == 97172 then
		warnShadowsOfHakkar:Show()
	elseif args.spellId == 97158 and self:GetStage(2, 1) then
		self:SetStage(2)
		warnPhase2:Show()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 97170 then
		warnDeadzone:Show()
		timerDeadzone:Start()
	end
end
