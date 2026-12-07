#include <cmath>
#include <iostream>

int main() {
    std::string name;
    std::string radiusAnswer;
    float radius = 1.01;
    std::cout << "Welcome to Mech 1600 brother" << std::endl;
    std::cout << "Whats ur name bro? : " << std::endl;
    std::cin >> name;
    std::cout << name + ", what radius do you want? : " << std::endl;
    std::cin >> radius;
    float area = pow(radius,2) * std::numbers::pi;
    float circumference = radius * 2.0 * std::numbers::pi;
    std::cout << radius << std::endl;
    std::cout << area << std::endl;
    std::cout << circumference << std::endl;

}
