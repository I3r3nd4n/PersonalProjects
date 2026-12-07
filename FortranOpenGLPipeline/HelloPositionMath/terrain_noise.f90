module terrain_noise
    use engine_math, only: Vec2
    use, intrinsic :: iso_c_binding
    implicit none

    public :: sample_perlin, get_terrain_height

contains

    ! Pseudo-random gradient direction picker
    type(Vec2) function hash_grad(ix, iz)
        integer, intent(in) :: ix, iz
        real(c_float) :: n
        n = sin(real(ix, c_float) * 12.71_c_float + real(iz, c_float) * 311.7_c_float) * 43758.5453_c_float
        hash_grad%x = cos(n)
        hash_grad%y = sin(n)
    end function hash_grad

    ! 2D Perlin Noise implementation
    real(c_float) function sample_perlin(x, z)
        real(c_float), intent(in) :: x, z
        integer :: x0, z0, x1, z1
        real(c_float) :: fx, fz, u, v
        type(Vec2) :: g00, g10, g01, g11
        real(c_float) :: d00, d10, d01, d11, nx0, nx1

        x0 = int(floor(x)); x1 = x0 + 1
        z0 = int(floor(z)); z1 = z0 + 1

        fx = x - real(x0, c_float)
        fz = z - real(z0, c_float)

        ! Smoothstep interpolation curve: 3f^2 - 2f^3
        u = fx * fx * (3.0_c_float - 2.0_c_float * fx)
        v = fz * fz * (3.0_c_float - 2.0_c_float * fz)

        g00 = hash_grad(x0, z0); g10 = hash_grad(x1, z0)
        g01 = hash_grad(x0, z1); g11 = hash_grad(x1, z1)

        d00 = g00%x * fx + g00%y * fz
        d10 = g10%x * (fx - 1.0_c_float) + g10%y * fz
        d01 = g01%x * fx + g01%y * (fz - 1.0_c_float)
        d11 = g11%x * (fx - 1.0_c_float) + g11%y * (fz - 1.0_c_float)

        nx0 = d00 + u * (d10 - d00)
        nx1 = d01 + u * (d11 - d01)
        sample_perlin = nx0 + v * (nx1 - nx0)
    end function sample_perlin

    ! Fractional Brownian Motion (fBm) for layered mountain detail
    real(c_float) function get_terrain_height(world_x, world_z)
        real(c_float), intent(in) :: world_x, world_z
        real(c_float) :: total, amp, freq
        integer :: octave

        total = 0.0_c_float
        amp = 8.0_c_float   ! Height scale amplitude
        freq = 0.03_c_float ! Feature frequency scale

        do octave = 1, 4
            total = total + sample_perlin(world_x * freq, world_z * freq) * amp
            amp = amp * 0.5_c_float
            freq = freq * 2.0_c_float
        end do

        get_terrain_height = total
    end function get_terrain_height

end module terrain_noise
