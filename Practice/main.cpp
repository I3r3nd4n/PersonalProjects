#include <iostream>

// TIP To <b>Run</b> code, press <shortcut actionId="Run"/> or click the <icon src="AllIcons.Actions.Execute"/> icon in the gutter.

int main() {
    int sum = 0;
    int load[] = {1,2,9};
    for (int i = 0; i < sizeof(load)/sizeof(load[0]);i++) {
        sum+= load[i];
    }
    int average = sum/(sizeof(load)/sizeof(load[0]));
    for (int i = 0; i < sizeof(load)/sizeof(load[0]);i++) {
        if (load[i] > average*2) {
            std::cout<<"["+std::to_string(i)+"]"<<std::endl;
        }
    }
    return 0;

}