#include <iostream>
#include <conio.h>
#include <vector>
#include <cstdlib>

int main() {
    std::vector<std::string> firstNames = {"Joe", "Sally", "Greg", "Bob", "Martha", "Sam", "Peter", "Max", "Lilly"};
    std::vector<std::string> lastNames = {"Smith", "Huckleberry", "Morgan", "Beth", "Washington", "Allen", "Grayson"};
    std::vector<std::string> items = {"Soda Can","Car Keys","Pocket Knife","Phone","Tv Stand","Fork","Engine Starter","Football","Glasses","Extension Cord","laundry basket","cartoon sign"};
    std::vector<std::string> room = {"bathroom","dinning room","east hallway","upstairs bedroom","basement","attic","stairwell","garden","basement bathroom","gym","garage","downstairs bedroom","kitchen"};

    std::vector<std::string> player1 = {firstNames[rand() % firstNames.size()],lastNames[rand() % lastNames.size()],items[rand() % items.size()],room[rand() % room.size()]};
    std::vector<std::string> player2 = {firstNames[rand() % firstNames.size()],lastNames[rand() % lastNames.size()],items[rand() % items.size()],room[rand() % room.size()]};
    std::vector<std::string> player3 = {firstNames[rand() % firstNames.size()],lastNames[rand() % lastNames.size()],items[rand() % items.size()],room[rand() % room.size()]};
    std::vector<std::string> player4 = {firstNames[rand() % firstNames.size()],lastNames[rand() % lastNames.size()],items[rand() % items.size()],room[rand() % room.size()]};
    std::vector<std::string> player5 = {firstNames[rand() % firstNames.size()],lastNames[rand() % lastNames.size()],items[rand() % items.size()],room[rand() % room.size()]};
    std::vector<std::string> player6 = {firstNames[rand() % firstNames.size()],lastNames[rand() % lastNames.size()],items[rand() % items.size()],room[rand() % room.size()]};
    std::vector<std::string> player7 = {firstNames[rand() % firstNames.size()],lastNames[rand() % lastNames.size()],items[rand() % items.size()],room[rand() % room.size()]};
    std::vector<std::string> player8 = {firstNames[rand() % firstNames.size()],lastNames[rand() % lastNames.size()],items[rand() % items.size()],room[rand() % room.size()]};
    std::vector<std::string> player9 = {firstNames[rand() % firstNames.size()],lastNames[rand() % lastNames.size()],items[rand() % items.size()],room[rand() % room.size()]};
    std::vector<std::string> player10 = {firstNames[rand() % firstNames.size()],lastNames[rand() % lastNames.size()],items[rand() % items.size()],room[rand() % room.size()]};

    bool gamerunning = true;
        bool win = false;
    std::string outcome;
        int cluekiller = (std::rand() % 10) + 1;
    std::string cluekillerstring;

        int trys = 3;

    if (cluekiller == 1) {
        cluekillerstring = "player1";
    }else if (cluekiller == 2) {
            cluekillerstring = "player2";
    }else if (cluekiller == 3) {
            cluekillerstring = "player3";
    }else if (cluekiller == 4) {
            cluekillerstring = "player4";
    }else if (cluekiller == 5) {
            cluekillerstring = "player5";
    }else if (cluekiller == 6) {
            cluekillerstring = "player6";
    }else if (cluekiller == 7) {
            cluekillerstring = "player7";
    }else if (cluekiller == 8) {
            cluekillerstring = "player8";
    }else if (cluekiller == 9) {
            cluekillerstring = "player9";
    }else if (cluekiller == 10) {
            cluekillerstring = "player10";
    }
    while (gamerunning) {
            if (trys == 0) {
                    gamerunning = false;
            }
            std::cout << ("press g to make a guess, q to question, and v to vouch");
            std::cin >> outcome;
                if (outcome == "q") {
                        std::cout << ("type {player[number]} to ask them the question");
                        std::cin >> outcome;
                        if (outcome == cluekillerstring) {
                                std::cout << firstNames[rand() % firstNames.size()] + "," + lastNames[rand() % lastNames.size()] + "," + items[rand() % items.size()] + "," + room[rand() % room.size()] << std::endl;
                        }else if (outcome == "player1") {
                                std::cout << player1[0] + "," + player1[1] + "," + player1[2] + "," + player1[3] << std::endl;
                        }else if (outcome == "player2") {
                                std::cout << player2[0] + "," + player2[1] + "," + player2[2] + "," + player2[3] << std::endl;
                        }else if (outcome == "player3") {
                                std::cout << player3[0] + "," + player3[1] + "," + player3[2] + "," + player3[3] << std::endl;
                        }else if (outcome == "player4") {
                                std::cout << player4[0] + "," + player4[1] + "," + player4[2] + "," + player4[3] << std::endl;
                        }else if (outcome == "player5") {
                                std::cout << player5[0] + "," + player5[1] + "," + player5[2] + "," + player5[3] << std::endl;
                        }else if (outcome == "player6") {
                                std::cout << player6[0] + "," + player6[1] + "," + player6[2] + "," + player6[3] << std::endl;
                        }else if (outcome == "player7") {
                                std::cout << player7[0] + "," + player7[1] + "," + player7[2] + "," + player7[3] << std::endl;
                        }else if (outcome == "player8") {
                                std::cout << player8[0] + "," + player8[1] + "," + player8[2] + "," + player8[3] << std::endl;
                        }else if (outcome == "player9") {
                                std::cout << player9[0] + "," + player9[1] + "," + player9[2] + "," + player9[3] << std::endl;
                        }else if (outcome == "player10") {
                                std::cout << player10[0] + "," + player10[1] + "," + player10[2] + "," + player10[3] << std::endl;
                        }

                }else if (outcome == "v") {
                        std::cout << ("type {player[number]} to ask them the question");
                        std::cin >> outcome;
                        if (outcome == "player1") {
                                std::cout << player1[0] + "," + player1[1] + "," + player1[2] + "," + player1[3] << std::endl;
                        }else if (outcome == "player2") {
                                std::cout << player2[0] + "," + player2[1] + "," + player2[2] + "," + player2[3] << std::endl;
                        }else if (outcome == "player3") {
                                std::cout << player3[0] + "," + player3[1] + "," + player3[2] + "," + player3[3] << std::endl;
                        }else if (outcome == "player4") {
                                std::cout << player4[0] + "," + player4[1] + "," + player4[2] + "," + player4[3] << std::endl;
                        }else if (outcome == "player5") {
                                std::cout << player5[0] + "," + player5[1] + "," + player5[2] + "," + player5[3] << std::endl;
                        }else if (outcome == "player6") {
                                std::cout << player6[0] + "," + player6[1] + "," + player6[2] + "," + player6[3] << std::endl;
                        }else if (outcome == "player7") {
                                std::cout << player7[0] + "," + player7[1] + "," + player7[2] + "," + player7[3] << std::endl;
                        }else if (outcome == "player8") {
                                std::cout << player8[0] + "," + player8[1] + "," + player8[2] + "," + player8[3] << std::endl;
                        }else if (outcome == "player9") {
                                std::cout << player9[0] + "," + player9[1] + "," + player9[2] + "," + player9[3] << std::endl;
                        }else if (outcome == "player10") {
                                std::cout << player10[0] + "," + player10[1] + "," + player10[2] + "," + player10[3] << std::endl;
                        }
                }else if (outcome == "g") {
                        std::cout << ("type {player[number]} to guess killer");
                        std::cin >> outcome;
                        if (outcome == cluekillerstring) {
                                win = true;
                                gamerunning = false;
                        }else {
                                trys--;
                                std::cout << "you have " + std::to_string(trys) + " left" << std::endl;
                        }
                }
    }
        if (win) {
                std::cout << "congrats you caught the killer" << std::endl;
        }else {
                std::cout << "You loose" << std::endl;
        }
}