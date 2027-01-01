local mod	= DBM:NewMod(1694, "DBM-Party-Legion", 9, 777)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(101951)
mod:SetEncounterID(1845)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 202062",
	"SPELL_CAST_START 201672 201960",
	"SPELL_CAST_SUCCESS 202062 201379"
)

--Regular Warnings
local warnBreath					= mod:Warning({type = "spell", spellId = 201379, color = 1, optionDefault = "Tank", legacyOption = "announce201379spell"})

--Special Warnings
local warnRelentlessStorm		= mod:Warning({type = "dodge", spellId = 201672, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn201672dodge"})
local warnFrigidWinds			= mod:Warning({type = "moveaway", spellId = 201672, color = 1, special = true, voiceVersion = 2, voice = "scatter", legacyOption = "SpecWarn201672moveaway"})
local warnIceBomb				= mod:Warning({type = "dodge", spellId = 201960, color = 3, special = true, voiceVersion = 2, voice = "findshelter", legacyOption = "SpecWarn201960dodge"})

local timerRelentlessStormCD		= mod:NewNextTimer(14, 201672, nil, nil, nil, 3)--14, 47 alternating
local timerFrigidWindsCD			= mod:NewNextTimer(61, 202062, nil, nil, nil, 3, nil, DBM_COMMON_L.HEROIC_ICON)
local timerIceBombCD				= mod:NewNextTimer(61, 201960, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)
local timerFrostBreathCD			= mod:NewNextTimer(61, 201379, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)

mod.vb.stormCount = 0
mod.vb.breathCount = 0

function mod:OnCombatStart(delay)
	self.vb.stormCount = 0
	self.vb.breathCount = 0
	timerFrostBreathCD:Start(5-delay)
	timerRelentlessStormCD:Start(11-delay)
	if not self:IsNormal() then
		timerFrigidWindsCD:Start(36.5-delay)
	end
	timerIceBombCD:Start(45-delay)
end


function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 202062 then
		timerFrigidWindsCD:Start()
	elseif spellId == 201379 then
		self.vb.breathCount = self.vb.breathCount + 1
		warnBreath:Show()
		if self.vb.breathCount % 2 == 0 then
			timerFrostBreathCD:Start(35)
		else
			timerFrostBreathCD:Start(26)
		end
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 202062 and args:IsPlayer() then
		warnFrigidWinds:Show()
		warnFrigidWinds:Play("scatter")
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 201672 then
		self.vb.stormCount = self.vb.stormCount + 1
		warnRelentlessStorm:Show()
		warnRelentlessStorm:Play("watchstep")
		if self.vb.stormCount % 2 == 0 then
			timerRelentlessStormCD:Start(47)
		else
			timerRelentlessStormCD:Start(14)
		end
	elseif spellId == 201960 then
		warnIceBomb:Show()
		warnIceBomb:Play("findshelter")
		timerIceBombCD:Start()
	end
end
