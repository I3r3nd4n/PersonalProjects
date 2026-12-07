#include <iostream>
#include <vector>
#include <cstdlib>

int main() {
    bool gameruntime = true;
    int statpoints = 10;
    int luck = 0;
    int strength = 0;
    int intelligence = 0;
    int XPlevel = 0;
    int pointdecider;
    char decider;
    int health = 100;
    int damage = 25;
    int crit = 100;
    int enemiesleft;
    int enemyhealth = 100;
    int damagetoyou = 25;
    int damageaway = 0;
    std::string name;
    std::cout << "Welcome to the dungeon crawler." << std::endl;
    int level = 0;
    std::cout << "Name character : " << std::endl;
    std::cin >> name;
    while (statpoints > 0) {
        std::cout << "You have  " + std::to_string(statpoints) + " available. Press 1, to give it to strength(" + std::to_string(strength) + "), 2 for luck(" + std::to_string(luck) + "), and 3 for intellgence(" + std::to_string(intelligence) + ")." << std::endl;
        std::cin >> pointdecider;
        if (pointdecider == 1) {
            strength++;
            statpoints--;
        }else if (pointdecider == 2) {
            luck++;
            statpoints--;
        }else if (pointdecider == 3) {
            intelligence++;
            statpoints--;
        }else {
            std::cout << "Bruh." << std::endl;
        }

    }
    while (gameruntime) {
        std::cout << name + "   Press A, then ENTER" << std::endl;
        std::cout << "XP LEVEL " + std::to_string(XPlevel) + "    Dungeon " + std::to_string(level);
        while (decider != 'A') {
            std::cin >> decider;
        }
        while (health > 0) {
            level++;
            enemiesleft = level;
            std::cout << "Enemies : " + std::to_string(level) + "." << std::endl;
            while (enemiesleft > 0) {
                for (int i = 0; i < enemiesleft; i++) {
                    enemyhealth = 100;
                    while (enemyhealth > 0) {
                        crit = 100;
                        crit = rand() * luck;
                        damageaway = strength + crit;
                        damagetoyou = (rand()/100) / luck;
                        std::cout << "You attack enemy " + std::to_string(i) + " for " + std::to_string(damageaway) << std::endl;
                        enemyhealth -= damageaway;
                        std::cout << "Your enemy attacks for " + std::to_string(damagetoyou) << std::endl;
                        health -= damagetoyou;
                        std::cout << "Your health : " + std::to_string(health) << std::endl;
                        std::cout << "Enemies health : " + std::to_string(enemyhealth) << std::endl;
                        std::cout << "Your enemies : " + std::to_string(enemiesleft) << std::endl;

                    }
                    enemiesleft--;
                }
            }
            health += 10*intelligence;
            std::cout << name + "Dungeon level " + std::to_string(level) + " completed" << std::endl;
        }
        gameruntime = false;

    }
    std::cout << "You made it to, and never returned from, dungeon level " + std::to_string(level) << std::endl;
}