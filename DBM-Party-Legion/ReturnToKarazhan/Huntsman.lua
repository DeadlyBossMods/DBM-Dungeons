local mod	= DBM:NewMod(1835, "DBM-Party-Legion", 11, 860)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "heroic,mythic,challenge"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(114262, 114264)--114264 midnight
mod:SetEncounterID(1960)--Verify
mod:SetUsedIcons(1)
--mod:SetHotfixNoticeRev(14922)
--mod.respawnTime = 30

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 227363 227365 227339 227493 228852",
--	"VEHICLE_ANGLE_UPDATE",
	"UNIT_SPELLCAST_SUCCEEDED boss1 boss2"
)

--Most of midnights timers are too short to really be worth including. he either spams charge or spams spectral chargers.
local warnMightyStomp			= mod:Warning({type = "stopcast", spellId = 227363, color = 1, special = true, optionDefault = "SpellCaster", voiceVersion = 2, voice = "stopcast", legacyOption = "SpecWarn227363cast"})
local warnSpectralCharge		= mod:Warning({type = "dodge", spellId = 227365, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn227365dodge"})
--On Foot
local warnMezair				= mod:Warning({type = "dodge", spellId = 227339, color = 1, special = true, voiceVersion = 2, voice = "chargemove", legacyOption = "SpecWarn227339dodge"})
local warnMortalStrike			= mod:Warning({type = "defensive", spellId = 227493, color = 1, special = true, optionVersion = 2, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn227493defensive2"})
local warnSharedSuffering		= mod:Warning({type = "moveto", spellId = 228852, color = 3, special = true, voiceVersion = 2, voice = "gathershare", legacyOption = "SpecWarn228852moveto"})
local yellSharedSuffering			= mod:NewYell(228852)

local timerMortalStrikeCD			= mod:NewNextTimer(11, 227493, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerSharedSufferingCD		= mod:NewNextTimer(19, 228852, nil, nil, nil, 3, nil, nil, nil, 1, 4)

mod:AddSetIconOption("SetIconOnSharedSuffering", 228852, true, 0, {1})

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 227363 then
		warnMightyStomp:Show()
		warnMightyStomp:Play("stopcast")
	elseif spellId == 227365 then
		warnSpectralCharge:Show()
		warnSpectralCharge:Play("watchstep")
	elseif spellId == 227339 then
		warnMezair:Show()
		warnMezair:Play("chargemove")
	elseif spellId == 227493 then
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) then
			warnMortalStrike:Show()
			warnMortalStrike:Play("defensive")
		end
	elseif spellId == 228852 then
		local targetName = TANK
		local unitIsPlayer = false
		for uId in DBM:GetGroupMembers() do
			if self:IsTanking(uId) then
				targetName = UnitName(uId)
				if UnitIsUnit("player", uId) then
					unitIsPlayer = true
				end
				if self.Options.SetIconOnSharedSuffering then
					self:SetIcon(args.destName, 1, 4)
				end
				break
			end
		end
		if unitIsPlayer then
			yellSharedSuffering:Yell()
		else
			warnSharedSuffering:Show(targetName)
			warnSharedSuffering:Play("gathershare")
		end
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 227338 then--Riderless
		timerMortalStrikeCD:Start()
		timerSharedSufferingCD:Start()
	elseif spellId == 227584 or spellId == 227601 then--Mounted or Intermission
		timerMortalStrikeCD:Stop()
		timerSharedSufferingCD:Stop()
	end
end

