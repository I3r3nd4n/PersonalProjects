program hello
    implicit none

    ! 1. Integer (whole numbers; kind=8 provides 64-bit integers)
    integer :: age = 25
    integer(kind=8) :: large_number = 9876543210_8

    ! 2. Real (floating-point numbers; double precision uses real(8) or d0 suffix)
    real :: temperature = 98.6
    double precision :: precise_pi = 3.141592653589793d0

    ! 3. Complex (numbers with real and imaginary components)
    complex :: impedance = (3.0, 4.0)

    ! 4. Logical (boolean values accepting .true. or .false.)
    logical :: is_active = .true.

    ! 5. Character (fixed-length text strings)
    character(len=30) :: user_name = "Jane Doe"

    ! Standard output using the asterisk (*) list-directed format
    print *, "--- Data Type Demo ---"
    print *, "Name: ", trim(user_name)
    print *, "Age: ", age
    print *, "Temperature: ", temperature
    print *, "Impedance: ", impedance
    print *, "Active Status: ", is_active

    ! Standard input capturing user text or numeric entry from the terminal
    print *, "Enter your age and temperature separated by a space:"
    read *, age, temperature

    ! Formatted output using the write statement (Unit 6 is standard output)
    write(*, '(A, I3, A, F5.2)') "Updated -> Age: ", age, ", Temp: ", temperature



end program

