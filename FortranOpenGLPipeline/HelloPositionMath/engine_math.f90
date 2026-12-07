module engine_math
    use, intrinsic :: iso_c_binding
    implicit none

    ! 2D Vector Structure for Texture UV Coordinates
    type :: Vec2
        real(c_float) :: x = 0.0_c_float
        real(c_float) :: y = 0.0_c_float
    end type Vec2

    ! --- 3D Vector Type ---
    type, bind(C) :: Vec3
        real(c_float) :: x = 0.0_c_float
        real(c_float) :: y = 0.0_c_float
        real(c_float) :: z = 0.0_c_float
    end type Vec3

    ! --- 4x4 Matrix Type (Stored in Column-Major Order for OpenGL) ---
    type, bind(C) :: Mat4
        real(c_float) :: m(4, 4) = 0.0_c_float
    end type Mat4

contains

    ! 1. Identity Matrix (Diagonal ones)
    type(Mat4) function mat4_identity()
        type(Mat4) :: res
        integer :: i
        res%m = 0.0_c_float
        do i = 1, 4
            res%m(i, i) = 1.0_c_float
        end do
        mat4_identity = res
    end function mat4_identity

    ! 2. Translation Matrix (Positioning objects/lights in 3D space)
    type(Mat4) function mat4_translate(tx, ty, tz)
        real(c_float), intent(in) :: tx, ty, tz
        type(Mat4) :: res
        res = mat4_identity()
        res%m(1, 4) = tx
        res%m(2, 4) = ty
        res%m(3, 4) = tz
        mat4_translate = res
    end function mat4_translate

    ! 3. Rotation Matrix around Y-axis (Yaw)
    type(Mat4) function mat4_rotate_y(angle_rad)
        real(c_float), intent(in) :: angle_rad
        type(Mat4) :: res
        real(c_float) :: c, s
        c = cos(angle_rad)
        s = sin(angle_rad)
        res = mat4_identity()
        res%m(1, 1) = c
        res%m(1, 3) = s
        res%m(3, 1) = -s
        res%m(3, 3) = c
        mat4_rotate_y = res
    end function mat4_rotate_y

    ! 4. Perspective Projection Matrix (Field of View & Depth Aspect)
    type(Mat4) function mat4_perspective(fov_deg, aspect, z_near, z_far)
        real(c_float), intent(in) :: fov_deg, aspect, z_near, z_far
        type(Mat4) :: res
        real(c_float) :: f, rad
        real(c_float), parameter :: PI = 3.14159265358979323846_c_float

        rad = fov_deg * (PI / 180.0_c_float)
        f = 1.0_c_float / tan(rad / 2.0_c_float)

        res%m = 0.0_c_float
        res%m(1, 1) = f / aspect
        res%m(2, 2) = f
        res%m(3, 3) = (z_far + z_near) / (z_near - z_far)
        res%m(3, 4) = (2.0_c_float * z_far * z_near) / (z_near - z_far)
        res%m(4, 3) = -1.0_c_float
        mat4_perspective = res
    end function mat4_perspective

    ! 5. Matrix Multiplication (MatA x MatB)
    type(Mat4) function mat4_multiply(a, b)
        type(Mat4), intent(in) :: a, b
        type(Mat4) :: res
        integer :: i, j, k
        res%m = 0.0_c_float
        do i = 1, 4
            do j = 1, 4
                do k = 1, 4
                    res%m(i, j) = res%m(i, j) + a%m(i, k) * b%m(k, j)
                end do
            end do
        end do
        mat4_multiply = res
    end function mat4_multiply

    ! 4x4 Orthographic Projection Matrix
    type(Mat4) function mat4_ortho(left, right, bottom, top, near, far)
        real(c_float), intent(in) :: left, right, bottom, top, near, far
        type(Mat4) :: res

        res = mat4_identity()

        res%m(1, 1) = 2.0_c_float / (right - left)
        res%m(2, 2) = 2.0_c_float / (top - bottom)
        res%m(3, 3) = -2.0_c_float / (far - near)

        res%m(1, 4) = -(right + left) / (right - left)
        res%m(2, 4) = -(top + bottom) / (top - bottom)
        res%m(3, 4) = -(far + near) / (far - near)

        mat4_ortho = res
    end function mat4_ortho

    ! 4x4 Rotation Matrix around Z Axis (In Radians)
    type(Mat4) function mat4_rotate_z(angle_rad)
        real(c_float), intent(in) :: angle_rad
        type(Mat4) :: res
        real(c_float) :: c, s

        res = mat4_identity()
        c = cos(angle_rad)
        s = sin(angle_rad)

        res%m(1, 1) = c
        res%m(1, 2) = -s
        res%m(2, 1) = s
        res%m(2, 2) = c

        mat4_rotate_z = res
    end function mat4_rotate_z

end module engine_math
