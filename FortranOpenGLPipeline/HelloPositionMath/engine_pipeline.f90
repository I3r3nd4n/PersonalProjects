module engine_pipeline
    use engine_math, only: Mat4, mat4_identity, mat4_ortho, mat4_rotate_z, mat4_multiply
    use, intrinsic :: iso_c_binding
    implicit none

    integer, parameter :: PIPELINE_3D_WORLD  = 1
    integer, parameter :: PIPELINE_2D_ISO    = 2
    integer, parameter :: PIPELINE_2D_SCREEN = 3

    type :: RenderPipeline
        integer :: current_mode = PIPELINE_3D_WORLD
        type(Mat4) :: projection_matrix
        type(Mat4) :: view_matrix
        real(c_float) :: viewport_width = 800.0_c_float
        real(c_float) :: viewport_height = 600.0_c_float
    end type RenderPipeline

contains

    subroutine pipeline_init(pipe, width, height)
        type(RenderPipeline), intent(inout) :: pipe
        real(c_float), intent(in) :: width, height

        pipe%viewport_width = width
        pipe%viewport_height = height
        pipe%view_matrix = mat4_identity()
        call pipeline_set_mode(pipe, PIPELINE_3D_WORLD)
    end subroutine pipeline_init

    subroutine pipeline_set_mode(pipe, mode)
        type(RenderPipeline), intent(inout) :: pipe
        integer, intent(in) :: mode
        real(c_float) :: aspect, fov_rad, f, near, far
        type(Mat4) :: proj, rot_z

        pipe%current_mode = mode

        select case (mode)
        case (PIPELINE_3D_WORLD)
            aspect = pipe%viewport_width / pipe%viewport_height
            fov_rad = 60.0_c_float * (3.14159265_c_float / 180.0_c_float)
            f = 1.0_c_float / tan(fov_rad / 2.0_c_float)
            near = 0.1_c_float
            far = 100.0_c_float

            proj = mat4_identity()
            proj%m(1, 1) = f / aspect
            proj%m(2, 2) = f
            proj%m(3, 3) = (far + near) / (near - far)
            proj%m(3, 4) = (2.0_c_float * far * near) / (near - far)
            proj%m(4, 3) = -1.0_c_float
            proj%m(4, 4) = 0.0_c_float
            pipe%projection_matrix = proj

        case (PIPELINE_2D_ISO)
            proj = mat4_ortho(-10.0_c_float, 10.0_c_float, -7.5_c_float, 7.5_c_float, -20.0_c_float, 20.0_c_float)
            rot_z = mat4_rotate_z(0.785398_c_float)
            pipe%projection_matrix = mat4_multiply(proj, rot_z)

        case (PIPELINE_2D_SCREEN)
            pipe%projection_matrix = mat4_ortho(0.0_c_float, pipe%viewport_width, &
                                                pipe%viewport_height, 0.0_c_float, -1.0_c_float, 1.0_c_float)
        end select
    end subroutine pipeline_set_mode

end module engine_pipeline
