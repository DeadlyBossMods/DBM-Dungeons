local mod	= DBM:NewMod(1480, "DBM-Party-Legion", 3, 716)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(91784)
mod:SetEncounterID(1810)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 192094",
	"SPELL_CAST_START 192072 192073 196563 197502 191900"
)

--Notes: Boss always casts 191900 (Crashing wave) few seconds before impaling spear. It doesn't really need it's own warning
--TODO, interrupt warnings for adds maybe.
--Regular Warnings
local warnImpalingSpear				= mod:Warning({type = "target", spellId = 192094, color = 3, noFilter = true, legacyOption = "announce192094target"})

--Special Warnings
local warnReinforcements		= mod:Warning({type = "switch", spellId = 192072, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "bigmobsoon", legacyOption = "SpecWarn192072switch"})
local warnCrashingwave			= mod:Warning({type = "dodge", spellId = 191900, color = 2, special = true, voiceVersion = 2, voice = "chargemove", legacyOption = "SpecWarn191900dodge"})
local warnImpalingSpearMoveTo			= mod:Warning({type = "moveto", spellId = 192094, color = 3, special = true, voiceVersion = 8, voice = "behindmob", legacyOption = "SpecWarn192094moveto"})
local yellImpalingSpear				= mod:NewYell(192094)
local warnRestoration			= mod:Warning({type = "interrupt", spellId = 197502, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn197502interrupt"})

local timerHatecoilCD				= mod:NewCDTimer(28, 192072, nil, nil, nil, 1)--Review more for sequence
local timerSpearCD					= mod:NewCDTimer(28, 192094, nil, nil, nil, 3)

mod.vb.firstReinforcement = 0--1 melee 2 cacster

function mod:OnCombatStart(delay)
	self.vb.firstReinforcement = 0
--	timerHatecoilCD:Start(3-delay)--Instantly on pull
	timerSpearCD:Start(28-delay)
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 192094 then
		timerSpearCD:Start()
		if args:IsPlayer() then
			warnImpalingSpearMoveTo:Show(DBM_COMMON_L.ADDS)
			yellImpalingSpear:Yell()
			warnImpalingSpearMoveTo:Play("behindmob")
		else
			warnImpalingSpear:Show(args.destName)
		end
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 192073 and self:IsNormal() then--Caster mob
		warnReinforcements:Show()
		warnReinforcements:Play("bigmobsoon")
		if self.vb.firstReinforcement == 0 then
			self.vb.firstReinforcement = 2
		end
		timerHatecoilCD:Start(self.vb.firstReinforcement == 2 and 20 or 32)
	elseif spellId == 192072 and self:IsNormal() then--Melee mob
		warnReinforcements:Show()
		warnReinforcements:Play("bigmobsoon")
		if self.vb.firstReinforcement == 0 then
			self.vb.firstReinforcement = 1
		end
		timerHatecoilCD:Start(self.vb.firstReinforcement == 1 and 20 or 32)
	elseif spellId == 196563 then--Both of them (heroic+)
		warnReinforcements:Show()
		warnReinforcements:Play("bigmobsoon")
		timerHatecoilCD:Start()
	elseif spellId == 197502 then
		warnRestoration:Show(args.sourceName)
		warnRestoration:Play("kickcast")
	elseif spellId == 191900 then
		warnCrashingwave:Show()
		warnCrashingwave:Play("chargemove")
	end
end
