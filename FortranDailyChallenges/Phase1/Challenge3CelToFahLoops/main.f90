program CelToFahV3
    use, intrinsic :: iso_fortran_env, only : bp => real64
    implicit none

    real(bp) :: fahrenheit
    real(bp) :: celsius
    character(len=50) :: message
    integer :: choice
    real(bp) :: Cstart
    real(bp) :: Cend
    real(bp) :: Cstep
    do
        write(*,*) "type start value"
        read(*,*) Cstart
        write(*,*) "type end value"
        read(*,*) Cend
        write(*,*) "type step value"
        read(*,*) Cstep
        fahrenheit = Cstart
        do while(fahrenheit <= Cend)
            celsius = (fahrenheit-32.0_bp)*(5.0_bp/9.0_bp)
            if(Celsius < 0.0_bp)then
                message = "Below freezing try to stay inside"
            else if(Celsius < 20.0_bp)then
                message = "Cold, wear warm clothes"
            else if(Celsius < 30.0_bp)then
                message = "It's nice out have fun!"
            else
                message = "Hot out! Drink lots of water!"
            end if
            print*,"Fahrenheit :",fahrenheit,"Celsius : ",celsius,"Message : ",message
            fahrenheit = fahrenheit + Cstep
        end do
        write(*,*) "type '0' to quit"
        read(*,*) choice
        if(choice .eq. 0)then
            exit
        end if
    end do
end program
