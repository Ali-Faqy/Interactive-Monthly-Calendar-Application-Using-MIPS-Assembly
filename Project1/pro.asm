# Title:Project1     
# Name:Ali Faqi    ID:1200048
# Date:8-12-2023
################# Data segment #####################
# Append a newline character to the buffer
.data
menu: .asciiz "\nSelect an option:\nA - View Calendar (press 1).\nB - View Statistics (press 2).\nC - Add New Appointment (press 3).\nD - Delete Appointment (press 4).\nE - Exit (press -1).\n"
ViewMenu: .asciiz "\nHow would you like to view:\nA - All Day in Calendar (press 1).\nB - View Per Day (press 2).\nC - View Per Set of Days (press 3).\nD - View Slots in a Given Day (press 4).\nE - Exit (press -1).\nF - Return to Main Menu (press 0).\n"
ErrorMassage: .asciiz "Error: Please choose an option between 1-4.\n"
FileName: .asciiz "calendar.txt"
FileDataInput:.space 2048
FileDataDelete:.space 2048
perDay: .asciiz "\nPlease enter the day you want to view: "
notFound: .asciiz "You don't have any appointments on this day."
outOfRange: .asciiz "\nError: Please enter a day between 1-31."
numberOfDays: .asciiz "\nPlease enter the number of days you want to view: "
slotDayBuffer: .space 100
editSlot: .space 100
startAt: .asciiz "\nEnter the start time: "
endAt: .asciiz "\nEnter the end time: "
numOfD: .asciiz "Number of days in calender: "
numOfL: .asciiz "\nNumber of lectures(in hours) is equal: "
numOfOH: .asciiz "\nNumber of office hour(in hours) is equal: "
numOfM: .asciiz "\nNumber of meeting(in hours) is equal: "
avgLecturePerDays: .asciiz "\nAverage lecture per days:  "
L_div_OH: .asciiz "\nRatio between number of L and number of OH: "
day: .asciiz "\nEnter day: "
type: .asciiz "\nEnter type(L,OH,M): " 
inputType: .space 4
invalidType: .asciiz "Error, Enter one of this type :(OH,oh,L,l,M,m)\n"
errorMassage1: .asciiz "Error, Please enter time between (8AM - 5 PM)\n"
errorMassage2: .asciiz "Error, you can not Enter appointment start at same time of end time.\n"
errorMassage3: .asciiz "Error, you can not Enter appointment start time is grater than end time.\n"
space: .asciiz " "
coma: .asciiz ","
n: .asciiz ":"
dash: .asciiz "-"
newline: .asciiz "\n"
deletedDay: .asciiz "\nEnter number of day you want delete appointment from it: "
TypeBuffer: .space 4
TypeBuffer1: .space 4
appointmentNotFound: .asciiz "sorry, This appointment not include in this day."
isDelete: .asciiz "\nOk, Appointment deleted" 
addType: .space 4
FileDataAdd: .space 1024
NotPermissible : .asciiz "Sorry, You Have Appointment in this time."
################# Code segment #####################
.text
.globl main
main:

	#Open File For Read
	la $a0, FileName
	li $a1, 0
	li $a2, 0
	li $v0, 13
	syscall
	move $s0, $v0
	
	#Read data from File
	move $a0, $s0
	la $a1, FileDataInput
	li $a2, 2048
	li $v0, 14
	syscall
	
	#Close File
	move $a0, $s0      # file descriptor to close
	li   $v0, 16       # system call for close file
	syscall 
	
###############################################Main Menu#######################################################################	
#Print the menu.
mainMenu:
	#print menu
	li $v0, 4
    	la $a0, menu # load address of menu in reg $a0
    	syscall # system call to print string
	
	#Read option from user
	li $v0, 5 
	syscall # system call to read int
	
	move $t0, $v0 #Save selction that user enter it in reg $t0
	
	beq $t0, 1, viewCalender #if (selection == 1) jump to viewCalender Label
	beq $t0, 2, viewStatistics #else if (selection == 2) jump to viewStatistics Label
	beq $t0, 3, addNewAppointment #else if (selection == 3) jump to addNewAppointment Label
	beq $t0, 4, deleteAppointment #else if (selection == 4) jump to selectoin4 Label
	beq $t0, -1, ExitProgram #else if (selection == -1) jump to ExitProgram Label
	j Error #else jump to ErrorMassage fumction
###############################################END##################################################################################	

###############################################view calender#######################################################################	
#View the calender.
viewCalender:

	#print menu view
	la $a0, ViewMenu # load address of ViewMenu in reg $a0
	li $v0, 4
	syscall # system call to print string
	
	#Read option 
	li $v0, 5
	syscall #system call for read int
	move $t0, $v0 #Save option in register $t0
	
	#If condition for selection
	beq $t0, 0, mainMenu #IF(selection == 0) jump to mainMenu label
	beq $t0, 1, viewAllDay #IF(selction == 1) jump to PrintAllDay label
	beq $t0, 2, viewPerDay #IF(selction == 2) jump to viewPerDay label
	beq $t0, 3, viewPerSetOfDay #IF(selction == 3) jump to viewPerSetOfDay label
	beq $t0, 4, slotDay #IF(selction == 4) jump to slotDay label	
	beq $t0, -1, ExitProgram #IF(selction == -1) jump to ExitProgram label
	j Error1 #else jump to ErrorMassage fumction
###############################################END##################################################################################

###############################################View All Day#######################################################################	
viewAllDay:
	#print All Day in calender in screen
	la $a0, FileDataInput # load addres of FileDataInput in reg $a0
	li $v0, 4
    	syscall # system call for print string
 
	j viewCalender #print View menu again
	
###############################################END##################################################################################	

###############################################View per Day######################################################################	
viewPerDay:
    # Print string perDay
    la $a0, perDay # load address of perDay string in reg $a0
    li $v0, 4
    syscall # system call to print string

    # Read Day as int from user
    li $v0, 5
    syscall # system call to read int
    move $t0, $v0  # Save Day in register $t0

    la $s1, FileDataInput  # load address of FileInputData in reg $s1
    li $t2, 0 #save day that read from file

# Search Day loop
findDay:
	lb $t1, 0($s1)
	beqz $t1, notFoundDay # if ($t0 == null) jump to notFoundDay label
	beq $t1, 58, checkDay # if ($t0 == :) jump to checkDay label
	sub $t1, $t1, '0' # convert $t0 to number 
	blt $t0, 1, outRange # if ($t0 < 1) jump to outRang label
	bgt $t0, 31, outRange # if ($t0 > 31) jump to outRang label
	mul $t2, $t2, 10
	add $t2, $t2, $t1
	addi $s1, $s1, 1 # move to the next char in $s1
	j findDay 
# check if number readed from file equal input day from user	
checkDay:
	addi $s1, $s1, 1 # move to next char in $s1
   	beq $t0, $t2, isDay # branch if day readed from user are equal day readed form file
   	j notDay
   	
# we find day: print appointments in this day until \n
isDay:
    addi $s1, $s1, 1 # move to the next char in $s1
    lb $t1, ($s1) # load char in reg $t1
    beq $t1, 10, endPrint # if ($t0 == \n) jump to endPrint label

    # Print char
    move $a0, $t1
    li $v0, 11
    syscall # system call to print char
    j isDay

# Skip to the next day
notDay:
    li $t2, 0 # Reset day that readed from file
    addi $s1, $s1, 1 # move to the next char in $s1
    lb $t1, ($s1)
    beq $t1, 10, newLine # if ($t0 == \n) jump to endPrint label
    j notDay

# Ended print day that user input it
endPrint:
    j viewCalender

# move to next day
newLine:
    addi $s1, $s1, 1
    j findDay

# To print massage notFound if user enter day no have any appointment 
notFoundDay:
    la $a0, notFound # load address of notFound string in reg $a0
    li $v0, 4
    syscall # system call to print string
    j viewCalender
    
# To print massage outOfRange if user enter day less than 1 or more than 31 
outRange:
	la $a0, outOfRange # load address outOfRange string i nreg $a0
	li $v0, 4
	syscall #system call for print string
	j viewCalender
###############################################END##################################################################################	

###############################################View per set of day#######################################################################	
viewPerSetOfDay:
    # Ask user to enter number of day you want to view it
    la $a0, numberOfDays # load address of numberOfDays in reg $a0
    li $v0, 4
    syscall # system call for print string

    # Read the number of days as an integer
    li $v0, 5
    syscall # system call for read int
    move $t3, $v0 # save number of days in reg $t3

printDays_loop:
    # If the number of days is 0, exit to viewCalendar
    beq $t3, 0, viewCalender

    # Ask user to enter days you want to view it
    la $a0, perDay # load address of perDay string in reg $a0
    li $v0, 4
    syscall # system call to print string

    # Read the day as an integer from the user
    li $v0, 5
    syscall # system call for read int number
    move $t0, $v0  # Save day in register $t0

    la $s1, FileDataInput  # Load address of FileInputData
    li $t2, 0 # Save number readed form file

# search day loop
searchDay:
    # Check if the day is out of range
    blt $t0, 1, out_Range
    bgt $t0, 31, out_Range

    # Load the first character from the file
    lb $t1, 0($s1)

    # If it's 0, the day is notfound_Day
    beqz $t1, notFound_Day

    # If it's ':', go to check_Day
    beq $t1, 58, check_Day

    # Convert character to integer and update the value in $t2
    sub $t1, $t1, '0'
    mul $t2, $t2, 10
    add $t2, $t2, $t1

    # Move to the next character in the file
    addi $s1, $s1, 1
    j searchDay

# To check if day readed form file is equal day readed from user
check_Day:
    # Move to the next character in the file
    addi $s1, $s1, 1

    # If the day matches, go to isDay1
    beq $t0, $t2, is_Day

    # Otherwise, go to notDay1
    j isnotDay

# we found day
is_Day:
    # Move to the next character in the file
    addi $s1, $s1, 1

    # Load the character from the file
    lb $t1, ($s1)

    # If it's a newline, go to endPrint1
    beq $t1, 10, stopPrint

    # Print the character
    move $a0, $t1
    li $v0, 11
    syscall

    # Repeat the loop
    j is_Day

isnotDay:
    # Reset the value in $t2
    li $t2, 0

    # Move to the next character in the file
    addi $s1, $s1, 1

    # Load the character from the file
    lb $t1, ($s1)

    # If it's a newline, go to newLine1
    beq $t1, 10, new_Line

    # Repeat the loop
    j isnotDay

stopPrint:
    # Decrement the number of days
    sub $t3, $t3, 1

    # Repeat the loop
    j printDays_loop

new_Line:
    # Move to the next character in the file
    addi $s1, $s1, 1

    # Repeat the loop
    j searchDay

notFound_Day:
    # Print a message for not found day
    la $a0, notFound
    li $v0, 4
    syscall

    # Decrement the number of days
    sub $t3, $t3, 1

    # Repeat the loop
    j printDays_loop

out_Range:
    # Print a message for out of range
    la $a0, outOfRange
    li $v0, 4
    syscall

    # Decrement the number of days
    sub $t3, $t3, 1

    # Repeat the loop
    j printDays_loop

	
###############################################END##################################################################################	

###############################################View given slot in a given day########################################################################	
slotDay:
    # Ask user to enter day you want to slot it
    la $a0, perDay
    li $v0, 4
    syscall # system call for print string

    # Read Day as int number from user
    li $v0, 5
    syscall # system call to read int number
    move $t0, $v0  # Save Day in register

    la $s1, FileDataInput  # address of FileInputData
    la $s2, slotDayBuffer # Buffer to save content of day that user enter it
    li $t2, 0 # save day
    li $t4, 0 # save hour

# start Search Day loop
findDay1:
	lb $t1, 0($s1)
	beqz $t1, notFoundDay1 # if ($t0 == null) jump to notFoundDay label
	beq $t1, 58, checkDay1 # if ($t0 == :) jump to checkDay label
	sub $t1, $t1, '0' # conver $t1 from char to number
	blt $t0, 1, outRange1 # if ($t0 < 1) jump to outRang label
	bgt $t0, 31, outRange1 # if ($t0 > 31) jump to outRang label
	mul $t2, $t2, 10
	add $t2, $t2, $t1
	addi $s1, $s1, 1 # move to the next char in $s1
	j findDay1
# check if number readed from file equal input day from user	
checkDay1:
	addi $s1, $s1, 1
   	beq $t0, $t2, isDay1
   	j notDay1
   	
# we find day: start slot day
isDay1:
    addi $s1, $s1, 1
    lb $t1, ($s1)
    beq $t1, 10, endSave # if $t1 == new line jump to endSave Label

    sb $t1, 0($s2) # store $t1 in last index of $s2
    addi $s2, $s2, 1 
    j isDay1

# Skip to the next day
notDay1:
    li $t2, 0 # Reset day that readed from file
    addi $s1, $s1, 1 # move to the next char in $s1
    lb $t1, ($s1)
    beq $t1, 10, newLine1 # if ($t0 == \n) jump to endPrint label
    j notDay1

# End day
newLine1:
    addi $s1, $s1, 1
    j findDay1

# print string notFound
notFoundDay1:
    la $a0, notFound
    li $v0, 4
    syscall
    j viewCalender
# print string outOfRang
outRange1:
	la $a0, outOfRange
	li $v0, 4
	syscall
	j viewCalender

# start slot day	
endSave:
     la $s3, slotDayBuffer # load address of slotDayBuffer in reg $s3
     j input_start_time
     
input_start_time:
	# print string
	la $a0, startAt # load address of startAt string in reg $a0
	li $v0, 4
	syscall # system call for print string
	
	# read start time
	li $v0, 5
	syscall # System call for read int number
	move $t8, $v0 # save start time of appointment in reg $t2
	
	blt $t8, 8, convert_startTo24 # branch if ($t2 < 8) to converSTo24

# To check if start time between (8AM-5PM)
check_valid_startTime:
	blt $t8, 8, error_start_interval # if ($t0 < 8) jump to errorDayInput label
	bgt $t8, 17, error_start_interval # if ($t0 > 17) jump to errorDayInput label
	j input_end_time

# To convert start time form 12-hour system to 24-hour system
convert_startTo24:
	addi $t8, $t8, 12
	j check_valid_startTime

# Print Error if start time not between (8AM-5PM)
error_start_interval:
	la $a0, errorMassage1 # load address of errorMassage1 string in reg $a0
	li $v0, 4
	syscall # system call for print string
	
	j input_start_time
	
# Ask user to enter end time of appointment		
input_end_time:
	# print string
	la $a0, endAt # load address of endAt string in reg $a0
	li $v0, 4
	syscall # system call for print string
	
	# read end time
	li $v0, 5
	syscall # system call for read int number
	move $t9, $v0 # save end time in reg $t3

	blt $t9, 8, conver_end_To24 # branch if ($t2 < 8) to converSTo24

# To check if end time between (8AM-5PM)
check_valid_endTime:
	blt $t9, 8, error_end_Interval # if ($t9 < 1) jump to errorDayInput label
	bgt $t9, 17, error_end_Interval # if ($t0 > 31) jump to errorDayInput label
	j check_interval

# To convert end time form 12-hour system to 24-hour system
conver_end_To24:
	addi $t9, $t9, 12
	j check_valid_endTime

# Print Error if end time not between (8AM-5PM)
error_end_Interval:
	la $a0, errorMassage1 # load address of errorMassage1 string in reg $a0
	li $v0, 4
	syscall # system call for print string
	j input_end_time

# To check if start time not equal end time and check start time less than end time
check_interval:
	beq $t8, $t9, notValid_Interval
	bgt $t8, $t9, notValid_Interval1
	la $t5, editSlot
	move $t6, $t5
	j printSlotDay

# print massage error if ($t2 == $t3 || $t2 > $t3)
notValid_Interval: 
	la $a0, errorMassage2 # load address of errorMassage2 string in reg $a0
	li $v0, 4
	syscall # system call for print string
	j input_start_time

# print error massage if start time > end time	
notValid_Interval1:
	la $a0, errorMassage3 # load address of errorMassage3 string in reg $a0
	li $v0, 4
	syscall # system call for print string
	j input_start_time
	
	
# print day in slot time
printSlotDay:	
	lb $t3, 0($s3) 
	beqz $t3, endPrintDay # if ($t3 == null) jump to endPrintDay label
	beq $t3, 44, skip # if ($t3 == ,) jump to skip label
    	beq $t3, 45, dash_space # if ($t3 == -) jump to dash_space label
    	beq $t3, 32, dash_space # if ($t3 == " ") jump to dash_space label
    	blt $t3, 48, notNumber  # branch if the character is less than '0'
    	bgt $t3, 57, notNumber  # branch if the character is greater than '9'
    	sub $t3, $t3, '0'  # convert from cahr to int number
    	mul $t4, $t4, 10
	add $t4, $t4, $t3
	addi $s3, $s3, 1
	j printSlotDay

skip:
	# print ','
	move $a0, $t3
	li $v0, 11
	syscall	# system call to print char
	
	addi $s3, $s3, 1 # increment buffer to the next index

	
	lb $t3, ($s3) # load value into buffer in $t3
	
	# print space
	move $a0, $t3
	li $v0, 11
	syscall # system call to print char
	
	addi $s3, $s3, 1 # increment buffer to the next index
	j printSlotDay
	
# End print slot day
endPrintDay:

	move $a0, $t6
	li $v0, 4
	syscall # system call to print string
	j viewCalender   

# print char
notNumber: 
	move $a0, $t3
	li $v0, 11
	syscall
	
	addi $s3, $s3, 1 # increment buffer to the next index
	j  printSlotDay

dash_space:
	blt $t4, 8, converterTo24 # if $t4 less than 8 jump to convertTo24 label
	blt $t4, $t8, printStart # if ($t4 < $t8 start time) jump to printStart label
	bgt $t4, $t9, printEnd # if ($t4 > $t9 end time) jump to printend label
	j print #else
	
# convert time to 24 hour system
converterTo24:	
	addi $t4, $t4, 12
	j dash_space

	
printStart:
	#print start time
	move $a0, $t8
	li $v0, 1
	syscall
	
	li $t4, 0 # reset hour reg
	
	#print '-' 	
	move $a0, $t3
	li $v0, 11
	syscall
	
	addi $s3, $s3, 1
	j printSlotDay

printEnd:
	#print start time
	move $a0, $t9
	li $v0, 1
	syscall
	
	li $t4, 0 # reset hour reg
	

	#print '-' 	
	move $a0, $t3
	li $v0, 11
	syscall
	
	addi $s3, $s3, 1 # increment buffer to the next index
	j printSlotDay

print:
	# system call to print char
	move $a0, $t4
	li $v0, 1
	syscall
	
	li $t4, 0 # reset hour
	
	# print '-'
	move $a0, $t3
	li $v0, 11
	syscall
	
	addi $s3, $s3, 1 # increment buffer to the next index
	j printSlotDay


###############################################END##################################################################################	####################
###############################################View Statistics##################################################################################	
#View Statistics.
viewStatistics: 
	li $t0, 0 # Count number of day
	li $t1, 0 # Count number of Lecture(L) in hour
	li $t2, 0 # Count number of office hour(OH) in hour
	li $t3, 0 # Count number of Meeting(M) in hour
	la $t4, FileDataInput # load address FileDataInput in $t4
	li $t6, 0 # start time of some appoinment
	li $t8, 0 # End time of some appoinment 
	li $t9, 0 # End time of some appoinment 
	
# To skip number of day and start from first appointment 	
skipDay:
	lb $t5, 0($t4)
	addi $t4, $t4, 1
	beq $t5, 32, takeStatistics_loop
	j skipDay

# Start take Statistics
takeStatistics_loop:
	lb $t5, 0($t4)
	beq $t5, 10, increment_counter # if ($t5 == \n) jump to increment_counter label
	beqz $t5, end_Loop # if ($t5 == null) jump to end_Loop label
	beq $t5, 45, saveStart # if ($t5 == -) jump to label saveStart
	beq $t5, 44, skipComa # if ($t5 == ',') jump to skipComa label
	beq $t5, 32, saveEnd # if ($t3 == " ") jump to dash_space label
	blt $t5, 48, notANumber  # branch if the character is less than '0'
    	bgt $t5, 57, notANumber  # branch if the character is greater than '9'
    	sub $t5, $t5, '0' # Convert $t5 from char to int
	mul $t8, $t8, 10
	add $t8, $t8, $t5 
	addi $t4, $t4, 1 # Increment to the next char in $t4 
	j takeStatistics_loop # jump to takeStatistics_loop label
	
# if char in $t5 == \n that mean we finished day and start in new day
increment_counter:
	addi $t0, $t0, 1 # Increment number of day counter
	addi $t4, $t4, 1 # Increment to the next char in $t4 
	j skipDay # jump to skipDay label

# To increment counter
end_Loop:
	addi $t4, $t4, 1 # Increment to the next char in $t4 
	j print_Statistics # jump to print_Statistics label
	
# Save start time of (L,OH,M)
saveStart:
	blt $t8, 8, convertStartTo_24 # if start time of L less than 8 jump to convertStartTo_24 label
	move $t6, $t8 # save start time in $t6
	addi $t4, $t4, 1 # Increment to the next char in $t4 
	li $t8, 0 # Reset $t8
	j takeStatistics_loop
	
# Save start time of (L,OH,M)
saveEnd:
	blt $t8, 8, convertEndTo_24 # if start time of L less than 8 jump to convertEndTo_24 label
	move $t7, $t8 # save end time in $t7
	addi $t4, $t4, 1 # Increment to the next char in $t4
	li $t8, 0 # Reset $t8
	j takeStatistics_loop
	
# to skip coma and space between appointment
skipComa:
	addi $t4, $t4, 2 # Increment to the next char in $t4 
	j takeStatistics_loop
	
# To check if char is OH , L , M
notANumber:
	addi $t4, $t4, 1 # Increment to the next char in $t4
	beq $t5, 'L', lecture # Branch if type is L
	beq $t5, 'O', officeHour # Branch if type is OH
	beq $t5, 'M', meeting # Branch if type is M

# convert start time for some appointment from 12 hour system to 24 hour system
convertStartTo_24:
	addi $t8, $t8, 12
	j saveStart
	
# convert end time for some appointment from 12 hour system to 24 hour system	
convertEndTo_24:
	addi $t8, $t8, 12
	j saveEnd
	
# save slot of L in counter lecture	
lecture:
	sub $t9, $t7, $t6 # subtract end time - start time and save output in reg $t9
	add $t1, $t1, $t9 # add $t1 + $t9 and save output in $t1
	addi $t4, $t4, 1 # Increment to the next char in $t4
	li $t6, 0 # resrt start time for appointment
	li $t7, 0 # reset end time for appointment
	j  takeStatistics_loop

# save slot of L in counter OH	
officeHour:
	sub $t9, $t7, $t6 # subtract end time - start time and save output in reg $t9
	add $t2, $t2, $t9 # add $t2 + $t9 and save output in $t2
	addi $t4, $t4, 2 # Increment to the next char in $t4
	li $t6, 0 # resrt start time for appointment
	li $t7, 0 # resrt end time for appointment
	j  takeStatistics_loop

# save slot of L in counter lecture M
meeting:
	sub $t9, $t7, $t6 # subtract end time - start time and save output in reg $t9
	add $t3, $t3, $t9 # add $t3 + $t9 and save output in $t3
	addi $t4, $t4, 1 # Increment to the next char in $t4
	li $t6, 0 # resrt start time for appointment
	li $t7, 0 # resrt end time for appointment
	j  takeStatistics_loop

print_Statistics:

	# print String
	la $a0, numOfD
	li $v0, 4
	syscall
	
	#print number of lecture as a int
	move $a0, $t0
	li $v0, 1
	syscall
	
	# print String
	la $a0, numOfL
	li $v0, 4
	syscall
	
	#print number of lecture as a int
	move $a0, $t1
	li $v0, 1
	syscall
	
	# print String
	la $a0, numOfOH
	li $v0, 4
	syscall
	
	#print number of OH as a int
	move $a0, $t2
	li $v0, 1
	syscall
	
	# print String
	la $a0, numOfM
	li $v0, 4
	syscall
	
	#print number of Meeting as a int
	move $a0, $t3
	li $v0, 1
	syscall
	


	# Print String
	la $a0, avgLecturePerDays # load address of avgLecturePerDays in $a0
	li $v0, 4
	syscall
	div $t1, $t0  # $t1 = $t1 / $t0 (total lectures / number of days)
   	mflo $t5      # Move quotient to $t5
    	mfhi $t6      # Move remainder to $t7
    	
    	# Print average number of lectures per day as an int
    	move $a0, $t5
    	li $v0, 1
    	syscall # system call to print int
	
	#print .
	la $a0, '.'
	li $v0, 11
	syscall # system call to print char
	
    	# Print remainder
   	move $a0, $t6
    	li $v0, 1
    	syscall # system call to print int
    	
	# Print String
	la $a0, L_div_OH
	li $v0, 4
	syscall # system call to print string
	
	# Calculate the ratio of lectures to office hours
    	div $t1, $t2  # $t5 = $t1 / $t2 (total lectures / total office hours)
    	mflo $t5      # Move quotient to $t5
	mfhi $t6      # Move remainder to $t6
	
	# Print average number of lectures per day as an int
    	move $a0, $t5
    	li $v0, 1
    	syscall # system call to print int
	 
	#print .
	la $a0, '.'
	li $v0, 11
	syscall # system call to print char
	
    	# Print remainder
   	move $a0, $t6
    	li $v0, 1
    	syscall # system call to print int
    	
	j mainMenu
###############################################END##################################################################################	
#Add a new appointment.
addNewAppointment:

# Ask user to enter number of day you want to add
dayInput:
	# print string
	la $a0, day # load address of day string in reg $a0
	li $v0, 4
	syscall # system call for print string
	
	# read day 
	li $v0, 5
	syscall # system call for read int number from user
	move $t0, $v0  # save day in reg $t0
	
	blt $t0, 1, errorDayInput # if ($t0 < 1) jump to errorDayInput label
	bgt $t0, 31, errorDayInput # if ($t0 > 31) jump to errorDayInput label
	j typeInput # jump to typeInput label

# if user enter day > 31 or day < 1 print error massage	
errorDayInput:
	la $a0, outOfRange # load address of outOfRang string in reg $a0
	li $v0, 4
	syscall # system call for print string
	j dayInput # jump to dayInput label to ask user enter a valid day

# Ask user to enter type of appointment (OH,L,M) you need to add it 	
typeInput:
	# print string
	la $a0, type # load address of type string in reg $a0
	li $v0, 4
	syscall # system call for print string
	
	# read type
	la $a0, inputType # load address of inputType buffer in reg $a0
	li $a1, 4
	li $v0, 8
	syscall # system call to read string from user
	move $t1, $a0 # save type of appointment in reg $t1
	j startTimeInput # jump to startTimeInput label


typeInvalid:
	la $a0, invalidType # load address of invalidType string in reg $a0
	li $v0, 4
	syscall # system call for print string
	j typeInput

# Ask user to enter start time of appointment	
startTimeInput:
	# print string
	la $a0, startAt # load address of startAt string in reg $a0
	li $v0, 4
	syscall # system call for print string
	
	# read start time
	li $v0, 5
	syscall # System call for read int number
	move $t2, $v0 # save start time of appointment in reg $t2
	
	blt $t2, 8, converSTo24 # branch if ($t2 < 8) to converSTo24

# To check if start time between (8AM-5PM)
checkValidStartTime:
	blt $t2, 8, errorStartInterval # if ($t0 < 8) jump to errorDayInput label
	bgt $t2, 17, errorStartInterval # if ($t0 > 17) jump to errorDayInput label
	j endTimeInput

# To convert start time form 12-hour system to 24-hour system
converSTo24:
	addi $t2, $t2, 12
	j checkValidStartTime

# Print Error if start time not between (8AM-5PM)
errorStartInterval:
	la $a0, errorMassage1 # load address of errorMassage1 string in reg $a0
	li $v0, 4
	syscall # system call for print string
	
	j startTimeInput
	
# Ask user to enter end time of appointment		
endTimeInput:
	# print string
	la $a0, endAt # load address of endAt string in reg $a0
	li $v0, 4
	syscall # system call for print string
	
	# read end time
	li $v0, 5
	syscall # system call for read int number
	move $t3, $v0 # save end time in reg $t3

	blt $t3 , 8, converETo24 # branch if ($t2 < 8) to converSTo24

# To check if end time between (8AM-5PM)
checkValidEndTime:
	blt $t3, 8, errorEndInterval # if ($t0 < 1) jump to errorDayInput label
	bgt $t3, 17, errorEndInterval # if ($t0 > 31) jump to errorDayInput label
	j checkInterval

# To convert end time form 12-hour system to 24-hour system
converETo24:
	addi $t3, $t3, 12
	j checkValidEndTime

# Print Error if end time not between (8AM-5PM)
errorEndInterval:
	la $a0, errorMassage1 # load address of errorMassage1 string in reg $a0
	li $v0, 4
	syscall # system call for print string
	j endTimeInput

# To check if start time not equal end time and check start time less than end time
checkInterval:
	beq $t2, $t3, notValidInterval
	bgt $t2, $t3, notValidInterval1
	j add_loop

# print massage error if ($t2 == $t3 || $t2 > $t3)
notValidInterval: 
	la $a0, errorMassage2 # load address of errorMassage2 string in reg $a0
	li $v0, 4
	syscall # system call for print string
	j startTimeInput

# print error massage if start time > end time	
notValidInterval1:
	la $a0, errorMassage3 # load address of errorMassage3 string in reg $a0
	li $v0, 4
	syscall # system call for print string
	j startTimeInput
	
# start add loop	
add_loop: 
	la $a0, FileDataInput # load address of FileDataInput buffer in reg $a0
	li $v1, 0 # save day readed form buffer
	li $t4, 0 # counter index
	li $t6, 0 # save start time appointment
	li $t7, 0 # save end time appointment
	li $t8, 0
	
# Search of day that user entered it.
searchDay_loop:
	lb $t5, 0($a0)
	beqz $t5, not_Exist_Day # branch if ($t5 == null) to not_Exist_Day label
	beq $t5, 58, check_day # branch if ($t5 == :) to check_day label
	sub $t5, $t5, '0'
	mul $v1, $v1, 10
	add $v1, $v1, $t5
	addi $a0, $a0, 1
	addi $t4, $t4, 1
	j searchDay_loop

# check if value of day in reg $v1 is equal value of day that user enter it
check_day:
	beq $v1, $t0, Is_Day # if ($v1 == $t0) jump to Is_Day label
	li $v1, 0
	j Not_Day

# move to the next day		
Not_Day:
	addi $a0, $a0, 1 # increment index in buffer
	addi $t4, $t4, 1 # increment counter 
	
	lb $t5,	($a0)
	beq $t5, 10, New_Line # if ($t5 == \n) jump to New_Line label
	j Not_Day

# end day
New_Line: 
	addi $a0, $a0, 1
	addi $t4, $t4, 1
	j searchDay_loop

# we find day that user enter it
Is_Day:
	addi $a0, $a0, 2
	addi $t4, $t4, 2
	li $t5,0
	li $t6,0
	li $t7,0
	li $t8,0
	li $t9,0
# save start time for appointments in day	
SaveStartTime:
	lb $t5, ($a0)
	beq $t5, 45, SaveSecondTime #if ($t1 == -) jump to saveSecondTime label
	sub $t5, $t5, '0' # convert char to int number
	mul $t8, $t8, 10
	add $t8, $t8, $t5
	addi $a0, $a0, 1 # increment index in $s1 buffer
	addi $t4, $t4, 1 # increment counter
	j SaveStartTime
	
# save end time for appointments in day		
SaveSecondTime:
	li $t5, 0
	addi $a0, $a0, 1 # increment index in $s1 buffer
	addi $t4, $t4, 1
	lb $t5, ($a0)
	beq $t5, 32, check_24hour # if ($t1 == space) jump to saveType label
	sub $t5, $t5, '0'
	mul $t9, $t9, 10
	add $t9, $t9, $t5
	j SaveSecondTime

# check if start and end time in 24-hour system
check_24hour:
	blt $t8, 8, ConvertStart
	blt $t9, 8, ConvertEnd
	j CheckSecondInterval

# convert start time to 24-hour system	
ConvertStart:
	addi $t8, $t8, 12
	j check_24hour
	
# convert end time to 24-hour system	
ConvertEnd:
	addi $t9, $t9, 12
	j check_24hour

# check if add valid	
check:
	 bge $t2, $t8, CheckSecondInterval
	 j nextAppointmnet
CheckSecondInterval:
        # Check if start time of the first interval is after the end time of the second interval
        blt $t2, $t9, notPermissible
        j nextAppointmnet
# go to next appointment to check it
nextAppointmnet:
	li $t8, 0
	li $t9, 0
	addi $t4, $t4, 1
	addi $a0, $a0, 1
	lb $t5, ($a0)
	beqz $t5, permissible # if ($t5 == null) jump to permissible label
	beq $t5, 10, permissible #  if ($t5 == \n) jump to permissible label
	beq $t5, 32, jump_NextAppointmnet #  if ($t5 == " ") jump to jump_NextAppointmnet label
	j nextAppointmnet

jump_NextAppointmnet:
	addi $t4, $t4, 1
	addi $a0, $a0, 1
	j SaveStartTime

# start add 
permissible:
	la $t6, FileDataAdd
	la $t7, FileDataInput
	li $t8, 0 
	j add_appointment

# save data from start to position that we need to add it in buffer FileDataAdd
add_appointment:
	lb $t5, 0($t7)
	sb $t5, 0($t6)
	addi $t6, $t6, 1
	addi $t7, $t7, 1
	addi $t8, $t8, 1
	beq $t8, $t4, endAdd1
	j add_appointment


endAdd1:
	j print_coma

# print ,
print_coma:
	la $t8, coma
	lb $t9, 0($t8)
	sb $t9, ($t6)
	addi $t6, $t6, 1
	j print_space
print_space:
	la $t8, space
	lb $t9, 0($t8)
	sb $t9, ($t6)
	addi $t6, $t6, 1
	j print_Fnumber

print_Fnumber:
	bgt $t2, 9, convert2Str
	add $t2, $t2, '0'
	sb $t2, ($t6)
	addi $t6, $t6, 1
	j print_dash
	
print_Fnumber1:
	j print_dash

print_dash:
	la $t8, dash
	lb $t9, 0($t8)
	sb $t9, ($t6)
	addi $t6, $t6, 1
	j print_Snumber

print_Snumber:	
	bgt $t3, 9, convert2str
	add $t3, $t3, '0'
	sb $t3, ($t6)
	addi $t6, $t6, 1
	j print_space1
	
print_Snumber1:
	j print_space1

print_space1:
	la $t8, space
	lb $t9, 0($t8)
	sb $t9, ($t6)
	addi $t6, $t6, 1
	la $t8, inputType
	j print_type

print_type:
	lb $t9, 0($t8)
	addi $t8, $t8, 1
	beqz $t9, endAdd2
	sb $t9, ($t6)
	addi $t6, $t6, 1
	j print_type
		
endAdd2: 
	sb $t5, 0($t6)
	addi $t6, $t6, 1
	addi $t7, $t7, 1
	lb $t5, 0($t7)
	beqz $t5, endAdd
	j endAdd2
endAdd:
	la $t0, FileDataInput
	la $t1, FileDataAdd
	li $t2, 1024
	j copy_reset

copy_reset:
	lb $t3, 0($t1)
	sb $t3, 0($t0)
	sb $0, 0($t1)
	addi $t0, $t0, 1
	addi $t1, $t1, 1
	subi $t2, $t2, 1
	beqz $t2, save_File
	j copy_reset

save_File:
	li $v0, 13         
   	la $a0, FileName   
    	li $a1, 1        # Open the file in append mode (O_WRONLY | O_CREAT | O_APPEND)
    	li $a2, 0         # File permission (not used when opening in append mode)
    	syscall
   	move $s1, $v0
    	li $v0, 15
    	
    	# Write data in file
    	la $a1, FileDataInput
    	li $a2, 1024
    	move $a0, $s1
    	syscall
    	
    	# Close the file
        li      $v0, 16                 # system call for close file
        move    $a0, $t0                # file descriptor
        syscall
	j mainMenu
conv12to24:
	addi $t2, $t2, 12
	j print_Fnumber
conv12To24:
	addi $t3, $t3, 12
	j print_Snumber	
notPermissible:
	la $t0, NotPermissible
	move $a0, $t0
	li $v0, 4
	syscall
	j mainMenu

convert2str:

	li $t5, 10
	divu $t3, $t5
	mflo $t3
	mfhi $t5
	
	add $t3, $t3, '0'
	sb $t3, ($t6)
	addi $t6, $t6, 1
	
	add $t5, $t5, '0'
	sb $t5, ($t6)
	addi $t6, $t6, 1
	j print_Snumber1

convert2Str:
	li $t5, 10
	divu $t2, $t5
	mflo $t2
	mfhi $t5
	
	add $t2, $t2, '0'
	sb $t2, ($t6)
	addi $t6, $t6, 1
	
	add $t5, $t5, '0'
	sb $t5, ($t6)
	addi $t6, $t6, 1
	j print_Fnumber1
########################################################################################################################################
# if day is not include in file we need to add it then add appointment into 
not_Exist_Day:
	la $t6, FileDataAdd
	la $t7, FileDataInput
	li $t8, 0 
	j addInLast
	
addInLast:
	lb $t5, 0($t7)
	beqz $t5,stop
	sb $t5, 0($t6)
	addi $t6, $t6, 1
	addi $t7, $t7, 1
	j addInLast
stop:
	j print_newline1
print_newline1:
	la $t9, 10
	sb $t9, ($t6)
	addi $t6, $t6, 1
	j print_day1
	
print_day1:
	bgt $t0, 9, convertDay2Str
	add $t0, $t0, '0'
	sb $t0, ($t6)
	addi $t6, $t6, 1
	j print_n
	
print_day2:
	j print_n
	
print_n:
	la $t8, n
	lb $t9, 0($t8)
	sb $t9, ($t6)
	addi $t6, $t6, 1
	j print_space2

print_space2:
	la $t8, space
	lb $t9, 0($t8)
	sb $t9, ($t6)
	addi $t6, $t6, 1
	j print_Fnumber2

print_Fnumber2:
	bgt $t2, 9, convert2_Str
	add $t2, $t2, '0'
	sb $t2, ($t6)
	addi $t6, $t6, 1
	j print_dash1
print_Fnumber3:
	j print_dash1

print_dash1:
	la $t8, dash
	lb $t9, 0($t8)
	sb $t9, ($t6)
	addi $t6, $t6, 1
	j print_Snumber2

print_Snumber2:	
	bgt $t3, 9, convert2_str
	add $t3, $t3, '0'
	sb $t3, ($t6)
	addi $t6, $t6, 1
	j print_space2
	
print_Snumber3:
	j print_space3

print_space3:
	la $t8, space
	lb $t9, 0($t8)
	sb $t9, ($t6)
	addi $t6, $t6, 1
	la $t8, inputType
	j print_type1

print_type1:
	lb $t9, 0($t8)
	addi $t8, $t8, 1
	beqz $t9, EndAdd
	sb $t9, ($t6)
	addi $t6, $t6, 1
	j print_type1

EndAdd:
	la $t0, FileDataInput
	la $t1, FileDataAdd
	li $t2, 1024
	j copy_reset1

copy_reset1:
	lb $t3, 0($t1)
	sb $t3, 0($t0)
	sb $0, 0($t1)
	addi $t0, $t0, 1
	addi $t1, $t1, 1
	subi $t2, $t2, 1
	beqz $t2, save_File1
	j copy_reset1

save_File1:
	li $v0, 13         
   	la $a0, FileName   
    	li $a1, 1        # Open the file in append mode (O_WRONLY | O_CREAT | O_APPEND)
    	li $a2, 0         # File permission (not used when opening in append mode)
    	syscall
   	move $s1, $v0
    	li $v0, 15
    	
    	# Write data in file
    	la $a1, FileDataInput
    	li $a2, 1024
    	move $a0, $s1
    	syscall
    	
    	# Close the file
        li      $v0, 16                 # system call for close file
        move    $a0, $t0                # file descriptor
        syscall
	j mainMenu
conv12to_24:
	addi $t2, $t2, 12
	j print_Fnumber2
conv12To_24:
	addi $t3, $t3, 12
	j print_Snumber2	
notPermissible1:
	la $t0, NotPermissible
	move $a0, $t0
	li $v0, 4
	syscall
	j mainMenu

convert2_str:

	li $t5, 10
	divu $t3, $t5
	mflo $t3
	mfhi $t5
	
	add $t3, $t3, '0'
	sb $t3, ($t6)
	addi $t6, $t6, 1
	
	#beqz $t5, print_Snumber3
	
	add $t5, $t5, '0'
	sb $t5, ($t6)
	addi $t6, $t6, 1
	j print_Snumber3

convert2_Str:
	li $t5, 10
	divu $t2, $t5
	mflo $t2
	mfhi $t5
	
	add $t2, $t2, '0'
	sb $t2, ($t6)
	addi $t6, $t6, 1
	
	#beqz $t5, print_Snumber3
	
	add $t5, $t5, '0'
	sb $t5, ($t6)
	addi $t6, $t6, 1
	j print_Fnumber3

convertDay2Str:
	li $t5, 10
	divu $t0, $t5
	mflo $t0
	mfhi $t5
	
	add $t0, $t0, '0'
	sb $t0, ($t6)
	addi $t6, $t6, 1
	
	#beqz $t5, print_day1
	
	add $t5, $t5, '0'
	sb $t5, ($t6)
	addi $t6, $t6, 1
	j print_day2
############################################################################################################################################
#Delete an appointment.
deleteAppointment:
	la $s1, FileDataInput
	li $t8, 0 # save start time in appointment
	li $t9, 0 # save end time in appointment
	li $v1, 0 # counter
# Ask user to enter number of day you want to delete
DayInput:
	# print string
	la $a0, deletedDay # load address of deletedDay string in reg $a0
	li $v0, 4
	syscall # system call for print string
	
	# read day 
	li $v0, 5
	syscall # system call for read int number from user
	move $t0, $v0  # save day in reg $t0
	
	move $a3, $t0
	
	blt $t0, 1, ErrorDayInput # if ($t0 < 1) jump to errorDayInput label
	bgt $t0, 31, ErrorDayInput # if ($t0 > 31) jump to errorDayInput label
	j findDay_loop # jump to typeInput label

# if user enter day > 31 or day < 1 print error massage	
ErrorDayInput:
	la $a0, outOfRange # load address of outOfRang string in reg $a0
	li $v0, 4
	syscall # system call for print string
	j DayInput # jump to dayInput label to ask user enter a valid day
	
findDay_loop:
	lb $t1, 0($s1)
	beqz $t1, NotFoundDay1 # if ($t1 == null) jump to notFoundDay label
	beq $t1, 58, CheckDay1 # if ($t1 == :) jump to checkDay label
	sub $t1, $t1, '0' # conver $t1 from char to number
	mul $t2, $t2, 10
	add $t2, $t2, $t1
	addi $s1, $s1, 1 # move to the next char in $s1
	addi $v1, $v1, 1
	j findDay_loop
	
# check if number readed from file equal input day from user	
CheckDay1:
	addi $s1, $s1, 2
	addi $v1, $v1, 2
   	beq $t0, $t2, Is_Day1
   	j NotDay1

# Skip to the next day 
NotDay1:
    li $t2, 0 # Reset day that readed from file
    addi $s1, $s1, 1 # move to the next char in $s1
    addi $v1, $v1, 1
    lb $t1, ($s1)
    beq $t1, 10, NewLine1 # if ($t0 == \n) jump to endPrint label
    j NotDay1

# End day
NewLine1:
    addi $s1, $s1, 1
    addi $v1, $v1, 1
    j findDay_loop
    
# print string notFound
NotFoundDay1:
    la $a0, notFound
    li $v0, 4
    syscall
    j mainMenu	
        	 	
# we find day
Is_Day1:
	j TypeInput
# Ask user to enter type of appointment (OH,L,M) you need to add it 	
TypeInput:
	# print string
	la $a0, type # load address of type string in reg $a0
	li $v0, 4
	syscall # system call for print string
	
	li $v0, 12
	syscall
	move $t2, $v0
	
	li $v0, 12
	syscall
	
	j sTimeInput # jump to startTimeInput label
	
TypeInvalid:
	la $a0, invalidType # load address of invalidType string in reg $a0
	li $v0, 4
	syscall # system call for print string
	j TypeInput
	
# Ask user to enter start time of appointment	
sTimeInput:
	# print string
	la $a0, startAt # load address of startAt string in reg $a0
	li $v0, 4
	syscall # system call for print string
	
	# read start time
	li $v0, 5
	syscall # System call for read int number
	move $t3, $v0 # save start time of appointment in reg $t3
	
	blt $t3, 8, converSTo_24 # branch if ($t2 < 8) to converSTo_24

# To check if start time between (8AM-5PM)
CheckValidSTime:
	blt $t3, 8, errorSInterval # if ($t3 < 1) jump to errorDayInput label
	bgt $t3, 17, errorSInterval # if ($t3 > 31) jump to errorDayInput label
	j eTimeInput

# To convert start time form 12-hour system to 24-hour system
converSTo_24:
	addi $t3, $t3, 12
	j CheckValidSTime

# Print Error if start time not between (8AM-5PM)
errorSInterval:
	la $a0, errorMassage1 # load address of errorMassage1 string in reg $a0
	li $v0, 4
	syscall # system call for print string
	j sTimeInput

# Ask user to enter end time of appointment		
eTimeInput:
	# print string
	la $a0, endAt # load address of endAt string in reg $a0
	li $v0, 4
	syscall # system call for print string
	
	# read end time
	li $v0, 5
	syscall # system call for read int number
	move $t4, $v0 # save end time in reg $t4

	blt $t4, 8, converETo_24 # branch if ($t4 < 8) to converSTo24

# To check if end time between (8AM-5PM)
CheckValidETime:
	blt $t4, 8, errorEInterval # if ($t4 < 1) jump to errorDayInput label
	bgt $t4, 17, errorEInterval # if ($t4 > 31) jump to errorDayInput label
	j CheckInterval

# To convert end time form 12-hour system to 24-hour system
converETo_24:
	addi $t4, $t4, 12
	j CheckValidETime

# Print Error if end time not between (8AM-5PM)
errorEInterval:
	la $a0, errorMassage1 # load address of errorMassage1 string in reg $a0
	li $v0, 4
	syscall # system call for print string
	j eTimeInput

# To check if start time not equal end time and check start time less than end time
CheckInterval:
	beq $t3, $t4, NotValidInterval
	bgt $t3, $t4, NotValidInterval1
	j delete_loop

# print massage error if ($t2 == $t3 || $t2 > $t3)
NotValidInterval: 
	la $a0, errorMassage2 # load address of errorMassage2 string in reg $a0
	li $v0, 4
	syscall # system call for print string
	j sTimeInput

# print error massage if start time > end time	
NotValidInterval1:
	la $a0, errorMassage3 # load address of errorMassage3 string in reg $a0
	li $v0, 4
	syscall # system call for print string
	j sTimeInput

# start search of appointment to deleted	
delete_loop:
	la $t7, TypeBuffer1
	li $t8, 0 # start time from file
	li $t9, 0 # end time form file
	li $t0, 0 # counter number of appointment in day
	beq $t1, 10, notFoundAppointment # if ($t1 == \n) jump to notFoundAppointment label
	beqz $t1, notFoundAppointment # if ($t1 == null) jump to notFoundAppointment label
	
# save start time for appointments in day	
saveStartTime:
	lb $t1, ($s1)
	beq $t1, 45, saveSecondTime #if ($t1 == -) jump to saveSecondTime label
	sub $t1, $t1, '0' # convert char to int number
	mul $t8, $t8, 10
	add $t8, $t8, $t1
	addi $s1, $s1, 1 # increment index in $s1 buffer
	addi $v1, $v1, 1 # increment counter
	j saveStartTime
	
# save end time for appointments in day		
saveSecondTime:
	li $t1, 0
	addi $s1, $s1, 1 # increment index in $s1 buffer
	addi $v1, $v1, 1
	lb $t1, ($s1)
	beq $t1, 32, saveType # if ($t1 == space) jump to saveType label
	sub $t1, $t1, '0'
	mul $t9, $t9, 10
	add $t9, $t9, $t1
	j saveSecondTime

# save type for appointments in day			
saveType:
	addi $s1, $s1, 1
	addi $v1, $v1, 1
	lb $t1, ($s1)
	beq $t1, 44, checkAppointmentE # if ($t1 == ',') jump to checkAppointmentE label
	beq $t1, 10, checkAppointment # if ($t1 == \n) jump to checkAppointment label
	beqz $t1, checkAppointment # if ($t1 == null) jump to checkAppointment label
	sb $t1, 0($t7) # store $t1 in $t7
	addi $t7, $t7, 1
	j saveType

checkAppointmentE:
	li $t0, 1  # mean this day have more than one appointment
# check if this appointment that readed form file in some day that equal appointment readed from user
checkAppointment:
	blt $t8, 8, convert4 # $t8 in 12-hour system jump to convert4
	blt $t9, 8 convert5 # $t8 in 12-hour system jump to convert5
	la $t5, TypeBuffer1
	lb $t6, 0($t5)
	bne $t8, $t3, notAppointment # if start time form file != start time from user jump to notAppointment label
	bne $t9, $t4, notAppointment # if end time form file != end time from user jump to notAppointment label
	bne $t6, $t2, notAppointment # if type form file != type from user jump to notAppointment label
	j isAppointment

# convert start appointment to 24-hour system	
convert4:
	addi $t8, $t8, 12
	j checkAppointment

# convert start appointment to 24-hour system		
convert5: 
	addi $t9, $t9, 12
	j checkAppointment

# move to next appointment	
notAppointment:
	addi $s1, $s1, 2
	addi $v1, $v1, 2
	j delete_loop

# rutern to the start time of this appointment
isAppointment:
	sub $s1, $s1, 1
	sub $v1, $v1, 1
	lb $t1, ($s1)
	beq $t1, 44, delete # if ($t1 == ',') jump to delete label
	beq $t1, 58, checkHaveOneAppointment # if ($t1 == ':') jump to delete label
	j isAppointment

# To check if day have one or more one appointment
checkHaveOneAppointment:
	beq $t0, 1, delete # if day have more than one appointment jump to delete label
	bgt $a3, 9, twoDigit # check if day one or two digit
	sub $v1, $v1, 2 # decrement counter by 2
	j delete
twoDigit:
	sub $v1, $v1, 3
	j delete	
# delete appointment	
delete:
	la $t0, FileDataDelete
	la $t1, FileDataInput
	li $t2, 0 
	j delete_appointment


delete_appointment:
	beq $t2, $v1, end1
	lb $t3, 0($t1)
	sb $t3, 0($t0)
	addi $t1, $t1, 1
	addi $t0, $t0, 1
	addi $t2, $t2, 1
	j delete_appointment

end1:
	addi $t1, $t1, 1
	lb $t3, ($t1)
	beq $t3, 44, end2
	beq $t3, 10, end2
	beqz $t3, end2
	j end1

end2: 
	sb $t3, ($t0)
	addi $t1, $t1, 1
	addi $t0, $t0, 1
	lb $t3, ($t1)
	beqz $t3, endDelete
	j end2
	
endDelete:
	la $t0, FileDataInput
	la $t1, FileDataDelete
	li $t2, 1024
	j copy_and_reset

copy_and_reset:

	lb $t3, 0($t1)
	sb $t3, 0($t0)
	sb $0, 0($t1)
	addi $t0, $t0, 1
	addi $t1, $t1, 1
	subi $t2, $t2, 1
	beqz $t2, saveInFile
	j copy_and_reset

saveInFile:
	li $v0, 13         
   	la $a0, FileName   
    	li $a1, 1        # Open the file in append mode (O_WRONLY | O_CREAT | O_APPEND)
    	li $a2, 0         # File permission (not used when opening in append mode)
    	syscall
   	move $s1, $v0
    	li $v0, 15
    	
    	# Write data in file
    	la $a1, FileDataInput
    	li $a2, 1024
    	move $a0, $s1
    	syscall
    	
    	# Close the file
        li      $v0, 16                 # system call for close file
        move    $a0, $t0                # file descriptor
        syscall
        
        # print string massage
	la $a0, isDelete
	li $v0, 4
	syscall
	j mainMenu

# print massage this appointment not in this day to delete it
notFoundAppointment:
	la $a0, appointmentNotFound
	li $v0, 4
	syscall # system call for print string
	li $v1,0
	j mainMenu	
############################################################################################################################################
# Selction not between (1-5)
Error:
	#print Error Massage in screen
    	la $a0, ErrorMassage # load address of ErrorMassage string in reg $a0
    	li $v0, 4
    	syscall # system call to print string
    	j mainMenu #jump to main menu
Error1:
	#print Error Massage in screen
	li $v0, 4
    	la $a0, ErrorMassage # load address of ErrorMassage string in reg $a0
    	syscall # system call to print string
    	j viewCalender #jump to main menu


# Exit Program
ExitProgram:
	#Exit Program
	li $v0, 10
	syscall 
	