; Unified File & Folder Management Program + Main Menu System + Script Interpreter
.model small
.stack 100h

.data
    ; File Manager Data
    prompt db '> $'
    buffer db 128 dup(0)
    command db 32 dup(0)
    param1 db 64 dup(0)
    param2 db 64 dup(0)

    welcome_msg db 'Unified File & Folder Manager', 13, 10
                db 'Type "help" for commands or "display" to show main menu', 13, 10, '$'
    help_msg db 'Commands:', 13, 10
             db 'cd [dir] - Change directory', 13, 10
             db 'mkdir <name> - Create directory', 13, 10
             db 'rmdir <name> - Remove directory', 13, 10
             db 'rename <old> <new> - Rename file/dir', 13, 10
             db 'dir - List contents', 13, 10
             db 'create <file> - Create new file', 13, 10
             db 'view <file> - View file contents', 13, 10
             db 'edit <file> - Modify file contents', 13, 10
             db 'copy <src> <dest> - Copy file', 13, 10
             db 'move <src> <dest> - Move/rename file', 13, 10
             db 'delete <file> - Delete file', 13, 10
             db 'script - Enter script mode', 13, 10
             db 'exit - Return to main menu', 13, 10
             db 'display - Show display menu', 13, 10, '$'
    error_msg db 'Error: $'
    invalid_cmd db 'Invalid command', 13, 10, '$'
    missing_param db 'Missing parameter', 13, 10, '$'
    success_msg db 'Operation successful', 13, 10, '$'
    file_not_found db 'File not found', 13, 10, '$'
    edit_prompt db 'Enter new content (Ctrl+Z to finish):', 13, 10, '$'
    newline db 13, 10, '$'
    failure_msg db 'Operation failed', 13, 10, '$'

    ; Script Interpreter Data
    script_prompt      db 'Script mode (empty line to execute):', 0Dh, 0Ah, '$'
    ; script_errorMsg    db 'Script error', 0Dh, 0Ah, '$'
    script_errorMsg    db '$'
    script_outputMsg   db 'Script output:', 0Dh, 0Ah, '$'
    script_inputBuffer db 2000 dup('$')    ; Large buffer to store all commands
    script_currentPos  dw offset script_inputBuffer ; Track current position in buffer
    script_executeFlag db 1                ; Flag to determine if commands should be executed
    script_condition   db 0               ; Stores result of condition evaluation
    script_loopCounter db 0               ; Counter for loop iterations
    script_loopStart   dw 0               ; Pointer to start of loop body
    script_loopEnd     dw 0               ; Pointer to end of loop body
    script_pauseMsg    db 0Dh, 0Ah, 'Press any key to continue...', '$'

    DOS_GET_INPUT equ 0Ah
    DOS_PRINT_STRING equ 09h
    DOS_TERMINATE equ 4Ch
    DOS_CHANGE_DIR equ 3Bh
    DOS_CREATE_DIR equ 39h
    DOS_REMOVE_DIR equ 3Ah
    DOS_RENAME equ 56h
    DOS_GET_CURRENT_DIR equ 47h
    DOS_FIND_FIRST equ 4Eh
    DOS_FIND_NEXT equ 4Fh
    DOS_CREATE_FILE equ 3Ch
    DOS_OPEN_FILE equ 3Dh
    DOS_CLOSE_FILE equ 3Eh
    DOS_READ_FILE equ 3Fh
    DOS_WRITE_FILE equ 40h
    DOS_DELETE_FILE equ 41h
    ATTR_DIRECTORY equ 10h
    dta db 43 dup(0)
    all_files db '*.*', 0

    ; Main Menu Data
    main_menu   DB 'Display Menu:',13,10
                DB '1. Change screen colors',13,10
                DB '2. Change cursor shape',13,10
                DB '3. Switch to file manager',13,10
                DB '4. Exit',13,10,10
                DB 'Enter choice (1-4): $'

    color_prompt DB 'Color options:',13,10
            DB '1. Custom colors (choose bg and text)',13,10
            DB '2. Return to main menu',13,10,10
            DB 'Enter choice (1-5): $'

    bg_color_prompt DB 'Choose background color (0-7):',13,10
               DB '0=Black, 1=Blue, 2=Green, 3=Cyan',13,10
               DB '4=Red, 5=Magenta, 6=Brown, 7=Light Gray',13,10
               DB 'Enter choice: $'
               
    text_color_prompt DB 'Choose text color (0-15):',13,10
                    DB '0=Black, 1=Blue, 2=Green, 3=Cyan',13,10
                    DB '4=Red, 5=Magenta, 6=Brown, 7=Light Gray',13,10
                    DB '8=Dark Gray, 9=Light Blue, A=Light Green',13,10
                    DB 'B=Light Cyan, C=Light Red, D=Light Magenta',13,10
                    DB 'E=Yellow, F=White',13,10
                    DB 'Enter choice: $'
                    
    color_test_msg db 'This is how your text will look with these colors. Press any key to continue...$'
    
    invalid_color_msg DB 'Invalid color choice! Using defaults.',13,10,'$'

    cursor_menu  DB 'Cursor options:',13,10
                DB '1. Normal cursor',13,10
                DB '2. Thick cursor',13,10
                DB '3. Half-height cursor',13,10
                DB '4. Invisible cursor',13,10
                DB '5. Block cursor',13,10
                DB '6. Underline cursor',13,10
                DB '7. Return to main menu',13,10,10
                DB 'Enter choice (1-7): $'

    

.code
MAIN PROC
    mov ax, @data
    mov ds, ax
    mov es, ax

    ; Set DTA address
    mov ah, 1Ah
    lea dx, dta
    int 21h

    ; Start directly into file manager
    call run_file_manager

main_loop:
    ; Clear screen
    MOV AH, 06h
    MOV AL, 00h
    MOV BH, 07h
    MOV CX, 0000h
    MOV DX, 184Fh
    INT 10h

    ; Position cursor at top
    MOV AH, 02h
    MOV BH, 00h
    MOV DH, 0
    MOV DL, 0
    INT 10h

    ; Display main menu
    MOV AH, 9
    MOV DX, OFFSET main_menu
    INT 21h

    ; Get user input
    MOV AH, 1
    INT 21h

    CMP AL, '1'
    JE color_menu
    CMP AL, '2'
    JE cursor_menu_start
    CMP AL, '3'
    JE start_file_manager
    CMP AL, '4'
    JE exit_program

    JMP main_loop

color_menu:
    CALL show_color_menu
    JMP main_loop

cursor_menu_start:
    CALL show_cursor_menu
    JMP main_loop

start_file_manager:
    call run_file_manager
    jmp main_loop

exit_program:
    ; Restore normal cursor before exiting
    MOV CH, 6
    MOV CL, 7
    MOV AH, 1
    INT 10h

    ; Return to DOS
    MOV AH, 4Ch
    INT 21h
MAIN ENDP

run_file_manager proc
    ; Display welcome message
    mov ah, DOS_PRINT_STRING
    lea dx, welcome_msg
    int 21h

command_loop:
    ; Display prompt
    mov ah, DOS_PRINT_STRING
    lea dx, prompt
    int 21h

    ; Get user input
    mov ah, DOS_GET_INPUT
    mov dx, offset buffer
    mov byte ptr [buffer], 127 ; Set max length
    int 21h

    ; Parse input
    call parse_input

    ; Check if command is 'display' to go back to main menu
    cmp byte ptr [command], 'd'
    jne not_display
    cmp byte ptr [command+1], 'i'
    jne not_display
    cmp byte ptr [command+2], 's'
    jne not_display
    cmp byte ptr [command+3], 'p'
    jne not_display
    cmp byte ptr [command+4], 'l'
    jne not_display
    cmp byte ptr [command+5], 'a'
    jne not_display
    cmp byte ptr [command+6], 'y'
    je return_to_main

not_display:
    ; Process command
    call process_command

    ; Continue loop unless exit command
    cmp byte ptr [command], 'e'
    jne command_loop

return_to_main:
    ret
run_file_manager endp

parse_input proc
    ; Clear previous values
    mov cx, 32
    lea di, command
    xor al, al
    rep stosb
    mov cx, 64
    lea di, param1
    rep stosb
    lea di, param2
    rep stosb
    ; Start parsing
    lea si, buffer + 2 ; Skip length bytes
    lea di, command
    ; Skip leading spaces
skip_spaces1:
    lodsb
    cmp al, ' '
    je skip_spaces1
    cmp al, 13 ; Carriage return
    je parse_done
    dec si
    ; Get command
get_command:
    lodsb
    cmp al, ' '
    je get_param1
    cmp al, 13
    je parse_done
    stosb
    jmp get_command
get_param1:
    lea di, param1
skip_spaces2:
    lodsb
    cmp al, ' '
    je skip_spaces2
    cmp al, 13
    je parse_done
    dec si
get_param1_loop:
    lodsb
    cmp al, ' '
    je get_param2
    cmp al, 13
    je parse_done
    stosb
    jmp get_param1_loop
get_param2:
    lea di, param2
skip_spaces3:
    lodsb
    cmp al, ' '
    je skip_spaces3
    cmp al, 13
    je parse_done
    dec si
get_param2_loop:
    lodsb
    cmp al, 13
    je parse_done
    stosb
    jmp get_param2_loop
parse_done:
    ret
parse_input endp

process_command proc
    ; Check for 'help' command
    cmp byte ptr [command], 'h'
    jne not_help
    cmp byte ptr [command+1], 'e'
    jne not_help
    cmp byte ptr [command+2], 'l'
    jne not_help
    cmp byte ptr [command+3], 'p'
    jne not_help
    call show_help
    ret
not_help:
    ; Check for 'cd' command
    cmp byte ptr [command], 'c'
    jne not_cd
    cmp byte ptr [command+1], 'd'
    jne not_cd
    call change_dir
    ret
not_cd:
    ; Check for 'mkdir' command
    cmp byte ptr [command], 'm'
    jne not_mkdir
    cmp byte ptr [command+1], 'k'
    jne not_mkdir
    cmp byte ptr [command+2], 'd'
    jne not_mkdir
    cmp byte ptr [command+3], 'i'
    jne not_mkdir
    cmp byte ptr [command+4], 'r'
    jne not_mkdir
    call make_dir
    ret
not_mkdir:
    ; Check for 'rmdir' command
    cmp byte ptr [command], 'r'
    jne not_rmdir
    cmp byte ptr [command+1], 'm'
    jne not_rmdir
    cmp byte ptr [command+2], 'd'
    jne not_rmdir
    cmp byte ptr [command+3], 'i'
    jne not_rmdir
    cmp byte ptr [command+4], 'r'
    jne not_rmdir
    call remove_dir
    ret
not_rmdir:
    ; Check for 'rename' command
    cmp byte ptr [command], 'r'
    jne not_rename
    cmp byte ptr [command+1], 'e'
    jne not_rename
    cmp byte ptr [command+2], 'n'
    jne not_rename
    cmp byte ptr [command+3], 'a'
    jne not_rename
    cmp byte ptr [command+4], 'm'
    jne not_rename
    cmp byte ptr [command+5], 'e'
    jne not_rename
    call rename_file
    ret
not_rename:
    ; Check for 'dir' command
    cmp byte ptr [command], 'd'
    jne not_dir
    cmp byte ptr [command+1], 'i'
    jne not_dir
    cmp byte ptr [command+2], 'r'
    jne not_dir
    call list_dir
    ret
not_dir:
    ; Check for 'create' command
    cmp byte ptr [command], 'c'
    jne not_create
    cmp byte ptr [command+1], 'r'
    jne not_create
    cmp byte ptr [command+2], 'e'
    jne not_create
    cmp byte ptr [command+3], 'a'
    jne not_create
    cmp byte ptr [command+4], 't'
    jne not_create
    cmp byte ptr [command+5], 'e'
    jne not_create
    call create_file
    ret
not_create:
    ; Check for 'view' command
    cmp byte ptr [command], 'v'
    jne not_view
    cmp byte ptr [command+1], 'i'
    jne not_view
    cmp byte ptr [command+2], 'e'
    jne not_view
    cmp byte ptr [command+3], 'w'
    jne not_view
    call view_file
    ret
not_view:
    ; Check for 'edit' command
    cmp byte ptr [command], 'e'
    jne not_edit
    cmp byte ptr [command+1], 'd'
    jne not_edit
    cmp byte ptr [command+2], 'i'
    jne not_edit
    cmp byte ptr [command+3], 't'
    jne not_edit
    call modify_file
    ret
not_edit:
    ; Check for 'copy' command
    cmp byte ptr [command], 'c'
    jne not_copy
    cmp byte ptr [command+1], 'o'
    jne not_copy
    cmp byte ptr [command+2], 'p'
    jne not_copy
    cmp byte ptr [command+3], 'y'
    jne not_copy
    call copy_file
    ret
not_copy:
    ; Check for 'move' command
    cmp byte ptr [command], 'm'
    jne not_move
    cmp byte ptr [command+1], 'o'
    jne not_move
    cmp byte ptr [command+2], 'v'
    jne not_move
    cmp byte ptr [command+3], 'e'
    jne not_move
    call move_file
    ret
not_move:
    ; Check for 'delete' command
    cmp byte ptr [command], 'd'
    jne not_delete
    cmp byte ptr [command+1], 'e'
    jne not_delete
    cmp byte ptr [command+2], 'l'
    jne not_delete
    cmp byte ptr [command+3], 'e'
    jne not_delete
    cmp byte ptr [command+4], 't'
    jne not_delete
    cmp byte ptr [command+5], 'e'
    jne not_delete
    call delete_file
    ret
not_delete:
    ; Check for 'exit' command
    cmp byte ptr [command], 'e'
    jne not_exit
    cmp byte ptr [command+1], 'x'
    jne not_exit
    cmp byte ptr [command+2], 'i'
    jne not_exit
    cmp byte ptr [command+3], 't'
    jne not_exit
    ; Exit handled by run_file_manager
    ret
not_exit:
    ; Check for 'script' command
    cmp byte ptr [command], 's'
    jne not_script
    cmp byte ptr [command+1], 'c'
    jne not_script
    cmp byte ptr [command+2], 'r'
    jne not_script
    cmp byte ptr [command+3], 'i'
    jne not_script
    cmp byte ptr [command+4], 'p'
    jne not_script
    cmp byte ptr [command+5], 't'
    jne not_script
    call script_mode
    ret
not_script:
    ; Unknown command
    mov ah, DOS_PRINT_STRING
    lea dx, invalid_cmd
    int 21h
    ret
process_command endp

show_help proc
    mov ah, DOS_PRINT_STRING
    lea dx, help_msg
    int 21h
    ret
show_help endp

change_dir proc
    ; Check if parameter is empty
    cmp byte ptr [param1], 0
    jne has_param
    ; No parameter - show current directory
    mov ah, DOS_GET_CURRENT_DIR
    mov dl, 0 ; Default drive
    lea si, buffer
    int 21h
    ; Display current directory
    mov ah, DOS_PRINT_STRING
    lea dx, buffer
    int 21h
    ; New line
    mov dl, 13
    mov ah, 2
    int 21h
    mov dl, 10
    int 21h
    ret
has_param:
    ; Change to specified directory
    mov ah, DOS_CHANGE_DIR
    lea dx, param1
    int 21h
    jnc cd_success
    ; Error
    call show_error
    ret
cd_success:
    mov ah, DOS_PRINT_STRING
    lea dx, success_msg
    int 21h
    ret
change_dir endp

make_dir proc
    ; Check if parameter is empty
    cmp byte ptr [param1], 0
    jne mkdir_has_param
    ; Missing parameter
    mov ah, DOS_PRINT_STRING
    lea dx, missing_param
    int 21h
    ret
mkdir_has_param:
    ; Create directory
    mov ah, DOS_CREATE_DIR
    lea dx, param1
    int 21h
    jnc mkdir_success
    ; Error
    call show_error
    ret
mkdir_success:
    mov ah, DOS_PRINT_STRING
    lea dx, success_msg
    int 21h
    ret
make_dir endp

remove_dir proc
    ; Check if parameter is empty
    cmp byte ptr [param1], 0
    jne rmdir_has_param
    ; Missing parameter
    mov ah, DOS_PRINT_STRING
    lea dx, missing_param
    int 21h
    ret
rmdir_has_param:
    ; Remove directory
    mov ah, DOS_REMOVE_DIR
    lea dx, param1
    int 21h
    jnc rmdir_success
    ; Error
    call show_error
    ret
rmdir_success:
    mov ah, DOS_PRINT_STRING
    lea dx, success_msg
    int 21h
    ret
remove_dir endp

rename_file proc
    ; Check if parameters are empty
    cmp byte ptr [param1], 0
    je rename_missing_param
    cmp byte ptr [param2], 0
    jne rename_has_params
rename_missing_param:
    ; Missing parameter
    mov ah, DOS_PRINT_STRING
    lea dx, missing_param
    int 21h
    ret
rename_has_params:
    ; Try to rename as file first
    mov ah, DOS_RENAME
    lea dx, param1
    lea di, param2
    int 21h
    jc rename_as_dir
    ; Success renaming file
    mov ah, DOS_PRINT_STRING
    lea dx, success_msg
    int 21h
    ret
rename_as_dir:
    ; If it fails, try as directory
    mov ah, DOS_RENAME
    lea dx, param1
    lea di, param2
    int 21h
    jnc rename_success
    ; Error
    call show_error
    ret
rename_success:
    mov ah, DOS_PRINT_STRING
    lea dx, success_msg
    int 21h
    ret
rename_file endp

list_dir proc
    ; Set DTA address
    mov ah, 1Ah
    lea dx, dta
    int 21h

    ; Find first file (*.*)
    mov ah, 4Eh
    xor cx, cx          ; Normal files
    lea dx, all_files
    int 21h
    jc list_dir_error

    ; Display first file
    call display_dta

list_next:
    ; Find next file
    mov ah, 4Fh
    int 21h
    jc list_dir_done

    ; Display file
    call display_dta
    jmp list_next

list_dir_done:
    ret

list_dir_error:
    call show_error
    ret
list_dir endp

display_dta proc
    push ax
    push si
    push di

    ; Copy filename from DTA to buffer
    lea si, [dta + 1Eh]
    lea di, buffer
    mov cx, 13        ; Max length of filename including extension
copy_loop:
    lodsb
    cmp al, ' '
    je done_copy
    stosb
    loop copy_loop
done_copy:
    mov byte ptr [di], '$'  ; Null-terminate string

    ; Check if it's a directory
    test byte ptr [dta + 15h], 10h
    jnz is_directory

    ; Regular file - display filename
    mov ah, 09h
    lea dx, buffer
    int 21h
    jmp done_display

is_directory:
    ; Directory - display name + backslash
    mov ah, 09h
    lea dx, buffer
    int 21h
    mov ah, 02h
    mov dl, '\'
    int 21h

done_display:
    ; New line
    mov ah, 02h
    mov dl, 13
    int 21h
    mov dl, 10
    int 21h

    pop di
    pop si
    pop ax
    ret
display_dta endp

create_file proc
    ; Check if parameter is empty
    cmp byte ptr [param1], 0
    jne create_has_param
    ; Missing parameter
    mov ah, DOS_PRINT_STRING
    lea dx, missing_param
    int 21h
    ret
create_has_param:
    ; Create file
    mov ah, DOS_CREATE_FILE
    mov cx, 0 ; Normal file
    lea dx, param1
    int 21h
    jc create_error
    ; Close file
    mov bx, ax
    mov ah, DOS_CLOSE_FILE
    int 21h
    mov ah, DOS_PRINT_STRING
    lea dx, success_msg
    int 21h
    ret
create_error:
    call show_error
    ret
create_file endp

view_file proc
    ; Check if parameter is empty
    cmp byte ptr [param1], 0
    jne view_has_param
    ; Missing parameter
    mov ah, DOS_PRINT_STRING
    lea dx, missing_param
    int 21h
    ret
view_has_param:
    ; Open file
    mov ah, DOS_OPEN_FILE
    mov al, 0 ; Read-only
    lea dx, param1
    int 21h
    jc view_error
    mov bx, ax ; File handle
    ; New line before content
    mov ah, DOS_PRINT_STRING
    lea dx, newline
    int 21h
read_loop:
    ; Read file contents
    mov ah, DOS_READ_FILE
    mov cx, 127 ; Bytes to read
    lea dx, buffer
    int 21h
    jc view_error
    ; Check if we read anything
    or ax, ax
    jz view_done
    ; Null-terminate the buffer
    mov si, offset buffer
    add si, ax
    mov byte ptr [si], '$'
    ; Display buffer
    mov ah, DOS_PRINT_STRING
    lea dx, buffer
    int 21h
    jmp read_loop
view_done:
    ; Close file
    mov ah, DOS_CLOSE_FILE
    int 21h
    ; New line after content
    mov ah, DOS_PRINT_STRING
    lea dx, newline
    int 21h
    ret
view_error:
    mov ah, DOS_PRINT_STRING
    lea dx, file_not_found
    int 21h
    ret
view_file endp

modify_file proc
    ; Check if parameter is empty
    cmp byte ptr [param1], 0
    jne modify_has_param
    ; Missing parameter
    mov ah, DOS_PRINT_STRING
    lea dx, missing_param
    int 21h
    ret
modify_has_param:
    ; Open file for writing
    mov ah, DOS_OPEN_FILE
    mov al, 1 ; Write-only
    lea dx, param1
    int 21h
    jc modify_error
    mov bx, ax ; File handle
    ; Prompt for new content
    mov ah, DOS_PRINT_STRING
    lea dx, edit_prompt
    int 21h
    ; Read input until Ctrl+Z (1Ah)
    mov si, offset buffer
input_loop:
    mov ah, 01h
    int 21h
    cmp al, 1Ah ; Ctrl+Z
    je input_done
    mov [si], al
    inc si
    jmp input_loop
input_done:
    ; Write to file
    mov ah, DOS_WRITE_FILE
    mov cx, si
    sub cx, offset buffer ; Calculate length
    lea dx, buffer
    int 21h
    jc modify_error
    ; Close file
    mov ah, DOS_CLOSE_FILE
    int 21h
    mov ah, DOS_PRINT_STRING
    lea dx, success_msg
    int 21h
    ret
modify_error:
    mov ah, DOS_PRINT_STRING
    lea dx, failure_msg
    int 21h
    ret
modify_file endp

move_file proc
    ; Check if parameters are empty
    cmp byte ptr [param1], 0
    je move_missing_param
    cmp byte ptr [param2], 0
    jne move_has_params
move_missing_param:
    ; Missing parameter
    mov ah, DOS_PRINT_STRING
    lea dx, missing_param
    int 21h
    ret
move_has_params:
    ; Move/rename file
    mov ah, DOS_RENAME
    lea dx, param1
    lea di, param2
    int 21h
    jc move_error
    mov ah, DOS_PRINT_STRING
    lea dx, success_msg
    int 21h
    ret
move_error:
    call show_error
    ret
move_file endp

copy_file proc
    ; Check if parameters are empty
    cmp byte ptr [param1], 0
    je copy_missing_param
    cmp byte ptr [param2], 0
    jne copy_has_params
copy_missing_param:
    ; Missing parameter
    mov ah, DOS_PRINT_STRING
    lea dx, missing_param
    int 21h
    ret
copy_has_params:
    ; Open source file
    mov ah, DOS_OPEN_FILE
    mov al, 0 ; Read-only
    lea dx, param1
    int 21h
    jc copy_error
    mov bx, ax ; Source file handle
    ; Create destination file
    mov ah, DOS_CREATE_FILE
    mov cx, 0 ; Normal file
    lea dx, param2
    int 21h
    jc copy_error_close
    mov di, ax ; Destination file handle
copy_loop:
    ; Read from source
    mov ah, DOS_READ_FILE
    mov cx, 512 ; Buffer size
    lea dx, buffer
    int 21h
    jc copy_error_close_all
    ; Check if we read anything
    or ax, ax
    jz copy_done
    ; Write to destination
    mov ah, DOS_WRITE_FILE
    mov bx, di ; Destination handle
    mov cx, ax ; Bytes read
    lea dx, buffer
    int 21h
    jc copy_error_close_all
    ; Restore source handle
    mov bx, ax
    jmp copy_loop
copy_done:
    ; Close files
    mov ah, DOS_CLOSE_FILE
    mov bx, di
    int 21h
    mov ah, DOS_CLOSE_FILE
    ; bx already has source handle
    int 21h
    mov ah, DOS_PRINT_STRING
    lea dx, success_msg
    int 21h
    ret
copy_error_close_all:
    mov ah, DOS_CLOSE_FILE
    mov bx, di
    int 21h
copy_error_close:
    mov ah, DOS_CLOSE_FILE
    ; bx has source handle
    int 21h
copy_error:
    call show_error
    ret
copy_file endp

delete_file proc
    ; Check if parameter is empty
    cmp byte ptr [param1], 0
    jne delete_has_param
    ; Missing parameter
    mov ah, DOS_PRINT_STRING
    lea dx, missing_param
    int 21h
    ret
delete_has_param:
    ; Delete file
    mov ah, DOS_DELETE_FILE
    lea dx, param1
    int 21h
    jc delete_error
    mov ah, DOS_PRINT_STRING
    lea dx, success_msg
    int 21h
    ret
delete_error:
    call show_error
    ret
delete_file endp

show_error proc
    push ax
    push dx
    mov ah, 09h
    mov dx, offset error_msg
    int 21h
    mov ah, 59h
    xor bx, bx
    int 21h
    mov ah, 02h
    mov dl, '0'
    add dl, al
    cmp al, 10
    jb @print
    mov dl, '?'
@print:
    int 21h
    mov dl, 13
    int 21h
    mov dl, 10
    int 21h
    pop dx
    pop ax
    ret
show_error endp

; === SCRIPT MODE PROCEDURES ===

script_mode proc
    ; Initialize script buffer
    mov script_currentPos, offset script_inputBuffer
    mov byte ptr [script_inputBuffer], '$' ; Clear first byte
    
    ; Display script prompt
    mov ah, DOS_PRINT_STRING
    lea dx, script_prompt
    int 21h
    
    ; Initialize buffer position
    mov script_currentPos, offset script_inputBuffer

script_command_loop:
    ; Read a line of input
    mov di, script_currentPos
    mov cx, 0           ; Character counter

script_read_char:
    mov ah, 01h         ; Read character from STDIN
    int 21h
    
    cmp al, 0Dh         ; Check for Enter key (end of line)
    je script_end_of_line
    
    mov [di], al        ; Store character in buffer
    inc di
    inc cx
    jmp script_read_char

script_end_of_line:
    ; Store newline characters
    mov word ptr [di], 0A0Dh
    add di, 2
    mov byte ptr [di], '$'  ; Null-terminate
    
    ; Update current position
    mov script_currentPos, di
    
    ; Check if empty line (execute commands)
    cmp cx, 0
    je script_execute_commands
    
    jmp script_command_loop    ; Get next command

script_execute_commands:
    ; Display output header
    mov ah, DOS_PRINT_STRING
    lea dx, script_outputMsg
    int 21h

    ; Process all stored commands
    mov si, offset script_inputBuffer
    mov script_executeFlag, 1  ; Reset execute flag at start of execution

script_process_loop:
    ; Check for end of buffer
    cmp byte ptr [si], '$'
    je script_exit_mode
    
    ; Check if line is empty (just newline)
    cmp word ptr [si], 0A0Dh
    je script_next_line
    
    ; Check if this is an if statement
    call script_is_if_command
    jc script_handle_if_command
    
    ; Check if this is a for loop
    call script_is_for_command
    jc script_handle_for_command
    
    ; Check if this is an endfor statement
    call script_is_endfor_command
    jc script_handle_endfor_command
    
    ; Check if this is a pause command
    call script_is_pause_command
    jc script_handle_pause_command
    
    ; Only process commands if executeFlag is set
    cmp script_executeFlag, 0
    je script_skip_to_next_line
    
    ; Check if this is an echo command
    call script_is_echo_command
    jc script_handle_echo_command
    
    ; If we get here, it's an invalid command
    jmp script_invalid_stored_command

script_handle_if_command:
    ; Skip past "if"
    add si, 2
    call script_skip_whitespace
    
    ; Evaluate the condition
    call script_evaluate_condition
    mov al, script_condition    ; First move condition to AL
    mov script_executeFlag, al  ; Then move AL to executeFlag
    jmp script_skip_to_next_line

script_handle_for_command:
    ; Skip past "for"
    add si, 3
    call script_skip_whitespace
    
    ; Parse loop counter
    call script_parse_number
    mov script_loopCounter, al
    
    ; Skip whitespace
    call script_skip_whitespace
    
    ; Check for "times"
    call script_is_times_keyword
    jnc script_invalid_stored_command
    
    ; Mark start of loop body
    mov script_loopStart, si
    
    ; Find end of loop (matching "endfor")
    call script_find_matching_endfor
    jnc script_invalid_stored_command
    
    ; Execute the loop
    call script_execute_loop
    jmp script_skip_to_next_line

script_handle_endfor_command:
    ; Just skip this line (handled in execute_loop)
    jmp script_skip_to_next_line

script_handle_pause_command:
    ; Only pause if executeFlag is set
    cmp script_executeFlag, 0
    je script_skip_to_next_line
    
    ; Display pause message
    mov ah, DOS_PRINT_STRING
    lea dx, script_pauseMsg
    int 21h
    
    ; Wait for any key
    mov ah, 01h
    int 21h
    
    ; Move to next line
    jmp script_next_line

script_handle_echo_command:
    ; Skip past "echo"
    add si, 4
    call script_skip_whitespace
    
    ; Print the rest of the line
    mov di, si
script_find_end_echo:
    cmp byte ptr [di], 0Dh
    je script_print_echo_line
    inc di
    jmp script_find_end_echo

script_print_echo_line:
    mov byte ptr [di], '$'  ; Temporarily terminate
    mov ah, DOS_PRINT_STRING
    mov dx, si
    int 21h
    
    ; Print newline
    mov ah, DOS_PRINT_STRING
    lea dx, newline
    int 21h
    
    ; Restore the 0Dh
    mov byte ptr [di], 0Dh
    mov si, di
    jmp script_next_line

script_invalid_stored_command:
    ; Display error message
    mov ah, DOS_PRINT_STRING
    lea dx, script_errorMsg
    int 21h
    
script_skip_to_next_line:
    ; Find end of line to continue
    mov di, si
script_find_end_error:
    cmp byte ptr [di], 0Dh
    je script_next_line
    inc di
    jmp script_find_end_error

script_next_line:
    ; Move to next line
    add si, 2           ; Skip past 0Dh 0Ah
    jmp script_process_loop

script_exit_mode:
    ret
script_mode endp

; Helper function to check if current command is "pause" (case-insensitive)
; Returns CF=1 if it is a pause command
script_is_pause_command proc
    push si
    push ax
    
    ; Check 'p'
    mov al, [si]
    or al, 20h
    cmp al, 'p'
    jne script_not_pause_cmd
    
    ; Check 'a'
    mov al, [si+1]
    or al, 20h
    cmp al, 'a'
    jne script_not_pause_cmd
    
    ; Check 'u'
    mov al, [si+2]
    or al, 20h
    cmp al, 'u'
    jne script_not_pause_cmd
    
    ; Check 's'
    mov al, [si+3]
    or al, 20h
    cmp al, 's'
    jne script_not_pause_cmd
    
    ; Check 'e'
    mov al, [si+4]
    or al, 20h
    cmp al, 'e'
    jne script_not_pause_cmd
    
    ; Check if next character is whitespace or end
    mov al, [si+5]
    cmp al, ' '
    je script_is_pause_cmd
    cmp al, 0Dh
    je script_is_pause_cmd
    
script_not_pause_cmd:
    clc
    jmp script_pause_check_done
    
script_is_pause_cmd:
    stc
    
script_pause_check_done:
    pop ax
    pop si
    ret
script_is_pause_command endp

; Helper function to check if current command is "if" (case-insensitive)
; Returns CF=1 if it is an if command
script_is_if_command proc
    push si
    push ax
    
    mov al, [si]
    or al, 20h          ; Convert to lowercase
    cmp al, 'i'
    jne script_not_if_cmd
    
    mov al, [si+1]
    or al, 20h
    cmp al, 'f'
    jne script_not_if_cmd
    
    ; Check if next character is whitespace or end
    mov al, [si+2]
    cmp al, ' '
    je script_is_if_cmd
    cmp al, 0Dh
    je script_is_if_cmd
    
script_not_if_cmd:
    clc
    jmp script_if_check_done
    
script_is_if_cmd:
    stc
    
script_if_check_done:
    pop ax
    pop si
    ret
script_is_if_command endp

; Helper function to check if current command is "for" (case-insensitive)
; Returns CF=1 if it is a for command
script_is_for_command proc
    push si
    push ax
    
    mov al, [si]
    or al, 20h          ; Convert to lowercase
    cmp al, 'f'
    jne script_not_for_cmd
    
    mov al, [si+1]
    or al, 20h
    cmp al, 'o'
    jne script_not_for_cmd
    
    mov al, [si+2]
    or al, 20h
    cmp al, 'r'
    jne script_not_for_cmd
    
    ; Check if next character is whitespace or end
    mov al, [si+3]
    cmp al, ' '
    je script_is_for_cmd
    cmp al, 0Dh
    je script_is_for_cmd
    
script_not_for_cmd:
    clc
    jmp script_for_check_done
    
script_is_for_cmd:
    stc
    
script_for_check_done:
    pop ax
    pop si
    ret
script_is_for_command endp

; Helper function to check if current command is "endfor" (case-insensitive)
; Returns CF=1 if it is an endfor command
script_is_endfor_command proc
    push si
    push ax
    push cx
    
    mov cx, 6           ; Length of "endfor"
    
    ; Check 'e'
    mov al, [si]
    or al, 20h
    cmp al, 'e'
    jne script_not_endfor_cmd
    
    ; Check 'n'
    mov al, [si+1]
    or al, 20h
    cmp al, 'n'
    jne script_not_endfor_cmd
    
    ; Check 'd'
    mov al, [si+2]
    or al, 20h
    cmp al, 'd'
    jne script_not_endfor_cmd
    
    ; Check 'f'
    mov al, [si+3]
    or al, 20h
    cmp al, 'f'
    jne script_not_endfor_cmd
    
    ; Check 'o'
    mov al, [si+4]
    or al, 20h
    cmp al, 'o'
    jne script_not_endfor_cmd
    
    ; Check 'r'
    mov al, [si+5]
    or al, 20h
    cmp al, 'r'
    jne script_not_endfor_cmd
    
    ; Check if next character is whitespace or end
    mov al, [si+6]
    cmp al, ' '
    je script_is_endfor_cmd
    cmp al, 0Dh
    je script_is_endfor_cmd
    
script_not_endfor_cmd:
    clc
    jmp script_endfor_check_done
    
script_is_endfor_cmd:
    stc
    
script_endfor_check_done:
    pop cx
    pop ax
    pop si
    ret
script_is_endfor_command endp

; Helper function to check if current word is "times"
; Returns CF=1 if it is
script_is_times_keyword proc
    push si
    push ax
    
    ; Check 't'
    mov al, [si]
    or al, 20h
    cmp al, 't'
    jne script_not_times
    
    ; Check 'i'
    mov al, [si+1]
    or al, 20h
    cmp al, 'i'
    jne script_not_times
    
    ; Check 'm'
    mov al, [si+2]
    or al, 20h
    cmp al, 'm'
    jne script_not_times
    
    ; Check 'e'
    mov al, [si+3]
    or al, 20h
    cmp al, 'e'
    jne script_not_times
    
    ; Check 's'
    mov al, [si+4]
    or al, 20h
    cmp al, 's'
    jne script_not_times
    
    ; Skip past "times"
    add si, 5
    stc
    jmp script_times_check_done
    
script_not_times:
    clc
    
script_times_check_done:
    pop ax
    pop si
    ret
script_is_times_keyword endp

; Helper function to find matching endfor
; Returns CF=1 if found, and sets loopEnd
script_find_matching_endfor proc
    push si
    push ax
    push cx
    
    mov cx, 1           ; Nesting level
    
script_find_loop:
    ; Find next line
    call script_find_next_line
    
    ; Check for end of buffer
    cmp byte ptr [si], '$'
    je script_not_found
    
    ; Check if line is empty (just newline)
    cmp word ptr [si], 0A0Dh
    je script_find_loop
    
    ; Check if this is a for command
    call script_is_for_command
    jnc script_check_endfor
    
    ; Found nested for, increase nesting level
    inc cx
    jmp script_find_loop
    
script_check_endfor:
    ; Check if this is an endfor command
    call script_is_endfor_command
    jnc script_find_loop
    
    ; Found endfor, decrease nesting level
    dec cx
    jz script_found_endfor
    
    ; Not the matching endfor yet
    jmp script_find_loop
    
script_found_endfor:
    mov script_loopEnd, si
    stc
    jmp script_find_done
    
script_not_found:
    clc
    
script_find_done:
    pop cx
    pop ax
    pop si
    ret
script_find_matching_endfor endp

; Helper function to execute a for loop
script_execute_loop proc
    push si
    push cx
    
    mov cl, script_loopCounter
    mov ch, 0
    
script_loop_iteration:
    jcxz script_loop_done
    
    ; Save current position
    push si
    
    ; Set SI to start of loop body
    mov si, script_loopStart
    
    ; Process loop body
    call script_process_loop_body
    
    ; Restore position
    pop si
    
    ; Decrement counter and loop
    dec cx
    jmp script_loop_iteration
    
script_loop_done:
    ; Skip past the endfor line to continue processing
    mov si, script_loopEnd
    call script_find_next_line
    
    pop cx
    pop si
    ret
script_execute_loop endp

; Helper function to process loop body until endfor
script_process_loop_body proc
    push ax
    
script_body_loop:
    ; Check if we've reached the endfor
    mov ax, si
    cmp ax, script_loopEnd
    jae script_body_done
    
    ; Check if line is empty
    cmp word ptr [si], 0A0Dh
    je script_body_next_line
    
    ; Process commands normally
    call script_is_if_command
    jc script_body_handle_if
    
    call script_is_echo_command
    jc script_body_handle_echo
    
    call script_is_pause_command
    jc script_body_handle_pause
    
    ; Skip other commands
    jmp script_body_skip_line
    
script_body_handle_if:
    ; Skip past "if"
    add si, 2
    call script_skip_whitespace
    
    ; Evaluate the condition
    call script_evaluate_condition
    mov al, script_condition
    mov script_executeFlag, al
    jmp script_body_next_line
    
script_body_handle_echo:
    ; Only execute if executeFlag is set
    cmp script_executeFlag, 0
    je script_body_skip_line
    
    ; Skip past "echo"
    add si, 4
    call script_skip_whitespace
    
    ; Print the rest of the line
    mov di, si
script_body_find_end_echo:
    cmp byte ptr [di], 0Dh
    je script_body_print_echo
    
    inc di
    jmp script_body_find_end_echo
    
script_body_print_echo:
    mov byte ptr [di], '$'  ; Temporarily terminate
    mov ah, DOS_PRINT_STRING
    mov dx, si
    int 21h
    
    ; Print newline
    mov ah, DOS_PRINT_STRING
    lea dx, newline
    int 21h
    
    ; Restore the 0Dh
    mov byte ptr [di], 0Dh
    mov si, di
    jmp script_body_next_line
    
script_body_handle_pause:
    ; Only execute if executeFlag is set
    cmp script_executeFlag, 0
    je script_body_skip_line
    
    ; Display pause message
    mov ah, DOS_PRINT_STRING
    lea dx, script_pauseMsg
    int 21h
    
    ; Wait for any key
    mov ah, 01h
    int 21h
    
    ; Move to next line
    jmp script_body_next_line
    
script_body_skip_line:
    ; Find end of line
    mov di, si
script_body_find_end:
    cmp byte ptr [di], 0Dh
    je script_body_next_line
    inc di
    jmp script_body_find_end
    
script_body_next_line:
    ; Move to next line
    add si, 2
    jmp script_body_loop
    
script_body_done:
    pop ax
    ret
script_process_loop_body endp

; Helper function to find next line
script_find_next_line proc
    push ax
    
script_find_nl:
    cmp byte ptr [si], 0Dh
    je script_found_nl
    cmp byte ptr [si], '$'
    je script_found_nl
    inc si
    jmp script_find_nl
    
script_found_nl:
    ; Skip past newline
    add si, 2
    
    pop ax
    ret
script_find_next_line endp

; Helper function to check if current command is "echo" (case-insensitive)
; Returns CF=1 if it is an echo command
script_is_echo_command proc
    push si
    push cx
    push ax
    
    mov cx, 4           ; Length of "echo"
    mov si, si
    
script_check_echo_loop:
    mov al, [si]
    or al, 20h          ; Convert to lowercase
    cmp al, 'e'
    je script_echo_next_char1
    cmp al, 'c'
    je script_echo_next_char2
    cmp al, 'h'
    je script_echo_next_char3
    cmp al, 'o'
    je script_echo_next_char4
    jmp script_not_echo_cmd
    
script_echo_next_char1:
    inc si
    mov al, [si]
    or al, 20h
    cmp al, 'c'
    jne script_not_echo_cmd
    
script_echo_next_char2:
    inc si
    mov al, [si]
    or al, 20h
    cmp al, 'h'
    jne script_not_echo_cmd
    
script_echo_next_char3:
    inc si
    mov al, [si]
    or al, 20h
    cmp al, 'o'
    jne script_not_echo_cmd
    
script_echo_next_char4:
    ; Check if next character is space or end
    inc si
    mov al, [si]
    cmp al, ' '
    je script_is_echo_cmd
    cmp al, 0Dh
    je script_is_echo_cmd
    
script_not_echo_cmd:
    clc
    jmp script_echo_check_done
    
script_is_echo_cmd:
    stc
    
script_echo_check_done:
    pop ax
    pop cx
    pop si
    ret
script_is_echo_command endp

; Helper function to evaluate condition (like 1=1)
script_evaluate_condition proc
    push si
    push ax
    push bx
    
    mov script_condition, 0    ; Default to false
    
    ; Parse first number
    call script_parse_number
    mov bl, al          ; Store first number in BL
    
    ; Skip whitespace
    call script_skip_whitespace
    
    ; Check operator
    mov al, [si]
    cmp al, '='
    je script_op_equals
    cmp al, '<'
    je script_op_less
    cmp al, '>'
    je script_op_greater
    jmp script_condition_done  ; Invalid operator
    
script_op_equals:
    inc si
    call script_skip_whitespace
    call script_parse_number
    cmp bl, al
    jne script_condition_done
    mov script_condition, 1
    jmp script_condition_done
    
script_op_less:
    inc si
    ; Check for <=
    cmp byte ptr [si], '='
    jne script_just_less
    inc si
    call script_skip_whitespace
    call script_parse_number
    cmp bl, al
    jg script_condition_done
    mov script_condition, 1
    jmp script_condition_done
    
script_just_less:
    call script_skip_whitespace
    call script_parse_number
    cmp bl, al
    jge script_condition_done
    mov script_condition, 1
    jmp script_condition_done
    
script_op_greater:
    inc si
    ; Check for >=
    cmp byte ptr [si], '='
    jne script_just_greater
    inc si
    call script_skip_whitespace
    call script_parse_number
    cmp bl, al
    jl script_condition_done
    mov script_condition, 1
    jmp script_condition_done
    
script_just_greater:
    call script_skip_whitespace
    call script_parse_number
    cmp bl, al
    jle script_condition_done
    mov script_condition, 1
    
script_condition_done:
    pop bx
    pop ax
    pop si
    ret
script_evaluate_condition endp

; Helper function to parse a single-digit number
; Returns number in AL
script_parse_number proc
    mov al, [si]
    sub al, '0'         ; Convert ASCII to number
    inc si
    ret
script_parse_number endp

; Helper function to skip whitespace
script_skip_whitespace proc
    push ax
script_skip_ws_loop:
    mov al, [si]
    cmp al, ' '
    jne script_skip_ws_done
    inc si
    jmp script_skip_ws_loop
script_skip_ws_done:
    pop ax
    ret
script_skip_whitespace endp

; === COLOR AND CURSOR MENU PROCEDURES ===

show_color_menu PROC
    CALL new_line
color_menu_loop:
    ; Clear screen first to show new colors immediately
    MOV AH, 06h
    MOV AL, 00h
    MOV BH, 07h  ; Default colors for the menu itself
    MOV CX, 0000h
    MOV DX, 184Fh
    INT 10h
    
    ; Position cursor at top
    MOV AH, 02h
    MOV BH, 00h
    MOV DH, 0
    MOV DL, 0
    INT 10h
    
    ; Show menu
    MOV AH, 9
    MOV DX, OFFSET color_prompt
    INT 21h
    
    MOV AH, 1
    INT 21h
    
    CMP AL, '1'
    JE set_custom_colors
    CMP AL, '2'
    RET
    
    JMP color_menu_loop

set_custom_colors:
    CALL get_custom_colors
    JMP color_menu_loop
show_color_menu ENDP

get_custom_colors PROC
    ; Prompt for background color
    CALL new_line
    MOV AH, 9
    MOV DX, OFFSET bg_color_prompt
    INT 21h
    
    MOV AH, 1
    INT 21h
    SUB AL, '0'     ; Convert to number
    CMP AL, 7       ; Validate input (0-7)
    JA invalid_bg
    MOV CL, 4       ; Set shift count
    SHL AL, CL      ; Shift to background position
    MOV BH, AL      ; Store in BH high nibble
    
    ; Prompt for text color
    CALL new_line
    MOV AH, 9
    MOV DX, OFFSET text_color_prompt
    INT 21h
    
    MOV AH, 1
    INT 21h
    SUB AL, '0'     ; Convert to number
    CMP AL, 15      ; Validate input (0-15)
    JA invalid_text
    OR BH, AL       ; Combine with background
    
    ; Apply the colors to entire screen
    MOV AH, 06h
    MOV AL, 00h
    MOV CX, 0000h
    MOV DX, 184Fh
    INT 10h
    
    ; Show test message with new colors
    CALL new_line
    MOV AH, 9
    MOV DX, OFFSET color_test_msg
    INT 21h
    
    ; Wait for keypress before returning
    MOV AH, 1
    INT 21h
    
    RET
    
invalid_bg:
    CALL new_line
    MOV AH, 9
    MOV DX, OFFSET invalid_color_msg
    INT 21h
    RET
    
invalid_text:
    CALL new_line
    MOV AH, 9
    MOV DX, OFFSET invalid_color_msg
    INT 21h
    RET
get_custom_colors ENDP

show_cursor_menu PROC
    CALL new_line
cursor_menu_loop:
    MOV AH, 9
    MOV DX, OFFSET cursor_menu
    INT 21h
    
    MOV AH, 1
    INT 21h
    
    CMP AL, '1'
    JE normal_cursor
    CMP AL, '2'
    JE thick_cursor
    CMP AL, '3'
    JE half_cursor
    CMP AL, '4'
    JE invisible_cursor
    CMP AL, '5'
    JE block_cursor
    CMP AL, '6'
    JE underline_cursor
    CMP AL, '7'
    RET
    
    JMP cursor_menu_loop

normal_cursor:
    MOV CH, 6
    MOV CL, 7
    JMP set_cursor_shape

thick_cursor:
    MOV CH, 4
    MOV CL, 7
    JMP set_cursor_shape

half_cursor:
    MOV CH, 6
    MOV CL, 6
    JMP set_cursor_shape

invisible_cursor:
    MOV CH, 32
    MOV CL, 0
    JMP set_cursor_shape

block_cursor:
    MOV CH, 0
    MOV CL, 7
    JMP set_cursor_shape

underline_cursor:
    MOV CH, 7
    MOV CL, 7

set_cursor_shape:
    MOV AH, 1
    INT 10h
    CALL new_line
    JMP cursor_menu_loop
show_cursor_menu ENDP

new_line PROC
    MOV AH, 9
    MOV DX, OFFSET newline
    INT 21h
    RET
new_line ENDP

END MAIN