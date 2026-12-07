#include <iostream>

int main() {
    bool gameloop = true;
    int loc1;
    int loc2;
    std::string Board[3][3] = {
        {"|","|","|"},
        {"|","|","|"},
        {"|","|","|"}
    };

    while (gameloop) {
        std::cout << "Type Row then Comma: " << std::endl;
        std::cin >> loc1;
        std::cin >> loc2;
        for (int i = 0; i < sizeof(Board)/sizeof(Board[0][0]); i++) {
            for (int j = 0; j < sizeof(Board)/sizeof(Board[i][0]); j++) {
                if (i+1 == loc1 && j+1 == loc2) {
                    Board[i][j] = "X";
                }
            }
        }
        for (int i = 0; i < sizeof(Board)/sizeof(Board[0][0]); i++) {
            std::cout << "["+Board[i][0]+"]"+"["+Board[i][1]+"]"+"["+Board[i][2]+"]"<< std::endl;
        }


    }
}