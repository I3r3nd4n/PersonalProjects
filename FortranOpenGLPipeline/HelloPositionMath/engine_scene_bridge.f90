module engine_scene_bridge
    use engine_math, only: Vec3
    use mesh_manager, only: InstanceLibrary, lib_spawn_instance
    use, intrinsic :: iso_c_binding
    implicit none

    type :: SceneEntity
        integer :: instance_id = 0
        integer :: entity_type = 0 ! 0 = Floor, 1 = Wall, 2 = Coin, 3 = Player, 4 = Bullet
        type(Vec3) :: position = Vec3(0.0_c_float, 0.0_c_float, 0.0_c_float)
        logical :: active      = .true.
    end type SceneEntity

    type(SceneEntity), allocatable, save :: scene_entities(:)
    integer, save :: entity_count = 0

contains

    subroutine bridge_init_scene(max_entities)
        integer, intent(in) :: max_entities
        if (allocated(scene_entities)) deallocate(scene_entities)
        allocate(scene_entities(max_entities))
        entity_count = 0
    end subroutine bridge_init_scene

    integer function bridge_spawn_entity(mesh_lib, mesh_id, pos, entity_type)
        type(InstanceLibrary), intent(inout) :: mesh_lib
        integer, intent(in) :: mesh_id, entity_type
        type(Vec3), intent(in) :: pos
        integer :: inst_id

        inst_id = lib_spawn_instance(mesh_lib, mesh_id, pos)

        entity_count = entity_count + 1
        scene_entities(entity_count)%instance_id = inst_id
        scene_entities(entity_count)%entity_type = entity_type
        scene_entities(entity_count)%position = pos
        scene_entities(entity_count)%active = .true.

        bridge_spawn_entity = entity_count
    end function bridge_spawn_entity

    subroutine bridge_load_grid_map(mesh_lib, wall_mesh_id, coin_mesh_id, grid_map, map_w, map_h)
        type(InstanceLibrary), intent(inout) :: mesh_lib
        integer, intent(in) :: wall_mesh_id, coin_mesh_id, map_w, map_h
        integer, intent(in) :: grid_map(map_w, map_h)
        integer :: gx, gz, cell_val, dummy_id
        type(Vec3) :: pos

        do gz = 1, map_h
            do gx = 1, map_w
                cell_val = grid_map(gx, gz)
                pos%x = real(gx - map_w/2, c_float) * 2.0_c_float
                pos%z = real(gz - map_h/2, c_float) * 2.0_c_float
                pos%y = 0.0_c_float

                if (cell_val == 1) then
                    dummy_id = bridge_spawn_entity(mesh_lib, wall_mesh_id, pos, 1)
                else if (cell_val == 2) then
                    pos%y = -0.3_c_float
                    dummy_id = bridge_spawn_entity(mesh_lib, coin_mesh_id, pos, 2)
                end if
            end do
        end do
    end subroutine bridge_load_grid_map

end module engine_scene_bridge
