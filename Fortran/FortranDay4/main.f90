! =====================================================================
! MODULE: GameWorld
! Central 2D overhead engine with unified, bug-free collision math
! =====================================================================
MODULE GameWorld
    IMPLICIT NONE

    TYPE :: PlayerState
        REAL :: x = 3.5
        REAL :: y = 3.5
        REAL :: dirX = -1.0
        REAL :: dirY = 0.0
        REAL :: planeX = 0.0
        REAL :: planeY = 0.66
        INTEGER :: health = 100
    END TYPE PlayerState

    TYPE(PlayerState), PUBLIC :: player

    INTEGER, PARAMETER, PUBLIC :: mapWidth = 8
    INTEGER, PARAMETER, PUBLIC :: mapHeight = 8
    INTEGER, PUBLIC :: mapGrid(mapWidth, mapHeight)
    INTEGER, PUBLIC :: currentLevel = 1

CONTAINS

    SUBROUTINE LoadLevel(level_num)
        INTEGER, INTENT(IN) :: level_num
        CHARACTER(LEN=8), DIMENSION(8) :: blueprint
        INTEGER :: x, y
        CHARACTER :: char

        currentLevel = level_num

        IF (level_num == 1) THEN
            blueprint = (/ &
                "########", &
                "#......#", &
                "#.SS.T.#", &
                "#......#", &
                "#.T..S.#", &
                "#.SS.T.#", &
                "#......#", &
                "########"  &
            /)
            player%x = 3.5
            player%y = 3.5
        ELSE
            blueprint = (/ &
                "########", &
                "#.#....#", &
                "#.###..#", &
                "#.....##", &
                "##.###.#", &
                "#....#.#", &
                "#..#...#", &
                "########"  &
            /)
            player%x = 4.5
            player%y = 1.5
        END IF

        player%dirX = -1.0
        player%dirY = 0.0
        player%planeX = 0.0
        player%planeY = 0.66

        DO y = 1, mapHeight
            DO x = 1, mapWidth
                char = blueprint(y)(x:x)
                SELECT CASE (char)
                    CASE ('#')
                        mapGrid(x, y) = 1
                    CASE ('S')
                        mapGrid(x, y) = 2
                    CASE ('T')
                        mapGrid(x, y) = 3
                    CASE DEFAULT
                        mapGrid(x, y) = 0
                END SELECT
            END DO
        END DO
    END SUBROUTINE LoadLevel

    ! Forward / Backward movement function
    SUBROUTINE MovePlayer(speed, directionMultiplier)
        REAL, INTENT(IN) :: speed, directionMultiplier
        REAL :: dx, dy, targetX, targetY
        REAL, PARAMETER :: collisionPad = 0.25
        INTEGER :: checkX, checkY

        dx = player%dirX * speed * directionMultiplier
        dy = player%dirY * speed * directionMultiplier

        targetX = player%x + dx
        targetY = player%y + dy

        checkX = FLOOR(targetX + SIGN(collisionPad, dx))
        IF (mapGrid(checkX, FLOOR(player%y + 0.5)) == 0) THEN
            player%x = targetX
        END IF

        checkY = FLOOR(targetY + SIGN(collisionPad, dy))
        IF (mapGrid(FLOOR(player%x + 0.5), checkY) == 0) THEN
            player%y = targetY
        END IF
    END SUBROUTINE MovePlayer

    ! Side-to-side Strafe function (A and D keys)
    SUBROUTINE StrafePlayer(speed, directionMultiplier)
        REAL, INTENT(IN) :: speed, directionMultiplier
        REAL :: dx, dy, targetX, targetY
        REAL, PARAMETER :: collisionPad = 0.25
        INTEGER :: checkX, checkY

        ! Perpendicular vector for strafing (-dirY, dirX)
        dx = -player%dirY * speed * directionMultiplier
        dy =  player%dirX * speed * directionMultiplier

        targetX = player%x + dx
        targetY = player%y + dy

        checkX = FLOOR(targetX + SIGN(collisionPad, dx))
        IF (mapGrid(checkX, FLOOR(player%y + 0.5)) == 0) THEN
            player%x = targetX
        END IF

        checkY = FLOOR(targetY + SIGN(collisionPad, dy))
        IF (mapGrid(FLOOR(player%x + 0.5), checkY) == 0) THEN
            player%y = targetY
        END IF
    END SUBROUTINE StrafePlayer

    SUBROUTINE RotatePlayer(angle)
        REAL, INTENT(IN) :: angle
        REAL :: oldDirX, oldPlaneX

        oldDirX = player%dirX
        player%dirX = player%dirX * COS(angle) - player%dirY * SIN(angle)
        player%dirY = oldDirX * SIN(angle) + player%dirY * COS(angle)

        oldPlaneX = player%planeX
        player%planeX = player%planeX * COS(angle) - player%planeY * SIN(angle)
        player%planeY = oldPlaneX * SIN(angle) + player%planeY * COS(angle)
    END SUBROUTINE RotatePlayer

END MODULE GameWorld


! =====================================================================
! PROGRAM: 3D Raycasting Renderer (Driven by GameWorld 2D Math)
! =====================================================================
PROGRAM modular_doom_engine
    USE iso_c_binding
    USE GameWorld
    IMPLICIT NONE

    INTERFACE
        FUNCTION c_kbhit() BIND(C, name="_kbhit")
            IMPORT :: c_int
            INTEGER(c_int) :: c_kbhit
        END FUNCTION
        FUNCTION c_getch() BIND(C, name="_getch")
            IMPORT :: c_int
            INTEGER(c_int) :: c_getch
        END FUNCTION
    END INTERFACE

    INTEGER, PARAMETER :: screenWidth = 100
    INTEGER, PARAMETER :: screenHeight = 35

    INTEGER :: x, y, wallType
    REAL :: cameraX, rayDirX, rayDirY
    INTEGER :: mapX, mapY
    REAL :: sideDistX, sideDistY
    REAL :: deltaDistX, deltaDistY
    REAL :: perpWallDist
    INTEGER :: stepX, stepY
    INTEGER :: hit, side
    INTEGER :: lineHeight, drawStart, drawEnd

    INTEGER :: screenWall(screenWidth, screenHeight)
    REAL :: screenShade(screenWidth, screenHeight)

    INTEGER(c_int) :: key
    REAL :: moveSpeed = 0.12
    REAL :: rotSpeed = 0.10
    LOGICAL :: running = .TRUE.

    REAL :: wallX, shadeFactor
    INTEGER :: r, g, b

    CALL LoadLevel(1)

    WRITE(*, '(A)') achar(27)//'[2J'

    DO WHILE (running)
        WRITE(*, '(A)', ADVANCE='NO') achar(27)//'[H'

        DO y = 1, screenHeight
            DO x = 1, screenWidth
                screenWall(x, y) = 0
                screenShade(x, y) = 0.0
            END DO
        END DO

        DO x = 1, screenWidth
            cameraX = 2.0 * REAL(x - 1) / REAL(screenWidth) - 1.0
            rayDirX = player%dirX + player%planeX * cameraX
            rayDirY = player%dirY + player%planeY * cameraX

            mapX = INT(player%x)
            mapY = INT(player%y)

            deltaDistX = ABS(1.0 / rayDirX)
            deltaDistY = ABS(1.0 / rayDirY)

            hit = 0

            IF (rayDirX < 0) THEN
                stepX = -1
                sideDistX = (player%x - REAL(mapX)) * deltaDistX
            ELSE
                stepX = 1
                sideDistX = (REAL(mapX) + 1.0 - player%x) * deltaDistX
            END IF

            IF (rayDirY < 0) THEN
                stepY = -1
                sideDistY = (player%y - REAL(mapY)) * deltaDistY
            ELSE
                stepY = 1
                sideDistY = (REAL(mapY) + 1.0 - player%y) * deltaDistY
            END IF

            DO WHILE (hit == 0)
                IF (sideDistX < sideDistY) THEN
                    sideDistX = sideDistX + deltaDistX
                    mapX = mapX + stepX
                    side = 0
                ELSE
                    sideDistY = sideDistY + deltaDistY
                    mapY = mapY + stepY
                    side = 1
                END IF
                IF (mapGrid(mapX, mapY) > 0) hit = 1
            END DO

            IF (side == 0) THEN
                perpWallDist = (REAL(mapX) - player%x + (1.0 - REAL(stepX)) / 2.0) / rayDirX
            ELSE
                perpWallDist = (REAL(mapY) - player%y + (1.0 - REAL(stepY)) / 2.0) / rayDirY
            END IF

            IF (perpWallDist > 0.0) THEN
                lineHeight = INT(REAL(screenHeight) / perpWallDist)
            ELSE
                lineHeight = screenHeight
            END IF

            drawStart = -lineHeight / 2 + screenHeight / 2
            IF (drawStart < 1) drawStart = 1
            drawEnd = lineHeight / 2 + screenHeight / 2
            IF (drawEnd > screenHeight) drawEnd = screenHeight

            IF (side == 0) THEN
                wallX = player%y + perpWallDist * rayDirY
            ELSE
                wallX = player%x + perpWallDist * rayDirX
            END IF
            wallX = wallX - FLOOR(wallX)

            wallType = mapGrid(mapX, mapY)
            shadeFactor = MAX(0.12, MIN(1.0, 1.0 / (perpWallDist * 0.28)))
            IF (side == 1) shadeFactor = shadeFactor * 0.65

            DO y = drawStart, drawEnd
                screenWall(x, y) = wallType
                screenShade(x, y) = shadeFactor
            END DO
        END DO

        PRINT *, "=== LEVEL: ", currentLevel, " | HP: ", player%health, " | W/S:Move A/D:Strafe Q/E:Turn L:Map X:Quit ==="
        DO y = 1, screenHeight
            WRITE(*, '(A)', ADVANCE='NO') " "
            DO x = 1, screenWidth
                IF (y >= screenHeight - 8 .AND. x >= screenWidth / 2 - 6 .AND. x <= screenWidth / 2 + 6) THEN
                    IF (y == screenHeight - 8 .OR. x == screenWidth / 2 - 6 .OR. x == screenWidth / 2 + 6) THEN
                        WRITE(*, '(A)', ADVANCE='NO') achar(27)//'[48;2;100;100;110mm'//achar(27)//'[0m'
                    ELSE
                        WRITE(*, '(A)', ADVANCE='NO') achar(27)//'[48;2;60;60;70mm'//achar(27)//'[0m'
                    END IF
                ELSEIF (screenWall(x, y) == 0) THEN
                    IF (y > screenHeight / 2) THEN
                        IF (MOD(x + y, 5) < 2) THEN
                            WRITE(*, '(A)', ADVANCE='NO') achar(27)//'[48;2;35;35;42mm'//achar(27)//'[0m'
                        ELSE
                            WRITE(*, '(A)', ADVANCE='NO') achar(27)//'[48;2;22;22;28mm'//achar(27)//'[0m'
                        END IF
                    ELSE
                        WRITE(*, '(A)', ADVANCE='NO') achar(27)//'[48;2;14;14;20mm'//achar(27)//'[0m'
                    END IF
                ELSE
                    shadeFactor = screenShade(x, y)

                    SELECT CASE (screenWall(x, y))
                        CASE (1)
                            IF (MOD(y, 4) == 0 .OR. MOD(INT(x * 3.5), 9) == 0) shadeFactor = shadeFactor * 0.45
                            r = INT(150 * shadeFactor); g = INT(50 * shadeFactor); b = INT(45 * shadeFactor)
                        CASE (2)
                            IF (MOD(y, 7) == 0 .OR. MOD(INT(x * 2.0), 14) == 0) shadeFactor = shadeFactor * 0.35
                            r = INT(80 * shadeFactor); g = INT(90 * shadeFactor); b = INT(110 * shadeFactor)
                        CASE (3)
                            IF (MOD(y, 3) == 0) shadeFactor = shadeFactor * 0.65
                            r = INT(60 * shadeFactor); g = INT(120 * shadeFactor); b = INT(70 * shadeFactor)
                        CASE DEFAULT
                            r = 70; g = 70; b = 70
                    END SELECT

                    WRITE(*, '(A,I0,A,I0,A,I0,A)', ADVANCE='NO') &
                        achar(27)//'[48;2;', r, ';', g, ';', b, 'm '//achar(27)//'[0m'
                END IF
            END DO
            PRINT *
        END DO
        PRINT *, "----------------------------------------------------------------------------------------------------"

        IF (c_kbhit() /= 0) THEN
            key = c_getch()
            SELECT CASE (key)
                CASE (119, 87) ! 'w' or 'W' (Forward)
                    CALL MovePlayer(moveSpeed, 1.0)
                CASE (115, 83) ! 's' or 'S' (Backward)
                    CALL MovePlayer(moveSpeed, -1.0)
                CASE (97, 65)  ! 'a' or 'A' (Strafe Left)
                    CALL StrafePlayer(moveSpeed, 1.0)
                CASE (100, 68) ! 'd' or 'D' (Strafe Right)
                    CALL StrafePlayer(moveSpeed, -1.0)
                CASE (113, 81) ! 'q' or 'Q' (Turn Left)
                    CALL RotatePlayer(rotSpeed)
                CASE (101, 69) ! 'e' or 'E' (Turn Right)
                    CALL RotatePlayer(-rotSpeed)
                CASE (108, 76) ! 'l' or 'L' (Toggle Map Level)
                    IF (currentLevel == 1) THEN
                        CALL LoadLevel(2)
                    ELSE
                        CALL LoadLevel(1)
                    END IF
                CASE (120, 88) ! 'x' or 'X' (Quit)
                    running = .FALSE.
            END SELECT
        END IF

    END DO

    PRINT *, "Thanks for playing 2D-Driven Modular Fortran Doom!"

END PROGRAM modular_doom_engine
