program CelConverter
    implicit none

    real :: TempFar
    real :: TempCel

    write(*,*) "What is your temperature in Fahrenheit? :"
    read(*,*) TempFar
    !Celsius = (Fahrenheit-32) * 5/9
    TempCel = (TempFar-32) * (5.0/9)
    print*,"Your temperature in Celsius :",TempCel
end program
