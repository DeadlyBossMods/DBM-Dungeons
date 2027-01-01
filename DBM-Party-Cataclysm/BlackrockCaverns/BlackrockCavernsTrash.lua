if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("BlackrockCavernsTrash", "DBM-Party-Cataclysm", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)
mod:SetZone(645)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
--	"SPELL_CAST_START",
--	"SPELL_CAST_SUCCESS",
	"SPELL_AURA_APPLIED 76686"
--	"SPELL_AURA_APPLIED_DOSE",
--	"SPELL_AURA_REMOVED",
--	"UNIT_DIED"
)

--[[

--]]

--Regular Warnings
local warnShadowPrison							= mod:Warning({type = "target", spellId = 76686, color = 2, optionDefault = "Healer", noFilter = true, legacyOption = "announce76686target"})

--Special Warnings
local warnShadowPrisonStopMove						= mod:Warning({type = "stopmove", spellId = 76686, color = 1, special = true, voiceVersion = 2, voice = "stopmove", legacyOption = "SpecWarn76686stopmove"})--You warning not move away, because some strategies involve actually baiting charge into melee instead of out
--local yellnViciousAmbush						= mod:NewYell(388984)
--local warnMonotonousLecture					= mod:Warning({type = "interrupt", spellId = 388392, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn388392interrupt"})

--local playerName = UnitName("player")

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc

--[[
function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if not self:IsValidWarning(args.sourceGUID) then return end
	if spellId == 387910 then

	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 390915 and self:AntiSpam(3, 2) then

	end
end
--]]

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 76686 then
		if args:IsPlayer() then
			warnShadowPrisonStopMove:Show()
			warnShadowPrisonStopMove:Play("stopmove")
		else
			warnShadowPrison:Show(args.destName)
		end
	end
end
--mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

--[[
function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 387843 and args:IsPlayer() then

	end
end

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 196044 then

	end
end
--]]
