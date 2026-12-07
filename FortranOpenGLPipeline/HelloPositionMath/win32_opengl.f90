module win32_opengl
    use, intrinsic :: iso_c_binding
    implicit none

    public :: create_retro_texture, load_bmp_texture

    ! --- Win32 Structs ---
    type, bind(C) :: PIXELFORMATDESCRIPTOR
        integer(c_int16_t) :: nSize = 40
        integer(c_int16_t) :: nVersion = 1
        integer(c_int32_t) :: dwFlags = 37
        integer(c_int8_t)  :: iPixelType = 0
        integer(c_int8_t)  :: cColorBits = 32
        integer(c_int8_t)  :: cRedBits = 0, cRedShift = 0, cGreenBits = 0, cGreenShift = 0
        integer(c_int8_t)  :: cBlueBits = 0, cBlueShift = 0, cAlphaBits = 0, cAlphaShift = 0
        integer(c_int8_t)  :: cAccumBits = 0, cAccumRedBits = 0, cAccumGreenBits = 0, cAccumBlueBits = 0, cAccumAlphaBits = 0
        integer(c_int8_t)  :: cDepthBits = 24
        integer(c_int8_t)  :: cStencilBits = 8
        integer(c_int8_t)  :: cAuxBuffers = 0
        integer(c_int8_t)  :: iLayerType = 0
        integer(c_int8_t)  :: bReserved = 0
        integer(c_int32_t) :: dwLayerMask = 0, dwVisibleMask = 0, dwDamageMask = 0
    end type PIXELFORMATDESCRIPTOR

    type, bind(C) :: MSG_TYPE
        type(c_ptr)        :: hwnd
        integer(c_int32_t) :: message
        type(c_ptr)        :: wParam
        type(c_ptr)        :: lParam
        integer(c_int32_t) :: time
        integer(c_int32_t) :: pt_x, pt_y
    end type MSG_TYPE

    type, bind(C) :: WNDCLASSEX
        integer(c_int32_t) :: cbSize
        integer(c_int32_t) :: style = 3
        type(c_funptr)     :: lpfnWndProc
        integer(c_int32_t) :: cbClsExtra = 0, cbWndExtra = 0
        type(c_ptr)        :: hInstance
        type(c_ptr)        :: hIcon = c_null_ptr
        type(c_ptr)        :: hCursor = c_null_ptr
        type(c_ptr)        :: hbrBackground = c_null_ptr
        type(c_ptr)        :: lpszMenuName = c_null_ptr
        type(c_ptr)        :: lpszClassName
        type(c_ptr)        :: hIconSm = c_null_ptr
    end type WNDCLASSEX

    logical, save :: key_state(0:255) = .false.

    ! --- C Interface Bindings ---
    interface
        type(c_ptr) function GetModuleHandleA(lpModuleName) bind(C, name="GetModuleHandleA")
            use iso_c_binding
            type(c_ptr), value :: lpModuleName
        end function GetModuleHandleA

        type(c_ptr) function LoadCursorA(hInstance, lpCursorName) bind(C, name="LoadCursorA")
            use iso_c_binding
            type(c_ptr), value :: hInstance, lpCursorName
        end function LoadCursorA

        integer(c_int16_t) function RegisterClassExA(lpwcx) bind(C, name="RegisterClassExA")
            use iso_c_binding
            import :: WNDCLASSEX
            type(WNDCLASSEX), intent(in) :: lpwcx
        end function RegisterClassExA

        type(c_ptr) function CreateWindowExA(dwExStyle, lpClassName, lpWindowName, dwStyle, &
                                            x, y, nWidth, nHeight, hWndParent, hMenu, hInstance, lpParam) &
                                            bind(C, name="CreateWindowExA")
            use iso_c_binding
            integer(c_int32_t), value :: dwExStyle, dwStyle, x, y, nWidth, nHeight
            character(kind=c_char), intent(in) :: lpClassName(*), lpWindowName(*)
            type(c_ptr), value :: hWndParent, hMenu, hInstance, lpParam
        end function CreateWindowExA

        type(c_ptr) function GetDC(hWnd) bind(C, name="GetDC")
            use iso_c_binding
            type(c_ptr), value :: hWnd
        end function GetDC

        integer(c_int32_t) function ChoosePixelFormat(hdc, ppfd) bind(C, name="ChoosePixelFormat")
            use iso_c_binding
            import :: PIXELFORMATDESCRIPTOR
            type(c_ptr), value :: hdc
            type(PIXELFORMATDESCRIPTOR), intent(in) :: ppfd
        end function ChoosePixelFormat

        integer(c_int32_t) function SetPixelFormat(hdc, format, ppfd) bind(C, name="SetPixelFormat")
            use iso_c_binding
            import :: PIXELFORMATDESCRIPTOR
            type(c_ptr), value :: hdc
            integer(c_int32_t), value :: format
            type(PIXELFORMATDESCRIPTOR), intent(in) :: ppfd
        end function SetPixelFormat

        integer(c_int32_t) function PeekMessageA(lpMsg, hWnd, wMsgFilterMin, wMsgFilterMax, wRemoveMsg) &
                                           bind(C, name="PeekMessageA")
            use iso_c_binding
            import :: MSG_TYPE
            type(MSG_TYPE), intent(out) :: lpMsg
            type(c_ptr), value :: hWnd
            integer(c_int32_t), value :: wMsgFilterMin, wMsgFilterMax, wRemoveMsg
        end function PeekMessageA

        integer(c_int32_t) function TranslateMessage(lpMsg) bind(C, name="TranslateMessage")
            use iso_c_binding
            import :: MSG_TYPE
            type(MSG_TYPE), intent(in) :: lpMsg
        end function TranslateMessage

        integer(c_int32_t) function DispatchMessageA(lpMsg) bind(C, name="DispatchMessageA")
            use iso_c_binding
            import :: MSG_TYPE
            type(MSG_TYPE), intent(in) :: lpMsg
        end function DispatchMessageA

        subroutine PostQuitMessage(nExitCode) bind(C, name="PostQuitMessage")
            use iso_c_binding
            integer(c_int32_t), value :: nExitCode
        end subroutine PostQuitMessage

        type(c_ptr) function DefWindowProcA(hWnd, Msg, wParam, lParam) bind(C, name="DefWindowProcA")
            use iso_c_binding
            type(c_ptr), value :: hWnd, wParam, lParam
            integer(c_int32_t), value :: Msg
        end function DefWindowProcA

        integer(c_int32_t) function SwapBuffers(hdc) bind(C, name="SwapBuffers")
            use iso_c_binding
            type(c_ptr), value :: hdc
        end function SwapBuffers

        type(c_ptr) function wglCreateContext(hdc) bind(C, name="wglCreateContext")
            use iso_c_binding
            type(c_ptr), value :: hdc
        end function wglCreateContext

        integer(c_int32_t) function wglMakeCurrent(hdc, hglrc) bind(C, name="wglMakeCurrent")
            use iso_c_binding
            type(c_ptr), value :: hdc, hglrc
        end function wglMakeCurrent

        integer(c_int32_t) function QueryPerformanceCounter(lpPerformanceCount) bind(C, name="QueryPerformanceCounter")
            use iso_c_binding
            integer(c_int64_t), intent(out) :: lpPerformanceCount
        end function QueryPerformanceCounter

        integer(c_int32_t) function QueryPerformanceFrequency(lpFrequency) bind(C, name="QueryPerformanceFrequency")
            use iso_c_binding
            integer(c_int64_t), intent(out) :: lpFrequency
        end function QueryPerformanceFrequency

        subroutine glClearColor(r, g, b, a) bind(C, name="glClearColor")
            use iso_c_binding
            real(c_float), value :: r, g, b, a
        end subroutine glClearColor

        subroutine glClear(mask) bind(C, name="glClear")
            use iso_c_binding
            integer(c_int32_t), value :: mask
        end subroutine glClear

        subroutine glBegin(mode) bind(C, name="glBegin")
            use iso_c_binding
            integer(c_int32_t), value :: mode
        end subroutine glBegin

        subroutine glEnd() bind(C, name="glEnd")
        end subroutine glEnd

        subroutine glVertex3f(x, y, z) bind(C, name="glVertex3f")
            use iso_c_binding
            real(c_float), value :: x, y, z
        end subroutine glVertex3f

        subroutine glColor3f(r, g, b) bind(C, name="glColor3f")
            use iso_c_binding
            real(c_float), value :: r, g, b
        end subroutine glColor3f

        subroutine glMatrixMode(mode) bind(C, name="glMatrixMode")
            use iso_c_binding
            integer(c_int32_t), value :: mode
        end subroutine glMatrixMode

        subroutine glLoadMatrixf(m) bind(C, name="glLoadMatrixf")
            use iso_c_binding
            real(c_float), intent(in) :: m(4, 4)
        end subroutine glLoadMatrixf

        subroutine glEnable(cap) bind(C, name="glEnable")
            use iso_c_binding
            integer(c_int32_t), value :: cap
        end subroutine glEnable

        subroutine glNormal3f(nx, ny, nz) bind(C, name="glNormal3f")
            use iso_c_binding
            real(c_float), value :: nx, ny, nz
        end subroutine glNormal3f

        subroutine glLightfv(light, pname, params) bind(C, name="glLightfv")
            use iso_c_binding
            integer(c_int32_t), value :: light, pname
            real(c_float), intent(in) :: params(*)
        end subroutine glLightfv

        subroutine glTexCoord2f(s, t) bind(C, name="glTexCoord2f")
            use iso_c_binding
            real(c_float), value :: s, t
        end subroutine glTexCoord2f

        subroutine glGenTextures(n, textures) bind(C, name="glGenTextures")
            use iso_c_binding
            integer(c_int32_t), value :: n
            integer(c_int32_t), intent(out) :: textures
        end subroutine glGenTextures

        subroutine glBindTexture(target, texture) bind(C, name="glBindTexture")
            use iso_c_binding
            integer(c_int32_t), value :: target, texture
        end subroutine glBindTexture

        subroutine glTexImage2D(target, level, internalformat, width, height, border, format, type_param, pixels) &
                                bind(C, name="glTexImage2D")
            use iso_c_binding
            integer(c_int32_t), value :: target, level, internalformat, width, height, border, format, type_param
            integer(c_int8_t), intent(in) :: pixels(*)
        end subroutine glTexImage2D

        subroutine glTexParameteri(target, pname, param) bind(C, name="glTexParameteri")
            use iso_c_binding
            integer(c_int32_t), value :: target, pname, param
        end subroutine glTexParameteri

        subroutine glPixelStorei(pname, param) bind(C, name="glPixelStorei")
            use iso_c_binding
            integer(c_int32_t), value :: pname, param
        end subroutine glPixelStorei

        subroutine glLoadIdentity() bind(C, name="glLoadIdentity")
        end subroutine glLoadIdentity
    end interface

contains

    integer(c_int32_t) function create_retro_texture(res_size, smooth_antialiasing)
        integer, intent(in) :: res_size
        logical, intent(in) :: smooth_antialiasing
        integer(c_int32_t) :: tex_id
        integer(c_int8_t), allocatable :: pixel_data(:)
        integer :: x, y, idx, filter_mode

        allocate(pixel_data(res_size * res_size * 3))

        do y = 1, res_size
            do x = 1, res_size
                idx = ((y - 1) * res_size + (x - 1)) * 3 + 1
                if (mod(x / 2 + y / 2, 2) == 0) then
                    pixel_data(idx)     = int(z'C0', c_int8_t)
                    pixel_data(idx + 1) = int(z'40', c_int8_t)
                    pixel_data(idx + 2) = int(z'40', c_int8_t)
                else
                    pixel_data(idx)     = int(z'70', c_int8_t)
                    pixel_data(idx + 1) = int(z'20', c_int8_t)
                    pixel_data(idx + 2) = int(z'20', c_int8_t)
                end if
            end do
        end do

        call glGenTextures(1, tex_id)
        call glBindTexture(3553_c_int32_t, tex_id)
        call glPixelStorei(3317_c_int32_t, 1_c_int32_t)

        if (smooth_antialiasing) then
            filter_mode = 9729
        else
            filter_mode = 9728
        end if

        call glTexParameteri(3553_c_int32_t, 10240_c_int32_t, filter_mode)
        call glTexParameteri(3553_c_int32_t, 10241_c_int32_t, filter_mode)
        call glTexParameteri(3553_c_int32_t, 10242_c_int32_t, 10497_c_int32_t)
        call glTexParameteri(3553_c_int32_t, 10243_c_int32_t, 10497_c_int32_t)
        call glTexImage2D(3553_c_int32_t, 0, 3, res_size, res_size, 0, 6407_c_int32_t, 5121_c_int32_t, pixel_data)

        deallocate(pixel_data)
        create_retro_texture = tex_id
    end function create_retro_texture

    integer(c_int32_t) function load_bmp_texture(filename, smooth_antialiasing)
        character(len=*), intent(in) :: filename
        logical, intent(in) :: smooth_antialiasing
        integer(c_int32_t) :: tex_id
        integer :: file_unit, io_err, data_offset, w, h, data_size, filter_mode
        character(len=2) :: header_type
        character, allocatable :: raw_data(:)
        integer(c_int8_t), allocatable :: pixel_data(:)
        character(len=256) :: path_to_open
        integer :: i

        load_bmp_texture = 0

        ! 1. Primary path: assets/2d_textures/
        path_to_open = "assets/2d_textures/" // filename
        open(newunit=file_unit, file=trim(path_to_open), access='stream', status='old', iostat=io_err)

        ! 2. Fallback path: bin/Debug/assets/2d_textures/
        if (io_err /= 0) then
            path_to_open = "bin/Debug/assets/2d_textures/" // filename
            open(newunit=file_unit, file=trim(path_to_open), access='stream', status='old', iostat=io_err)
        end if

        ! 3. Fallback path: Raw parameter
        if (io_err /= 0) then
            path_to_open = filename
            open(newunit=file_unit, file=trim(path_to_open), access='stream', status='old', iostat=io_err)
        end if

        if (io_err /= 0) return

        read(file_unit) header_type
        if (header_type /= 'BM') then
            close(file_unit)
            return
        end if

        read(file_unit, pos=11) data_offset
        read(file_unit, pos=19) w
        read(file_unit, pos=23) h
        data_size = w * h * 3

        allocate(raw_data(data_size))
        allocate(pixel_data(data_size))
        read(file_unit, pos=data_offset+1) raw_data
        close(file_unit)

        do i = 1, data_size, 3
            pixel_data(i)     = transfer(raw_data(i+2), pixel_data(i))
            pixel_data(i+1)   = transfer(raw_data(i+1), pixel_data(i+1))
            pixel_data(i+2)   = transfer(raw_data(i),   pixel_data(i+2))
        end do

        call glGenTextures(1, tex_id)
        call glBindTexture(3553_c_int32_t, tex_id)
        call glPixelStorei(3317_c_int32_t, 1_c_int32_t)

        if (smooth_antialiasing) then
            filter_mode = 9729
        else
            filter_mode = 9728
        end if

        call glTexParameteri(3553_c_int32_t, 10240_c_int32_t, filter_mode)
        call glTexParameteri(3553_c_int32_t, 10241_c_int32_t, filter_mode)
        call glTexParameteri(3553_c_int32_t, 10242_c_int32_t, 10497_c_int32_t)
        call glTexParameteri(3553_c_int32_t, 10243_c_int32_t, 10497_c_int32_t)
        call glTexImage2D(3553_c_int32_t, 0, 3, w, h, 0, 6407_c_int32_t, 5121_c_int32_t, pixel_data)

        deallocate(raw_data)
        deallocate(pixel_data)
        load_bmp_texture = tex_id
        print *, "Loaded texture: ", trim(path_to_open), " (", w, "x", h, ")"
    end function load_bmp_texture

end module win32_opengl
