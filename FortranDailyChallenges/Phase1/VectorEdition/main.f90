program VectorMath
    use, intrinsic :: iso_fortran_env , only : dp => real64
    implicit none

    real(dp), dimension(3) :: vec1, vec2
    real(dp), dimension(3) :: vecSum, vecNom1, vecNom2
    real(dp) :: vecDot, vecMag1, vecMag2
    !or can do "real(dp) :: v1(3), v2(3)"

    write(*,*) "Value for Vector 1 [X, Y, Z] : "
    read(*,*) vec1
    write(*,*) "Value for Vector 2 [X, Y, Z] : "
    read(*,*) vec2

    vecSum = vec1 + vec2
    vecDot = dot_product(vec1, vec2)
    vecMag1 = sqrt(dot_product(vec1, vec1))
    vecNom1 = vec1 / vecMag1
    vecMag2 = sqrt(dot_product(vec2, vec2))
    vecNom2 = vec2 / vecMag2

    print*,"Vector 1 :",vec1
    print*,"Vector 2 :",vec2
    print*,"Sum of Vectors :",vecSum
    print*,"Dot product of Vectors :",vecDot
    print*,"Vector 1 Magnitude :",vecMag1
    print*,"Vector 1 Normal :",vecNom1
    print*,"Vector 2 Magnitude :",vecMag2
    print*,"Vector 2 Normal :",vecNom2

end program
