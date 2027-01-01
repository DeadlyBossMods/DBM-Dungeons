local mod	= DBM:NewMod("Rabbit", "DBM-WorldEvents", 3)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(58336)
mod:SetModelID(328)
mod:SetZone(974)

mod:RegisterCombat("combat")

--Rest of mod below this point is only useful pre midnight
if DBM:IsRestricted() then return end

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 114078"
)

local warnTeeth				= mod:Warning({type = "target", spellId = 114078, color = 3, legacyOption = "announce114078target"})

local yellTeeth				= mod:NewYell(114078)

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 114078 then
		warnTeeth:Show(args.destName)
		if args:IsPlayer() then
			yellTeeth:Yell()
		end
	end
end
