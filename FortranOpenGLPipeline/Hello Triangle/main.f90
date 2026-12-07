module win32_opengl
    use, intrinsic :: iso_c_binding
    implicit none

    ! --- Win32 Structs ---
    type, bind(C) :: PIXELFORMATDESCRIPTOR
        integer(c_int16_t) :: nSize = 40
        integer(c_int16_t) :: nVersion = 1
        integer(c_int32_t) :: dwFlags = 37 ! PFD_DRAW_TO_WINDOW | PFD_SUPPORT_OPENGL | PFD_DOUBLEBUFFER
        integer(c_int8_t)  :: iPixelType = 0 ! PFD_TYPE_RGBA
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
        integer(c_int32_t) :: style = 3 ! CS_HREDRAW | CS_VREDRAW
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

        ! OpenGL Functions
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

        subroutine glVertex2f(x, y) bind(C, name="glVertex2f")
            use iso_c_binding
            real(c_float), value :: x, y
        end subroutine glVertex2f
    end interface
end module win32_opengl

! --- Main Program Entry Point ---
program main
    use win32_opengl
    use, intrinsic :: iso_c_binding
    implicit none

    interface
        type(c_ptr) function WndProc(hWnd, uMsg, wParam, lParam) bind(C)
            use iso_c_binding
            type(c_ptr), value :: hWnd, wParam, lParam
            integer(c_int32_t), value :: uMsg
        end function WndProc
    end interface

    type(WNDCLASSEX) :: wc
    type(PIXELFORMATDESCRIPTOR) :: pfd
    type(MSG_TYPE) :: msg_obj
    type(c_ptr) :: hwnd, hdc, hglrc, hInstance
    integer(c_int32_t) :: pixelFormat, dummy_status
    logical :: running = .true.

    character(kind=c_char, len=15), target :: class_name = c_char_"NativeWin32GL" // c_null_char

    hInstance = GetModuleHandleA(c_null_ptr)

    ! Setup Window Class
    wc%cbSize = int(storage_size(wc)/8, c_int32_t) ! Dynamic 64-bit struct size calculation
    wc%style = 3 ! CS_HREDRAW | CS_VREDRAW
    wc%lpfnWndProc = c_funloc(WndProc)
    wc%cbClsExtra = 0
    wc%cbWndExtra = 0
    wc%hInstance = hInstance
    wc%hIcon = c_null_ptr
    wc%hCursor = LoadCursorA(c_null_ptr, transfer(32512_c_intptr_t, c_null_ptr)) ! IDC_ARROW default cursor
    wc%hbrBackground = c_null_ptr
    wc%lpszMenuName = c_null_ptr
    wc%lpszClassName = c_loc(class_name)
    wc%hIconSm = c_null_ptr

    if (RegisterClassExA(wc) == 0) then
        print *, "Error: RegisterClassExA failed."
        stop
    end if

    ! Create Native Window (WS_OVERLAPPEDWINDOW | WS_VISIBLE = 268959744)
    hwnd = CreateWindowExA(0, class_name, &
                           c_char_"Native Fortran OpenGL Window" // c_null_char, &
                           268959744_c_int32_t, &
                           100, 100, 800, 600, c_null_ptr, c_null_ptr, hInstance, c_null_ptr)

    if (.not. c_associated(hwnd)) then
        print *, "Error: CreateWindowExA failed."
        stop
    end if

    hdc = GetDC(hwnd)
    pixelFormat = ChoosePixelFormat(hdc, pfd)
    dummy_status = SetPixelFormat(hdc, pixelFormat, pfd)

    ! Initialize WGL OpenGL Context
    hglrc = wglCreateContext(hdc)
    dummy_status = wglMakeCurrent(hdc, hglrc)

    print *, "Native Win32 OpenGL Context initialized successfully!"

    ! Main Event Loop
    do while (running)
        do while (PeekMessageA(msg_obj, c_null_ptr, 0_c_int32_t, 0_c_int32_t, 1_c_int32_t) /= 0) ! PM_REMOVE
            if (msg_obj%message == 18) then ! WM_QUIT
                running = .false.
            end if
            dummy_status = TranslateMessage(msg_obj)
            dummy_status = DispatchMessageA(msg_obj)
        end do

        ! Render OpenGL Triangle
        call glClearColor(0.12_c_float, 0.12_c_float, 0.18_c_float, 1.0_c_float)
        call glClear(16384) ! GL_COLOR_BUFFER_BIT

        call glBegin(4) ! GL_TRIANGLES
            call glVertex2f(-0.5_c_float, -0.5_c_float)
            call glVertex2f( 0.5_c_float, -0.5_c_float)
            call glVertex2f( 0.0_c_float,  0.5_c_float)
        call glEnd()

        dummy_status = SwapBuffers(hdc)
    end do

end program main

! --- Window Event Handler Procedure ---
type(c_ptr) function WndProc(hWnd, uMsg, wParam, lParam) bind(C)
    use win32_opengl
    use, intrinsic :: iso_c_binding
    implicit none
    type(c_ptr), value :: hWnd, wParam, lParam
    integer(c_int32_t), value :: uMsg

    select case (uMsg)
    case (16) ! WM_CLOSE
        call PostQuitMessage(0)
        WndProc = c_null_ptr
        return
    case (2)  ! WM_DESTROY
        call PostQuitMessage(0)
        WndProc = c_null_ptr
        return
    end select

    ! Pass all unhandled messages to DefWindowProcA
    WndProc = DefWindowProcA(hWnd, uMsg, wParam, lParam)
end function WndProc
