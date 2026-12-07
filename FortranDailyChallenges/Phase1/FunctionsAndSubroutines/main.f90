
program MagicalAmountFinder
    use, intrinsic :: iso_fortran_env, only : bp => real64
    implicit none

    real(bp) , dimension(8) :: dataPoints = [5.0_bp,7.0_bp,8.0_bp,9.0_bp,5.0_bp,4.0_bp,3.0_bp,2.0_bp]
    real(bp) :: magicalPoint = 5.0_bp
    integer :: totalMatches

    call findMagicalPoint(dataPoints, magicalPoint, totalMatches)
    print*,"Total amount of ",magicalPoint," is ",totalMatches


    contains
        subroutine findMagicalPoint(dPs,mP,amount)

            real(bp) , dimension(:), intent(in) :: dPs
            real(bp) ,               intent(in) :: mP
            integer ,               intent(out) :: amount

            integer :: i

            amount = 0
            do i = 1, size(dPs)
                if (dPs(i) == mP) then
                    amount = amount + 1
                end if
            end do



        end subroutine findMagicalPoint

end program

