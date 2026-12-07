#include <iostream>
#include <conio.h>
#include <windows.h>

int main() {
    const int height = 15;
    const int length = 25;

    int alienShipCordX = length / 2, alienShipCordY = height / 2;
    int missleCordX, missleCordY;
    int vectorX = -1, vectorY = 1;
    int fighterJetXCord = length / 2;
    int health = 0;
    bool missleFired = false;
    bool gameRuntime = true;

    while (gameRuntime) {
        if(_kbhit()) {
            char ch = _getch();
            if (ch == 'a' && fighterJetXCord > 2) {
                fighterJetXCord--;
            }
            if (ch == 'd' && fighterJetXCord < length - 1) {
                fighterJetXCord++;
            }
            if (ch == 'w') {
                if (missleFired == false) {
                    missleFired = true;
                    missleCordX = fighterJetXCord;
                    missleCordY = height - 3;
                }
            }
        }

        alienShipCordX += vectorX;
        alienShipCordY += vectorY;
        //wall physics
        if (missleFired && missleCordY > 0) {
            missleCordY--;
        }
        if (missleFired && missleCordY <= 1) {
            missleCordX = fighterJetXCord / 2;
            missleCordY = height - 3;
            missleFired = false;
        }

        if (alienShipCordY <= 10 || alienShipCordY >= height - 4) {
            vectorY = -vectorY;
        }
        if (alienShipCordX == 0) {
            vectorX = -vectorX;
        }
        if (alienShipCordX == length) {
            vectorX = -vectorX;
        }
        //if (alienShipCordY <= 0) {
        //    health--; alienShipCordX = length / 2; alienShipCordY = height / 2; vectorX = -vectorX;
        //}
        if (missleCordX == alienShipCordX && missleCordY == alienShipCordY) {
            health++;
        }

        system("cls");

        for (int i = 0; i < height; i++) {
            for (int j = 0; j < length; j++) {
                if (i == 0 || i == height - 1) std::cout << "-";
                else if (j == 0 || j == length - 1) std::cout << "|";
                else if (j == fighterJetXCord - 1 && i == height - 2) std::cout << "^";
                else if (missleFired && (j == missleCordX && i == missleCordY)) std::cout << "*";
                else if (j == alienShipCordX && i == alienShipCordY) std::cout << "M";
                else std::cout << " ";
            }
            std::cout << std::endl;
        }

        std::cout << "Score : " + std::to_string(health) << std::endl;
        Sleep(500); // Controls game speed and frame rate
    }
}
