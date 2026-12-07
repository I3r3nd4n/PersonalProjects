module game_dungeon
    use engine_math, only: Vec3
    use mesh_manager, only: InstanceLibrary
    use engine_camera, only: Camera3D, camera_update_vectors
    use engine_scene_bridge, only: bridge_init_scene, bridge_spawn_entity, scene_entities, entity_count
    use, intrinsic :: iso_c_binding
    implicit none

    integer, save :: player_entity_id = 0
    integer, save :: coins_collected = 0
    real(c_float), save :: player_speed = 5.0_c_float

    ! 8x8 Dungeon Map (1 = Wall, 2 = Coin, 0 = Open Floor)
    integer, parameter :: MAP_W = 8, MAP_H = 8
    integer, save :: dungeon_map(8, 8) = reshape([ &
        1, 1, 1, 1, 1, 1, 1, 1, &
        1, 0, 0, 2, 0, 0, 0, 1, &
        1, 0, 1, 1, 1, 0, 0, 1, &
        1, 0, 1, 2, 1, 0, 1, 1, &
        1, 0, 0, 0, 0, 2, 0, 1, &
        1, 1, 1, 0, 1, 1, 0, 1, &
        1, 2, 0, 0, 0, 1, 0, 1, &
        1, 1, 1, 1, 1, 1, 1, 1  &
    ], [8, 8])

contains

    subroutine dungeon_init(mesh_lib, cube_mesh_id, cam)
        type(InstanceLibrary), intent(inout) :: mesh_lib
        integer, intent(in) :: cube_mesh_id
        type(Camera3D), intent(inout) :: cam
        integer :: gx, gz, cell_val, dummy_id
        type(Vec3) :: pos, scale

        call bridge_init_scene(150)
        coins_collected = 0

        ! 1. Build Dungeon Level (Walls, Floors, and Coins)
        do gz = 1, MAP_H
            do gx = 1, MAP_W
                cell_val = dungeon_map(gx, gz)

                ! World position center offset
                pos%x = real(gx - MAP_W/2, c_float) * 2.0_c_float
                pos%z = real(gz - MAP_H/2, c_float) * 2.0_c_float

                ! ALWAYS spawn a floor slab under every cell at Y = -1.0
                pos%y = -1.0_c_float
                scale = Vec3(1.0_c_float, 0.1_c_float, 1.0_c_float)
                dummy_id = bridge_spawn_entity(mesh_lib, cube_mesh_id, pos, 0) ! Type 0 = Floor

                ! Spawn Walls or Collectibles on top
                if (cell_val == 1) then ! Wall Block
                    pos%y = 0.0_c_float
                    dummy_id = bridge_spawn_entity(mesh_lib, cube_mesh_id, pos, 1) ! Type 1 = Wall
                else if (cell_val == 2) then ! Coin Collectible
                    pos%y = -0.3_c_float
                    dummy_id = bridge_spawn_entity(mesh_lib, cube_mesh_id, pos, 2) ! Type 2 = Coin
                end if
            end do
        end do

        ! 2. Spawn Player Entity in open space
        pos = Vec3(-2.0_c_float, -0.2_c_float, -2.0_c_float)
        player_entity_id = bridge_spawn_entity(mesh_lib, cube_mesh_id, pos, 3) ! Type 3 = Player

        ! 3. Configure Chase Camera Angle
        cam%pitch = -45.0_c_float
        cam%yaw = -90.0_c_float
        call camera_update_vectors(cam)
    end subroutine dungeon_init

    subroutine dungeon_update(cam, delta_time, key_state)
        type(Camera3D), intent(inout) :: cam
        real(c_double), intent(in) :: delta_time
        logical, intent(in) :: key_state(0:255)
        integer :: i
        real(c_float) :: dist_x, dist_z, dist, move_step

        if (player_entity_id == 0) return
        move_step = player_speed * real(delta_time, c_float)

        ! WASD Direct Grid World Axis Movement
        if (key_state(87)) scene_entities(player_entity_id)%position%z = scene_entities(player_entity_id)%position%z - move_step ! W (North)
        if (key_state(83)) scene_entities(player_entity_id)%position%z = scene_entities(player_entity_id)%position%z + move_step ! S (South)
        if (key_state(65)) scene_entities(player_entity_id)%position%x = scene_entities(player_entity_id)%position%x - move_step ! A (West)
        if (key_state(68)) scene_entities(player_entity_id)%position%x = scene_entities(player_entity_id)%position%x + move_step ! D (East)

        ! Camera follows player smoothly from an elevated top-down perspective
        cam%position%x = scene_entities(player_entity_id)%position%x
        cam%position%y = scene_entities(player_entity_id)%position%y + 8.0_c_float
        cam%position%z = scene_entities(player_entity_id)%position%z + 8.0_c_float

        ! Check Pickups
        do i = 1, entity_count
            if (scene_entities(i)%entity_type == 2 .and. scene_entities(i)%active) then
                dist_x = scene_entities(player_entity_id)%position%x - scene_entities(i)%position%x
                dist_z = scene_entities(player_entity_id)%position%z - scene_entities(i)%position%z
                dist = sqrt(dist_x*dist_x + dist_z*dist_z)

                if (dist < 1.2_c_float) then
                    scene_entities(i)%active = .false.
                    coins_collected = coins_collected + 1
                    print *, "Coin collected! Score:", coins_collected
                end if
            end if
        end do
    end subroutine dungeon_update

end module game_dungeon
