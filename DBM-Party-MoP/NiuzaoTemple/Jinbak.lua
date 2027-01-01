local mod	= DBM:NewMod(693, "DBM-Party-MoP", 6, 324)
local L		= mod:GetLocalizedStrings()

if DBM:IsRetail() then
	mod.statTypes = "normal,heroic,challenge,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(61567)
mod:SetEncounterID(1465)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 119941",
	"SPELL_AURA_APPLIED_DOSE 119941",
	"SPELL_CAST_SUCCESS 120001",
	"UNIT_SPELLCAST_SUCCEEDED boss1"
)

local warnSapResidue	= mod:Warning({type = "stackyou", spellId = 119941, color = 1, special = true, stacks = 6, voiceVersion = 8, voice = "stackhigh", legacyOption = "SpecWarn119941stack"})
local warnDetonate		= mod:Warning({type = "spell", spellId = 120001, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn120001spell"})
local warnGlob			= mod:Warning({type = "switch", spellId = -6494, color = 2, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn-6494switch"})

local timerDetonateCD		= mod:NewNextTimer(45.5, 120001, nil, nil, nil, 2)
local timerDetonate			= mod:NewCastTimer(5, 120001, nil, nil, nil, 5)
local timerSapResidue		= mod:NewBuffFadesTimer(10, 119941, nil, nil, nil, 5)
--local timerGlobCD			= mod:NewNextTimer(45.5, 119990, nil, nil, nil, 1)--Need more logs

function mod:OnCombatStart(delay)
	timerDetonateCD:Start(30-delay)
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 119941 and args:IsPlayer() then
		timerSapResidue:Start()
		if (args.amount or 1) >= 6 and self:AntiSpam(3, 1) then
			warnSapResidue:Show(args.amount)
			warnSapResidue:Play("stackhigh")
		end
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 120001 then
		warnDetonate:Show()
		warnDetonate:Play("aesoon")
		timerDetonate:Start()
		timerDetonateCD:Start()
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 119990 then
		warnGlob:Show()
		warnGlob:Play("killmob")
	end
end
