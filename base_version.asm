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
	jal checkWinBlock
cont: 
# 2.Fork
	jal checkFork
cont1:   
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

#####################################################################################
checkWinBlock:
	la $t0, board
	lb $t1, 0($t0)
	lb $t2, 1($t0)
	lb $t3, 2($t0)
	lb $t4, 3($t0)
	lb $t5, 4($t0)
	lb $t7, 5($t0)
	lb $t8, 6($t0)
	lb $t9, 7($t0)
	lb $s1 8($t0)

checkrow12:
	beq $t1, $t2, row12
	
checkrow23:
	beq $t2, $t3, row23
	
checkrow13:
	beq $t1, $t3, row13
	
checkrow45:
	beq $t4, $t5, row45
	
checkrow46:
	beq $t4, $t7, row46
	
checkrow56:
	beq $t5, $t7, row56
	
checkrow78:
	beq $t8, $t9, row78
	
checkrow79:
	beq $t8, $s1, row79
	
checkrow89:
	beq $t9, $s1, row89
	
checkcol12:
	beq $t1, $t4, col12
	
checkcol23:
	beq $t4, $t8, col23
	
checkcol13:
	beq $t1, $t8, col13
	
checkcol45:
	beq $t2, $t5, col45
	
checkcol46:
	beq $t5, $t9, col46
	
checkcol56:
	beq $t2, $t9, col56
	
checkcol78:
	beq $t3, $t7, col78
	
checkcol79:
	beq $t7, $s1, col79
	
checkcol89:
	beq $t3, $s1, col89
	
checkdiag12:
	beq $t1, $t5, diag12
	
checkdiag23:
	beq $t5, $s1, diag23
	
checkdiag13:
	beq $t1, $s1, diag13
	
checkdiag46:
	beq $t3, $t5, diag46
	
checkdiag57:
	beq $t5, $t8, diag57
	
checkdiag37:
	beq $t3, $t8, diag37
	jr $ra

row12:
	lb $t5, 2($t0)
	bne $t5,'3', checkrow23
	sb $t6, 2($t0)
	j comp

row23:
	lb $t5, 0($t0)
	bne $t5, '1', checkrow13
	sb $t6, 0($t0)
	j comp

row13:
	lb $t5, 1($t0)
	bne $t5, '2', checkrow45
	sb $t6, 1($t0)
	j comp

row45:
	lb $t5, 5($t0)
	bne $t5,'6', checkrow46
	sb $t6, 5($t0)
	j comp

row46:
	lb $t5, 4($t0)
	bne $t5, '5', checkrow56
	sb $t6, 4($t0)
	j comp
row56:
	lb $t5, 3($t0)
	bne $t5, '4', checkrow78
	sb $t6, 3($t0)
	j comp

row78:
	lb $t5, 8($t0)
	bne $t5,'9', checkrow79
	sb $t6, 8($t0)
	j comp

row79:
	lb $t5, 7($t0)
	bne $t5, '8', checkrow89
	sb $t6, 7($t0)
	j comp

row89:
	lb $t5, 6($t0)
	bne $t5, '7', checkcol12
	sb $t6, 6($t0)
	j comp

col12:
	lb $t5, 6($t0)
	bne $t5, '7', checkcol23
	sb $t6, 6($t0)
	j comp

col23:
	lb $t5, 0($t0)
	bne $t5, '1', checkcol13
	sb $t6, 0($t0)
	j comp

col13:
	lb $t5, 3($t0)
	bne $t5, '4', checkcol45
	sb $t6, 3($t0)
	j comp

col45:
	lb $t5, 7($t0)
	bne $t5, '8', checkcol46
	sb $t6, 7($t0)
	j comp

col46:
	lb $t5, 1($t0)
	bne $t5, '2', checkcol56
	sb $t6, 1($t0)
	j comp

col56:
	lb $t5, 4($t0)
	bne $t5, '5', checkcol78
	sb $t6, 4($t0)
	j comp

col78:
	lb $t5, 8($t0)
	bne $t5, '9', checkcol79
	sb $t6, 8($t0)
	j comp

col79:
	lb $t5, 2($t0)
	bne $t5, '3', checkcol89
	sb $t6, 2($t0)
	j comp

col89:
	lb $t5, 5($t0)
	bne $t5, '6', diag12
	sb $t6, 5($t0)
	j comp

diag12:
	lb $t5, 8($t0)
	bne $t5, '9', checkdiag23
	sb $t6, 8($t0)
	j comp

diag23:
	lb $t5, 0($t0)
	bne $t5, '1', checkdiag13
	sb $t6, 0($t0)
	j comp

diag13:
	lb $t5, 4($t0)
	bne $t5, '5', checkdiag46
	sb $t6, 4($t0)
	j comp

diag46:
	lb $t5, 6($t0)
	bne $t5, '7', checkdiag57
	sb $t6, 6($t0)
	j comp

diag57:
	lb $t5, 2($t0)
	bne $t5, '3', checkdiag37
	sb $t6, 2($t0)
	j comp

diag37:
	lb $t5, 4($t0)
	bne $t5, '5', cont
	sb $t6, 4($t0)
	j comp
#############################################################################################
checkFork:
	la $t0, board
	lb $t1, 0($t0)
	lb $t2, 1($t0)
	lb $t3, 2($t0)
	lb $t4, 3($t0)
	lb $t5, 4($t0)
	lb $t7, 5($t0)
	lb $t8, 6($t0)
	lb $t9, 7($t0)
	lb $s1, 8($t0)
	lb $s0, compSign
	lb $s2, userSign
	beq $t5, '5', middleEmpty
	jal checkWhat
	j checkOtherIntersections
	
middleEmpty:
	beq $t4, $s0, checkRow2Left
	beq $t7, $s0, checkRow2Right
	beq $t2, $s0, checkCol2Top
	beq $t9, $s0, checkCol2Bottom
	beq $t1, $s0, checkDiag1TopLeft
	beq $s1, $s0, checkDiag1BottomRight
	beq $t3, $s0, checkDiag2TopRight
	beq $t8, $s0, checkDiag2BottomLeft

checkRow2Left:
	beq $t7, '6', placeMiddle
	j checkCol2Top

checkRow2Right:
	beq $t4, '4', placeMiddle
	j checkCol2Top

checkCol2Top:
	beq $t9, '8', placeMiddle
	j checkCol2Bottom

checkCol2Bottom:
	beq $t2, '2', placeMiddle
	j checkDiag1TopLeft

checkDiag1TopLeft:
	beq $s1, '9', placeMiddle
	j checkDiag1BottomRight
	
checkDiag1BottomRight:
	beq $t1, '1', placeMiddle
	j checkDiag2TopRight
	
checkDiag2TopRight:
	beq $t8, '7', placeMiddle
	j checkDiag2BottomLeft
	
checkDiag2BottomLeft:
	beq $t3, '3', placeMiddle
	j checkOtherIntersections
	
placeMiddle:
	sb $s0, 4($t0)
	j comp
	
checkWhat:
	bne $t1, '1', checkWhat2
	j checkOtherIntersections

checkWhat2:
	bne $s1, '9', checkWhat3
	j cont1
	
checkWhat3:
	sb $s0, 3($t0)
	j comp
	
checkOtherIntersections:
	beq $t1, '1', topLeftEmpty
	j cont1
	
topLeftEmpty:
	beq $t2, $s0, checkRow1Left
	beq $t3, $s0, checkRow1Right
	beq $t4, $s0, checkCol1Top
	beq $t8, $s0, checkCol1Bottom
	beq $t5, $s0, checkDiag1Left
	beq $s1, $s0, checkDiag1Right

checkRow1Left:
	beq $t3, '3', placeTopLeft
	j checkCol1Top

checkRow1Right:
	beq $t2, '2', placeTopLeft
	j checkCol1Top

checkCol1Top:
	beq $t8, '7', placeTopLeft
	j checkCol1Bottom

checkCol1Bottom:
	beq $t4, '4', placeTopLeft
	j checkDiag1Left

checkDiag1Left:
	beq $s1, '9', placeTopLeft
	j checkDiag1Right

checkDiag1Right:
	beq $t5, '5', placeTopLeft
	j cont1

placeTopLeft:
	sb $s0, 0($t0)
	j comp

#############################################################################################
makeMoveCenter:
	lb $t1, compSign
	sb $t1, 4($t0)
	j comp
#############################################################################################  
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
#############################################################################################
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
#############################################################################################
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
#############################################################################################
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
	la $a0, msgNewLine
	li $v0, 4
	syscall
	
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
		
