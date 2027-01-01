local mod	= DBM:NewMod("Tonks", "DBM-WorldEvents", 3)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetZone(974)

if DBM:IsRestricted() then
	mod:RegisterSafeEvents(
		"UNIT_SPELLCAST_SUCCEEDED player",
		"UNIT_EXITED_VEHICLE player"
	)
else
	mod:RegisterEvents(
		"SPELL_CAST_SUCCESS 102341",
		"UNIT_SPELLCAST_SUCCEEDED player",
		"UNIT_DIED",
		"UNIT_EXITED_VEHICLE player"
	)
end
mod.noStatistics = true

local warnMarked			= mod:Warning({type = "run", spellId = 102341, color = 4, special = true, optionVersion = 2, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn102341run2"})

local timerGame					= mod:NewBuffActiveTimer(60, 102178, nil, nil, nil, 5, nil, nil, nil, 1, 5)

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 102341 and UnitGUID("pet") == args.destGUID and self:AntiSpam() then
		warnMarked:Show()
		warnMarked:Play("justrun")
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED(_, _, spellId)
	if self:issecretvalue(spellId) then return end
	if spellId == 102178 then
		timerGame:Start()
	end
end

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 54588 and UnitGUID("pet") == args.destGUID then
		timerGame:Cancel()
	end
end

function mod:UNIT_EXITED_VEHICLE()
	timerGame:Cancel()
end
