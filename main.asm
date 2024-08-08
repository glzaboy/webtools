IDI_NOTIFY equ 1
WM_SHELLNOTIFY equ WM_USER+5
NIN_BALLOONUSERCLICK equ WM_USER+5
Save	proto hwnd:DWORD
Restore proto hwnd:DWORD
CREATEPROC proto lpszApp:DWORD,lpszAppArgv:DWORD,lpstStartup:DWORD,lpstProcInfo:DWORD
flashstatus proto hwnd:DWORD
CLOSEPROC proto lpstProcInfo:DWORD,closemethod:DWORD,lpszCloseargv:DWORD
showTrymsg proto hwnd:DWORD,lpszInfo:DWORD,lphNotify:DWORD,dwTimeout:DWORD
porcMain proc uses ebx edi esi hwnd:DWORD,uMsg:DWORD,wParam:DWORD,lParam:DWORD
	LOCAL @str[258]:BYTE
	LOCAL @systime:SYSTEMTIME
	LOCAL @stStartupinfo:STARTUPINFO
	LOCAL @stProcInfo:PROCESS_INFORMATION
	LOCAL @rect:RECT
	LOCAL @point:POINT
	
	LOCAL @hMenu:HMENU
	LOCAL @mi:MENUITEMINFO
	LOCAL @subtool:HMENU
	LOCAL @subfile:HMENU
	
	LOCAL @tme:TRACKMOUSEEVENT
	
	.if hIpfindDlg
		invoke IsDialogMessage,hIpfindDlg,addr uMsg
	.endif
	.if hWindowDlg
		invoke IsDialogMessage,hWindowDlg,addr uMsg
	.endif
	.if hAboutDlg
		invoke IsDialogMessage,hAboutDlg,addr uMsg
	.endif
	mov ebx,taskMsgId
	.if uMsg==WM_TIMER
		.if wParam==1;更新时间和ＣＰＵ频率
			invoke RtlZeroMemory,addr @str,sizeof @str
			invoke RtlZeroMemory,addr @systime,sizeof @systime
			invoke GetLocalTime,addr @systime
			movzx eax,@systime.wSecond
			push eax
			movzx eax,@systime.wMinute
			push eax
			movzx eax,@systime.wHour
			push eax
			movzx eax,@systime.wDay
			push eax
			movzx eax,@systime.wMonth
			push eax
			movzx eax,@systime.wYear
			push eax
			lea eax,szTimeformat
			push eax
			lea eax,@str
			push eax
			call wsprintf
			invoke SendDlgItemMessage,hwnd,IDC_SBRSTATUS,SB_SETTEXT,0,addr @str
			invoke flashstatus,hwnd
			invoke	GetTickCount
			push eax
			sub eax,dwTickCount
			pop dwTickCount
			push eax
			
			rdtsc
			push edx
			push eax
			sub eax,dwTSC
			sbb edx,dwTSC+4
			pop dwTSC
			pop dwTSC+4

			mov ecx,1000000
			div ecx			;除以1Mhz=1000000hz
			.if edx >= 500000h		;四舍五入
				inc eax
			.endif
			mov ecx,1000
			mul ecx			;1秒=1000毫秒
			pop ecx			;pop出经过的毫秒数
			div ecx
			invoke	wsprintf,addr @str,offset szCpuSpeed,eax
			invoke SendDlgItemMessage,hwnd,IDC_SBRSTATUS,SB_SETTEXT,3,addr @str
		.elseif wParam==2
			invoke KillTimer,hwnd,2
			invoke Shell_NotifyIcon,NIM_MODIFY,addr hNotify
			and hNotify.uFlags,not NIF_INFO
		.elseif wParam==3
;			invoke RtlZeroMemory,addr @str,sizeof @str
;			movzx eax,wTime
;			invoke wsprintf,addr @str,addr szNotifyProgameFail,addr wStart,eax
;			invoke lstrcpy,addr hNotify.szInfo,addr @str
;			invoke Shell_NotifyIcon,NIM_MODIFY,addr hNotify
;			invoke KillTimer,hwnd,3
		.elseif wParam==4;退出程序时关闭web和数据库
			invoke KillTimer,hwnd,4
			invoke PostMessage,hwnd,WM_COMMAND,IDM_EXIT,NULL
		.endif
	.elseif uMsg==WM_MENUSELECT
		invoke GetDlgItem,hwnd,IDC_SBRSTATUS
		invoke MenuHelp,uMsg,wParam,lParam,lParam,hModuleHandle,eax,addr dwHemuhelp
	.elseif uMsg==WM_NOTIFY
		mov eax,lParam
		assume eax: ptr NMHDR
		.if [eax].code == NM_NCHITTEST
			.if [eax].idFrom==IDC_SBRSTATUS
				invoke GetCursorPos,addr @point
				invoke GetDlgItem,hwnd,IDC_SBRSTATUS
				lea ebx,@rect
				invoke GetWindowRect,eax,ebx
				mov eax,@rect.left
				mov ecx,eax
				
				add eax,0
				add ecx,[dwStatus+0*4]
				.if (@point.x>=eax) && (@point.x<=ecx)
					invoke MessageBox,0,0,0,0
				.endif
				mov eax,@rect.left
				mov ecx,eax
				add eax,[dwStatus+0*4]
				add ecx,[dwStatus+1*4]
				.if (@point.x>=eax) && (@point.x<=ecx)
					invoke MessageBox,0,0,0,MB_YESNO
				.endif
				mov eax,@rect.left
				mov ecx,eax
				add eax,[dwStatus+1*4]
				add ecx,[dwStatus+2*4]
				.if (@point.x>=eax) && (@point.x<=ecx)
					invoke MessageBox,0,0,0,MB_YESNOCANCEL
				.endif
			.endif
		.endif
		assume eax:nothing
	.elseif uMsg==WM_INITDIALOG
		mov wWebRun,0
		mov wDataRun,0
		invoke RegisterWindowMessage,addr taskMsg
		.if eax
			mov taskMsgId,eax
		.endif
		invoke GetCurrentDirectory,MAX_PATH,addr szAppIni
		invoke lstrlen,addr szAppIni
		mov ebx,eax
		mov szAppIni[ebx],'\'
		inc ebx
		mov szAppIni[ebx],'w'
		inc ebx
		mov szAppIni[ebx],'e'
		inc ebx
		mov szAppIni[ebx],'b'
		inc ebx
		mov szAppIni[ebx],'t'
		inc ebx
		mov szAppIni[ebx],'o'
		inc ebx
		mov szAppIni[ebx],'o'
		inc ebx
		mov szAppIni[ebx],'l'
		inc ebx
		mov szAppIni[ebx],'s'
		inc ebx
		mov szAppIni[ebx],'.'
		inc ebx
		mov szAppIni[ebx],'i'
		inc ebx
		mov szAppIni[ebx],'n'
		inc ebx
		mov szAppIni[ebx],'i'
		invoke Restore,hwnd
		invoke RtlZeroMemory,addr hNotify,sizeof hNotify
		mov hNotify.cbSize,sizeof hNotify
		push hwnd
		pop hNotify.hwnd
		mov hNotify.uFlags,NIF_ICON or NIF_TIP or NIF_MESSAGE
		invoke lstrcpy,addr hNotify.szTip,addr szApp
		mov hNotify.dwInfoFlags,1
		mov hNotify.uTimeoutOrVersion,300
		invoke lstrcpy,addr hNotify.szInfoTitle,addr szApp
		mov hNotify.uCallbackMessage,WM_SHELLNOTIFY
		invoke LoadIcon,hModuleHandle,stop
		mov hNotify.hIcon,eax
		invoke SendMessage,hwnd,WM_SETICON,ICON_BIG,eax
		mov hNotify.uID,IDI_NOTIFY
		invoke Shell_NotifyIcon,NIM_ADD,addr hNotify
		invoke SendDlgItemMessage,hwnd,IDC_SBRSTATUS,SB_SETPARTS,4,offset dwStatus
		invoke GetTickCount
		mov dwTickCount,eax
		rdtsc
		mov dwTSC,eax
		mov dwTSC+4,edx
		invoke SetTimer,hwnd,1,1000,NULL;状态时间
		invoke GetWindowRect,hwnd,addr mainRect
		sub mainRect.right,130
		invoke ResizeWindow,hwnd,addr mainRect,FALSE
		invoke PostMessage,hwnd,WM_COMMAND,200h,NULL;//打开运行
		invoke showTrymsg,hwnd,offset szNotifyStart,addr hNotify,0
	.elseif uMsg==WM_SIZE
		invoke SendDlgItemMessage,hwnd,IDC_SBRSTATUS,WM_SIZE,wParam,lParam
	.elseif uMsg==WM_SHELLNOTIFY
		.if wParam==IDI_NOTIFY
			.if lParam==WM_MOUSEFIRST
				invoke showTrymsg,hwnd,offset szNotifyStart,addr hNotify,3000
			.elseif lParam==WM_MOUSELEAVE
				invoke KillTimer,hwnd,2
				and hNotify.uFlags,not NIF_INFO
			.elseif lParam==NIN_BALLOONUSERCLICK
				invoke PostMessage,hwnd,WM_SHELLNOTIFY,wParam,WM_LBUTTONUP
			.elseif lParam==WM_LBUTTONUP
				invoke IsIconic,hwnd
				.if eax
					invoke ShowWindow,hwnd,SW_MINIMIZE
					invoke ShowWindow,hwnd,SW_RESTORE
				.endif				
				invoke SetForegroundWindow,hwnd
				invoke KillTimer,hwnd,2
			.elseif lParam==WM_RBUTTONUP
				invoke GetCursorPos,addr @point
				invoke CreatePopupMenu
				mov @hMenu,eax
				invoke GetMenu,hwnd
				mov ebx,eax
				invoke RtlZeroMemory,addr @mi,sizeof @mi
				mov @mi.cbSize,sizeof @mi
				mov @mi.fMask,MIIM_ID or MIIM_DATA or MIIM_STRING or MIIM_CHECKMARKS or MIIM_STATE or MIIM_SUBMENU
				mov @mi.cch,MAX_PATH
				lea eax,@str
				mov @mi.dwTypeData,eax				
				invoke GetMenuItemInfo,ebx,IDM_FILE,FALSE,addr @mi
				invoke CreatePopupMenu
				mov @subfile,eax
				mov @mi.hSubMenu,eax
				invoke InsertMenuItem,@hMenu,0,FALSE,addr @mi
				mov @mi.cch,MAX_PATH
				invoke GetMenuItemInfo,ebx,IDM_TOOLS,FALSE,addr @mi
				invoke CreatePopupMenu
				mov @subtool,eax
				mov @mi.hSubMenu,eax
				invoke InsertMenuItem,@hMenu,1,FALSE,addr @mi
				invoke AppendMenu,@hMenu,MF_SEPARATOR,NULL,NULL
				mov @mi.cch,MAX_PATH
				invoke GetMenuItemInfo,ebx,IDM_WEB,FALSE,addr @mi
				invoke InsertMenuItem,@hMenu,3,FALSE,addr @mi
				mov @mi.cch,MAX_PATH
				invoke GetMenuItemInfo,ebx,IDM_DATA,FALSE,addr @mi
				invoke InsertMenuItem,@hMenu,4,FALSE,addr @mi
				invoke AppendMenu,@hMenu,MF_SEPARATOR,NULL,NULL
				mov @mi.cch,MAX_PATH
				invoke GetMenuItemInfo,ebx,IDM_EXIT,FALSE,addr @mi
				add  @mi.fState,MFS_DEFAULT
				invoke InsertMenuItem,@hMenu,6,FALSE,addr @mi
				
				mov @mi.cch,MAX_PATH
				invoke GetMenuItemInfo,ebx,IDM_READ,FALSE,addr @mi
				invoke InsertMenuItem,@subfile,0,FALSE,addr @mi
				mov @mi.cch,MAX_PATH
				invoke GetMenuItemInfo,ebx,IDM_SAVE,FALSE,addr @mi
				invoke InsertMenuItem,@subfile,1,FALSE,addr @mi
				mov @mi.cch,MAX_PATH
				invoke GetMenuItemInfo,ebx,IDM_IPFIND,FALSE,addr @mi
				invoke InsertMenuItem,@subtool,1,FALSE,addr @mi
				mov @mi.cch,MAX_PATH
				invoke GetMenuItemInfo,ebx,IDM_WINDOW,FALSE,addr @mi
				invoke InsertMenuItem,@subtool,1,FALSE,addr @mi
				mov @mi.cch,MAX_PATH
				invoke GetMenuItemInfo,ebx,IDM_CLOSESCREEN,FALSE,addr @mi
				invoke InsertMenuItem,@subtool,1,FALSE,addr @mi
				invoke SetForegroundWindow,hwnd
				invoke TrackPopupMenu,@hMenu,TPM_LEFTALIGN,@point.x,@point.y,NULL,hwnd,NULL
				invoke DestroyMenu,@subtool
				invoke DestroyMenu,@subfile
				invoke DestroyMenu,@hMenu
			.endif
		.endif
	.elseif uMsg==WM_LBUTTONDOWN
		invoke PostMessage,hwnd,WM_NCLBUTTONDOWN,HTCAPTION,lParam
	.elseif uMsg==WM_COMMAND
		xor eax,eax
		mov eax,wParam
		and eax,0ffffh
		.if eax==IDM_WEB
			invoke flashstatus,hwnd
			invoke GetMenu,hwnd
			invoke GetMenuState,eax,IDM_WEB,MF_BYCOMMAND
			.if eax==MF_CHECKED
				invoke SendDlgItemMessage,hwnd,IDC_CBOWEBCLOSETYPE,CB_GETCURSEL,NULL,NULL
				.if eax!=CB_ERR
					mov ebx,eax
					invoke GetDlgItemText,hwnd,IDC_EDTWEBCLOSEARG,addr @str,sizeof @str
					invoke CLOSEPROC,addr stProcInfo,ebx,addr @str
				.else
					invoke CLOSEPROC,addr stProcInfo,0,NULL
				.endif
				mov wWebRun,0
				.if lParam==IDM_EXIT
					invoke PostMessage,hwnd,WM_COMMAND,IDM_EXIT,0
				.endif
			.else
				invoke RtlZeroMemory,addr @stProcInfo,sizeof @stProcInfo
				invoke GetStartupInfo,addr @stStartupinfo
				invoke GetDlgItemText,hwnd,IDC_EDTWEB,addr @str,sizeof @str
				invoke CREATEPROC,addr @str,NULL,addr @stStartupinfo,addr stProcInfo
				mov wWebRun,1
		
			.endif
		.elseif eax==IDM_DATA
			invoke flashstatus,hwnd
			invoke GetMenu,hwnd
			invoke GetMenuState,eax,IDM_DATA,MF_BYCOMMAND
			.if eax==MF_CHECKED
				invoke SendDlgItemMessage,hwnd,IDC_CBODATACLOSETYPE,CB_GETCURSEL,NULL,NULL
				.if eax!=CB_ERR
					mov ebx,eax
					invoke GetDlgItemText,hwnd,IDC_EDTDATACLOSEARG,addr @str,sizeof @str
					invoke CLOSEPROC,addr stProcInfo[1*sizeof PROCESS_INFORMATION],ebx,addr @str
				.else
					invoke CLOSEPROC,addr stProcInfo[1*sizeof PROCESS_INFORMATION],0,NULL
				.endif
				mov wDataRun,0
				.if lParam==IDM_EXIT
					invoke PostMessage,hwnd,WM_COMMAND,IDM_EXIT,0
				.endif
			.else
				invoke RtlZeroMemory,addr @stProcInfo,sizeof @stProcInfo
				invoke GetStartupInfo,addr @stStartupinfo
				invoke GetDlgItemText,hwnd,IDC_EDTDATA,addr @str,sizeof @str
				invoke CREATEPROC,addr @str,NULL,addr @stStartupinfo,addr stProcInfo[1*sizeof PROCESS_INFORMATION]
				mov wDataRun,1
			.endif
		.elseif eax==IDC_RUN
			lea eax,@rect
			push eax
			invoke GetDlgItem,hwnd,IDC_RUN
			push eax
			call GetWindowRect
			invoke GetMenu,hwnd
			invoke GetSubMenu,eax,1
			invoke GetSubMenu,eax,0
			invoke TrackPopupMenu,eax,TPM_LEFTALIGN or TPM_TOPALIGN,@rect.right,@rect.top,NULL,hwnd,NULL
		.elseif eax==200h;运行
			invoke SendDlgItemMessage,hwnd,IDC_CHKPRUN,BM_GETCHECK,0,0
			.if eax
				invoke RtlZeroMemory,addr @stProcInfo,sizeof @stProcInfo
				invoke GetStartupInfo,addr @stStartupinfo
				invoke GetDlgItemText,hwnd,IDC_EDTPRERUN,addr @str,sizeof @str
				invoke CREATEPROC,addr @str,NULL,addr @stStartupinfo,addr @stProcInfo
				invoke WaitForSingleObject,@stProcInfo.hProcess,INFINITE
				invoke CloseHandle,@stProcInfo.hThread
				invoke CloseHandle,@stProcInfo.hProcess
			.endif
			invoke SendDlgItemMessage,hwnd,IDC_CHKAUTOWEB,BM_GETCHECK,0,0
			.if eax
				invoke PostMessage,hwnd,WM_COMMAND,IDM_WEB,NULL
			.endif
			invoke SendDlgItemMessage,hwnd,IDC_CHKAUTODATA,BM_GETCHECK,0,0
			.if eax
				invoke PostMessage,hwnd,WM_COMMAND,IDM_DATA,NULL
			.endif
			invoke PostMessage,hwnd,WM_CLOSE,wParam,lParam
		.elseif eax==IDM_ABOUT
			.if hAboutDlg==0
				invoke CreateDialogParam,hModuleHandle,IDD_DLGABOUT,hwnd,about,NULL
				mov hAboutDlg,eax
			.else
				invoke ShowWindow,hAboutDlg,SW_SHOW
				invoke SetForegroundWindow,hAboutDlg
			.endif
		.elseif eax==IDM_ABOUTWINDOW
			invoke LoadIcon,hModuleHandle,app
			invoke ShellAbout,hwnd,offset szApp,offset szApp,eax
		.elseif eax==IDM_CLOSESCREEN
			invoke PostMessage,hwnd,WM_SYSCOMMAND,SC_MONITORPOWER,2
		.elseif eax==IDM_IPFIND
			.if hIpfindDlg==0
				invoke CreateDialogParam,hModuleHandle,IDD_DLGIPFIND,hwnd,ipfind,NULL
				mov hIpfindDlg,eax
			.else
				invoke ShowWindow,hIpfindDlg,SW_SHOW
				invoke SetForegroundWindow,hIpfindDlg
			.endif
		.elseif eax==IDM_VIEW
			invoke ResizeWindow,hwnd,addr mainRect,FALSE
		.elseif eax==IDC_BTNMORE
			invoke PostMessage,hwnd,WM_COMMAND,IDM_VIEW,lParam
		.elseif eax==IDM_SAVE
			invoke Save,hwnd
		.elseif eax==IDM_READ
			invoke Restore,hwnd
		.elseif eax==IDM_WINDOW
			.if hWindowDlg==0
				invoke CreateDialogParam,hModuleHandle,IDD_DLGWINDOW,hwnd,window,NULL
				mov hWindowDlg,eax
			.else
				invoke ShowWindow,hWindowDlg,SW_SHOW
				invoke SetForegroundWindow,hWindowDlg
			.endif
		.elseif eax==IDC_CBOWEBCLOSETYPE
			mov eax,wParam
			shr eax,16
			.if eax==CBN_SELENDOK
				invoke SendDlgItemMessage,hwnd,IDC_CBOWEBCLOSETYPE,CB_GETCURSEL,NULL,NULL
				.if eax==0
					invoke SendDlgItemMessage,hwnd,IDC_EDTWEBCLOSEARG,WM_ENABLE,FALSE,0
				.else
					invoke SendDlgItemMessage,hwnd,IDC_EDTWEBCLOSEARG,WM_ENABLE,TRUE,0
				.endif
			.endif
		.elseif eax==IDC_CBODATACLOSETYPE
			mov eax,wParam
			shr eax,16
			.if eax==CBN_SELENDOK
				invoke SendDlgItemMessage,hwnd,IDC_CBODATACLOSETYPE,CB_GETCURSEL,NULL,NULL
				.if eax==0
					invoke SendDlgItemMessage,hwnd,IDC_EDTDATACLOSEARG,WM_ENABLE,FALSE,0
				.else
					invoke SendDlgItemMessage,hwnd,IDC_EDTDATACLOSEARG,WM_ENABLE,TRUE,0
				.endif
			.endif
		.elseif eax==IDM_EXIT
			invoke PostMessage,hwnd,WM_CLOSE,NULL,NULL
			invoke showTrymsg,hwnd,offset szNotifyExit,addr hNotify,0
			invoke flashstatus,hwnd
			invoke GetMenu,hwnd
			mov ebx,eax
			invoke GetMenuState,ebx,IDM_WEB,MF_BYCOMMAND
			.if eax == MF_CHECKED
				invoke PostMessage,hwnd,WM_COMMAND,IDM_WEB,IDM_EXIT
				ret
			.endif
			invoke GetMenuState,ebx,IDM_DATA,MF_BYCOMMAND
			.if eax == MF_CHECKED
				invoke PostMessage,hwnd,WM_COMMAND,IDM_DATA,IDM_EXIT
				ret
			.endif
			invoke KillTimer,hwnd,1
			invoke KillTimer,hwnd,2
			invoke IsWindow,hIpfindDlg
			.if eax
				invoke DestroyWindow,hIpfindDlg
				mov hIpfindDlg,0
			.endif
			
			invoke IsWindow,hWindowDlg
			.if eax
				invoke PostMessage,hWindowDlg,WM_COMMAND,IDM_EXIT,NULL
				invoke SetTimer,hwnd,4,200,NULL
				ret
			.endif
			invoke IsWindow,hAboutDlg
			.if eax
				invoke DestroyWindow,hAboutDlg
				mov hIpfindDlg,0
			.endif
			invoke EndDialog,hwnd,NULL
			invoke Shell_NotifyIcon,NIM_DELETE,addr hNotify
		.endif
	.elseif uMsg==WM_CLOSE
		invoke ShowWindow,hwnd,SW_MINIMIZE
		invoke ShowWindow,hwnd,SW_HIDE
		invoke KillTimer,hwnd,2
		invoke showTrymsg,hwnd,offset szNotifyAleryRun,addr hNotify,2000
	.elseif uMsg==ebx
		invoke Shell_NotifyIcon,NIM_ADD,addr hNotify
	.else
		mov eax,FALSE
		ret
	.endif
	mov eax,TRUE
	ret
porcMain endp
showTrymsg proc hwnd:DWORD,lpszInfo:DWORD,lphNotify:DWORD,dwTimeout:DWORD
	mov ebx,lphNotify
	;使用定时器2
	
	assume ebx:ptr mNOTIFYICONDATA
	or [ebx].uFlags,NIF_INFO
	invoke lstrcpy,addr [ebx].szInfo,lpszInfo
	.if dwTimeout
		invoke KillTimer,hwnd,2
		invoke SetTimer,hwnd,2,dwTimeout,NULL
	.else
		invoke KillTimer,hwnd,2
		invoke Shell_NotifyIcon,NIM_MODIFY,ebx
		and [ebx].uFlags,not NIF_INFO
	.endif	
	assume ebx:nothing
	ret
showTrymsg endp
flashstatus proc uses ebx esi edi hwnd:DWORD
	LOCAL @str[MAX_PATH]:BYTE
	LOCAL @hMenu:DWORD
	LOCAL @ExitCode:DWORD
	
	invoke GetMenu,hwnd
	mov @hMenu,eax
	
	;IDC_EDTPRERUN
	invoke RtlZeroMemory,addr @str,sizeof @str
	invoke GetDlgItemText,hwnd,IDC_EDTPRERUN,addr @str,sizeof @str
	invoke lstrlen,addr @str
	mov ebx,eax
	invoke GetDlgItem,hwnd,IDC_CHKPRUN
	.if ebx
		invoke EnableWindow,eax,TRUE
	.else
		invoke EnableWindow,eax,FALSE
	.endif
	;IDC_EDTWEB
	invoke RtlZeroMemory,addr @str,sizeof @str
	invoke GetDlgItemText,hwnd,IDC_EDTWEB,addr @str,sizeof @str
	invoke lstrlen,addr @str
	mov ebx,eax
	invoke GetDlgItem,hwnd,IDC_CHKAUTOWEB
	.if ebx
		invoke EnableWindow,eax,TRUE
		invoke EnableMenuItem,@hMenu,IDM_WEB,MF_BYCOMMAND or MF_ENABLED
	.else
		invoke EnableWindow,eax,FALSE
		invoke EnableMenuItem,@hMenu,IDM_WEB,MF_BYCOMMAND or MF_GRAYED
	.endif
	lea ebx,stProcInfo
	assume ebx:ptr PROCESS_INFORMATION
	invoke GetExitCodeProcess,[ebx].hProcess,addr @ExitCode
	.if eax
		.if @ExitCode==STILL_ACTIVE
			invoke CheckMenuItem,@hMenu,IDM_WEB,MF_BYCOMMAND or MF_CHECKED
			invoke SendDlgItemMessage,hwnd,IDC_SBRSTATUS,SB_SETTEXT,1,addr szRun
		.else
			invoke CheckMenuItem,@hMenu,IDM_WEB,MF_BYCOMMAND or MF_UNCHECKED
			invoke SendDlgItemMessage,hwnd,IDC_SBRSTATUS,SB_SETTEXT,1,addr szStop
		.endif
	.endif
	;IDC_EDTDATA
	invoke RtlZeroMemory,addr @str,sizeof @str
	invoke GetDlgItemText,hwnd,IDC_EDTDATA,addr @str,sizeof @str
	invoke lstrlen,addr @str
	mov ebx,eax
	invoke GetDlgItem,hwnd,IDC_CHKAUTODATA
	.if ebx
		invoke EnableWindow,eax,TRUE
		invoke EnableMenuItem,@hMenu,IDM_DATA,MF_BYCOMMAND or MF_ENABLED
	.else
		invoke EnableWindow,eax,FALSE
		invoke EnableMenuItem,@hMenu,IDM_DATA,MF_BYCOMMAND or MF_GRAYED
	.endif
	lea ebx,stProcInfo[1*sizeof PROCESS_INFORMATION]
	assume ebx:ptr PROCESS_INFORMATION
	invoke GetExitCodeProcess,[ebx].hProcess,addr @ExitCode
	.if eax
		.if @ExitCode==STILL_ACTIVE
			invoke CheckMenuItem,@hMenu,IDM_DATA,MF_BYCOMMAND or MF_CHECKED
			invoke SendDlgItemMessage,hwnd,IDC_SBRSTATUS,SB_SETTEXT,2,addr szRun
		.else
			invoke CheckMenuItem,@hMenu,IDM_DATA,MF_BYCOMMAND or MF_UNCHECKED
			invoke SendDlgItemMessage,hwnd,IDC_SBRSTATUS,SB_SETTEXT,2,addr szStop
		.endif
	.endif
	.if wWebRun || wDataRun
		mov ebx,iconRun
	.else
		mov ebx,iconStop
	.endif
	.if hNotify.hIcon!=ebx
		mov hNotify.hIcon,ebx
		invoke Shell_NotifyIcon,NIM_MODIFY,addr hNotify
		invoke PostMessage,hwnd,WM_SETICON,ICON_BIG,ebx
	.endif
	invoke GetMenuState,@hMenu,IDM_WEB,MF_BYCOMMAND
	.if eax==MF_UNCHECKED && wWebRun
		invoke PostMessage,hwnd,WM_COMMAND,IDM_WEB,0
		mov wWebRun,0
		invoke RtlZeroMemory,addr @str,sizeof @str
		invoke wsprintf,addr @str,offset szNotifyProgameFail,offset szWeb
		invoke showTrymsg,hwnd,addr @str,addr hNotify,100
	.endif
	invoke GetMenuState,@hMenu,IDM_DATA,MF_BYCOMMAND
	.if eax==MF_UNCHECKED && wDataRun
		invoke PostMessage,hwnd,WM_COMMAND,IDM_DATA,0
		mov wDataRun,0
		invoke RtlZeroMemory,addr @str,sizeof @str
		invoke wsprintf,addr @str,offset szNotifyProgameFail,offset szData
		invoke showTrymsg,hwnd,addr @str,addr hNotify,100
	.endif
	ret
flashstatus endp
ExpandEnv proc uses ebx esi edi lpPath:DWORD,nSize:DWORD
	local szPath[MAX_PATH]:byte
	
	invoke RtlZeroMemory,addr szPath,sizeof szPath
	invoke ExpandEnvironmentStrings,lpPath,addr szPath,sizeof szPath
	invoke RtlZeroMemory,lpPath,sizeof lpPath
	invoke lstrcpy,lpPath,addr szPath
	ret
ExpandEnv endp
CREATEPROC PROC lpszApp,lpszAppArgv,lpstStartup,lpstProcInfo
	local szProcNameBuff[MAX_PATH]:byte

	invoke RtlZeroMemory,addr szProcNameBuff,sizeof szProcNameBuff
	invoke lstrlen,lpszApp
	.if eax
		invoke ExpandEnv,lpszApp,sizeof lpszApp
		invoke lstrcat,addr szProcNameBuff,lpszApp
	.endif
	invoke lstrlen,lpszAppArgv
	.if eax
		invoke ExpandEnv,lpszAppArgv,sizeof lpszAppArgv
		invoke lstrlen,addr szProcNameBuff
		.if eax
			mov szProcNameBuff[eax],020h
			inc eax
			mov szProcNameBuff[eax],0h
		.endif
		invoke lstrcat,addr szProcNameBuff,lpszAppArgv
	.endif
	invoke CreateProcess,NULL,addr szProcNameBuff,NULL,NULL,TRUE,CREATE_NO_WINDOW,NULL,NULL,lpstStartup,lpstProcInfo
	ret
CREATEPROC ENDP
CLOSEPROC PROC uses ebx esi edi lpstProcInfo,closemethod:DWORD,lpszCloseargv:DWORD
	local @szArgv[50]:BYTE
	local szNotice[50]:BYTE
	local @hEvent:DWORD
	mov ebx,lpstProcInfo
	assume ebx:ptr PROCESS_INFORMATION
	.if closemethod==1
		invoke wsprintf,addr @szArgv,lpszCloseargv,[ebx].dwProcessId
		invoke OpenEvent,EVENT_MODIFY_STATE,FALSE,addr @szArgv
		mov @hEvent,eax
		.if eax
			invoke SetEvent,@hEvent
			invoke WaitForSingleObject,[ebx].hProcess,2000
			invoke CloseHandle,@hEvent
		.else
			invoke wsprintf,addr szNotice,addr stCloseFail,lpszCloseargv
			invoke MessageBox,NULL,addr szNotice,addr szApp,MB_OK or MB_ICONWARNING
			ret
		.endif

	.elseif closemethod==0
		invoke TerminateProcess,[ebx].hProcess,0
	.endif
	ret
CLOSEPROC ENDP
InitComBoBox proc uses ebx esi edi hwnd:DWORD,lpdata:DWORD,nSize:DWORD
	local szComBxValue[30]:BYTE
	invoke SendMessage,hwnd,CB_GETCOUNT,NULL,NULL
	.if eax
		ret
	.endif
	invoke RtlZeroMemory,addr szComBxValue,sizeof szComBxValue
	mov ecx,nSize
	mov esi,lpdata
	lea eax,szComBxValue
	mov edi,eax
	mov ebx,eax
	@@:
	mov al,BYTE ptr [esi]
	inc esi
	cmp al,'|'
	jne _InitComBoBox_cmp
		invoke SendMessage,hwnd,CB_ADDSTRING,NULL,addr szComBxValue
		mov edi,ebx
	jmp @B
	_InitComBoBox_cmp:
	mov BYTE ptr [edi],al
	inc edi
	cmp al,0
	loopnz @B
	invoke SendMessage,hwnd,CB_ADDSTRING,NULL,addr szComBxValue
	ret
InitComBoBox endp
Save proc uses ebx edi esi hwnd:DWORD
	LOCAL @szString[MAX_PATH]:BYTE
	invoke RtlZeroMemory,addr @szString,sizeof @szString
	invoke GetDlgItemText,hwnd,IDC_EDTPRERUN,addr @szString,sizeof @szString
	invoke WritePrivateProfileString,addr szIniRun,addr szIniCmd,addr @szString,addr szAppIni
	invoke RtlZeroMemory,addr @szString,sizeof @szString
	invoke SendDlgItemMessage,hwnd,IDC_CHKPRUN,BM_GETCHECK,0,0
	.if eax
		mov @szString[0],'1'
	.else
		mov @szString[0],'0'
	.endif
	invoke WritePrivateProfileString,addr szIniRun,addr szIniAutorun,addr @szString,addr szAppIni
	
	invoke RtlZeroMemory,addr @szString,sizeof @szString
	invoke GetDlgItemText,hwnd,IDC_EDTWEB,addr @szString,sizeof @szString
	invoke WritePrivateProfileString,addr szIniWeb,addr szIniCmd,addr @szString,addr szAppIni
	invoke RtlZeroMemory,addr @szString,sizeof @szString
	invoke SendDlgItemMessage,hwnd,IDC_CHKAUTOWEB,BM_GETCHECK,0,0
	.if eax
		mov @szString[0],'1'
	.else
		mov @szString[0],'0'
	.endif
	invoke WritePrivateProfileString,addr szIniWeb,addr szIniAutorun,addr @szString,addr szAppIni
	
	invoke RtlZeroMemory,addr @szString,sizeof @szString
	invoke GetDlgItemText,hwnd,IDC_EDTDATA,addr @szString,sizeof @szString
	invoke WritePrivateProfileString,addr szIniData,addr szIniCmd,addr @szString,addr szAppIni
	invoke RtlZeroMemory,addr @szString,sizeof @szString
	invoke SendDlgItemMessage,hwnd,IDC_CHKAUTODATA,BM_GETCHECK,0,0
	.if eax
		mov @szString[0],'1'
	.else
		mov @szString[0],'0'
	.endif
	invoke WritePrivateProfileString,addr szIniData,addr szIniAutorun,addr @szString,addr szAppIni	
	
	invoke RtlZeroMemory,addr @szString,sizeof @szString
	invoke SendDlgItemMessage,hwnd,IDC_CBOWEBCLOSETYPE,CB_GETCURSEL,0,0
	.if eax!=CB_ERR
		add eax,48
		mov @szString[0],al
		invoke WritePrivateProfileString,addr szIniWeb,addr szIniMethod,addr @szString,addr szAppIni
	.endif
	invoke RtlZeroMemory,addr @szString,sizeof @szString
	invoke GetDlgItemText,hwnd,IDC_EDTWEBCLOSEARG,addr @szString,sizeof @szString
	invoke WritePrivateProfileString,addr szIniWeb,addr szIniCloseArgv,addr @szString,addr szAppIni
	invoke RtlZeroMemory,addr @szString,sizeof @szString
	invoke SendDlgItemMessage,hwnd,IDC_CBODATACLOSETYPE,CB_GETCURSEL,0,0
	.if eax!=CB_ERR
		add eax,48
		mov @szString[0],al
		invoke WritePrivateProfileString,addr szIniData,addr szIniMethod,addr @szString,addr szAppIni
	.endif
	invoke RtlZeroMemory,addr @szString,sizeof @szString
	invoke GetDlgItemText,hwnd,IDC_EDTDATACLOSEARG,addr @szString,sizeof @szString
	invoke WritePrivateProfileString,addr szIniData,addr szIniCloseArgv,addr @szString,addr szAppIni
	ret
Save endp
Restore	proc uses ebx edi esi hwnd:DWORD
	LOCAL @szString[MAX_PATH]:BYTE
	invoke GetDlgItem,hwnd,IDC_CBOWEBCLOSETYPE
	invoke InitComBoBox,eax,addr szComboCloses,sizeof szComboCloses
	invoke GetDlgItem,hwnd,IDC_CBODATACLOSETYPE
	invoke InitComBoBox,eax,addr szComboCloses,sizeof szComboCloses
	invoke RtlZeroMemory,addr @szString,sizeof @szString
	invoke GetPrivateProfileString,addr szIniRun,addr szIniCmd,NULL,addr @szString,MAX_PATH,addr szAppIni
	invoke SendDlgItemMessage,hwnd,IDC_EDTPRERUN,WM_SETTEXT,MAX_PATH,addr @szString
	invoke RtlZeroMemory,addr @szString,sizeof @szString
	invoke GetPrivateProfileString,addr szIniRun,addr szIniAutorun,NULL,addr @szString,MAX_PATH,addr szAppIni
	cmp BYTE ptr @szString,'1'
	.if ZERO?
		invoke SendDlgItemMessage,hwnd,IDC_CHKPRUN,BM_SETCHECK,BST_CHECKED,0
	.else
		invoke SendDlgItemMessage,hwnd,IDC_CHKPRUN,BM_SETCHECK,BST_UNCHECKED,0
	.endif
	invoke RtlZeroMemory,addr @szString,sizeof @szString
	invoke GetPrivateProfileString,addr szIniWeb,addr szIniCmd,NULL,addr @szString,MAX_PATH,addr szAppIni
	invoke SendDlgItemMessage,hwnd,IDC_EDTWEB,WM_SETTEXT,MAX_PATH,addr @szString
	invoke RtlZeroMemory,addr @szString,sizeof @szString
	invoke GetPrivateProfileString,addr szIniWeb,addr szIniAutorun,NULL,addr @szString,MAX_PATH,addr szAppIni
	cmp BYTE ptr @szString,'1'
	.if ZERO?
		invoke SendDlgItemMessage,hwnd,IDC_CHKAUTOWEB,BM_SETCHECK,BST_CHECKED,0
	.else
		invoke SendDlgItemMessage,hwnd,IDC_CHKAUTOWEB,BM_SETCHECK,BST_UNCHECKED,0
	.endif
	invoke RtlZeroMemory,addr @szString,sizeof @szString
	invoke GetPrivateProfileString,addr szIniData,addr szIniCmd,NULL,addr @szString,MAX_PATH,addr szAppIni
	invoke SendDlgItemMessage,hwnd,IDC_EDTDATA,WM_SETTEXT,MAX_PATH,addr @szString
	invoke RtlZeroMemory,addr @szString,sizeof @szString
	invoke GetPrivateProfileString,addr szIniData,addr szIniAutorun,NULL,addr @szString,MAX_PATH,addr szAppIni
	cmp BYTE ptr @szString,'1'
	.if ZERO?
		invoke SendDlgItemMessage,hwnd,IDC_CHKAUTODATA,BM_SETCHECK,BST_CHECKED,0
	.else
		invoke SendDlgItemMessage,hwnd,IDC_CHKAUTODATA,BM_SETCHECK,BST_UNCHECKED,0
	.endif
	invoke RtlZeroMemory,addr @szString,sizeof @szString
	invoke GetPrivateProfileString,addr szIniWeb,addr szIniCloseArgv,NULL,addr @szString,MAX_PATH,addr szAppIni
	invoke SendDlgItemMessage,hwnd,IDC_EDTWEBCLOSEARG,WM_SETTEXT,MAX_PATH,addr @szString
	invoke RtlZeroMemory,addr @szString,sizeof @szString
	invoke GetPrivateProfileString,addr szIniData,addr szIniCloseArgv,NULL,addr @szString,MAX_PATH,addr szAppIni
	invoke SendDlgItemMessage,hwnd,IDC_EDTDATACLOSEARG,WM_SETTEXT,MAX_PATH,addr @szString
	
	
	
	invoke RtlZeroMemory,addr @szString,sizeof @szString
	invoke GetPrivateProfileString,addr szIniWeb,addr szIniMethod,NULL,addr @szString,MAX_PATH,addr szAppIni
	mov al,BYTE ptr @szString
	sub eax,48
	invoke SendDlgItemMessage,hwnd,IDC_CBOWEBCLOSETYPE,CB_SETCURSEL,eax,NULL
	xor eax,eax
	mov eax,CBN_SELENDOK
	shl eax,16
	add eax,IDC_CBOWEBCLOSETYPE
	invoke SendMessage,hwnd,WM_COMMAND,eax,NULL
	invoke RtlZeroMemory,addr @szString,sizeof @szString
	invoke GetPrivateProfileString,addr szIniData,addr szIniMethod,NULL,addr @szString,MAX_PATH,addr szAppIni
	mov al,BYTE ptr @szString
	sub eax,48
	invoke SendDlgItemMessage,hwnd,IDC_CBODATACLOSETYPE,CB_SETCURSEL,eax,NULL
	xor eax,eax
	mov eax,CBN_SELENDOK
	shl eax,16
	add eax,IDC_CBODATACLOSETYPE
	invoke SendMessage,hwnd,WM_COMMAND,eax,NULL
	ret
Restore endp
