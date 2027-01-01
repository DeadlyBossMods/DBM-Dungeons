local mod	= DBM:NewMod(1826, "DBM-Party-Legion", 11, 860)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "heroic,mythic,challenge"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(114261, 114260, 999999)--Remove 9s if phase 1 and 2 don't fire UNIT_DIED events
mod:SetEncounterID(1957)--Shared (so not used for encounter START since it'd fire 3 mods)
mod:DisableESCombatDetection()--However, with ES disabled, EncounterID can be used for BOSS_KILL/ENCOUNTER_END
--mod:SetHotfixNoticeRev(14922)
mod:SetBossHPInfoToHighest()
--mod.respawnTime = 30

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 227568 227420 227783",
	"SPELL_CAST_SUCCESS 227777",
	"SPELL_AURA_APPLIED 227777"
)

--TODO: phase detection
--TODO: Timers
--Stage One: Defias Brotherhood
local warnLegSweep				= mod:Warning({type = "run", spellId = 227568, color = 4, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn227568run"})
--Stage Two: The Fins
local warnThunderRitual			= mod:Warning({type = "moveaway", spellId = 227777, color = 1, special = true, voiceVersion = 2, voice = "range5", legacyOption = "SpecWarn227777moveaway"})
local yellThunderRitual				= mod:NewYell(227777)
local warnBubbleBlast			= mod:Warning({type = "interrupt", spellId = 227420, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn227420interrupt"})
local warnWashAway				= mod:Warning({type = "dodge", spellId = 227783, color = 2, special = true, optionVersion = 2, voiceVersion = 2, voice = "watchwave", legacyOption = "SpecWarn227783dodge2"})

--Stage One: Defias Brotherhood
local timerLegSweepCD				= mod:NewAITimer(40, 227568, nil, "Melee", nil, 2)
--Stage Two: The Fins
local timerThunderRitualCD			= mod:NewAITimer(40, 227777, nil, nil, nil, 3)
local timerWashAwayCD				= mod:NewAITimer(40, 227783, nil, nil, nil, 3)

--local berserkTimer				= mod:NewBerserkTimer(300)

--mod:AddInfoFrameOption(198108, false)

function mod:OnCombatStart(delay)
	self:SetStage(1)
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 227568 then
		warnLegSweep:Show()
		warnLegSweep:Play("runout")
	elseif spellId == 227420 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnBubbleBlast:Show(args.sourceName)
		warnBubbleBlast:Play("kickcast")
	elseif spellId == 227783 then
		warnWashAway:Show()
		warnWashAway:Play("watchwave")
		timerWashAwayCD:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 227777 then
		timerThunderRitualCD:Start()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 227777 then
		if args:IsPlayer() then
			warnThunderRitual:Show()
			warnThunderRitual:Play("range5")
			yellThunderRitual:Yell()
		end
	end
end
