if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("SkyreachTrash", "DBM-Party-WoD", 7)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)
mod:SetZone(1209)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_AURA_APPLIED 160303 160288"
)

local warnSolarDetonation		= mod:Warning({type = "moveaway", spellId = 160288, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn160288moveaway"})

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled or self:IsDifficulty("normal5") or self:IsTrivial() then return end
	local spellId = args.spellId
	if spellId == 160303 or spellId == 160288 then
		if args:IsPlayer() then
			warnSolarDetonation:Show()
			warnSolarDetonation:Play("runout")
		end
	end
end
