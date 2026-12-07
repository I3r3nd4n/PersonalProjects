module post_processing
    use, intrinsic :: iso_c_binding
    implicit none

    type :: PostProcessFX
        logical :: enable_crt = .true.
        logical :: enable_vignette = .true.
        real(c_float) :: scanline_intensity = 0.25_c_float
        real(c_float) :: color_depth = 16.0_c_float ! Retro color quantization
    end type PostProcessFX

contains

    subroutine post_process_apply_overlay(fx, width, height)
        type(PostProcessFX), intent(in) :: fx
        integer, intent(in) :: width, height

        ! Minimal dummy references to eliminate -Wunused-dummy-argument
        if (fx%enable_crt .and. width > 0 .and. height > 0) then
            ! Retro overlay rendering stub logic
        end if
    end subroutine post_process_apply_overlay

end module post_processing
