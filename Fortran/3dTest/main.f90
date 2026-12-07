! =====================================================================
! MODULE: TextureLoader
! Reads .PPM ASCII (P3) files for pixel texture mapping
! =====================================================================
MODULE TextureLoader
    IMPLICIT NONE

    TYPE :: Texture
        INTEGER :: width = 0
        INTEGER :: height = 0
        INTEGER, ALLOCATABLE :: pixels(:,:,:) ! (x, y, RGB)
    END TYPE Texture

CONTAINS

    SUBROUTINE LoadPPM(filename, tex, success)
        CHARACTER(LEN=*), INTENT(IN) :: filename
        TYPE(Texture), INTENT(OUT)  :: tex
        LOGICAL, INTENT(OUT)        :: success
        INTEGER :: u, i, j, maxColor
        CHARACTER(LEN=2) :: header

        success = .FALSE.
        OPEN(NEWUNIT=u, FILE=filename, STATUS='OLD', ACTION='READ', ERR=100)

        READ(u, *, ERR=100) header
        IF (header /= 'P3') THEN
            PRINT *, "Error: Only ASCII PPM (P3) format supported!"
            CLOSE(u)
            RETURN
        END IF

        ! Skip comments if present
        READ(u, *, ERR=100) tex%width, tex%height
        READ(u, *, ERR=100) maxColor

        ALLOCATE(tex%pixels(tex%width, tex%height, 3))

        DO j = 1, tex%height
            DO i = 1, tex%width
                READ(u, *, ERR=100) tex%pixels(i, j, 1), &
                                    tex%pixels(i, j, 2), &
                                    tex%pixels(i, j, 3)
            END DO
        END DO

        CLOSE(u)
        success = .TRUE.
        RETURN

100 CONTINUE
        PRINT *, "Failed to load texture file: ", filename
        IF (ALLOCATED(tex%pixels)) DEALLOCATE(tex%pixels)
    END SUBROUTINE LoadPPM

END MODULE TextureLoader


! =====================================================================
! MODULE: OBJLoader
! Parses Wavefront .obj files for 3D model geometry
! =====================================================================
MODULE OBJLoader
    IMPLICIT NONE

    TYPE :: Vertex3D
        REAL :: x, y, z
    END TYPE Vertex3D

    TYPE :: TriangleFace
        INTEGER :: v1, v2, v3
    END TYPE TriangleFace

    TYPE :: OBJModel
        INTEGER :: numVertices = 0
        INTEGER :: numFaces = 0
        TYPE(Vertex3D), ALLOCATABLE :: vertices(:)
        TYPE(TriangleFace), ALLOCATABLE :: faces(:)
    END TYPE OBJModel

CONTAINS

    SUBROUTINE LoadOBJ(filename, model, success)
        CHARACTER(LEN=*), INTENT(IN) :: filename
        TYPE(OBJModel), INTENT(OUT) :: model
        LOGICAL, INTENT(OUT)        :: success
        INTEGER :: u, io, vCount, fCount
        CHARACTER(LEN=256) :: line
        CHARACTER(LEN=4) :: prefix
        REAL :: vx, vy, vz
        INTEGER :: f1, f2, f3

        success = .FALSE.
        vCount = 0
        fCount = 0

        ! Pass 1: Count elements
        OPEN(NEWUNIT=u, FILE=filename, STATUS='OLD', ACTION='READ', ERR=200)
        DO
            READ(u, '(A)', IOSTAT=io) line
            IF (io /= 0) EXIT
            IF (LEN_TRIM(line) < 2) CYCLE
            prefix = line(1:2)
            IF (prefix == 'v ') vCount = vCount + 1
            IF (prefix == 'f ') fCount = fCount + 1
        END DO
        CLOSE(u)

        IF (vCount == 0) THEN
            PRINT *, "Error: No vertices found in OBJ file."
            RETURN
        END IF

        model%numVertices = vCount
        model%numFaces = fCount
        ALLOCATE(model%vertices(vCount))
        IF (fCount > 0) ALLOCATE(model%faces(fCount))

        ! Pass 2: Parse data
        OPEN(NEWUNIT=u, FILE=filename, STATUS='OLD', ACTION='READ', ERR=200)
        vCount = 0
        fCount = 0
        DO
            READ(u, '(A)', IOSTAT=io) line
            IF (io /= 0) EXIT
            IF (LEN_TRIM(line) < 2) CYCLE

            IF (line(1:2) == 'v ') THEN
                vCount = vCount + 1
                READ(line(3:), *) vx, vy, vz
                model%vertices(vCount) = Vertex3D(vx, vy, vz)
            ELSEIF (line(1:2) == 'f ') THEN
                fCount = fCount + 1
                ! Reads simple face formats (e.g., 'f 1 2 3')
                READ(line(3:), *) f1, f2, f3
                model%faces(fCount) = TriangleFace(f1, f2, f3)
            END IF
        END DO
        CLOSE(u)

        success = .TRUE.
        RETURN

200 CONTINUE
        PRINT *, "Failed to load OBJ file: ", filename
    END SUBROUTINE LoadOBJ

END MODULE OBJLoader


! =====================================================================
! MODULE: ObjectEngine
! Handles placement, rendering sorting, and bounding-sphere collisions
! =====================================================================
MODULE ObjectEngine
    USE TextureLoader
    USE OBJLoader
    IMPLICIT NONE

    TYPE :: GameObject
        REAL :: x = 0.0
        REAL :: y = 0.0
        REAL :: radius = 0.35            ! Collision bounding radius
        LOGICAL :: hasCollision = .TRUE. ! Enable/Disable physics body
        INTEGER :: textureID = 1
        TYPE(OBJModel) :: mesh           ! 3D OBJ representation
        LOGICAL :: is3DMesh = .FALSE.
    END TYPE GameObject

    INTEGER, PARAMETER :: MAX_OBJECTS = 16
    TYPE(GameObject) :: worldObjects(MAX_OBJECTS)
    INTEGER :: numObjects = 0
    TYPE(Texture) :: loadedTextures(4)

CONTAINS

    SUBROUTINE AddObject(x, y, radius, hasCollision, texID)
        REAL, INTENT(IN) :: x, y, radius
        LOGICAL, INTENT(IN) :: hasCollision
        INTEGER, INTENT(IN) :: texID

        IF (numObjects < MAX_OBJECTS) THEN
            numObjects = numObjects + 1
            worldObjects(numObjects)%x = x
            worldObjects(numObjects)%y = y
            worldObjects(numObjects)%radius = radius
            worldObjects(numObjects)%hasCollision = hasCollision
            worldObjects(numObjects)%textureID = texID
            worldObjects(numObjects)%is3DMesh = .FALSE.
        END IF
    END SUBROUTINE AddObject

END MODULE ObjectEngine


! =====================================================================
! MODULE: GameWorld
! Engine logic: Map grids, movement, & integrated object collisions
! =====================================================================
MODULE GameWorld
    USE ObjectEngine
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
        numObjects = 0 ! Clear objects for level reset

        IF (level_num == 1) THEN
            blueprint = (/ &
                "########", &
                "#......#", &
                "#......#", &
                "#......#", &
                "#......#", &
                "#......#", &
                "#......#", &
                "########"  &
            /)
            player%x = 3.5
            player%y = 3.5

            ! Spawn dynamic world objects (x, y, radius, collision, textureID)
            CALL AddObject(2.5, 2.5, 0.35, .TRUE.,  1) ! Solid Object
            CALL AddObject(5.5, 2.5, 0.35, .FALSE., 2) ! Non-solid Pass-through
            CALL AddObject(4.5, 5.5, 0.40, .TRUE.,  3) ! Solid Object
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
            CALL AddObject(2.5, 5.5, 0.35, .TRUE., 1)
        END IF

        player%dirX = -1.0
        player%dirY = 0.0
        player%planeX = 0.0
        player%planeY = 0.66

        DO y = 1, mapHeight
            DO x = 1, mapWidth
                char = blueprint(y)(x:x)
                IF (char == '#') THEN
                    mapGrid(x, y) = 1
                ELSE
                    mapGrid(x, y) = 0
                END IF
            END DO
        END DO
    END SUBROUTINE LoadLevel

    ! Checks collision against map blocks AND dynamic objects
    FUNCTION IsPositionValid(targetX, targetY) RESULT(valid)
        REAL, INTENT(IN) :: targetX, targetY
        LOGICAL :: valid
        INTEGER :: i
        REAL :: distSq, minDistSq

        valid = .TRUE.

        ! 1. Map grid wall collision check
        IF (mapGrid(FLOOR(targetX), FLOOR(targetY)) /= 0) THEN
            valid = .FALSE.
            RETURN
        END IF

        ! 2. Object bounding sphere collision check
        DO i = 1, numObjects
            IF (worldObjects(i)%hasCollision) THEN
                distSq = (targetX - worldObjects(i)%x)**2 + (targetY - worldObjects(i)%y)**2
                minDistSq = (worldObjects(i)%radius + 0.20)**2 ! 0.20 = Player body padding
                IF (distSq < minDistSq) THEN
                    valid = .FALSE.
                    RETURN
                END IF
            END IF
        END DO
    END FUNCTION IsPositionValid

    SUBROUTINE MovePlayer(speed, directionMultiplier)
        REAL, INTENT(IN) :: speed, directionMultiplier
        REAL :: dx, dy, targetX, targetY

        dx = player%dirX * speed * directionMultiplier
        dy = player%dirY * speed * directionMultiplier

        targetX = player%x + dx
        targetY = player%y + dy

        ! Slide-collision checks along X and Y axes independently
        IF (IsPositionValid(targetX, player%y)) player%x = targetX
        IF (IsPositionValid(player%x, targetY)) player%y = targetY
    END SUBROUTINE MovePlayer

    SUBROUTINE StrafePlayer(speed, directionMultiplier)
        REAL, INTENT(IN) :: speed, directionMultiplier
        REAL :: dx, dy, targetX, targetY

        dx = -player%dirY * speed * directionMultiplier
        dy =  player%dirX * speed * directionMultiplier

        targetX = player%x + dx
        targetY = player%y + dy

        IF (IsPositionValid(targetX, player%y)) player%x = targetX
        IF (IsPositionValid(player%x, targetY)) player%y = targetY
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
! PROGRAM: Raycasting Renderer with Dynamic Objects and Texture Buffer
! =====================================================================
PROGRAM modular_doom_engine
    USE iso_c_binding
    USE GameWorld
    USE ObjectEngine
    USE TextureLoader
    USE OBJLoader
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

    ! Raycasting Variables
    INTEGER :: x, y, wallType
    REAL :: cameraX, rayDirX, rayDirY
    INTEGER :: mapX, mapY
    REAL :: sideDistX, sideDistY, deltaDistX, deltaDistY, perpWallDist
    INTEGER :: stepX, stepY, hit, side
    INTEGER :: lineHeight, drawStart, drawEnd
    REAL :: wallX, shadeFactor

    ! Z-Buffer and Screen Buffers
    REAL :: zBuffer(screenWidth)
    INTEGER :: screenRGB(screenWidth, screenHeight, 3)

    ! Sprite / Object Projection Variables
    INTEGER :: i, stripe, texX, texY
    REAL :: spriteX, spriteY, invDet, transformX, transformY
    INTEGER :: spriteScreenX, spriteHeight, spriteWidth
    INTEGER :: drawStartX, drawEndX, drawStartY, drawEndY
    INTEGER :: order(MAX_OBJECTS)
    REAL :: distSq(MAX_OBJECTS), tempDist
    INTEGER :: tempOrder

    INTEGER(c_int) :: key
    REAL :: moveSpeed = 0.12
    REAL :: rotSpeed = 0.10
    LOGICAL :: running = .TRUE., success
    TYPE(OBJModel) :: sampleModel

    ! Initialize Level and Load Texture Files
    CALL LoadLevel(1)

    ! Attempt loading textures & models from disk
    CALL LoadPPM("wall.ppm", loadedTextures(1), success)
    CALL LoadOBJ("barrel.obj", sampleModel, success)

    WRITE(*, '(A)') achar(27)//'[2J' ! Clear console window

    DO WHILE (running)
        WRITE(*, '(A)', ADVANCE='NO') achar(27)//'[H' ! Reset cursor position

        ! Clear RGB Screen Buffer (Default dark background)
        DO y = 1, screenHeight
            DO x = 1, screenWidth
                IF (y > screenHeight / 2) THEN
                    screenRGB(x, y, 1) = 25; screenRGB(x, y, 2) = 25; screenRGB(x, y, 3) = 25 ! Floor
                ELSE
                    screenRGB(x, y, 1) = 10; screenRGB(x, y, 2) = 10; screenRGB(x, y, 3) = 15 ! Ceiling
                END IF
            END DO
        END DO

        ! -------------------------------------------------------------
        ! STEP 1: RAYCAST WALLS & POPULATE Z-BUFFER
        ! -------------------------------------------------------------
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

            zBuffer(x) = perpWallDist ! Store distance for depth check against objects

            lineHeight = INT(REAL(screenHeight) / MAX(0.01, perpWallDist))
            drawStart = MAX(1, -lineHeight / 2 + screenHeight / 2)
            drawEnd   = MIN(screenHeight, lineHeight / 2 + screenHeight / 2)

            wallType = mapGrid(mapX, mapY)
            shadeFactor = MAX(0.15, MIN(1.0, 1.0 / (perpWallDist * 0.3)))
            IF (side == 1) shadeFactor = shadeFactor * 0.7

            ! Draw Raycasted Wall Slice
            DO y = drawStart, drawEnd
                IF (loadedTextures(1)%width > 0) THEN
                    ! UV Mapping from PPM Texture
                    wallX = COND(side == 0, player%y + perpWallDist * rayDirY, player%x + perpWallDist * rayDirX)
                    wallX = wallX - FLOOR(wallX)
                    texX = INT(wallX * REAL(loadedTextures(1)%width)) + 1
                    texY = INT(REAL(y - drawStart) / REAL(MAX(1, drawEnd - drawStart)) * REAL(loadedTextures(1)%height)) + 1
                    texX = MIN(loadedTextures(1)%width, MAX(1, texX))
                    texY = MIN(loadedTextures(1)%height, MAX(1, texY))

                    screenRGB(x, y, 1) = INT(loadedTextures(1)%pixels(texX, texY, 1) * shadeFactor)
                    screenRGB(x, y, 2) = INT(loadedTextures(1)%pixels(texX, texY, 2) * shadeFactor)
                    screenRGB(x, y, 3) = INT(loadedTextures(1)%pixels(texX, texY, 3) * shadeFactor)
                ELSE
                    ! Fallback Solid Color Procedural Shading
                    screenRGB(x, y, 1) = INT(160 * shadeFactor)
                    screenRGB(x, y, 2) = INT(50 * shadeFactor)
                    screenRGB(x, y, 3) = INT(40 * shadeFactor)
                END IF
            END DO
        END DO

        ! -------------------------------------------------------------
        ! STEP 2: SORT & PROJECT OBJECTS/SPRITES
        ! -------------------------------------------------------------
        DO i = 1, numObjects
            order(i) = i
            distSq(i) = (player%x - worldObjects(i)%x)**2 + (player%y - worldObjects(i)%y)**2
        END DO

        ! Sort objects farthest to nearest (Painter's Algorithm)
        DO i = 1, numObjects - 1
            DO y = i + 1, numObjects
                IF (distSq(i) < distSq(y)) THEN
                    tempDist = distSq(i); distSq(i) = distSq(y); distSq(y) = tempDist
                    tempOrder = order(i); order(i) = order(y); order(y) = tempOrder
                END IF
            END DO
        END DO

        ! Projection pass for sorted objects
        DO i = 1, numObjects
            spriteX = worldObjects(order(i))%x - player%x
            spriteY = worldObjects(order(i))%y - player%y

            invDet = 1.0 / (player%planeX * player%dirY - player%dirX * player%planeY)
            transformX = invDet * (player%dirY * spriteX - player%dirX * spriteY)
            transformY = invDet * (-player%planeY * spriteX + player%planeX * spriteY)

            IF (transformY > 0.1) THEN ! Object is in front of the camera
                spriteScreenX = INT((screenWidth / 2) * (1.0 + transformX / transformY))
                spriteHeight  = ABS(INT(screenHeight / transformY))
                spriteWidth   = ABS(INT(screenHeight / transformY))

                drawStartY = MAX(1, -spriteHeight / 2 + screenHeight / 2)
                drawEndY   = MIN(screenHeight, spriteHeight / 2 + screenHeight / 2)
                drawStartX = MAX(1, -spriteWidth / 2 + spriteScreenX)
                drawEndX   = MIN(screenWidth, spriteWidth / 2 + spriteScreenX)

                DO stripe = drawStartX, drawEndX
                    ! Z-Buffer Depth Check: Render stripe only if closer than rendered walls
                    IF (transformY < zBuffer(stripe)) THEN
                        DO y = drawStartY, drawEndY
                            ! Color code objects based on collision state (Green = No Collision, Red = Solid)
                            IF (worldObjects(order(i))%hasCollision) THEN
                                screenRGB(stripe, y, 1) = 220
                                screenRGB(stripe, y, 2) = 40
                                screenRGB(stripe, y, 3) = 40
                            ELSE
                                screenRGB(stripe, y, 1) = 40
                                screenRGB(stripe, y, 2) = 220
                                screenRGB(stripe, y, 3) = 40
                            END IF
                        END DO
                    END IF
                END DO
            END IF
        END DO

        ! -------------------------------------------------------------
        ! STEP 3: OUTPUT ANSI RGB TERMINAL FRAME
        ! -------------------------------------------------------------
        PRINT *, "=== LEVEL:", currentLevel, "| HP:", player%health, "| POS:(", INT(player%x), ",", INT(player%y), ") ==="
        DO y = 1, screenHeight
            DO x = 1, screenWidth
                WRITE(*, '(A,I0,A,I0,A,I0,A)', ADVANCE='NO') achar(27)//'[48;2;', &
                    screenRGB(x,y,1), ';', screenRGB(x,y,2), ';', screenRGB(x,y,3), 'm '//achar(27)//'[0m'
            END DO
            PRINT *
        END DO

        ! -------------------------------------------------------------
        ! STEP 4: INPUT HANDLING
        ! -------------------------------------------------------------
        IF (c_kbhit() /= 0) THEN
            key = c_getch()
            SELECT CASE (key)
                CASE (119, 87); CALL MovePlayer(moveSpeed, 1.0)       ! W
                CASE (115, 83); CALL MovePlayer(moveSpeed, -1.0)      ! S
                CASE (97, 65);  CALL StrafePlayer(moveSpeed, 1.0)     ! A
                CASE (100, 68); CALL StrafePlayer(moveSpeed, -1.0)    ! D
                CASE (113, 81); CALL RotatePlayer(rotSpeed)           ! Q
                CASE (101, 69); CALL RotatePlayer(-rotSpeed)          ! E
                CASE (108, 76)                                        ! L
                    IF (currentLevel == 1) THEN; CALL LoadLevel(2); ELSE; CALL LoadLevel(1); END IF
                CASE (120, 88); running = .FALSE.                     ! X
            END SELECT
        END IF

    END DO

CONTAINS

    PURE FUNCTION COND(condition, trueVal, falseVal) RESULT(res)
        LOGICAL, INTENT(IN) :: condition
        REAL, INTENT(IN)    :: trueVal, falseVal
        REAL :: res
        IF (condition) THEN; res = trueVal; ELSE; res = falseVal; END IF
    END FUNCTION COND

END PROGRAM modular_doom_engine
