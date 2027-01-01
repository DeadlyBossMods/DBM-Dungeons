local mod	= DBM:NewMod(1229, "DBM-Party-WoD", 8, 559)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(76585)
mod:SetEncounterID(1760)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 155620 167203",
	"SPELL_AURA_APPLIED_DOSE 155620",
	"SPELL_AURA_REMOVED 167203",
	"SPELL_DAMAGE 155051",
	"SPELL_MISSED 155051",
	"SPELL_PERIODIC_DAMAGE 155057",
	"SPELL_ABSORBED 155057",
	"UNIT_SPELLCAST_SUCCEEDED boss1"
)

--Regular Warnings
local warnBurningRage		= mod:Warning({type = "stack", spellId = 155620, color = 2, optionDefault = "RemoveEnrage|Tank", legacyOption = "announce155620stack"})
local warnSwirlingWinds		= mod:Warning({type = "spell", spellId = 167203, color = 1, legacyOption = "announce167203spell"})
local warnMagmaSpit			= mod:Warning({type = "target", spellId = 155051, color = 2, noFilter = true, legacyOption = "announce155051target"})

--Special Warnings
local warnBurningRageDispel	= mod:Warning({type = "dispel", spellId = 155620, color = 1, special = true, optionDefault = "RemoveEnrage", voiceVersion = 2, voice = "enrage", legacyOption = "SpecWarn155620dispel"})
local warnMagmaSpitMove		= mod:Warning({type = "move", spellId = 155051, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn155051move"})
local warnMagmaSpitYou	= mod:Warning({type = "you", spellId = 155051, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn155051you"})
local yellMagmaSpit			= mod:NewYell(155051)
local warnMagmaPool		= mod:Warning({type = "move", spellId = 155057, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn155057move"})
local warnEngulfingFire	= mod:Warning({type = "dodge", spellId = 154996, color = 3, special = true, voiceVersion = 2, voice = "breathsoon", legacyOption = "SpecWarn154996dodge"})

local timerEngulfingFireCD	= mod:NewCDTimer(24, 154996, nil, nil, nil, 3)
local timerSwirlingWinds	= mod:NewBuffActiveTimer(20, 167203, nil, nil, nil, 6)

mod.vb.firstBreath = false

function mod:MagmaSpitTarget(targetname, uId)
	if not targetname then return end
	if targetname == UnitName("player") then
		warnMagmaSpitYou:Show()
		warnMagmaSpitYou:Play("targetyou")
		yellMagmaSpit:Yell()
	else
		warnMagmaSpit:Show(targetname)
	end
end

function mod:OnCombatStart(delay)
	timerEngulfingFireCD:Start(15-delay)--Needs more data
	self.vb.firstBreath = false
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 155620 then
		warnBurningRage:Show(args.destName, args.amount or 1)
		warnBurningRageDispel:Show(args.destName)
		warnBurningRageDispel:Play("enrage")
	elseif spellId == 167203 then
		warnSwirlingWinds:Show()
		timerSwirlingWinds:Start()
		timerEngulfingFireCD:Cancel()
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 167203 then
		self.vb.firstBreath = false
	end
end

function mod:SPELL_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
	if spellId == 155051 and destGUID == UnitGUID("player") and self:AntiSpam(3, 1) then--Goriona's Void zones
		warnMagmaSpitMove:Show()
		warnMagmaSpitMove:Play("watchfeet")
	end
end
mod.SPELL_MISSED = mod.SPELL_DAMAGE

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
	if spellId == 155057 and destGUID == UnitGUID("player") and self:AntiSpam(3, 1) then--Goriona's Void zones
		warnMagmaPool:Show()
		warnMagmaPool:Play("watchfeet")
	end
end
mod.SPELL_ABSORBED = mod.SPELL_PERIODIC_DAMAGE

--This boss actually does fire IEEU so boss1 works
function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 154996 then
		warnEngulfingFire:Show()
		warnEngulfingFire:Play("breathsoon")
		if not self.vb.firstBreath then
			self.vb.firstBreath = true
			timerEngulfingFireCD:Start()
		end
	elseif spellId == 155050 then
		self:BossTargetScanner(76585, "MagmaSpitTarget", 0.05, 10)
	end
end
