local mod	= DBM:NewMod(1186, "DBM-Party-WoD", 1, 547)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(76177)
mod:SetEncounterID(1685)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 154477",
	"SPELL_CAST_START 155327 153994"
)

--TODO, soul vessel is probably wrong now.
--Even on CM, fights too short to get a good soulvessel timer. Still need better logs

local warnSWP				= mod:Warning({type = "dispel", spellId = 154477, color = 1, special = true, optionDefault = "RemoveMagic", optionVersion = 2, voiceVersion = 2, voice = "dispelnow", legacyOption = "SpecWarn154477dispel2"})
local warnSoulVessel		= mod:Warning({type = "spell", spellId = 155327, color = 2, special = true, voiceVersion = 2, voice = "findshadow", legacyOption = "SpecWarn155327spell"})
local warnSoulVesselEnd		= mod:Warning({type = "ends", spellId = 155327, color = 1, special = true, voiceVersion = 2, voice = "safenow", legacyOption = "SpecWarn155327ends"})
local warnTornSpirits		= mod:Warning({type = "switch", spellId = 153991, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "mobsoon", legacyOption = "SpecWarn153991switch"})

local timerSoulVessel			= mod:NewBuffActiveTimer(11.5, 155327, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON)
local timerSoulVesselCD			= mod:NewCDTimer(51.5, 155327, nil, nil, nil, 6)
local timerTornSpiritsCD		= mod:NewCDTimer(25.5, 153991, nil, nil, nil, 1)

function mod:OnCombatStart(delay)
	timerSoulVesselCD:Start(20-delay)
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 154477 and args:IsDestTypePlayer() and self:CheckDispelFilter("magic") then
		warnSWP:Show(args.destName)
		warnSWP:Play("dispelnow")
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 155327 then
		warnSoulVessel:Show()
		warnSoulVesselEnd:Schedule(11.5)
		timerSoulVessel:Start()
		timerTornSpiritsCD:Start()
		timerSoulVesselCD:Start()
		warnSoulVessel:Play("findshadow")
		warnSoulVesselEnd:ScheduleVoice(11.5, "safenow")
	elseif spellId == 153994 then
		warnTornSpirits:Show()
		warnTornSpirits:Play("mobsoon")
	end
end
