module game_terrain
    use engine_math, only: Vec3, Vec2
    use terrain_noise, only: get_terrain_height
    use obj_loader, only: Mesh3D
    use mesh_manager, only: InstanceLibrary
    use engine_camera, only: Camera3D, camera_update_vectors
    use, intrinsic :: iso_c_binding
    implicit none

    public :: terrain_init, terrain_update

    integer, parameter :: CHUNK_SIZE = 16 ! World units per chunk edge
    integer, parameter :: VIEW_DISTANCE = 3 ! Render 7x7 chunk grid around player

    type :: TerrainChunk
        integer :: chunk_x = 0
        integer :: chunk_z = 0
        integer :: lod_level = 0 ! 0 = High (16x16), 1 = Med (8x8), 2 = Low (4x4)
        type(Mesh3D) :: mesh
        logical :: active = .false.
    end type TerrainChunk

    type(TerrainChunk), save :: active_chunks(49) ! (2*VIEW_DISTANCE + 1)^2
    integer, save :: active_chunk_count = 0
    real(c_float), save :: terrain_speed = 10.0_c_float

contains

    subroutine terrain_init(cam)
        type(Camera3D), intent(inout) :: cam

        cam%position = Vec3(0.0_c_float, 12.0_c_float, 0.0_c_float)
        cam%pitch = -20.0_c_float
        cam%yaw = -90.0_c_float
        call camera_update_vectors(cam)
    end subroutine terrain_init

    ! Generates heightmap vertices dynamically for a chunk based on LOD density
    subroutine generate_chunk_mesh(chunk, cx, cz, lod)
        type(TerrainChunk), intent(out) :: chunk
        integer, intent(in) :: cx, cz, lod
        integer :: grid_res, x, z, v_idx, quad_count
        real(c_float) :: step_size, wx0, wz0, wx1, wz1, h00, h10, h01, h11

        chunk%chunk_x = cx
        chunk%chunk_z = cz
        chunk%lod_level = lod
        chunk%active = .true.

        ! Determine vertex resolution based on LOD
        select case (lod)
        case (0); grid_res = 16 ! High detail
        case (1); grid_res = 8  ! Medium detail
        case default; grid_res = 4 ! Low detail (Far away)
        end select

        step_size = real(CHUNK_SIZE, c_float) / real(grid_res, c_float)
        quad_count = grid_res * grid_res

        allocate(chunk%mesh%vertices(quad_count * 6))
        allocate(chunk%mesh%normals(quad_count * 6))
        allocate(chunk%mesh%texcoords(quad_count * 6))
        chunk%mesh%vertex_count = quad_count * 6

        v_idx = 1
        do z = 0, grid_res - 1
            do x = 0, grid_res - 1
                ! World space coordinates
                wx0 = real(cx * CHUNK_SIZE, c_float) + real(x, c_float) * step_size
                wz0 = real(cz * CHUNK_SIZE, c_float) + real(z, c_float) * step_size
                wx1 = wx0 + step_size
                wz1 = wz0 + step_size

                ! Sample procedural heightmap
                h00 = get_terrain_height(wx0, wz0)
                h10 = get_terrain_height(wx1, wz0)
                h01 = get_terrain_height(wx0, wz1)
                h11 = get_terrain_height(wx1, wz1)

                ! Quad Triangle 1
                chunk%mesh%vertices(v_idx)   = Vec3(wx0, h00, wz0)
                chunk%mesh%vertices(v_idx+1) = Vec3(wx1, h10, wz0)
                chunk%mesh%vertices(v_idx+2) = Vec3(wx1, h11, wz1)

                chunk%mesh%texcoords(v_idx)   = Vec2(0.0_c_float, 0.0_c_float)
                chunk%mesh%texcoords(v_idx+1) = Vec2(1.0_c_float, 0.0_c_float)
                chunk%mesh%texcoords(v_idx+2) = Vec2(1.0_c_float, 1.0_c_float)

                ! Quad Triangle 2
                chunk%mesh%vertices(v_idx+3) = Vec3(wx0, h00, wz0)
                chunk%mesh%vertices(v_idx+4) = Vec3(wx1, h11, wz1)
                chunk%mesh%vertices(v_idx+5) = Vec3(wx0, h01, wz1)

                chunk%mesh%texcoords(v_idx+3) = Vec2(0.0_c_float, 0.0_c_float)
                chunk%mesh%texcoords(v_idx+4) = Vec2(1.0_c_float, 1.0_c_float)
                chunk%mesh%texcoords(v_idx+5) = Vec2(0.0_c_float, 1.0_c_float)

                ! Upward flat normals
                chunk%mesh%normals(v_idx)   = Vec3(0.0_c_float, 1.0_c_float, 0.0_c_float)
                chunk%mesh%normals(v_idx+1) = Vec3(0.0_c_float, 1.0_c_float, 0.0_c_float)
                chunk%mesh%normals(v_idx+2) = Vec3(0.0_c_float, 1.0_c_float, 0.0_c_float)
                chunk%mesh%normals(v_idx+3) = Vec3(0.0_c_float, 1.0_c_float, 0.0_c_float)
                chunk%mesh%normals(v_idx+4) = Vec3(0.0_c_float, 1.0_c_float, 0.0_c_float)
                chunk%mesh%normals(v_idx+5) = Vec3(0.0_c_float, 1.0_c_float, 0.0_c_float)

                v_idx = v_idx + 6
            end do
        end do
    end subroutine generate_chunk_mesh

    ! Updates chunk streaming grid around player coordinates
    subroutine terrain_update(cam, delta_time, key_state)
        type(Camera3D), intent(inout) :: cam
        real(c_double), intent(in) :: delta_time
        logical, intent(in) :: key_state(0:255)
        integer :: player_cx, player_cz, dx, dz, cx, cz, dist, lod
        real(c_float) :: dt, move_amount, current_h

        dt = real(delta_time, c_float)
        move_amount = terrain_speed * dt

        ! Camera Controls (Flight mode for terrain inspection)
        if (key_state(87)) then ! W
            cam%position%x = cam%position%x + cam%forward%x * move_amount
            cam%position%y = cam%position%y + cam%forward%y * move_amount
            cam%position%z = cam%position%z + cam%forward%z * move_amount
        end if
        if (key_state(83)) then ! S
            cam%position%x = cam%position%x - cam%forward%x * move_amount
            cam%position%y = cam%position%y - cam%forward%y * move_amount
            cam%position%z = cam%position%z - cam%forward%z * move_amount
        end if
        if (key_state(65)) then ! A
            cam%position%x = cam%position%x - cam%right%x * move_amount
            cam%position%y = cam%position%y - cam%right%y * move_amount
            cam%position%z = cam%position%z - cam%right%z * move_amount
        end if
        if (key_state(68)) then ! D
            cam%position%x = cam%position%x + cam%right%x * move_amount
            cam%position%y = cam%position%y + cam%right%y * move_amount
            cam%position%z = cam%position%z + cam%right%z * move_amount
        end if

        ! Collision: Keep camera above current terrain height
        current_h = get_terrain_height(cam%position%x, cam%position%z) + 3.0_c_float
        if (cam%position%y < current_h) cam%position%y = current_h

        ! Calculate current chunk index of player
        player_cx = nint(cam%position%x / real(CHUNK_SIZE, c_float))
        player_cz = nint(cam%position%z / real(CHUNK_SIZE, c_float))

        ! Re-stream surrounding chunk grid with distance-based LOD
        active_chunk_count = 0
        do dz = -VIEW_DISTANCE, VIEW_DISTANCE
            do dx = -VIEW_DISTANCE, VIEW_DISTANCE
                cx = player_cx + dx
                cz = player_cz + dz
                dist = max(abs(dx), abs(dz))

                ! Choose LOD: 0 (Near), 1 (Medium), 2 (Far)
                if (dist <= 1) then
                    lod = 0
                else if (dist == 2) then
                    lod = 1
                else
                    lod = 2
                end if

                active_chunk_count = active_chunk_count + 1
                if (allocated(active_chunks(active_chunk_count)%mesh%vertices)) &
                    deallocate(active_chunks(active_chunk_count)%mesh%vertices)

                call generate_chunk_mesh(active_chunks(active_chunk_count), cx, cz, lod)
            end do
        end do
    end subroutine terrain_update

end module game_terrain
