# WebTools

WebTools 是一款使用 MASM（Microsoft Macro Assembler）汇编语言开发的 Windows 桌面工具应用程序。

## 项目简介

WebTools 提供了一系列实用的网络工具和窗口管理功能，核心模块包括 IP 地址查询、窗口控制等实用功能。该程序采用纯汇编语言开发，体积小巧、运行高效。

## 主要功能

- **IP 查询** - 查找和显示本地网络 IP 地址信息
- **窗口管理** - 提供窗口相关的控制和管理功能
- **系统工具** - 集成多种实用的辅助工具

## 技术特点

- 使用 MASM 汇编语言开发
- Win32 API 调用
- 原生 Windows 界面
- 资源文件（.rc）管理 UI 和字符串资源
- 对话框（.dlg）模板定义界面布局

## 项目结构

```
├── main.asm          # 主程序入口和核心逻辑
├── window.asm        # 窗口管理功能模块
├── ipfind.asm        # IP 地址查询模块
├── about.asm         # 关于对话框
├── misc.asm          # 辅助函数集
├── webtools.Asm      # 主程序集文件
├── webtools.Inc      # 头文件和常量定义
├── webtools.Rc       # 资源脚本
├── Res/              # 资源文件夹（图标、光标等）
└── *.dlg             # 对话框模板文件
```

## 开发环境

- MASM32 开发工具包
- Windows SDK
- 资源编译器 (RC.exe)

## 编译说明

1. 确保已安装 MASM32 开发环境
2. 使用 `ml /c /coff webtools.asm` 编译汇编源文件
3. 使用 `rc webtools.rc` 编译资源文件
4. 使用链接器链接生成可执行文件

## 运行要求

- Windows XP 及以上操作系统
- 不需要额外的运行时库

## 许可证

本项目仅供学习和研究使用。

---

*一个使用纯汇编语言开发的 Windows 实用工具集*