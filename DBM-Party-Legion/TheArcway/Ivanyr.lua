local mod	= DBM:NewMod(1497, "DBM-Party-Legion", 6, 726)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "heroic,mythic,challenge"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(98203)
mod:SetEncounterID(1827)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 196562 196805",
	"SPELL_CAST_SUCCESS 196562 196804 196392",
	"SPELL_PERIODIC_DAMAGE 196824",
	"SPELL_PERIODIC_MISSED 196824"
)

--TODO, verify some of this is actually timer based and not just mana depletion related.
--TODO, verify first special timers some more
--Regular Warnings
local warnVolatileMagic				= mod:Warning({type = "target", spellId = 196562, color = 2, legacyOption = "announce196562target"})
local warnNetherLink				= mod:Warning({type = "target", spellId = 196805, color = 3, legacyOption = "announce196805target"})

--Special Warnings
local warnVolatileMagicMoveAway			= mod:Warning({type = "moveaway", spellId = 196562, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn196562moveaway"})
local yellVolatileMagic				= mod:NewYell(196562)
local warnNetherLinkYou			= mod:Warning({type = "you", spellId = 196805, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn196805you"})
local warnNetherLinkGTFO		= mod:Warning({type = "move", spellId = 196805, color = 1, special = true, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn196805move"})
local warnOverchargeMana		= mod:Warning({type = "interrupt", spellId = 196392, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn196392interrupt"})

local timerVolatileMagicCD			= mod:NewCDTimer(32, 196562, nil, nil, nil, 3)--Review, Might be health based? or just really variable
local timerNetherLinkCD				= mod:NewCDTimer(30, 196805, nil, nil, nil, 3)
local timerOverchargeManaCD			= mod:NewCDTimer(40, 196392, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)

function mod:OnCombatStart(delay)
	--Watch closely, review. He may be able to swap nether link and volatile magic?
	timerVolatileMagicCD:Start(7.7-delay)--APPLIED
	timerNetherLinkCD:Start(17.5-delay)--APPLIED
	timerOverchargeManaCD:Start(30-delay)
end


function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 196562 then
		timerVolatileMagicCD:Start()
	elseif spellId == 196804 then
		timerNetherLinkCD:Start()
	elseif spellId == 196392 then
		warnOverchargeMana:Show(args.sourceName)
		warnOverchargeMana:Play("kickcast")
		timerOverchargeManaCD:Start()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 196562 then
		warnVolatileMagic:CombinedShow(0.5, args.destName)
		if args:IsPlayer() then
			warnVolatileMagicMoveAway:Show()
			warnVolatileMagicMoveAway:Play("runout")
			yellVolatileMagic:Yell()
		end
	elseif spellId == 196805 then
		warnNetherLink:CombinedShow(0.5, args.destName)
		if args:IsPlayer() then
			warnNetherLinkYou:Show()
			warnNetherLinkYou:Play("targetyou")
		end
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
	if spellId == 196824 and destGUID == UnitGUID("player") and self:AntiSpam(2, 1) then
		warnNetherLinkGTFO:Show()
		warnNetherLinkGTFO:Play("runaway")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE
