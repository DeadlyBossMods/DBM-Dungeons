local mod	= DBM:NewMod(1498, "DBM-Party-Legion", 6, 726)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "heroic,mythic,challenge"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(98205)
mod:SetEncounterID(1825)
mod:SetUsedIcons(1)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 196068 195804",
	"SPELL_AURA_REMOVED 195804",
	"SPELL_CAST_START 196070 196115",
	"SPELL_CAST_SUCCESS 195791"
)

--Regular Warnings
local warnSupression				= mod:Warning({type = "target", spellId = 196070, color = 3, legacyOption = "announce196070target"})
local warnQuarantine				= mod:Warning({type = "target", spellId = 195804, color = 2, voiceVersion = 2, voice = "readyrescue"})

--Special Warnings
local warnSupressionRun			= mod:Warning({type = "run", spellId = 196070, color = 4, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn196070run"})
local yellSupression				= mod:NewYell(196070)
local yellQuarantine				= mod:NewYell(195804)
local warnCleansing				= mod:Warning({type = "spell", spellId = 196115, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn196115spell"})

local timerSupressionCD				= mod:NewNextTimer(46, 196070, nil, nil, nil, 3)
local timerQuarantineCD				= mod:NewNextTimer(46, 195804, nil, nil, nil, 3)
local timerCleansingCD				= mod:NewNextTimer(46, 196115, nil, nil, nil, 2)

mod:AddSetIconOption("SetIconOnQuarantine", 195791, true, 0, {1})

function mod:OnCombatStart(delay)
	timerSupressionCD:Start(5-delay)
	timerQuarantineCD:Start(22.5-delay)
	timerCleansingCD:Start(30-delay)
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 196068 then
		warnSupression:Show(args.destName)
		if args:IsPlayer() then
			warnSupressionRun:Show()
			warnSupressionRun:Play("runout")
			warnSupressionRun:ScheduleVoice(1, "keepmove")
			yellSupression:Yell()
		end
	elseif spellId == 195804 then
		warnQuarantine:Show(args.destName)
		warnQuarantine:Play("readyrescue")
		if args:IsPlayer() then
			yellQuarantine:Yell()
		end
		if self.Options.SetIconOnQuarantine then
			self:SetIcon(args.destName, 1)
		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 195804 and self.Options.SetIconOnQuarantine then
		self:SetIcon(args.destName, 0)
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 196070 then
		timerSupressionCD:Start()
	elseif spellId == 196115 then
		warnCleansing:Show()
		warnCleansing:Play("aesoon")
		timerCleansingCD:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 195791 then
		timerQuarantineCD:Start()
	end
end
