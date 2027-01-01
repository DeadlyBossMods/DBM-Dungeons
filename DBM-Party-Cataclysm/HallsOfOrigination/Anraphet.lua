local mod	= DBM:NewMod(126, "DBM-Party-Cataclysm", 4, 70)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(39788)
mod:SetEncounterID(1075)
mod:SetZone(644)

mod:RegisterCombat("combat")

mod:RegisterEvents(
	"CHAT_MSG_MONSTER_SAY"
)

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 75603 77336 77235 76956",
	"SPELL_AURA_REMOVED 75603",
	"SPELL_CAST_START 76184 75622 77241"
)

--Regular Warnings
local warnAlphaBeams		= mod:Warning({type = "spell", spellId = 76184, color = 3, legacyOption = "announce76184spell"})
local warnOmegaStance		= mod:Warning({type = "spell", spellId = 75622, color = 3, legacyOption = "announce75622spell"})
local warnNemesis			= mod:Warning({type = "target", spellId = 75603, color = 2, optionDefault = "Healer", optionVersion = 2, noFilter = true, legacyOption = "announce75603target2"})
local warnBubble			= mod:Warning({type = "target", spellId = 77336, color = 2, noFilter = true, legacyOption = "announce77336target"})
local warnImpale			= mod:Warning({type = "target", spellId = 77235, color = 2, noFilter = true, legacyOption = "announce77235target"})
local warnInferno			= mod:Warning({type = "spell", spellId = 77241, color = 2, legacyOption = "announce77241spell"})

--Special Warnings
local warnAlphaBeamsMove	= mod:Warning({type = "move", spellId = 76956, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn76956move"})

local timerAlphaBeams		= mod:NewBuffActiveTimer(16, 76184, nil, nil, nil, 6)
local timerAlphaBeamsCD		= mod:NewCDTimer(47, 76184, nil, nil, nil, 3)
local timerOmegaStance		= mod:NewBuffActiveTimer(8, 75622, nil, nil, nil, 6)
local timerOmegaStanceCD	= mod:NewCDTimer(47, 75622, nil, nil, nil, 6)
local timerNemesis			= mod:NewTargetTimer(5, 75603, nil, "Healer", 2, 5, nil, DBM_COMMON_L.HEALER_ICON..DBM_COMMON_L.MAGIC_ICON)
local timerBubble			= mod:NewCDTimer(15, 77336, nil, nil, nil, 3, nil, DBM_COMMON_L.DAMAGE_ICON)
local timerImpale			= mod:NewTargetTimer(3, 77235, nil, nil, nil, 3)
local timerImpaleCD			= mod:NewCDTimer(20, 77235, nil, nil, nil, 3)
local timerInferno			= mod:NewCDTimer(17, 77241, nil, nil, nil, 2)

local timerGauntlet			= mod:NewAchievementTimer(300, 5296, "achievementGauntlet")

function mod:OnCombatStart(delay)
	timerAlphaBeamsCD:Start(10-delay)
	timerOmegaStanceCD:Start(35-delay)
	timerGauntlet:Cancel()--it actually cancels a few seconds before engage but this doesn't require localisation and extra yell checks.
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 75603 then
		warnNemesis:Show(args.destName)
		timerNemesis:Start(args.destName)
	elseif args.spellId == 77336 then
		warnBubble:Show(args.destName)
		timerBubble:Show()
	elseif args.spellId == 77235 then
		warnImpale:Show(args.destName)
		timerImpale:Start(args.destName)
		timerImpaleCD:Start()
	elseif args.spellId == 76956 and args:IsPlayer() then
		warnAlphaBeamsMove:Show()
		warnAlphaBeamsMove:Play("watchfeet")
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 75603 then
		timerNemesis:Cancel(args.destName)
	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 76184 then
		warnAlphaBeams:Show()
		timerAlphaBeams:Start()
		timerAlphaBeamsCD:Start()
	elseif args.spellId == 75622 then
		warnOmegaStance:Show()
		timerOmegaStance:Start()
		timerOmegaStanceCD:Start()
	elseif args.spellId == 77241 then
		warnInferno:Show()
		timerInferno:Start()
	end
end

function mod:CHAT_MSG_MONSTER_SAY(msg)
	if msg == L.Brann or msg:find(L.Brann) then
		self:SendSync("HoOGauntlet")
	end
end

function mod:OnSync(msg)
	if msg == "HoOGauntlet" then
		if not self:IsDifficulty("normal5") then
			timerGauntlet:Start()
		end
	end
end
