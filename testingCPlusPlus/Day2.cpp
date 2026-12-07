#include <iostream>
#include <vector>

int main() {
    bool fractionruntime = false;
    bool singleruntime = true;
    bool denominatorcheck = false;
    std::string numerator;
    std::vector<int> numeratorList;
    std::vector<int> numeratorSolutionListFirst;
    std::vector<int> numeratorSolutionListFinalFirst;
    std::vector<int> numeratorList2;
    std::vector<int> numeratorSolutionListSecond;
    std::vector<int> numeratorSolutionListFinalSecond;

    std::vector<int> denominatorList;
    std::vector<int> denominatorSolutionListFirst;
    std::vector<int> denominatorSolutionListFinalFirst;
    std::vector<int> denominatorList2;
    std::vector<int> denominatorSolutionListSecond;
    std::vector<int> denominatorSolutionListFinalSecond;
    int numTerm1 = 1;
    int numTerm2;
    int numTerm3;
    int denTerm1 = 1;
    int denTerm2;
    int denTerm3;
    std::string editOption;
    std::string editOptionFract;
    std::string editOptionSide;
    std::string denominator;
    std::string runtimeOutput;
    std::cout << "Welcome to Polynomial Solver" << std::endl;
    std::cout << "" << std::endl;
    std::cout << "Do you want fraction polynomial or just a single one? (a - single polynomial, b - fraction)" << std::endl;
    std::cin >> editOptionFract;
    if (editOptionFract == "a") {
        singleruntime = true;
    }else {
        singleruntime = false;
        fractionruntime = true;
        denominatorcheck = true;
    }
    while (fractionruntime){
        std::cout << "This is Polynomial so far" << std::endl;
        std::cout << std::endl;
        std::cout << numerator << std::endl;
        std::cout << "------------" << std::endl;
        std::cout << denominator << std::endl;
        std::cout << std::endl;
        std::cout << "do you want to edit it ? (y/n) : " << std::endl;
        std::cin >> runtimeOutput;
        if (runtimeOutput == "y") {
            std::cout << "Do you want to edit Numerator or Denominator? (a - Numerator, b - Denominator) " << std::endl;
            std::cin >> editOptionSide;
            if (editOptionSide == "a") {
                std::cout << "Do you want to edit first, second, or third term? (a - 1st, b - 2nd, c 3rd) ? " << std::endl;
                std::cin >> editOption;
                if (editOption == "a") {
                    std::cout << "The First term of numerator will be : " << std::endl;
                    std::cin >> numTerm1;
                    numerator = std::to_string(numTerm1) + "x^2 + " + std::to_string(numTerm2) + "x + " + std::to_string(numTerm3);
                }
                if (editOption == "b") {
                    std::cout << "The Second term of numerator will be : " << std::endl;
                    std::cin >> numTerm2;
                    numerator = std::to_string(numTerm1) + "x^2 + " + std::to_string(numTerm2) + "x + " + std::to_string(numTerm3);
                }
                if (editOption == "c") {
                    std::cout << "The Third term of numerator will be : " << std::endl;
                    std::cin >> numTerm3;
                    numerator = std::to_string(numTerm1) + "x^2 + " + std::to_string(numTerm2) + "x + " + std::to_string(numTerm3);
                }
            }
            if (editOptionSide == "b") {
                std::cout << "Do you want to edit first, second, or third term? (a - 1st, b - 2nd, c 3rd) ? " << std::endl;
                std::cin >> editOption;
                if (editOption == "a") {
                    std::cout << "The First term of denominator will be : " << std::endl;
                    std::cin >> denTerm1;
                    denominator = std::to_string(denTerm1) + "x^2 + " + std::to_string(denTerm2) + "x + " + std::to_string(denTerm3);
                }
                if (editOption == "b") {
                    std::cout << "The Second term of denominator will be : " << std::endl;
                    std::cin >> denTerm2;
                    denominator = std::to_string(denTerm1) + "x^2 + " + std::to_string(denTerm2) + "x + " + std::to_string(denTerm3);
                }
                if (editOption == "c") {
                    std::cout << "The Third term of denominator will be : " << std::endl;
                    std::cin >> denTerm3;
                    denominator = std::to_string(denTerm1) + "x^2 + " + std::to_string(denTerm2) + "x + " + std::to_string(denTerm3);
                }
            }
        }else if (runtimeOutput == "n") {
            fractionruntime = false;
        }
    }
    while (singleruntime) {
        std::cout << "This is Polynomial so far" << std::endl;
        std::cout << std::endl;
        std::cout << numerator << std::endl;
        std::cout << std::endl;
        std::cout << "do you want to edit it ? (y/n) : " << std::endl;
        std::cin >> runtimeOutput;
        if (runtimeOutput == "y") {
            std::cout << "Do you want to edit first, second, or third term? (a - 1st, b - 2nd, c 3rd) ? " << std::endl;
            std::cin >> editOption;
            if (editOption == "a") {
                std::cout << "The First term of numerator will be : " << std::endl;
                std::cin >> numTerm1;
                numerator = std::to_string(numTerm1) + "x^2 + " + std::to_string(numTerm2) + "x + " + std::to_string(numTerm3);
            }
            if (editOption == "b") {
                std::cout << "The Second term of numerator will be : " << std::endl;
                std::cin >> numTerm2;
                numerator = std::to_string(numTerm1) + "x^2 + " + std::to_string(numTerm2) + "x + " + std::to_string(numTerm3);
            }
            if (editOption == "c") {
                std::cout << "The Third term of numerator will be : " << std::endl;
                std::cin >> numTerm3;
                numerator = std::to_string(numTerm1) + "x^2 + " + std::to_string(numTerm2) + "x + " + std::to_string(numTerm3);
            }
        }else{
            singleruntime = false;
        }
    }
    //Numerator Math to get possible numbers
    for (int i = 1; i <= numTerm3; i++) {
        if (numTerm3 % i == 0) {
            numeratorList.push_back(i);
        }
        if (numTerm3 % -i == 0) {
            numeratorList.push_back(-i);
        }
    }
    for (int i = 1; i <= numTerm1; i++) {
        if (numTerm1 % i == 0) {
            numeratorList2.push_back(i);
        }
        if (numTerm1 % -i == 0) {
            numeratorList2.push_back(-i);
        }
    }
    for (int j = 0; j < numeratorList.size(); j++) {
        for (int k = 0; k < numeratorList.size(); k++) {
            if (numeratorList[j] * numeratorList[k] == numTerm3) {
                numeratorSolutionListFirst.push_back(numeratorList[j]);
                numeratorSolutionListFirst.push_back(numeratorList[k]);
            }
        }
    }
    for (int j = 0; j < numeratorList2.size(); j++) {
        for (int k = 0; k < numeratorList2.size(); k++) {
            if (numeratorList2[j] * numeratorList2[k] == numTerm1) {
                numeratorSolutionListSecond.push_back(numeratorList[j]);
                numeratorSolutionListSecond.push_back(numeratorList[k]);
            }
        }
    }

    for (int j = 0; j < numeratorSolutionListSecond.size(); j++) {
        for (int k = 0; k < numeratorSolutionListSecond.size(); k++) {
            for (int l = 0; l < numeratorSolutionListFirst.size(); l++) {
                for (int m = 0; m < numeratorSolutionListFirst.size(); m++) {
                    if ((numeratorSolutionListSecond[j] * numeratorSolutionListFirst[m]) + (numeratorSolutionListSecond[k] * numeratorSolutionListFirst[l]) == numTerm2) {
                        numeratorSolutionListFinalSecond.push_back(numeratorSolutionListSecond[j]);
                        numeratorSolutionListFinalSecond.push_back(numeratorSolutionListSecond[k]);
                        numeratorSolutionListFinalFirst.push_back(numeratorSolutionListFirst[l]);
                        numeratorSolutionListFinalFirst.push_back(numeratorSolutionListFirst[m]);
                    }
                }
            }
        }
    }



    //Denominator Math to get possible numbers
    for (int i = 1; i <= denTerm3; i++) {
        if (denTerm3 % i == 0) {
            denominatorList.push_back(i);
        }
        if (numTerm3 % -i == 0) {
            denominatorList.push_back(-i);
        }
    }
    for (int i = 1; i <= denTerm1; i++) {
        if (denTerm1 % i == 0) {
            denominatorList2.push_back(i);
        }
        if (denTerm1 % -i == 0) {
            denominatorList2.push_back(-i);
        }
    }
    for (int j = 0; j < denominatorList.size(); j++) {
        for (int k = 0; k < denominatorList.size(); k++) {
            if (denominatorList[j] * denominatorList[k] == denTerm3) {
                denominatorSolutionListFirst.push_back(denominatorList[j]);
                denominatorSolutionListFirst.push_back(denominatorList[k]);
            }
        }
    }
    for (int j = 0; j < denominatorList2.size(); j++) {
        for (int k = 0; k < denominatorList2.size(); k++) {
            if (denominatorList2[j] * denominatorList[k] == denTerm1) {
                denominatorSolutionListSecond.push_back(denominatorList[j]);
                denominatorSolutionListSecond.push_back(denominatorList[k]);
            }
        }
    }

    for (int j = 0; j < denominatorSolutionListSecond.size(); j++) {
        for (int k = 0; k < denominatorSolutionListSecond.size(); k++) {
            for (int l = 0; l < denominatorSolutionListFirst.size(); l++) {
                for (int m = 0; m < denominatorSolutionListFirst.size(); m++) {
                    if ((denominatorSolutionListSecond[j] * denominatorSolutionListFirst[m]) + (denominatorSolutionListSecond[k] * denominatorSolutionListFirst[l]) == denTerm2) {
                        denominatorSolutionListFinalSecond.push_back(denominatorSolutionListSecond[j]);
                        denominatorSolutionListFinalSecond.push_back(denominatorSolutionListSecond[k]);
                        denominatorSolutionListFinalFirst.push_back(denominatorSolutionListFirst[l]);
                        denominatorSolutionListFinalFirst.push_back(denominatorSolutionListFirst[m]);
                    }
                }
            }
        }
    }

    std::cout << "(" + std::to_string(numeratorSolutionListFinalSecond[0]) + "x + " + std::to_string(numeratorSolutionListFinalFirst[0]) + ") " + "(" + std::to_string(numeratorSolutionListFinalSecond[1]) + "x + " + std::to_string(numeratorSolutionListFinalFirst[1]) + ") ";
    if (denominatorcheck) {
        std::cout << "" << std::endl;
        std::cout << "---------------------------------------" << std::endl;
        std::cout << "(" + std::to_string(denominatorSolutionListFinalSecond[0]) + "x + " + std::to_string(denominatorSolutionListFinalFirst[0]) + ") " + "(" + std::to_string(denominatorSolutionListFinalSecond[1]) + "x + " + std::to_string(denominatorSolutionListFinalFirst[1]) + ") ";
    }
    //Simplified version here
}