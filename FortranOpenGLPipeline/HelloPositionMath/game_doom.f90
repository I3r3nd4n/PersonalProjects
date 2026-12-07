module game_doom
    use engine_math, only: Vec3
    use mesh_manager, only: InstanceLibrary
    use engine_camera, only: Camera3D, camera_update_vectors
    use engine_scene_bridge, only: bridge_init_scene, bridge_spawn_entity
    use, intrinsic :: iso_c_binding
    implicit none

    real(c_float), save :: move_speed = 6.0_c_float
    real(c_float), save :: turn_speed = 90.0_c_float
    real(c_float), save :: player_radius = 0.4_c_float
    integer, save :: bullet_mesh_ref = 0

    integer, parameter :: MAP_W = 12, MAP_H = 12
    integer, save :: doom_level(12, 12) = reshape([ &
        1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, &
        1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 2, 1, &
        1, 0, 1, 1, 0, 1, 0, 1, 1, 1, 0, 1, &
        1, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 1, &
        1, 0, 1, 0, 1, 1, 1, 1, 0, 1, 0, 1, &
        1, 0, 0, 0, 1, 2, 0, 1, 0, 0, 0, 1, &
        1, 1, 1, 0, 1, 0, 0, 1, 0, 1, 1, 1, &
        1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, &
        1, 0, 1, 1, 1, 0, 1, 1, 1, 1, 0, 1, &
        1, 0, 1, 2, 0, 0, 0, 0, 2, 1, 0, 1, &
        1, 2, 0, 0, 1, 1, 1, 0, 0, 0, 0, 1, &
        1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1  &
    ], [12, 12])

contains

    subroutine doom_init(mesh_lib, cube_mesh_id, cam)
        type(InstanceLibrary), intent(inout) :: mesh_lib
        integer, intent(in) :: cube_mesh_id
        type(Camera3D), intent(inout) :: cam
        integer :: gx, gz, cell_val, dummy_id
        type(Vec3) :: pos

        call bridge_init_scene(400)
        bullet_mesh_ref = cube_mesh_id

        ! Clean single-layer world generation
        do gz = 1, MAP_H
            do gx = 1, MAP_W
                cell_val = doom_level(gx, gz)

                pos%x = real(gx - MAP_W/2, c_float) * 2.0_c_float
                pos%z = real(gz - MAP_H/2, c_float) * 2.0_c_float

                ! 1. Floor Tile (Y = -1.0)
                pos%y = -1.0_c_float
                dummy_id = bridge_spawn_entity(mesh_lib, cube_mesh_id, pos, 0)

                ! 2. Roof / Ceiling Tile (Y = 1.0)
                pos%y = 1.0_c_float
                dummy_id = bridge_spawn_entity(mesh_lib, cube_mesh_id, pos, 0)

                ! 3. Wall Block (Y = 0.0) or Collectible Item
                if (cell_val == 1) then
                    pos%y = 0.0_c_float
                    dummy_id = bridge_spawn_entity(mesh_lib, cube_mesh_id, pos, 1)
                else if (cell_val == 2) then
                    pos%y = -0.4_c_float
                    dummy_id = bridge_spawn_entity(mesh_lib, cube_mesh_id, pos, 2)
                end if
            end do
        end do

        ! Spawn Eye Position in open central cell
        cam%position = Vec3(0.0_c_float, 0.0_c_float, 0.0_c_float)
        cam%pitch = 0.0_c_float
        cam%yaw = -90.0_c_float
        call camera_update_vectors(cam)
    end subroutine doom_init

    subroutine doom_update(mesh_lib, cam, delta_time, key_state)
        type(InstanceLibrary), intent(inout) :: mesh_lib
        type(Camera3D), intent(inout) :: cam
        real(c_double), intent(in) :: delta_time
        logical, intent(inout) :: key_state(0:255)
        type(Vec3) :: target_pos, spawn_pos
        real(c_float) :: dt, move_dir_x, move_dir_z
        integer :: dummy_id

        dt = real(delta_time, c_float)

        ! In-place FPS Keyboard Rotation
        if (key_state(37)) cam%yaw = cam%yaw - turn_speed * dt ! Left Arrow
        if (key_state(39)) cam%yaw = cam%yaw + turn_speed * dt ! Right Arrow
        call camera_update_vectors(cam)

        move_dir_x = 0.0_c_float
        move_dir_z = 0.0_c_float

        if (key_state(87)) then ! W
            move_dir_x = move_dir_x + cam%forward%x
            move_dir_z = move_dir_z + cam%forward%z
        end if
        if (key_state(83)) then ! S
            move_dir_x = move_dir_x - cam%forward%x
            move_dir_z = move_dir_z - cam%forward%z
        end if
        if (key_state(65)) then ! A
            move_dir_x = move_dir_x - cam%right%x
            move_dir_z = move_dir_z - cam%right%z
        end if
        if (key_state(68)) then ! D
            move_dir_x = move_dir_x + cam%right%x
            move_dir_z = move_dir_z + cam%right%z
        end if

        ! Calculate requested movement vector
        target_pos = cam%position
        target_pos%x = cam%position%x + move_dir_x * move_speed * dt
        target_pos%z = cam%position%z + move_dir_z * move_speed * dt

        ! Axis-Separated Sliding Wall Collision Check
        if (.not. check_wall_collision(target_pos%x, cam%position%z)) then
            cam%position%x = target_pos%x
        end if
        if (.not. check_wall_collision(cam%position%x, target_pos%z)) then
            cam%position%z = target_pos%z
        end if

        cam%position%y = 0.0_c_float

        ! Firing Logic
        if (key_state(32)) then ! Spacebar
            spawn_pos%x = cam%position%x + cam%forward%x * 1.5_c_float
            spawn_pos%y = -0.2_c_float
            spawn_pos%z = cam%position%z + cam%forward%z * 1.5_c_float

            dummy_id = bridge_spawn_entity(mesh_lib, bullet_mesh_ref, spawn_pos, 4)
            key_state(32) = .false.
        end if
    end subroutine doom_update

    logical function check_wall_collision(px, pz)
        real(c_float), intent(in) :: px, pz
        integer :: gx, gz

        ! Convert world space coordinates to map grid indices
        gx = nint((px / 2.0_c_float) + real(MAP_W/2, c_float))
        gz = nint((pz / 2.0_c_float) + real(MAP_H/2, c_float))

        check_wall_collision = .false.

        if (gx >= 1 .and. gx <= MAP_W .and. gz >= 1 .and. gz <= MAP_H) then
            if (doom_level(gx, gz) == 1) then
                check_wall_collision = .true.
            end if
        else
            check_wall_collision = .true. ! Out-of-bounds containment
        end if
    end function check_wall_collision

end module game_doom
