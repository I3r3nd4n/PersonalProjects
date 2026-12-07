program CelConverterV2

    use, intrinsic :: iso_fortran_env, only: dp => real64

    implicit none

    real(dp) :: Fahrenheit
    real(dp) :: Celsius

    write(*,*) "Your Temperature in Fahrenheit is : "
    read(*,*) Fahrenheit
    Celsius = (Fahrenheit-32.0_dp) * (5.0_dp/9.0_dp)
    print*,"Your Temperature in Celsius is :",Celsius
    if(Celsius < 0.0_dp)then
        print*,"Below freezing try to stay inside"
    else if(Celsius < 20.0_dp)then
        print*,"Cold, wear warm clothes"
    else if(Celsius < 30.0_dp)then
        print*,"It's nice out have fun!"
    else
        print*,"Hot out! Drink lots of water!"
    end if
end program
