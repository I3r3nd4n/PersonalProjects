module obj_loader
    use engine_math, only: Vec2, Vec3
    use, intrinsic :: iso_c_binding
    implicit none

    type :: Mesh3D
        type(Vec3), allocatable :: vertices(:)  ! Positions
        type(Vec3), allocatable :: normals(:)   ! Normals
        type(Vec2), allocatable :: texcoords(:) ! UV Coordinates
        integer :: vertex_count = 0
    end type Mesh3D

contains

    subroutine load_obj_file(filename, mesh, status)
        character(len=*), intent(in) :: filename
        type(Mesh3D), intent(out) :: mesh
        logical, intent(out) :: status

        type(Vec3), allocatable :: temp_pos(:), temp_norm(:)
        type(Vec2), allocatable :: temp_uv(:)
        integer :: pos_count, norm_count, uv_count, face_count
        integer :: file_unit, io_err
        character(len=256) :: line
        real(c_float) :: x, y, z, u, v
        integer :: v1, v2, v3, t1, t2, t3, n1, n2, n3

        status = .false.
        pos_count = 0; norm_count = 0; uv_count = 0; face_count = 0

        open(newunit=file_unit, file=filename, status='old', action='read', iostat=io_err)
        if (io_err /= 0) return

        ! Pass 1: Count elements
        do
            read(file_unit, '(A)', iostat=io_err) line
            if (io_err /= 0) exit
            line = adjustl(line)
            if (len_trim(line) < 2 .or. line(1:1) == '#') cycle

            if (line(1:2) == 'v ') then
                pos_count = pos_count + 1
            else if (line(1:3) == 'vt ') then
                uv_count = uv_count + 1
            else if (line(1:3) == 'vn ') then
                norm_count = norm_count + 1
            else if (line(1:2) == 'f ') then
                face_count = face_count + 1
            end if
        end do

        if (pos_count == 0 .or. face_count == 0) then
            close(file_unit)
            return
        end if

        allocate(temp_pos(pos_count))
        if (norm_count > 0) allocate(temp_norm(norm_count))
        if (uv_count > 0) allocate(temp_uv(uv_count))

        allocate(mesh%vertices(face_count * 3))
        allocate(mesh%normals(face_count * 3))
        allocate(mesh%texcoords(face_count * 3))
        mesh%vertex_count = face_count * 3

        ! Pass 2: Parse data
        rewind(file_unit)
        pos_count = 0; norm_count = 0; uv_count = 0; face_count = 0

        do
            read(file_unit, '(A)', iostat=io_err) line
            if (io_err /= 0) exit
            line = adjustl(line)
            if (len_trim(line) < 2 .or. line(1:1) == '#') cycle

            if (line(1:2) == 'v ') then
                pos_count = pos_count + 1
                read(line(3:), *) x, y, z
                temp_pos(pos_count) = Vec3(x, y, z)

            else if (line(1:3) == 'vt ') then
                uv_count = uv_count + 1
                read(line(4:), *) u, v
                temp_uv(uv_count) = Vec2(u, v)

            else if (line(1:3) == 'vn ') then
                norm_count = norm_count + 1
                read(line(4:), *) x, y, z
                temp_norm(norm_count) = Vec3(x, y, z)

            else if (line(1:2) == 'f ') then
                call parse_face_indices(line(3:), v1, v2, v3, t1, t2, t3, n1, n2, n3)
                face_count = face_count + 1

                ! Positions
                mesh%vertices((face_count - 1) * 3 + 1) = temp_pos(v1)
                mesh%vertices((face_count - 1) * 3 + 2) = temp_pos(v2)
                mesh%vertices((face_count - 1) * 3 + 3) = temp_pos(v3)

                ! UV Mapping with Quad Wrapping Fallback
                if (uv_count > 0 .and. t1 > 0) then
                    mesh%texcoords((face_count - 1) * 3 + 1) = temp_uv(t1)
                    mesh%texcoords((face_count - 1) * 3 + 2) = temp_uv(t2)
                    mesh%texcoords((face_count - 1) * 3 + 3) = temp_uv(t3)
                else
                    if (mod(face_count, 2) /= 0) then
                        mesh%texcoords((face_count - 1) * 3 + 1) = Vec2(0.0_c_float, 0.0_c_float)
                        mesh%texcoords((face_count - 1) * 3 + 2) = Vec2(1.0_c_float, 0.0_c_float)
                        mesh%texcoords((face_count - 1) * 3 + 3) = Vec2(1.0_c_float, 1.0_c_float)
                    else
                        mesh%texcoords((face_count - 1) * 3 + 1) = Vec2(0.0_c_float, 0.0_c_float)
                        mesh%texcoords((face_count - 1) * 3 + 2) = Vec2(1.0_c_float, 1.0_c_float)
                        mesh%texcoords((face_count - 1) * 3 + 3) = Vec2(0.0_c_float, 1.0_c_float)
                    end if
                end if

                ! Normals
                if (norm_count > 0 .and. n1 > 0) then
                    mesh%normals((face_count - 1) * 3 + 1) = temp_norm(n1)
                    mesh%normals((face_count - 1) * 3 + 2) = temp_norm(n2)
                    mesh%normals((face_count - 1) * 3 + 3) = temp_norm(n3)
                else
                    mesh%normals((face_count - 1) * 3 + 1) = Vec3(0.0_c_float, 1.0_c_float, 0.0_c_float)
                    mesh%normals((face_count - 1) * 3 + 2) = Vec3(0.0_c_float, 1.0_c_float, 0.0_c_float)
                    mesh%normals((face_count - 1) * 3 + 3) = Vec3(0.0_c_float, 1.0_c_float, 0.0_c_float)
                end if
            end if
        end do

        close(file_unit)
        if (allocated(temp_pos)) deallocate(temp_pos)
        if (allocated(temp_norm)) deallocate(temp_norm)
        if (allocated(temp_uv)) deallocate(temp_uv)
        status = .true.
    end subroutine load_obj_file

    subroutine parse_face_indices(line_data, v1, v2, v3, t1, t2, t3, n1, n2, n3)
        character(len=*), intent(in) :: line_data
        integer, intent(out) :: v1, v2, v3, t1, t2, t3, n1, n2, n3
        character(len=256) :: clean_str
        integer :: i

        clean_str = line_data
        do i = 1, len_trim(clean_str)
            if (clean_str(i:i) == '/') clean_str(i:i) = ' '
        end do

        t1=0; t2=0; t3=0; n1=0; n2=0; n3=0
        read(clean_str, *, iostat=i) v1, t1, n1, v2, t2, n2, v3, t3, n3
        if (i /= 0) then
            read(clean_str, *, iostat=i) v1, n1, v2, n2, v3, n3
            if (i /= 0) read(clean_str, *, iostat=i) v1, v2, v3
        end if
    end subroutine parse_face_indices

end module obj_loader
