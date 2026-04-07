.data
board: .space 9
rounds: .word 0
userSign: .byte 0
compSign: .byte 0
userScore: .byte 0
compScore: .byte 0
msgRounds: .asciiz "How many rounds: "
msgSign: .asciiz "Choose sign: "
msgBoard: .asciiz "Chart:\n"
msgMove: .asciiz "Your move: "
msgUserW: .asciiz "User won!"
msgCompW: .asciiz "Computer won! "
msgDraw: .asciiz "Draw! "
msgEndGame: .asciiz "Game is finished."
msgUserScore: .asciiz "User score: "
msgCompScore: .asciiz "Computer score: "
msgRoundFault: .asciiz "Wrong number!"
msgSignFault: .asciiz "Wrong sign!"
msgPositionFault: .asciiz "Wrong position!"
msgNewLine: .asciiz "\n"
.text

chooseRounds:
	la $a0, msgRounds
	li $v0, 4
	syscall
 	
 	li $v0, 5
	syscall
	move $t0, $v0
	sw $t0, rounds
	
	blt $t0, 1, roundFault
	bgt $t0, 5, roundFault
	
	li $t0, 0  
	sb $t0, userScore
	sb $t0, compScore
	
chooseSign:
	la $a0, msgNewLine
	li $v0, 4
	syscall	
	
	la $a0, msgSign
	li $v0, 4
	syscall
	
	li $v0, 12
	syscall
	move $t0, $v0      
	   
	sb $t0, userSign
	li $t1, 'X'
	beq $t0, $t1, userX
	li $t1, 'O'
	beq $t0, $t1, userO
	j signFault
	
userX:
	li $t1, 'O'
	sb $t1, compSign
	j roundLoop
								
userO:
	li $t1, 'X'
	sb $t1, compSign
	j roundLoop

roundLoop:
	jal resetBoard
	jal createBoard
	jal gameLoop
	
    	j roundLoop
	
resetBoard:
	la $t0, board
	li $t1, 1
    
resetLoop:
	li $t2, 10
	blt $t1, $t2, resetBody
	jr $ra
    
resetBody:
	addi $t3, $t1, 48 
	sb $t3, 0($t0)
	addi $t1, $t1, 1
	addi $t0, $t0, 1
	j resetLoop

createBoard:	
	la $a0, msgNewLine
	li $v0, 4
	syscall	
	
	la $a0, msgBoard
	li $v0, 4
	syscall
	
	la $t0, board
	li $t1, 0
    
displayLoop:
	beq $t1, 9, displayEnd
	lb $t2, 0($t0)
	move $a0, $t2
	li $v0, 11
	syscall
	addi $t1, $t1, 1
	li $t3, 3
	rem $t4, $t1, $t3
	beq $t4, 0, displayNewLine
	addi $t0, $t0, 1
	j displayLoop
    
displayNewLine:
	la $a0, msgNewLine
	li $v0, 4
	syscall
	addi $t0, $t0, 1
	j displayLoop
    
displayEnd:
	jr $ra

gameLoop:
#User
	la $a0, msgNewLine
	li $v0, 4
	syscall	
	
	la $a0, msgMove
	li $v0, 4
	syscall
	
	li $v0, 5
    	syscall
    	sub $v0, $v0, 1
    	move $t0, $v0
    	la $t2, board
	add $t2, $t2, $t0
	lb $t3, 0($t2)
	li $t4, 'X'
	li $t5, 'O'
	beq $t3, $t4, positionFault
	beq $t3, $t5, positionFault
	lb $t6, userSign
	sb $t6, 0($t2)
	jal createBoard
	jal checkW
	beq $v0, 1, userW
	jal checkDraw
	beq $v0, 1, draw
	
#Computer
	jal compMove
comp:	jal createBoard
	jal checkW
	beq $v0, 1, compW
	jal checkDraw
	beq $v0, 1, draw

	j gameLoop

compMove:
	la $t0, board       
	lb $t6, compSign     
	lb $t7, userSign     
	
	  # 1. Win
    # Check all rows, columns, and diagonals for a winning move
    jal checkWinBlock
    
# 3. Center
	lb $t1, 4($t0)
	li $t2, '5'
	beq $t1, $t2, makeMoveCenter

# 4. Opposite Corner
	jal checkOppositeCorner

# 5. Empty Corner
	jal checkEmptyCorner

# 6. Empty Side
	jal checkEmptySide

makeMoveCenter:
    lb $t1, compSign
    sb $t1, 4($t0)
    j comp
#####################################################################################
checkWinBlock:
    # This function will check rows, columns, and diagonals for a win or block opportunity
    # Return the address of the empty spot in $v0 if found, otherwise return 0 in $v0
    la $t0, board

    # Check rows
    li $t1, 0
checkRowLoop:
    bge $t1, 3, checkCol
    lb $t2, 0($t0)
    lb $t3, 1($t0)
    lb $t4, 2($t0)
    beq $t2, $t6, checkRowContinue
    beq $t3, $t6, checkRowContinue
    beq $t4, $t6, checkRowContinue
    j checkRowContinue

    # Check for two in a row and one empty
    beq $t2, $t3, checkRowWinBlock
    beq $t3, $t4, checkRowWinBlock
    beq $t2, $t4, checkRowWinBlock

checkRowWinBlock:
    # Check if the row has two of the same symbols and one empty
    # Return the address of the empty spot in $v0 if found, otherwise continue
    beq $t2, $t3, row12
    beq $t3, $t4, row23
    beq $t2, $t4, row13

row12:
    lb $t5, 2($t0)
    bne $t5, '3', checkRowContinue
    addi $v0, $t0, 2
    jr $ra

row23:
    lb $t5, 0($t0)
    bne $t5, '1', checkRowContinue
    addi $v0, $t0, 0
    jr $ra

row13:
    lb $t5, 1($t0)
    bne $t5, '2', checkRowContinue
    addi $v0, $t0, 1
    jr $ra

checkRowContinue:
    addi $t1, $t1, 1
    addi $t0, $t0, 3
    j checkRowLoop

checkCol:
    # Check columns
    la $t0, board
    li $t1, 0

checkColLoop:
    bge $t1, 3, checkDiag
    lb $t2, 0($t0)
    lb $t3, 3($t0)
    lb $t4, 6($t0)
    beq $t2, $t6, checkColContinue
    beq $t3, $t6, checkColContinue
    beq $t4, $t6, checkColContinue
    j checkColContinue

    # Check for two in a column and one empty
    beq $t2, $t3, checkColWinBlock
    beq $t3, $t4, checkColWinBlock
    beq $t2, $t4, checkColWinBlock

checkColWinBlock:
    # Check if the column has two of the same symbols and one empty
    # Return the address of the empty spot in $v0 if found, otherwise continue
    beq $t2, $t3, col12
    beq $t3, $t4, col23
    beq $t2, $t4, col13

col12:
    lb $t5, 6($t0)
    bne $t5, ' ', checkColContinue
    addi $v0, $t0, 6
    jr $ra

col23:
    lb $t5, 0($t0)
    bne $t5, ' ', checkColContinue
    addi $v0, $t0, 0
    jr $ra

col13:
    lb $t5, 3($t0)
    bne $t5, ' ', checkColContinue
    addi $v0, $t0, 3
    jr $ra

checkColContinue:
    addi $t1, $t1, 1
    addi $t0, $t0, 1
    j checkColLoop

checkDiag:
    # Check diagonals
    la $t0, board
    lb $t2, 0($t0)
    lb $t3, 4($t0)
    lb $t4, 8($t0)

    # Diagonal 1
    beq $t2, $t6, checkDiagContinue
    beq $t3, $t6, checkDiagContinue
    beq $t4, $t6, checkDiagContinue

    # Check for two in diagonal and one empty
    beq $t2, $t3, checkDiag1WinBlock
    beq $t3, $t4, checkDiag1WinBlock
    beq $t2, $t4, checkDiag1WinBlock

checkDiag1WinBlock:
    # Check if the diagonal has two of the same symbols and one empty
    # Return the address of the empty spot in $v0 if found, otherwise continue
    beq $t2, $t3, diag12
    beq $t3, $t4, diag23
    beq $t2, $t4, diag13

diag12:
    lb $t5, 8($t0)
    bne $t5, ' ', checkDiagContinue
    addi $v0, $t0, 8
    jr $ra

diag23:
    lb $t5, 0($t0)
    bne $t5, ' ', checkDiagContinue
    addi $v0, $t0, 0
    jr $ra

diag13:
    lb $t5, 4($t0)
    bne $t5, ' ', checkDiagContinue
    addi $v0, $t0, 4
    jr $ra

checkDiagContinue:
    # Diagonal 2
    lb $t2, 2($t0)
    lb $t3, 4($t0)
    lb $t4, 6($t0)
    beq $t2, $t6, checkDiag2Continue
    beq $t3, $t6, checkDiag2Continue
    beq $t4, $t6, checkDiag2Continue

    # Check for two in diagonal and one empty
    beq $t2, $t3, checkDiag2WinBlock
    beq $t3, $t4, checkDiag2WinBlock
    beq $t2, $t4, checkDiag2WinBlock

checkDiag2WinBlock:
    # Check if the diagonal has two of the same symbols and one empty
    # Return the address of the empty spot in $v0 if found, otherwise continue
    beq $t2, $t3, diag22
    beq $t3, $t4, diag23
    beq $t2, $t4, diag24

diag22:
    lb $t5, 6($t0)
    bne $t5, ' ', checkDiag2Continue
    addi $v0, $t0, 6
    jr $ra

diag23:
    lb $t5, 2($t0)
    bne $t5, ' ', checkDiag2Continue
    addi $v0, $t0, 2
    jr $ra

diag24:
    lb $t5, 4($t0)
    bne $t5, ' ', checkDiag2Continue
    addi $v0, $t0, 4
    jr $ra

checkDiag2Continue:
    li $v0, 0
    jr $ra
#############################################################################################3
checkOppositeCorner:
	la $t0, board
	li $v0, 0
	lb $t7, userSign
    
	lb $t1, 0($t0)
	lb $t2, 2($t0)
	lb $t3, 6($t0)
	lb $t4, 8($t0)
    
	beq $t1, $t7, oppCorner1
    
corn2:
    
	beq $t2, $t7, oppCorner2
   
corn3:
	beq $t3, $t7, oppCorner3
    
corn4:    
	beq $t4, $t7, oppCorner4
	j checkEmptyCorner
	
oppCorner1:
	lb $t1, compSign
	li $t3, '9'
	bne $t4, $t3, corn2
	sb $t1, 8($t0)
	j comp
	
oppCorner2:
	lb $t1, compSign
	li $t6, '7'
	bne $t3, $t6, corn3
	sb $t1, 6($t0)
	j comp
oppCorner3:
	lb $t1, compSign
	li $t6, '3'
	bne $t2, $t6, corn4
	sb $t1, 2($t0)
	j comp
oppCorner4:
	lb $t2, compSign
	li $t6, '1'
	bne $t1, $t6, checkEmptyCorner
	sb $t2, 0($t0)
	j comp
    
checkEmptyCorner:
	la $t0, board
	li $v0, 0
	lb $t2, 0($t0)
	lb $t3, 2($t0)
	lb $t4, 6($t0)
	lb $t5, 8($t0)
    
	beq $t2, '1', empCorner1
	beq $t3, '3', empCorner2
	beq $t4, '7', empCorner3   
	beq $t5, '9', empCorner4
	j checkEmptySide

empCorner1:
	lb $t1, compSign
	sb $t1, 0($t0)
	j comp
	
empCorner2:
	lb $t1, compSign
	sb $t1, 2($t0)
	j comp
	
empCorner3:
	lb $t1, compSign
	sb $t1, 6($t0)
	j comp
	
empCorner4:
	lb $t1, compSign
	sb $t1, 8($t0)
	j comp

checkEmptySide:
	la $t0, board
	li $v0, 0
	lb $t2, 1($t0)
	lb $t3, 3($t0)
	lb $t4, 5($t0)
	lb $t5, 7($t0)
    
	beq $t2, '2', empSide1
	beq $t3, '4', empSide2
	beq $t4, '6', empSide3   
	beq $t5, '8', empSide4

empSide1:
	lb $t1, compSign
	sb $t1, 1($t0)
	j comp
	
empSide2:
	lb $t1, compSign
	sb $t1, 3($t0)
	j comp
	
empSide3:
	lb $t1, compSign
	sb $t1, 5($t0)
	j comp
	
empSide4:
	lb $t1, compSign
	sb $t1, 7($t0)
	j comp

checkW:
    la $t0, board

    lb $t1, 0($t0)
    lb $t2, 1($t0)
    lb $t3, 2($t0)
    beq $t1, $t2, checkRow1

row2:
    lb $t1, 3($t0)
    lb $t2, 4($t0)
    lb $t3, 5($t0)
    beq $t1, $t2, checkRow2
    
row3:
    lb $t1, 6($t0)
    lb $t2, 7($t0)
    lb $t3, 8($t0)
    beq $t1, $t2, checkRow3

com1:
    lb $t1, 0($t0)
    lb $t2, 3($t0)
    lb $t3, 6($t0)
    beq $t1, $t2, checkCol1

com2:
    lb $t1, 1($t0)
    lb $t2, 4($t0)
    lb $t3, 7($t0)
    beq $t1, $t2, checkCol2

com3:
    lb $t1, 2($t0)
    lb $t2, 5($t0)
    lb $t3, 8($t0)
    beq $t1, $t2, checkCol3

diag1:
    lb $t1, 0($t0)
    lb $t2, 4($t0)
    lb $t3, 8($t0)
    beq $t1, $t2, checkDiag1

diag2:
    lb $t1, 2($t0)
    lb $t2, 4($t0)
    lb $t3, 6($t0)
    beq $t1, $t2, checkDiag2

    li $v0, 0
    jr $ra

checkRow1:
    beq $t2, $t3, ifWon
    j row2
    
checkRow2:
    beq $t2, $t3, ifWon
    j row3
    
checkRow3:
    beq $t2, $t3, ifWon
    j com1
    
checkCol1:
    beq $t2, $t3, ifWon
    j com2
    
checkCol2:
    beq $t2, $t3, ifWon
    j com3
    
checkCol3:
    beq $t2, $t3, ifWon
    j diag1
    
checkDiag1:
    beq $t2, $t3, ifWon
    j diag2
    
checkDiag2:
    beq $t2, $t3, ifWon
    li $v0, 0
    jr $ra
    
ifWon:
	li $v0, 1
	jr $ra	

checkDraw:
	la $t0, board
	li $t1, 0
    
checkDrawLoop:
	li $t2, 9
	beq $t1, $t2, ifWon
	lb $t3, 0($t0)
	li $t4, 'X'
	li $t5, 'O'
	beq $t3, $t4, continue
	beq $t3, $t5, continue
	li $v0, 0
	jr $ra
    
continue:
	addi $t0, $t0, 1
	addi $t1, $t1, 1
	j checkDrawLoop
	
userW:
	la $a0, msgNewLine
	li $v0, 4
	syscall	
	
	la $a0, msgUserW
	li $v0, 4
	syscall
	
	lb $t0, userScore
	add $t0, $t0, 1
	sb $t0, userScore
	
	lb $t0, rounds
	sub $t0, $t0, 1
	beqz $t0, endGame
	sw $t0, rounds	
	
	j chooseSign
	
compW:
	la $a0, msgNewLine
	li $v0, 4
	syscall	
	
	la $a0, msgCompW
	li $v0, 4
	syscall
	
	lb $t0, compScore
	add $t0, $t0, 1
	sb $t0, compScore
	
	lb $t0, rounds
	sub $t0, $t0, 1
	beqz $t0, endGame
	sw $t0, rounds	
	
	j chooseSign
	
draw: 	 
	la $a0, msgNewLine
	li $v0, 4
	syscall	
	
	la $a0, msgDraw
	li $v0, 4
	syscall
	
	lb $t0, rounds
	sub $t0, $t0, 1
	beqz $t0, endGame
	sw $t0, rounds	
	
	j roundLoop
endGame:
	la $a0, msgNewLine
	li $v0, 4
	syscall	
	la $a0, msgNewLine
	li $v0, 4
	syscall	
	
	la $a0, msgEndGame
	li $v0, 4
	syscall
	
	la $a0, msgNewLine
	li $v0, 4
	syscall	
	
	la $a0, msgUserScore
	li $v0, 4
	syscall	
	
	lbu $t0, userScore     
 	addi $t0, $t0, '0'     
   	move $a0, $t0
    	li $v0, 11             
    	syscall
	
	la $a0, msgNewLine
	li $v0, 4
	syscall	
	
	la $a0, msgCompScore
	li $v0, 4
	syscall	
	
	lbu $t0, compScore     
        addi $t0, $t0, '0'     
        move $a0, $t0
        li $v0, 11           
        syscall
	
	li $v0, 10 
	syscall 
					
roundFault:
	la $a0, msgRoundFault
	li $v0, 4
	syscall
	
	la $a0, msgNewLine
	li $v0, 4
	syscall
	
	j chooseRounds

signFault:
	la $a0, msgSignFault
	li $v0, 4
	syscall
	
	la $a0, msgNewLine
	li $v0, 4
	syscall

	j chooseSign	
	
positionFault:
	la $a0, msgPositionFault
	li $v0, 4
	syscall
	
	la $a0, msgNewLine
	li $v0, 4
	syscall

	j gameLoop
		