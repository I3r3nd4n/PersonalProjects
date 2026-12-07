program monte_carlo_interactive
  implicit none

  character(len=1) :: choice
  integer :: power_x, num_samples,i, inside_circle
  real :: x_coord, y_coord, pi_estimate, error
  real, parameter :: true_pi = 3.141592653589793_4

  ! Initialize random number generator once at the start
  call random_seed()

  choice = 'y'

  ! Session loop controlled by user choice
  do while (choice == 'y' .or. choice == 'Y')
     print *
     print *, "----------------------------------------"
     print *, "Enter the power of 10 for samples (e.g., 6 for 10^6):"
     read *, power_x

     num_samples = 10**power_x
     inside_circle = 0

     print *, "Running simulation with", num_samples, "samples..."

     ! Main Monte Carlo simulation loop
     do i = 1, num_samples
        call random_number(x_coord)
        call random_number(y_coord)

        if ((x_coord**2 + y_coord**2) <= 1.0) then
           inside_circle = inside_circle + 1
        end if
     end do

     ! Calculate results
     pi_estimate = 4.0 * real(inside_circle) / real(num_samples)
     error = abs(pi_estimate - true_pi)

     ! Display results
     print *, "----------------------------------------"
     print *, " Pi Estimate: ", pi_estimate
     print *, " Actual Pi:   ", true_pi
     print *, " Error:       ", error
     print *, "----------------------------------------"

     ! Prompt to continue or quit
     print *, "Would you like to try another power? (y/n):"
     read *, choice
  end do

  print *, "Exiting program. Goodbye!"

end program monte_carlo_interactive
