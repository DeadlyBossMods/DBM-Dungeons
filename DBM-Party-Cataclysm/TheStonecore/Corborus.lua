local mod	= DBM:NewMod(110, "DBM-Party-Cataclysm", 7, 67)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = DBM:GetTOC() >= 120200
mod:SetCreatureID(43438)
mod:SetEncounterID(1056)
mod:SetZone(725)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--local specWarnQuake				= mod:NewSpecialWarningCount(1229342, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnBurrow				= mod:NewSpecialWarningCount(1229316, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnRockBlast			= mod:NewSpecialWarningCount(1228449, nil, nil, nil, 2, 2, nil, nil, "placeholder")
	--local specWarnTailSwipe			= mod:NewSpecialWarningCount(1326174, nil, nil, nil, 2, 2, nil, nil, "placeholder")

	--Likely primary timers
	--local timerQuakeCD				= mod:NewCDCountTimer(20.5, 1229342, nil, nil, nil, 5, nil, DBM_COMMON_L.HEALER_ICON)
	--local timerBurrowCD				= mod:NewCDCountTimer(20.5, 1229316, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
	--local timerRockBlastCD			= mod:NewCDCountTimer(20.5, 1228449, nil, nil, nil, 3, nil, DBM_COMMON_L.BLEED_ICON)
	--local timerTailSwipeCD			= mod:NewCDCountTimer(20.5, 1326174, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)

	--mod:AddAuraSoundOption(1229338, true, 1229316, 1, 1, "placeholder", 2)--Shattering Bite (Burrow)
	--mod:AddAuraSoundOption(1229330, true, 1229316, 1, 1, "placeholder", 2)--Sink Hole (Burrow)

	--local badStateDetected = false

	--[[
	---@param self DBMMod
	---@param dontSetAlerts boolean?
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			--specWarnQuake:SetAlert(1101, "placeholder", 2, 2)
			--specWarnBurrow:SetAlert(1102, "placeholder", 2, 2)
			--specWarnRockBlast:SetAlert(1103, "placeholder", 2, 2)
			--specWarnTailSwipe:SetAlert(1156, "placeholder", 2, 2)
		end
		--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		--Likely primary timers
		--timerQuakeCD:SetTimeline(1101, onlyColor)
		--timerBurrowCD:SetTimeline(1102, onlyColor)
		--timerRockBlastCD:SetTimeline(1103, onlyColor)
		--timerTailSwipeCD:SetTimeline(1156, onlyColor)
	end
	--]]

	function mod:OnLimitedCombatStart()
		--self:TLCountReset()
		--[[
		if DBM.Options.HardcodedTimer and not badStateDetected then
			self:IgnoreBlizzardAPI()
			self:RegisterShortTermEvents(
				"ENCOUNTER_TIMELINE_EVENT_ADDED",
				"ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED"
			)
			setFallback(self, true)
		else
			setFallback(self)
		end
		--]]
	end

	function mod:OnCombatEnd()
		--self:TLCountReset()
		--self:UnregisterShortTermEvents()
	end

	--[[
	do
		---@param self DBMMod
		---@param timer number
		---@param timerExact number
		---@param eventID number
		local function timersAll(self, timer, timerExact, eventID)
		end

		function mod:ENCOUNTER_TIMELINE_EVENT_ADDED(eventInfo)
		end

		function mod:ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED(eventID)
		end
	end
	--]]

else

	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 86881",
		"SPELL_CAST_SUCCESS 82415",
		"UNIT_SPELLCAST_SUCCEEDED boss1"
	)

	local warnCrystalBarrage			= mod:NewTargetAnnounce(81634, 2, nil, false, 2)
	local warnDampening					= mod:NewSpellAnnounce(82415, 2)
	local warnSubmerge					= mod:NewAnnounce("WarnSubmerge", 2, "Interface\\AddOns\\DBM-Core\\textures\\CryptFiendBurrow.blp")
	local warnEmerge					= mod:NewAnnounce("WarnEmerge", 2, "Interface\\AddOns\\DBM-Core\\textures\\CryptFiendUnBurrow.blp")

	local specWarnCrystalBarrage		= mod:NewSpecialWarningYou(81634, nil, nil, nil, 1, 2, nil, nil, "targetyou")

	local timerDampening				= mod:NewCDTimer(10, 82415, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)
	local timerSubmerge					= mod:NewTimer(80, "TimerSubmerge", "Interface\\AddOns\\DBM-Core\\textures\\CryptFiendBurrow.blp", nil, nil, 6)
	local timerEmerge					= mod:NewTimer(30, "TimerEmerge", "Interface\\AddOns\\DBM-Core\\textures\\CryptFiendUnBurrow.blp", nil, nil, 6)

	local crystalTargets = {}

	function mod:OnCombatStart(delay)
		timerSubmerge:Start(30-delay)
		table.wipe(crystalTargets)
	end


	function mod:SPELL_AURA_APPLIED(args)
		if args.spellId == 86881 and not self:IsTrivial() then
			warnCrystalBarrage:CombinedShow(0.3, args.destName)
			if args:IsPlayer() then
				specWarnCrystalBarrage:Show()
				specWarnCrystalBarrage:Play("targetyou")
			end
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args.spellId == 82415 then
			warnDampening:Show()
			timerDampening:Start()
		end
	end

	--"<6.5> [INSTANCE_ENCOUNTER_ENGAGE_UNIT] Fake Args:#1#1#Corborus#0xF130A9AE00013D1D#elite#2904790#nil#nil#nil#nil#normal#0#nil#nil#nil#nil#normal#0#nil#nil#nil#nil#normal#0#Real Args:", -- [40]
	--"<36.5> [UNIT_SPELLCAST_SUCCEEDED] Corborus:Possible Target<Omegal>:boss1:ClearAllDebuffs::0:34098", -- [1228]
	--"<65.6> [UNIT_SPELLCAST_SUCCEEDED] Corborus:Possible Target<nil>:boss1:Emerge::0:81948", -- [1830]
	function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
		if spellId == 34098 then--ClearAllDebuffs, He casts this before borrowing.
			warnSubmerge:Show()
			timerEmerge:Start()
			timerDampening:Cancel()
		elseif spellId == 81948 then--Emerge, He casts this before borrowing.
			warnEmerge:Show()
			timerSubmerge:Start()
		end
	end
end
