local mod	= DBM:NewMod(2357, "DBM-Party-BfA", 11, 1178)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(150159)
mod:SetEncounterID(2290)
mod:SetZone(2097)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 297254",
	"SPELL_CAST_SUCCESS 297465 297261",
	"SPELL_AURA_APPLIED 297257"
--	"SPELL_AURA_REMOVED",
)

--[[
ability.id = 297254 and type = "cast"
 or (ability.id = 297465 or ability.id = 297261) and type = "cast"
--]]
--TODO, add nameplate aura for https://ptr.wowhead.com/spell=297318/powered-up if it's on a unit with nameplate
--Regular Warnings
local warnElectricalCharge			= mod:Warning({type = "target", spellId = 297257, color = 1, legacyOption = "announce297257target"})
--local warnGetEm						= mod:Warning({type = "spell", spellId = 297465, color = 1})

--Special Warnings
local warnChargedSmash			= mod:Warning({type = "count", spellId = 297254, color = 2, special = true, voiceVersion = 2, voice = "helpsoak", legacyOption = "SpecWarn297254count"})
--local warnHowlingFear			= mod:Warning({type = "interrupt", spellId = 257791, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2})
local warnElectricalChargeYou		= mod:Warning({type = "you", spellId = 297257, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn297257you"})
local yellElectricalCharge			= mod:NewYell(297257, nil, false)
local warnRumble				= mod:Warning({type = "count", spellId = 297261, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn297261count"})
--local warnGTFO				= mod:Warning({type = "gtfo", spellId = 238028, color = 1, special = true, voiceVersion = 8})

--local timerHowlingFearCD			= mod:NewCDTimer(13.4, 257791, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerChargedSmashCD			= mod:NewNextCountTimer(32.7, 297254, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerRumbleCD					= mod:NewCDCountTimer(51, 297261, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)--51-54 (based on one pull of one log)
--local timerGetEmCD					= mod:NewCDTimer(31.6, 297465, nil, nil, nil, 1)

mod.vb.smashCount = 0
mod.vb.rubbleCount = 0

function mod:OnCombatStart(delay)
	self.vb.smashCount = 0
	self.vb.rubbleCount = 0
	timerRumbleCD:Start(8.3-delay, 1)
	timerChargedSmashCD:Start(21.8-delay, 1)
	--timerGetEmCD:Start(1-delay)
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 297254 then
		self.vb.smashCount = self.vb.smashCount + 1
		warnChargedSmash:Show(self.vb.smashCount)
		warnChargedSmash:Play("helpsoak")
		timerChargedSmashCD:Start(nil, self.vb.smashCount+1)
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 297465 then
		--warnGetEm:Show()
		--timerGetEmCD:Start()
	elseif spellId == 297261 then
		self.vb.rubbleCount = self.vb.rubbleCount + 1
		warnRumble:Show(self.vb.rubbleCount)
		warnRumble:Play("aesoon")
		timerRumbleCD:Start(nil, self.vb.rubbleCount+1)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 297257 then
		if args:IsPlayer() then
			warnElectricalChargeYou:Show()
			warnElectricalChargeYou:Play("targetyou")
			yellElectricalCharge:Yell()
		end
		warnElectricalCharge:CombinedShow(0.5, args.destName)
	end
end
--mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

--[[
function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 297257 then

	end
end
--]]
