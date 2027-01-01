local mod	= DBM:NewMod(657, "DBM-Party-MoP", 3, 312)
local L		= mod:GetLocalizedStrings()

if DBM:IsRetail() then
	mod.statTypes = "normal,heroic,challenge,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(56541)
mod:SetEncounterID(1304)
mod:SetHotfixNoticeRev(20240517000000)
mod:SetMinSyncRevision(20240517000000)
mod:SetReCombatTime(60)

-- pre-bosswave. Novice -> Black Sash (Fragrant Lotus, Flying Snow). this runs automaticially.
-- maybe we need Black Sash wave warns.
-- but boss (Master Snowdrift) not combat starts automaticilly.
mod:RegisterCombat("combat")
mod:DisableFriendlyDetection()--Goes friendly on defeat, and make still be ticking damage, recombat time alone didn't fix issue

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 118961",
	"SPELL_AURA_REMOVED 118961",
	"SPELL_CAST_START 106853 106434",
	"UNIT_SPELLCAST_SUCCEEDED boss1"
)

--TODO, updated phase 3 detection, old detection invalid now
--Chi blast warns very spammy. and not useful.
local warnTornadoKick		= mod:Warning({type = "spell", spellId = 106434, color = 2, legacyOption = "announce106434spell"})
local warnPhase2			= mod:Warning({type = "stage", spellId = 2, color = 1, legacyOption = "announce2stage"})
local warnChaseDown			= mod:Warning({type = "target", spellId = 118961, color = 2, legacyOption = "announce118961target"})--Targeting spell for Tornado Slam (106352)
-- phase3 ability not found yet.
--Regular Warnings
local warnPhase3			= mod:Warning({type = "stage", spellId = 3, color = 1, legacyOption = "announce3stage"})

--Special Warnings
local warnFists			= mod:Warning({type = "dodge", spellId = 106853, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn106853dodge"})
local warnChaseDownYou		= mod:Warning({type = "you", spellId = 118961, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn118961you"})

local timerFistsOfFuryCD	= mod:NewCDTimer(23, 106853, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)--Not enough data to really verify this
local timerTornadoKickCD	= mod:NewCDTimer(32, 106434, nil, nil, nil, 2)--Or this
--local timerChaseDownCD	= mod:NewCDTimer(22, 118961)--Unknown
local timerChaseDown		= mod:NewTargetTimer(11, 118961, nil, nil, nil, 5)

function mod:OnCombatStart(delay)
	self:SetStage(1)
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 118961 then
		timerChaseDown:Start(args.destName)
--		timerChaseDownCD:Start()
		if args:IsPlayer() then
			warnChaseDownYou:Show()
			warnChaseDownYou:Play("justrun")
		else
			warnChaseDown:Show(args.destName)
		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 118961 then
		timerChaseDown:Cancel(args.destName)
	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 106853 then
		warnFists:Show()
		warnFists:Play("shockwave")
		timerFistsOfFuryCD:Start()
	elseif args.spellId == 106434 then
		warnTornadoKick:Show()
		timerTornadoKickCD:Start()
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 110324 then
		if self:GetStage(1) then
			self:GetStage(2)
			warnPhase2:Show()
		end
		timerFistsOfFuryCD:Cancel()
		timerTornadoKickCD:Cancel()
	elseif spellId == 123096 then -- only first defeat?
		DBM:EndCombat(self)
	end
end
