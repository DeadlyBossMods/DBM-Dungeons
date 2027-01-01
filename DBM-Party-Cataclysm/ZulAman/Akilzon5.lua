local mod	= DBM:NewMod(186, "DBM-Party-Cataclysm", 10, 77)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(23574)
mod:SetEncounterID(1189)
mod:SetUsedIcons(1, 8)
mod:SetZone(568)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 97318",
	"SPELL_CAST_SUCCESS 43648"
)

local warnStormSoon		= mod:Warning({type = "soon", spellId = 43648, color = 0, icon = 3, legacyOption = "announce43648soon"})
--Regular Warnings
local warnPlucked		= mod:Warning({type = "target", spellId = 97318, color = 2, noFilter = true, legacyOption = "announce97318target"})

--Special Warnings
local warnStorm		= mod:Warning({type = "moveto", spellId = 43648, color = 2, special = true, voiceVersion = 1, voice = "gather", legacyOption = "SpecWarn43648moveto"})

local timerStorm		= mod:NewCastTimer(8, 43648, nil, nil, nil, 2)
local timerStormCD		= mod:NewCDTimer(55, 43648, nil, nil, nil, 3)

local berserkTimer		= mod:NewBerserkTimer(600)

mod:AddBoolOption("RangeFrame", true)
mod:AddSetIconOption("StormIcon", 43648, true, 0, {1})
mod:AddSetIconOption("SetIconOnEagle", 97318, true, 5, {8})

function mod:OnCombatStart(delay)
	warnStormSoon:Schedule(43)
	timerStormCD:Start(48)
	berserkTimer:Start(-delay)
end


function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 97318 then
		if args:IsDestTypePlayer() then
			warnPlucked:Show(args.destName)
		else
			self:ScanForMobs(args.destGUID, 2, 8, 1, nil, 10, "SetIconOnEagle")
		end
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 43648 then
		warnStorm:Show(args.destName)
		warnStorm:Play("gather")
		timerStorm:Start()
		warnStormSoon:Schedule(50)
		timerStormCD:Start()
		if self.Options.StormIcon then
			self:SetIcon(args.destName, 1, 8)
		end
	end
end

