#include <iostream>
#include <conio.h>
#include <windows.h>

int main() {
    const int height = 20;
    const int length = 40;

    int ballCordX = length / 2, ballCordY = height / 2;
    int vectorX = -1, vectorY = 1;
    int paddle1Height = height / 2 - 2, paddle2Height = height / 2 - 2;
    int scoreTeam1 = 0, scoreTeam2 = 0;
    bool gameRuntime = true;

    while (gameRuntime) {
        if(_kbhit()) {
            char ch = _getch();
            if (ch == 'w' && paddle1Height > 1) {
                paddle1Height--;
            }
            if (ch == 's' && paddle1Height < height - 5) {
                paddle1Height++;
            }
            if (ch == 'i' && paddle2Height > 1) {
                paddle2Height--;
            }
            if (ch == 'k' && paddle2Height < height - 5) {
                paddle2Height++;
            }
        }

        ballCordX += vectorX;
        ballCordY += vectorY;
        //wall physics
        if (ballCordY <= 1 || ballCordY >= height - 2) {
            vectorY = -vectorY;
        }
        if (ballCordX == 2 && ballCordY >= paddle1Height && ballCordY <= paddle1Height + 4) {
            vectorX = -vectorX;
        }
        if (ballCordX == length - 3 && ballCordY >= paddle2Height && ballCordY <= paddle2Height + 4) {
            vectorX = -vectorX;
        }
        if (ballCordX <= 0) {
            scoreTeam2++; ballCordX = length / 2; ballCordY = height / 2; vectorX = -vectorX;
        }
        if (ballCordX >= length - 1) {
            scoreTeam1++; ballCordX = length / 2; ballCordY = height / 2; vectorX = -vectorX;
        }

        system("cls");

        for (int i = 0; i < height; i++) {
            for (int j = 0; j < length; j++) {
                if (i == 0 || i == height - 1) std::cout << "-";
                else if (j == 0 || j == length - 1) std::cout << "|";
                else if (j == 2 && i >= paddle1Height && i <= paddle1Height + 4) std::cout << "#";
                else if (j == length - 3 && i >= paddle2Height && i <= paddle2Height + 4) std::cout << "#";
                else if (j == ballCordX && i == ballCordY) std::cout << "O";
                else std::cout << " ";
            }
            std::cout << std::endl;
        }

        std::cout << "Player 1: " << scoreTeam1 << " | Player 2: " << scoreTeam2 << std::endl;
        Sleep(100); // Controls game speed and frame rate
    }
}