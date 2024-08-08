include windows.inc
include kernel32.inc
includelib kernel32.lib
include user32.inc
includelib user32.lib
include shell32.inc
includelib shell32.lib
include comctl32.inc
includelib comctl32.lib
include	wsock32.inc
includelib wsock32.lib
include gdi32.inc
includelib gdi32.lib

include webtools.id


;-----------------------------------------------------------------------------------
;系统托盘显示气泡
NIF_INFO   equ 10h
;>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
;系统托盘显示气泡！
;>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
mNOTIFYICONDATA STRUCT   
cbSize            DWORD      ?
hwnd              DWORD      ?
uID               DWORD      ?
uFlags            DWORD      ?
uCallbackMessage DWORD      ?     ;回调
hIcon             DWORD      ?
szTip             BYTE 128 dup (?) ;Tooltip 提示文本
dwState           DWORD ?          ;托盘图标状态
dwStateMask       DWORD ?          ;状态掩码
szInfo            BYTE 256 DUP (?) ;文本
uTimeoutOrVersion DWORD ?          ;消失时间或版本
szInfoTitle       BYTE 64 DUP (?) ;标题
dwInfoFlags       DWORD ?          ;图标1-3
mNOTIFYICONDATA ENDS


;ipfind
THREADINFO STRUCT
  APP     DWORD      ?
  lpProcInfo   DWORD  ?
  lpStartup    DWORD  ?
  hwnd    DWORD  ?
THREADINFO ENDS

;about
LITEM struct
	imask	DWORD	?
	iLink	DWORD	?
	state	DWORD	?
	stateMask	DWORD	?
	szID	WCHAR	[MAX_LINKID_TEXT]
	szUrl	WCHAR	[L_MAX_URL_LENGTH]
LITEM ends

NMLINK	struct
	hdr	NMHDR	<?>
	litem	LITEM	<?>
NMLINK ends