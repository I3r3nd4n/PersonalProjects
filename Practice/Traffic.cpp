#include <iostream>


int main() {

    int traffic[] = {1, 3, 5, 2, 2};
    int n = sizeof(traffic) / sizeof(traffic[0]);
    int sum = 0;
    int rightsum = 0;
    int leftsum = 0;
    for (int i = 0; i < n; i++) {
        sum += traffic[i];
    }
    for (int i = 0;i < n; i++) {

        rightsum = sum - leftsum - traffic[i];
        if (leftsum == rightsum) {
            std::cout << "["+std::to_string(i)+"]" << std::endl;
        }
        leftsum += traffic[i]; 
    }
    return 0;
}