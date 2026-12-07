program pizza
    real :: tax = 1.06
    real :: med = 1.25
    real :: lrg = 1.5
    real :: total = 0
    integer :: choice
    integer :: choicePizza
    integer :: pinepizzacost = 13
    integer :: pepppizzacost = 14
    integer :: plinpizzacost = 12
    logical :: ordering = .TRUE.
    do while(ordering)
        write(*,*) "Which pizza do you want to order"
        read(*,*) choicePizza
        if(choicePizza .eq. 1) then
            write(*,*) "Which size"
            read(*,*) choice
            if(choice .eq. 1)then
                total = total + pinepizzacost
            end if
            if(choice .eq. 2)then
                total = total + pinepizzacost * med
            end if
            if(choice .eq. 3)then
                total = total + pinepizzacost * lrg
            end if
        end if
        if(choicePizza .eq. 2) then
            write(*,*) "Which size"
            read(*,*) choice
            if(choice .eq. 1)then
                total = total + pepppizzacost
            end if
            if(choice .eq. 2)then
                total = total + pepppizzacost * med
            end if
            if(choice .eq. 3)then
                total = total + pepppizzacost * lrg
            end if
        end if
        if(choicePizza .eq. 3) then
            write(*,*) "Which size"
            read(*,*) choice
            if(choice .eq. 1)then
                total = total + plinpizzacost
            end if
            if(choice .eq. 2)then
                total = total + plinpizzacost * med
            end if
            if(choice .eq. 3)then
                total = total + plinpizzacost * lrg
            end if
        end if
        if(choicePizza .eq. 0)then
            ordering = .FALSE.
        end if
    end do
    total = total * tax
    print*,"total :", total
end program
