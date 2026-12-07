module engine_camera
    use engine_math, only: Vec3, Mat4, mat4_identity
    use, intrinsic :: iso_c_binding
    implicit none

    type :: Camera3D
        type(Vec3) :: position = Vec3(0.0_c_float, 0.0_c_float, 3.0_c_float)
        type(Vec3) :: forward  = Vec3(0.0_c_float, 0.0_c_float, -1.0_c_float)
        type(Vec3) :: right    = Vec3(1.0_c_float, 0.0_c_float, 0.0_c_float)
        type(Vec3) :: up       = Vec3(0.0_c_float, 1.0_c_float, 0.0_c_float)
        type(Vec3) :: world_up = Vec3(0.0_c_float, 1.0_c_float, 0.0_c_float)

        real(c_float) :: yaw   = -90.0_c_float  ! Facing negative Z by default
        real(c_float) :: pitch = 0.0_c_float
        real(c_float) :: speed = 3.0_c_float
    end type Camera3D

contains

    ! Normalize a 3D vector to unit length
    type(Vec3) function vec3_normalize(v)
        type(Vec3), intent(in) :: v
        real(c_float) :: len
        len = sqrt(v%x*v%x + v%y*v%y + v%z*v%z)
        if (len > 0.00001_c_float) then
            vec3_normalize%x = v%x / len
            vec3_normalize%y = v%y / len
            vec3_normalize%z = v%z / len
        else
            vec3_normalize = Vec3(0.0_c_float, 0.0_c_float, 0.0_c_float)
        end if
    end function vec3_normalize

    ! Vector Cross Product (A x B)
    type(Vec3) function vec3_cross(a, b)
        type(Vec3), intent(in) :: a, b
        vec3_cross%x = a%y * b%z - a%z * b%y
        vec3_cross%y = a%z * b%x - a%x * b%z
        vec3_cross%z = a%x * b%y - a%y * b%x
    end function vec3_cross

    ! Vector Dot Product (A . B)
    real(c_float) function vec3_dot(a, b)
        type(Vec3), intent(in) :: a, b
        vec3_dot = a%x * b%x + a%y * b%y + a%z * b%z
    end function vec3_dot

    ! Recalculate camera directional vectors from Pitch and Yaw angles
    subroutine camera_update_vectors(cam)
        type(Camera3D), intent(inout) :: cam
        real(c_float) :: rad_yaw, rad_pitch
        real(c_float), parameter :: PI = 3.14159265358979323846_c_float
        type(Vec3) :: fwd

        ! Constrain pitch to avoid screen flipping
        if (cam%pitch > 89.0_c_float)  cam%pitch = 89.0_c_float
        if (cam%pitch < -89.0_c_float) cam%pitch = -89.0_c_float

        rad_yaw   = cam%yaw * (PI / 180.0_c_float)
        rad_pitch = cam%pitch * (PI / 180.0_c_float)

        fwd%x = cos(rad_yaw) * cos(rad_pitch)
        fwd%y = sin(rad_pitch)
        fwd%z = sin(rad_yaw) * cos(rad_pitch)

        cam%forward = vec3_normalize(fwd)
        cam%right   = vec3_normalize(vec3_cross(cam%forward, cam%world_up))
        cam%up      = vec3_normalize(vec3_cross(cam%right, cam%forward))
    end subroutine camera_update_vectors

    ! Generate 4x4 LookAt View Matrix
    type(Mat4) function camera_get_view_matrix(cam)
        type(Camera3D), intent(in) :: cam
        type(Mat4) :: res

        res = mat4_identity()

        ! Orientation components (Column-major layout for OpenGL)
        res%m(1, 1) = cam%right%x
        res%m(1, 2) = cam%up%x
        res%m(1, 3) = -cam%forward%x

        res%m(2, 1) = cam%right%y
        res%m(2, 2) = cam%up%y
        res%m(2, 3) = -cam%forward%y

        res%m(3, 1) = cam%right%z
        res%m(3, 2) = cam%up%z
        res%m(3, 3) = -cam%forward%z

        ! Position translation vector
        res%m(1, 4) = -vec3_dot(cam%right, cam%position)
        res%m(2, 4) = -vec3_dot(cam%up, cam%position)
        res%m(3, 4) =  vec3_dot(cam%forward, cam%position)

        camera_get_view_matrix = res
    end function camera_get_view_matrix

end module engine_camera
