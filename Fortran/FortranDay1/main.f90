program circleArea
    ! comments are cool! ! !

    ! declarations always first like declaration of independence
    integer(kind=8) :: radius
    real :: pi = 3.1456
    real :: area
    real :: circumference
    real :: sphere

    write(*,*)"Give us an int boi : "
    read(*,*) radius

    if(radius .gt. 5) then
        print*,"big bucks brother"
    end if
    if(radius .lt. 5) then
        print*,"welcome to the g leagues dude"
    end if
    area = pi * radius**2
    circumference = pi * radius * 2
    sphere = (4.0/3.0) * pi * radius**3
    print*,"area : ",area,"circumference : ",circumference,"Volume : ",sphere
end program
