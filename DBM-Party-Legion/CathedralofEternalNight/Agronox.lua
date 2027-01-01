local mod	= DBM:NewMod(1905, "DBM-Party-Legion", 12, 900)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(117193)
mod:SetEncounterID(2055)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 235751",
	"SPELL_CAST_SUCCESS 236527 236639 236524",
	"SPELL_AURA_APPLIED 238598",
	"SPELL_PERIODIC_DAMAGE 240065",
	"SPELL_PERIODIC_MISSED 240065",
	"RAID_BOSS_WHISPER",
	"UNIT_SPELLCAST_SUCCEEDED boss1"
)

--TODO, Fulminating and succulant lashers after first. Mythic pull logs I have too short
--Regular Warnings
local warnSpores					= mod:Warning({type = "spell", spellId = 236524, color = 1, legacyOption = "announce236524spell"})

--Special Warnings
local warnTimberSmash			= mod:Warning({type = "defensive", spellId = 235751, color = 1, special = true, voiceVersion = 2, voice = "carefly", legacyOption = "SpecWarn235751defensive"})
local warnChokingVine			= mod:Warning({type = "run", spellId = 238598, color = 4, special = true, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn238598run"})
local warnSucculentSecretion	= mod:Warning({type = "move", spellId = 240065, color = 1, special = true, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn240065move"})
local warnFulminatingLashers	= mod:Warning({type = "switch", spellId = 236527, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn236527switch"})
local warnSucculentLashers		= mod:Warning({type = "switch", spellId = 236639, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn236639switch"})
local warnFixate				= mod:Warning({type = "run", spellId = 238674, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn238674run"})
local yellFixate					= mod:NewYell(238674)

local timerTimberSmashCD			= mod:NewCDTimer(21.7, 235751, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON, nil, 2, 4)
local timerChokingVinesCD			= mod:NewCDTimer(30, 238598, nil, nil, nil, 3)
local timerFulminatingLashersCD		= mod:NewCDTimer(30, 236527, nil, nil, nil, 1)
local timerSucculentLashersCD		= mod:NewCDTimer(16.5, 236639, nil, nil, nil, 1)
local timerSporesCD					= mod:NewCDTimer(20.5, 236524, nil, nil, nil, 2)

function mod:OnCombatStart(delay)
	timerTimberSmashCD:Start(6-delay)
	timerSporesCD:Start(12-delay)
	timerFulminatingLashersCD:Start(17.5-delay)
	timerChokingVinesCD:Start(24.2-delay)
	if self:IsHard() then
		timerSucculentLashersCD:Start(18-delay)
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 235751 then
		if self:IsTanking("player", "boss1", nil, true) then
			warnTimberSmash:Show()
			warnTimberSmash:Play("carefly")
		end
		timerTimberSmashCD:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 236527 then
		warnFulminatingLashers:Show()
		warnFulminatingLashers:Play("killmob")
		--timerFulminatingLashersCD:Start()
	elseif spellId == 236639 then
		warnSucculentLashers:Show()
		warnSucculentLashers:Play("killmob")
		--timerSucculentLashersCD:Start()
	elseif spellId == 236524 then
		warnSpores:Show()
		timerSporesCD:Start()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 238598 and args:IsPlayer() then
		warnChokingVine:Show()
		warnChokingVine:Play("runaway")
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
	if spellId == 240065 and destGUID == UnitGUID("player") and self:AntiSpam(2, 1) then
		warnSucculentSecretion:Show()
		warnSucculentSecretion:Play("runaway")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE

function mod:RAID_BOSS_WHISPER(msg)
	if msg:find("spell:238674") then
		warnFixate:Show()
		warnFixate:Play("justrun")
		warnFixate:ScheduleVoice(1, "keepmove")
		yellFixate:Yell()
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 236650 then--Choking Vines
		timerChokingVinesCD:Start()
	end
end
