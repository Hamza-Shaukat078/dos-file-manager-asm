## 📁 DOS File System Manager — x86 Assembly

A feature-rich command-line file and folder management program for DOS, 
written entirely in x86 Assembly (MASM, `.model small`). Built as a 
unified shell that combines a file manager, a simple script interpreter, 
and an interactive display customization menu.

### Features

**File Manager**
- Navigate directories (`cd`, `dir`)
- Create, remove, rename directories (`mkdir`, `rmdir`, `rename`)
- Create, view, edit, copy, move, and delete files
- Command-line prompt with input parsing (command + up to 2 parameters)

**Script Interpreter**
- Enter multi-line script mode and execute batched commands
- Supports `echo`, conditional statements (`if/else`), and loop constructs
- Condition evaluation with `=`, `<`, `>`, `<=`, `>=` operators

**Display Menu**
- Change screen background and text colors (16-color support via BIOS INT 10h)
- Customize cursor shape: normal, thick, half-height, block, underline, or invisible
- Live color preview before applying

### Technical Details
- Architecture: x86 Real Mode, `.model small`
- Assembled with: MASM (Microsoft Macro Assembler)
- DOS API: INT 21h (file I/O, directory ops, string I/O) + INT 10h (BIOS video)
- Runs on: DOS / DOSBox / any x86 real-mode environment

### How to Assemble & Run
```bash
masm file_system.asm;
link file_system.obj;
file_system.exe        # Run in DOS or DOSBox
```

### Commands
| Command | Description |
|---|---|
| `help` | Show all commands |
| `cd [dir]` | Change directory |
| `mkdir <name>` | Create directory |
| `rmdir <name>` | Remove directory |
| `rename <old> <new>` | Rename file or directory |
| `dir` | List directory contents |
| `create <file>` | Create a new file |
| `view <file>` | View file contents |
| `edit <file>` | Edit file contents |
| `copy <src> <dest>` | Copy a file |
| `move <src> <dest>` | Move/rename a file |
| `delete <file>` | Delete a file |
| `script` | Enter script mode |
| `display` | Return to display menu |
| `exit` | Exit file manager |
