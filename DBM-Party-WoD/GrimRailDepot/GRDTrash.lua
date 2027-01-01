if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("GRDTrash", "DBM-Party-WoD", 3)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 166675 176032",
	"SPELL_CAST_SUCCESS 163966",
	"SPELL_AURA_APPLIED 176025 166340 171900",
	"SPELL_AURA_APPLIED_DOSE 166340",
	"SPELL_PERIODIC_DAMAGE 176033",
	"SPELL_ABSORBED 176033"
)

--TODO, add https://www.wowhead.com/spell=166380/reckless-slash ?
--Regular Warnings
local warnLavaWreath					= mod:Warning({type = "target", spellId = 176025, color = 3, noFilter = true, legacyOption = "announce176025target"})
local warnThunderousBreath				= mod:Warning({type = "spell", spellId = 171900, color = 2, legacyOption = "announce171900spell"})

--Special Warnings
local warnActivating				= mod:Warning({type = "interrupt", spellId = 163966, color = 1, special = true, optionDefault = false, optionVersion = 2, voiceVersion = 8, voice = "crowdcontrol", legacyOption = "SpecWarn163966interrupt2"})
local warnLavaWreathMoveAway				= mod:Warning({type = "moveaway", spellId = 176025, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn176025moveaway"})
local warnFlametongueGround			= mod:Warning({type = "move", spellId = 176033, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn176033move"})--Ground aoe, may add an earlier personal warning if target scanning works.
local warnShrapnelblast				= mod:Warning({type = "dodge", spellId = 166675, color = 3, special = true, optionVersion = 2, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn166675dodge2"})--160943 boss version, 166675 trash version.
local warnThunderzone				= mod:Warning({type = "move", spellId = 166340, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn166340move"})

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc, 7 off interrupt, 8 gtfo

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	if not self:IsValidWarning(args.sourceGUID) then return end
	local spellId = args.spellId
	if spellId == 166675 and self:AntiSpam(2, 1) then
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) then
			warnShrapnelblast:Show()
			warnShrapnelblast:Play("shockwave")
		end
	elseif spellId == 176032 then
		if self:IsTank() then
			warnFlametongueGround:Show()--Pre warn here for tanks, because this attack also massively buffs trash damage if they are standing in the fire too.
			warnFlametongueGround:Play("watchfeet")
		end
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 163966 and self:AntiSpam(3, 3) then
		warnActivating:Show(args.sourceName)
		warnActivating:Play("crowdcontrol")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 176025 then
		if args:IsPlayer() then
			warnLavaWreathMoveAway:Show()
			warnLavaWreathMoveAway:Play("runout")
		else
			warnLavaWreath:Show(args.destName)
		end
	elseif spellId == 166340 and args:IsPlayer() and self:AntiSpam(2, 3) then
		warnThunderzone:Show()
		warnThunderzone:Play("watchfeet")
	elseif spellId == 171900 then
		warnThunderousBreath:Show()
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
	if spellId == 176033 and destGUID == UnitGUID("player") and self:AntiSpam(2, 2) and not self:IsTrivial() then
		warnFlametongueGround:Show()
		warnFlametongueGround:Play("watchfeet")
	end
end
mod.SPELL_ABSORBED = mod.SPELL_PERIODIC_DAMAGE
