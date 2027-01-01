local mod = DBM:NewMod(547, "DBM-Party-BC", 10, 253)
local L = mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(18708)
mod:SetEncounterID(1910)
mod:SetZone(555)
mod:SetUsedIcons(8)

if not mod:IsRetail() then
	mod:SetModelID(18839)
	mod:SetModelScale(0.05)
	mod:SetModelOffset(10, -2, 0)
end

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 33711",
	"SPELL_AURA_REMOVED 33711",
	"SPELL_CAST_START 33923 38796"
)

--Regular Warnings
local warnTouch         = mod:Warning({type = "target", spellId = 33711, color = 2, legacyOption = "announce33711target"})

--Special Warnings
local warnBoom		= mod:Warning({type = "run", spellId = 33923, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn33923run"})
local warnTouchMoveAway		= mod:Warning({type = "moveaway", spellId = 33711, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn33711moveaway"})

local timerBoomCast     = mod:NewCastTimer(5, 33923, nil, nil, nil, 2)
local timerTouch        = mod:NewTargetTimer(14, 33711, nil, nil, nil, 3)

mod:AddSetIconOption("SetIconOnTouchTarget", 33711, true, 0, {8})

function mod:SPELL_CAST_START(args)
	if args.spellId == 33923 or args.spellId == 38796 then
		warnBoom:Show()
		warnBoom:Play("justrun")
		timerBoomCast:Start()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 33711 then
		timerTouch:Start(args.destName)
		if self.Options.SetIconOnTouchTarget then
			self:SetIcon(args.destName, 8)
		end
		if args:IsPlayer() then
            warnTouchMoveAway:Show()
            warnTouchMoveAway:Play("runout")
        else
			warnTouch:Show(args.destName)
        end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 33711 then
		timerTouch:Stop(args.destName)
		if self.Options.SetIconOnTouchTarget then
			self:SetIcon(args.destName, 0)
		end
	end
end
