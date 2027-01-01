local mod	= DBM:NewMod(122, "DBM-Party-Cataclysm", 5, 69)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(44819)
mod:SetEncounterID(1055)
mod:SetZone(755)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 84982",
	"SPELL_CAST_START 84522 91872",
	"SPELL_CAST_SUCCESS 84589 83066 83151",
	"SPELL_SUMMON 84547 84553 84554"
)

--Regular Warnings
local warnStaticShock		= mod:Warning({type = "count", spellId = 84547, color = 3, legacyOption = "announce84547count"})	-- Summons a "Servant of Siamat"
local warnThunderCrash		= mod:Warning({type = "cast", spellId = 84522, color = 2, legacyOption = "announce84522cast"})
local warnDeflectingWinds	= mod:Warning({type = "spell", spellId = 84589, color = 2, legacyOption = "announce84589spell"})
local warnWailingWinds		= mod:Warning({type = "spell", spellId = 83066, color = 2, legacyOption = "announce83066spell"})--Useful?
local warnAbsorbStorms		= mod:Warning({type = "spell", spellId = 83151, color = 1, optionDefault = false, optionVersion = 2, legacyOption = "announce83151spell2"})
local warnGatheredStorms	= mod:Warning({type = "spell", spellId = 84982, color = 2, legacyOption = "announce84982spell"})
local warnLightningCharge	= mod:Warning({type = "cast", spellId = 91872, color = 2, legacyOption = "announce91872cast"})

--Special Warnings
local warnPhase2Soon		= mod:Warning({type = "text", text = "specWarnPhase2Soon", color = 2, special = true, optionDefault = true, voiceVersion = 2, voice = "ptwo"})

local timerThunderCrash		= mod:NewCastTimer(3, 84522, nil, nil, nil, 3)
local timerWailingWinds		= mod:NewBuffActiveTimer(6, 83066, nil, nil, nil, 3)
local timerAbsorbStorms		= mod:NewCDTimer(33, 83151, nil, false, 2)
local timerGatheredStorms	= mod:NewBuffActiveTimer(25, 84982, nil, false, 2)
local timerPhase2Start		= mod:NewStageTimer(5)

mod.vb.servantSpawn = 0
mod.vb.thirdServant = 0

function mod:OnCombatStart(delay)
	self.vb.servantSpawn = 0
	self.vb.thirdServant = 0
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 84982 then
		warnGatheredStorms:Show()
		timerGatheredStorms:Start()
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 84522 then
		warnThunderCrash:Show()
		timerThunderCrash:Start()
	elseif spellId == 91872 then
		warnLightningCharge:Show()
		if args.sourceGUID == self.vb.thirdServant then--Third add to have spawned is dying and casting Lightning Charge
			warnPhase2Soon:Show()
			warnPhase2Soon:Play("ptwo")
			timerPhase2Start:Start()--Phase 2 starts 5 seconds after 3rd add casts static charge regardless of whether or not other adds are dead.
		end
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 84589 then
		warnDeflectingWinds:Show()
	elseif spellId == 83066 then
		warnWailingWinds:Show()
		timerWailingWinds:Start()
	elseif spellId == 83151 then
		warnAbsorbStorms:Show()
		timerAbsorbStorms:Start()
	end
end

function mod:SPELL_SUMMON(args)
	if args:IsSpellID(84547, 84553, 84554) then
		self.vb.servantSpawn = self.vb.servantSpawn + 1
		warnStaticShock:Show(self.vb.servantSpawn)
		if self.vb.thirdServant == 3 then--Third add spawned
			self.vb.thirdServant = args.destGUID
		end
	end
end
