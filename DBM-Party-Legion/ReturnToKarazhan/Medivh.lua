local mod	= DBM:NewMod(1817, "DBM-Party-Legion", 11, 860)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "heroic,mythic,challenge"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(114350)
mod:SetEncounterID(1965)
mod:SetUsedIcons(1, 2)
--mod:SetHotfixNoticeRev(14922)
--mod.respawnTime = 30

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 227628 227592 227779 228269 228334",
	"SPELL_AURA_APPLIED 227592 228261 228249",
	"SPELL_AURA_REMOVED 227592 228261",
	"UNIT_SPELLCAST_SUCCEEDED boss1 boss2 boss3"
)

--Regular Warnings
local warnInfernoBolt				= mod:Warning({type = "target", spellId = 227615, color = 2, legacyOption = "announce227615target"})
local warnFlameWreath				= mod:Warning({type = "cast", spellId = 228269, color = 3, legacyOption = "announce228269cast"})
local warnFlameWreathTargets		= mod:Warning({type = "target", spellId = 228269, color = 3, legacyOption = "announce228269target"})

--Special Warnings
local warnArcaneMissiles		= mod:Warning({type = "defensive", spellId = 227628, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn227628defensive"})
local warnFrostbite				= mod:Warning({type = "interrupt", spellId = 227592, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn227592interrupt"})
local warnInfernoBoltMoveTo		= mod:Warning({type = "moveto", spellId = 227615, color = 1, special = true, voiceVersion = 2, voice = "gather", legacyOption = "SpecWarn227615moveto"})
local warnInfernoBoltMoveAway	= mod:Warning({type = "moveaway", spellId = 227615, color = 1, special = true, voiceVersion = 2, voice = "scatter", legacyOption = "SpecWarn227615moveaway"})
local warnCeaselessWinter		= mod:Warning({type = "spell", spellId = 227779, color = 2, special = true, voiceVersion = 2, voice = "keepjump", legacyOption = "SpecWarn227779spell"})
local warnFlameWreathYou			= mod:Warning({type = "you", spellId = 228261, color = 3, special = true, voiceVersion = 2, voice = "stopmove", legacyOption = "SpecWarn228261you"})
local yellFlameWreath				= mod:NewYell(228261)
local warnGuardiansImage		= mod:Warning({type = "switch", spellId = 228334, color = 1, special = true, voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn228334switch"})

local timerSpecialCD				= mod:NewCDSpecialTimer(30, 228582, nil, nil, nil, nil, nil, nil, nil, 1, 4)

mod:AddSetIconOption("SetIconOnWreath", 228261, true, 6, {1, 2})
--mod:AddInfoFrameOption(198108, false)

mod.vb.playersFrozen = 0
mod.vb.imagesActive = false
local frostBiteName, flameWreathName = DBM:GetSpellName(227592), DBM:GetSpellName(228261)

function mod:OnCombatStart(delay)
	self.vb.playersFrozen = 0
	self.vb.imagesActive = false
	timerSpecialCD:Start(33.5)
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 227628 then
		if self:IsTanking("player", "boss1", nil, true) then
			warnArcaneMissiles:Show()
			warnArcaneMissiles:Play("defensive")
		end
	elseif spellId == 227592 then
		warnFrostbite:Show(args.sourceName)
		warnFrostbite:Play("kickcast")
	elseif spellId == 227779 then
		warnCeaselessWinter:Show()
		warnCeaselessWinter:Play("keepjump")
		timerSpecialCD:Start(32.5)
	elseif spellId == 228269 then
		warnFlameWreath:Show()
		timerSpecialCD:Start(31.5)
	elseif spellId == 228334 then
		self.vb.imagesActive = true
		warnGuardiansImage:Show()
		warnGuardiansImage:Play("killmob")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 227592 then
		self.vb.playersFrozen = self.vb.playersFrozen + 1
	elseif spellId == 228261 then
		warnFlameWreathTargets:CombinedShow(0.3, args.destName)
		if args:IsPlayer() then
			warnFlameWreathYou:Show()
			warnFlameWreathYou:Play("stopmove")
			yellFlameWreath:Yell()
		end
		if self.Options.SetIconOnWreath then
			self:SetAlphaIcon(0.5, args.destName, 2)
		end
	elseif spellId == 228249 then
		if args:IsPlayer() then
			if self.vb.playersFrozen == 0 then
				warnInfernoBoltMoveAway:Show()
				warnInfernoBoltMoveAway:Play("scatter")
			else
				warnInfernoBoltMoveTo:Show(frostBiteName)
				warnInfernoBoltMoveTo:Play("gather")
			end
		else
			warnInfernoBolt:Show(args.destName)
		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 227592 then
		self.vb.playersFrozen = self.vb.playersFrozen - 1
	elseif spellId == 228261 then
		if self.Options.SetIconOnWreath then
			self:SetIcon(args.destName, 0)
		end
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 228582 and self.vb.imagesActive then--Mana Regen
		self.vb.imagesActive = false
		timerSpecialCD:Start()
	end
end
