program geometryMath
    real :: length
    real :: pi = 3.1456
    integer :: choice
    real :: Perimeter
    real :: area
    real :: surface_area
    real :: volume

    write(*,*) "The length of your shape is : "
    read(*,*) length
    write(*,*) "Do you want to make (square/cube 1.) (circle/sphere 2.)"
    read(*,*) choice
    if(choice .eq. 1) then
        Perimeter = length * 4
        area = length * length
        surface_area = area * 6
        volume = area * length
    end if
    if(choice .eq. 2) then
        Perimeter = length * pi
        area = (length / 2.0)**2 * pi
        surface_area = 0
        volume = (4.0/3.0) * pi * (length / 2.0)**3
    end if
    print*,"Perimeter : ",Perimeter,"Area : ",Area,"Surface Area : ",surface_area,"Volume : ",volume
end program
