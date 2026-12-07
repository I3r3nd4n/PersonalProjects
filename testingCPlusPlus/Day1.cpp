#include <iostream>

int main() {
    std::string adjective1;
    std::string noun1;
    std::string noun2;
    std::string noun3;
    std::string adjective2;
    std::string action;
    std::cout << "Welcome to Brendan's Madlibs " << std::endl;
    std::cout << "=============================" << std::endl;
    std::cout << "Joe was very ____ so he went " << std::endl;
    std::cout << "to ____ and decided to buy a " << std::endl;
    std::cout << "____, but his buddy ____ was " << std::endl;
    std::cout << "____, so they decided to ____" << std::endl;
    std::cout << "=============================" << std::endl;
    std::cout << "Enter an adjective : ";
    std::cin >> adjective1;
    std::cout << "Enter an noun (preferably a place) : ";
    std::cin.ignore();
    getline(std::cin, noun1);
    std::cout << "Enter an noun (preferably an item) : ";
    std::cin.ignore();
    getline(std::cin, noun2);
    std::cout << "Enter an noun (preferably a name) : ";
    std::cin >> noun3;
    std::cout << "Enter an adjective : ";
    std::cin >> adjective2;
    std::cout << "Enter an action : ";
    std::cin.ignore();
    getline(std::cin, action);
    std::cout << "=============================" << std::endl;
    std::cout << "Joe was very " + adjective1 + " so he went " << std::endl;
    std::cout << "to " + noun1 + " and decided to buy a " << std::endl;
    std::cout << "" + noun2 + ", but his buddy " + noun3 + " was " << std::endl;
    std::cout << "" + adjective2 + ", so they decided to " + action << std::endl;
    std::cout << "=============================" << std::endl;




}
    // TIP See CLion help at <a href="https://www.jetbrains.com/help/clion/">jetbrains.com/help/clion/</a>. Also, you can try interactive lessons for CLion by selecting 'Help | Learn IDE Features' from the main menu.