program main
    use win32_opengl
    use engine_math
    use obj_loader
    use engine_camera
    use engine_pipeline
    use mesh_manager
    use post_processing
    use engine_scene_bridge
    use game_dungeon
    use game_doom
    use game_terrain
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

    integer(c_int64_t) :: timer_freq, time_start, time_end
    real(c_double) :: delta_time = 0.0_c_double

    type(RenderPipeline) :: pipeline
    type(InstanceLibrary) :: mesh_lib
    type(Camera3D) :: main_cam
    type(PostProcessFX) :: fx

    integer :: active_game_id = 1
    integer :: cube_mesh_id = 0
    integer(c_int32_t) :: wall_tex_id = 0, floor_tex_id = 0, coin_tex_id = 0
    logical :: enable_antialiasing = .false.

    integer :: idx, v_idx, draw_primitive, chunk_i
    type(Mat4) :: model_matrix, inst_transform
    character(kind=c_char, len=15), target :: class_name = c_char_"NativeWin32GL" // c_null_char

    hInstance = GetModuleHandleA(c_null_ptr)

    wc%cbSize = int(storage_size(wc)/8, c_int32_t)
    wc%style = 3
    wc%lpfnWndProc = c_funloc(WndProc)
    wc%cbClsExtra = 0
    wc%cbWndExtra = 0
    wc%hInstance = hInstance
    wc%hIcon = c_null_ptr
    wc%hCursor = LoadCursorA(c_null_ptr, transfer(32512_c_intptr_t, c_null_ptr))
    wc%hbrBackground = c_null_ptr
    wc%lpszMenuName = c_null_ptr
    wc%lpszClassName = c_loc(class_name)
    wc%hIconSm = c_null_ptr

    if (RegisterClassExA(wc) == 0) stop

    hwnd = CreateWindowExA(0, class_name, &
                           c_char_"Fortran Engine (3D Engine Library)" // c_null_char, &
                           268959744_c_int32_t, &
                           100, 100, 800, 600, c_null_ptr, c_null_ptr, hInstance, c_null_ptr)

    hdc = GetDC(hwnd)
    pixelFormat = ChoosePixelFormat(hdc, pfd)
    dummy_status = SetPixelFormat(hdc, pixelFormat, pfd)

    hglrc = wglCreateContext(hdc)
    dummy_status = wglMakeCurrent(hdc, hglrc)

    call pipeline_init(pipeline, 800.0_c_float, 600.0_c_float)
    call lib_init(mesh_lib, 10, 500)

    ! Load 3D model from assets/3d_models/
    cube_mesh_id = lib_load_mesh(mesh_lib, "cube.obj")

    ! OpenGL Global State Setup
    call glEnable(2929_c_int32_t)  ! GL_DEPTH_TEST
    call glEnable(2896_c_int32_t)  ! GL_LIGHTING
    call glEnable(16384_c_int32_t) ! GL_LIGHT0
    call glEnable(2903_c_int32_t)  ! GL_COLOR_MATERIAL
    call glEnable(32881_c_int32_t) ! GL_NORMALIZE
    call glEnable(3553_c_int32_t)  ! GL_TEXTURE_2D

    ! Load 2D textures from assets/2d_textures/
    wall_tex_id  = load_bmp_texture("wall_32x32.bmp", enable_antialiasing)
    floor_tex_id = load_bmp_texture("floor_32x32.bmp", enable_antialiasing)
    coin_tex_id  = load_bmp_texture("coin_32x32.bmp", enable_antialiasing)

    ! Procedural Fallbacks
    if (wall_tex_id == 0)  wall_tex_id  = create_retro_texture(32, enable_antialiasing)
    if (floor_tex_id == 0) floor_tex_id = create_retro_texture(32, enable_antialiasing)
    if (coin_tex_id == 0)  coin_tex_id  = create_retro_texture(32, enable_antialiasing)

    ! Reset OpenGL Texture Matrix State
    call glMatrixMode(5890_c_int32_t) ! GL_TEXTURE
    call glLoadIdentity()
    call glMatrixMode(5888_c_int32_t) ! GL_MODELVIEW

    dummy_status = QueryPerformanceFrequency(timer_freq)
    dummy_status = QueryPerformanceCounter(time_start)

    call dungeon_init(mesh_lib, cube_mesh_id, main_cam)

    do while (running)
        dummy_status = QueryPerformanceCounter(time_end)
        delta_time = real(time_end - time_start, c_double) / real(timer_freq, c_double)
        time_start = time_end

        do while (PeekMessageA(msg_obj, c_null_ptr, 0_c_int32_t, 0_c_int32_t, 1_c_int32_t) /= 0)
            if (msg_obj%message == 18) running = .false.
            dummy_status = TranslateMessage(msg_obj)
            dummy_status = DispatchMessageA(msg_obj)
        end do

        if (key_state(27)) running = .false.

        ! Digital Library Launcher Controls (F1 / F2 / F3)
        if (key_state(112)) then ! F1 -> Dungeon Crawler
            active_game_id = 1
            call dungeon_init(mesh_lib, cube_mesh_id, main_cam)
            key_state(112) = .false.
        end if
        if (key_state(113)) then ! F2 -> 3D Doom Engine
            active_game_id = 2
            call doom_init(mesh_lib, cube_mesh_id, main_cam)
            key_state(113) = .false.
        end if
        if (key_state(114)) then ! F3 -> Procedural LOD Terrain Simulator
            active_game_id = 3
            call terrain_init(main_cam)
            key_state(114) = .false.
        end if

        ! Update Active Game System
        select case (active_game_id)
        case (1)
            call dungeon_update(main_cam, delta_time, key_state)
        case (2)
            call doom_update(mesh_lib, main_cam, delta_time, key_state)
        case (3)
            call terrain_update(main_cam, delta_time, key_state)
        end select

        call glClearColor(0.08_c_float, 0.1_c_float, 0.14_c_float, 1.0_c_float)
        call glClear(16640)

        call glMatrixMode(5889_c_int32_t)
        call glLoadMatrixf(pipeline%projection_matrix%m)

        call glMatrixMode(5888_c_int32_t)
        pipeline%view_matrix = camera_get_view_matrix(main_cam)

        ! --- RENDER MODE SELECTION ---
        if (active_game_id == 3) then
            ! Render Dynamic Procedural Terrain Chunks
            call glBindTexture(3553_c_int32_t, floor_tex_id)
            call glColor3f(0.4_c_float, 0.8_c_float, 0.4_c_float) ! Grass Green Tint

            call glLoadMatrixf(pipeline%view_matrix%m)

            do chunk_i = 1, active_chunk_count
                if (.not. active_chunks(chunk_i)%active) cycle

                call glBegin(4) ! GL_TRIANGLES
                do v_idx = 1, active_chunks(chunk_i)%mesh%vertex_count
                    call glTexCoord2f(active_chunks(chunk_i)%mesh%texcoords(v_idx)%x, &
                                      active_chunks(chunk_i)%mesh%texcoords(v_idx)%y)
                    call glNormal3f(active_chunks(chunk_i)%mesh%normals(v_idx)%x, &
                                    active_chunks(chunk_i)%mesh%normals(v_idx)%y, &
                                    active_chunks(chunk_i)%mesh%normals(v_idx)%z)
                    call glVertex3f(active_chunks(chunk_i)%mesh%vertices(v_idx)%x, &
                                    active_chunks(chunk_i)%mesh%vertices(v_idx)%y, &
                                    active_chunks(chunk_i)%mesh%vertices(v_idx)%z)
                end do
                call glEnd()
            end do
        else
            ! Render Standard Mesh Instances (Dungeon / Doom Modes)
            do idx = 1, mesh_lib%instance_count
                if (.not. mesh_lib%instances(idx)%active) cycle

                if (idx <= entity_count) then
                    select case (scene_entities(idx)%entity_type)
                    case (0) ! Floor & Roof
                        call glBindTexture(3553_c_int32_t, floor_tex_id)
                        call glColor3f(0.8_c_float, 0.8_c_float, 0.8_c_float)
                    case (1) ! Wall
                        call glBindTexture(3553_c_int32_t, wall_tex_id)
                        call glColor3f(1.0_c_float, 1.0_c_float, 1.0_c_float)
                    case (2) ! Collectible
                        call glBindTexture(3553_c_int32_t, coin_tex_id)
                        call glColor3f(1.0_c_float, 0.9_c_float, 0.2_c_float)
                    case default
                        call glBindTexture(3553_c_int32_t, wall_tex_id)
                        call glColor3f(1.0_c_float, 1.0_c_float, 1.0_c_float)
                    end select
                end if

                inst_transform = instance_get_transform(mesh_lib%instances(idx))
                model_matrix = mat4_multiply(pipeline%view_matrix, inst_transform)
                call glLoadMatrixf(model_matrix%m)

                cube_mesh_id = mesh_lib%instances(idx)%mesh_id

                if (mod(mesh_lib%loaded_meshes(cube_mesh_id)%vertex_count, 4) == 0 .and. &
                    mod(mesh_lib%loaded_meshes(cube_mesh_id)%vertex_count, 3) /= 0) then
                    draw_primitive = 7 ! GL_QUADS
                else
                    draw_primitive = 4 ! GL_TRIANGLES
                end if

                call glBegin(draw_primitive)
                    do v_idx = 1, mesh_lib%loaded_meshes(cube_mesh_id)%vertex_count
                        call glTexCoord2f(mesh_lib%loaded_meshes(cube_mesh_id)%texcoords(v_idx)%x, &
                                          mesh_lib%loaded_meshes(cube_mesh_id)%texcoords(v_idx)%y)
                        call glNormal3f(mesh_lib%loaded_meshes(cube_mesh_id)%normals(v_idx)%x, &
                                        mesh_lib%loaded_meshes(cube_mesh_id)%normals(v_idx)%y, &
                                        mesh_lib%loaded_meshes(cube_mesh_id)%normals(v_idx)%z)
                        call glVertex3f(mesh_lib%loaded_meshes(cube_mesh_id)%vertices(v_idx)%x, &
                                        mesh_lib%loaded_meshes(cube_mesh_id)%vertices(v_idx)%y, &
                                        mesh_lib%loaded_meshes(cube_mesh_id)%vertices(v_idx)%z)
                    end do
                call glEnd()
            end do
        end if

        call post_process_apply_overlay(fx, 800, 600)
        dummy_status = SwapBuffers(hdc)
    end do

end program main

type(c_ptr) function WndProc(hWnd, uMsg, wParam, lParam) bind(C)
    use win32_opengl
    use, intrinsic :: iso_c_binding
    implicit none
    type(c_ptr), value :: hWnd, wParam, lParam
    integer(c_int32_t), value :: uMsg
    integer(c_intptr_t) :: key_code

    select case (uMsg)
    case (256)
        key_code = transfer(wParam, key_code)
        if (key_code >= 0 .and. key_code <= 255) key_state(key_code) = .true.
        WndProc = c_null_ptr
        return
    case (257)
        key_code = transfer(wParam, key_code)
        if (key_code >= 0 .and. key_code <= 255) key_state(key_code) = .false.
        WndProc = c_null_ptr
        return
    case (16, 2)
        call PostQuitMessage(0)
        WndProc = c_null_ptr
        return
    end select

    WndProc = DefWindowProcA(hWnd, uMsg, wParam, lParam)
end function WndProc
