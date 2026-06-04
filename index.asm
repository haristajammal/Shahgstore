INCLUDE Irvine32.inc

.data
    
    msgLogin BYTE " Admin Login ", 0Dh, 0Ah, 0
    msgUser BYTE "Username: ", 0
    msgPass BYTE "Password: ", 0
    msgSuccess BYTE "Login Successful! Welcome.", 0Dh, 0Ah, 0
    msgFail BYTE "Invalid credentials. ", 0
    msgLeft BYTE " attempts left.", 0Dh, 0Ah, 0

    msgMenu BYTE 0Dh, 0Ah," Main Menu ", 0Dh, 0Ah, 0
    opt1 BYTE "1. Analyze New Password", 0Dh, 0Ah, 0
    opt2 BYTE "2. View Password Strength", 0Dh, 0Ah, 0
    opt3 BYTE "3. View Security Suggestions", 0Dh, 0Ah, 0
    opt4 BYTE "4. Exit", 0Dh, 0Ah, 0

    promptPass BYTE "Enter password to analyze: ", 0
    resultTitle BYTE 0Dh, 0Ah, " Analysis Result ", 0Dh, 0Ah, 0
    lenMsg BYTE "Password Length : ", 0
    scoreMsg BYTE "Strength Score  : ", 0
    levelMsg BYTE "Strength Level  : ", 0

    weakMsg BYTE " Password is too weak! Add variety.", 0Dh, 0Ah, 0
    mediumMsg BYTE " Moderate strength. Consider improvements.", 0Dh, 0Ah, 0
    goodMsg BYTE " Good password! Keep it safe.", 0Dh, 0Ah, 0

    correctUser BYTE "admin", 0
    correctPass BYTE "admin123", 0
    userInput BYTE 20 DUP(0)
    passInput BYTE 40 DUP(0)
    attempts DWORD 0
    passwordLen DWORD 0
    strength DWORD 0

.code
main PROC
    call AdminLogin
    cmp eax, 0
    je ProgramEnd

MainLoop:
    call DisplayMenu
    call ReadInt

    cmp eax, 1
    je CallAnalyze
    cmp eax, 2
    je CallAnalyze
    cmp eax, 3
    je ShowTips
    cmp eax, 4
    je ProgramEnd

    jmp MainLoop

CallAnalyze:
    call AnalyzePassword
    jmp MainLoop

ShowTips:
    call Crlf
    mov edx, OFFSET goodMsg
    call WriteString
    jmp MainLoop

ProgramEnd:
    mov edx, OFFSET "Thank you for using the system!", 0
    call WriteString
    call Crlf
    exit
main ENDP

AdminLogin PROC
    mov attempts, 0

LoginLoop:
    mov edx, OFFSET msgLogin
    call WriteString

    mov edx, OFFSET msgUser
    call WriteString
    mov edx, OFFSET userInput
    mov ecx, 20
    call ReadString

    mov edx, OFFSET msgPass
    call WriteString
    mov edx, OFFSET passInput
    mov ecx, 40
    call ReadString

    mov esi, OFFSET userInput
    mov edi, OFFSET correctUser
    call Str_compare
    jne WrongLogin

    mov esi, OFFSET passInput
    mov edi, OFFSET correctPass
    call Str_compare
    jne WrongLogin

    mov edx, OFFSET msgSuccess
    call WriteString
    mov eax, 1
    ret

WrongLogin:
    inc attempts
    mov edx, OFFSET msgFail
    call WriteString
    mov eax, 3
    sub eax, attempts
    call WriteDec
    mov edx, OFFSET msgLeft
    call WriteString

    cmp attempts, 3
    jl LoginLoop

    mov eax, 0
    ret
AdminLogin ENDP

AnalyzePassword PROC
    mov edx, OFFSET promptPass
    call WriteString
    mov edx, OFFSET passInput
    mov ecx, 40
    call ReadString
    mov passwordLen, eax

    mov strength, 0

    cmp passwordLen, 8
    jl NoLengthBonus
    add strength, 35
NoLengthBonus:
    cmp passwordLen, 12
    jl NoExtraBonus
    add strength, 25
NoExtraBonus:

    call Crlf
    mov edx, OFFSET resultTitle
    call WriteString

    mov edx, OFFSET lenMsg
    call WriteString
    mov eax, passwordLen
    call WriteDec
    call Crlf

    mov edx, OFFSET scoreMsg
    call WriteString
    mov eax, strength
    call WriteDec
    mov edx, OFFSET "/100", 0
    call WriteString
    call Crlf

    mov edx, OFFSET levelMsg
    call WriteString

    cmp strength, 70
    jge StrongLevel
    cmp strength, 50
    jge MediumLevel
    mov edx, OFFSET "Weak", 0
    jmp PrintLevel

StrongLevel:
    mov edx, OFFSET "Strong", 0
    jmp PrintLevel
MediumLevel:
    mov edx, OFFSET "Medium", 0

PrintLevel:
    call WriteString
    call Crlf

    ; Suggestions
    cmp strength, 60
    jge GoodSuggestion
    mov edx, OFFSET weakMsg
    jmp ShowSuggestion
GoodSuggestion:
    mov edx, OFFSET mediumMsg

ShowSuggestion:
    call WriteString
    ret
AnalyzePassword ENDP

DisplayMenu PROC
    mov edx, OFFSET msgMenu
    call WriteString
    mov edx, OFFSET opt1
    call WriteString
    mov edx, OFFSET opt2
    call WriteString
    mov edx, OFFSET opt3
    call WriteString
    mov edx, OFFSET opt4
    call WriteString
    ret
DisplayMenu ENDP

END main
