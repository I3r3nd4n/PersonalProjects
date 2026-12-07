module mesh_manager
    use engine_math, only: Vec2, Vec3, Mat4, mat4_identity
    use obj_loader, only: Mesh3D, load_obj_file
    use, intrinsic :: iso_c_binding
    implicit none

    public :: ObjectInstance, InstanceLibrary, lib_init, lib_load_mesh, lib_spawn_instance, instance_get_transform

    type :: ObjectInstance
        integer :: mesh_id = 0
        type(Vec3) :: position = Vec3(0.0_c_float, 0.0_c_float, 0.0_c_float)
        type(Vec3) :: rotation = Vec3(0.0_c_float, 0.0_c_float, 0.0_c_float)
        type(Vec3) :: scale    = Vec3(1.0_c_float, 1.0_c_float, 1.0_c_float)
        logical :: active      = .true.
    end type ObjectInstance

    type :: InstanceLibrary
        type(Mesh3D), allocatable :: loaded_meshes(:)
        type(ObjectInstance), allocatable :: instances(:)
        integer :: mesh_count = 0
        integer :: instance_count = 0
    end type InstanceLibrary

contains

    subroutine lib_init(lib, max_meshes, max_instances)
        type(InstanceLibrary), intent(out) :: lib
        integer, intent(in) :: max_meshes, max_instances

        allocate(lib%loaded_meshes(max_meshes))
        allocate(lib%instances(max_instances))
        lib%mesh_count = 0
        lib%instance_count = 0
    end subroutine lib_init

    integer function lib_load_mesh(lib, filename)
        type(InstanceLibrary), intent(inout) :: lib
        character(len=*), intent(in) :: filename
        logical :: success
        integer :: mesh_id, i
        character(len=256) :: full_path

        mesh_id = lib%mesh_count + 1

        ! 1. Primary lookup: assets/3d_models/
        full_path = "assets/3d_models/" // filename
        call load_obj_file(trim(full_path), lib%loaded_meshes(mesh_id), success)

        ! 2. Fallback lookup: bin/Debug/assets/3d_models/
        if (.not. success) then
            full_path = "bin/Debug/assets/3d_models/" // filename
            call load_obj_file(trim(full_path), lib%loaded_meshes(mesh_id), success)
        end if

        ! 3. Fallback lookup: Root path
        if (.not. success) then
            call load_obj_file(filename, lib%loaded_meshes(mesh_id), success)
        end if

        if (success) then
            lib%mesh_count = mesh_id

            ! Generate Quad UV mapping if missing
            if (lib%loaded_meshes(mesh_id)%vertex_count == 36) then
                do i = 1, 36, 6
                    lib%loaded_meshes(mesh_id)%texcoords(i)     = Vec2(0.0_c_float, 0.0_c_float)
                    lib%loaded_meshes(mesh_id)%texcoords(i + 1) = Vec2(1.0_c_float, 0.0_c_float)
                    lib%loaded_meshes(mesh_id)%texcoords(i + 2) = Vec2(1.0_c_float, 1.0_c_float)

                    lib%loaded_meshes(mesh_id)%texcoords(i + 3) = Vec2(0.0_c_float, 0.0_c_float)
                    lib%loaded_meshes(mesh_id)%texcoords(i + 4) = Vec2(1.0_c_float, 1.0_c_float)
                    lib%loaded_meshes(mesh_id)%texcoords(i + 5) = Vec2(0.0_c_float, 1.0_c_float)
                end do
            end if

            lib_load_mesh = mesh_id
        else
            print *, "Error: Failed to load OBJ mesh file: ", trim(filename)
            lib_load_mesh = 0
        end if
    end function lib_load_mesh

    integer function lib_spawn_instance(lib, mesh_id, position)
        type(InstanceLibrary), intent(inout) :: lib
        integer, intent(in) :: mesh_id
        type(Vec3), intent(in) :: position
        integer :: inst_id

        inst_id = lib%instance_count + 1
        lib%instances(inst_id)%mesh_id = mesh_id
        lib%instances(inst_id)%position = position
        lib%instances(inst_id)%rotation = Vec3(0.0_c_float, 0.0_c_float, 0.0_c_float)
        lib%instances(inst_id)%scale    = Vec3(1.0_c_float, 1.0_c_float, 1.0_c_float)
        lib%instances(inst_id)%active   = .true.

        lib%instance_count = inst_id
        lib_spawn_instance = inst_id
    end function lib_spawn_instance

    type(Mat4) function instance_get_transform(inst)
        type(ObjectInstance), intent(in) :: inst
        type(Mat4) :: res

        res = mat4_identity()
        res%m(1, 1) = inst%scale%x
        res%m(2, 2) = inst%scale%y
        res%m(3, 3) = inst%scale%z

        res%m(1, 4) = inst%position%x
        res%m(2, 4) = inst%position%y
        res%m(3, 4) = inst%position%z

        instance_get_transform = res
    end function instance_get_transform

end module mesh_manager
