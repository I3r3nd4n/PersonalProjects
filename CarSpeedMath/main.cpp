#include <iostream>
#include <cmath>

// TIP To <b>Run</b> code, press <shortcut actionId="Run"/> or click the <icon src="AllIcons.Actions.Execute"/> icon in the gutter.
float getHorsePower(float Torque,float RPMs);
float getWheelTorque(float engineTorque, float tRatio, float rRatio);
float getMPH(float engineRPM, float tRatio, float rRatio, float tireRadiusInches);
float getRPM(float mph, float tRatio, float rRatio, float tireRadiusInches);
float getPropulsion(float wheelTorque, float tireRadiusFeet);
float get0to60Time(float propulsionForce, float dragForce, float angleDegrees, float carWeightLbs);
float getQuarterMileTime(float carWeightLbs, float hp);
float getQuarterMileSpeed(float carWeightLbs, float hp);

int main() {
    std::cout << "=== Vehicle Dynamics Calculator ===" << std::endl << std::endl;

    // 1. Engine & Gear Inputs
    float torque, rpms, transRatio, rearRatio, tireRadiusInches, carWeight;

    std::cout << "Enter Engine Torque (lb-ft): ";
    std::cin >> torque;
    std::cout << "Enter Engine RPM: ";
    std::cin >> rpms;
    std::cout << "Enter Transmission Gear Ratio (e.g., 3.01): ";
    std::cin >> transRatio;
    std::cout << "Enter Rear Axle Ratio (e.g., 3.73): ";
    std::cin >> rearRatio;
    std::cout << "Enter Tire Loaded Radius (inches): ";
    std::cin >> tireRadiusInches;
    std::cout << "Enter Vehicle Curb Weight (lbs): ";
    std::cin >> carWeight;

    std::cout << "\n-----------------------------------" << std::endl;

    // 2. Perform Calculations
    float hp = getHorsePower(torque, rpms);
    float wheelTorque = getWheelTorque(torque, transRatio, rearRatio);
    float vehicleSpeed = getMPH(rpms, transRatio, rearRatio, tireRadiusInches);

    // Tire radius in feet for force calculations
    float tireRadiusFeet = tireRadiusInches / 12.0f;
    float propulsion = getPropulsion(wheelTorque, tireRadiusFeet);

    // Performance Estimates
    float et = getQuarterMileTime(carWeight, hp);
    float trapSpeed = getQuarterMileSpeed(carWeight, hp);
    float zeroToSixty = get0to60Time(propulsion, 50.0f /* est. drag lbs */, 0.0f /* flat ground */, carWeight);

    // 3. Display Results
    std::cout << "Engine Horsepower       : " << hp << " HP" << std::endl;
    std::cout << "Wheel Torque (90% eff.) : " << wheelTorque << " lb-ft" << std::endl;
    std::cout << "Tractive Force (Drive)  : " << propulsion << " lbs" << std::endl;
    std::cout << "Vehicle Speed in Gear   : " << vehicleSpeed << " MPH" << std::endl;
    std::cout << "Est. 0-60 mph Time      : " << zeroToSixty << " seconds" << std::endl;
    std::cout << "Est. 1/4 Mile ET        : " << et << " seconds" << std::endl;
    std::cout << "Est. 1/4 Mile Trap Speed: " << trapSpeed << " MPH" << std::endl;

    return 0;
}

float getWheelTorque(float engineTorque,float tRatio,float rRatio) {
    float wheelTorque = engineTorque * tRatio * rRatio * 0.9;
    return wheelTorque;
}

float getMPH(float engineRPM,float tRatio,float rRatio,float tireRadius) {
    float MPH = (engineRPM * tireRadius) / (168*tRatio*rRatio);
    return MPH;
}

float getRPM(float MPH,float tRatio,float rRatio,float tireRadius) {
    float eRPM = (MPH * rRatio * tRatio) / tireRadius;
    return eRPM;
}

float getPropulsion(float wheelTorque,float tireRadius) {
    float propulsion = wheelTorque / tireRadius;
    return propulsion;
}

float getHorsePower(float Torque,float RPMs) {
    float HP = (Torque*RPMs)/5252;
    return HP;
}

float get0to60Time(float propulsion, float dragCoefficient, float angle,float carWeight) {
    const float g = 32.174f; // Gravity in ft/s^2
    float mass = carWeight / g; // Mass in Slugs

        // Convert angle to radians for std::cos
    float angleRadians = angle * (3.14159f / 180.0f);

    float rollingResistanceCoeff = 0.015f;
    float rollingResistanceForce = rollingResistanceCoeff * carWeight * std::cos(angleRadians);

    float netForce = propulsion - dragCoefficient - rollingResistanceForce;
    if (netForce <= 0) return 999.0f; // Vehicle cannot accelerate

    float accel = netForce / mass;
    return 88.0f / accel;
}

float getQuarterMileTime(float carWeight,float HP) {
    float FoxFormulaCons = 6.269;
    float quarterMileTime = cbrt((carWeight / HP))*FoxFormulaCons;
    return quarterMileTime;
}

float getQuarterMileSpeed(float carWeight,float HP) {
    float FoxFormulaCons = 230;
    float getQuarterMileSpeed = cbrt((HP / carWeight))*FoxFormulaCons;
    return getQuarterMileSpeed;
}