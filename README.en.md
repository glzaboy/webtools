# WebTools

WebTools is a Windows desktop utility application developed using MASM (Microsoft Macro Assembler) assembly language.

## Project Overview

WebTools provides a suite of practical network tools and window management features, with core modules including IP address lookup and window control. The program is developed entirely in assembly language, resulting in a compact size and high runtime efficiency.

## Main Features

- **IP Lookup** - Retrieve and display local network IP address information  
- **Window Management** - Offer controls and management functions for windows  
- **System Utilities** - Integrate various auxiliary tools for enhanced usability

## Technical Features

- Developed using MASM assembly language  
- Utilizes Win32 API calls  
- Native Windows user interface  
- Uses resource files (.rc) to manage UI and string resources  
- Defines interface layouts via dialog templates (.dlg)

## Project Structure

```
├── main.asm          # Main program entry and core logic
├── window.asm        # Window management module
├── ipfind.asm        # IP address lookup module
├── about.asm         # About dialog
├── misc.asm          # Collection of auxiliary functions
├── webtools.Asm      # Main assembly source file
├── webtools.Inc      # Header files and constant definitions
├── webtools.Rc       # Resource script
├── Res/              # Resource folder (icons, cursors, etc.)
└── *.dlg             # Dialog template files
```

## Development Environment

- MASM32 development toolkit  
- Windows SDK  
- Resource compiler (RC.exe)

## Compilation Instructions

1. Ensure the MASM32 development environment is installed  
2. Compile the assembly source files using: `ml /c /coff webtools.asm`  
3. Compile the resource file using: `rc webtools.rc`  
4. Link the object files to generate the executable

## System Requirements

- Windows XP or later  
- No additional runtime libraries required

## License

This project is intended solely for learning and research purposes.

---

*A Windows utility suite developed entirely in pure assembly language*