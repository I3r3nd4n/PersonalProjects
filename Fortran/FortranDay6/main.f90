program MainCarRunner
    implicit none

    ! 1. Engine & Gear Inputs
    real :: torque
    real :: rpms
    real :: transRatio
    real :: rearRatio
    real :: tireRadiusInches
    real :: carWeight

    real :: hp
    real :: wheelTorque
    real :: vehicleSpeed

    real :: tireRadiusFeet
    real :: propulsion

    real :: et
    real :: trapSpeed
    real :: zeroToSixty

    write(*,*) "Enter Engine Torque (lb-ft): "
    read(*,*) torque
    write(*,*) "Enter Engine RPM: "
    read(*,*) rpms
    write(*,*) "Enter Transmission Gear Ratio (e.g., 3.01): "
    read(*,*) transRatio
    write(*,*) "Enter Rear Axle Ratio (e.g., 3.73): "
    read(*,*) rearRatio
    write(*,*) "Enter Tire Loaded Radius (inches): "
    read(*,*) tireRadiusInches
    write(*,*) "Enter Vehicle Curb Weight (lbs): "
    read(*,*) carWeight

    ! 2. Perform Calculations
    hp = getHorsePower(torque, rpms)
    wheelTorque = getWheelTorque(torque, transRatio, rearRatio)
    vehicleSpeed = getMPH(rpms, transRatio, rearRatio, tireRadiusInches)

    ! Tire radius in feet for force calculations
    tireRadiusFeet = tireRadiusInches / 12.0
    propulsion = getPropulsion(wheelTorque, tireRadiusFeet)

    ! Performance Estimates
    et = getQuarterMileTime(carWeight, hp)
    trapSpeed = getQuarterMileSpeed(carWeight, hp)
    zeroToSixty = get0to60Time(propulsion, 50.0, 0.0, carWeight)

    ! 3. Display Results
    print*, "Engine Horsepower       : ", hp, " HP"
    print*, "Wheel Torque (90% eff.) : ", wheelTorque, " lb-ft"
    print*, "Tractive Force (Drive)  : ", propulsion, " lbs"
    print*, "Vehicle Speed in Gear   : ", vehicleSpeed, " MPH"
    print*, "Est. 0-60 mph Time      : ", zeroToSixty, " seconds"
    print*, "Est. 1/4 Mile ET        : ", et, " seconds"
    print*, "Est. 1/4 Mile Trap Speed: ", trapSpeed, " MPH"

contains

    pure real function getWheelTorque(engineTorque, tRatio, rRatio)
        implicit none
        real, intent(in) :: engineTorque, tRatio, rRatio
        getWheelTorque = engineTorque * tRatio * rRatio * 0.9
    end function getWheelTorque


    pure real function getMPH(engineRPM, tRatio, rRatio, tireRadius)
        implicit none
        real, intent(in) :: engineRPM, tRatio, rRatio, tireRadius
        getMPH = (engineRPM * tireRadius) / (168.0 * tRatio * rRatio)
    end function getMPH


    pure real function getRPM(MPH, tRatio, rRatio, tireRadius)
        implicit none
        real, intent(in) :: MPH, tRatio, rRatio, tireRadius
        getRPM = (MPH * rRatio * tRatio) / tireRadius
    end function getRPM


    pure real function getPropulsion(wheelTorque, tireRadius)
        implicit none
        real, intent(in) :: wheelTorque, tireRadius
        getPropulsion = wheelTorque / tireRadius
    end function getPropulsion


    pure real function getHorsePower(Torque, RPMs)
        implicit none
        real, intent(in) :: Torque, RPMs
        getHorsePower = (Torque * RPMs) / 5252.0
    end function getHorsePower


    pure real function get0to60Time(propulsion, dragCoefficient, angle, carWeight)
        implicit none
        real, intent(in) :: propulsion, dragCoefficient, angle, carWeight
        real :: g, mass, angleRadians, rollingResistanceCoeff, rollingResistanceForce, netForce, accel

        g = 32.174
        mass = carWeight / g
        angleRadians = angle * (3.14159265 / 180.0)

        rollingResistanceCoeff = 0.015
        rollingResistanceForce = rollingResistanceCoeff * carWeight * cos(angleRadians)

        netForce = propulsion - dragCoefficient - rollingResistanceForce

        if (netForce <= 0.0) then
            get0to60Time = 999.0
        else
            accel = netForce / mass
            get0to60Time = 88.0 / accel
        end if
    end function get0to60Time


    pure real function getQuarterMileTime(carWeight, HP)
        implicit none
        real, intent(in) :: carWeight, HP
        real :: FoxFormulaCons

        FoxFormulaCons = 6.269
        getQuarterMileTime = ((carWeight / HP)**(1.0 / 3.0)) * FoxFormulaCons
    end function getQuarterMileTime


    pure real function getQuarterMileSpeed(carWeight, HP)
        implicit none
        real, intent(in) :: carWeight, HP
        real :: FoxFormulaCons

        FoxFormulaCons = 230.0
        getQuarterMileSpeed = ((HP / carWeight)**(1.0 / 3.0)) * FoxFormulaCons
    end function getQuarterMileSpeed

end program MainCarRunner
