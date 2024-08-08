.686
.model stdcall,flat
option casemap:none
include webtools.inc
porcMain proto hwnd:DWORD,uMsg:DWORD,wParam:DWORD,lParam:DWORD


.data
;mainwindow
	szApp	db "服务器管理器",0
	szAlreadyRun db "程序已经在运行，无须再运行。",0
	taskMsg db "TaskbarCreated",0
	szIniRun db "run",0
	szIniWeb db "web",0
	szIniData db "data",0
	szIniCmd db "cmd",0
	szIniAutorun db "autorun",0
	szIniMethod db "closemethod",0
	szIniCloseArgv db "closeargv",0
	szComboCloses db "强制关闭|事件关闭",0
	dwHemuhelp db 0,0,0,0
	dwStatus dd 120,150,180,-1
	szTimeformat db "%4u-%02u-%02u %02u:%02u:%02u",0
	stProcInfo PROCESS_INFORMATION  2 dup(<>)
	stCloseFail db "偿试使用事件%s关闭程序失败，你可以使用强制关闭试试。",0
	szRun db "运行",0
	szStop db "停止",0
	szNotifyStart db "欢迎使用本程序，它将帮助您管理服务器运行,点击显示管理界面。",0
	szNotifyAleryRun db "本程序和服务器相关程序依然在运行，如果要退出请右键点这里。",0
	szNotifyExit db "程序正在关闭您的服务器并退出。",0
	szNotifyProgameFail db "%s服务程序意外中止，正在重新运行服务程序。",0
	szWeb db "网页",0
	szData db "数据库",0
	szCpuSpeed db "%dMHz",0

;ipfind
	szErrIpfind	db "域名不存在或网络链接出错，域名无法解析。",0
	szIpFormat	db '%d.%d.%d.%d',0
	szPingCmd	db "ping.exe %s -t",0
;widnow
	syslistview	db "SysListView32",0
	szWindowWin	db "窗口",0
	szWindowHwnd	db "窗口句柄",0
	szWindowPath	db "路径",0
	szFormatHwnd	db "%d",0
	szFormatPath	db "%s",0
;about
	szAboutUrl	db "http://cqitshop.com",0
	szAboutMail	db "mailto:iceer.coffee@gmail.com?subject=webtools",0
	szAboutOpen	db	"open",0
.data?
;main window
	hModuleHandle	dd ?
	hMutex	dd	?
	taskMsgId	dd ?
	hNotify mNOTIFYICONDATA <?>
	szAppIni db MAX_PATH dup (?)
	mainRect RECT <?>
	wWebRun db ?
	wDataRun db ?
	wTime	db ?
	wStart db 20 dup(?) 
	dwTickCount	dd	?
	dwTSC	dd 2 dup(?)
	iconRun dd ?
	iconStop dd ?
;ipfind
	hIpfindDlg	dd	?
	IpfindRect	RECT <?>
;window
	hWindowDlg	dd	?
	hList	dd	?
	wDragWnd	dd	?
;about
	hAboutDlg	dd ?
.code
start:
	invoke CreateMutex,NULL,TRUE,addr szApp
	mov hMutex,eax
	invoke GetLastError
	.if eax==ERROR_ALREADY_EXISTS
		invoke MessageBox,NULL,addr szAlreadyRun,addr szApp,MB_OK or MB_ICONERROR
		invoke ExitProcess,eax
	.endif
	invoke GetModuleHandle,NULL
	mov hModuleHandle,eax
	invoke InitCommonControls
	mov hIpfindDlg ,0
	mov hWindowDlg,0
	invoke LoadIcon,hModuleHandle,run
	mov iconRun,eax
	invoke LoadIcon,hModuleHandle,stop
	mov iconStop,eax
	invoke DialogBoxParam,hModuleHandle,IDD_DLGmain,NULL,porcMain,NULL
	invoke ReleaseMutex,hMutex
	invoke ExitProcess,eax
include misc.asm
include ipfind.asm
include window.asm
include about.asm
include main.asm
end start