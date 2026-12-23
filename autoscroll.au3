#include <Array.au3>
#include <Constants.au3>
#include <WinAPI.au3> ; Smooth scrolling

; Hotkeys
HotKeySet("{SPACE}", "_ToggleScroll")
HotKeySet("{F1}", "_ToggleScroll")
HotKeySet("{F2}", "_ToggleScrollDir")
HotKeySet("{F3}", "_ToggleSmooth")
HotKeySet("{UP}", "_SetScrollUp")
HotKeySet("{DOWN}", "_SetScrollDown")
HotKeySet("{LEFT}", "_IncrDelay")
HotKeySet("{RIGHT}", "_DecrDelay")
HotKeySet("{HOME}", "_IncrClicks")
HotKeySet("{END}", "_DecrClicks")
HotKeySet("q", "_IncrDelay")
HotKeySet("w", "_DecrDelay")
HotKeySet("1", "_DecrClicks")
HotKeySet("2", "_IncrClicks")
HotKeySet("{ESC}", "_Exit")
HotKeySet("{ENTER}", "_Exit")

; Configuration
Const $STEP_UNIT = 120 ; Pixel per wheel scroll
Global $g_bScrolling = True
Global $g_bSmooth = True
Global $g_sDirection = "down" ; Change to "up" to scroll upward
Global $g_iSteps = 1 ; Number of wheel notches per tick
Global $g_iDelay = 1400 ; Delay in milliseconds (lower = faster)
Global $g_iDelayMultiplier = 2 ; Delay multiplier

Global $g_iSmoothSegments = 20
Global $g_iSmoothPixels = $STEP_UNIT / $g_iSmoothSegments
Global $g_iSmoothMultiplier = 1

Global $g_aMonitorXPoints = _GetMonitorXPoints()
Global $g_iMonitorCount = UBound($g_aMonitorXPoints)

Sleep(500)

; Main Loop
While True
	_DoScroll($g_bSmooth)
WEnd

Func _DoScroll($bSmooth)
	Local $iSegments = ($bSmooth) ? $g_iSmoothSegments : 1
	Local $iPixels = ($bSmooth) ? $g_iSmoothPixels : 120
	Local $iDelay = ($bSmooth) ? ($g_iDelay / $g_iSmoothSegments) : $g_iDelay
	Local $iStep = ($bSmooth) ? ($g_iSteps * $iPixels) : $g_iSteps
	Local $iPixelStep = $g_iSteps * $iPixels * $iSegments

	; Find leftmost point on current monitor
	Local $aPos = MouseGetPos()
	For $iIndex = 0 To $g_iMonitorCount Step +1
		If $aPos[0] < $g_aMonitorXPoints[$iIndex][1] Then
			$aPos[0] = $g_aMonitorXPoints[$iIndex][0]
			ExitLoop
		EndIf
	Next

	ToolTip((($g_bScrolling) ? "ON" : "OFF") & " (" & StringFormat( _
			"%s %s, %dpx per %dms", _
			($bSmooth) ? "smooth" : "wheel", $g_sDirection, $iPixelStep, $g_iDelay) & _
			")", $aPos[0], 0, "AutoScroll:", 1, 4)

	If $g_bScrolling Then
		Local $bLoopSmooth = $bSmooth ; Prevent using step values of one another
		For $subStep = 0 To $iSegments Step +1
			If $bLoopSmooth Then
				_SmoothScroll($iStep)
			Else
				MouseWheel($g_sDirection, $iStep)
			EndIf
			Sleep($iDelay)
		Next
	Else
		Sleep(500) ; Keep CPU usage low while idle
	EndIf
EndFunc

Func _SetScrollUp()
	$g_sDirection = "up"
EndFunc

Func _SetScrollDown()
	$g_sDirection = "down"
EndFunc

Func _ToggleScrollDir()
	If ($g_sDirection == "up") Then
		$g_sDirection = "down"
	Else
		$g_sDirection = "up"
	EndIf

	Return True
EndFunc

Func _ToggleScroll()
	$g_bScrolling = Not $g_bScrolling
EndFunc

Func _ToggleSmooth()
	$g_bSmooth = Not $g_bSmooth
EndFunc

Func _IncrDelay()
	If $g_iDelay < 3000 Then
		$g_iDelay *= $g_iDelayMultiplier
	EndIf
EndFunc

Func _DecrDelay()
	If $g_iDelay > 50 Then
		$g_iDelay /= $g_iDelayMultiplier
	EndIf
EndFunc

Func _IncrClicks()
	$g_iSteps += 1
EndFunc

Func _DecrClicks()
	If $g_iSteps <= 1 Then Return
	$g_iSteps -= 1
EndFunc

Func _SmoothScroll($iStepDelta)
	Local $iDirection = (($g_sDirection == "down") ? -1 : 1)
	Local $iStep = Abs($iStepDelta)

	; $MOUSEEVENTF_WHEEL = 0x0800
	_WinAPI_Mouse_Event(0x0800, 0, 0, $iStep * $iDirection)
EndFunc

Func _GetMonitorXPoints()
	Local $aMonitors = _WinAPI_EnumDisplayMonitors()
	If @error Or Not IsArray($aMonitors) Then Return SetError(1, 0, 0)

	Local $aResult[$aMonitors[0][0]][2]
	For $iIndex = 1 To $aMonitors[0][0]
		Local $hMonitor = $aMonitors[$iIndex][0]
		Local $tRectInfo = $aMonitors[$iIndex][1]
		$aResult[$iIndex - 1][0] = DllStructGetData($tRectInfo, "left")
		$aResult[$iIndex - 1][1] = DllStructGetData($tRectInfo, "right")
	Next

	Return $aResult
EndFunc

Func _Exit()
	Exit
EndFunc
