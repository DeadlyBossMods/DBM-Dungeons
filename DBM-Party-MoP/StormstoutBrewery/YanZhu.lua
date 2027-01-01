local mod	= DBM:NewMod(670, "DBM-Party-MoP", 2, 302)
local L		= mod:GetLocalizedStrings()

if DBM:IsRetail() then
	mod.statTypes = "normal,heroic,challenge,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(59479)
mod:SetEncounterID(1414)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 106546 106851",
	"SPELL_AURA_APPLIED_DOSE 106851",
	"SPELL_AURA_REMOVED 106546",
	"SPELL_CAST_START 106546 106851 106563 115003",
	"SPELL_CAST_SUCCESS 114459",
	"SPELL_DAMAGE 114386",
	"SPELL_MISSED 114386"
)


--Regular Warnings
local warnBloat				= mod:Warning({type = "target", spellId = 106546, color = 1, legacyOption = "announce106546target"})
local warnBlackoutBrew		= mod:Warning({type = "spell", spellId = 106851, color = 1, legacyOption = "announce106851spell"})--Applies 3 stacks of debuff to everyone, these 3 stacks will add to current stacks if you still have them (if you do, you're doing it wrong)
local warnBubbleShield		= mod:Warning({type = "spell", spellId = 106563, color = 2, legacyOption = "announce106563spell"})
local warnCarbonation		= mod:Warning({type = "spell", spellId = 115003, color = 3, legacyOption = "announce115003spell"})

--Special Warnings
local warnBloatYou			= mod:Warning({type = "you", spellId = 106546, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn106546you"})
local warnBlackoutBrewKeepMove	= mod:Warning({type = "keepmove", spellId = 106851, color = 1, special = true, voiceVersion = 2, voice = "keepmove", legacyOption = "SpecWarn106851keepmove"})--Moving clears this debuff, it should never increase unless you're doing fight wrong (think Hodir, "keepmove")
local warnFizzyBubbles	= mod:Warning({type = "text", text = "SpecWarnFizzyBubbles", color = 1, special = true, voiceVersion = 2, voice = "gatheritem"})

local timerBloatCD			= mod:NewCDTimer(13.3, 106546, nil, nil, nil, 3)
local timerBloat			= mod:NewBuffFadesTimer(30, 106546, nil, nil, nil, 5)
local timerBlackoutBrewCD	= mod:NewNextTimer(10.5, 106851, nil, nil, nil, 3)
local timerBubbleShieldCD	= mod:NewNextTimer(42, 106563)
local timerCarbonationCD	= mod:NewNextTimer(64, 115003, nil, nil, nil, 6)
local timerCarbonation		= mod:NewBuffActiveTimer(23, 115003, nil, nil, nil, 6)
local timerFizzyBubbles		= mod:NewBuffFadesTimer(20, 114459, nil, nil, nil, 5)

function mod:OnCombatStart(delay)
--	timerBlackoutBrewCD:Start(7-delay)-- cannot determine what spells will be used.
end


function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 106546 then
		if args:IsPlayer() then
			warnBloatYou:Show()
			warnBloatYou:Play("targetyou")
			timerBloat:Start()
		else
			warnBloat:Show(args.destName)
		end
	elseif args.spellId == 106851 and args:IsPlayer() and (args.amount or 3) >= 3 and self:AntiSpam() then
		warnBlackoutBrewKeepMove:Show()--Basically special warn any time you gain a stack over 3, if stack is nil, then it's initial application and stack count is 3.
		warnBlackoutBrewKeepMove:Play("keepmove")
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 106546 and args:IsPlayer() then
		timerBloat:Cancel()
	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 106546 then
		timerBloatCD:Start()
	elseif args.spellId == 106851 then
		warnBlackoutBrew:Show()
		timerBlackoutBrewCD:Start()
	elseif args.spellId == 106563 then
		warnBubbleShield:Show()
		timerBubbleShieldCD:Start()
	elseif args.spellId == 115003 then
		warnCarbonation:Show()
		timerCarbonation:Start()
		timerCarbonationCD:Start()
		warnFizzyBubbles:Show()
		warnFizzyBubbles:Play("gatheritem")
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 114459 then
		timerFizzyBubbles:Start()
	end
end

function mod:SPELL_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
	if spellId == 114386 and destGUID == UnitGUID("player") and self:AntiSpam(4, 1) then
		warnFizzyBubbles:Show()
	end
end
mod.SPELL_MISSED = mod.SPELL_DAMAGE
