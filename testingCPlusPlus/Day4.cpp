#include <iostream>
#include <conio.h>
#include <windows.h>

enum Direction { Up, Down, Left, Right, Stop };

int main() {
    int xCordinate = 0;
    int yCordinate = 0;
    Direction dir = Stop;
    bool endruntime = false;

    std::cout << "Use arrow keys to travel the map (press l to quit)" << std::endl;

    while (!endruntime) {

        if (_kbhit()) {
            int ch = _getch();

            if (ch == 'l') {
                endruntime = true;
            }

            else if (ch == 0 || ch == 224) {
                ch = _getch();

                switch (ch) {
                    case 72: dir = Up; break;
                    case 80: dir = Down; break;
                    case 75: dir = Left; break;
                    case 77: dir = Right; break;
                }
            }
        }

        switch (dir) {
            case Up: yCordinate++; break;
            case Down: yCordinate--; break;
            case Left: xCordinate--; break;
            case Right: xCordinate++; break;
        }

        if (dir != Stop) {
            std::cout << "(" + std::to_string(xCordinate) + "," + std::to_string(yCordinate) + ")"<< std::endl;
        }

        Sleep(100);
    }

    std::cout << "Program ended" << std::endl;
    return 0;
}