program betterVectorMath
    use, intrinsic :: iso_fortran_env , only : bp => real64
    implicit none

    real(bp), dimension(3) :: myVector = [4.1_bp,3.87_bp,9.4_bp]

    real(bp), dimension(3) :: myVectorA = [2.1_bp,7.6_bp,5.4_bp]
    real(bp), dimension(3) :: myVectorB = [8.3_bp,4.3_bp,1.8_bp]

    real(bp) :: MagVal
    real(bp), dimension(3) :: myNormalizedVector
    real(bp), dimension(3) :: myVectorsCrossProduct

    MagVal = Magnitude(myVector)
    call Normalize(myVector,myNormalizedVector)
    call CrossProduct(myVectorA,myVectorB,myVectorsCrossProduct)

    print*,"Magnitude of ",myVector, " is : ",MagVal
    print*,"Normalized Vector of ",myVector, " is : ",myNormalizedVector
    print*,"CrossProduct Vector of ",myVectorA," & ",myVectorB," is : ",myVectorsCrossProduct

    contains

        function Magnitude(myVec)
            real(bp), dimension(:), intent(in) :: myVec
            real(bp) :: Magnitude

            Magnitude = (sqrt(dot_product(myVec, myVec)))
        end function

        subroutine Normalize(myVec,myNorm)
            real(bp), dimension(:), intent(in) :: myVec
            real(bp), dimension(:), intent(out) :: myNorm

            myNorm = myVec/Magnitude(myVec)

        end subroutine Normalize

        subroutine CrossProduct(vA,vB,Vp)
            real(bp), dimension(:), intent(in) :: vA
            real(bp), dimension(:), intent(in) :: vB
            real(bp), dimension(:), intent(out) :: Vp

            Vp(1) = vA(2)*vB(3) - vA(3)*vB(2)
            Vp(2) = vA(3)*vB(1) - vA(1)*vB(3)
            Vp(3) = vA(1)*vB(2) - vA(2)*vB(1)

        end subroutine CrossProduct
end program
