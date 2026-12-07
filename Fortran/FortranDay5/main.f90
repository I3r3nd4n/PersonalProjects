
program hello
    implicit none
    real :: P = 0
    real :: K = 0
    real :: R = 0
    real :: n = 0
    real :: V = 0
    real :: choice
    write(*,*) "DO you want to find V or moles (1. V, 2. n)"
    read(*,*) choice
    if(choice .eq. 1)then
        print*,"hello"


end program

