local mod	= DBM:NewMod(184, "DBM-Party-Cataclysm", 11, 76)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(52053)
mod:SetEncounterID(1181)
mod:SetUsedIcons(8)
mod:SetZone(859)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 96338 96316 96916",
	"SPELL_CAST_START 96914 96338 96342"
)

--Regular Warnings
local warnZanzilElixir		= mod:Warning({type = "spell", spellId = 96316, color = 3, legacyOption = "announce96316spell"})
local warnZanzilFire		= mod:Warning({type = "spell", spellId = 96914, color = 2, legacyOption = "announce96914spell"})
local warnZanzilGas			= mod:Warning({type = "spell", spellId = 96338, color = 2, legacyOption = "announce96338spell"})
local warnGaze				= mod:Warning({type = "target", spellId = 96342, color = 2, noFilter = true, legacyOption = "announce96342target"})

--Special Warnings
local warnGazeRun			= mod:Warning({type = "run", spellId = 96342, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn96342run"})
local warnToxic				= mod:Warning({type = "text", text = "SpecWarnToxic", color = 2, special = true, optionVersion = 2, voiceVersion = 8, voice = "useitem"})
local warnFire			= mod:Warning({type = "move", spellId = 96916, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn96916move"})
mod.localization.options.SpecWarnToxic2 = mod.localization.options.SpecWarnToxic

local timerZanzilGas		= mod:NewBuffActiveTimer(7, 96338, nil, nil, nil, 2)
local timerGaze				= mod:NewTargetTimer(17, 96342, nil, nil, nil, 3)
local timerZanzilElixir		= mod:NewCDTimer(30, 96316, nil, nil, nil, 1)

mod:AddSetIconOption("SetIconOnGaze", 96342, false, 0, {8})
mod:AddBoolOption("InfoFrame", "Healer")--on by default for healers, so they know what numpties to heal through gas

local frameDebuff = DBM:GetSpellName(96328)

function mod:GazeTarget()
	local targetname = self:GetBossTarget(52054)
	if not targetname then return end
	timerGaze:Start(targetname)
	if self.Options.SetIconOnGaze then
		self:SetIcon(targetname, 8, 17)
	end
	if targetname == UnitName("player") then
		warnGazeRun:Show()
		warnGazeRun:Play("justrun")
	else
		warnGaze:Show(targetname)
	end
end

function mod:OnCombatStart(delay)
	if self.Options.InfoFrame then
		DBM.InfoFrame:SetHeader(L.PlayerDebuffs)
		DBM.InfoFrame:Show(5, "playergooddebuff", frameDebuff)
	end
end

function mod:OnCombatEnd()
	if self.Options.InfoFrame then
		DBM.InfoFrame:Hide()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 96338 then
		timerZanzilGas:Start()
	elseif args.spellId == 96316 then
		warnZanzilElixir:Show()
		timerZanzilElixir:Start()
	elseif args.spellId == 96916 and args:IsPlayer() and self:AntiSpam() then
		warnFire:Show()
		warnFire:Play("watchfeet")
	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 96914 then
		warnZanzilFire:Show()
	elseif args.spellId == 96338 then
		warnZanzilGas:Show()
		if not DBM:UnitDebuff("player", args.spellName) and not UnitIsDeadOrGhost("player") then
			warnToxic:Show()
			warnToxic:Play("useitem")
		end
	elseif args.spellId == 96342 and self:IsInCombat() then
		self:ScheduleMethod(0.2, "GazeTarget")
	end
end
